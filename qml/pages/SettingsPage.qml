import QtQuick
import QtQuick.Layouts
import "../components"
import "../theme"

ColumnLayout {
    spacing: Theme.spacingLarge

    ColumnLayout {
        spacing: Theme.spacingXXSmall
        Layout.fillWidth: true

        Text {
            text: "Settings"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textTitle
            font.weight: Font.DemiBold
        }

        Text {
            text: "Theme and application appearance details."
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textBody
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Metrics.edgeWidth
        color: Theme.border
    }

    Card {
        title: "Theme engine"
        subtitle: themeBridge.connected ? "Connected to the active desktop theme contract." : "Theme contract not found; using built-in neutral fallback tokens."
        Layout.fillWidth: true

        GridLayout {
            columns: 2
            columnSpacing: Theme.spacingLarge
            rowSpacing: Theme.spacingSmall

            Text { text: "Theme"; color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: Theme.textBody }
            Text { text: Theme.engineName; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: Theme.textBody }
            Text { text: "Mode"; color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: Theme.textBody }
            Text { text: Theme.dark ? "Dark" : "Light"; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: Theme.textBody }
            Text { text: "Font"; color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: Theme.textBody }
            Text { text: Theme.fontFamily.length ? Theme.fontFamily : "Application default"; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: Theme.textBody }
            Text { text: "Contract"; color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: Theme.textBody }
            Text { text: themeBridge.sourcePath; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.textSmall; elide: Text.ElideMiddle; Layout.maximumWidth: Metrics.contractPathMaxWidth }
        }
    }

    Item { Layout.fillHeight: true }
}
