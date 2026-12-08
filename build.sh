#!/bin/zsh
# Builds FastMode.app from FastMode.swift (needs Xcode Command Line Tools).
set -e
cd "$(dirname "$0")"
rm -rf FastMode.app
mkdir -p FastMode.app/Contents/MacOS
cat > FastMode.app/Contents/Info.plist <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>local.fastmode.menubar</string>
  <key>CFBundleName</key><string>FastMode</string>
  <key>CFBundleExecutable</key><string>FastMode</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
</dict></plist>
EOF
swiftc -O -o FastMode.app/Contents/MacOS/FastMode FastMode.swift -framework AppKit
codesign --force -s - FastMode.app
echo "Built FastMode.app"
