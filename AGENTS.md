# Agent instructions (OpenCode and other coding agents)

## Mandatory prototype-first gate (overrides generic slice wording below)

**FIRST TASK = Slice 1 checkpoint A, NOT the final 8–10 controls.** Plan a minimal, launchable PySide6/QML visual playground using the existing app.py and few provisional tabs/buttons/inputs/panels. Let user edit geometry and colors live, compare looks, save/export numbers. STOP for hands-on design feedback and optional Figma reference. Only after a NEW explicit approval, plan/build checkpoint B: finalize semantic token APIs and production components/gallery. Slice 2 remains extended controls and simple SplitView. Do not create another repo or full VS Code docking system.

No style-dependent dimensions, radii, spacing, or padding hardcoded in app pages/controls. Define an independently portable versioned JSON contract (e.g. `design/geometry.json`), with semantic keys and numeric logical-pixel values. Load these into reactive QML metrics properties; support local Studio overrides and standalone JSON export/import. The user can copy the geometry JSON **with a compatible loader** into other apps to match dimensions without copying color themes. Do not write into the external desktop-theme contract. Test loading the copied file and invalid schema. Do not finalize aesthetic defaults before user reviews the visual demo.


This repository is a **PySide6 + Qt Quick/QML app template and future visual design-system studio**. The immediate job is the **two-slice plan** in docs/ROADMAP.md. Do not build a separate UI-kit repository, a VS Code clone, or a universal docking engine.

## Required reading before touching code

1. README.md — how to run the current app and existing contract.
2. docs/CURRENT_STATE.md — distinguish implemented code from plans.
3. docs/ROADMAP.md — find the first incomplete slice and its acceptance gates.
4. docs/DESIGN_SYSTEM.md — semantic tokens, component contracts, visual direction.
5. docs/OPENCODE_WORKFLOW.md — exact plan → approval → build procedure.
6. docs/TESTING.md — checks expected for each slice.
7. Inspect app.py, bridge.py, theme_engine.py, qml/Main.qml, qml/theme/Theme.qml, qml/components/*, qml/pages/*, and the current git state. Documentation is not proof that a feature exists.

## Mandatory interaction contract

When asked to "build the next slice" or similar:
- **PLAN FIRST**: inspect the actual source and git status, identify the first incomplete slice, and produce a short implementation plan (files, APIs, migration, tests, risks, scope). Do not change files during planning.
- **WAIT for explicit approval** before building. Never equate a request to plan with approval to write code.
- **BUILD ONLY ONE approved slice**. Keep the other slice untouched until separately authorized. Break internal implementation into small testable steps.
- **REPORT** changed files, component APIs, exact commands run, results, remaining limits, and whether acceptance criteria passed. Update docs/CURRENT_STATE.md and the roadmap status only for verified completions.
- Do not automatically commit, push, merge, rebase, reset, clean, delete branches, change Git remotes, or touch unrelated work. Request approval for destructive operations. Respect uncommitted edits.

If the user explicitly asks for plan and implementation in one instruction, present the plan and ask for approval before making changes.

## Architectural constraints

- This is **one repository**. Shared QML components remain in this repo for now. No new repo, package registry, plugin platform, or runtime dependency on pwmgr.
- Keep Python as the integration/service layer and QML as the presentation layer. Do not move app/business logic into visual controls.
- Reuse existing bootstrap and theme-engine contract. Preserve the environment override QT_APP_THEME_CONTRACT and live external theme reload.
- Prefer centralized semantic colors, purpose-based metrics, typography, and motion tokens. A component must not embed magic color/size values for ordinary presentation.
- Use imports that work in a clean checkout. Prove components are importable/reusable across distinct example pages, not only inside the gallery.
- Treat the old Theme.qml API as compatibility surface. Keep aliases or migrate usages systematically with checks; do not silently break existing template consumers.
- Editing in the Studio must affect the live preview and must not rewrite the user's external desktop theme contract. Studio presets belong to app-local user configuration.
- Keep component logic small and obvious. Avoid speculative abstractions, metaprogramming, giant all-purpose classes, or copy-pasted near-identical buttons.
- Use upstream Qt Quick Controls behavior for keyboard/focus/accessibility where feasible; test rather than assume.
- Make the gallery a **real launchable UI** from the existing app.py entry point, not a screenshot, Markdown-only sample, or demo fake disconnected from production components.

## Design direction — critical

The selected reference tabs have pale-gray **inactive** faces and a near-white **active** tab that visually joins the white content pane. At most 1 px upper-left edge highlight and lower-right edge shade on **tabs and small buttons only**.

**Do not convert the entire app into Windows 95.** Large editors, panels, sidebars, headers, tables, toolbars, splitters, menus and status areas stay flat, bright, and separated with restrained 1 px hairlines. No chunky bevels, gray boxed title strips, deep inset editor wells, soft card shadows, glossy gradients, or large pill radii.

Favor compact desktop design reminiscent of Zed/macOS *structure*, without copying either product's UI.

## Slice boundaries

- Slice 1: token foundations, key reusable components, live design/token editing, interactive component gallery, saved/exported local presets, proof of reuse.
- Slice 2: additional Qt controls, complete states/keyboard/accessibility, simple SplitView-based layout playground and persistence of basic user choices.
- OUT OF SCOPE: arbitrary pane drag-and-drop docking, floating IDE panels, extension/plugin marketplace, code editor/terminal/LLM agent IDE, multi-app runtime synchronization, separate qt-ui-kit repo.

Keep this file short enough to be read at the start of every OpenCode session. The detailed contract is in docs/ROADMAP.md and docs/DESIGN_SYSTEM.md.
