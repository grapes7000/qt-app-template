import QtQuick
import QtQuick.Layouts
import "../components"
import "../theme"

ColumnLayout {
    spacing: 16

    Text {
        text: "Settings"
        color: Theme.textPrimary
        font.family: Theme.fontFamily
        font.pixelSize: 28
        font.weight: Font.Bold
    }

    Card {
        title: "Theme engine"
        subtitle: themeBridge.connected ? "Connected to the active desktop theme contract." : "Theme contract not found; using built-in fallback tokens."
        Layout.fillWidth: true

        GridLayout {
            columns: 2
            columnSpacing: 18
            rowSpacing: 8

            Text { text: "Theme"; color: Theme.textMuted; font.family: Theme.fontFamily }
            Text { text: Theme.engineName; color: Theme.textPrimary; font.family: Theme.fontFamily }
            Text { text: "Mode"; color: Theme.textMuted; font.family: Theme.fontFamily }
            Text { text: Theme.dark ? "Dark" : "Light"; color: Theme.textPrimary; font.family: Theme.fontFamily }
            Text { text: "Font"; color: Theme.textMuted; font.family: Theme.fontFamily }
            Text { text: Theme.fontFamily.length ? Theme.fontFamily : "Application default"; color: Theme.textPrimary; font.family: Theme.fontFamily }
            Text { text: "Contract"; color: Theme.textMuted; font.family: Theme.fontFamily }
            Text { text: themeBridge.sourcePath; color: Theme.textSecondary; font.family: Theme.fontFamily; elide: Text.ElideMiddle; Layout.maximumWidth: 560 }
        }
    }

    Item { Layout.fillHeight: true }
}
