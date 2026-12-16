# pi-mac-collector

One SD card that collects the Ethernet and Wi-Fi MAC addresses from a stack of Raspberry Pi 4 / 400s. Move the card from Pi to Pi. Each Pi boots, adds a row to `macs.csv` on the card, shows its number and MACs on screen, and powers off. No network needed.

## Make the card

1. In Raspberry Pi Imager, flash **Raspberry Pi OS Lite (64-bit)**. Skip OS customisation ("No"); the next step replaces it anyway.
2. Re-insert the card in any Mac so `bootfs` mounts, then run:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/bsitkoff/pi-mac-collector/main/setup.sh | bash
   ```
   It ejects the card when done. (From a clone, `./prepare-card.sh` does the same without downloading.)

## Use it

1. Put the card in a Pi and power it on. The **first boot on a fresh card** resizes the disk and reboots itself once. That's normal.
2. The screen shows `PI #N` with its MACs. Write N on the Pi.
3. About 30 seconds later it powers off (the green light stops). Move the card to the next Pi.

Booting the same Pi twice doesn't add a second row: rows are matched by serial number.

## Get the list

Put the card in the Mac and open `/Volumes/bootfs/macs.csv`:

```
number,serial,model,ethernet_mac,wifi_mac
1,10000000abcd1234,Raspberry Pi 4 Model B Rev 1.5,dc:a6:32:..,dc:a6:32:..
```

## Put the card back to normal

```bash
cp /Volumes/bootfs/cmdline.txt.orig /Volumes/bootfs/cmdline.txt
```
