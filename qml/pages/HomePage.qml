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
        spacing: Theme.spacingLarge

        ColumnLayout {
            spacing: Theme.spacingXXSmall
            Layout.fillWidth: true

            Text {
                text: "Generic Qt frontend"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textTitle
                font.weight: Font.DemiBold
            }

            Text {
                text: "Reusable PySide6 + QML shell with a Python bridge and live theme integration."
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textBody
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.border
        }

        Card {
            title: "Python ↔ QML bridge"
            subtitle: "This demo action crosses the UI/backend boundary. Replace AppBridge with your app-specific controller or service adapter."
            Layout.fillWidth: true

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingSmall

                TextField {
                    id: nameField
                    placeholderText: "Your name"
                    Layout.fillWidth: true
                    implicitHeight: Theme.controlHeight
                    leftPadding: Theme.spacingSmall
                    rightPadding: Theme.spacingSmall
                    color: Theme.textPrimary
                    placeholderTextColor: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textBody
                    selectionColor: Theme.selection
                    selectedTextColor: Theme.onAccent
                    background: Rectangle {
                        color: Theme.surfaceAlt
                        border.color: nameField.activeFocus ? Theme.focusRing : Theme.border
                        border.width: 1
                        radius: Theme.radiusSmall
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
                font.pixelSize: Theme.textBody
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
