#!/bin/zsh
# Double-click to install FastMode. Asks for your Mac password once (for the background helper).
set -e
cd "$(dirname "$0")"
[[ -d FastMode.app ]] || ./build.sh
ME=$(id -un)
UIDN=$(id -u)
SUPPORT="/Library/Application Support/FastMode"
DAEMON=/Library/LaunchDaemons/local.fastmode.awdl-guard.plist
AGENT="$HOME/Library/LaunchAgents/local.fastmode.menubar.plist"
APP="$HOME/Applications/FastMode.app"

echo "Installing FastMode. Enter your Mac login password if asked."

# 1. Root helper + mode file (the mode file is yours, so clicking the icon needs no password)
sudo mkdir -p "$SUPPORT"
sudo install -o root -g wheel -m 755 awdl-guard.sh "$SUPPORT/awdl-guard.sh"
echo fast | sudo tee "$SUPPORT/mode" >/dev/null
sudo chown "$ME":staff "$SUPPORT/mode"
sudo chmod 644 "$SUPPORT/mode"

sudo tee "$DAEMON" >/dev/null <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>local.fastmode.awdl-guard</string>
  <key>ProgramArguments</key><array><string>/bin/zsh</string><string>$SUPPORT/awdl-guard.sh</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
</dict></plist>
EOF
sudo chown root:wheel "$DAEMON"; sudo chmod 644 "$DAEMON"
sudo launchctl bootout system "$DAEMON" 2>/dev/null || true
sudo launchctl bootstrap system "$DAEMON"

# 2. Menu bar app, started at login
mkdir -p "$HOME/Applications" "$HOME/Library/LaunchAgents"
pkill -x FastMode 2>/dev/null || true
rm -rf "$APP"
cp -R FastMode.app "$APP"

cat > "$AGENT" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>local.fastmode.menubar</string>
  <key>ProgramArguments</key><array><string>$APP/Contents/MacOS/FastMode</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
</dict></plist>
EOF
launchctl bootout gui/$UIDN "$AGENT" 2>/dev/null || true
launchctl bootstrap gui/$UIDN "$AGENT"

echo
echo "Done. Look for the ⚡ in your menu bar."
echo "Click it to switch between Fast mode and AirDrop mode. Right-click for options."
echo "You can close this window."
