from __future__ import annotations

import json
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

from PySide6.QtCore import QObject, Property, QUrl, Signal, Slot
from PySide6.QtGui import QImage


SUPPORTED_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".bmp", ".jxl"}
SEMANTIC_ROLES = [
    "bg", "bg_alt", "text", "text_dim", "accent", "accent2", "focus",
    "success", "warning", "info", "urgent", "ansi_black", "ansi_red",
    "ansi_green", "ansi_yellow", "ansi_blue", "ansi_magenta", "ansi_cyan",
    "ansi_white", "ansi_br_black", "ansi_br_red", "ansi_br_green",
    "ansi_br_yellow", "ansi_br_blue", "ansi_br_magenta", "ansi_br_cyan",
    "ansi_br_white",
]


class AppBridge(QObject):
    """Wallpaper browser plus a thin GUI bridge around the existing wallgen backend."""

    wallpapersChanged = Signal()
    selectedIndexChanged = Signal()
    statusChanged = Signal()
    recolorChanged = Signal()
    themesChanged = Signal()

    def __init__(
        self,
        *,
        app_name: str = "Wallpaper Studio",
        version: str = "0.3.0",
        wallpaper_dir: Path,
    ) -> None:
        super().__init__()
        self._app_name = app_name
        self._version = version
        self._wallpaper_dir = wallpaper_dir.expanduser().resolve()
        self._wallpaper_dir.mkdir(parents=True, exist_ok=True)
        self._wallpapers: list[dict[str, str]] = []
        self._selected_index = -1
        self._status = ""
        self._template_name = ""
        self._regions: list[dict[str, str]] = []
        self._recolor_preview_url = ""
        self._recolor_preview_theme = ""
        self._themes: list[str] = []
        self.refreshThemes()
        self.refresh()

    @Property(str, constant=True)
    def appName(self) -> str:  # noqa: N802
        return self._app_name

    @Property(str, constant=True)
    def appVersion(self) -> str:  # noqa: N802
        return self._version

    @Property(str, constant=True)
    def wallpaperDirectory(self) -> str:  # noqa: N802
        return str(self._wallpaper_dir)

    @Property("QVariantList", notify=wallpapersChanged)
    def wallpapers(self):
        return self._wallpapers

    @Property(int, notify=selectedIndexChanged)
    def selectedIndex(self) -> int:  # noqa: N802
        return self._selected_index

    @Property(str, notify=statusChanged)
    def statusMessage(self) -> str:  # noqa: N802
        return self._status

    @Property(str, notify=selectedIndexChanged)
    def selectedName(self) -> str:  # noqa: N802
        if 0 <= self._selected_index < len(self._wallpapers):
            return self._wallpapers[self._selected_index]["name"]
        return ""

    @Property(str, notify=selectedIndexChanged)
    def selectedUrl(self) -> str:  # noqa: N802
        if 0 <= self._selected_index < len(self._wallpapers):
            return self._wallpapers[self._selected_index]["url"]
        return ""

    @Property(str, notify=recolorChanged)
    def templateName(self) -> str:  # noqa: N802
        return self._template_name

    @Property("QVariantList", notify=recolorChanged)
    def regions(self):
        return self._regions

    @Property("QVariantList", constant=True)
    def semanticRoles(self):  # noqa: N802
        return SEMANTIC_ROLES

    @Property(str, notify=recolorChanged)
    def recolorPreviewUrl(self) -> str:  # noqa: N802
        return self._recolor_preview_url

    @Property("QVariantList", notify=themesChanged)
    def themes(self):
        return self._themes

    @Property(bool, constant=True)
    def wallgenAvailable(self) -> bool:  # noqa: N802
        return shutil.which("wallgen") is not None

    def _set_status(self, message: str) -> None:
        self._status = message
        self.statusChanged.emit()

    def _wallgen(self, *args: str, timeout: int = 30) -> subprocess.CompletedProcess[str]:
        executable = shutil.which("wallgen")
        if not executable:
            raise OSError("wallgen is not installed or not on PATH")
        return subprocess.run(
            [executable, *args], text=True, capture_output=True, timeout=timeout
        )

    @staticmethod
    def _safe_name(value: str) -> str:
        name = re.sub(r"[^a-z0-9_-]+", "-", value.strip().lower()).strip("-_")
        return name or "wallpaper"

    def _template_path(self) -> Path | None:
        if not self._template_name:
            return None
        return (
            Path.home() / ".config" / "theme-engine" / "wallpaper-templates"
            / self._template_name / "template.json"
        )

    def _theme_wallpaper_path(self, theme: str) -> Path:
        clean = self._safe_name(theme)
        if theme not in self._themes and clean not in self._themes:
            raise ValueError(f"Unknown theme: {theme}")
        return Path.home() / ".config" / "hypr" / "wallpapers" / f"{clean}.png"

    def _write_theme_wallpaper(self, source: Path, theme: str) -> Path:
        source = source.expanduser().resolve()
        if not source.is_file():
            raise OSError(f"Wallpaper does not exist: {source}")
        destination = self._theme_wallpaper_path(theme)
        destination.parent.mkdir(parents=True, exist_ok=True)

        image = QImage(str(source))
        if image.isNull():
            raise OSError(f"Could not decode image: {source.name}")
        temporary = destination.with_name(f".{destination.stem}.wallpaper-studio.tmp.png")
        temporary.unlink(missing_ok=True)
        try:
            if not image.save(str(temporary), "PNG"):
                raise OSError(f"Could not encode {source.name} as PNG")
            temporary.replace(destination)
        finally:
            temporary.unlink(missing_ok=True)
        return destination

    def _load_template(self, name: str) -> bool:
        self._template_name = name
        path = self._template_path()
        if path is None or not path.is_file():
            self._regions = []
            self.recolorChanged.emit()
            return False
        try:
            payload = json.loads(path.read_text(encoding="utf-8"))
            regions = payload.get("regions", [])
            self._regions = [
                {"source": str(item.get("source", "")), "role": str(item.get("role", "accent"))}
                for item in regions if isinstance(item, dict)
            ]
            self.recolorChanged.emit()
            return True
        except (OSError, json.JSONDecodeError) as exc:
            self._set_status(f"Could not read template: {exc}")
            return False

    def _save_regions(self) -> bool:
        path = self._template_path()
        if path is None or not path.is_file():
            return False
        try:
            payload = json.loads(path.read_text(encoding="utf-8"))
            payload["regions"] = [dict(item) for item in self._regions]
            path.parent.mkdir(parents=True, exist_ok=True)
            with tempfile.NamedTemporaryFile(
                "w", encoding="utf-8", dir=path.parent, prefix=".template-",
                suffix=".json", delete=False
            ) as handle:
                json.dump(payload, handle, indent=2)
                handle.write("\n")
                temporary = Path(handle.name)
            temporary.replace(path)
            return True
        except (OSError, json.JSONDecodeError) as exc:
            self._set_status(f"Could not save semantic mappings: {exc}")
            return False

    @Slot()
    def refresh(self) -> None:
        files = sorted(
            (
                path for path in self._wallpaper_dir.iterdir()
                if path.is_file() and path.suffix.lower() in SUPPORTED_EXTENSIONS
            ),
            key=lambda path: path.name.casefold(),
        )
        self._wallpapers = [
            {"name": path.name, "path": str(path), "url": QUrl.fromLocalFile(str(path)).toString()}
            for path in files
        ]
        if not self._wallpapers:
            self._selected_index = -1
            self._set_status(f"Add images to {self._wallpaper_dir}")
        else:
            self._selected_index = min(max(self._selected_index, 0), len(self._wallpapers) - 1)
            self._set_status(f"{len(self._wallpapers)} wallpaper{'s' if len(self._wallpapers) != 1 else ''}")
        self.wallpapersChanged.emit()
        self.selectedIndexChanged.emit()

    @Slot()
    def refreshThemes(self) -> None:  # noqa: N802
        roots = [
            Path.home() / ".config" / "hypr" / "themes",
            Path.home() / ".config" / "theme-engine" / "themes",
        ]
        names: set[str] = set()
        for root in roots:
            if root.is_dir():
                names.update(path.stem for path in root.glob("*.json"))
        self._themes = sorted(names, key=str.casefold)
        self.themesChanged.emit()

    @Slot(str, result=str)
    def themeWallpaperUrl(self, theme: str) -> str:  # noqa: N802
        if not theme:
            return ""
        try:
            path = self._theme_wallpaper_path(theme)
        except ValueError:
            return ""
        return QUrl.fromLocalFile(str(path)).toString() if path.is_file() else ""

    @Slot(str, result=bool)
    def associateSelectedWithTheme(self, theme: str) -> bool:  # noqa: N802
        if not theme:
            self._set_status("Choose a theme first")
            return False
        if not (0 <= self._selected_index < len(self._wallpapers)):
            self._set_status("Select a wallpaper first")
            return False
        source = Path(self._wallpapers[self._selected_index]["path"])
        try:
            destination = self._write_theme_wallpaper(source, theme)
            self._set_status(f"Associated {source.name} with theme {theme} → {destination}")
            return True
        except (OSError, ValueError) as exc:
            self._set_status(f"Could not associate wallpaper: {exc}")
            return False

    @Slot(str, result=bool)
    def associateRecolorWithTheme(self, theme: str) -> bool:  # noqa: N802
        if not theme:
            self._set_status("Choose a theme first")
            return False
        if not self._template_name:
            self._set_status("Import the selected wallpaper into Recolor first")
            return False
        if not self._recolor_preview_url or self._recolor_preview_theme != theme:
            if not self.previewRecolor(theme):
                return False
        source = Path(QUrl(self._recolor_preview_url).toLocalFile())
        try:
            destination = self._write_theme_wallpaper(source, theme)
            self._set_status(f"Associated recolored {self._template_name} with theme {theme} → {destination}")
            return True
        except (OSError, ValueError) as exc:
            self._set_status(f"Could not associate recolored wallpaper: {exc}")
            return False

    @Slot(int)
    def selectIndex(self, index: int) -> None:  # noqa: N802
        if not self._wallpapers:
            return
        bounded = max(0, min(index, len(self._wallpapers) - 1))
        if bounded != self._selected_index:
            self._selected_index = bounded
            self.selectedIndexChanged.emit()

    @Slot(int)
    def step(self, direction: int) -> None:
        if not self._wallpapers:
            return
        self._selected_index = 0 if self._selected_index < 0 else (
            self._selected_index + direction
        ) % len(self._wallpapers)
        self.selectedIndexChanged.emit()

    @Slot(result=bool)
    def applySelected(self) -> bool:  # noqa: N802
        if not (0 <= self._selected_index < len(self._wallpapers)):
            self._set_status("No wallpaper selected")
            return False
        wallpaper = Path(self._wallpapers[self._selected_index]["path"])
        try:
            proc = subprocess.run(
                ["hyprctl", "hyprpaper", "wallpaper", f", {wallpaper}, cover"],
                text=True, capture_output=True, timeout=5,
            )
            if proc.returncode != 0:
                proc = subprocess.run(
                    ["hyprctl", "hyprpaper", "reload", f",{wallpaper}"],
                    text=True, capture_output=True, timeout=5,
                )
            if proc.returncode != 0:
                self._set_status((proc.stderr or proc.stdout or "Hyprpaper rejected the request").strip())
                return False
            self._set_status(f"Set {wallpaper.name}")
            return True
        except (OSError, subprocess.SubprocessError) as exc:
            self._set_status(f"Could not set wallpaper: {exc}")
            return False

    @Slot(result=bool)
    def importSelectedForRecolor(self) -> bool:  # noqa: N802
        if not (0 <= self._selected_index < len(self._wallpapers)):
            self._set_status("Select a wallpaper first")
            return False
        wallpaper = Path(self._wallpapers[self._selected_index]["path"])
        name = self._safe_name(wallpaper.stem)
        try:
            proc = self._wallgen(
                "semantic", "import", str(wallpaper), "--name", name, "--yes",
                timeout=60,
            )
            if proc.returncode != 0:
                self._set_status((proc.stderr or proc.stdout or "wallgen import failed").strip())
                return False
            if not self._load_template(name):
                return False
            self._recolor_preview_url = ""
            self._recolor_preview_theme = ""
            self.recolorChanged.emit()
            self._set_status(f"Detected {len(self._regions)} semantic color regions")
            return True
        except (OSError, subprocess.SubprocessError) as exc:
            self._set_status(f"Could not import wallpaper: {exc}")
            return False

    @Slot(int, str)
    def setRegionRole(self, index: int, role: str) -> None:  # noqa: N802
        if not (0 <= index < len(self._regions)) or role not in SEMANTIC_ROLES:
            return
        self._regions[index] = {**self._regions[index], "role": role}
        if self._save_regions():
            self._recolor_preview_url = ""
            self._recolor_preview_theme = ""
            self.recolorChanged.emit()
            self._set_status(f"Mapped {self._regions[index]['source']} → {role}")

    @Slot(str, result=bool)
    def previewRecolor(self, theme: str) -> bool:  # noqa: N802
        if not self._template_name:
            self._set_status("Import the selected wallpaper into Recolor first")
            return False
        if not theme:
            self._set_status("Choose a theme")
            return False
        try:
            use = self._wallgen("semantic", "use", self._template_name)
            if use.returncode != 0:
                self._set_status((use.stderr or use.stdout or "Could not activate template").strip())
                return False
            proc = self._wallgen("semantic", "apply", theme, timeout=60)
            if proc.returncode != 0:
                self._set_status((proc.stderr or proc.stdout or "Recolor failed").strip())
                return False
            output = Path((proc.stdout or "").strip().splitlines()[-1]).expanduser()
            if not output.is_file():
                self._set_status("wallgen did not return a rendered wallpaper")
                return False
            self._recolor_preview_url = QUrl.fromLocalFile(str(output.resolve())).toString()
            self._recolor_preview_theme = theme
            self.recolorChanged.emit()
            self._set_status(f"Previewed {self._template_name} with {theme}")
            return True
        except (OSError, subprocess.SubprocessError, IndexError) as exc:
            self._set_status(f"Could not preview recolor: {exc}")
            return False

    @Slot(str, result=bool)
    def applyRecolor(self, theme: str) -> bool:  # noqa: N802
        if not self._template_name or not theme:
            self._set_status("Import a wallpaper and choose a theme first")
            return False
        try:
            use = self._wallgen("semantic", "use", self._template_name)
            if use.returncode != 0:
                self._set_status((use.stderr or use.stdout or "Could not activate template").strip())
                return False
            proc = self._wallgen("semantic", "apply", theme, "--set", timeout=60)
            if proc.returncode != 0:
                self._set_status((proc.stderr or proc.stdout or "Recolor apply failed").strip())
                return False
            output = Path((proc.stdout or "").strip().splitlines()[-1]).expanduser()
            if output.is_file():
                self._recolor_preview_url = QUrl.fromLocalFile(str(output.resolve())).toString()
                self._recolor_preview_theme = theme
                self.recolorChanged.emit()
            self._set_status(f"Applied {self._template_name} with {theme}")
            return True
        except (OSError, subprocess.SubprocessError, IndexError) as exc:
            self._set_status(f"Could not apply recolor: {exc}")
            return False
