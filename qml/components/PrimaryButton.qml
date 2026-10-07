import QtQuick
import QtQuick.Controls
import "../theme"

Button {
    id: root
    implicitHeight: Theme.controlHeight
    leftPadding: Metrics.buttonPadding
    rightPadding: Metrics.buttonPadding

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
        radius: Metrics.radiusControl
        color: root.down ? Theme.accentStrong : (root.hovered ? Theme.accentStrong : Theme.accent)
        border.color: root.activeFocus ? Theme.focusRing : "transparent"
        border.width: root.activeFocus ? Metrics.edgeWidth : 0
    }
}
