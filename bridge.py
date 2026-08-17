from __future__ import annotations

from PySide6.QtCore import QObject, Property, Signal, Slot


class AppBridge(QObject):
    """Small example bridge between QML and an application backend.

    Replace or extend this class in downstream apps. Keep UI-facing state here
    and keep heavy/business logic in separate service modules.
    """

    statusChanged = Signal()
    interactionCountChanged = Signal()

    def __init__(self, *, app_name: str = "Qt App Template", version: str = "0.1.0") -> None:
        super().__init__()
        self._app_name = app_name
        self._version = version
        self._status = "Frontend ready"
        self._interaction_count = 0

    @Property(str, constant=True)
    def appName(self) -> str:  # noqa: N802 - QML-facing API
        return self._app_name

    @Property(str, constant=True)
    def appVersion(self) -> str:  # noqa: N802 - QML-facing API
        return self._version

    @Property(str, notify=statusChanged)
    def statusMessage(self) -> str:  # noqa: N802
        return self._status

    @Property(int, notify=interactionCountChanged)
    def interactionCount(self) -> int:  # noqa: N802
        return self._interaction_count

    @Slot(str, result=str)
    def greet(self, name: str) -> str:
        clean_name = name.strip() or "friend"
        self._interaction_count += 1
        self.interactionCountChanged.emit()
        self._status = f"Bridge call #{self._interaction_count} completed"
        self.statusChanged.emit()
        return f"Hello, {clean_name}. Python is connected to QML."

    @Slot()
    def resetDemo(self) -> None:  # noqa: N802
        self._interaction_count = 0
        self._status = "Frontend ready"
        self.interactionCountChanged.emit()
        self.statusChanged.emit()
