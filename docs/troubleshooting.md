# Troubleshooting

## `/sys/class/backlight/intel_backlight` does not exist

This utility is packaged around the device path that worked on the tested Dell Latitude 5401:

```text
/sys/class/backlight/intel_backlight
```

Check the available backlight devices:

```sh
ls -la /sys/class/backlight
```

If another device exists, this repository may need to be adapted for that hardware. Do not guess the path blindly; test brightness reads and writes on the Proxmox console before changing the packaged script.

## `/sys/class/leds/dell::kbd_backlight` does not exist

This utility is packaged around the keyboard backlight LED path that worked on the tested machine:

```text
/sys/class/leds/dell::kbd_backlight
```

Check the available LED devices:

```sh
ls -la /sys/class/leds
```

If `dell::kbd_backlight` is missing, the kernel may not expose a controllable keyboard backlight for this hardware, BIOS configuration, or driver combination. The lid script will still handle the screen if the screen backlight path exists.

## Why `%e` is used instead of `/proc/acpi/button/lid/LID/state`

The working server used this ACPI event action:

```text
action=/etc/acpi/lid.sh %e
```

`%e` passes the actual ACPI event text from `acpid` into the script. The script then matches `open` or `close` from that event. This avoids depending on `/proc/acpi/button/lid/LID/state`, which may not exist or may vary by kernel, firmware, and device naming.

## Check `acpid` logs

Watch logs while closing and opening the lid:

```sh
journalctl -f
```

Filter for `acpid`:

```sh
journalctl -u acpid -f
```

Filter for messages emitted by the lid script:

```sh
journalctl -f | grep 'lid.sh'
```

You should see the raw lid event and messages for the screen and keyboard backlight changes.

## Confirm Proxmox is still reachable with the lid closed

Before closing the lid, open the Proxmox web UI from another machine:

```text
https://<PROXMOX_LOCAL_IP>:8006/
```

You can also keep a ping running:

```sh
ping <PROXMOX_LOCAL_IP>
```

Or keep an SSH session open:

```sh
ssh root@<PROXMOX_LOCAL_IP>
```

Close the lid and confirm the web UI, ping, or SSH session remains available. If the host suspends, recheck `/etc/systemd/logind.conf` and confirm these lines are active:

```text
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
```
