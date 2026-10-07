import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import "../components"
import "../theme"

Flickable {
    id: root
    clip: true
    contentWidth: width
    contentHeight: content.implicitHeight
    property var geometryControls: [
        { key: "controlHeight", label: "Control height", min: 20, max: 80 },
        { key: "tabHeight", label: "Tab height", min: 20, max: 80 },
        { key: "buttonPadding", label: "Button padding", min: 2, max: 40 },
        { key: "tabPadding", label: "Tab padding", min: 2, max: 40 },
        { key: "panelPadding", label: "Panel padding", min: 2, max: 40 },
        { key: "spacingSmall", label: "Small gap", min: 0, max: 40 },
        { key: "spacingMedium", label: "Medium gap", min: 0, max: 48 },
        { key: "radiusControl", label: "Button radius", min: 0, max: 24 },
        { key: "radiusTab", label: "Tab radius", min: 0, max: 24 },
        { key: "radiusPanel", label: "Panel radius", min: 0, max: 32 }
    ]
    property var colorControls: [
        { key: "tabActive", label: "Selected tab" },
        { key: "tabInactive", label: "Inactive tab" },
        { key: "controlFace", label: "Button face" },
        { key: "workspaceBackground", label: "Work surface" }
    ]

    FileDialog {
        id: importDialog
        title: "Import standalone geometry JSON"
        nameFilters: ["Geometry JSON (*.json)"]
        onAccepted: geometryBridge.importGeometry(selectedFile.toString())
    }
    FileDialog {
        id: exportDialog
        title: "Export standalone geometry JSON"
        fileMode: FileDialog.SaveFile
        nameFilters: ["Geometry JSON (*.json)"]
        onAccepted: geometryBridge.exportGeometry(selectedFile.toString())
    }
    Dialog {
        id: overwriteDialog
        title: "Replace saved local preview?"
        modal: true
        standardButtons: Dialog.Yes | Dialog.Cancel
        onAccepted: geometryBridge.savePreview()
    }

    ColumnLayout {
        id: content
        width: root.width
        spacing: Metrics.spacingLarge

        Text {
            text: "Visual playground · checkpoint A"
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textTitle
            font.weight: Font.DemiBold
        }
        Text {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: "Try connected tabs, compact buttons and flat work surfaces. Values are provisional until you review the look."
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.textBody
        }
        Flow {
            Layout.fillWidth: true
            spacing: Metrics.spacingSmall
            PreviewButton { text: "System"; onClicked: geometryBridge.resetPreview() }
            PreviewButton { text: "Light"; onClicked: geometryBridge.applyColorPreset("light") }
            PreviewButton { text: "Dark"; onClicked: geometryBridge.applyColorPreset("dark") }
            PreviewButton { text: "Purple light"; onClicked: geometryBridge.applyColorPreset("purple-light") }
            PreviewButton { text: "Purple dark"; onClicked: geometryBridge.applyColorPreset("purple-dark") }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Metrics.edgeWidth
            color: Theme.divider
        }

        // Both examples use the same provisional PreviewTab and PreviewButton controls.
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            TabBar {
                id: tabs
                objectName: "previewTabs"
                Layout.fillWidth: true
                Layout.preferredHeight: Metrics.tabHeight
                background: Item {}
                PreviewTab { objectName: "workspaceTab"; text: "Workspace" }
                PreviewTab { objectName: "notesTab"; text: "Notes" }
                PreviewTab { objectName: "compareTab"; text: "Compare" }
            }

            Rectangle {
                objectName: "previewWorkSurface"
                Layout.fillWidth: true
                Layout.preferredHeight: Metrics.controlHeight * 5
                color: Theme.workspaceBackground
                radius: Metrics.radiusPanel
                border.width: Metrics.edgeWidth
                border.color: Theme.divider

                Rectangle {
                    x: tabs.currentIndex * (tabs.width / tabs.count) + Metrics.edgeWidth
                    y: 0
                    width: tabs.width / tabs.count - Metrics.edgeWidth * 2
                    height: Metrics.edgeWidth
                    color: Theme.tabActive
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Metrics.panelPadding
                    spacing: Metrics.spacingMedium
                    Text {
                        text: ["Workspace", "Notes", "Compare"][tabs.currentIndex] + " · joined content pane"
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.textSection
                        font.weight: Font.DemiBold
                    }
                    TextField {
                        id: sampleInput
                        objectName: "previewInput"
                        Layout.fillWidth: true
                        implicitHeight: Metrics.controlHeight
                        leftPadding: Metrics.buttonPadding
                        rightPadding: Metrics.buttonPadding
                        placeholderText: "Flat editable input"
                        color: Theme.textPrimary
                        placeholderTextColor: Theme.textMuted
                        font.pixelSize: Theme.textBody
                        background: Rectangle {
                            color: Theme.inputBackground
                            radius: Metrics.radiusControl
                            border.width: Metrics.edgeWidth
                            border.color: sampleInput.activeFocus ? Theme.focusRing : Theme.divider
                        }
                    }
                    RowLayout {
                        spacing: Metrics.spacingSmall
                        PreviewButton { objectName: "tactileButton"; text: "Tactile"; look: "tactile" }
                        PreviewButton { text: "Flat"; look: "flat" }
                        PreviewButton { text: "Accent"; look: "accent" }
                        PreviewButton { text: "Disabled"; enabled: false }
                    }
                    Item { Layout.fillHeight: true }
                }
            }
        }

        Text {
            text: "Compare material and spacing"
            color: Theme.textPrimary
            font.pixelSize: Theme.textSection
            font.weight: Font.DemiBold
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Metrics.controlHeight * 2 + Metrics.panelPadding * 2
            color: Theme.panelBackground
            border.width: Metrics.edgeWidth
            border.color: Theme.divider
            radius: Metrics.radiusPanel
            RowLayout {
                anchors.fill: parent
                anchors.margins: Metrics.panelPadding
                spacing: Metrics.spacingMedium
                PreviewButton { text: "Secondary action"; look: "tactile" }
                PreviewButton { text: "Quiet action"; look: "flat" }
                Text {
                    text: "Flat panel · 1 px hairline"
                    color: Theme.textSecondary
                    font.pixelSize: Theme.textBody
                }
            }
        }

        Text {
            text: "Live geometry · exact logical pixels"
            color: Theme.textPrimary
            font.pixelSize: Theme.textSection
            font.weight: Font.DemiBold
        }
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Metrics.spacingLarge
            rowSpacing: Metrics.spacingSmall
            Repeater {
                model: root.geometryControls
                delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: Metrics.spacingSmall
                    Text {
                        Layout.fillWidth: true
                        text: modelData.label + ": " + Metrics[modelData.key] + " px"
                        color: Theme.textPrimary
                        font.pixelSize: Theme.textBody
                    }
                    SpinBox {
                        id: metricSpin
                        objectName: modelData.key + "Spin"
                        from: modelData.min
                        to: modelData.max
                        value: Metrics[modelData.key]
                        editable: true
                        onValueModified: geometryBridge.setValue(modelData.key, value)
                        Connections {
                            target: geometryBridge
                            function onGeometryChanged() {
                                metricSpin.value = JSON.parse(geometryBridge.geometryJson)[modelData.key]
                            }
                        }
                    }
                }
            }
        }
        Text {
            text: "Neutral colors · #RRGGBB"
            color: Theme.textPrimary
            font.pixelSize: Theme.textSection
            font.weight: Font.DemiBold
        }
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Metrics.spacingLarge
            rowSpacing: Metrics.spacingSmall
            Repeater {
                model: root.colorControls
                delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: Metrics.spacingSmall
                    Rectangle {
                        width: Metrics.controlHeight
                        height: Metrics.controlHeight
                        color: Theme[modelData.key]
                        border.width: Metrics.edgeWidth
                        border.color: Theme.divider
                    }
                    Text {
                        text: modelData.label
                        color: Theme.textPrimary
                        font.pixelSize: Theme.textBody
                    }
                    TextField {
                        id: colorEntry
                        Layout.fillWidth: true
                        text: Theme[modelData.key].toString().toUpperCase()
                        onAccepted: {
                            if (geometryBridge.setColor(modelData.key, text))
                                text = Qt.binding(function() { return Theme[modelData.key].toString().toUpperCase() })
                        }
                    }
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            spacing: Metrics.spacingSmall
            PreviewButton { text: "Reset preview"; onClicked: geometryBridge.resetPreview() }
            PreviewButton {
                text: "Save local preview"
                onClicked: geometryBridge.previewExists ? overwriteDialog.open() : geometryBridge.savePreview()
            }
            PreviewButton { text: "Load local preview"; onClicked: geometryBridge.loadPreview() }
            PreviewButton { text: "Export geometry…"; onClicked: exportDialog.open() }
            PreviewButton { text: "Import geometry…"; onClicked: importDialog.open() }
        }
        Text {
            Layout.fillWidth: true
            text: geometryBridge.message
            wrapMode: Text.WordWrap
            color: Theme.textSecondary
            font.pixelSize: Theme.textBody
        }
        Text {
            Layout.fillWidth: true
            text: "Local preview saves to your XDG app config. Geometry export is standalone; desktop theme colors remain separate."
            wrapMode: Text.WordWrap
            color: Theme.textMuted
            font.pixelSize: Theme.textSmall
        }
    }
}
