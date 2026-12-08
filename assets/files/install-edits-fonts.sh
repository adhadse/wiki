#!/usr/bin/env bash
# install-edits-fonts.sh  (v2)
# Installs the fonts offered by Instagram's "Edits" app (v457, text tool) for video editing
# on macOS and Linux.
#
# Tiers
#   google    (default)            ~190 families from Google Fonts (open licences)
#   substitutes (default)          free lookalikes (Google Fonts) for the paid / unidentifiable
#                                  Edits fonts; see the wiki table "Edits font -> substitute"
#   open      (default)            non-Google fonts that are open / free for commercial use
#   personal  (--include-personal) demo or "free for personal use" fonts from the original
#                                  distributor. YOU are responsible for the licence: do not
#                                  use these in paid/commercial work without buying them.
# Paid and unidentifiable Edits fonts cannot be downloaded legitimately; see the wiki page
# for the list with purchase links. Bengali/Gujarati/Kannada/Tamil/Thai/CJK-only
# families are intentionally skipped.
#
#   --from-drive REMOTE:path  install from an rclone backup (e.g. gdrive:edits-fonts) instead
#                             of downloading from the original sources (needs rclone)
#
# Maintenance actions (each runs on its own and exits):
#   --prune            remove files in the edits-fonts folder that are no longer in the list
#   --cleanup          find USELESS fonts in your own font folders (symbol/dingbat fonts such
#                      as Wingdings, and non-Latin-script fonts: Devanagari, Bengali, Tamil, Thai,
#                      CJK, ...) and MOVE them to a backup folder. Nothing is deleted.
#                      Never touches system fonts or the edits-fonts folder. Use --dry-run first.
#   --restore-cleanup  move the last cleanup back to where it came from
#   --system           also scan SYSTEM font folders. Removable files are moved (sudo is asked for
#                      when needed). Files under /System on macOS are protected by SIP and can only
#                      be listed; disable those in Font Book (Edit > Disable) instead.
#   --scan DIR         extra folder for --cleanup to scan (repeatable); --yes skips the prompt
#   The list of fonts treated as useless is the __USELESS__ section at the bottom of this file.
#
# Usage: install-edits-fonts.sh [--include-personal] [--from-drive REMOTE:path]
#                               [--dry-run] [--uninstall] [--dest DIR] [--jobs N]
#                               [--prune | --cleanup [--system] | --restore-cleanup] [--scan DIR] [--yes]
set -euo pipefail

BASE="https://raw.githubusercontent.com/google/fonts/main"
UA="Mozilla/5.0 (X11; Linux x86_64; rv:130.0) Gecko/20100101 Firefox/130.0"
JOBS=8; DRY=0; UNINSTALL=0; PERSONAL=0; DRIVE=""; PRUNE=0; CLEANUP=0; RESTORE=0; YES=0; SYSTEM=0; SCANS=()
case "$(uname -s)" in
  Darwin) DEST="$HOME/Library/Fonts/edits-fonts" ;;
  *)      DEST="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/edits-fonts" ;;
esac
while [ $# -gt 0 ]; do
  case "$1" in
    --include-personal) PERSONAL=1 ;;
    --from-drive) DRIVE="$2"; shift ;;
    --prune) PRUNE=1 ;;
    --cleanup) CLEANUP=1 ;;
    --restore-cleanup) RESTORE=1 ;;
    --scan) SCANS+=("$2"); shift ;;
    --yes|-y) YES=1 ;;
    --system) SYSTEM=1 ;;
    --dry-run) DRY=1 ;;
    --uninstall) UNINSTALL=1 ;;
    --dest) DEST="$2"; shift ;;
    --jobs) JOBS="$2"; shift ;;
    -h|--help) sed -n '2,42p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

section() { awk -v s="$1" '$0=="__"s"__"{f=1;next} /^__[A-Z_]+__$/{f=0} f && NF' "$0"; }
BACKUP_ROOT="${EDITS_FONTS_BACKUP:-$HOME/.edits-fonts-cleanup}"

if [ "$PRUNE" = 1 ]; then
  [ -d "$DEST" ] || { echo "nothing to prune: $DEST does not exist"; exit 0; }
  { { section GOOGLE; section SUBS; } | sed 's#.*/##; s/[][]/_/g' | sort -u | sed 's#^#f|#'
    section EXTRAS | cut -d'|' -f2 | sort -u | sed 's#^#d|extra-#'; } > "${TMPDIR:-/tmp}/edits-keep.$$"
  n=0
  for entry in "$DEST"/*; do
    [ -e "$entry" ] || continue; b=$(basename "$entry")
    if [ -d "$entry" ]; then k="d|$b"; else k="f|$b"; fi
    if ! grep -qxF "$k" "${TMPDIR:-/tmp}/edits-keep.$$"; then
      n=$((n+1)); echo "stale: $b"; [ "$DRY" = 1 ] || rm -rf "$entry"
    fi
  done
  rm -f "${TMPDIR:-/tmp}/edits-keep.$$"
  echo "$n stale entr$([ $n = 1 ] && echo y || echo ies)$([ "$DRY" = 1 ] && echo ' (dry run, nothing removed)' || echo ' removed')"
  command -v fc-cache >/dev/null && fc-cache -f "$DEST" >/dev/null 2>&1 || true
  exit 0
fi

if [ "$RESTORE" = 1 ]; then
  last=$(ls -1d "$BACKUP_ROOT"/*/ 2>/dev/null | sort | tail -1 || true)
  [ -n "$last" ] || { echo "no cleanup backup found in $BACKUP_ROOT"; exit 1; }
  echo "restoring from $last"; n=0
  while IFS="$(printf '\t')" read -r orig reason; do
    [ -n "$orig" ] || continue; f="$last/files/$(printf '%s' "$orig" | sed 's#/#__#g')"
    if [ -e "$f" ]; then { mkdir -p "$(dirname "$orig")" && mv "$f" "$orig"; } 2>/dev/null || { sudo mkdir -p "$(dirname "$orig")" && sudo mv "$f" "$orig"; }; n=$((n+1)); echo "restored $orig"; fi
  done < "$last/manifest.tsv"
  echo "$n font(s) restored"
  command -v fc-cache >/dev/null && fc-cache -f >/dev/null 2>&1 || true
  exit 0
fi

