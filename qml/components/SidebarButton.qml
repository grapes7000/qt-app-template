import QtQuick
import QtQuick.Controls
import "../theme"

Button {
    id: root
    property bool selected: false
    implicitHeight: Theme.controlHeight
    leftPadding: Theme.spacingSmall
    rightPadding: Theme.spacingSmall

    contentItem: Text {
        text: root.text
        color: root.selected ? Theme.textPrimary : Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.textBody
        font.weight: root.selected ? Font.DemiBold : Font.Normal
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    background: Rectangle {
        radius: Theme.radiusSmall
        color: root.selected ? Theme.surfaceActive : (root.hovered ? Theme.surfaceHover : "transparent")

        Rectangle {
            visible: root.selected
            anchors.left: parent.left
            anchors.leftMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            width: 2
            height: 14
            radius: 1
            color: Theme.accent
        }
    }
}
