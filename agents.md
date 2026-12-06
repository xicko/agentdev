# testing on real devices

<!--
drop this into your app repo (AGENTS.md, or a mobile-testing doc). it names no
device, no ip, no setup. the device describes itself via agentdev. the only thing
baked in is that devices are reached over adb and carry an agentdev flag.
-->

use a real device discovered at runtime, don't hard-code one. this is advisory
coordination (best-effort), not a hard lock, so keep leases short and let the flag
tell you the moment a human takes over (step 5) rather than assuming it stays yours.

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
5. while working, let a human take over instantly instead of polling on a timer. arm a `watch`
   in the background - it blocks and returns the moment the hold stops being yours (a human takes
   the phone, another agent steals an expired lease, or your own lease runs out):
   ```
   adb -s <serial> shell "agentdev watch <your-id>"      # returns (non-zero) = stop now, hand it back
   ```
   renew before the lease ends so `watch` doesn't fire on expiry while you're still going:
   ```
   adb -s <serial> shell "agentdev renew <your-id> 60"
   ```
   and for anything destructive, gate the command itself so it can't run if the hold slipped:
   ```
   adb -s <serial> shell "agentdev guard <your-id> -- <command>"   # runs only if still yours
   ```
   (older helper without `watch`/`guard`, or none at all? fall back to re-reading
   `agentdev status --brief` before each step and stopping on `"(human)"`.)
6. when done: `adb -s <serial> shell "agentdev release <your-id>"`.

never run `agentdev busy` or `agentdev available`, those are the human's controls.
never use a device that's busy or not enrolled.

<!-- remote devices must already be `adb connect`'d by machine-level setup; that's not kept here. -->