if [ "$CLEANUP" = 1 ]; then
  command -v python3 >/dev/null || { echo "python3 is required for --cleanup" >&2; exit 1; }
  if [ ${#SCANS[@]} -eq 0 ]; then
    case "$(uname -s)" in
      Darwin) SCANS=("$HOME/Library/Fonts") ;;
      *)      SCANS=("${XDG_DATA_HOME:-$HOME/.local/share}/fonts" "$HOME/.fonts") ;;
    esac
  fi
  if [ "$SYSTEM" = 1 ]; then
    case "$(uname -s)" in
      Darwin) SCANS+=("/Library/Fonts" "/System/Library/Fonts" "/System/Library/Fonts/Supplemental") ;;
      *)      SCANS+=("/usr/share/fonts" "/usr/local/share/fonts") ;;
    esac
  fi
  FOUND="${TMPDIR:-/tmp}/edits-cleanup.$$"; LIST="${TMPDIR:-/tmp}/edits-useless.$$"
  section USELESS > "$LIST"
  python3 - "$DEST" "$LIST" "${SCANS[@]}" > "$FOUND" <<'PYEOF'
import os, struct, sys, re
dest = os.path.realpath(sys.argv[1]); listfile = sys.argv[2]; roots = sys.argv[3:]
_sym, _scr = [], []
for line in open(listfile):
    line = line.strip()
    if not line or line.startswith("#") or "|" not in line: continue
    k, rx = line.split("|", 1); (_sym if k == "symbol" else _scr).append(rx)
SYMBOL_NAMES = re.compile("|".join(_sym) or "$^", re.I)
SCRIPT_NAMES = re.compile("|".join(_scr) or "$^", re.I)
def u16(b,o): return struct.unpack(">H", b[o:o+2])[0]
def u32(b,o): return struct.unpack(">I", b[o:o+4])[0]
def has_a(d, off, ln):
    cnt = u16(d, off+2); res = None
    for i in range(cnt):
        pid, eid, so = u16(d, off+4+8*i), u16(d, off+6+8*i), u32(d, off+8+8*i); o = off + so
        if (pid, eid) not in ((3,1),(3,10),(0,3),(0,4),(0,0),(0,1),(0,2),(1,0)): continue
        try:
            f = u16(d, o)
            if f == 4:
                sc = u16(d, o+6)//2; ends = o+14; starts = o+16+2*sc
                for k in range(sc):
                    if u16(d, starts+2*k) <= 0x41 <= u16(d, ends+2*k): return True
                res = False
            elif f == 12:
                for k in range(u32(d, o+12)):
                    g = o+16+12*k
                    if u32(d, g) <= 0x41 <= u32(d, g+4): return True
                res = False
            elif f == 6:
                fc, ec = u16(d, o+6), u16(d, o+8)
                if fc <= 0x41 < fc+ec: return True
                res = False
            elif f == 0:
                if d[o+6+0x41] != 0: return True
                res = False
        except Exception: pass
    return res
def inspect(path):
    with open(path, "rb") as fh: d = fh.read()
    base = u32(d, 12) if d[:4] == b"ttcf" else 0
    n = u16(d, base+4); t = {}
    for i in range(n):
        o = base + 12 + 16*i; t[d[o:o+4].decode("latin1")] = (u32(d, o+8), u32(d, o+12))
    fam = ""
    if "name" in t:
        off, ln = t["name"]; cnt = u16(d, off+2); so = off + u16(d, off+4)
        for i in range(cnt):
            r = off + 6 + 12*i; pid, eid, lid, nid, l, o2 = [u16(d, r+2*k) for k in range(6)]
            if nid in (1, 16):
                raw = d[so+o2: so+o2+l]
                try: txt = raw.decode("utf-16-be") if pid in (0, 3) else raw.decode("latin1")
                except Exception: continue
                if nid == 16 or not fam: fam = txt
    flags = {}
    if "OS/2" in t:
        off, ln = t["OS/2"]; ver = u16(d, off)
        if ln >= 46: flags["latin"] = bool(u32(d, off+42) & 1); flags["panose_symbol"] = d[off+32] == 5
    if "cmap" in t:
        off, ln = t["cmap"]; cnt = u16(d, off+2)
        a = has_a(d, off, ln)
        if a is not None: flags["latin"] = a
        subs = [(u16(d, off+4+8*i), u16(d, off+6+8*i)) for i in range(cnt)]
        flags["symbol_cmap"] = (3, 0) in subs and not any(s in subs for s in [(3,1),(3,10),(0,3),(0,4),(0,1),(0,0),(1,0)])
    return fam, flags
seen = set()
for root in roots:
    root = os.path.realpath(os.path.expanduser(root))
    if not os.path.isdir(root): continue
    for dp, dn, fn in os.walk(root):
        if os.path.realpath(dp).startswith(dest) or "edits-fonts" in dp.split(os.sep): dn[:] = []; continue
        for f in fn:
            if not f.lower().endswith((".ttf", ".otf", ".ttc")): continue
            p = os.path.join(dp, f)
            if p in seen or re.search("emoji", f, re.I): continue
            seen.add(p)
            try: r = inspect(p)
            except Exception: continue
            if not r: continue
            fam, fl = r; why = None
            if fam.startswith(".") or f.startswith("."): continue
            if fl.get("symbol_cmap") or fl.get("panose_symbol") or SYMBOL_NAMES.search(fam) or SYMBOL_NAMES.search(f): why = "symbol/dingbat"
            elif fl.get("latin") is False: why = "no Latin coverage"
            elif SCRIPT_NAMES.search(fam) or SCRIPT_NAMES.search(os.path.splitext(f)[0]): why = "non-Latin script family"
            if why: print(p + "\t" + why + " (" + (fam or "?") + ")")
