"""Portable, versioned geometry reader and app-local visual preview bridge."""

from __future__ import annotations

import json
import os
import re
import tempfile
from pathlib import Path

from PySide6.QtCore import Property, QObject, QUrl, Signal, Slot

SCHEMA_VERSION = 1
RANGES: dict[str, tuple[int, int]] = {
    "controlHeight": (20, 80),
    "tabHeight": (20, 80),
    "buttonPadding": (2, 40),
    "tabPadding": (2, 40),
    "panelPadding": (2, 40),
    "spacingXXSmall": (0, 32),
    "spacingXSmall": (0, 32),
    "spacingSmall": (0, 40),
    "spacingMedium": (0, 48),
    "spacingLarge": (0, 64),
    "spacingXLarge": (0, 80),
    "spacingXXLarge": (0, 96),
    "radiusSmall": (0, 24),
    "radiusMedium": (0, 32),
    "radiusLarge": (0, 40),
    "radiusXLarge": (0, 48),
    "radiusControl": (0, 24),
    "radiusPanel": (0, 32),
    "radiusTab": (0, 24),
    "sidebarWidth": (120, 360),
    "contentMargin": (4, 48),
    "contractPathMaxWidth": (180, 960),
    "edgeWidth": (1, 1),
    "indicatorWidth": (1, 6),
    "indicatorHeight": (4, 40),
    "swatchWidth": (48, 240),
    "swatchHeight": (24, 120),
}
COLOR_KEYS = frozenset(
    {
        "workspaceBackground",
        "panelBackground",
        "tabActive",
        "tabInactive",
        "tabEdge",
        "controlFace",
        "controlHover",
        "controlPressed",
        "controlHighlight",
        "controlShadow",
        "inputBackground",
        "divider",
        "bg",
        "bgElevated",
        "surface",
        "surfaceAlt",
        "border",
        "borderStrong",
        "textPrimary",
        "textSecondary",
        "textMuted",
    }
)
HEX_COLOR = re.compile(r"^#[0-9a-fA-F]{6}$")


def validate_geometry(document: object) -> dict[str, int]:
    """Return an independent validated copy; reject all unknown/incomplete schemas."""
    if not isinstance(document, dict) or set(document) != {"schema_version", "units", "geometry"}:
        raise ValueError("Expected schema_version, units and geometry only")
    if type(document["schema_version"]) is not int or document["schema_version"] != SCHEMA_VERSION:
        raise ValueError("Unsupported geometry schema version")
    if document["units"] != "logical_px":
        raise ValueError("Geometry units must be logical_px")
    values = document["geometry"]
    if not isinstance(values, dict) or set(values) != set(RANGES):
        raise ValueError("Geometry must contain exactly the supported semantic keys")
    result: dict[str, int] = {}
    for key, (minimum, maximum) in RANGES.items():
        value = values[key]
        if type(value) is not int or not minimum <= value <= maximum:
            raise ValueError(f"{key} must be an integer from {minimum} to {maximum} logical px")
        result[key] = value
    return result


def geometry_document(values: dict[str, int]) -> dict:
    return {"schema_version": SCHEMA_VERSION, "units": "logical_px", "geometry": dict(values)}


def read_geometry(path: Path) -> dict[str, int]:
    return validate_geometry(json.loads(path.read_text(encoding="utf-8")))


def local_path(value: str) -> Path:
    url = QUrl(value)
    if url.scheme() == "file":
        return Path(url.toLocalFile())
    if url.scheme():
        raise ValueError("Only local files are supported")
    return Path(value)


def validate_colors(colors: object) -> dict[str, str]:
    if not isinstance(colors, dict) or not set(colors).issubset(COLOR_KEYS):
        raise ValueError("Unrecognized preview color keys")
    result: dict[str, str] = {}
    for key, value in colors.items():
        if not isinstance(value, str) or not HEX_COLOR.fullmatch(value):
            raise ValueError(f"{key} must be a #RRGGBB color")
        result[key] = value.upper()
    return result


def preview_path() -> Path:
    base = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    return base / "qt-app-template" / "visual-preview.json"


def write_json(path: Path, document: dict) -> None:
    """Write beside the destination and replace it only after serialization succeeds."""
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary: str | None = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w", encoding="utf-8", dir=path.parent, prefix=f".{path.name}.", delete=False
        ) as handle:
            temporary = handle.name
            json.dump(document, handle, indent=2)
            handle.write("\n")
        os.replace(temporary, path)
    finally:
        if temporary and os.path.exists(temporary):
            os.unlink(temporary)


