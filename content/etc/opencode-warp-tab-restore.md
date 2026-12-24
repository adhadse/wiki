# Restore opencode sessions in Warp tabs after a restart

After a reboot, Warp can bring back your windows, tabs and panes (in their old directories), but **not the programs that were running in them**. So every opencode tab comes back as an empty shell and you have to reopen each session by hand.

This setup makes each restored tab reopen the **exact opencode session it had**, including several sessions in the same directory and sessions you switched to with `/new` or `/sessions`.

## How it works

- `oc` starts opencode with `opencode -s <id>`. It picks the session ID itself (`-s` creates the session if it does not exist yet), so the shell always knows which session a tab is running.
- While opencode runs, the tab keeps a small JSON file in `~/.local/state/opencode-tabs/` with its directory, session ID, shell PID and boot ID.
- A **normal quit** (exit code `0`) deletes that file. A **reboot or kill** leaves it behind (opencode exits with `143`, or the shell dies with it).
- When Warp restores a tab, the new shell waits until Warp has finished bootstrapping, then looks for a leftover file for its directory, **claims** it (atomic `mv`, so two tabs never take the same one) and **types `oc ses_…` into the prompt for you**.
- A file belonging to a tab that is still alive in the current boot is never claimed, so opening a new tab in a busy directory does not steal a session.
- A small TUI plugin keeps the file pointing at the session currently on screen, so `/new` and `/sessions` are remembered.

!!! note "Why not `opencode --continue`?"
    `--continue` resumes the *last* session of a directory. With two tabs in one directory both would open the same session, and sessions you created with `/new` would be lost.

## Requirements

- zsh, `jq`, `openssl` (Linux and macOS)
- opencode **V2** (the plugin uses the V2 TUI plugin API; V1 plugins will not load)
- Warp with **Settings → Features → Session → Restore windows, tabs, and panes on startup** enabled

## Install

One command. It is safe to re-run and makes a one-time backup (`*.bak.pre-oc-tabs`) of each file it edits.

```bash
curl -fsSL https://wiki.adhadse.com/assets/files/install-opencode-tab-restore.sh | bash
```

```bash
bash install-opencode-tab-restore.sh --dry-run      # show what would change
bash install-opencode-tab-restore.sh --uninstall    # undo everything
```

What it changes:

| File | Change |
| --- | --- |
| `~/.config/opencode/tab-restore/` | Writes `oc-tabs.zsh` and the `tab-tracker` plugin |
| `~/.zshrc` (or `$ZDOTDIR/.zshrc`) | Appends one marked block that sources `oc-tabs.zsh` (last, so opencode is already on `PATH`) |
| `~/.config/opencode/cli.json` | Adds the plugin path to `plugins`. If the file has comments it refuses and changes nothing |

Needs `jq`, `openssl` and `zsh`. Open a new terminal afterwards and start opencode with `oc`.

Options: `--zshrc FILE`, `--cli-json FILE`.

Without the plugin everything still works, but a tab restores the session it **started** with, not one you switched to later.

### Manual install

If you prefer to do it by hand, these are the two files the installer writes.

#### 1. Shell part

Save as `~/.config/opencode/tab-restore/oc-tabs.zsh`:

