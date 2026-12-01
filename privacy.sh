#!/usr/bin/env bash
# Turn off tracking flags, block ad/telemetry servers with Private DNS,
# and speed up animations. Undo with ./restore-privacy.sh
. "$(dirname "$0")/lib/common.sh"

usage() {
  cat <<'EOF'
Usage: ./privacy.sh [options] [TV_IP]

Options:
  --dns HOSTNAME    DNS-over-TLS server to use (default: dns.adguard-dns.com)
  --no-dns          leave the TV's DNS alone
  --animations N    animation speed scale (default: 0.5; 1.0 = stock, 0 = off)
  --dry-run         show what would change without changing anything
  -h, --help        show this help
EOF
}

DNS="${PRIVATE_DNS:-dns.adguard-dns.com}"
ANIM="${ANIMATION_SCALE:-0.5}"
HOST=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dns) DNS="${2:?--dns needs a hostname}"; shift ;;
    --no-dns) DNS="" ;;
    --animations) ANIM="${2:?--animations needs a number}"; shift ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; exit 1 ;;
    *) HOST="$1" ;;
  esac
  shift
done

SETTINGS=(
  secure:limit_ad_tracking=1
  secure:amz_limit_ad_tracking=1
  secure:non_amz_limit_ad_tracking=1
  secure:USAGE_METRICS_UPLOAD_ENABLED=0
  secure:usage_metrics_marketing_enabled=0
  secure:pact_usage_collection_enabled=0
  "global:window_animation_scale=$ANIM"
  "global:transition_animation_scale=$ANIM"
  "global:animator_duration_scale=$ANIM"
)
[ -n "$DNS" ] && SETTINGS+=(global:private_dns_mode=hostname "global:private_dns_specifier=$DNS")

connect "$HOST"
BACKUP="$(backup_dir)"

# Save the original values once, so restore-privacy.sh can put them back.
if [ ! -f "$BACKUP/settings-before.txt" ] && [ "$DRY_RUN" != 1 ]; then
  for kv in "${SETTINGS[@]}" global:private_dns_mode=x global:private_dns_specifier=x; do
    ns="${kv%%:*}"; key="${kv#*:}"; key="${key%%=*}"
    printf '%s:%s=%s\n' "$ns" "$key" "$(tv settings get "$ns" "$key")"
  done | sort -u > "$BACKUP/settings-before.txt"
  log "Saved the original settings to $BACKUP/settings-before.txt"
fi

log "== Applying settings =="
for kv in "${SETTINGS[@]}"; do
  ns="${kv%%:*}"; key="${kv#*:}"; key="${key%%=*}"; val="${kv#*=}"
  act settings put "$ns" "$key" "$val"
  log "  $ns $key = $val"
done

if [ -n "$DNS" ] && [ "$DRY_RUN" != 1 ]; then
  sleep 3
  log ""
  log "== Checking DNS from the TV =="
  for h in mads.amazon-adsystem.com device-metrics-us.amazon.com www.netflix.com; do
    ip="$(tv ping -c1 -W2 "$h" | sed -n 's/^PING [^(]*(\([^)]*\)).*/\1/p')"
    case "$ip" in
      0.0.0.0|127.0.0.1) log "  blocked   $h" ;;
      "") log "  no answer $h" ;;
      *) log "  resolves  $h -> $ip" ;;
    esac
  done
fi

cat <<'EOF'

Also switch these off on the TV itself (they sync to your Amazon account):
  Settings > Preferences > Privacy Settings:
    Device Usage Data, Collect App and Over-the-Air Usage, Interest-based Ads
  Settings > Preferences > Featured Content: video and audio autoplay
Note: Fire OS resets pact_usage_collection_enabled at every boot; the DNS
block covers it.
EOF
