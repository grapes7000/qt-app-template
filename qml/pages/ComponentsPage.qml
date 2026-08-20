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
        spacing: Theme.spacingLarge

        ColumnLayout {
            spacing: Theme.spacingXXSmall
            Layout.fillWidth: true

            Text {
                text: "Components"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textTitle
                font.weight: Font.DemiBold
            }

            Text {
                text: "Compact primitives driven by semantic theme tokens."
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.textBody
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.border
        }

        Card {
            title: "Reusable primitives"
            subtitle: "Controls depend on semantic Theme tokens, not app-specific colors."
            Layout.fillWidth: true

            RowLayout {
                spacing: Theme.spacingMedium
                PrimaryButton { text: "Primary action" }
                Text {
                    text: "Accent"
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textBody
                }
                Text {
                    text: "Success"
                    color: Theme.success
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textBody
                }
                Text {
                    text: "Warning"
                    color: Theme.warn
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textBody
                }
                Text {
                    text: "Danger"
                    color: Theme.danger
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.textBody
                }
            }
        }

        Card {
            title: "Theme-derived surfaces"
            Layout.fillWidth: true

            RowLayout {
                spacing: Theme.spacingSmall
                Repeater {
                    model: [
                        { label: "Surface", color: Theme.surface },
                        { label: "Alt", color: Theme.surfaceAlt },
                        { label: "Hover", color: Theme.surfaceHover },
                        { label: "Accent soft", color: Theme.accentSoft }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        implicitWidth: 112
                        implicitHeight: 54
                        radius: Theme.radiusSmall
                        color: modelData.color
                        border.color: Theme.border
                        border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.textSmall
                        }
                    }
                }
            }
        }
    }
}