```zsh
# oc-tabs.zsh: restore opencode sessions per Warp tab after a restart.
# Source this from ~/.zshrc.  Requires: jq, openssl.
#
#   oc            start opencode in this tab with a new, tracked session
#   oc DIR        same, opening DIR
#   oc ses_XXXX   open a specific session, tracked
#   oc <anything else>   passed straight to opencode (oc pair --remote, oc run ..., oc mcp ...)
#
# Each running tracked `oc` writes a small JSON file (cwd, session id, shell pid, boot id).
# A normal quit (exit code 0) deletes it; a kill/reboot leaves it behind.
# When Warp restores a tab, the new shell claims one leftover file for its cwd and
# resumes that exact session. Several tabs in one directory each claim a different one.
#
# The resume is typed into the prompt as `oc ses_...` once Warp has finished bootstrapping.
# It must never run during shell startup: Warp types its own bootstrap script into the shell
# at that point, and a full-screen app there swallows it (tab looks stuck, can't type).
# Warp also does its `cd` to the restored directory during that bootstrap, so cwd is only
# reliable afterwards.

export OC_TAB_DIR="${OC_TAB_DIR:-$HOME/.local/state/opencode-tabs}"

_oc_boot_id() {   # changes on every reboot (Linux and macOS)
  if [[ -r /proc/sys/kernel/random/boot_id ]]; then cat /proc/sys/kernel/random/boot_id
  else sysctl -n kern.boottime 2>/dev/null | cksum | cut -d' ' -f1; fi
}

_oc_run() {   # $1 = session id, $2 = directory or "", rest = extra opencode args
  local id=$1 dir=$2; shift 2
  mkdir -p "$OC_TAB_DIR"
  export OC_TAB_FILE="$OC_TAB_DIR/$$-$RANDOM.json"
  jq -nc --arg cwd "$PWD" --arg sid "$id" --arg dir "$dir" --argjson pid $$ --arg boot "$(_oc_boot_id)" \
    '{cwd:$cwd, sessionID:$sid, pid:$pid, boot:$boot} + (if $dir == "" then {} else {dir:$dir} end)' > "$OC_TAB_FILE"
  opencode -s "$id" ${dir:+"$dir"} "$@"
  local rc=$?
  [[ $rc -eq 0 ]] && rm -f "$OC_TAB_FILE"
  unset OC_TAB_FILE
  return $rc
}

oc() {
  case $1 in
    # you chose the session yourself, or only want info: don't interfere
    -h|--help|-v|--version|--completions|--wizard|-s|--session|-c|--continue) opencode "$@"; return ;;
    ses_*) local id=$1 d=""; shift
           [[ -n $1 && $1 != -* && -d $1 ]] && { d=${1:a}; shift }
           _oc_run "$id" "$d" "$@"; return ;;
  esac
  if [[ -n $1 && $1 != -* ]]; then
    if [[ -d $1 ]]; then local d=${1:a}; shift; _oc_run "ses_$(openssl rand -hex 13)" "$d" "$@"
    else opencode "$@"          # a subcommand (pair, run, session, mcp, ...)
    fi
  else
    _oc_run "ses_$(openssl rand -hex 13)" "" "$@"
  fi
}

_oc_claim() {   # claim a leftover entry for $PWD -> sets _oc_sid, _oc_dir. Returns 1 if none.
  [[ -d $OC_TAB_DIR ]] || return 1
  find "$OC_TAB_DIR" -name '*.json*' -mtime +3 -delete 2>/dev/null
  local f cwd pid boot
  for f in "$OC_TAB_DIR"/*.json(N); do
    cwd=$(jq -r '.cwd' "$f" 2>/dev/null) || continue
    [[ $cwd == "$PWD" ]] || continue
    pid=$(jq -r '.pid' "$f"); boot=$(jq -r '.boot' "$f")
    # still owned by a live tab of this boot? then it is not ours to take
    [[ $boot == "$(_oc_boot_id)" ]] && kill -0 "$pid" 2>/dev/null && continue
    mv "$f" "$f.claimed" 2>/dev/null || continue   # atomic: two tabs can't claim the same one
    _oc_sid=$(jq -r '.sessionID' "$f.claimed"); _oc_dir=$(jq -r '.dir // empty' "$f.claimed")
    rm -f "$f.claimed"
    return 0
  done
  return 1
}

oc_restore() {   # manual / immediate form of the automatic restore
  _oc_claim || return 0
  _oc_run "$_oc_sid" "$_oc_dir"
}

# ---- automatic restore, deferred to the first prompt after Warp's bootstrap ----
# zle-line-init fires every time the prompt is ready for input. Until Warp has set
# WARP_BOOTSTRAPPED we do nothing; then we type the resume command into the prompt once.
_oc_line_init() {
  [[ $TERM_PROGRAM == WarpTerminal && -z $WARP_BOOTSTRAPPED ]] && return
  add-zle-hook-widget -d line-init _oc_line_init     # one shot
  [[ -n $BUFFER ]] && return                         # never clobber something you are typing
  _oc_claim || return
  BUFFER="oc ${(q)_oc_sid}${_oc_dir:+ ${(q)_oc_dir}}"  # exactly what you would type
  zle accept-line
}

if [[ -o interactive && $TERM_PROGRAM == WarpTerminal && -z $OC_NO_RESTORE ]]; then
  autoload -Uz add-zle-hook-widget
  add-zle-hook-widget line-init _oc_line_init
fi
```

