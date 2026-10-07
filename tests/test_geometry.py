from __future__ import annotations

import json
import os
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from PySide6.QtCore import QElapsedTimer, QPoint, QPointF, Qt, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuick import QQuickItem
from PySide6.QtTest import QTest

from bridge import AppBridge
from geometry import (
    PREVIEW_COLOR_PRESETS,
    RANGES,
    GeometryBridge,
    geometry_document,
    read_geometry,
    validate_geometry,
)
from theme_engine import FALLBACK, ThemeBridge, resolve_contract

ROOT = Path(__file__).resolve().parents[1]


def visual_item(parent: QQuickItem, name: str) -> QQuickItem | None:
    if parent.objectName() == name:
        return parent
    for child in parent.childItems():
        found = visual_item(child, name)
        if found is not None:
            return found
    return None


class GeometryTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.app = QGuiApplication.instance() or QGuiApplication([])

    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.directory = Path(self.temp.name)
        self.contract = self.directory / "theme-engine" / "theme.json"
        self.contract.parent.mkdir()
        self.contract.write_text('{"dark":false,"roles":{"accent":"#336699"}}', encoding="utf-8")
        self.patch_env = patch.dict(
            os.environ,
            {
                "XDG_CONFIG_HOME": str(self.directory / "config"),
                "QT_APP_THEME_CONTRACT": str(self.contract),
            },
        )
        self.patch_env.start()
        self.addCleanup(self.patch_env.stop)
        self.bridge = GeometryBridge(ROOT / "design" / "geometry.json")

    def test_schema_and_atomic_rejection(self) -> None:
        values = read_geometry(ROOT / "design" / "geometry.json")
        self.assertEqual(set(values), set(RANGES))
        for change in (
            {"schema_version": 2},
            {"schema_version": True},
            {"units": "physical_px"},
            {"geometry": {**values, "controlHeight": True}},
            {"geometry": {**values, "controlHeight": 1000}},
            {"geometry": {**values, "typo": 1}},
            {"geometry": {key: value for key, value in values.items() if key != "tabHeight"}},
        ):
            invalid = geometry_document(values)
            invalid.update(change)
            with self.subTest(change=change), self.assertRaises(ValueError):
                validate_geometry(invalid)

        self.assertTrue(self.bridge.setValue("controlHeight", 40))
        before = self.bridge.geometryJson
        bad = self.directory / "invalid.json"
        bad.write_text('{"schema_version": 2}', encoding="utf-8")
        self.assertFalse(self.bridge.importGeometry(str(bad)))
        self.assertEqual(before, self.bridge.geometryJson)
        self.assertFalse(self.bridge.setValue("controlHeight", 81))
        self.assertEqual(before, self.bridge.geometryJson)

    def test_geometry_export_import_and_preview_storage(self) -> None:
        original_theme = self.contract.read_bytes()
        self.assertTrue(self.bridge.setValue("radiusControl", 12))
        self.assertTrue(self.bridge.setColor("controlFace", "#abcdef"))
        export = self.directory / "copied geometry.json"
        self.assertTrue(self.bridge.exportGeometry(export.as_uri()))
        self.assertEqual(read_geometry(export)["radiusControl"], 12)
        self.assertNotIn("colors", json.loads(export.read_text(encoding="utf-8")))
        self.assertTrue(self.bridge.savePreview())
        self.bridge.resetPreview()
        self.assertTrue(self.bridge.loadPreview())
        self.assertIn("#ABCDEF", self.bridge.previewColorsJson)
        self.assertTrue(self.bridge.importGeometry(export.as_uri()))
        self.assertEqual(read_geometry(export)["radiusControl"], 12)
        self.assertEqual(original_theme, self.contract.read_bytes())

        preview = self.directory / "config" / "qt-app-template" / "visual-preview.json"
        invalid = json.loads(preview.read_text(encoding="utf-8"))
        invalid["colors"]["controlFace"] = "bad"
        preview.write_text(json.dumps(invalid), encoding="utf-8")
        before = (self.bridge.geometryJson, self.bridge.previewColorsJson)
        self.assertFalse(self.bridge.loadPreview())
        self.assertEqual(before, (self.bridge.geometryJson, self.bridge.previewColorsJson))

    def test_color_comparison_presets_are_complete_and_session_only(self) -> None:
        original_theme = self.contract.read_bytes()
        expected = {
            "light": ("#F5F5F6", "#7F8288"),
            "dark": ("#18191B", "#AEB0B5"),
            "purple-light": ("#F6F5FB", "#6C5CE7"),
            "purple-dark": ("#141319", "#8B7CF8"),
        }
        for name, (background, accent) in expected.items():
            with self.subTest(name=name):
                self.assertTrue(self.bridge.applyColorPreset(name))
                colors = json.loads(self.bridge.previewColorsJson)
                self.assertEqual(colors["bg"], background)
                self.assertEqual(colors["accent"], accent)
                self.assertEqual(colors, PREVIEW_COLOR_PRESETS[name])

        before = self.bridge.previewColorsJson
        self.assertFalse(self.bridge.applyColorPreset("not-a-preset"))
        self.assertEqual(self.bridge.previewColorsJson, before)
        self.assertEqual(self.contract.read_bytes(), original_theme)

        self.bridge.resetPreview()
        self.assertEqual(json.loads(self.bridge.previewColorsJson), {})

    def test_external_theme_fallback_and_atomic_reload(self) -> None:
        resolved = resolve_contract(self.contract)
        self.assertEqual(resolved["colors"]["accent"], "#336699")
        self.assertEqual(resolved["colors"]["textPrimary"], FALLBACK["light"]["textPrimary"])
        theme = ThemeBridge()
        replacement = self.directory / "theme-engine" / "new-theme.json"
        replacement.write_text('{"dark":false,"roles":{"accent":"#123456"}}', encoding="utf-8")
        os.replace(replacement, self.contract)
        clock = QElapsedTimer()
        clock.start()
        while "#123456" not in theme.colorsJson and clock.elapsed() < 2000:
            self.app.processEvents()
        self.assertIn("#123456", theme.colorsJson)

    def test_copied_loader_and_second_qml_page_react(self) -> None:
        portable = self.directory / "second-app"
        (portable / "theme").mkdir(parents=True)
        shutil.copy2(ROOT / "design" / "geometry.json", portable / "geometry.json")
        shutil.copy2(ROOT / "qml" / "theme" / "Metrics.qml", portable / "theme" / "Metrics.qml")
        (portable / "theme" / "qmldir").write_text(
            "module Theme\nsingleton Metrics 1.0 Metrics.qml\n", encoding="utf-8"
        )
        (portable / "Example.qml").write_text(
            """import QtQuick
import "theme"
Rectangle {
    width: Metrics.controlHeight
    height: Metrics.tabHeight
    radius: Metrics.radiusControl
    property int gap: Metrics.spacingSmall
}
""",
            encoding="utf-8",
        )
        copied = GeometryBridge(portable / "geometry.json")
        engine = QQmlApplicationEngine()
        engine.rootContext().setContextProperty("geometryBridge", copied)
        warnings: list[str] = []
        engine.warnings.connect(lambda items: warnings.extend(item.toString() for item in items))
        engine.load(QUrl.fromLocalFile(str(portable / "Example.qml")))
        self.app.processEvents()
        self.assertEqual(warnings, [])
        self.assertEqual(len(engine.rootObjects()), 1)
        example = engine.rootObjects()[0]
        self.assertEqual(
            example.property("width"), read_geometry(portable / "geometry.json")["controlHeight"]
        )
        self.assertTrue(copied.setValue("controlHeight", 48))
        self.app.processEvents()
        self.assertEqual(example.property("width"), 48)

    def test_main_qml_smoke_theme_and_bridge(self) -> None:
        app_bridge = AppBridge()
        theme_bridge = ThemeBridge()
        engine = QQmlApplicationEngine()
        for name, value in (
            ("geometryBridge", self.bridge),
            ("appBridge", app_bridge),
            ("themeBridge", theme_bridge),
        ):
            engine.rootContext().setContextProperty(name, value)
        warnings: list[str] = []
        engine.warnings.connect(lambda items: warnings.extend(item.toString() for item in items))
        engine.load(QUrl.fromLocalFile(str(ROOT / "qml" / "Main.qml")))
        self.app.processEvents()
        self.assertEqual(len(engine.rootObjects()), 1, warnings)
        self.assertEqual(warnings, [])
        window = engine.rootObjects()[0]
        window.setProperty("currentPage", 1)
        self.app.processEvents()
        self.assertIsNotNone(window.findChild(QQuickItem, "previewTabs"))
        self.assertIsNotNone(window.findChild(QQuickItem, "previewInput"))
        self.assertIsNotNone(window.findChild(QQuickItem, "tactileButton"))
        self.assertIsNotNone(window.findChild(QQuickItem, "homePreviewButton"))
        self.assertEqual(app_bridge.greet("QML"), "Hello, QML. Python is connected to QML.")
        self.assertEqual(app_bridge.interactionCount, 1)
        tactile = window.findChild(QQuickItem, "tactileButton")
        home = window.findChild(QQuickItem, "homePreviewButton")
        primary = window.findChild(QQuickItem, "homePrimaryButton")
        tabs = window.findChild(QQuickItem, "previewTabs")
        notes = window.findChild(QQuickItem, "notesTab")
        self.assertEqual(tabs.property("currentIndex"), 0)
        center = notes.mapToScene(QPointF(notes.width() / 2, notes.height() / 2))
        QTest.mouseClick(
            window,
            Qt.MouseButton.LeftButton,
            Qt.KeyboardModifier.NoModifier,
            QPoint(round(center.x()), round(center.y())),
        )
        self.app.processEvents()
        self.assertEqual(tabs.property("currentIndex"), 1)
        control_spin = visual_item(window.contentItem(), "controlHeightSpin")
        self.assertIsNotNone(control_spin)
        before_spin = control_spin.property("value")
        spin_up = control_spin.mapToScene(
            QPointF(control_spin.width() - 10, control_spin.height() / 4)
        )
        QTest.mouseClick(
            window,
            Qt.MouseButton.LeftButton,
            Qt.KeyboardModifier.NoModifier,
            QPoint(round(spin_up.x()), round(spin_up.y())),
        )
        self.app.processEvents()
        self.assertEqual(control_spin.property("value"), before_spin + 1)
        self.assertEqual(json.loads(self.bridge.geometryJson)["controlHeight"], before_spin + 1)
        self.assertTrue(self.bridge.setValue("controlHeight", 36))
        self.assertTrue(self.bridge.setValue("tabHeight", 42))
        self.bridge.compareLight()
        self.app.processEvents()
        self.app.processEvents()
        self.assertEqual(tactile.property("implicitHeight"), 36)
        self.assertEqual(home.property("implicitHeight"), 36)
        self.assertEqual(primary.property("implicitHeight"), 36)
        self.assertEqual(tabs.property("implicitHeight"), 42)
        self.assertTrue(self.bridge.setColor("workspaceBackground", "#ABCDEF"))
        self.app.processEvents()
        surface = window.findChild(QQuickItem, "previewWorkSurface")
        self.assertEqual(surface.property("color").name().upper(), "#ABCDEF")
        self.contract.write_text(
            '{"dark":false,"roles":{"bg":"#111111","accent":"#123456"}}',
            encoding="utf-8",
        )
        theme_bridge.reload()
        self.app.processEvents()
        self.assertIn("#123456", theme_bridge.colorsJson)
        self.assertEqual(window.property("color").name().upper(), "#F5F5F6")
        self.bridge.resetPreview()
        self.app.processEvents()
        self.assertEqual(window.property("color").name().upper(), "#111111")
        self.assertEqual(warnings, [])


if __name__ == "__main__":
    unittest.main()
