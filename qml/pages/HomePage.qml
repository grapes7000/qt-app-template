import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"
import "../theme"

ScrollView {
    clip: true
    contentWidth: availableWidth

    ColumnLayout {
        width: parent.width
        spacing: 16

        Text {
            text: "Generic Qt frontend"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: 28
            font.weight: Font.Bold
        }

        Text {
            text: "A reusable PySide6 + QML shell with a Python bridge and live theme-engine integration."
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: 14
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        Card {
            title: "Python ↔ QML bridge"
            subtitle: "This demo action crosses the UI/backend boundary. Replace AppBridge with your app-specific controller or service adapter."
            Layout.fillWidth: true

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                TextField {
                    id: nameField
                    placeholderText: "Your name"
                    Layout.fillWidth: true
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    background: Rectangle {
                        color: Theme.surfaceAlt
                        border.color: nameField.activeFocus ? Theme.focusRing : Theme.border
                        radius: Theme.radiusMedium
                    }
                }

                PrimaryButton {
                    text: "Call Python"
                    onClicked: resultText.text = appBridge.greet(nameField.text)
                }
            }

            Text {
                id: resultText
                text: appBridge.statusMessage
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: 13
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
            }
        }

        Card {
            title: "Ready for a real backend"
            subtitle: "Keep QML focused on presentation. Put wallet, sync, media, backup, or other application logic behind Python services and expose only deliberate properties, signals, and slots through the bridge."
            Layout.fillWidth: true
        }
    }
}
