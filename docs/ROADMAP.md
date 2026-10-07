## Build order clarification: two slices, with a visual checkpoint first

**Slice 1, checkpoint A — exploratory visual demo FIRST.** Plan and, after approval, build a very small runnable Qt Quick/QML playground from existing app.py: representative connected white active/gray inactive tabs, a couple of subtly tactile button options, clean flat inputs/panels, controls to change radius/heights/spacing/padding/neutral colors live, and comparison states. Show precise current numbers and export/import portable geometry JSON. Keep these examples provisional. User should try the demo and may compare a Figma design. **STOP and get explicit visual approval before formalizing reusable components**.

**Slice 1, checkpoint B — finished foundations.** Only with separate plan/approval, finalize semantic Theme/Metrics/Typography/Motion, approximately 8–10 production QML control families, full gallery/token inspector/editor/presets and cross-page reuse. Use chosen aesthetics from checkpoint A. Slice 1 acceptance criteria below apply to the entire finished slice, not checkpoint A. Checkpoint A only needs a functioning demo, live changes, portable JSON and a basic smoke test.

**Slice 2 — extended components and simple SplitView playground** as already described. No arbitrary IDE docking system.

### Portable geometry contract (required from checkpoint A onward)

A standalone, versioned JSON file such as `design/geometry.json` is the semantic source of baseline sizing. Illustrative shape:

```json
{
  "schema_version": 1,
  "units": "logical_px",
  "geometry": {
    "controlHeight": 28,
    "tabHeight": 32,
    "radiusControl": 4,
    "radiusPanel": 6,
    "spacingSmall": 8,
    "spacingMedium": 12,
    "sidebarWidth": 220
  }
}
```

The implementation must specify final allowed keys, validation/ranges, loading precedence, and how a compatible new PySide6/QML app imports the file. Geometry values propagate through reactive semantic properties such as `Metrics.radiusControl`, never scattered hardcoded numbers. Color themes are independent. An app-local preview override must not overwrite baseline repo JSON or the external `theme-engine` file unless the user explicitly exports. Export/import geometry separately from the full colors/typography preset; error on invalid versions without partial changes.

Checkpoint A gate:
- [x] Playground launches using the actual QML template. (2026-10-06: bounded xcb GUI launch and offscreen QML smoke)
- [x] Real visual variants can be adjusted interactively and show exact values. (2026-10-06: reactive QML property tests and light/dark render inspection; user design review pending)
- [x] Portable geometry JSON exports/imports and uses semantic logical-pixel values. (2026-10-06: round-trip, invalid-schema and copied second-app tests)
- [x] Existing theme/bridge demos are intact, large surfaces remain flat. (2026-10-06: QML and theme/bridge checks; rendered preview inspection)
- [ ] OpenCode stops for visual review before building checkpoint B.

# Two-slice roadmap: reusable Qt design system and visual studio

**Status:** checkpoint A prototype built and tested (2026-10-06), awaiting user visual approval. The rest of Slice 1 and all of Slice 2 remain specifications; read docs/CURRENT_STATE.md and the code first.

## Product goal

Make the existing qt-app-template a **launchable PySide6 + Qt Quick/QML visual workshop** and reusable starter for future small Linux desktop apps. Users should be able to:
- See every shared component, in normal/hover/pressed/focus/disabled/error states.
- Edit semantic colors, geometry, typography (and later motion) **live** in one place.
- Save a named app-local preset and export/import a small readable JSON manifest of exact token values to hand to Codex/OpenCode or carry to a copied app.
- Compose application-specific pages from the same components, rather than restyling handmade controls each time.
- Explore a simple multi-pane workspace without building an IDE.

Preserve the existing Python/QML boundary and external desktop theme integration. This remains **one repo**; no separate qt-ui-kit yet. Existing apps copied from the template do NOT auto-update when this repo changes; document this honestly.

## Non-negotiable visual guidance

The reference is the user's clean classic connected tab: inactive tabs pale gray, selected tab nearly white and attached to its content pane, subtle 1 px top/left highlight and bottom/right shade. A small button may echo that depth.

Everything else stays flat, bright, calm: white editing/work surfaces, thin hairlines, low-radius corners, compact modern/Zed-like spacing. Do **not** bevel whole panels, table headings, titlebars, toolbars, or text editors. No all-gray Windows-95 imitation. Dark mode must still work.

## Slice 1 — Foundations + launchable Design System Studio

### Goal

A usable app that runs from existing app.py and displays **real reusable components** alongside a **live token editor**. Slice 1 must stand on its own and feel useful before Slice 2 starts.

### 1A. Token model and compatibility