class GeometryBridge(QObject):
    """Baseline JSON -> session overrides -> reactive QML, with explicit persistence."""

    geometryChanged = Signal()
    previewChanged = Signal()
    messageChanged = Signal()

    def __init__(self, baseline: Path) -> None:
        super().__init__()
        self._baseline = read_geometry(baseline)
        self._values = dict(self._baseline)
        self._colors: dict[str, str] = {}
        self._message = "Baseline geometry loaded"

    @Property(str, notify=geometryChanged)
    def geometryJson(self) -> str:
        return json.dumps(self._values)

    @Property(str, notify=previewChanged)
    def previewColorsJson(self) -> str:
        return json.dumps(self._colors)

    @Property(str, notify=messageChanged)
    def message(self) -> str:
        return self._message

    @Property(bool, notify=messageChanged)
    def previewExists(self) -> bool:
        return preview_path().exists()

    def _report(self, message: str) -> None:
        self._message = message
        self.messageChanged.emit()

    @Slot(str, int, result=bool)
    def setValue(self, key: str, value: int) -> bool:
        if (
            key not in RANGES
            or type(value) is not int
            or not RANGES[key][0] <= value <= RANGES[key][1]
        ):
            self._report(f"Invalid geometry value for {key}")
            return False
        self._values[key] = value
        self.geometryChanged.emit()
        self._report(f"{key} = {value} logical px")
        return True

    @Slot(str, str, result=bool)
    def setColor(self, key: str, value: str) -> bool:
        try:
            color = validate_colors({key: value})[key]
        except ValueError as error:
            self._report(str(error))
            return False
        self._colors[key] = color
        self.previewChanged.emit()
        self._report(f"{key} = {color} (session preview)")
        return True

    @Slot()
    def resetPreview(self) -> None:
        self._values = dict(self._baseline)
        self._colors = {}
        self.geometryChanged.emit()
        self.previewChanged.emit()
        self._report("Reset to baseline geometry and current desktop theme")

    @Slot()
    def compareLight(self) -> None:
        """Session-only light reference against the unchanged desktop contract."""
        self._colors = {
            "bg": "#F5F5F6",
            "bgElevated": "#F0F0F2",
            "surface": "#FFFFFF",
            "surfaceAlt": "#E6E6E8",
            "border": "#D7D8DC",
            "borderStrong": "#C7C8CC",
            "textPrimary": "#222326",
            "textSecondary": "#666970",
            "textMuted": "#91949B",
            "workspaceBackground": "#FFFFFF",
            "panelBackground": "#FFFFFF",
            "tabActive": "#FFFFFF",
            "tabInactive": "#E6E6E8",
            "tabEdge": "#D1D2D5",
            "controlFace": "#F1F1F2",
            "controlHover": "#EDEDEF",
            "controlPressed": "#E5E5E8",
            "controlHighlight": "#FAFAFB",
            "controlShadow": "#D1D2D5",
            "inputBackground": "#FFFFFF",
            "divider": "#D7D8DC",
        }
        self.previewChanged.emit()
        self._report("Light comparison preview; desktop theme untouched")

    @Slot(str, result=bool)
    def importGeometry(self, path: str) -> bool:
        try:
            values = read_geometry(local_path(path))
        except (OSError, ValueError, TypeError) as error:
            self._report(f"Geometry import failed: {error}")
            return False
        self._values = values
        self.geometryChanged.emit()
        self._report(f"Geometry imported from {path}; colors unchanged")
        return True

    @Slot(str, result=bool)
    def exportGeometry(self, path: str) -> bool:
        try:
            write_json(local_path(path), geometry_document(self._values))
        except (OSError, ValueError) as error:
            self._report(f"Geometry export failed: {error}")
            return False
        self._report(f"Geometry exported to {path}")
        return True

    @Slot(result=bool)
    def savePreview(self) -> bool:
        try:
            write_json(
                preview_path(),
                {
                    "schema_version": SCHEMA_VERSION,
                    "geometry": geometry_document(self._values),
                    "colors": self._colors,
                },
            )
        except OSError as error:
            self._report(f"Preview save failed: {error}")
            return False
        self._report(f"Preview saved at {preview_path()}")
        return True

    @Slot(result=bool)
    def loadPreview(self) -> bool:
        try:
            data = json.loads(preview_path().read_text(encoding="utf-8"))
            if not isinstance(data, dict) or set(data) != {"schema_version", "geometry", "colors"}:
                raise ValueError("Invalid preview format")
            if type(data["schema_version"]) is not int or data["schema_version"] != SCHEMA_VERSION:
                raise ValueError("Unsupported preview schema version")
            values = validate_geometry(data["geometry"])
            colors = validate_colors(data["colors"])
        except (OSError, ValueError, TypeError) as error:
            self._report(f"Preview load failed: {error}")
            return False
        self._values = values
        self._colors = colors
        self.geometryChanged.emit()
        self.previewChanged.emit()
        self._report(f"Preview loaded from {preview_path()}")
        return True
