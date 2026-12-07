#!/usr/bin/env bash
# Charge a Framework Laptop 13 (AMD) to 100% once, keeping the saved charge limit.
#
#   sudo bash charge-full.sh           install framework_tool if needed, then override
#   sudo bash charge-full.sh restore   cancel the override (back to the saved limit)
#
# Everything is appended to charge-full.log next to this script.

set -euo pipefail

VERSION="v0.6.7"
URL="https://github.com/FrameworkComputer/framework-system/releases/download/$VERSION/framework_tool"
SHA256="a58872c6a2c54e79cd3e95bc4a05c8a752437620a79cd19829d138f44c1f482d"
TOOL="/usr/local/bin/framework_tool"
BAT="/sys/class/power_supply/BAT1"
AC="/sys/class/power_supply/ACAD"
LOG="$(cd "$(dirname "$0")" && pwd)/charge-full.log"
MODE="${1:-full}"

if [[ $EUID -ne 0 ]]; then
    echo "Run with sudo: sudo bash $0" >&2
    exit 1
fi

touch "$LOG"
[[ -n "${SUDO_UID:-}" ]] && chown "$SUDO_UID:$SUDO_GID" "$LOG"
exec > >(tee -a "$LOG") 2>&1

tmp=""
finish() {
    local code=$?
    [[ -n "$tmp" ]] && rm -rf "$tmp"
    echo "$(date '+%F %T') exit code: $code"
}
trap finish EXIT

say() { echo "$(date '+%F %T') $*"; }

read_file() { cat "$1" 2>/dev/null || echo "n/a"; }

state() {
    say "status=$(read_file "$BAT/status") capacity=$(read_file "$BAT/capacity")%" \
        "current_now=$(read_file "$BAT/current_now") ac_online=$(read_file "$AC/online")"
}

# Run a command, logging it and its exit code.
run() {
    say "+ $*"
    local code=0
    "$@" || code=$?
    say "  -> exit $code"
    return "$code"
}

echo
say "===== charge-full.sh mode=$MODE ====="
say "model: $(read_file /sys/class/dmi/id/sys_vendor) $(read_file /sys/class/dmi/id/product_name)"
say "BIOS: $(read_file /sys/class/dmi/id/bios_version)  kernel: $(uname -r)"

case "$MODE" in
    full | restore) ;;
    *) say "Unknown mode '$MODE' (use no argument, or 'restore')"; exit 2 ;;
esac

if [[ "$(read_file /sys/class/dmi/id/sys_vendor)" != "Framework" ]]; then
    say "This is not a Framework laptop, stopping."
    exit 1
fi

# --- install ---------------------------------------------------------------
if [[ -x "$TOOL" ]] && echo "$SHA256  $TOOL" | sha256sum --check --status; then
    say "framework_tool $VERSION already installed"
else
    say "installing framework_tool $VERSION"
    tmp="$(mktemp -d)"
    run curl -fL --no-progress-meter -o "$tmp/framework_tool" "$URL"
    if ! echo "$SHA256  $tmp/framework_tool" | sha256sum --check --status; then
        say "CHECKSUM MISMATCH, nothing installed. Got: $(sha256sum "$tmp/framework_tool")"
        exit 1
    fi
    say "checksum OK"
    run install -m 755 "$tmp/framework_tool" "$TOOL"
fi

state

if [[ "$MODE" == "restore" ]]; then
    # Reading the limit makes the firmware reload it, which cancels the override.
    run "$TOOL" --charge-limit
    sleep 10
    state
    say "Override cancelled; the saved limit applies again."
    exit 0
fi

# --- full charge -------------------------------------------------------------
if [[ "$(read_file "$AC/online")" != "1" ]]; then
    say "Charger not detected. Plug it in and run the script again."
    exit 1
fi

# Must come BEFORE the override: reading the limit afterwards would cancel it.
say "saved limit before override:"
run "$TOOL" --charge-limit

start_capacity="$(read_file "$BAT/capacity")"
run "$TOOL" --host-command 0x3E03 0 0x80 0 0

say "watching the battery for 2 minutes..."
charging=no
for _ in $(seq 1 12); do
    sleep 10
    state
    [[ "$(read_file "$BAT/status")" == "Charging" ]] && charging=yes
done

if [[ "$charging" == "yes" ]]; then
    say "RESULT: charging (started at ${start_capacity}%). Leave it plugged in."
    say "When finished: sudo bash $0 restore"
else
    say "RESULT: no charging seen (capacity ${start_capacity}% -> $(read_file "$BAT/capacity")%)."
fi
