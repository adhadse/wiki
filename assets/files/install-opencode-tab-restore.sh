#!/usr/bin/env bash
# Install / remove "opencode session restore for Warp tabs".
# Docs: https://wiki.adhadse.com/etc/opencode-warp-tab-restore/
#
#   curl -fsSL https://wiki.adhadse.com/assets/files/install-opencode-tab-restore.sh | bash
#   bash install-opencode-tab-restore.sh --dry-run      # show what would change
#   bash install-opencode-tab-restore.sh --uninstall    # undo everything
#
# Safe to re-run. Changes: writes files under ~/.config/opencode/tab-restore/,
# adds one marked block to your .zshrc, adds one plugin path to opencode's cli.json.
# Backups (*.bak.pre-oc-tabs) are made once, before the first change.
set -euo pipefail

MODE=install DRY=0
ZSHRC="" CLIJSON=""
while [ $# -gt 0 ]; do
  case "$1" in
    --uninstall) MODE=uninstall ;;
    --dry-run) DRY=1 ;;
    --zshrc) ZSHRC=$2; shift ;;
    --cli-json) CLIJSON=$2; shift ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

CONF="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
DEST="$CONF/tab-restore"
PLUGIN="$DEST/tab-tracker"
ZSHRC="${ZSHRC:-${ZDOTDIR:-$HOME}/.zshrc}"
CLIJSON="${CLIJSON:-$CONF/cli.json}"
STATE="${OC_TAB_DIR:-$HOME/.local/state/opencode-tabs}"
BEGIN="# >>> opencode tab restore >>>"
END="# <<< opencode tab restore <<<"

say()  { printf '%s\n' "$*"; }
run()  { if [ "$DRY" = 1 ]; then say "  [dry-run] $*"; else "$@"; fi; }
backup() { [ -f "$1" ] && [ ! -f "$1.bak.pre-oc-tabs" ] && run cp "$1" "$1.bak.pre-oc-tabs" || true; }

has_block() { [ -f "$ZSHRC" ] && grep -qF "$BEGIN" "$ZSHRC"; }

remove_block() {
  has_block || return 0
  backup "$ZSHRC"
  say "- removing block from $ZSHRC"
  [ "$DRY" = 1 ] || { local t; t=$(mktemp); awk -v b="$BEGIN" -v e="$END" 's{if($0==e)s=0;next} pend{if($0!=b)print "";pend=0} $0==""{pend=1;next} $0==b{s=1;next} {print} END{if(pend)print ""}' "$ZSHRC" > "$t" && cat "$t" > "$ZSHRC"; rm -f "$t"; }
}

if [ "$MODE" = uninstall ]; then
  say "Uninstalling opencode tab restore"
  remove_block
  if [ -f "$CLIJSON" ] && grep -qF "$PLUGIN" "$CLIJSON"; then
    backup "$CLIJSON"; say "- removing plugin from $CLIJSON"
    [ "$DRY" = 1 ] || { t=$(mktemp); jq --arg p "$PLUGIN" '.plugins |= ((. // []) | map(select(. != $p)))' "$CLIJSON" > "$t" && cat "$t" > "$CLIJSON"; rm -f "$t"; }
  fi
  [ -d "$DEST" ] && { say "- removing $DEST"; run rm -rf "$DEST"; }
  [ -d "$STATE" ] && { say "- removing tracking files in $STATE"; run rm -rf "$STATE"; }
  say "Done. Open a new terminal."
  exit 0
fi

# ---- install ----
missing=""; for c in jq openssl zsh; do command -v "$c" >/dev/null || missing="$missing $c"; done
[ -z "$missing" ] || { echo "missing required tools:$missing" >&2; exit 1; }
if [ -f "$CLIJSON" ] && ! jq empty "$CLIJSON" 2>/dev/null; then
  echo "$CLIJSON is not plain JSON (comments?). Nothing changed. Add \"$PLUGIN\" to \"plugins\" by hand and re-run with --cli-json /dev/null" >&2; exit 1
fi
command -v opencode >/dev/null || [ -x "$HOME/.opencode/bin/opencode" ] || zsh -lic 'command -v opencode' >/dev/null 2>&1 || say "! opencode not found on PATH (it must be on PATH when your shell starts)"

say "Installing opencode tab restore"
say "- writing $DEST"
run mkdir -p "$PLUGIN"
if [ "$DRY" = 0 ]; then
cat > "$DEST/oc-tabs.zsh" <<'OC_TAB_EOF'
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
OC_TAB_EOF
cat > "$PLUGIN/tui.ts" <<'OC_TAB_EOF'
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
OC_TAB_EOF
fi

if has_block; then
  say "- $ZSHRC already has the block (left as is)"
else
  backup "$ZSHRC"
  say "- adding block to $ZSHRC"
  if [ "$DRY" = 0 ]; then
    touch "$ZSHRC"
    {
      printf '\n%s\n' "$BEGIN"
      printf '%s\n' '# Sourced last so opencode is already on PATH. Remove with install script --uninstall.'
      printf 'source "%s/oc-tabs.zsh"\n' "$DEST"
      printf '%s\n' "$END"
    } >> "$ZSHRC"
  fi
fi

if [ -f "$CLIJSON" ] && jq -e --arg p "$PLUGIN" '(.plugins // []) | index($p)' "$CLIJSON" >/dev/null 2>&1; then
  say "- $CLIJSON already lists the plugin"
else
  say "- adding plugin to $CLIJSON"
  if [ "$DRY" = 0 ]; then
    mkdir -p "$(dirname "$CLIJSON")"
    [ -f "$CLIJSON" ] || echo '{"$schema":"https://opencode.ai/v2/cli.json"}' > "$CLIJSON"
    jq empty "$CLIJSON" 2>/dev/null || { echo "$CLIJSON is not plain JSON (comments?). Add \"$PLUGIN\" to \"plugins\" by hand." >&2; exit 1; }
    backup "$CLIJSON"
    t=$(mktemp); jq --arg p "$PLUGIN" '.plugins = ((.plugins // []) + [$p])' "$CLIJSON" > "$t" && cat "$t" > "$CLIJSON"; rm -f "$t"
  fi
fi

say ""
say "Done. Open a new terminal, then start opencode with:  oc"
say "(plain 'opencode' tabs are not tracked)"
