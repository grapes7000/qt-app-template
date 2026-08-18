import QtQuick
import QtQuick.Controls
import "../theme"

Button {
    id: root
    property bool selected: false
    implicitHeight: 42
    leftPadding: 14
    rightPadding: 14

    contentItem: Text {
        text: root.text
        color: root.selected ? Theme.textPrimary : Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: 13
        font.weight: root.selected ? Font.DemiBold : Font.Normal
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: Theme.radiusMedium
        color: root.selected ? Theme.accentSoft : (root.hovered ? Theme.surfaceHover : "transparent")
        border.color: root.selected ? Theme.accent : "transparent"
        border.width: root.selected ? 1 : 0
    }
}
