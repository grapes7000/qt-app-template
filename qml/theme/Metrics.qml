pragma Singleton
import QtQuick

QtObject {
    // A compatible app registers geometryBridge before loading QML.
    // Replacing geometryJson causes all semantic properties to re-evaluate.
    readonly property var values: JSON.parse(geometryBridge.geometryJson)

    readonly property int controlHeight: values.controlHeight
    readonly property int tabHeight: values.tabHeight
    readonly property int buttonPadding: values.buttonPadding
    readonly property int tabPadding: values.tabPadding
    readonly property int panelPadding: values.panelPadding
    readonly property int spacingXXSmall: values.spacingXXSmall
    readonly property int spacingXSmall: values.spacingXSmall
    readonly property int spacingSmall: values.spacingSmall
    readonly property int spacingMedium: values.spacingMedium
    readonly property int spacingLarge: values.spacingLarge
    readonly property int spacingXLarge: values.spacingXLarge
    readonly property int spacingXXLarge: values.spacingXXLarge
    readonly property int radiusSmall: values.radiusSmall
    readonly property int radiusMedium: values.radiusMedium
    readonly property int radiusLarge: values.radiusLarge
    readonly property int radiusXLarge: values.radiusXLarge
    readonly property int radiusControl: values.radiusControl
    readonly property int radiusPanel: values.radiusPanel
    readonly property int radiusTab: values.radiusTab
    readonly property int sidebarWidth: values.sidebarWidth
    readonly property int contentMargin: values.contentMargin
    readonly property int contractPathMaxWidth: values.contractPathMaxWidth
    readonly property int edgeWidth: values.edgeWidth
    readonly property int indicatorWidth: values.indicatorWidth
    readonly property int indicatorHeight: values.indicatorHeight
    readonly property int swatchWidth: values.swatchWidth
    readonly property int swatchHeight: values.swatchHeight
}
