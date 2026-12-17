# TouchPanel

A dedicated touchscreen control panel for Windows, built with Flutter. TouchPanel turns a spare screen (or a small touchscreen) into a macro pad and control surface: media controls, volume, clipboard, notes, app launchers and network tools.


## Screenshots

![TouchPanel - touch interface](docs/screenshots/touch.png)

## Features

- **Media screen** — playback controls and now-playing actions
- **Volume control** — system volume slider and mute
- **Macro pad** — customizable buttons with press animations (`macropad_button.dart`)
- **Clipboard manager** — recent clipboard history
- **Apps & tools** — launch installed applications, run utility actions
- **Notes & projects** — quick local notes and project shortcuts
- **Network screen** — network info and quick actions
- **Startup service** — auto-launch with Windows
- **Local persistence** — Hive storage

## Tech Stack

Flutter / Dart, Hive (local storage), Windows target, Inno Setup installer (`installer.iss`)

## Getting Started

```bash
flutter pub get
flutter run -d windows
```

To build the installer, compile with `installer.iss` in Inno Setup.

## Project Layout

```
touch/
├── lib/
│   ├── main.dart
│   ├── app/            # app shell, routes, theme
│   ├── screens/        # home, media, volume, clipboard, apps, notes, network, tools, settings
│   ├── services/       # media, volume, clipboard, display, network, storage, startup
│   ├── models/         # panel actions
│   └── widgets/        # macro pad button, media controls, volume control
├── windows/            # Windows runner
├── installer.iss       # Inno Setup installer script
└── test/
```

## Status

Early development — core screens and services are functional; expect rough edges.

---

**About the author:** I'm Aarav, a 15-year-old developer, and this project is one of my self-taught experiments. Found a bug or have an idea? Open an issue — I'd love to hear it.