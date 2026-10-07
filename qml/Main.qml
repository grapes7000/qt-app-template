import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"
import "pages"
import "theme"

ApplicationWindow {
    id: root
    width: 1120
    height: 720
    minimumWidth: 860
    minimumHeight: 560
    visible: true
    title: appBridge.appName
    color: Theme.bg

    property int currentPage: 0

    function syncTheme() {
        Theme.applyEngine(themeBridge.name, themeBridge.colorsJson, themeBridge.dark, themeBridge.fontFamily)
    }

    function syncPreview() {
        Theme.applyPreview(geometryBridge.previewColorsJson)
    }

    Component.onCompleted: {
        syncTheme()
        syncPreview()
    }

    Connections {
        target: themeBridge
        function onThemeChanged() { root.syncTheme() }
    }

    Connections {
        target: geometryBridge
        function onPreviewChanged() { root.syncPreview() }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.preferredWidth: Metrics.sidebarWidth
            Layout.fillHeight: true
            color: Theme.bgElevated

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: Theme.spacingMedium
                anchors.rightMargin: Theme.spacingMedium
                anchors.topMargin: Theme.spacingMedium
                anchors.bottomMargin: Theme.spacingSmall
                spacing: Theme.spacingXSmall

                Text {
                    text: appBridge.appName
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textSection
                    font.weight: Font.DemiBold
                    Layout.leftMargin: Theme.spacingXSmall
                    Layout.rightMargin: Theme.spacingXSmall
                    Layout.bottomMargin: Theme.spacingSmall
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                SidebarButton {
                    text: "Home"
                    selected: root.currentPage === 0
                    Layout.fillWidth: true
                    onClicked: root.currentPage = 0
                }
                SidebarButton {
                    text: "Components"
                    selected: root.currentPage === 1
                    Layout.fillWidth: true
                    onClicked: root.currentPage = 1
                }
                SidebarButton {
                    text: "Settings"
                    selected: root.currentPage === 2
                    Layout.fillWidth: true
                    onClicked: root.currentPage = 2
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Metrics.edgeWidth
                    color: Theme.border
                    Layout.bottomMargin: Theme.spacingXSmall
                }

                Text {
                    text: "v" + appBridge.appVersion
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textTiny
                    Layout.leftMargin: Theme.spacingXSmall
                }
            }

            Rectangle {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                width: Metrics.edgeWidth
                color: Theme.border
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.bg

            StackLayout {
                anchors.fill: parent
                anchors.margins: Metrics.contentMargin
                currentIndex: root.currentPage

                HomePage {}
                ComponentsPage {}
                SettingsPage {}
            }
        }
    }
}
