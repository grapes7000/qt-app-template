import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "theme"

ApplicationWindow {
    id: root
    width: 1180
    height: 760
    minimumWidth: 900
    minimumHeight: 600
    visible: true
    title: appBridge.appName
    color: Theme.bg

    property int mode: 0
    property string selectedTheme: appBridge.themes.length > 0 ? appBridge.themes[0] : ""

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
        enabled: root.mode === 0
        onActivated: appBridge.step(-1)
    }
    Shortcut {
        sequence: "Right"
        context: Qt.ApplicationShortcut
        enabled: root.mode === 0
        onActivated: appBridge.step(1)
    }
    Shortcut {
        sequence: "Return"
        context: Qt.ApplicationShortcut
        onActivated: root.mode === 0 ? appBridge.applySelected() : appBridge.applyRecolor(root.selectedTheme)
    }
    Shortcut {
        sequence: "Enter"
        context: Qt.ApplicationShortcut
        onActivated: root.mode === 0 ? appBridge.applySelected() : appBridge.applyRecolor(root.selectedTheme)
    }
    Shortcut {
        sequence: "R"
        context: Qt.ApplicationShortcut
        onActivated: {
            appBridge.refresh()
            appBridge.refreshThemes()
        }
    }

    component ModeButton: Rectangle {
        required property string label
        required property bool selected
        signal clicked()
        implicitWidth: modeLabel.implicitWidth + Theme.spacingLarge * 2
        implicitHeight: Theme.controlHeight
        radius: Theme.radiusSmall
        color: selected ? Theme.surfaceActive : modeMouse.containsMouse ? Theme.surfaceHover : "transparent"
        border.width: selected ? 1 : 0
        border.color: Theme.borderStrong

        Text {
            id: modeLabel
            anchors.centerIn: parent
            text: parent.label
            color: parent.selected ? Theme.textPrimary : Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textBody
            font.weight: parent.selected ? Font.DemiBold : Font.Normal
        }
        MouseArea {
            id: modeMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    component QuietButton: Rectangle {
        required property string label
        property bool primary: false
        signal clicked()
        implicitWidth: buttonLabel.implicitWidth + Theme.spacingLarge * 2
        implicitHeight: Theme.controlHeight
        radius: Theme.radiusSmall
        color: primary ? Theme.accent : buttonMouse.containsMouse ? Theme.surfaceHover : Theme.surfaceAlt
        border.width: primary ? 0 : 1
        border.color: Theme.border

        Text {
            id: buttonLabel
            anchors.centerIn: parent
            text: parent.label
            color: parent.primary ? Theme.onAccent : Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textBody
            font.weight: parent.primary ? Font.DemiBold : Font.Normal
        }
        MouseArea {
            id: buttonMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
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
                    text: "Wallpaper Studio"
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textTitle
                    font.weight: Font.DemiBold
                }
                Text {
                    text: root.mode === 0
                        ? (appBridge.selectedName || "No wallpapers found")
                        : (appBridge.templateName ? "Semantic template: " + appBridge.templateName : "Import the selected wallpaper to recolor")
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textSmall
                    elide: Text.ElideMiddle
                    Layout.fillWidth: true
                }
            }

            ModeButton {
                label: "Browse"
                selected: root.mode === 0
                onClicked: root.mode = 0
            }
            ModeButton {
                label: "Recolor"
                selected: root.mode === 1
                onClicked: root.mode = 1
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.border
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: root.mode

            Item {
                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingMedium

                    Rectangle {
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

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: associationRow.implicitHeight + Theme.spacingMedium * 2
                        color: Theme.bgElevated
                        radius: Theme.radiusSmall
                        border.width: 1
                        border.color: Theme.border

                        RowLayout {
                            id: associationRow
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: Theme.spacingMedium
                            anchors.rightMargin: Theme.spacingMedium
                            spacing: Theme.spacingSmall

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1
                                Text {
                                    text: "Theme association"
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.textBody
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    text: root.selectedTheme
                                        ? "theme " + root.selectedTheme + " will load this wallpaper"
                                        : "Choose a theme to bind this wallpaper"
                                    color: Theme.textMuted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.textTiny
                                }
                            }

                            ComboBox {
                                id: browseThemeBox
                                Layout.preferredWidth: 220
                                model: appBridge.themes
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.textSmall
                                onCurrentTextChanged: if (currentText) root.selectedTheme = currentText
                            }
                            QuietButton {
                                label: "Associate"
                                primary: true
                                onClicked: appBridge.associateSelectedWithTheme(root.selectedTheme)
                            }
                        }
                    }
                }
            }

            Item {
                RowLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingLarge

                    Rectangle {
                        Layout.preferredWidth: 360
                        Layout.fillHeight: true
                        color: Theme.bgElevated
                        radius: Theme.radiusMedium
                        border.width: 1
                        border.color: Theme.border

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Theme.spacingLarge
                            spacing: Theme.spacingMedium

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "Semantic colors"
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.textSection
                                    font.weight: Font.DemiBold
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: appBridge.regions.length + " regions"
                                    color: Theme.textMuted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.textTiny
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: appBridge.wallgenAvailable
                                    ? "Map each detected source color to a theme role."
                                    : "wallgen was not found on PATH."
                                wrapMode: Text.WordWrap
                                color: Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.textSmall
                            }

                            QuietButton {
                                label: appBridge.templateName ? "Re-import selected" : "Import selected wallpaper"
                                Layout.fillWidth: true
                                onClicked: appBridge.importSelectedForRecolor()
                            }

                            ScrollView {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                                Column {
                                    width: parent.width
                                    spacing: Theme.spacingSmall

                                    Repeater {
                                        model: appBridge.regions
                                        delegate: Rectangle {
                                            required property var modelData
                                            required property int index
                                            width: parent.width
                                            height: 42
                                            radius: Theme.radiusSmall
                                            color: Theme.surface
                                            border.width: 1
                                            border.color: Theme.border

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: Theme.spacingSmall
                                                anchors.rightMargin: Theme.spacingSmall
                                                spacing: Theme.spacingSmall

                                                Rectangle {
                                                    Layout.preferredWidth: 18
                                                    Layout.preferredHeight: 18
                                                    radius: 3
                                                    color: modelData.source
                                                    border.width: 1
                                                    border.color: Theme.borderStrong
                                                }
                                                Text {
                                                    text: modelData.source
                                                    color: Theme.textSecondary
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.textTiny
                                                    Layout.preferredWidth: 64
                                                }
                                                Text {
                                                    text: "→"
                                                    color: Theme.textMuted
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.textSmall
                                                }
                                                ComboBox {
                                                    id: roleBox
                                                    Layout.fillWidth: true
                                                    model: appBridge.semanticRoles
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.textSmall
                                                    Component.onCompleted: currentIndex = Math.max(0, model.indexOf(modelData.role))
                                                    onActivated: appBridge.setRegionRole(index, currentText)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: Theme.spacingMedium

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingSmall

                            Text {
                                text: "Theme"
                                color: Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.textSmall
                            }
                            ComboBox {
                                id: themeBox
                                Layout.preferredWidth: 220
                                model: appBridge.themes
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.textSmall
                                onCurrentTextChanged: if (currentText) root.selectedTheme = currentText
                            }
                            Item { Layout.fillWidth: true }
                            QuietButton {
                                label: "Preview"
                                onClicked: appBridge.previewRecolor(root.selectedTheme)
                            }
                            QuietButton {
                                label: "Apply"
                                onClicked: appBridge.applyRecolor(root.selectedTheme)
                            }
                            QuietButton {
                                label: "Associate recolored"
                                primary: true
                                onClicked: appBridge.associateRecolorWithTheme(root.selectedTheme)
                            }
                        }

                        Rectangle {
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
                                source: appBridge.recolorPreviewUrl || appBridge.selectedUrl
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: false
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.bottom: parent.bottom
                                anchors.margins: Theme.spacingMedium
                                implicitWidth: compareText.implicitWidth + Theme.spacingMedium * 2
                                implicitHeight: 28
                                radius: Theme.radiusSmall
                                color: Theme.bgElevated
                                border.width: 1
                                border.color: Theme.border
                                Text {
                                    id: compareText
                                    anchors.centerIn: parent
                                    text: appBridge.recolorPreviewUrl ? "Recolored preview" : "Original"
                                    color: Theme.textSecondary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.textTiny
                                }
                            }
                        }
                    }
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
                text: root.mode === 0
                    ? "← → select    Enter set    Associate saves for theme    R refresh"
                    : "Enter apply    Associate recolored saves for theme    R refresh"
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textTiny
            }
        }
    }
}
