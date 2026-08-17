import QtQuick
import QtQuick.Controls
import "../theme"

Button {
    id: root
    implicitHeight: 40
    leftPadding: 18
    rightPadding: 18

    contentItem: Text {
        text: root.text
        color: Theme.onAccent
        font.family: Theme.fontFamily
        font.pixelSize: 13
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: Theme.radiusMedium
        color: root.down ? Theme.accentStrong : (root.hovered ? Theme.accentStrong : Theme.accent)
        border.color: root.activeFocus ? Theme.focusRing : "transparent"
        border.width: root.activeFocus ? 2 : 0
    }
}
