#!/bin/sh
set -eu

PROJECT_NAME="proxmox-lid-backlight"
REPO_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
BACKUP_DIR="/etc/acpi/${PROJECT_NAME}-backups/$(date +%Y%m%d-%H%M%S)"
LOGIND_CONF="/etc/systemd/logind.conf"

require_root() {
    if [ "$(id -u)" -ne 0 ]; then
        echo "This installer must be run as root." >&2
        exit 1
    fi
}

backup_file() {
    src="$1"
    if [ -e "$src" ]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$src" "$BACKUP_DIR/"
        echo "Backed up $src to $BACKUP_DIR/"
    fi
}

install_acpid_if_missing() {
    if command -v acpid >/dev/null 2>&1; then
        return
    fi

    if ! command -v apt-get >/dev/null 2>&1; then
        echo "acpid is missing and apt-get was not found. Install acpid manually, then rerun this script." >&2
        exit 1
    fi

    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y acpid
}

set_logind_key() {
    key="$1"
    value="$2"

    touch "$LOGIND_CONF"
    if ! grep -qx '\[Login\]' "$LOGIND_CONF"; then
        printf '\n[Login]\n' >> "$LOGIND_CONF"
    fi

    if grep -Eq "^[#[:space:]]*${key}=" "$LOGIND_CONF"; then
        sed -i "s|^[#[:space:]]*${key}=.*|${key}=${value}|" "$LOGIND_CONF"
    else
        printf '%s=%s\n' "$key" "$value" >> "$LOGIND_CONF"
    fi
}

require_root

if [ ! -f "$REPO_DIR/files/etc/acpi/events/lid" ] || [ ! -f "$REPO_DIR/files/etc/acpi/lid.sh" ]; then
    echo "Package files were not found under $REPO_DIR/files/etc/acpi." >&2
    exit 1
fi

install_acpid_if_missing

backup_file /etc/acpi/events/lid
backup_file /etc/acpi/lid.sh
backup_file "$LOGIND_CONF"

mkdir -p /etc/acpi/events
cp "$REPO_DIR/files/etc/acpi/events/lid" /etc/acpi/events/lid
cp "$REPO_DIR/files/etc/acpi/lid.sh" /etc/acpi/lid.sh
chmod +x /etc/acpi/lid.sh

set_logind_key HandleLidSwitch ignore
set_logind_key HandleLidSwitchExternalPower ignore
set_logind_key HandleLidSwitchDocked ignore

systemctl enable acpid
systemctl restart acpid
systemctl restart systemd-logind

cat <<'EOF'

Installed proxmox-lid-backlight.

Verification commands:
  systemctl status acpid --no-pager
  acpi_listen
  journalctl -f
  cat /sys/class/backlight/intel_backlight/brightness
  cat /sys/class/leds/dell::kbd_backlight/brightness

Close and open the lid while watching acpi_listen or journalctl.
EOF
