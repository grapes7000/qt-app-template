## New requirement: visual-first development

As of 2026-10-06 the user wants to prototype/tune the **visual look before committing to reusable component APIs**. The first incomplete checkpoint is Slice 1A: a small launchable QML playground with live editable values and app-independent versioned `design/geometry.json` import/export. Then stop for the user's visual review (including any Figma examples). After separate approval, complete Slice 1B with stabilized semantic tokens, 8–10 reusable components and the full gallery/editor. Only then Slice 2. This is **planned only; not implemented**.

The baseline geometry JSON is meant to be copied to other compatible apps together with a compatible reader. Size/radius/spacing values should flow through semantic properties. Color themes stay separate.

- [ ] Slice 1A: exploratory QML playground + portable geometry file + visual approval
- [ ] Slice 1B: production semantic controls, full component gallery and Studio
- [ ] Slice 2: extended controls and basic SplitView layout

# Current state / handoff

## Verified baseline at planning time (2026-10-06)

Read from main of grapes7000/qt-app-template (tree 1480599c552dc8632113404cfbd9afcec746c459).

**Already present**
- app.py boots a PySide6 QGuiApplication and loads qml/Main.qml using QQmlApplicationEngine.
- bridge.py exposes a small example AppBridge with signals/properties/slots.
- theme_engine.py reads ~/.config/theme-engine/generated/theme.json, supports QT_APP_THEME_CONTRACT override, resolves semantic roles, and watches for file replacement.
- qml/theme/Theme.qml supplies dark/light fallback palette, semantic-ish role colors, and fixed geometry/type values.
- qml/components/Card.qml, PrimaryButton.qml and SidebarButton.qml exist.
- qml/pages/HomePage.qml, ComponentsPage.qml, SettingsPage.qml and a sidebar navigation shell exist.
- requirements.txt currently specifies PySide6>=6.7,<7; install.sh creates .venv and user launcher.

**Not implemented as of that baseline**
- dedicated token namespaces for metrics/type/motion with compatibility checks;
- a consistent AppButton/ToolbarButton/IconButton, AppTextField/SearchField, reusable signature tabs, standalone Panel/SectionHeader, etc.;
- interactive gallery covering component states;
- live token editor, locally saved presets, JSON export/import, reset functionality;
- second-slice extended controls, split layout playground, keyboard/a11y regression tests;
- any arbitrary docking/IDE system (deliberately not planned).

Do not mark any of these implemented solely because they appear in docs.

## Slice status (edit only when verified)

- [ ] Slice 1 — Token foundations + launchable Studio gallery/editor
- [ ] Slice 2 — Extended components + simple layout playground

Use the full acceptance criteria in docs/ROADMAP.md, not just this checklist.

## OpenCode handoff rules

At the start of each session:
1. Inspect source, tests, git status, and this file (this snapshot may be stale).
2. Determine the first incomplete slice **by code and acceptance checks**, not just unchecked boxes.
3. Write a plan in chat and wait for approval.
4. Build the approved slice only. Run checks from docs/TESTING.md.
5. Update this file with accurate evidence: date, files/components delivered, tests and their results, known limitations, next slice. Never claim tests passed unless run.

## Design decision log

- One repository only for now; do not extract a shared UI-kit package during these slices.
- PySide6 + Qt Quick/QML remains the actual stack. QWidget/QSS mockups are visual references, not the architecture for this template.
- The template should itself launch as a visual studio/demo, while still being usable as the starter skeleton for future apps.
- Visual inspiration: white active connected tabs, muted gray inactive tabs, restrained tactile small buttons; surrounding layout remains modern and flat.
- We are explicitly not building a VS Code-style dock manager.
