#!/usr/bin/env bash
# Disable ads, telemetry and bloat on an Amazon Fire TV over ADB. No root needed.
# Fully reversible with ./restore.sh
. "$(dirname "$0")/lib/common.sh"

usage() {
  cat <<'EOF'
Usage: ./debloat.sh [options] [TV_IP]

Disables everything in lists/core.txt and restricts lists/protected.txt.

Options:
  --optional   also disable lists/optional.txt (Kids, Silk, free channels, VoiceView TTS...)
  --dry-run    show what would change without changing anything
  -h, --help   show this help

TV_IP can also be set as FIRETV_HOST in config.local.
EOF
}

OPTIONAL="${DEBLOAT_OPTIONAL:-0}"
HOST=""
for arg in "$@"; do
  case "$arg" in
    --optional) OPTIONAL=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; exit 1 ;;
    *) HOST="$arg" ;;
  esac
done

connect "$HOST"
BACKUP="$(backup_dir)"
if [ ! -f "$BACKUP/packages-before.txt" ]; then
  tv pm list packages -u > "$BACKUP/packages-before.txt"
  tv pm list packages -d > "$BACKUP/disabled-before.txt"
  log "Saved the original package list to $BACKUP"
fi

installed="$(tv pm list packages -u | sed 's/^package://')"
disabled="$(tv pm list packages -d | sed 's/^package://')"
lists=("$ROOT/lists/core.txt")
[ "$OPTIONAL" = 1 ] && lists+=("$ROOT/lists/optional.txt")

done_n=0 already=0 missing=0 failed=0
log ""
log "== Disabling packages =="
for list in "${lists[@]}"; do
  for pkg in $(read_list "$list"); do
    if ! grep -qx "$pkg" <<<"$installed"; then
      log "  not present  $pkg"; missing=$((missing + 1)); continue
    fi
    if grep -qx "$pkg" <<<"$disabled"; then
      log "  already off  $pkg"; already=$((already + 1)); continue
    fi
    if [ "$DRY_RUN" = 1 ]; then
      log "  would disable  $pkg"; continue
    fi
    out="$(tv pm disable-user --user 0 "$pkg")"
    if grep -q 'disabled-user' <<<"$out"; then
      log "  disabled     $pkg"; done_n=$((done_n + 1))
    else
      log "  FAILED       $pkg: $(head -1 <<<"$out")"; failed=$((failed + 1))
    fi
  done
done

log ""
log "== Restricting protected packages (background + wakelocks) =="
for pkg in $(read_list "$ROOT/lists/protected.txt"); do
  grep -qx "$pkg" <<<"$installed" || { log "  not present  $pkg"; continue; }
  act cmd appops set "$pkg" RUN_IN_BACKGROUND ignore >/dev/null
  act cmd appops set "$pkg" WAKE_LOCK ignore >/dev/null
  [ "$DRY_RUN" = 1 ] || log "  restricted   $pkg"
done

log ""
log "Done: $done_n disabled, $already already disabled, $missing not on this device, $failed failed."
[ "$failed" = 0 ] || log "Failures are usually packages Fire OS protects; see docs/PACKAGES.md."
log "Next: ./privacy.sh to turn off tracking flags and block ad/telemetry servers. Undo with ./restore.sh"
