# Checkpoint-A portable geometry contract

`design/geometry.json` is the baseline for this template's dimensions. It is
independent of the external desktop-theme **color** contract. Its visual values
are provisional pending hands-on design review, but the version-1 format is
validated strictly. Numeric values are **integer Qt logical pixels** (Qt scales
them with the display); all keys are required, extra keys are rejected.

```json
{"schema_version": 1, "units": "logical_px", "geometry": {"controlHeight": 30, "...": "see design/geometry.json for the complete file"}}
```

The illustrative `"..."` above is *not* valid input. Copy the actual JSON file.

| Keys | Allowed values (inclusive) |
| --- | --- |
| controlHeight, tabHeight | 20–80 |
| buttonPadding, tabPadding, panelPadding | 2–40 |
| spacingXXSmall, spacingXSmall | 0–32 |
| spacingSmall | 0–40 |
| spacingMedium | 0–48 |
| spacingLarge | 0–64 |
| spacingXLarge | 0–80 |
| spacingXXLarge | 0–96 |
| radiusSmall | 0–24 |
| radiusMedium | 0–32 |
| radiusLarge | 0–40 |
| radiusXLarge | 0–48 |
| radiusControl, radiusTab | 0–24 |
| radiusPanel | 0–32 |
| sidebarWidth | 120–360 |
| contentMargin | 4–48 |
| contractPathMaxWidth | 180–960 |
| edgeWidth | exactly 1 |
| indicatorWidth | 1–6 |
| indicatorHeight | 4–40 |
| swatchWidth | 48–240 |
| swatchHeight | 24–120 |

Unknown/missing keys, unsupported versions, other units, floats, booleans,
non-finite values and out-of-range integers fail without applying any values.
`geometry.py` is the source for the validation ranges. Every successful import
replaces the active geometry as one operation; import does not affect colors.

## Use and copy

Launch `app.py`, open **Components**, adjust spinboxes, and observe the
playground and existing controls resize immediately. **Light comparison** is an
optional session-only palette on top of the current external theme; **Reset to
desktop theme** removes color overrides and restores the repository geometry.
**Save local preview** stores geometry and color overrides together under
`$XDG_CONFIG_HOME/qt-app-template/visual-preview.json` (or
`~/.config/qt-app-template/visual-preview.json`). Load is explicit, not
automatic. Saving over an existing preview requests confirmation.
**Export geometry…** writes only the standalone version-1 geometry document to
a chosen path; **Import geometry…** validates a chosen local file. The external
`theme-engine` file and the repository baseline are never edited by previews.

For another PySide6/QML app, copy **both** the exported JSON and the compatible
loader `geometry.py`, plus `qml/theme/Metrics.qml`. Create a `theme/qmldir` next
to `Metrics.qml` with `module Theme` and
`singleton Metrics 1.0 Metrics.qml` on separate lines. Register the loader
before loading QML:

```python
from pathlib import Path
from geometry import GeometryBridge

geometry_bridge = GeometryBridge(Path(__file__).resolve().parent / "geometry.json")
engine.rootContext().setContextProperty("geometryBridge", geometry_bridge)
# Retain geometry_bridge for the lifetime of engine.
```

From a QML page in that copied app, `import "theme"` (use the correct relative
path) and bind `implicitHeight: Metrics.controlHeight` or
`radius: Metrics.radiusControl`. `Metrics.qml` references only `geometryBridge`,
not `themeBridge` or app-specific absolute paths. Copy `Theme.qml` too (and add
its singleton declaration to `qmldir`) only if you want the template's color
layer and its compatibility names. Colors do not
travel in the standalone geometry JSON. See `tests/test_geometry.py` for a
second copied app/page loaded from a temporary directory.

## Precedence and limitations

Geometry: repository baseline JSON → session edits/import → explicitly loaded
app-local preview. Reset goes back to the repository baseline. External
desktop theme colors: existing built-in fallback → external contract →
session comparison/individual color previews. Non-overridden roles continue
to respond to theme reload; reset exposes the newest resolved theme. A saved
preview restores its captured geometry and color overrides only when loaded.
This checkpoint's `PreviewButton` and `PreviewTab` QML APIs are **provisional**;
production controls and full named presets belong to checkpoint B.
