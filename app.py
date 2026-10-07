#!/usr/bin/env python3
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from bridge import AppBridge
from geometry import GeometryBridge
from theme_engine import ThemeBridge


def main() -> int:
    parser = argparse.ArgumentParser(description="Generic PySide6 + QML application shell")
    parser.add_argument("--name", default="Qt App Template", help="application display name")
    parser.add_argument("--version", default="0.1.0", help="application version exposed to QML")
    args = parser.parse_args()

    app = QGuiApplication(sys.argv)
    app.setApplicationName(args.name)
    app.setOrganizationName("grapes7000")
    app.setDesktopFileName("qt-app-template")

    bridge = AppBridge(app_name=args.name, version=args.version)
    theme_bridge = ThemeBridge()
    geometry_bridge = GeometryBridge(Path(__file__).resolve().parent / "design" / "geometry.json")

    engine = QQmlApplicationEngine()
    engine.rootContext().setContextProperty("appBridge", bridge)
    engine.rootContext().setContextProperty("themeBridge", theme_bridge)
    engine.rootContext().setContextProperty("geometryBridge", geometry_bridge)

    qml_path = Path(__file__).resolve().parent / "qml" / "Main.qml"
    engine.load(QUrl.fromLocalFile(str(qml_path)))
    if not engine.rootObjects():
        print(f"ERROR: failed to load {qml_path}", file=sys.stderr)
        return 1

    result = app.exec()
    # Destroy QML roots while their Python context objects still exist.
    del engine
    return result


if __name__ == "__main__":
    raise SystemExit(main())
