# FastMode

A tiny macOS menu bar toggle that stops Wi-Fi lag spikes caused by AWDL, the radio behind AirDrop and Continuity.

When AWDL is active, your Mac's Wi-Fi hops channels in the background, which can cause ping spikes and stutter on calls, games and remote desktop. FastMode keeps AWDL off ("Fast mode") and lets you switch AirDrop back on with one click when you need it. After 15 minutes it switches back to Fast mode on its own.

## How It Works

- **FastMode.app** sits in the menu bar. Left-click toggles between Fast mode (⚡) and AirDrop mode. Right-click for status and the auto-return option.
- **awdl-guard.sh** is a small root helper run by launchd. It reads a mode file and keeps `awdl0` down while the mode is `fast`.
- Quitting the app hands AWDL back to macOS, so AirDrop is never left broken.

## Requirements

- macOS 13 or later
- Xcode Command Line Tools (`xcode-select --install`) to build the app
- An admin password (once, to install the helper)

## Install

```bash
git clone https://github.com/davevictorine/fastmode.git
cd fastmode
./build.sh
./"Install FastMode.command"
```

You can also double-click `Install FastMode.command` in Finder. It builds the app if needed, installs the helper and adds FastMode to your login items. Look for the ⚡ in your menu bar.

## Uninstall

Double-click `Uninstall FastMode.command` (or run it in Terminal). It removes the app, the helper and the launchd jobs, and turns AWDL back on.

## Notes

- While Fast mode is on, AirDrop, Sidecar, Universal Control and some Continuity features won't work. Switch to AirDrop mode when you need them.
- A ⚠️ icon means Fast mode is selected but AWDL is still up, usually because the helper isn't running. Run the installer again.

## License

MIT. See [LICENSE](LICENSE).
