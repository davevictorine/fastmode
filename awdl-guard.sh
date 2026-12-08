#!/bin/zsh
# Runs as root via launchd. Keeps AWDL (Apple's AirDrop/Continuity radio) off while the
# mode file says "fast". When the mode switches to "airdrop", turns AWDL back on once and
# then leaves it to macOS. Any other content (or a missing file) means: do nothing.

STATE="/Library/Application Support/FastMode/mode"
last=""

while true; do
  mode=$(head -c 16 "$STATE" 2>/dev/null | tr -cd 'a-z')
  if [[ "$mode" == "fast" ]]; then
    if /sbin/ifconfig awdl0 2>/dev/null | head -1 | grep -q 'flags=[0-9a-f]*<UP'; then
      /sbin/ifconfig awdl0 down
    fi
  elif [[ "$mode" == "airdrop" && "$last" == "fast" ]]; then
    /sbin/ifconfig awdl0 up
  fi
  last=$mode
  sleep 1
done
