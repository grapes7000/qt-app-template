import QtQuick
import QtQuick.Layouts
import "../components"
import "../theme"

Flickable {
    clip: true
    contentWidth: width
    contentHeight: content.implicitHeight

    ColumnLayout {
        id: content
        width: parent.width
        spacing: 16

        Text {
            text: "Components"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: 28
            font.weight: Font.Bold
        }

        Card {
            title: "Reusable primitives"
            subtitle: "These controls intentionally depend on semantic Theme tokens, not app-specific colors."
            Layout.fillWidth: true

            RowLayout {
                spacing: 12
                PrimaryButton { text: "Primary action" }
                Text {
                    text: "Accent"
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                }
                Text {
                    text: "Success"
                    color: Theme.success
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                }
                Text {
                    text: "Warning"
                    color: Theme.warn
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                }
                Text {
                    text: "Danger"
                    color: Theme.danger
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                }
            }
        }

        Card {
            title: "Theme-derived surfaces"
            Layout.fillWidth: true

            RowLayout {
                spacing: 12
                Repeater {
                    model: [
                        { label: "Surface", color: Theme.surface },
                        { label: "Alt", color: Theme.surfaceAlt },
                        { label: "Hover", color: Theme.surfaceHover },
                        { label: "Accent soft", color: Theme.accentSoft }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        implicitWidth: 130
                        implicitHeight: 72
                        radius: Theme.radiusMedium
                        color: modelData.color
                        border.color: Theme.border
                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }
}
