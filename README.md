# qt-app-template

## Design first: new OpenCode starting point

**Do the small demo before the finished design system.** Slice 1 begins with checkpoint A: a runnable QML playground for adjusting tabs, small buttons and semantic sizing/colors. Once the user has experimented (potentially with Figma concepts) and approved the look, checkpoint B implements the ~8–10 stable reusable components, complete gallery/editor and presets. Slice 2 remains extended controls and a simple split layout—not a VS Code-like IDE.

All geometry should be semantic, with an independently portable versioned file such as `design/geometry.json`; new compatible Qt apps can load a copy of that file with the matching loader. Colors remain separately themed. See [OpenCode instructions](docs/OPENCODE_WORKFLOW.md).

**Checkpoint A playground is now runnable:** launch `app.py`, choose **Components**, and adjust the tab/button/panel geometry or color samples live. Use **System**, **Light**, **Dark**, **Purple light**, and **Purple dark** to compare the active desktop theme, neutral monochrome references, and the preserved legacy purple light/dark palettes. Save or load one app-local preview, or export/import the standalone geometry JSON. See [the version-1 geometry contract and copy instructions](docs/GEOMETRY.md). The visual defaults and provisional controls await your review; the finished gallery and stable component APIs remain planned for checkpoint B.


## Design System Studio roadmap (checkpoint A prototype built)

We are evolving this **same repository** into a launchable visual workshop for making reusable PySide6/Qt Quick/QML components and tuning semantic UI tokens. No second UI-kit repo is required right now.

**Two approved scope boundaries, not yet code-complete:**
1. **Slice 1:** semantic Theme/Metrics/Typography/Motion tokens; production reusable buttons, icon buttons, inputs/search, connected active/inactive tabs, panels, section headers, toolbars/navigation; an interactive component gallery plus live token editor, saved presets and JSON import/export.
2. **Slice 2:** checkboxes, switches, radios, dropdowns, menus, dialogs, tooltips, toast, badges/progress, status bar and keyboard/accessibility improvements; a basic Qt Quick SplitView layout playground with optional side panes and an upper/lower work area.

The look is **modern, light, and flat** with subtle tactile 1 px depth on **tabs and small buttons only**. Do not make the entire app Windows 95 style. Do not build full VS Code/Zed drag-and-drop docking.

**For OpenCode:** read [AGENTS.md](AGENTS.md), then [the exact plan-first/build workflow](docs/OPENCODE_WORKFLOW.md). Other governing specs: [roadmap + acceptance criteria](docs/ROADMAP.md), [semantic design-system contracts](docs/DESIGN_SYSTEM.md), [tests](docs/TESTING.md), [truthful implementation status](docs/CURRENT_STATE.md).

The **current** Components page is a checkpoint-A playground of provisional controls; the full production gallery/editor described above is a future deliverable, not current functionality. OpenCode must plan and obtain approval for checkpoint B before writing its code.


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
- compact desktop design tokens for spacing, typography, radii, and control sizes;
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

## Visual design system

The shell uses a compact desktop-oriented visual grammar inspired by native macOS utilities and editors such as Zed without copying either one directly.

The core rules are:

- structural regions are separated primarily by 1 px hairlines rather than nested cards;
- page titles stay small (`16 px`) and semibold instead of using large web-style headings;
- normal UI copy is `12 px`, with restrained 10–13 px supporting sizes;
- controls are generally `30 px` high;
- the base spacing scale starts at 4 px and most common gaps are 6–16 px;
- normal corner radii stay in the 4–8 px range;
- sidebar navigation is quiet until hover/selection, with a small accent marker for the active page;
- color communicates state while layout, spacing, weight, and separators provide most hierarchy;
- the built-in fallback palette is neutral graphite/gray so the shell remains useful even without the external theme engine.

Geometry and color are intentionally separated. `Metrics.qml` reads portable `design/geometry.json`; the existing `Theme.qml` geometry names alias those metrics for compatibility. External themes override semantic **color** roles, while app-local previews can temporarily tune geometry and colors without changing the desktop contract. This lets downstream apps share dimensions while adopting different compatible desktop color themes.

For new components, prefer tokens such as:

```qml
Theme.textBody
Theme.textSection
Theme.controlHeight
Theme.spacingSmall
Theme.spacingMedium
Theme.radiusSmall
Theme.border
Theme.surfaceHover
Theme.accent
```

Avoid hardcoded colors, arbitrary radii, and one-off spacing values unless a component genuinely needs an exception.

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
    Theme.qml          QML theme + design-token singleton
    qmldir
```

## Turning this into another application

1. Copy or use this repository as a GitHub template.
2. Rename the application in `app.py` or pass `--name`.
3. Replace the demo methods in `AppBridge` with a narrow controller API.
4. Put real backend logic in dedicated service modules rather than in QML.
5. Replace the example pages with app-specific pages.
6. Keep reusable controls tied to semantic `Theme` tokens rather than hardcoded colors.
7. Reuse the geometry/type tokens so sibling apps keep the same compact desktop character even when their color themes differ.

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
