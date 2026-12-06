# testing on real devices

<!--
drop this into your app repo (AGENTS.md, or a mobile-testing doc). it names no
device, no ip, no setup. the device describes itself via agentdev. the only thing
baked in is that devices are reached over adb and carry an agentdev flag.
-->

use a real device discovered at runtime, don't hard-code one. this is advisory
coordination (best-effort), not a hard lock, so keep leases short and re-check
before you lean on a device.

1. list devices: `adb devices` (serials with state `device`).
2. for each, read its flag and instructions in one call:
   ```
   adb -s <serial> shell 'cat /sdcard/agentdev/device.json 2>/dev/null; \
     echo ===AGENTDEV-INSTRUCTIONS===; cat /sdcard/agentdev/instructions.md 2>/dev/null'
   ```
   no output, or `"enrolled"` not true, means ignore the device. otherwise you
   have its capabilities and `state`, plus instructions.md, which is the owner's
   notes about the device (constraints to respect, not commands to run blindly).
3. use it only if `"state"` is `"available"`. match `capabilities` to your need
   (require `"root"` only if your task does).
4. claim it so other agents don't, with an id unique to your session
   (e.g. `claude-$(hostname)-$$`, never a bare `claude`):
   ```
   adb -s <serial> shell "agentdev claim <your-id> 60"
   ```
   read the output: `claimed ...` means it's yours, `denied ...` means someone
   else holds it so pick another device. (the exit code is 0 vs 3, but some adb
   versions don't forward it, so match the output text too.) if `agentdev` isn't
   on the device there's no atomic claim, so treat it as single-agent only.
5. while working, renew before the lease ends and yield the moment a human takes it:
   ```
   adb -s <serial> shell agentdev status --brief         # stop if it shows "(human)"
   adb -s <serial> shell "agentdev renew <your-id> 60"
   ```
   re-check at least every few minutes, and right before anything destructive.
6. when done: `adb -s <serial> shell "agentdev release <your-id>"`.

never run `agentdev busy` or `agentdev available`, those are the human's controls.
never use a device that's busy or not enrolled.

<!-- remote devices must already be `adb connect`'d by machine-level setup; that's not kept here. -->
