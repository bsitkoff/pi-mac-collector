#!/bin/bash
# Run on the Mac after flashing Raspberry Pi OS Lite to the SD card.
# Usage: ./prepare-card.sh [/Volumes/bootfs]
set -euo pipefail

BOOT="${1:-/Volumes/bootfs}"
HERE="$(cd "$(dirname "$0")" && pwd)"

if [ ! -f "$BOOT/cmdline.txt" ]; then
  echo "No cmdline.txt in $BOOT. Is the SD card's boot partition mounted?" >&2
  exit 1
fi

cp "$HERE/collect-macs.sh" "$BOOT/collect-macs.sh"
chmod +x "$BOOT/collect-macs.sh" 2>/dev/null || true

# Keep the original once, so the card can be put back to normal.
[ -f "$BOOT/cmdline.txt.orig" ] || cp "$BOOT/cmdline.txt" "$BOOT/cmdline.txt.orig"

# cmdline.txt must stay a single line. Drop any earlier systemd.run
# settings (e.g. Imager's own firstrun), then add ours. Build from the
# live cmdline.txt, never the .orig copy: first boot changes the disk ID.
# root= points at the SD card directly so a changed disk ID cannot break it.
LINE=$(head -1 "$BOOT/cmdline.txt" | tr ' ' '\n' \
  | grep -v -e '^systemd\.run' -e '^systemd\.unit=' -e '^splash$' -e '^plymouth' -e '^resize$' -e '^$' \
  | sed 's#^root=PARTUUID=.*#root=/dev/mmcblk0p2#' | tr '\n' ' ')
LINE="${LINE}systemd.run=/boot/firmware/collect-macs.sh systemd.run_success_action=poweroff systemd.run_failure_action=poweroff systemd.unit=kernel-command-line.target"
printf '%s\n' "$LINE" > "$BOOT/cmdline.txt"

echo "Card ready. cmdline.txt is now:"
cat "$BOOT/cmdline.txt"
echo
echo "Eject the card and boot it in each Pi in turn."
