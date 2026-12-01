#!/usr/bin/env bash
# Undo ./privacy.sh using the values it saved before its first run.
. "$(dirname "$0")/lib/common.sh"

HOST=""
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) echo "Usage: ./restore-privacy.sh [--dry-run] [TV_IP]"; exit 0 ;;
    -*) echo "Usage: ./restore-privacy.sh [--dry-run] [TV_IP]" >&2; exit 1 ;;
    *) HOST="$arg" ;;
  esac
done

connect "$HOST"
BACKUP="$(backup_dir)"
FILE="$BACKUP/settings-before.txt"
[ -f "$FILE" ] || die "no saved settings in $FILE (privacy.sh was never run against this TV)"

log "== Restoring settings from $FILE =="
while IFS= read -r kv; do
  ns="${kv%%:*}"; key="${kv#*:}"; key="${key%%=*}"; val="${kv#*=}"
  if [ "$val" = null ] || [ -z "$val" ]; then
    act settings delete "$ns" "$key" >/dev/null; log "  $ns $key (removed)"
  else
    act settings put "$ns" "$key" "$val"; log "  $ns $key = $val"
  fi
done < "$FILE"
log "Done."
