#!/bin/zsh
# Double-click to remove FastMode completely and hand AirDrop back to macOS.
UIDN=$(id -u)
echo "Removing FastMode. Enter your Mac login password if asked."

launchctl bootout gui/$UIDN "$HOME/Library/LaunchAgents/local.fastmode.menubar.plist" 2>/dev/null
pkill -x FastMode 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/local.fastmode.menubar.plist"
rm -rf "$HOME/Applications/FastMode.app"

sudo launchctl bootout system /Library/LaunchDaemons/local.fastmode.awdl-guard.plist 2>/dev/null
sudo rm -f /Library/LaunchDaemons/local.fastmode.awdl-guard.plist
sudo rm -rf "/Library/Application Support/FastMode"
sudo ifconfig awdl0 up

echo
echo "FastMode removed. AirDrop is back to normal. You can close this window."
