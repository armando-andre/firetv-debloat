#!/usr/bin/env bash
# Undo ./debloat.sh: re-enable every package in the lists and reset app-ops
# on the protected packages. Packages that were already disabled before the
# first debloat run (per the saved backup) are left disabled.
. "$(dirname "$0")/lib/common.sh"

HOST=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) echo "Usage: ./restore.sh [--dry-run] [TV_IP]"; exit 0 ;;
    -*) echo "Usage: ./restore.sh [--dry-run] [TV_IP]" >&2; exit 1 ;;
    *) HOST="$arg" ;;
  esac
done

connect "$HOST"
BACKUP="$(backup_dir)"
before=""
[ -f "$BACKUP/disabled-before.txt" ] && before="$(sed 's/^package://' "$BACKUP/disabled-before.txt")"

log "== Re-enabling packages =="
for pkg in $(read_list "$ROOT/lists/core.txt") $(read_list "$ROOT/lists/optional.txt"); do
  if [ -n "$before" ] && grep -qx "$pkg" <<<"$before"; then
    log "  kept off (was disabled before debloat)  $pkg"; continue
  fi
  if [ "$DRY_RUN" = 1 ]; then log "  would enable  $pkg"; continue; fi
  tv cmd package install-existing "$pkg" >/dev/null
  out="$(tv pm enable "$pkg")"
  if grep -q 'new state: enabled' <<<"$out"; then log "  enabled  $pkg"
  else log "  skipped  $pkg: $(head -1 <<<"$out")"; fi
done

log "== Resetting app-ops on protected packages =="
for pkg in $(read_list "$ROOT/lists/protected.txt"); do
  act cmd appops reset "$pkg" >/dev/null
  [ "$DRY_RUN" = 1 ] || log "  reset  $pkg"
done
log "Done. Reboot the TV to make sure everything restarts cleanly."