PYEOF
  if [ "$(grep -c . "$FOUND" || true)" = 0 ] && [ "$SYSTEM" = 0 ]; then echo "cleanup: no useless fonts found in: ${SCANS[*]}"; rm -f "$FOUND" "$LIST"; exit 0; fi
  PROT="${TMPDIR:-/tmp}/edits-protected.$$"; : > "$PROT"
  if [ "$(uname -s)" = Darwin ]; then grep -E '^/System/' "$FOUND" > "$PROT" || true; grep -vE '^/System/' "$FOUND" > "$FOUND.2" || true; mv "$FOUND.2" "$FOUND"; fi
  NP=$(grep -c . "$PROT" || true); N=$(grep -c . "$FOUND" || true)
  if [ "$NP" != 0 ]; then
    echo "protected by macOS (SIP, cannot be removed, $NP file(s)); disable in Font Book instead:"
    cut -f1,2 "$PROT" | sed 's#^#  #'
  fi
  if [ "$N" = 0 ]; then echo "cleanup: nothing removable found"; rm -f "$FOUND" "$PROT" "$LIST"; exit 0; fi
  echo "cleanup: $N useless font file(s) found:"; cut -f1,2 "$FOUND" | sed 's#^#  #'
  if [ "$DRY" = 1 ]; then echo "(dry run, nothing moved)"; rm -f "$FOUND" "$PROT" "$LIST"; exit 0; fi
  if [ "$YES" != 1 ]; then printf 'Move these to %s? [y/N] ' "$BACKUP_ROOT"; read -r a </dev/tty || a=n; [ "$a" = y ] || [ "$a" = Y ] || { echo aborted; rm -f "$FOUND"; exit 1; }; fi
  B="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$B/files"; cp "$FOUND" "$B/manifest.tsv"
  while IFS="$(printf '\t')" read -r f reason; do
    t="$B/files/$(printf '%s' "$f" | sed 's#/#__#g')"
    mv "$f" "$t" 2>/dev/null || sudo mv "$f" "$t" || echo "could not move $f" >&2
  done < "$FOUND"
  rm -f "$FOUND" "$PROT" "$LIST"
  echo "moved $N file(s) to $B  (undo with --restore-cleanup)"
  command -v fc-cache >/dev/null && fc-cache -f >/dev/null 2>&1 || true
  exit 0
fi

if [ "$UNINSTALL" = 1 ]; then
  [ -d "$DEST" ] && rm -rf "$DEST" && echo "removed $DEST"
  command -v fc-cache >/dev/null && fc-cache -f >/dev/null 2>&1 || true
  exit 0
fi

if [ -n "$DRIVE" ]; then
  command -v rclone >/dev/null || { echo "rclone is required for --from-drive" >&2; exit 1; }
  tiers="google substitutes open"; [ "$PERSONAL" = 1 ] && tiers="$tiers personal-use"
  echo "Installing from $DRIVE ($tiers) -> $DEST"
  [ "$DRY" = 1 ] && { for t in $tiers; do rclone ls "$DRIVE/$t" 2>/dev/null | wc -l | xargs echo "$t files:"; done; exit 0; }
  mkdir -p "$DEST"
  for t in $tiers; do rclone copy "$DRIVE/$t" "$DEST" --transfers "$JOBS" --ignore-existing --include '*.ttf' --include '*.otf' --include '*.TTF' --include '*.OTF'; done
  command -v fc-cache >/dev/null && fc-cache -f "$DEST" >/dev/null 2>&1 && echo "font cache refreshed"
  echo "Done. Restart DaVinci Resolve / other editors to pick up the fonts."
  exit 0
fi

command -v curl >/dev/null || { echo "curl is required" >&2; exit 1; }
EXTRAS=$(section EXTRAS | awk -F'|' -v p="$PERSONAL" '$1=="open"||(p==1&&$1=="personal")')
gfiles() { { section GOOGLE; section SUBS; } | sort -u; }
NG=$(gfiles | wc -l | tr -d ' '); NE=$(printf '%s\n' "$EXTRAS" | grep -c . || true)
echo "Edits fonts: $NG Google files + $NE extra packages (personal-use tier: $([ $PERSONAL = 1 ] && echo ON || echo off)) -> $DEST"
if [ "$DRY" = 1 ]; then printf '%s\n' "$EXTRAS" | cut -d'|' -f1,2; echo "(dry run, nothing downloaded)"; exit 0; fi
mkdir -p "$DEST"

fetch_google() {
  path="$1"; dest="$2"; base="$3"
  out="$dest/$(basename "$path" | sed 's/[][]/_/g')"
  [ -s "$out" ] && { echo skip; exit 0; }
  url="$base/$(printf '%s' "$path" | sed 's/\[/%5B/g; s/\]/%5D/g')"
  if curl -fsSL --retry 3 --connect-timeout 15 -o "$out.part" "$url"; then mv "$out.part" "$out"; echo ok
  else rm -f "$out.part"; echo "FAIL $path" >&2; echo fail; fi
}
fetch_extra() {
  line="$1"; dest="$2"; ua="$3"
  IFS='|' read -r tier slug kind url <<EOF
$line
EOF
  d="$dest/extra-$slug"
  has_fonts() { [ -n "$(find "$1" -maxdepth 1 -type f \( -iname '*.ttf' -o -iname '*.otf' \) 2>/dev/null | head -1)" ]; }
  has_fonts "$d" && { echo skip; exit 0; }
  mkdir -p "$d"; tmp=$(mktemp -d)
  ref=$(printf '%s' "$url" | sed -E 's#^(https?://[^/]+/).*#\1#')
  if [ "$kind" = file ]; then
    curl -fsSL --retry 3 -A "$ua" -e "$ref" -o "$d/$(basename "$url" | sed 's/%5B/_/;s/%5D/_/')" "$url" && echo ok || { echo "FAIL $slug" >&2; echo fail; }
  elif curl -fsSL --retry 3 -A "$ua" -e "$ref" -o "$tmp/p.zip" "$url" && unzip -q -o "$tmp/p.zip" -d "$tmp/x" 2>/dev/null; then
    find "$tmp/x" -type f \( -iname '*.ttf' -o -iname '*.otf' \) -not -path '*__MACOSX*' -exec cp {} "$d/" \;
    has_fonts "$d" && echo ok || { echo "FAIL $slug (no fonts in archive)" >&2; echo fail; }
  else echo "FAIL $slug" >&2; echo fail; fi
  rm -rf "$tmp"
}
export -f fetch_google fetch_extra

