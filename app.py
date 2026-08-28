#!/usr/bin/env python3
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from bridge import AppBridge
from theme_engine import ThemeBridge


def main() -> int:
    app_root = Path(__file__).resolve().parent

    parser = argparse.ArgumentParser(description="Theme-aware wallpaper browser and semantic recolor studio")
    parser.add_argument("--name", default="Wallpaper Studio", help="application display name")
    parser.add_argument("--version", default="0.3.0", help="application version exposed to QML")
    parser.add_argument(
        "--wallpapers",
        type=Path,
        default=app_root / "wallpapers",
        help="folder containing wallpaper images",
    )
    args = parser.parse_args()

    app = QGuiApplication(sys.argv)
    app.setApplicationName(args.name)
    app.setOrganizationName("grapes7000")
    app.setDesktopFileName("wallpaper-studio")

    bridge = AppBridge(
        app_name=args.name,
        version=args.version,
        wallpaper_dir=args.wallpapers,
    )
    theme_bridge = ThemeBridge()

    engine = QQmlApplicationEngine()
    engine.rootContext().setContextProperty("appBridge", bridge)
    engine.rootContext().setContextProperty("themeBridge", theme_bridge)

    qml_path = app_root / "qml" / "Main.qml"
    engine.load(QUrl.fromLocalFile(str(qml_path)))
    if not engine.rootObjects():
        print(f"ERROR: failed to load {qml_path}", file=sys.stderr)
        return 1

    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