- Keep current theme_engine.py contract and watcher; do not modify external ~/.config/theme-engine/generated/theme.json when the user edits a preview.
- Design clear singletons/namespaces (e.g. Theme, Metrics, Typography, Motion; decide exact module names in the plan). Existing Theme.qml roles/values should remain usable via aliases while migrating internal consumers.
- Semantic color roles: app/background, chrome, work surface, secondary panel, text primary/secondary/muted, neutral divider/border, accent/focus/selection, button face/hover/pressed + small highlight/shadow, tab selected/inactive/edge, input face/border, success/warning/error/info.
- Purpose-based metrics: controlHeight, toolbarHeight, tabHeight, compactTabHeight, spacing scale, control/panel/tab radius, page/content insets, edge width, sidebar width. Avoid hardcoded sizes in components.
- Type roles: UI family, monospace family, body/control/section/title/caption font sizes and weights.
- Motion roles: fast/normal duration and reduced-motion accommodation, even if most Slice-1 components don't animate.
- Clarify precedence: built-in fallback → external theme-contract roles → optional app-local Studio overrides. Reset returns to the currently resolved external/built-in palette. Values remain reactive.
- Export a complete **resolved** token snapshot in stable, human-readable JSON with schema version. Import must validate types/ranges and reject invalid data without corrupting the current state. Save/read named presets under app-specific XDG config location (not beside code and not in theme-engine global contract).
- Optional: add a session-only light/dark comparison, but preserve actual external theme when reset.

### 1B. Reusable components (functional, not just painted examples)

Build the smallest coherent QML API, preferring Qt Quick Controls 2 bases where they give correct behavior:

| Component family | Minimum public behavior |
| --- | --- |
| AppButton | text, enabled, clicked, semantic variant (primary/secondary/ghost/danger), visual pressed/hover/focus/disabled |
| IconButton | icon source/name or text fallback, tooltip/accessibility label, action |
| AppTextField | placeholder, value/text, focus, disabled, validation/error presentation; usable in forms |
| SearchField | clear action, value/text, search icon/fallback, focus behavior |
| WorkspaceTabs / AppTabBar | selected/inactive/hover/keyboard states, correct content connection, associated page switching; top-rounded selected style |
| Divider | horizontal/vertical 1 px, semantic border color |
| SectionHeader | title, optional metadata, caller-supplied actions/slot |
| Panel | flat structural body with default slot; does not force a card header/subtitle |
| AppToolbar | quiet flat region with caller-supplied actions/content |
| NavItem | selected/hover/icon/text state; quiet modern side navigation |

Existing Card/PrimaryButton/SidebarButton must either use shared tokens/components or be compatible wrappers, with existing pages still launching. A fixed title+subtitle Card is not the only allowable container.

#### API requirements

- Stable, documented properties, signals, default content slots, and semantics.
- No app/domain specific names or backend calls inside shared controls.
- Styling derives from tokens; variants map to semantic roles, not copied QML files with magic colors.
- Accessible names/roles, keyboard activation, visible focus and reasonable disabled contrast.
- Shared components import successfully on at least two pages and aren't coupled to a single parent/root object.

### 1C. Gallery / interactive studio

Extend or replace the current Components page with a **real interactive gallery** while keeping the example Python bridge accessible.

A simple nav structure is enough: Components, Tokens/Theme Editor, Layouts (placeholder until Slice 2), Settings/Bridge demo.

- Gallery sections: Buttons, Inputs/Search, Tabs, Section Headers/Panels, Toolbar/Nav, Typography, semantic color swatches. Every actual Slice-1 component must be shown.
- Show useful states (normal, hover, pressed, focused, disabled; validation error for text inputs). Disabled/focus example can be toggled if necessary.
- Gallery must instantiate production QML components and exercise their signals; don't duplicate their visuals in throwaway rectangles.
- Token editor with labeled sliders/spinboxes for sizes, radii, paddings, font size and controls for colors (hex entry + preview); changes appear immediately across gallery and shell.
- Buttons for Reset to resolved theme, Save Preset, Load Preset, Export JSON, Import JSON. Handle cancel/errors explicitly; no silent overwrite.
- Show currently resolved semantic roles and exact values in a token inspector for copying.
- Keep editing compact, usable at typical laptop widths, keyboard navigable, scrollable where required.

### Slice 1 acceptance gates — all must be true

