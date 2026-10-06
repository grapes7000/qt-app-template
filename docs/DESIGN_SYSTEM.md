## Design decision: prototype the look before finalizing control APIs

This is a **design exploration first**, not a mandate to prebuild 10 settled widgets. Slice 1 checkpoint A should be a tiny QML playground (connected tabs, variants of buttons, clean inputs/panels, editable sizes/colors, comparison views) inside the launchable template. The user experiments, potentially in Figma too, and explicitly approves the design before a separately authorized checkpoint B stabilizes the production components and tokens. Do not lock in a fully beveled Windows-95 aesthetic: depth belongs only on active tabs and small buttons; other areas stay modern/flat.

### Portable, app-independent geometry file

Design and implement a dedicated `design/geometry.json` file with `schema_version`, `units: "logical_px"`, and a `geometry` object with purpose-named numbers. For example: `controlHeight`, `tabHeight`, `toolbarHeight`, `radiusControl`, `radiusPanel`, `spacingSmall`, `spacingMedium`, `sidebarWidth`. Do not bake these into each QML button/tab. Reactively expose them as semantic Metrics properties loaded/validated by a small reusable Python/QML loader (exact API to be planned). A copied JSON can be moved to a new app that includes the compatible loader; the file by itself does not restyle unrelated Qt applications. Color tokens remain distinct.

Provide an exact schema, acceptable numeric ranges and atomic import validation; support local Studio overrides, reset and independent JSON export. Distinguish repo baseline file, external desktop theme colors, and user-local preview overrides; NEVER accidentally edit `~/.config/theme-engine/generated/theme.json`. Document the import path and test reuse on a second example QML page. The values should be editable live at checkpoint A, but their **visual defaults remain provisional until approval**.

# Design-system architecture and component contracts

This is an implementation **specification**, not a claim that the described components exist. See docs/CURRENT_STATE.md.

## Why this lives in qt-app-template

For now **do not create a second repository**. The template itself is the launchable workshop, source of reusable QML controls, and starter for future apps. A new app can be created by copying the template and replacing demo pages. This copies code; fixes to the original template will NOT propagate automatically. Only consider a separately versioned component library later if real maintenance warrants it.

## Existing architecture and compatibility

- app.py: QGuiApplication + QQmlApplicationEngine, loads qml/Main.qml.
- bridge.py: minimal example Python/QML application bridge; not a design-token store.
- theme_engine.py: reads the desktop theme contract and watches for file replacement. Preserve contract path and QT_APP_THEME_CONTRACT.
- qml/theme/Theme.qml: current single QML color/geometry/type token owner; keep public old names usable or migrate callers safely.
- qml/components: Card, PrimaryButton and SidebarButton. Adapt to the new primitives; don't delete their functionality accidentally.
- qml/pages/ComponentsPage.qml: initial gallery seed. Expand it rather than creating an unrelated standalone widget application.

Use **Qt Quick/QML**, not Python QWidget/QSS for the new production design components. An agent must inspect actual installed Qt/PySide APIs before choosing import/module packaging and test compatibility.

## Rule 1: semantic purpose beats visual appearance

Controls should specify **intent**, never raw colors or ad hoc pixels.

Good:
~~~
AppButton {
    text: "Save"
    variant: "secondary"
}
~~~

Good inside implementation:
~~~
implicitHeight: Metrics.controlHeight
radius: Metrics.radiusControl
color: Theme.controlFace
~~~

Avoid in application pages:
~~~
Rectangle { color: "#E7E7E9"; radius: 4; height: 30 }
~~~

Prefer purpose-based names: tabHeight / radiusControl / workspaceBackground / inputBorder. Maintain base spacing/font size scales for interpolation, but component APIs should not need to know the exact colors.

## Rule 2: four token groups

Proposed names are advisory. During Slice 1 plan, choose exact singleton names and a strategy preserving current Theme property reads. Keep source-of-truth singular for each token; no duplicated mutable values in two independent singletons.

### A. Theme (semantic colors)

Suggested public roles:

