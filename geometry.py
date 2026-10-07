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
        "surfaceHover",
        "surfaceActive",
        "border",
        "borderStrong",
        "textPrimary",
        "textSecondary",
        "textMuted",
        "accent",
        "accentStrong",
        "accentSoft",
        "accentSoftHover",
        "focusRing",
        "selection",
        "onAccent",
    }
)
HEX_COLOR = re.compile(r"^#[0-9a-fA-F]{6}$")

# Session-only design references for the checkpoint-A playground. These are
# intentionally separate from the external desktop theme contract.
PREVIEW_COLOR_PRESETS: dict[str, dict[str, str]] = {
    "light": {
        "bg": "#F5F5F6",
        "bgElevated": "#F0F0F2",
        "surface": "#FFFFFF",
        "surfaceAlt": "#E6E6E8",
        "surfaceHover": "#EDEDEF",
        "surfaceActive": "#E5E5E8",
        "border": "#D7D8DC",
        "borderStrong": "#BFC1C6",
        "textPrimary": "#222326",
        "textSecondary": "#666970",
        "textMuted": "#91949B",
        "accent": "#7F8288",
        "accentStrong": "#666970",
        "accentSoft": "#E7E8EA",
        "accentSoftHover": "#DCDDDF",
        "focusRing": "#7F8288",
        "selection": "#C7C8CC",
        "onAccent": "#FFFFFF",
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
    },
    "dark": {
        "bg": "#18191B",
        "bgElevated": "#1D1E21",
        "surface": "#1F2023",
        "surfaceAlt": "#232428",
        "surfaceHover": "#292A2E",
        "surfaceActive": "#303136",
        "border": "#2A2B2F",
        "borderStrong": "#5F6167",
        "textPrimary": "#D7D7D9",
        "textSecondary": "#929399",
        "textMuted": "#676A72",
        "accent": "#AEB0B5",
        "accentStrong": "#C9C9CC",
        "accentSoft": "#303136",
        "accentSoftHover": "#3A3C41",
        "focusRing": "#AEB0B5",
        "selection": "#3A3C41",
        "onAccent": "#18191B",
        "workspaceBackground": "#1F2023",
        "panelBackground": "#1F2023",
        "tabActive": "#1F2023",
        "tabInactive": "#292A2E",
        "tabEdge": "#5F6167",
        "controlFace": "#292A2E",
        "controlHover": "#303136",
        "controlPressed": "#232428",
        "controlHighlight": "#3A3C41",
        "controlShadow": "#111214",
        "inputBackground": "#1D1E21",
        "divider": "#2A2B2F",
    },
    "purple-light": {
        "bg": "#F6F5FB",
        "bgElevated": "#FFFFFF",
        "surface": "#FFFFFF",
        "surfaceAlt": "#F1EFF7",
        "surfaceHover": "#E9E6F2",
        "surfaceActive": "#E0DCF0",
        "border": "#E2DFEE",
        "borderStrong": "#C8C2DE",
        "textPrimary": "#211F2A",
        "textSecondary": "#5C576E",
        "textMuted": "#8F8AA0",
        "accent": "#6C5CE7",
        "accentStrong": "#5748C9",
        "accentSoft": "#EEEBFB",
        "accentSoftHover": "#E3DEF7",
        "focusRing": "#6C5CE7",
        "selection": "#6C5CE7",
        "onAccent": "#FFFFFF",
        "workspaceBackground": "#FFFFFF",
        "panelBackground": "#FFFFFF",
        "tabActive": "#FFFFFF",
        "tabInactive": "#F1EFF7",
        "tabEdge": "#C8C2DE",
        "controlFace": "#F1EFF7",
        "controlHover": "#E9E6F2",
        "controlPressed": "#E0DCF0",
        "controlHighlight": "#FFFFFF",
        "controlShadow": "#C8C2DE",
        "inputBackground": "#FFFFFF",
        "divider": "#E2DFEE",
    },
    "purple-dark": {
        "bg": "#141319",
        "bgElevated": "#1B1A22",
        "surface": "#211F2A",
        "surfaceAlt": "#262432",
        "surfaceHover": "#2C2A3A",
        "surfaceActive": "#322F44",
        "border": "#33303F",
        "borderStrong": "#46415C",
        "textPrimary": "#ECE9F4",
        "textSecondary": "#A8A3BA",
        "textMuted": "#6F6A80",
        "accent": "#8B7CF8",
        "accentStrong": "#A294FB",
        "accentSoft": "#2A2740",
        "accentSoftHover": "#33305A",
        "focusRing": "#A294FB",
        "selection": "#8B7CF8",
        "onAccent": "#14131A",
        "workspaceBackground": "#211F2A",
        "panelBackground": "#211F2A",
        "tabActive": "#211F2A",
        "tabInactive": "#262432",
        "tabEdge": "#46415C",
        "controlFace": "#262432",
        "controlHover": "#2C2A3A",
        "controlPressed": "#322F44",
        "controlHighlight": "#46415C",
        "controlShadow": "#0B0A0F",
        "inputBackground": "#1B1A22",
        "divider": "#33303F",
    },
}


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

    @Slot(str, result=bool)
    def applyColorPreset(self, preset: str) -> bool:  # noqa: N802 - QML-facing API
        """Apply a session-only reference palette without touching the desktop theme."""
        colors = PREVIEW_COLOR_PRESETS.get(preset)
        if colors is None:
            self._report(f"Unknown color preset: {preset}")
            return False
        self._colors = dict(colors)
        self.previewChanged.emit()
        label = preset.replace("-", " ").title()
        self._report(f"{label} comparison preview; desktop theme untouched")
        return True

    @Slot()
    def compareLight(self) -> None:
        """Backward-compatible alias used by earlier checkpoint-A UI/tests."""
        self.applyColorPreset("light")

    @Slot()
    def compareDark(self) -> None:
        self.applyColorPreset("dark")

    @Slot()
    def comparePurpleLight(self) -> None:  # noqa: N802 - QML-facing API
        self.applyColorPreset("purple-light")

    @Slot()
    def comparePurpleDark(self) -> None:  # noqa: N802 - QML-facing API
        self.applyColorPreset("purple-dark")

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
