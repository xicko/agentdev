#!/system/bin/sh

MODDIR=${0%/*}

# drop a copy here too, so it still works before magisk mounts /system
cp -f "$MODDIR/system/bin/agentdev" /data/local/tmp/agentdev 2>/dev/null
chmod 755 /data/local/tmp/agentdev 2>/dev/null

# wait for boot, then give things a moment to settle
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 2
done

# wait until shared storage is actually writable, not just boot_completed
i=0
until touch /sdcard/.agentdev-wtest 2>/dev/null; do
    i=$((i+1)); [ $i -gt 30 ] && break
    sleep 2
done
rm -f /sdcard/.agentdev-wtest 2>/dev/null

# first run only: enroll if there's no flag yet
[ -f /sdcard/agentdev/device.json ] || sh "$MODDIR/system/bin/agentdev" enroll "$(getprop ro.product.device)" >/dev/null 2>&1