| Role | Semantic purpose |
| --- | --- |
| appBackground | outer app background |
| chromeBackground | menu/toolbar/application chrome (flat) |
| workspaceBackground | content/editing surface, mostly white in light mode |
| panelBackground | secondary flat panel |
| textPrimary / textSecondary / textMuted | text hierarchy |
| divider / border / borderStrong | hairlines and outlines |
| accent / focusRing / selection | primary highlight and keyboard focus |
| controlFace / controlHover / controlPressed | button surface states |
| controlHighlight / controlShadow | very subtle 1 px button edge lighting |
| tabActive / tabInactive / tabEdge | raised connected tab treatment |
| inputBackground / inputBorder | flat input fields (NOT recessed bevel) |
| onAccent | foreground readable on accent surface |
| success / warning / danger / info | semantic status colors |

Use existing surface/background names as compatibility aliases where practical. Do not change the external theme-engine schema without explicit scope; map its generic palette roles into these derived app-specific tokens with safe fallback/contrast. Prefer controlled light/dark variants. Token computation needs real QML reactivity when external theme or Studio overrides change.

### B. Metrics (spacing, sizing, radius)

Representative defaults, subject to visual Studio tuning:

| Token | Initial px | Consumer |
| --- | ---: | --- |
| spacing2 / spacing4 / spacing6 / spacing8 | 2 / 4 / 6 / 8 | tiny gaps |
| spacing12 / spacing16 / spacing24 | 12 / 16 / 24 | common layouts |
| controlHeight | 30 | ordinary controls |
| controlHeightSmall | 26 | compact controls |
| tabHeight | 32 | primary tab row |
| compactTabHeight | 26 | secondary tabs |
| toolbarHeight | 34 | chrome |
| statusBarHeight | 22 | flat status |
| radiusControl | 4 | small clickable controls |
| radiusPanel | 4 | structural panes where needed |
| radiusTab | 4 | upper tab corners only |
| radiusPopup | 8 | menus/dialogs |
| dividerWidth | 1 | hairline |
| controlEdgeWidth | 1 | button/tab highlights (subtle) |
| sidebarWidth | 196 | starter shell |
| contentMargin | 16 | working margins |

Do not blindly apply corner rounding everywhere. Splitter bars and panels are flat, not embossed. If QML must snap 1 px lines for device pixel ratio, test results at common scaling.

### C. Typography

UI family (system/overridden); monospace family; named roles caption/body/control/section/title with font sizes and weights. Defaults should roughly match current 10–16 px compact desktop text. Demo/test typography with long labels, word wrap and selected/focused states. Keep user font override precedence explicit.

### D. Motion

Semantic durations such as instant/fast/normal and easing, with a reduced-motion option. Hover/pressed changes can be instantaneous; never add glossy/parallax animation just to demonstrate motion.

## Rule 3: global palette versus app-local Studio overrides

Recommended precedence for each value, with provenance visible in the token editor:

1. Built-in fallback (dark/light).
2. Existing external theme-engine contract resolved by Python.
3. In-memory Studio edits / loaded user preset for this app instance.

Required behavior:
- QML components update immediately after an edit.
- Reset Studio overrides without modifying the external theme.
- Existing theme_engine.py file watcher updates non-overridden values while a preview session is active; overridden values remain explicitly marked overridden.
- Export exact resolved values as readable versioned JSON; no Python object representations or opaque code.
- Import validates schema version, recognized token names, colors, value types, numeric min/max; unknown fields have documented handling (e.g. ignored with warning). Malformed import must not partially change active UI.
- Presets stored below XDG_CONFIG_HOME/qt-app-template (fallback ~/.config/qt-app-template) or equivalent app-specific Qt settings; never store presets in the git working tree unless explicitly exported there.
- File dialog Save/Load paths and errors are visible to the user. No silent writes or theme corruption.
- Resetting to current external/built-in theme must work after app relaunch.

Example target *shape*, not a locked schema:
~~~
{
  "schema_version": 1,
  "name": "My workstation",
  "tokens": {
    "color.controlFace": "#F1F1F2",
    "color.tabInactive": "#E6E6E8",
    "metrics.controlHeight": 30,
    "metrics.radiusControl": 4,
    "type.bodySize": 12
  }
}
~~~

The exact schema/version must be documented and tested before implementation.

## Rule 4: depth only where it helps

The reference tab style is the signature feature.

Tabs:
- Active: white/near-white face joined to content; hide the bottom border at the seam.
- Inactive: pale-gray face, subtly behind selected tab.
- Tiny 1 px border shading, light at top/left, mild darker at bottom/right.
- Top corners about 4 px; bottom square.
- Adjacent tabs with little/no gap. No pill/segmented-card tabs.

