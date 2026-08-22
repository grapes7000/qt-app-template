from __future__ import annotations

import json
import subprocess
from pathlib import Path

from PySide6.QtCore import QObject, Property, QUrl, Signal, Slot


SUPPORTED_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".bmp", ".jxl"}


class AppBridge(QObject):
    """Wallpaper browser and Hyprpaper bridge exposed to QML."""

    wallpapersChanged = Signal()
    selectedIndexChanged = Signal()
    statusChanged = Signal()

    def __init__(
        self,
        *,
        app_name: str = "Wallpaper Switcher",
        version: str = "0.1.0",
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

    def _set_status(self, message: str) -> None:
        self._status = message
        self.statusChanged.emit()

    @Slot()
    def refresh(self) -> None:
        files = sorted(
            (
                path
                for path in self._wallpaper_dir.iterdir()
                if path.is_file() and path.suffix.lower() in SUPPORTED_EXTENSIONS
            ),
            key=lambda path: path.name.casefold(),
        )
        self._wallpapers = [
            {
                "name": path.name,
                "path": str(path),
                "url": QUrl.fromLocalFile(str(path)).toString(),
            }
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
        if self._selected_index < 0:
            self._selected_index = 0
        else:
            self._selected_index = (self._selected_index + direction) % len(self._wallpapers)
        self.selectedIndexChanged.emit()

    @Slot(result=bool)
    def applySelected(self) -> bool:  # noqa: N802
        if not (0 <= self._selected_index < len(self._wallpapers)):
            self._set_status("No wallpaper selected")
            return False

        wallpaper = Path(self._wallpapers[self._selected_index]["path"])
        try:
            # Hyprpaper 0.8+ accepts the full monitor,path,fit tuple as one
            # IPC argument. Fall back to the older reload dispatcher for older
            # installations that still expose it.
            proc = subprocess.run(
                ["hyprctl", "hyprpaper", "wallpaper", f", {wallpaper}, cover"],
                text=True,
                capture_output=True,
                timeout=5,
            )
            if proc.returncode != 0:
                proc = subprocess.run(
                    ["hyprctl", "hyprpaper", "reload", f",{wallpaper}"],
                    text=True,
                    capture_output=True,
                    timeout=5,
                )
            if proc.returncode != 0:
                detail = (proc.stderr or proc.stdout or "Hyprpaper rejected the request").strip()
                self._set_status(detail)
                return False

            state_dir = Path.home() / ".config" / "wallpaper-switcher"
            state_dir.mkdir(parents=True, exist_ok=True)
            (state_dir / "current.json").write_text(
                json.dumps({"wallpaper": str(wallpaper)}, indent=2) + "\n",
                encoding="utf-8",
            )
            self._set_status(f"Set {wallpaper.name}")
            return True
        except (OSError, subprocess.SubprocessError) as exc:
            self._set_status(f"Could not set wallpaper: {exc}")
            return False