R1=$(gfiles | xargs -P "$JOBS" -I{} bash -c 'fetch_google "$@"' _ {} "$DEST" "$BASE")
R2=""
[ -n "$EXTRAS" ] && R2=$(printf '%s\n' "$EXTRAS" | xargs -P 4 -I{} bash -c 'fetch_extra "$@"' _ {} "$DEST" "$UA")
R="$R1
$R2"
OK=$(printf '%s\n' "$R" | grep -c '^ok$' || true)
SKIP=$(printf '%s\n' "$R" | grep -c '^skip$' || true)
FAIL=$(printf '%s\n' "$R" | grep -c '^fail$' || true)
echo "downloaded=$OK already-present=$SKIP failed=$FAIL"
command -v fc-cache >/dev/null && fc-cache -f "$DEST" >/dev/null 2>&1 && echo "font cache refreshed"
echo "Done. Restart DaVinci Resolve / other editors to pick up the fonts."
[ "$FAIL" = 0 ]
exit $?
: <<'__EDITS_DATA__'
__EXTRAS__
open|binggrae-samanco|zip|https://www.bing.co.kr/font/BinggraeSamanco_TTF.zip
open|edu-qld-hand|file|https://fonts.gstatic.com/s/eduqldhand/v3/d6lakaOkTtjy2QhuzWtup1rW3NCQVvjKPjPjngAUeRs.ttf
open|glacial-indifference|zip|https://www.fontsquirrel.com/fonts/download/glacial-indifference
open|love-struck|zip|https://dl.dafont.com/dl/?f=lovestruck
open|marker|zip|https://dl.dafont.com/dl/?f=marker
personal|advercase-font|zip|https://indieground.net/product/indieground-advercasefont-demo.zip
personal|auckland|zip|https://dl.dafont.com/dl/?f=auckland
personal|brown-hunter-vic|zip|https://dl.dafont.com/dl/?f=brown_hunter_vic
personal|chunko-bold|zip|https://www.1001fonts.com/download/chunko-bold-demo.zip
personal|coldia|zip|https://www.1001fonts.com/download/coldia.zip
personal|crucial-noise|zip|https://dl.dafont.com/dl/?f=crucial_noise
personal|desire|zip|https://dl.dafont.com/dl/?f=desire
personal|diagramm|zip|https://dl.dafont.com/dl/?f=diagramm
personal|dk-snippity-snap|zip|https://dl.dafont.com/dl/?f=dk_snippity_snap
personal|emotiq|zip|https://dl.dafont.com/dl/?f=emotiq
personal|infamous|zip|https://dl.dafont.com/dl/?f=infamous
personal|jack-stanislav|zip|https://dl.dafont.com/dl/?f=jack_stanislav
personal|jennie|zip|https://www.1001fonts.com/download/jennie.zip
personal|lucidity-ballpoint|zip|https://dl.dafont.com/dl/?f=lucidity
personal|monigue|zip|https://dl.dafont.com/dl/?f=monigue
personal|monolog|zip|https://dl.dafont.com/dl/?f=monolog
personal|monstera|zip|https://dl.dafont.com/dl/?f=monstera
personal|monteilga|zip|https://dl.dafont.com/dl/?f=monteilga
personal|moon-chief|zip|https://dl.dafont.com/dl/?f=moonchief
personal|nigelina|zip|https://www.1001fonts.com/download/nigelina-demo.zip
personal|pamors|zip|https://dl.dafont.com/dl/?f=pamors
personal|power-grotesk|zip|https://dl.dafont.com/dl/?f=power_grotesk
personal|primal-sailor|zip|https://www.1001fonts.com/download/primal-sailor-demo.zip
personal|stay-dreaming|zip|https://dl.dafont.com/dl/?f=stay_dreaming
personal|sweetheart-sweetheartpersonal|zip|https://dl.dafont.com/dl/?f=sweetheart
personal|thinker|zip|https://dl.dafont.com/dl/?f=thinker
personal|vector-vector-vector-inverse|zip|https://dl.dafont.com/dl/?f=vector
personal|vinpoir|zip|https://www.cufonfonts.com/download/font/vinpoire
__GOOGLE__
apache/luckiestguy/LuckiestGuy-Regular.ttf
apache/robotoslab/RobotoSlab[wght].ttf
apache/rochester/Rochester-Regular.ttf
apache/specialelite/SpecialElite-Regular.ttf
apache/ultra/Ultra-Regular.ttf
ofl/aboreto/Aboreto-Regular.ttf
ofl/aguafinascript/AguafinaScript-Regular.ttf
ofl/akronim/Akronim-Regular.ttf
ofl/albertsans/AlbertSans-Italic[wght].ttf
ofl/albertsans/AlbertSans[wght].ttf
ofl/alkatra/Alkatra[wght].ttf
ofl/alumnisans/AlumniSans-Italic[wght].ttf
ofl/alumnisans/AlumniSans[wght].ttf
ofl/aneklatin/AnekLatin[wdth,wght].ttf
ofl/anton/Anton-Regular.ttf
ofl/archivoblack/ArchivoBlack-Regular.ttf
ofl/arima/Arima[wght].ttf
ofl/asset/Asset-Regular.ttf
ofl/badscript/BadScript-Regular.ttf
ofl/bakbakone/BakbakOne-Regular.ttf
ofl/baloo2/Baloo2[wght].ttf
ofl/balthazar/Balthazar-Regular.ttf
ofl/bangers/Bangers-Regular.ttf
ofl/barrio/Barrio-Regular.ttf
ofl/bebasneue/BebasNeue-Regular.ttf
ofl/bigshotone/BigshotOne-Regular.ttf
ofl/bodonimoda/BodoniModa-Italic[opsz,wght].ttf
ofl/bodonimoda/BodoniModa[opsz,wght].ttf
ofl/bonanovasc/BonaNovaSC-Bold.ttf
ofl/bonanovasc/BonaNovaSC-Italic.ttf
ofl/bonanovasc/BonaNovaSC-Regular.ttf
ofl/bowlbyone/BowlbyOne-Regular.ttf
ofl/bungee/Bungee-Regular.ttf
ofl/catamaran/Catamaran[wght].ttf
ofl/caveat/Caveat[wght].ttf
ofl/chakrapetch/ChakraPetch-Bold.ttf
ofl/chakrapetch/ChakraPetch-BoldItalic.ttf
ofl/chakrapetch/ChakraPetch-ExtraLight.ttf
ofl/chakrapetch/ChakraPetch-ExtraLightItalic.ttf
ofl/chakrapetch/ChakraPetch-Italic.ttf
ofl/chakrapetch/ChakraPetch-Light.ttf
ofl/chakrapetch/ChakraPetch-LightItalic.ttf
ofl/chakrapetch/ChakraPetch-Medium.ttf
ofl/chakrapetch/ChakraPetch-MediumItalic.ttf
ofl/chakrapetch/ChakraPetch-Regular.ttf
ofl/chakrapetch/ChakraPetch-SemiBold.ttf
ofl/chakrapetch/ChakraPetch-SemiBoldItalic.ttf
ofl/chelaone/ChelaOne-Regular.ttf
ofl/cherrybombone/CherryBombOne-Regular.ttf
ofl/chivo/Chivo-Italic[wght].ttf
ofl/chivo/Chivo[wght].ttf
ofl/chonburi/Chonburi-Regular.ttf
ofl/cinzel/Cinzel[wght].ttf
ofl/climatecrisis/ClimateCrisis[YEAR].ttf
ofl/coiny/Coiny-Regular.ttf
ofl/comfortaa/Comfortaa[wght].ttf
ofl/comicrelief/ComicRelief-Bold.ttf
ofl/comicrelief/ComicRelief-Regular.ttf
ofl/cormorant/Cormorant-Italic[wght].ttf
ofl/cormorant/Cormorant[wght].ttf
ofl/cormorantinfant/CormorantInfant-Italic[wght].ttf
ofl/cormorantinfant/CormorantInfant[wght].ttf
ofl/cormorantsc/CormorantSC-Bold.ttf
ofl/cormorantsc/CormorantSC-Light.ttf
ofl/cormorantsc/CormorantSC-Medium.ttf
ofl/cormorantsc/CormorantSC-Regular.ttf
ofl/cormorantsc/CormorantSC-SemiBold.ttf
ofl/creepster/Creepster-Regular.ttf
ofl/crimsontext/CrimsonText-Bold.ttf
ofl/crimsontext/CrimsonText-BoldItalic.ttf
ofl/crimsontext/CrimsonText-Italic.ttf
ofl/crimsontext/CrimsonText-Regular.ttf
ofl/crimsontext/CrimsonText-SemiBold.ttf
ofl/crimsontext/CrimsonText-SemiBoldItalic.ttf
ofl/danfo/Danfo[ELSH].ttf
ofl/delagothicone/DelaGothicOne-Regular.ttf
ofl/dmsans/DMSans-Italic[opsz,wght].ttf
ofl/dmsans/DMSans[opsz,wght].ttf
ofl/dotgothic16/DotGothic16-Regular.ttf
ofl/doto/Doto[ROND,wght].ttf
ofl/drsugiyama/DrSugiyama-Regular.ttf
ofl/ebgaramond/EBGaramond-Italic[wght].ttf
ofl/ebgaramond/EBGaramond[wght].ttf
ofl/engagement/Engagement-Regular.ttf
ofl/epilogue/Epilogue-Italic[wght].ttf
ofl/epilogue/Epilogue[wght].ttf
ofl/ericaone/EricaOne-Regular.ttf
ofl/estonia/Estonia-Regular.ttf
ofl/fjallaone/FjallaOne-Regular.ttf
ofl/fraunces/Fraunces-Italic[SOFT,WONK,opsz,wght].ttf
ofl/fraunces/Fraunces[SOFT,WONK,opsz,wght].ttf
ofl/freckleface/FreckleFace-Regular.ttf
ofl/frijole/Frijole-Regular.ttf
ofl/fruktur/Fruktur-Italic.ttf
ofl/fruktur/Fruktur-Regular.ttf
ofl/galada/Galada-Regular.ttf
ofl/gfsneohellenic/GFSNeohellenic.ttf
ofl/gfsneohellenic/GFSNeohellenicBold.ttf
ofl/gfsneohellenic/GFSNeohellenicBoldItalic.ttf
ofl/gfsneohellenic/GFSNeohellenicItalic.ttf
ofl/giveyouglory/GiveYouGlory.ttf
ofl/glegoo/Glegoo-Bold.ttf
ofl/glegoo/Glegoo-Regular.ttf
ofl/goldman/Goldman-Bold.ttf
ofl/goldman/Goldman-Regular.ttf
ofl/gorditas/Gorditas-Bold.ttf
ofl/gorditas/Gorditas-Regular.ttf
ofl/gravitasone/GravitasOne.ttf
ofl/hanaleifill/HanaleiFill-Regular.ttf
ofl/ibmplexsans/IBMPlexSans-Italic[wdth,wght].ttf
ofl/ibmplexsans/IBMPlexSans[wdth,wght].ttf
ofl/inknutantiqua/InknutAntiqua-Black.ttf
ofl/inknutantiqua/InknutAntiqua-Bold.ttf
ofl/inknutantiqua/InknutAntiqua-ExtraBold.ttf
ofl/inknutantiqua/InknutAntiqua-Light.ttf
ofl/inknutantiqua/InknutAntiqua-Medium.ttf
ofl/inknutantiqua/InknutAntiqua-Regular.ttf
ofl/inknutantiqua/InknutAntiqua-SemiBold.ttf
ofl/instrumentserif/InstrumentSerif-Italic.ttf
ofl/instrumentserif/InstrumentSerif-Regular.ttf
ofl/inter/Inter-Italic[opsz,wght].ttf
ofl/inter/Inter[opsz,wght].ttf
ofl/jetbrainsmono/JetBrainsMono-Italic[wght].ttf
ofl/jetbrainsmono/JetBrainsMono[wght].ttf
ofl/jua/Jua-Regular.ttf
ofl/kalam/Kalam-Bold.ttf
ofl/kalam/Kalam-Light.ttf
ofl/kalam/Kalam-Regular.ttf
ofl/kanit/Kanit-Black.ttf
ofl/kanit/Kanit-BlackItalic.ttf
ofl/kanit/Kanit-Bold.ttf
ofl/kanit/Kanit-BoldItalic.ttf
ofl/kanit/Kanit-ExtraBold.ttf
ofl/kanit/Kanit-ExtraBoldItalic.ttf
ofl/kanit/Kanit-ExtraLight.ttf
ofl/kanit/Kanit-ExtraLightItalic.ttf
ofl/kanit/Kanit-Italic.ttf
ofl/kanit/Kanit-Light.ttf
ofl/kanit/Kanit-LightItalic.ttf
ofl/kanit/Kanit-Medium.ttf
ofl/kanit/Kanit-MediumItalic.ttf
ofl/kanit/Kanit-Regular.ttf
ofl/kanit/Kanit-SemiBold.ttf
ofl/kanit/Kanit-SemiBoldItalic.ttf
ofl/kanit/Kanit-Thin.ttf
ofl/kanit/Kanit-ThinItalic.ttf
ofl/karla/Karla-Italic[wght].ttf
ofl/karla/Karla[wght].ttf
ofl/kavoon/Kavoon-Regular.ttf
ofl/knewave/Knewave-Regular.ttf
ofl/kodemono/KodeMono[ROND,wdth,wght].ttf
ofl/koulen/Koulen-Regular.ttf
ofl/leaguegothic/LeagueGothic[wdth].ttf
ofl/libertinusmath/LibertinusMath-Regular.ttf
ofl/lilyscriptone/LilyScriptOne-Regular.ttf
ofl/limelight/Limelight-Regular.ttf
ofl/lobster/Lobster-Regular.ttf
ofl/lobstertwo/LobsterTwo-Bold.ttf
ofl/lobstertwo/LobsterTwo-BoldItalic.ttf
ofl/lobstertwo/LobsterTwo-Italic.ttf
ofl/lobstertwo/LobsterTwo-Regular.ttf
ofl/lovedbytheking/LovedbytheKing.ttf
ofl/manrope/Manrope[wght].ttf
ofl/mansalva/Mansalva-Regular.ttf
ofl/margarine/Margarine-Regular.ttf
ofl/medievalsharp/MedievalSharp.ttf
ofl/merriweather/Merriweather-Italic[opsz,wdth,wght].ttf
ofl/merriweather/Merriweather[opsz,wdth,wght].ttf
ofl/michroma/Michroma-Regular.ttf
ofl/miniver/Miniver-Regular.ttf
ofl/mitr/Mitr-Bold.ttf
ofl/mitr/Mitr-ExtraLight.ttf
ofl/mitr/Mitr-Light.ttf
ofl/mitr/Mitr-Medium.ttf
ofl/mitr/Mitr-Regular.ttf
ofl/mitr/Mitr-SemiBold.ttf
ofl/mochiypopone/MochiyPopOne-Regular.ttf
ofl/modak/Modak-Regular.ttf
ofl/monoton/Monoton-Regular.ttf
ofl/montserrat/Montserrat-Italic[wght].ttf
ofl/montserrat/Montserrat[wght].ttf
ofl/mrdafoe/MrDafoe-Regular.ttf
ofl/mrssheppards/MrsSheppards-Regular.ttf
ofl/mynerve/Mynerve-Regular.ttf
ofl/norican/Norican-Regular.ttf
ofl/notosans/NotoSans-Italic[wdth,wght].ttf
ofl/notosans/NotoSans[wdth,wght].ttf
ofl/notoserif/NotoSerif-Italic[wdth,wght].ttf
ofl/notoserif/NotoSerif[wdth,wght].ttf
ofl/notoserifdisplay/NotoSerifDisplay-Italic[wdth,wght].ttf
ofl/notoserifdisplay/NotoSerifDisplay[wdth,wght].ttf
ofl/novasquare/NovaSquare.ttf
ofl/nunito/Nunito-Italic[wght].ttf
ofl/nunito/Nunito[wght].ttf
ofl/offside/Offside-Regular.ttf
ofl/oi/Oi-Regular.ttf
ofl/ojuju/Ojuju[wght].ttf
ofl/opensans/OpenSans-Italic[wdth,wght].ttf
ofl/opensans/OpenSans[wdth,wght].ttf
ofl/orbit/Orbit-Regular.ttf
ofl/oregano/Oregano-Italic.ttf
ofl/oregano/Oregano-Regular.ttf
ofl/oswald/Oswald[wght].ttf
ofl/outfit/Outfit[wght].ttf
ofl/pacifico/Pacifico-Regular.ttf
ofl/pangolin/Pangolin-Regular.ttf
ofl/parisienne/Parisienne-Regular.ttf
ofl/patrickhand/PatrickHand-Regular.ttf
ofl/pattaya/Pattaya-Regular.ttf
ofl/paytoneone/PaytoneOne-Regular.ttf
ofl/peralta/Peralta-Regular.ttf
ofl/petitformalscript/PetitFormalScript-Regular.ttf
ofl/pirataone/PirataOne-Regular.ttf
ofl/pixelifysans/PixelifySans[wght].ttf
ofl/playfair/Playfair-Italic[opsz,wdth,wght].ttf
ofl/playfair/Playfair[opsz,wdth,wght].ttf
ofl/playfairdisplay/PlayfairDisplay-Italic[wght].ttf
ofl/playfairdisplay/PlayfairDisplay[wght].ttf
ofl/playpensans/PlaypenSans[wght].ttf
ofl/plusjakartasans/PlusJakartaSans-Italic[wght].ttf
ofl/plusjakartasans/PlusJakartaSans[wght].ttf
ofl/poppins/Poppins-Black.ttf
ofl/poppins/Poppins-BlackItalic.ttf
ofl/poppins/Poppins-Bold.ttf
ofl/poppins/Poppins-BoldItalic.ttf
ofl/poppins/Poppins-ExtraBold.ttf
ofl/poppins/Poppins-ExtraBoldItalic.ttf
ofl/poppins/Poppins-ExtraLight.ttf
ofl/poppins/Poppins-ExtraLightItalic.ttf
ofl/poppins/Poppins-Italic.ttf
ofl/poppins/Poppins-Light.ttf
ofl/poppins/Poppins-LightItalic.ttf
ofl/poppins/Poppins-Medium.ttf
ofl/poppins/Poppins-MediumItalic.ttf
ofl/poppins/Poppins-Regular.ttf
ofl/poppins/Poppins-SemiBold.ttf
ofl/poppins/Poppins-SemiBoldItalic.ttf
ofl/poppins/Poppins-Thin.ttf
ofl/poppins/Poppins-ThinItalic.ttf
ofl/praise/Praise-Regular.ttf
ofl/pressstart2p/PressStart2P-Regular.ttf
ofl/prompt/Prompt-Black.ttf
ofl/prompt/Prompt-BlackItalic.ttf
ofl/prompt/Prompt-Bold.ttf
ofl/prompt/Prompt-BoldItalic.ttf
ofl/prompt/Prompt-ExtraBold.ttf
ofl/prompt/Prompt-ExtraBoldItalic.ttf
ofl/prompt/Prompt-ExtraLight.ttf
ofl/prompt/Prompt-ExtraLightItalic.ttf
ofl/prompt/Prompt-Italic.ttf
ofl/prompt/Prompt-Light.ttf
ofl/prompt/Prompt-LightItalic.ttf
ofl/prompt/Prompt-Medium.ttf
ofl/prompt/Prompt-MediumItalic.ttf
ofl/prompt/Prompt-Regular.ttf
ofl/prompt/Prompt-SemiBold.ttf
ofl/prompt/Prompt-SemiBoldItalic.ttf
ofl/prompt/Prompt-Thin.ttf
ofl/prompt/Prompt-ThinItalic.ttf
ofl/ptsans/PT_Sans-Web-Bold.ttf
ofl/ptsans/PT_Sans-Web-BoldItalic.ttf
ofl/ptsans/PT_Sans-Web-Italic.ttf
ofl/ptsans/PT_Sans-Web-Regular.ttf
ofl/quicksand/Quicksand[wght].ttf
ofl/racingsansone/RacingSansOne-Regular.ttf
ofl/rajdhani/Rajdhani-Bold.ttf
ofl/rajdhani/Rajdhani-Light.ttf
ofl/rajdhani/Rajdhani-Medium.ttf
ofl/rajdhani/Rajdhani-Regular.ttf
ofl/rajdhani/Rajdhani-SemiBold.ttf
ofl/raleway/Raleway-Italic[wght].ttf
ofl/raleway/Raleway[wght].ttf
ofl/reggaeone/ReggaeOne-Regular.ttf
ofl/rethinksans/RethinkSans-Italic[wght].ttf
ofl/rethinksans/RethinkSans[wght].ttf
ofl/rhodiumlibre/RhodiumLibre-Regular.ttf
ofl/ribeye/Ribeye-Regular.ttf
ofl/roadrage/RoadRage-Regular.ttf
ofl/roboto/Roboto-Italic[wdth,wght].ttf
ofl/roboto/Roboto[wdth,wght].ttf
ofl/robotocondensed/RobotoCondensed-Italic[wght].ttf
ofl/robotocondensed/RobotoCondensed[wght].ttf
ofl/robotomono/RobotoMono-Italic[wght].ttf
ofl/robotomono/RobotoMono[wght].ttf
ofl/robotoserif/RobotoSerif-Italic[GRAD,opsz,wdth,wght].ttf
ofl/robotoserif/RobotoSerif[GRAD,opsz,wdth,wght].ttf
ofl/rocknrollone/RocknRollOne-Regular.ttf
ofl/romanesco/Romanesco-Regular.ttf
ofl/rosarivo/Rosarivo-Italic.ttf
ofl/rosarivo/Rosarivo-Regular.ttf
ofl/rozhaone/RozhaOne-Regular.ttf
ofl/rubik/Rubik-Italic[wght].ttf
ofl/rubik/Rubik[wght].ttf
ofl/rubikdirt/RubikDirt-Regular.ttf
ofl/sacramento/Sacramento-Regular.ttf
ofl/sancreek/Sancreek-Regular.ttf
ofl/sarina/Sarina-Regular.ttf
ofl/sendflowers/SendFlowers-Regular.ttf
ofl/seymourone/SeymourOne-Regular.ttf
ofl/shadowsintolight/ShadowsIntoLight.ttf
ofl/shantellsans/ShantellSans-Italic[BNCE,INFM,SPAC,wght].ttf
ofl/shantellsans/ShantellSans[BNCE,INFM,SPAC,wght].ttf
ofl/shrikhand/Shrikhand-Regular.ttf
ofl/silkscreen/Silkscreen-Bold.ttf
ofl/silkscreen/Silkscreen-Regular.ttf
ofl/slabo27px/Slabo27px-Regular.ttf
ofl/smoochsans/SmoochSans[wght].ttf
ofl/sofia/Sofia-Regular.ttf
ofl/sono/Sono[MONO,wght].ttf
ofl/sora/Sora[wght].ttf
ofl/spacegrotesk/SpaceGrotesk[wght].ttf
ofl/specialgothicexpandedone/SpecialGothicExpandedOne-Regular.ttf
ofl/strong/Strong-Regular.ttf
ofl/syne/Syne[wght].ttf
ofl/tacone/TacOne-Regular.ttf
ofl/teko/Teko[wght].ttf
ofl/tektur/Tektur[wdth,wght].ttf
ofl/texturina/Texturina-Italic[opsz,wght].ttf
ofl/texturina/Texturina[opsz,wght].ttf
ofl/unbounded/Unbounded[wght].ttf
ofl/uncialantiqua/UncialAntiqua-Regular.ttf
ofl/vesperlibre/VesperLibre-Bold.ttf
ofl/vesperlibre/VesperLibre-Heavy.ttf
ofl/vesperlibre/VesperLibre-Medium.ttf
ofl/vesperlibre/VesperLibre-Regular.ttf
ofl/vinasans/VinaSans-Regular.ttf
ofl/vt323/VT323-Regular.ttf
ofl/yatraone/YatraOne-Regular.ttf
ofl/yesteryear/Yesteryear-Regular.ttf
ofl/ysabeau/Ysabeau-Italic[wght].ttf
ofl/ysabeau/Ysabeau[wght].ttf
ofl/zendots/ZenDots-Regular.ttf
ufl/ubuntu/Ubuntu-Bold.ttf
ufl/ubuntu/Ubuntu-BoldItalic.ttf
ufl/ubuntu/Ubuntu-Italic.ttf
ufl/ubuntu/Ubuntu-Light.ttf
ufl/ubuntu/Ubuntu-LightItalic.ttf
ufl/ubuntu/Ubuntu-Medium.ttf
ufl/ubuntu/Ubuntu-MediumItalic.ttf
ufl/ubuntu/Ubuntu-Regular.ttf
ufl/ubuntucondensed/UbuntuCondensed-Regular.ttf
__SUBS__
apache/chewy/Chewy-Regular.ttf
apache/permanentmarker/PermanentMarker-Regular.ttf
apache/syncopate/Syncopate-Bold.ttf
apache/syncopate/Syncopate-Regular.ttf
apache/yellowtail/Yellowtail-Regular.ttf
ofl/alfaslabone/AlfaSlabOne-Regular.ttf
ofl/almendradisplay/AlmendraDisplay-Regular.ttf
ofl/amaticsc/AmaticSC-Bold.ttf
ofl/amaticsc/AmaticSC-Regular.ttf
ofl/barlowcondensed/BarlowCondensed-Black.ttf
ofl/barlowcondensed/BarlowCondensed-BlackItalic.ttf
ofl/barlowcondensed/BarlowCondensed-Bold.ttf
ofl/barlowcondensed/BarlowCondensed-BoldItalic.ttf
ofl/barlowcondensed/BarlowCondensed-ExtraBold.ttf
ofl/barlowcondensed/BarlowCondensed-ExtraBoldItalic.ttf
ofl/barlowcondensed/BarlowCondensed-ExtraLight.ttf
ofl/barlowcondensed/BarlowCondensed-ExtraLightItalic.ttf
ofl/barlowcondensed/BarlowCondensed-Italic.ttf
ofl/barlowcondensed/BarlowCondensed-Light.ttf
ofl/barlowcondensed/BarlowCondensed-LightItalic.ttf
ofl/barlowcondensed/BarlowCondensed-Medium.ttf
ofl/barlowcondensed/BarlowCondensed-MediumItalic.ttf
ofl/barlowcondensed/BarlowCondensed-Regular.ttf
ofl/barlowcondensed/BarlowCondensed-SemiBold.ttf
ofl/barlowcondensed/BarlowCondensed-SemiBoldItalic.ttf
ofl/barlowcondensed/BarlowCondensed-Thin.ttf
ofl/barlowcondensed/BarlowCondensed-ThinItalic.ttf
ofl/bellefair/Bellefair-Regular.ttf
ofl/blackopsone/BlackOpsOne-Regular.ttf
ofl/boogaloo/Boogaloo-Regular.ttf
ofl/bungeeinline/BungeeInline-Regular.ttf
ofl/caveatbrush/CaveatBrush-Regular.ttf
ofl/chango/Chango-Regular.ttf
ofl/cinzeldecorative/CinzelDecorative-Black.ttf
ofl/cinzeldecorative/CinzelDecorative-Bold.ttf
ofl/cinzeldecorative/CinzelDecorative-Regular.ttf
ofl/dmserifdisplay/DMSerifDisplay-Italic.ttf
ofl/dmserifdisplay/DMSerifDisplay-Regular.ttf
ofl/figtree/Figtree-Italic[wght].ttf
ofl/figtree/Figtree[wght].ttf
ofl/fredoka/Fredoka[wdth,wght].ttf
ofl/gildadisplay/GildaDisplay-Regular.ttf
ofl/greatvibes/GreatVibes-Regular.ttf
ofl/herrvonmuellerhoff/HerrVonMuellerhoff-Regular.ttf
ofl/italiana/Italiana-Regular.ttf
ofl/italianno/Italianno-Regular.ttf
ofl/kaushanscript/KaushanScript-Regular.ttf
ofl/lilitaone/LilitaOne-Regular.ttf
ofl/londrinaoutline/LondrinaOutline-Regular.ttf
ofl/marcellus/Marcellus-Regular.ttf
ofl/mrssaintdelafield/MrsSaintDelafield-Regular.ttf
ofl/nothingyoucoulddo/NothingYouCouldDo.ttf
ofl/pinyonscript/PinyonScript-Regular.ttf
ofl/playball/Playball-Regular.ttf
ofl/poiretone/PoiretOne-Regular.ttf
ofl/rammettoone/RammettoOne-Regular.ttf
ofl/reeniebeanie/ReenieBeanie.ttf
ofl/rubikdistressed/RubikDistressed-Regular.ttf
ofl/rubikglitch/RubikGlitch-Regular.ttf
ofl/rubikmonoone/RubikMonoOne-Regular.ttf
ofl/russoone/RussoOne-Regular.ttf
ofl/sigmar/Sigmar-Regular.ttf
ofl/sniglet/Sniglet-ExtraBold.ttf
ofl/sniglet/Sniglet-Regular.ttf
ofl/spacemono/SpaceMono-Bold.ttf
ofl/spacemono/SpaceMono-BoldItalic.ttf
ofl/spacemono/SpaceMono-Italic.ttf
ofl/spacemono/SpaceMono-Regular.ttf
ofl/staatliches/Staatliches-Regular.ttf
ofl/titanone/TitanOne-Regular.ttf
ofl/unifrakturcook/UnifrakturCook-Bold.ttf
ofl/unifrakturmaguntia/UnifrakturMaguntia-Book.ttf