- [ ] A clean PySide6 installation launches existing app.py and shows gallery + live theme editing.
- [ ] Existing Home/Settings/bridge functionality remains accessible, or is intentionally preserved behind equivalent navigation.
- [ ] Changing **one** token (e.g. controlHeight or radiusControl) visibly and consistently changes multiple production controls; a color change propagates to each relevant surface.
- [ ] All 10 families above are real importable QML components with understandable APIs; same component imported by more than one consumer.
- [ ] Tabs have connected active white / gray inactive appearance; surrounding large surfaces remain flat, modern, and white.
- [ ] Existing desktop theme contract and live reload still work; app-local preview changes never write to the external theme-engine file.
- [ ] Named preset save/reload, export/import, malformed JSON handling, reset, and missing-contract fallbacks are verified.
- [ ] Focus, hover, pressed, disabled, click and typing behavior work in relevant examples.
- [ ] Tests/smoke checks in docs/TESTING.md run; real GUI launch attempted when a display is available, otherwise note limitation.
- [ ] README, component usage docs, and CURRENT_STATE are updated with what was actually built.
- [ ] Do not proceed automatically to Slice 2.

## Slice 2 — Extended controls + practical layout playground

**Prerequisite:** Slice 1 tested, accepted, and recorded as complete. Plan and ask approval again.

### 2A. Additional reusable components

Build and gallery-demonstrate:
- AppCheckBox, RadioGroup, AppSwitch, ComboBox/Select
- MenuButton and context/popup menu patterns
- AppDialog with confirm/cancel and keyboard escape/focus handling
- Tooltip (can reuse built-in wrapped behavior)
- Toast / transient notification host with timeout and dismissal
- Badge/StatusTag and ProgressIndicator
- optional form field wrapper for label/help/error
- Table styling example based on Qt Quick table model and semantic tokens (avoid a full data framework)
- AppStatusBar as a flat low-profile structural element

Variants/states still derive exclusively from tokens. Prefer wrapping existing Qt behavior instead of reimplementing interactions.

### 2B. Layout playground, explicitly NOT an IDE

Create a **separate Layouts page** that uses reusable QML layout primitives:
- AppShell / WorkspaceShell (optional convenience), simple Sidebar, Pane, PaneHeader, AppStatusBar.
- A basic horizontal Qt Quick SplitView: optional left tool region | flexible center content | optional right tool region.
- A vertical SplitView in center: Scratchpad above Final Document (sample content only).
- Users can resize splits, toggle left/right panes, select among a couple of example compositions, and restore defaults.
- Store only straightforward pane visibility and split proportions in app-local settings, with safe handling of invalid/restored sizes.
- Keep sample content portable and clearly replaceable by an app's own QML pages.

**Explicit exclusions**: freeform drag-to-dock, arbitrary nested docking trees, tearing tabs to floating windows, multi-window layouts, persistent layouts serialized as tree graphs, terminal/code editor, AI IDE, extension system. Do not add an external pane-management library.

### 2C. Hardening and documentation

- Keyboard-only navigation, accessible names/roles/descriptions, visible focus, contrast and disabled/error states for all shipped controls.
- Responsive layout at at least typical 860x560 / 1120x720 and a narrower workable size; avoid clipping or unbounded width overflow.
- Theme/light/dark contrast and token override regression checks.
- Add focused tests on token resolution/override, importability, interactions, serialization, and layout-state fallback.
- Provide minimal copy-and-paste app-integration examples showing how components/layout pieces can be imported into **another page in this same repo** and subsequently copied with the template.
- Document the present limitation: copying a template produces a separate source snapshot; later upstream changes don't automatically propagate.

### Slice 2 acceptance gates

- [ ] Extended components work and are visible in gallery in relevant normal/focus/disabled states.
- [ ] Menus/dialogs/toasts are interactive and keyboard accessible.
- [ ] Layout page has movable splitter handles and working pane show/hide/reset, with sane app-local persistence.
- [ ] Layout is usable at the minimum supported window dimensions with no unreadable clipping.
- [ ] All components use common tokens and preserve external-theme/Studio-override behavior.
- [ ] Tests and launch smoke pass (or limitations reported), examples/docs updated.
- [ ] No arbitrary IDE docking code or new repo/package was introduced.

## When the slices are done

Stop, ask the user to assess the **look and component ergonomics** in the running studio. Any future qt-ui-kit extraction, advanced docking, shared package management or cross-app auto-updates needs a new explicit design decision and separate scope.

## Suggested sequence inside each approved slice

1. Inspect repo and Git state, write concise plan; wait for user approval.
2. Introduce token contracts with compatibility adapters and focused tests.
3. Build minimal production components one by one; prove reuse in app pages.
4. Build gallery/editor or playground against those same components.
5. Test, launch-check, document actual outcomes; stop at the slice boundary.

See docs/OPENCODE_WORKFLOW.md for exact copy/paste prompts.
