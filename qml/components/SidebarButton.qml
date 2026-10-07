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
        radius: Metrics.radiusSmall
        color: root.selected ? Theme.surfaceActive : (root.hovered ? Theme.surfaceHover : "transparent")

        Rectangle {
            visible: root.selected
            anchors.left: parent.left
            anchors.leftMargin: Metrics.indicatorWidth
            anchors.verticalCenter: parent.verticalCenter
            width: Metrics.indicatorWidth
            height: Metrics.indicatorHeight
            radius: Metrics.edgeWidth
            color: Theme.accent
        }
    }
}