Source it in `~/.zshrc`, **after** opencode is on your `PATH`:

```zsh
export PATH=$HOME/.opencode/bin:$PATH
source ~/.config/opencode/tab-restore/oc-tabs.zsh
```

#### 2. Plugin part (tracks `/new` and `/sessions`)

Save as `~/.config/opencode/tab-restore/tab-tracker/tui.ts`:

```ts
import { Plugin } from "@opencode/plugin/tui"
import { readFileSync, writeFileSync } from "node:fs"

// Keeps this tab's tracking file pointing at the session currently on screen,
// so switching with /sessions or /new is remembered too.
export default Plugin.define({
  id: "tab-tracker",
  setup(context) {
    const file = process.env.OC_TAB_FILE
    if (!file) return
    let last = ""
    const tick = () => {
      const route = context.ui.router.current() as { type?: string; sessionID?: string } | undefined
      const id = route?.type === "session" ? route.sessionID : undefined
      if (!id || id === last) return
      try {
        const data = JSON.parse(readFileSync(file, "utf8"))
        data.sessionID = id
        writeFileSync(file, JSON.stringify(data) + "\n")
        last = id
      } catch {}
    }
    const timer = setInterval(tick, 1000)
    return () => clearInterval(timer)
  },
})
```

Add the directory to `plugins` in `~/.config/opencode/cli.json`:

```json
{
  "plugins": [
    "/home/YOU/.config/opencode/tab-restore/tab-tracker"
  ]
}
```

## Use

| Command | Effect |
| --- | --- |
| `oc` | Start opencode in this tab with a new, tracked session |
| `oc DIR` | Same, opening `DIR` |
| `oc ses_xxxx` | Open a specific existing session, tracked |
| `oc pair --remote`, `oc run …`, `oc session list`, `oc mcp …`, `oc --help` | Passed straight to `opencode`, nothing tracked |
| `oc -c` / `oc -s <id>` | You chose the session yourself: passed through, untracked |
| `opencode` | Untracked: this tab will **not** come back after a restart |
| quit opencode normally | Tab is forgotten (comes back as a plain shell) |

!!! warning "Empty sessions"
    opencode only saves a session once you send the first prompt. A restored tab whose session never got a prompt simply opens a fresh, empty session.

## Troubleshooting

### A restored tab opens the session but I can't type, or Warp says the shell is slow to start

Fixed in the current version. The earlier version started opencode from inside `.zshrc`. Warp does not use your rc files to set itself up: right after a shell starts it **types its own bootstrap script into the shell** and waits for it to finish (`Bootstrapping failed for shell "zsh"` / `bootstrap slow toast` in `~/.local/state/warp-terminal/warp.log` is what that looks like). A full-screen opencode running at that moment swallows the script, so Warp never finishes and its input stays broken. Warp also only does its `cd` into the restored directory during that bootstrap, so the directory was sometimes wrong too.

The current version never runs anything during startup. It waits until Warp sets `WARP_BOOTSTRAPPED`, and only then types `oc ses_…` at the first ready prompt (a `zle-line-init` hook), so Warp sees a normal command. Re-run the installer to update.

If a tab ever misbehaves, `OC_NO_RESTORE=1 zsh` starts a shell without auto-restore.

### `oc pair --remote` (or `oc run`, `oc mcp`, …) starts a normal session instead

