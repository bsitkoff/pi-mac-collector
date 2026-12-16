#!/bin/bash
# Runs on the Pi at every boot (via systemd.run= in cmdline.txt).
# Logs this Pi's Ethernet and Wi-Fi MAC addresses to macs.csv on the
# boot partition, shows them on screen, then powers off.
# Booting the same Pi twice does not add a second row.

BOOT=/boot/firmware
[ -d "$BOOT" ] || BOOT=/boot
CSV="$BOOT/macs.csv"
TTY=/dev/tty1

# Wi-Fi driver can come up a few seconds after boot; wait for it.
modprobe brcmfmac 2>/dev/null
for _ in $(seq 1 20); do
  [ -e /sys/class/net/wlan0 ] && [ -e /sys/class/net/eth0 ] && break
  sleep 1
done

read_mac() { cat "/sys/class/net/$1/address" 2>/dev/null || echo "none"; }

ETH=none
WIFI=none
for dev in /sys/class/net/*; do
  name=$(basename "$dev")
  [ "$name" = lo ] && continue
  if [ -d "$dev/wireless" ] || [ -d "$dev/phy80211" ]; then
    [ "$WIFI" = none ] && WIFI=$(read_mac "$name")
  elif [ -e "$dev/device" ]; then
    [ "$ETH" = none ] && ETH=$(read_mac "$name")
  fi
done

SERIAL=$(tr -d '\0' < /proc/device-tree/serial-number 2>/dev/null)
[ -n "$SERIAL" ] || SERIAL=$(awk '/^Serial/ {print $3}' /proc/cpuinfo)
MODEL=$(tr -d '\0' < /proc/device-tree/model 2>/dev/null)

plymouth quit 2>/dev/null
chvt 1 2>/dev/null
mount -o remount,rw "$BOOT" 2>/dev/null
[ -f "$CSV" ] || echo "number,serial,model,ethernet_mac,wifi_mac" > "$CSV"

EXISTING=$(grep -F ",$SERIAL," "$CSV" | head -1 | cut -d, -f1)
if [ -n "$EXISTING" ]; then
  NUM=$EXISTING
  NOTE="(already logged, not added again)"
else
  NUM=$(( $(wc -l < "$CSV") ))
  echo "$NUM,$SERIAL,$MODEL,$ETH,$WIFI" >> "$CSV"
  NOTE="(saved)"
fi
sync

{
  printf '\033c'
  echo
  echo "  =============================================="
  echo "    PI #$NUM  $NOTE"
  echo "  =============================================="
  echo
  echo "    Model:     $MODEL"
  echo "    Serial:    $SERIAL"
  echo "    Ethernet:  $ETH"
  echo "    Wi-Fi:     $WIFI"
  echo
  echo "    Label this Pi #$NUM."
  echo "    Powering off in 30 seconds. When the green"
  echo "    light stops, move the card to the next Pi."
  echo
} > "$TTY" 2>/dev/null

sleep 30
exit 0
