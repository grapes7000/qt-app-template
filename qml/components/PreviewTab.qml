import QtQuick
import QtQuick.Controls
import "../theme"

TabButton {
    id: root
    implicitHeight: Metrics.tabHeight
    leftPadding: Metrics.tabPadding
    rightPadding: Metrics.tabPadding
    hoverEnabled: true

    contentItem: Text {
        text: root.text
        color: root.checked ? Theme.textPrimary : Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.textBody
        font.weight: root.checked ? Font.DemiBold : Font.Normal
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Item {
        Rectangle {
            anchors.fill: parent
            radius: Metrics.radiusTab
            color: root.checked ? Theme.tabActive
                   : root.hovered ? Theme.controlHover : Theme.tabInactive
            border.width: Metrics.edgeWidth
            border.color: root.activeFocus ? Theme.focusRing : Theme.tabEdge
        }
        Rectangle {
            // Square bottom corners; selected face covers the pane's top hairline.
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Metrics.radiusTab
            color: root.checked ? Theme.tabActive
                   : root.hovered ? Theme.controlHover : Theme.tabInactive
        }
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: Metrics.edgeWidth
            anchors.topMargin: Metrics.edgeWidth
            width: Metrics.edgeWidth
            height: parent.height - Metrics.radiusTab - Metrics.edgeWidth
            color: Theme.controlHighlight
        }
        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: Metrics.edgeWidth
            anchors.topMargin: Metrics.radiusTab
            width: Metrics.edgeWidth
            height: parent.height - Metrics.radiusTab - Metrics.edgeWidth
            color: Theme.controlShadow
        }
        Rectangle {
            visible: root.checked
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Metrics.edgeWidth
            color: Theme.tabActive
        }
    }
}
