"""Render every built page in headless Chromium and flag visual anomalies.

Usage: uv run python scripts/visual_check.py [generated] [--workers N]

Checks per page (light and dark palettes are not both needed; one is enough):
  * console errors, page errors and failed local requests
  * KaTeX errors and raw, unrendered TeX/markdown left in the text
  * annotation tooltips that are empty, clipped or placed off-screen
  * broken images, horizontal page overflow, missing sidebar graph
Needs: `uv run playwright install chromium` (CI adds --with-deps).
"""

from __future__ import annotations

import argparse
import functools
import http.server
import sys
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from playwright.sync_api import Error as PlaywrightError
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]

# Third-party hosts are allowed to fail without failing the build.
IGNORED_REQUEST_HOSTS = ("google-analytics", "googletagmanager", "youtube", "ytimg")

PAGE_CHECK_JS = r"""
async () => {
  const problems = [];
  const wait = (ms) => new Promise((r) => setTimeout(r, ms));
  for (let i = 0; i < 40 && !document.querySelector('.katex, .md-typeset'); i++) await wait(50);
  await wait(250);

  const content = document.querySelector('.md-content__inner');
  if (!content) return document.body.innerText.trim() ? [] : ['empty page'];

  for (const e of content.querySelectorAll('.katex-error'))
    problems.push('KaTeX error: ' + e.textContent.slice(0, 80));

  // Raw TeX / markdown that survived rendering (ignore code, pre, KaTeX, scripts).
  const walker = document.createTreeWalker(content, NodeFilter.SHOW_TEXT, {
    acceptNode(n) {
      return n.parentElement.closest('code, pre, .katex, .katex-mathml, script, style, .highlight, kbd, iframe')
        ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT;
    },
  });
  const raw = [/\$\$/, /\\begin\{/, /\\frac|\\textcolor|\\text\{|\\implies|\\land|\\lor/, /\[\[[^\]]+\]\]/, /^\s*\|.*\|\s*$/, /\*\*[^*\s][^*]*\*\*/, /^\s*(!!!|\?\?\?)\s*\w/, /\{:?\s*[.#]\w[^}]*\}/];
  for (let n; (n = walker.nextNode()); ) {
    const text = n.textContent;
    for (const re of raw) if (re.test(text)) { problems.push('Unrendered text: ' + text.trim().slice(0, 80)); break; }
  }
  // A lone "$x$" pair left in text.
  for (const el of content.querySelectorAll('p, li, td, th, h1, h2, h3, h4')) {
    if (el.closest('code, pre')) continue;
    const clone = el.cloneNode(true);
    clone.querySelectorAll('.katex, .arithmatex, code').forEach((k) => k.remove());
    if (/\$[^$\s][^$]*\$/.test(clone.textContent)) problems.push('Unrendered $..$: ' + clone.textContent.trim().slice(0, 80));
  }

  for (const img of content.querySelectorAll('img')) {
    if (img.loading === 'lazy') img.loading = 'eager';
  }
  await wait(200);
  for (const img of content.querySelectorAll('img'))
    if (img.complete && img.naturalWidth === 0) problems.push('Broken image: ' + (img.currentSrc || img.src));

  const de = document.documentElement;
  if (de.scrollWidth > de.clientWidth + 1) problems.push(`Horizontal overflow: ${de.scrollWidth} > ${de.clientWidth}`);

  for (const ol of content.querySelectorAll('ol[hidden]')) {
    if (![...ol.children].every((li) => li.textContent.trim() === '' && !li.children.length))
      problems.push('Hidden list with content');
  }

  const sidebar = document.querySelector('.md-sidebar--secondary');
  if (sidebar && getComputedStyle(sidebar).display !== 'none') {
    await wait(300);
    const g = sidebar.querySelector('#graph');
    if (g && !g.hidden && !g.querySelector('canvas, svg')) problems.push('Sidebar graph not rendered');
  }

  return problems;
}
"""


