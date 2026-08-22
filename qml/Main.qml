import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "theme"

ApplicationWindow {
    id: root
    width: 1080
    height: 720
    minimumWidth: 760
    minimumHeight: 520
    visible: true
    title: appBridge.appName
    color: Theme.bg

    function syncTheme() {
        Theme.applyEngine(themeBridge.name, themeBridge.colorsJson, themeBridge.dark, themeBridge.fontFamily)
    }

    Component.onCompleted: syncTheme()

    Connections {
        target: themeBridge
        function onThemeChanged() { root.syncTheme() }
    }

    Shortcut {
        sequence: "Left"
        context: Qt.ApplicationShortcut
        onActivated: appBridge.step(-1)
    }
    Shortcut {
        sequence: "Right"
        context: Qt.ApplicationShortcut
        onActivated: appBridge.step(1)
    }
    Shortcut {
        sequence: "Return"
        context: Qt.ApplicationShortcut
        onActivated: appBridge.applySelected()
    }
    Shortcut {
        sequence: "Enter"
        context: Qt.ApplicationShortcut
        onActivated: appBridge.applySelected()
    }
    Shortcut {
        sequence: "R"
        context: Qt.ApplicationShortcut
        onActivated: appBridge.refresh()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.contentMargin
        spacing: Theme.spacingMedium

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingMedium

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Wallpaper"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textTitle
                    font.weight: Font.DemiBold
                }

                Text {
                    text: appBridge.selectedName || "No wallpapers found"
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textSmall
                    elide: Text.ElideMiddle
                    Layout.fillWidth: true
                }
            }

            Text {
                text: appBridge.wallpapers.length > 0
                    ? (appBridge.selectedIndex + 1) + " / " + appBridge.wallpapers.length
                    : "0 / 0"
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textSmall
            }
        }

        Rectangle {
            id: previewFrame
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.surface
            radius: Theme.radiusMedium
            border.width: 1
            border.color: Theme.border
            clip: true

            Image {
                anchors.fill: parent
                anchors.margins: 1
                source: appBridge.selectedUrl
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                visible: appBridge.selectedUrl !== ""
            }

            Column {
                anchors.centerIn: parent
                spacing: Theme.spacingSmall
                visible: appBridge.selectedUrl === ""

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "No wallpapers"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textSection
                    font.weight: Font.DemiBold
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Add images to\n" + appBridge.wallpaperDirectory
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textSmall
                    horizontalAlignment: Text.AlignHCenter
                }
            }
        }

        ListView {
            id: thumbnails
            Layout.fillWidth: true
            Layout.preferredHeight: 112
            orientation: ListView.Horizontal
            spacing: Theme.spacingSmall
            model: appBridge.wallpapers
            clip: true
            currentIndex: appBridge.selectedIndex
            boundsBehavior: Flickable.StopAtBounds

            onCurrentIndexChanged: {
                if (currentIndex >= 0 && currentIndex !== appBridge.selectedIndex)
                    appBridge.selectIndex(currentIndex)
            }

            Connections {
                target: appBridge
                function onSelectedIndexChanged() {
                    thumbnails.currentIndex = appBridge.selectedIndex
                    if (appBridge.selectedIndex >= 0)
                        thumbnails.positionViewAtIndex(appBridge.selectedIndex, ListView.Contain)
                }
            }

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: 158
                height: 96
                radius: Theme.radiusSmall
                color: Theme.surfaceAlt
                border.width: appBridge.selectedIndex === index ? 2 : 1
                border.color: appBridge.selectedIndex === index ? Theme.accent : Theme.border
                clip: true

                Image {
                    anchors.fill: parent
                    anchors.margins: appBridge.selectedIndex === index ? 2 : 1
                    source: modelData.url
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: appBridge.selectIndex(index)
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Text {
                Layout.fillWidth: true
                text: appBridge.statusMessage
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textTiny
                elide: Text.ElideMiddle
            }

            Text {
                text: "← → select    Enter set    R refresh"
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textTiny
            }
        }
    }
}
