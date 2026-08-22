# Wallpaper Switcher

A small PySide6 + QML wallpaper browser built from `qt-app-template`.

It keeps the template's theme-engine integration and compact desktop visual system, but replaces the generic demo pages with one focused wallpaper picker.

## Controls

- `Left` / `Right`: move through wallpapers
- click a thumbnail: select that wallpaper
- `Enter` / `Return`: apply the selected wallpaper
- `R`: rescan the wallpaper folder

The large preview uses the currently selected image. Applying a wallpaper uses Hyprpaper IPC through `hyprctl`.

## Wallpaper folder

By default the app reads images from:

```text
./wallpapers/
```

Supported extensions are PNG, JPG/JPEG, WebP, BMP, and JXL.

You can point the app at another directory with:

```bash
wallpaper-switcher --wallpapers ~/Pictures/wallpapers
```

## Install

```bash
bash install.sh
```

Then launch with:

```bash
wallpaper-switcher
```

The installer creates a local virtual environment and a launcher in `~/.local/bin`.

## Run without installing

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python app.py
```

## Theme integration

The app watches the same desktop theme contract as the original template:

```text
~/.config/theme-engine/generated/theme.json
```

Colors therefore follow the active semantic desktop theme automatically, with the template's neutral graphite palette as fallback.

## Architecture

```text
qml/Main.qml
    │
    ▼
AppBridge
    │
    ├── scan wallpaper directory
    ├── maintain selected index
    └── Hyprpaper IPC
```

QML owns presentation and keyboard/click interaction. Python owns filesystem scanning and wallpaper application.