TOOLTIP_CHECK_JS = r"""
(a) => {
  const tip = a.querySelector('.md-tooltip');
  if (!tip) return 'no tooltip element';
  const r = tip.getBoundingClientRect();
  const s = getComputedStyle(tip);
  if (!tip.textContent.trim()) return 'empty tooltip';
  if (s.opacity === '0' || s.visibility === 'hidden') return 'tooltip hidden';
  if (r.width === 0 || r.height === 0) return 'tooltip has no size';
  if (r.left < -1 || r.right > window.innerWidth + 1 || r.top < 0 || r.bottom > window.innerHeight + 1)
    return `tooltip off-screen (${Math.round(r.left)},${Math.round(r.top)},${Math.round(r.right)},${Math.round(r.bottom)})`;
  const hit = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);
  if (!hit || !tip.contains(hit)) return 'tooltip covered or clipped';
  const m = a.querySelector('.md-annotation__index').getBoundingClientRect();
  if (a.closest('td, th') && r.top < m.bottom && r.bottom > m.top && r.left < m.right && r.right > m.left)
    return 'tooltip overlaps its marker';
  return null;
}
"""


def check_annotations(page, problems: list[str]) -> None:
    markers = page.locator(".md-content__inner aside.md-annotation .md-annotation__index")
    for i in range(markers.count()):
        marker = markers.nth(i)
        marker.evaluate("e => e.scrollIntoView({block: 'center'})")
        page.evaluate("window.scrollBy(0, -(window.innerHeight / 4))")
        marker.click(force=True, timeout=5000)
        page.wait_for_timeout(350)
        handle = marker.evaluate_handle("e => e.closest('aside.md-annotation')")
        issue = page.evaluate(TOOLTIP_CHECK_JS, handle)
        if issue:
            problems.append(f"annotation #{i + 1}: {issue}")
        page.mouse.move(0, 0)
        page.evaluate("document.activeElement && document.activeElement.blur()")
        page.wait_for_timeout(300)


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def serve(directory: Path) -> http.server.ThreadingHTTPServer:
    handler = functools.partial(QuietHandler, directory=str(directory))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server


def page_urls(site: Path) -> list[str]:
    urls = []
    for index in sorted(site.rglob("index.html")):
        rel = index.parent.relative_to(site).as_posix()
        if rel.startswith(("assets", "404")) or "/assets" in rel:
            continue
        urls.append("/" if rel == "." else f"/{rel}/")
    return urls


def check_chunk(base: str, urls: list[str]) -> dict[str, list[str]]:
    results: dict[str, list[str]] = {}
    with sync_playwright() as p:
        browser = p.chromium.launch()
        context = browser.new_context(viewport={"width": 1400, "height": 900})
        for url in urls:
            problems: list[str] = []
            page = context.new_page()
            page.on("pageerror", lambda e, pr=problems: pr.append(f"JS error: {e}"))
            page.on(
                "console",
                lambda m, pr=problems: m.type == "error"
                and not any(h in m.text for h in IGNORED_REQUEST_HOSTS)
                and "Failed to load resource" not in m.text
                and pr.append(f"Console error: {m.text[:120]}"),
            )
            page.on(
                "requestfailed",
                lambda r, pr=problems: base in r.url
                and pr.append(f"Request failed: {r.url}"),
            )
            page.on(
                "response",
                lambda r, pr=problems: base in r.url
                and r.status >= 400
                and pr.append(f"HTTP {r.status}: {r.url}"),
            )
            try:
                page.goto(base + url, wait_until="load", timeout=30000)
                page.add_style_tag(content="*{animation:none!important}")
                problems.extend(page.evaluate(PAGE_CHECK_JS))
                check_annotations(page, problems)
            except PlaywrightError as error:
                problems.append(f"Navigation failed: {error}")
            page.close()
            results[url] = problems
        browser.close()
    return results


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("site", nargs="?", default="generated")
    parser.add_argument("--workers", type=int, default=4)
    args = parser.parse_args()

    site = Path(args.site)
    if not site.is_absolute():
        site = ROOT / site
    urls = page_urls(site)
    server = serve(site)
    base = f"http://127.0.0.1:{server.server_address[1]}"

    chunks = [urls[i :: args.workers] for i in range(args.workers)]
    results: dict[str, list[str]] = {}
    with ThreadPoolExecutor(args.workers) as pool:
        for partial in pool.map(lambda c: check_chunk(base, c), [c for c in chunks if c]):
            results.update(partial)
    server.shutdown()

    failed = {u: p for u, p in results.items() if p}
    for url in sorted(failed):
        print(f"\n{url}")
        for problem in dict.fromkeys(failed[url]):
            print(f"  - {problem}")
    print(f"\nVisual check: {len(results)} pages, {len(failed)} with problems")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
