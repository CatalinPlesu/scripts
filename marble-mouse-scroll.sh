#!/bin/bash
# Logitech Marble Mouse (USB Trackball 046d:c408) - hold-to-scroll setup
# Hold small button + roll ball = scroll. No scroll wheel on this device.
# Usage: marble-mouse-scroll.sh [8|9]   (8 = small-left, right-handed default; 9 = small-right)
# Persistence: on KDE/KWin the D-Bus Set auto-writes ScrollMethod=4 to ~/.config/kcminputrc

set -u
BUTTON_ARG="${1:-8}"
if [ "$BUTTON_ARG" = "8" ]; then EVDEV=275; else EVDEV=276; fi
NAME="Logitech USB Trackball"

kde_apply() {
    local nodes node devname
    nodes=$(dbus-send --session --print-reply --dest=org.kde.KWin /org/kde/KWin/InputDevice org.freedesktop.DBus.Introspectable.Introspect 2>/dev/null \
        | grep -o 'name="event[0-9]*"' | cut -d'"' -f2)
    [ -z "$nodes" ] && { echo "KWin D-Bus not reachable"; return 1; }
    for node in $nodes; do
        devname=$(dbus-send --session --print-reply --dest=org.kde.KWin "/org/kde/KWin/InputDevice/$node" org.freedesktop.DBus.Properties.Get string:org.kde.KWin.InputDevice string:name 2>/dev/null \
            | grep -o '"[^"]*"' | tr -d '"')
        if [ "$devname" = "$NAME" ]; then
            echo "found $NAME at $node (scroll button BTN code $EVDEV)"
            dbus-send --session --type=method_call --print-reply --dest=org.kde.KWin "/org/kde/KWin/InputDevice/$node" org.freedesktop.DBus.Properties.Set string:org.kde.KWin.InputDevice string:scrollOnButtonDown variant:boolean:true >/dev/null
            dbus-send --session --type=method_call --print-reply --dest=org.kde.KWin "/org/kde/KWin/InputDevice/$node" org.freedesktop.DBus.Properties.Set string:org.kde.KWin.InputDevice string:scrollButton variant:uint32:$EVDEV >/dev/null
            echo "set scrollOnButtonDown=true scrollButton=$EVDEV"
            echo "kcminputrc now:"; grep -A2 "Logitech USB Trackball" ~/.config/kcminputrc 2>/dev/null
            return 0
        fi
    done
    echo "$NAME not found on KWin bus"; return 1
}

gnome_apply() {
    command -v gsettings >/dev/null || { echo "no gsettings"; return 1; }
    gsettings list-schemas 2>/dev/null | grep -q "peripherals.trackball" || { echo "no trackball schema"; return 1; }
    # 8 = small-left, 9 = small-right
    gsettings set org.gnome.desktop.peripherals.trackball scroll-wheel-emulation-button "$BUTTON_ARG"
    gsettings set org.gnome.desktop.peripherals.trackball middle-click-emulation true 2>/dev/null || true
    echo "gnome trackball scroll button = $BUTTON_ARG"
}

x11_apply() {
    command -v xinput >/dev/null || return 1
    xinput list --name-only 2>/dev/null | grep -q "$NAME" || { echo "not on X11/xinput"; return 1; }
    xinput set-prop "$NAME" "libinput Scroll Method Enabled" 0 0 1
    xinput set-prop "$NAME" "libinput Button Scrolling Button" "$BUTTON_ARG"
    echo "xinput: scroll method=button button=$BUTTON_ARG"
}

sway_apply() {
    command -v swaymsg >/dev/null || return 1
    swaymsg input '"*Logitech*Trackball*"' scroll_button "button$BUTTON_ARG" 2>/dev/null
    swaymsg input '"*Logitech*Trackball*"' scroll_method on_button_down 2>/dev/null
    echo "sway: see ~/.config/sway/config for persistence"
}

if [ "${XDG_CURRENT_DESKTOP:-}" = "KDE" ] || pgrep -x kwin_wayland >/dev/null 2>&1; then
    kde_apply
elif [ "${XDG_CURRENT_DESKTOP:-}" = "GNOME" ]; then
    gnome_apply
elif [ "${XDG_SESSION_TYPE:-}" = "x11" ]; then
    x11_apply
else
    echo "desktop unknown, trying kde, then x11 fallbacks"
    kde_apply || x11_apply || gnome_apply || sway_apply
fi
echo "---"
echo "test: hold small button + roll ball = scroll"
