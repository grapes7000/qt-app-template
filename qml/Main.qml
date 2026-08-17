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

    Component.onCompleted: syncTheme()

    Connections {
        target: themeBridge
        function onThemeChanged() { root.syncTheme() }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.preferredWidth: 220
            Layout.fillHeight: true
            color: Theme.bgElevated
            border.color: Theme.border

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                Text {
                    text: appBridge.appName
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    Layout.bottomMargin: 18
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

                Text {
                    text: "v" + appBridge.appVersion
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.bg

            StackLayout {
                anchors.fill: parent
                anchors.margins: 32
                currentIndex: root.currentPage

                HomePage {}
                ComponentsPage {}
                SettingsPage {}
            }
        }
    }
}
