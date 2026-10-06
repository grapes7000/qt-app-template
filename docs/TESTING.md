## Visual-first checkpoint A: required verification

Before finalizing 8–10 reusable production controls, verify the **tiny working QML demo**:
- Launch from existing app.py and adjust tabs/button geometry and color variants live.
- Check tabs are connected white selected / pale gray inactive, and big surfaces stay flat rather than Windows 95-style beveled.
- Adjust semantic radius/height/padding/spacing through UI; ensure actual QML instances react and exact values are visible.
- Export/import a standalone versioned `design/geometry.json`; validate numbers/units and unsupported versions, with atomic rejection of invalid values.
- Copy geometry JSON and compatible loader to a second simple QML app/page and verify matching control sizes/spacing; no hard-coded absolute repo paths, no dependence on this repo installed at runtime.
- Confirm only app-local preview settings change; external desktop theme contract remains untouched.
- **STOP** after working playground for user aesthetic feedback (possibly informed by Figma); do not treat provisional examples as finalized component APIs.

# Verification / acceptance checklist for OpenCode

Do not call work complete because a syntax check passed. Verify **code, behavior, appearance, and portability**. This document describes required checks for future slices; it does not claim those checks or tests currently exist.

## Baseline environment

Repository currently uses PySide6>=6.7,<7. The normal entrypoint is app.py (QGuiApplication + QQmlApplicationEngine), **not** a QWidget application. Check the current installed PySide6 version and environment.

Create/use a project-local virtual environment:

~~~sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
~~~

Compile existing Python code and verify install script syntax:

~~~sh
.venv/bin/python -m compileall -q app.py bridge.py theme_engine.py
bash -n install.sh
~~~

Launch with a graphical session when possible:

~~~sh
.venv/bin/python app.py
~~~

For environments without a display, automated QML load smoke may use QT_QPA_PLATFORM=offscreen or a virtual display **if supported by that Qt build**. A process that keeps running is not by itself a test pass: write a bounded smoke test that loads qml/Main.qml, checks rootObjects(), reports QML warnings/errors, and exits normally. Never interpret a timeout or process kill as success without examining logs.

## Automatable tests OpenCode must add

### Foundation tests (Slice 1)

- Resolve built-in theme palette with no external contract.
- Resolve partial theme contract, preserve fallback per-token values.
- Reload atomically replaced desktop theme file and verify live QML-visible change.
- Studio override precedence on top of resolved theme; Reset restores external/built-in value.
- Numeric token min/max and text/color validation; unexpected/malformed schema import is rejected atomically.
- Save/reload named local presets, round-trip export/import JSON, migration/unsupported-version behavior.
- Component QML import/load smoke via the same imports used in two distinct pages.
- Public component properties/signal interactions (buttons, tabs, inputs, search clear, selection).
- Disabled, hover/pressed, keyboard focus, escape/enter where relevant.
- Backward compatibility for the existing Theme properties and existing example Python bridge.
- No writing into the external theme contract path as a side effect of Studio edits.

### Extended tests (Slice 2)

- Checkbox/switch/radio/combobox input behavior and disabled state.
- Dialog confirm/cancel/Escape, menu keyboard operation and focus return.
- Toast visibility, dismissal/timing behavior and host cleanup.
- Status/badge/progress semantic variants.
- SplitView basic resizing, minimum sizes, showing/hiding panes, Reset Layout.
- Invalid persisted split state falls back to sensible defaults.
- At least one narrower window and standard 860x560 and 1120x720 size without missing essential controls.
- Light and dark theme roles; focused, error and disabled legibility.

Use standard-library unittest or pytest based on the actual repository; don't add a large test stack just for the showcase. Make headless checks deterministic and isolate XDG_CONFIG_HOME / QT_APP_THEME_CONTRACT to temporary test locations.

## Manual GUI checklist — Slice 1

1. Open Components Gallery; every newly created component appears as a **real reused QML component**.
2. Click, type, hover, Tab-focus, toggle disabled/error examples. Verify visible/accessible states.
3. Open live editor; change button height. Multiple different button instances resize together immediately.
4. Change tab inactive color; all relevant tab instances change. Selected remains visually connected to a white/near-white panel.
5. Change a type size or spacing role; multiple components/layouts update without restart.
6. Edit to extreme but valid values; content remains usable. Bad input is rejected clearly.
7. Save preset, close/reopen, load preset; inspect exact values. Export/import JSON and Reset resolved defaults.
8. Modify simulated external theme contract file; non-overridden tokens update. No external file is altered by Studio.
9. Inspect light/dark. No chunky Win95 beveling on large regions; only subtle 1px tabs/buttons.
10. Existing example Python greet/reset and Settings still function.

## Manual GUI checklist — Slice 2

1. Exercise each new component in the gallery with mouse and keyboard.
2. Test dialog/menu accessibility and focus behavior.
3. Show Layouts page; resize horizontal and vertical panes, toggle left/right, reset; ensure it still works after relaunch.
4. Resize window across target widths. Controls remain accessible; no crashes or critical clipped actions.
5. Change token values while Layouts page is visible: structural spacing and relevant colors update live.
6. Verify no freeform IDE docking system has slipped into scope.

## Evidence OpenCode should provide in final report

- Paths of created/modified files.
- Names and signatures of exported components.
- Exact commands run, their return codes, and meaningful counts (e.g. tests passed/failed).
- Whether GUI launch was actually witnessed (or the display limitation).
- Accessibility/keyboard tests performed.
- Screenshots optional if available, but textual description of visual QA is required.
- Known limitations, remaining acceptance failures, and the next slice.
- Updated docs/CURRENT_STATE.md with **verified** state; no unsupported "all done" declarations.

If checks fail, fix regressions in the **current slice** before proceeding. Do not mask failures or skip broken tests.
