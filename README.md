# agentdev

a do-not-disturb flag for android devices you share with ai coding agents.

agents discover devices over adb, read the flag, and only use one that's free - so they don't fight each other or interrupt you while you're on the phone. the flag works without root; the magisk module just makes it tidy (on PATH, auto-enrolls on boot, adds a toggle button).

## the flag

two files in `/sdcard/agentdev/`, both readable over `adb shell` without root:

- `device.json` - state, capabilities, identity
- `instructions.md` - how you want agents to use this device

`state` is `available` or `busy`. a human hold always wins over an agent. it's advisory coordination (best-effort), not a hard lock.

## you

flip it from any machine that can reach the device over adb:

```
adb shell agentdev busy "on the phone"
adb shell agentdev available
```

or tap the module's action button in magisk to toggle it (magisk 26+), or edit `device.json` in a file manager.

on a rooted device the module also runs a small watchdog that flips to `busy` the moment you physically use the phone (real touchscreen, button or fingerprint input, which agent input can't fake), and back to `available` once it's idle with the screen off. so most of the time you don't have to flip it yourself. turn it off with `touch /sdcard/agentdev/sense.off`.

## agents

drop [`agents.md`](agents.md) into your app repo. nothing device-specific goes there - the device describes itself. the core of it:

```
adb -s <serial> shell 'cat /sdcard/agentdev/device.json; echo ---; cat /sdcard/agentdev/instructions.md'
```

use the device only if `enrolled` is true and `state` is `available`, then claim it so other agents don't:

```
adb -s <serial> shell "agentdev claim <your-id> 60"   # exit 0 = yours, 3 = taken
```

while working, `agentdev watch <your-id>` returns the instant it flips to `human` (or your lease ends) - stop then; release when done.

## commands

- `agentdev info` - manifest + instructions in one read
- `agentdev status [--brief]` - current state
- `agentdev busy [reason]` / `agentdev available` - your manual hold
- `agentdev claim <id> [ttl_min]` / `renew` / `release` - agent hold, default 60m lease
- `agentdev watch <id>` - block until you lose the hold, so agents wait on the event, not a timer
- `agentdev guard <id> -- <cmd>` - run a command only while the hold is still yours
- `agentdev enroll [label]` / `agentdev unenroll`

## install

rooted - build the zip and flash it in magisk, then reboot:

```
./zip.sh
```

or clone straight into `/data/adb/modules/agentdev` and reboot.

unrooted - push the helper and enroll:

```
adb push system/bin/agentdev /data/local/tmp/
adb shell chmod 755 /data/local/tmp/agentdev
adb shell /data/local/tmp/agentdev enroll
```

agents call it at `/data/local/tmp/agentdev`. everything but the on-PATH name and the toggle button works.
