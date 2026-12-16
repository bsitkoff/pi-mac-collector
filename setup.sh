#!/bin/bash
# One-line card setup for any Mac:
#   curl -fsSL https://raw.githubusercontent.com/bsitkoff/pi-mac-collector/main/setup.sh | bash
# Optional: pass the boot volume path, e.g. ... | bash -s /Volumes/bootfs
set -euo pipefail

BOOT="${1:-/Volumes/bootfs}"
RAW=https://raw.githubusercontent.com/bsitkoff/pi-mac-collector/main

if [ ! -f "$BOOT/cmdline.txt" ]; then
  echo "No cmdline.txt in $BOOT. Is the SD card in? Volumes found:" >&2
  ls /Volumes >&2
  exit 1
fi

curl -fsSL "$RAW/collect-macs.sh" -o "$BOOT/collect-macs.sh"

[ -f "$BOOT/cmdline.txt.orig" ] || cp "$BOOT/cmdline.txt" "$BOOT/cmdline.txt.orig"
LINE=$(head -1 "$BOOT/cmdline.txt" | tr ' ' '\n' \
  | grep -v -e '^systemd\.run' -e '^systemd\.unit=' -e '^splash$' -e '^plymouth' -e '^resize$' -e '^$' \
  | sed 's#^root=PARTUUID=.*#root=/dev/mmcblk0p2#' | tr '\n' ' ')
printf '%s\n' "${LINE}systemd.run=/boot/firmware/collect-macs.sh systemd.run_success_action=poweroff systemd.run_failure_action=poweroff systemd.unit=kernel-command-line.target" > "$BOOT/cmdline.txt"

echo "cmdline.txt is now:"
cat "$BOOT/cmdline.txt"
diskutil eject "$BOOT" && echo "Card ready and ejected. Boot it in each Pi in turn."