Buttons:
- Resemble the tab's material **very subtly**, not old Windows 95.
- Subtle 1 px highlight (top/left) and shadow (bottom/right); pressed state can invert edges and move content by 1 px.
- Primary accent controls must still have readable contrast.
- Other regions—work surfaces, toolbars, title rows, editor containers, tables, sidebar backgrounds, splitters, status bar—stay flat.

Example *light-mode reference only* (not hardcode into components): workspace #FFFFFF, application #F5F5F6, inactive tab #E6E6E8, button #F1F1F2, edge highlight #FAFAFB, subtle shadow #D1D2D5, divider #D7D8DC. For dark themes, derive equivalent contrast appropriately.

## Rule 5: component APIs are reusable

All shipped components should have:
- A readable QML-facing API for caller content/state (properties, signals, slots and content aliases where necessary).
- Consistent enabled, hover, pressed, selected, focus and disabled states.
- Clear supported variants (button primary/secondary/ghost/danger; component-specific variants when justified).
- Accessibility name/role/focus order, keyboard support and high enough text contrast.
- No hard-wired app state, page identifiers, Python service method, global special-case parent ID, or hardcoded theme color.

### Slice 1 family examples

| Name (advisory) | Expected public API |
| --- | --- |
| AppButton | text, variant, enabled, clicked; optional icon |
| IconButton | icon, accessibleName, tooltip, clicked |
| AppTextField | text, placeholderText, validator/error state, enabled, accepted |
| SearchField | text, placeholder, clear(), search/accepted signal |
| WorkspaceTabs/AppTabBar | model or content children, currentIndex, change signal |
| Divider | orientation, thickness from tokens |
| SectionHeader | title, metadata, caller-supplied action slot |
| Panel | unrestricted content slot, optional role |
| AppToolbar | unrestricted actions slot, compact style |
| NavItem | icon/text, selected/hover/clicked |

Prefer using Qt Quick Controls foundational behavior instead of writing fragile raw MouseArea-only replacements.

### Slice 2 family examples

AppCheckBox; AppSwitch; RadioGroup; AppComboBox; MenuButton/ContextMenu; AppDialog; AppTooltip; ToastHost; Badge/StatusTag; AppProgressIndicator; FormField; AppStatusBar. A light QML TableView example can demonstrate styling, without inventing a data model library.

Don't create both AppPrimaryButton and AppSecondaryButton if one AppButton variant safely supports both; compatibility wrappers are allowed.

## Rule 6: gallery is a real consumer

The gallery is part of the executable template:
- It imports the exact same components future pages will import.
- Each section has interactive examples and visible states, not screenshots.
- Values displayed in the Studio equal actual resolved token values.
- Changes in the Studio update instances already on screen.
- The Settings and example Python bridge remain demonstrable.
- Gallery components should be usable in a second app page with only normal QML imports and no custom hardcoded styling.

Example of what a downstream app page should eventually be able to do:
~~~
import QtQuick
import QtQuick.Layouts
import "../components"
// import chosen design singleton module, according to implemented API

ColumnLayout {
    AppToolbar {
        AppButton { text: "Open"; variant: "secondary" }
        AppButton { text: "Save"; variant: "primary" }
    }
    WorkspaceTabs {
        // public page content API defined by implementation
    }
    Panel {
        // arbitrary application-specific widget content
    }
}
~~~

The snippets illustrate API intent; agent must replace them with **executable examples** once APIs are finalized.

## Rule 7: layout primitives, not a window manager

Slice 2 can contain basic Qt Quick SplitView-backed split pane geometry, show/hide left/right panels, and a vertical split in the main work area. Optional app-local visibility/split size persistence and Reset Layout. No arbitrary nested drag/drop docking or tab tear-off. See docs/ROADMAP.md.

## Portability checklist for every new component

1. Does it work with no external desktop theme file?
2. Does it update when the theme contract changes on disk?
3. Does a Studio token override update it without restarting?
4. Can two unrelated pages import and use it?
5. Does it avoid app-specific bridge or Python service names?
6. Does it handle keyboard/hover/disabled/focus appropriately?
7. Does the API let the caller insert data/action handlers without editing internal visuals?
8. Can the gallery show it at normal laptop resolution without clipping?
9. Does a copied template run without access to pwmgr or other local repos?
10. Is its role/API documented with a tiny usage example?

Do not optimize for theoretical cross-language compatibility; optimize for reliable PySide6/Qt Quick/QML reuse first.
