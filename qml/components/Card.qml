import QtQuick
import QtQuick.Layouts
import "../theme"

Rectangle {
    id: root
    default property alias content: contentColumn.data
    property string title: ""
    property string subtitle: ""

    color: Theme.surface
    radius: Metrics.radiusPanel
    border.color: Theme.border
    border.width: Metrics.edgeWidth
    implicitHeight: contentColumn.implicitHeight + (Metrics.panelPadding * 2)

    ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        anchors.margins: Metrics.panelPadding
        spacing: Theme.spacingSmall

        Text {
            visible: root.title.length > 0
            text: root.title
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textSection
            font.weight: Font.DemiBold
            Layout.fillWidth: true
        }

        Text {
            visible: root.subtitle.length > 0
            text: root.subtitle
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textBody
            lineHeight: 1.25
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
    }
}
