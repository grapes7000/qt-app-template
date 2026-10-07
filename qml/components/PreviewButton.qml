import QtQuick
import QtQuick.Controls
import "../theme"

Button {
    id: root
    // Provisional material options for visual review, not a production button API.
    property string look: "tactile" // tactile, flat, accent
    implicitHeight: Metrics.controlHeight
    leftPadding: Metrics.buttonPadding
    rightPadding: Metrics.buttonPadding
    hoverEnabled: true

    contentItem: Text {
        text: root.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.textBody
        color: root.look === "accent" ? Theme.onAccent : Theme.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        opacity: root.enabled ? 1 : 0.55
    }

    background: Rectangle {
        radius: Metrics.radiusControl
        color: root.look === "accent" ? (root.down ? Theme.accentStrong : Theme.accent)
              : root.look === "flat" ? (root.down ? Theme.controlPressed : root.hovered ? Theme.controlHover : Theme.panelBackground)
              : root.down ? Theme.controlPressed : root.hovered ? Theme.controlHover : Theme.controlFace
        border.width: Metrics.edgeWidth
        border.color: root.activeFocus ? Theme.focusRing : Theme.divider
        opacity: root.enabled ? 1 : 0.55

        Rectangle {
            visible: root.look === "tactile" && root.enabled
            x: Metrics.edgeWidth
            y: Metrics.edgeWidth
            width: parent.width - Metrics.edgeWidth * 2
            height: Metrics.edgeWidth
            color: root.down ? Theme.controlShadow : Theme.controlHighlight
        }
        Rectangle {
            visible: root.look === "tactile" && root.enabled
            anchors.right: parent.right
            anchors.rightMargin: Metrics.edgeWidth
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Metrics.edgeWidth
            width: parent.width - Metrics.edgeWidth * 2
            height: Metrics.edgeWidth
            color: root.down ? Theme.controlHighlight : Theme.controlShadow
        }
    }
}