Fixed: early versions put `-s <new id>` in front of everything, turning `oc pair --remote` into `opencode -s ses_… pair --remote`. Anything that is not a bare `oc`, a directory, a flag, or a `ses_…` id is now handed to `opencode` unchanged.

## Settings

| Variable | Effect |
| --- | --- |
| `OC_TAB_DIR` | Where tracking files live (default `~/.local/state/opencode-tabs`) |
| `OC_NO_RESTORE=1` | Source the file without auto-restoring in this shell |

Tracking files older than 3 days are deleted automatically. (A tab you close by hand also leaves a file behind, because closing it looks like a kill; this keeps such leftovers from coming back weeks later.)

The installer was also tested against copies of a real `.zshrc` and `cli.json`: install, re-run and `--uninstall` leave both files byte-identical to the originals, a machine with neither file works, and a `cli.json` with comments is refused before anything is written.

## How this was verified

Tested in an isolated, headless GNOME 51 session (own `HOME`, D-Bus and opencode service), using Ptyxis as the terminal because it has the same *restore tabs and directories, but not processes* behaviour as Warp.

Seven tabs: four live sessions in one directory (one switched with `/new`), one in a second directory, one tab where opencode was quit normally, and one plain shell. The terminal was shut down, the whole session hard-killed, a fresh session started, and the terminal opened with nothing else done:

| | Result |
| --- | --- |
| Live sessions | all 5 came back with the **same session IDs** in the right directories |
| Session from before `/new` | not resumed (the newer one was) |
| Clean-quit tab and plain shell | stayed plain shells |
| Duplicates | none |
| New tab in a directory with live sessions | no session stolen |

### macOS

Also tested on macOS 27 (Apple Silicon) with real opencode v2.4.2 and the stock bash 3.2 / BSD tools:

| Check | Result |
| --- | --- |
| `oc` starts `opencode -s <id>` and records it | passed |
| Terminal hang-up (what a reboot does) | process gone, tracking file kept |
| New shell in the same directory | resumed the **same** session id with nothing typed |
| Clean quit | tracking file deleted |
| Installer: dry-run, re-run, `--uninstall` on copies of a real `.zshrc` / `cli.json` | no-op, idempotent, byte-identical restore |
| Restore, passthrough and directory logic (26 checks incl. live tab not stolen, previous-boot file claimed, `oc pair --remote` passthrough) | all passed on Linux and macOS |
| Warp-style startup timeline (nothing runs in `.zshrc`; after bootstrap exactly one `oc ses_…` is typed, in the right directory; no re-fire; other terminals untouched), zsh 5.9 | passed |

!!! note "macOS fix"
    Early versions checked tab liveness through `/proc`, which does not exist on macOS, so a new tab could take over a live session there. The script now uses `kill -0` for liveness and `kern.boottime` for the boot id. Re-run the installer to update.

### Warp's bootstrap timing

Warp's zsh integration was read from the Warp binary (it types a bootstrap script into the shell, sets `WARP_BOOTSTRAPPED=1` at the end, and does its `cd` during it), and the restore was re-tested against that timeline with real opencode: nothing starts during shell startup, the same session resumes after the simulated bootstrap, its earlier conversation is shown, and typing into it works.

!!! warning "Not run inside Warp's own GUI"
    Warp's first-run flow requires signing in, so Warp itself could not be driven in the sandbox. Everything Warp-specific above is simulated from its documented/shipped bootstrap behaviour and your own Warp logs. Ptyxis, the stand-in terminal for the earlier restart test, starts restored tabs lazily, when first selected; if Warp does the same, background tabs resume as you visit them.

## Notes

- The `TERM_PROGRAM == WarpTerminal` check keeps auto-restore from firing in other terminals (VS Code, plain tty). To use it elsewhere, change the `if` at the bottom of `oc-tabs.zsh` (and the first line of `_oc_line_init`).
- opencode V2 also has its own in-TUI session tabs (`tabs` in `cli.json`), which are separate from this.
