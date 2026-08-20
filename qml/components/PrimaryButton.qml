import QtQuick
import QtQuick.Controls
import "../theme"

Button {
    id: root
    implicitHeight: Theme.controlHeight
    leftPadding: Theme.spacingMedium
    rightPadding: Theme.spacingMedium

    contentItem: Text {
        text: root.text
        color: Theme.onAccent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.textBody
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: Theme.radiusSmall
        color: root.down ? Theme.accentStrong : (root.hovered ? Theme.accentStrong : Theme.accent)
        border.color: root.activeFocus ? Theme.focusRing : "transparent"
        border.width: root.activeFocus ? 1 : 0
    }
}
