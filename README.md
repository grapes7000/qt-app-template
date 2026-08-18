# qt-app-template

A reusable Linux desktop application shell built from the generic frontend architecture in `pwmgr`.

The template uses **PySide6 + Qt Quick/QML** with a deliberately small Python/QML boundary and tight integration with the `grapes7000/themes` desktop theme contract.

## What is included

- launchable PySide6 application bootstrap;
- reusable QML application window with sidebar navigation and page stack;
- generic Python `AppBridge` exposed to QML;
- reusable themed Card, PrimaryButton, and SidebarButton components;
- example Home, Components, and Settings pages;
- live theme-engine integration through `~/.config/theme-engine/generated/theme.json`;
- per-token fallback palette when the theme engine is absent or a contract field is missing;
- live reload when the theme contract is atomically replaced;
- `QT_APP_THEME_CONTRACT` override for development/testing;
- simple virtualenv installer.

## Run it

```bash
git clone git@github.com:grapes7000/qt-app-template.git
cd qt-app-template
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python app.py
```

Or install a user launcher:

```bash
bash install.sh
qt-app-template
```

If `~/.local/bin` is not on your PATH, launch with:

```bash
~/.local/bin/qt-app-template
```

## Architecture

```text
QML pages/components
        │
        ▼
    AppBridge
        │
        ▼
Python services / adapters
        │
        ▼
Library, daemon, RPC, socket, DBus, CLI, etc.
```

Keep QML focused on presentation. Downstream applications should put business logic in separate Python services and expose only intentional properties, signals, and slots through the bridge.

`theme_engine.py` is a separate cross-cutting service. It reads the desktop theme contract, maps semantic roles into UI tokens, and exposes the resolved palette to the `Theme.qml` singleton.

## Repository layout

```text
app.py                 application bootstrap
bridge.py              generic QML-facing controller
theme_engine.py        theme contract adapter + live watcher
requirements.txt       runtime dependency
install.sh             local virtualenv/user launcher installer
qml/
  Main.qml             window/navigation shell
  components/          reusable UI primitives
  pages/               example replaceable pages
  theme/
    Theme.qml          QML theme singleton
    qmldir
```

## Turning this into another application

1. Copy or use this repository as a GitHub template.
2. Rename the application in `app.py` or pass `--name`.
3. Replace the demo methods in `AppBridge` with a narrow controller API.
4. Put real backend logic in dedicated service modules rather than in QML.
5. Replace the example pages with app-specific pages.
6. Keep reusable controls tied to semantic `Theme` tokens rather than hardcoded colors.

## Electrum frontend direction

This template is intentionally suitable for a future Electrum frontend, but it should **not** reimplement wallet cryptography or key handling in QML.

A preferred shape is:

```text
QML wallet UI
    │
    ▼
WalletBridge
    │
    ▼
Electrum adapter/service
    │
    ▼
Electrum's existing wallet/network/signing logic
```

The UI can own presentation, navigation, confirmations, transaction views, receive/send forms, and status surfaces while Electrum remains responsible for wallet files, keys, signing, transaction construction, networking, and hardware-wallet behavior.

For a watch-only frontend, the bridge can start with read-only wallet metadata, balances, addresses, history, invoices, and network status before any signing-capable functionality is introduced.

## Theme contract

Default path:

```text
~/.config/theme-engine/generated/theme.json
```

Override it with:

```bash
QT_APP_THEME_CONTRACT=/path/to/theme.json .venv/bin/python app.py
```

The adapter consumes semantic roles such as `bg`, `surface_0`, `text`, `text_dim`, `accent`, `focus`, `warning`, `success`, `urgent`, and related roles. Missing roles fall back individually, so a partial theme does not break the UI.
