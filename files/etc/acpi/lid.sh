#!/bin/bash

SCREEN="/sys/class/backlight/intel_backlight"
KBD="/sys/class/leds/dell::kbd_backlight"

SAVE_SCREEN="/var/tmp/laptop-screen-backlight"
SAVE_KBD="/var/tmp/laptop-keyboard-backlight"

logger "lid.sh raw event: $*"

case "$*" in
    *close*)
        if [ -d "$SCREEN" ]; then
            CURRENT_SCREEN="$(cat "$SCREEN/brightness")"
            if [ "$CURRENT_SCREEN" -gt 0 ]; then
                echo "$CURRENT_SCREEN" > "$SAVE_SCREEN"
            fi
            echo 0 > "$SCREEN/brightness"
            logger "lid.sh: lid closed, screen backlight set to 0"
        fi

        if [ -d "$KBD" ]; then
            CURRENT_KBD="$(cat "$KBD/brightness")"
            if [ "$CURRENT_KBD" -gt 0 ]; then
                echo "$CURRENT_KBD" > "$SAVE_KBD"
            fi
            echo 0 > "$KBD/brightness"
            logger "lid.sh: lid closed, keyboard backlight set to 0"
        fi
        ;;

    *open*)
        if [ -d "$SCREEN" ]; then
            if [ -f "$SAVE_SCREEN" ]; then
                cat "$SAVE_SCREEN" > "$SCREEN/brightness"
                logger "lid.sh: lid opened, restored saved screen brightness"
            else
                echo 300 > "$SCREEN/brightness"
                logger "lid.sh: lid opened, restored fallback screen brightness 300"
            fi
        fi

        if [ -d "$KBD" ]; then
            if [ -f "$SAVE_KBD" ]; then
                cat "$SAVE_KBD" > "$KBD/brightness"
                logger "lid.sh: lid opened, restored saved keyboard brightness"
            else
                echo 2 > "$KBD/brightness"
                logger "lid.sh: lid opened, restored fallback keyboard brightness 2"
            fi
        fi
        ;;
esac