__USELESS__
# kind|regex  (case-insensitive, matched against the font family name and the file name)
# --- symbol / dingbat / ornament / math-symbol fonts: never useful for UI, documents or video text
symbol|wingdings?
symbol|webdings?
symbol|zapf ?dingbats?
symbol|\bdingbats?\b
symbol|marlett
symbol|\bmt extra\b
symbol|ms outlook
symbol|bookshelf symbol
symbol|opensymbol
symbol|\bapple braille\b
symbol|bodoni ornaments
symbol|hoefler text ornaments
symbol|stix(int|siz|nonuni|var)|stix two math
symbol|^symbol$|^symbol\b.*(regular|std)?$
# --- script-only families: no useful Latin for Instagram / video text
script|devanagari|itf devanagari
script|bangla|bengali
script|gujarati
script|gurmukhi
script|kannada
script|malayalam
script|oriya|odia
script|sinhala
script|tamil
script|telugu
script|\bthai\b|\bkhmer\b|\blao\b|myanmar|tibetan|ethiopic|kokonor
script|mshtakan|armenian|georgian
script|diwan (kufi|thuluth)|baghdad|farah|nadeem|euphemia
script|\b(cjk|sc|tc|hk|jp|kr)\b
script|gothic a1|nanum|kosugi|zen (antique|kaku|kurenaido|old)|mincho|hiragino|\bming\b|simsun|simhei|batang|gulim|malgun|meiryo|yu gothic
script|lohit
__EDITS_DATA__
