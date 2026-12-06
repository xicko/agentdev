#!/system/bin/sh

# magisk action button: tap to flip this device between busy and free
AGENTDEV=/system/bin/agentdev
[ -x "$AGENTDEV" ] || AGENTDEV=/data/local/tmp/agentdev  # fall back if not mounted yet

case "$("$AGENTDEV" status --brief 2>/dev/null)" in
    busy*) "$AGENTDEV" available ;;
    *)     "$AGENTDEV" busy "magisk action" ;;
esac
