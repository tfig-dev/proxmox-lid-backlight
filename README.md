# Proxmox Lid Backlight

Small ACPI utility for a laptop used as a Proxmox/Debian server.

This was tested on a Dell Latitude 5401 running Proxmox/Debian. The server is managed through the Proxmox web UI. Closing the lid keeps the server running, turns off the internal screen backlight, and turns off the keyboard backlight. Opening the lid restores both.

The packaged files are based on the working files copied from the Proxmox server. The device paths are intentionally fixed to the paths that worked on that machine:

```text
/sys/class/backlight/intel_backlight
/sys/class/leds/dell::kbd_backlight
```

The ACPI event uses the same event style as the working server:

```text
event=button/lid.*
action=/etc/acpi/lid.sh %e
```

## Install

Copy this repository to the Proxmox server, then run the installer as root.

Using `scp` from your MacBook:

```sh
scp -r . root@<PROXMOX_LOCAL_IP>:/root/proxmox-lid-backlight
ssh root@<PROXMOX_LOCAL_IP>
cd /root/proxmox-lid-backlight
chmod +x install.sh uninstall.sh
./install.sh
```

Using `git clone` on the Proxmox server:

```sh
ssh root@<PROXMOX_LOCAL_IP>
git clone <REPOSITORY_URL> /root/proxmox-lid-backlight
cd /root/proxmox-lid-backlight
chmod +x install.sh uninstall.sh
./install.sh
```

The installer:

- Requires root.
- Installs `acpid` if it is missing.
- Backs up existing `/etc/acpi/events/lid` and `/etc/acpi/lid.sh` before overwriting.
- Installs the ACPI event and lid script.
- Enables and restarts `acpid`.
- Configures `systemd-logind` so lid close does not suspend the server.
- Restarts `systemd-logind`.

## Test

Watch ACPI events:

```sh
acpi_listen
```

Watch script logs:

```sh
journalctl -f
```

Check current screen brightness:

```sh
cat /sys/class/backlight/intel_backlight/brightness
```

Check current keyboard brightness:

```sh
cat /sys/class/leds/dell::kbd_backlight/brightness
```

Close and open the lid while watching `acpi_listen` or `journalctl -f`. The Proxmox web UI should remain reachable while the lid is closed.

## Uninstall

Run:

```sh
./uninstall.sh
```

The uninstaller backs up the current installed files and removes `/etc/acpi/events/lid` and `/etc/acpi/lid.sh` only if they appear to belong to this project. It restarts `acpid`.

It does not automatically undo `/etc/systemd/logind.conf`. To reverse the lid behavior, edit `/etc/systemd/logind.conf`, remove or change these lines, then restart `systemd-logind`:

```text
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
```

```sh
systemctl restart systemd-logind
```

## Source Files

The copied working files from the Proxmox server are kept in `proxmox-working-files/` for reference.
