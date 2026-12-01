# shellcheck shell=bash
# Shared helpers, sourced by the scripts in the repository root.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Optional personal settings (git-ignored). See config.example.
# shellcheck source=/dev/null
[ -f "$ROOT/config.local" ] && . "$ROOT/config.local"

ADB="${ADB:-$(command -v adb || true)}"
FIRETV_HOST="${FIRETV_HOST:-}"
DRY_RUN="${DRY_RUN:-0}"

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
log() { printf '%s\n' "$*"; }

[ -n "$ADB" ] && [ -x "$ADB" ] || die "adb not found. Install Android platform-tools (https://developer.android.com/tools/releases/platform-tools) or set ADB=/path/to/adb in config.local"

# Run a command on the TV.
# -n stops adb from reading this script's stdin, which would otherwise
# swallow the rest of any `while read` loop after the first iteration.
# Never fails: callers inspect the output instead.
tv() { { "$ADB" shell -n "$@" 2>&1 || true; } | tr -d '\r'; }

# Connect to the TV given as $1 (or FIRETV_HOST); falls back to the only
# device adb already knows about. Exports ANDROID_SERIAL for later adb calls.
connect() {
  local host="${1:-$FIRETV_HOST}" i state
  if [ -n "$host" ]; then
    case "$host" in *:*) ;; *) host="$host:5555" ;; esac
    for i in $(seq 1 45); do
      "$ADB" connect "$host" >/dev/null 2>&1 || true
      state="$("$ADB" -s "$host" get-state 2>/dev/null || true)"
      [ "$state" = device ] && break
      [ "$i" = 1 ] && log "Connecting to $host... if the TV shows 'Allow USB debugging?', tick 'Always allow' and press OK."
      sleep 2
    done
    [ "$state" = device ] || die "could not connect to $host. Is the TV on, is ADB debugging enabled, and did you accept the prompt?"
    export ANDROID_SERIAL="$host"
  else
    local devices
    devices="$("$ADB" devices | awk 'NR>1 && $2=="device" {print $1}')"
    [ "$(printf '%s\n' "$devices" | grep -c .)" = 1 ] \
      || die "pass the TV's IP address (e.g. ./debloat.sh 192.168.1.50) or set FIRETV_HOST in config.local"
    export ANDROID_SERIAL="$devices"
  fi

  local maker model fireos
  maker="$(tv getprop ro.product.manufacturer)"
  model="$(tv getprop ro.product.model)"
  fireos="$(tv getprop ro.build.version.name)"
  log "Connected: $maker $model, ${fireos:-unknown OS}"
  [ "$maker" = Amazon ] || log "warning: this does not look like a Fire OS device. Continue only if you know what you are doing."
}

# Per-device folder for backups (git-ignored).
backup_dir() {
  local serial d
  serial="$(tv getprop ro.serialno)"
  d="$ROOT/backups/${serial:-${ANDROID_SERIAL//[:\/]/_}}"
  mkdir -p "$d"
  printf '%s\n' "$d"
}

# Print the package names in a list file (ignores comments and blank lines).
read_list() { grep -vE '^[[:space:]]*(#|$)' "$1" | awk '{print $1}'; }

# Run a state-changing command, or just print it with --dry-run.
act() {
  if [ "$DRY_RUN" = 1 ]; then log "  [dry-run] adb shell $*"; else tv "$@"; fi
}
