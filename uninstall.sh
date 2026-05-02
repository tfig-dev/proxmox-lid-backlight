#!/bin/sh
set -eu

PROJECT_NAME="proxmox-lid-backlight"
BACKUP_DIR="/etc/acpi/${PROJECT_NAME}-removed/$(date +%Y%m%d-%H%M%S)"

require_root() {
    if [ "$(id -u)" -ne 0 ]; then
        echo "This uninstaller must be run as root." >&2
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

belongs_to_project() {
    path="$1"

    if [ ! -f "$path" ]; then
        return 1
    fi

    if grep -q "$PROJECT_NAME" "$path"; then
        return 0
    fi

    case "$path" in
        /etc/acpi/events/lid)
            grep -qx 'event=button/lid.*' "$path" &&
                grep -qx 'action=/etc/acpi/lid.sh %e' "$path"
            ;;
        /etc/acpi/lid.sh)
            grep -q '/sys/class/backlight/intel_backlight' "$path" &&
                grep -q '/sys/class/leds/dell::kbd_backlight' "$path" &&
                grep -q 'lid.sh raw event' "$path"
            ;;
        *)
            return 1
            ;;
    esac
}

remove_if_project_file() {
    path="$1"

    if [ ! -e "$path" ]; then
        echo "$path is not installed."
        return
    fi

    backup_file "$path"

    if belongs_to_project "$path"; then
        rm -f "$path"
        echo "Removed $path"
    else
        echo "Left $path in place because it does not appear to belong to $PROJECT_NAME." >&2
    fi
}

require_root

remove_if_project_file /etc/acpi/events/lid
remove_if_project_file /etc/acpi/lid.sh

if command -v systemctl >/dev/null 2>&1; then
    systemctl restart acpid || true
fi

cat <<'EOF'

Uninstall complete.

systemd-logind lid settings were not changed back automatically.
To reverse them manually, edit /etc/systemd/logind.conf and remove or change:
  HandleLidSwitch=ignore
  HandleLidSwitchExternalPower=ignore
  HandleLidSwitchDocked=ignore

Then run:
  systemctl restart systemd-logind
EOF
