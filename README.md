# Mic Loopback

A KDE Plasma widget to control microphone loopback from your system tray.

## Features

- Toggle loopback on/off
- Adjust volume (0-200%)
- Saves your settings

## Requirements

- KDE Plasma 6
- PipeWire (with `wpctl` and `pw-loopback`)

## Installation

Download `miclbk.plasmoid` and double-click, or run:

```bash
kpackagetool6 -t Plasma/Applet -i miclbk.plasmoid
```

## Usage

1. Add widget to panel: right-click panel → "Add Widgets" → search "Mic Loopback"
2. Click icon to open popup
3. Use switch to enable/disable loopback
4. Use slider to adjust volume

## Uninstall

```bash
kpackagetool6 -t Plasma/Applet -r miclbk
```

## How it works

Creates a virtual connection from your default microphone to your default output using PipeWire's `pw-loopback`.

## License

MIT