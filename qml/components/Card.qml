import QtQuick
import QtQuick.Layouts
import "../theme"

Rectangle {
    id: root
    default property alias content: contentColumn.data
    property string title: ""
    property string subtitle: ""

    color: Theme.surface
    radius: Theme.radiusMedium
    border.color: Theme.border
    border.width: 1
    implicitHeight: contentColumn.implicitHeight + (Theme.spacingMedium * 2)

    ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        anchors.margins: Theme.spacingMedium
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
