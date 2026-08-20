pragma Singleton
import QtQuick

QtObject {
    property bool dark: true
    property string engineName: "Built-in"
    property string fontFamily: ""
    property var _engine: ({})
    property int _version: 0

    function applyEngine(name, colorsJson, isDark, font) {
        engineName = name || "Built-in"
        fontFamily = font || ""
        dark = isDark
        try {
            _engine = colorsJson ? JSON.parse(colorsJson) : ({})
        } catch (e) {
            _engine = ({})
        }
        _version++
    }

    function fallback(name) {
        const darkPalette = {
            bg: "#18191B", bgElevated: "#1C1D1F", surface: "#1F2023",
            surfaceAlt: "#232428", surfaceHover: "#292A2E", surfaceActive: "#303136",
            border: "#2B2C30", borderStrong: "#3A3C42", textPrimary: "#D9DADD",
            textSecondary: "#9B9DA3", textMuted: "#676A72", accent: "#8B7CF8",
            accentStrong: "#A294FB", accentSoft: "#29263B", accentSoftHover: "#332F49",
            success: "#69C98D", successSoft: "#203128", warn: "#D8B864",
            warnSoft: "#322C1E", danger: "#E57B8C", dangerSoft: "#352329",
            info: "#78AEE8", infoSoft: "#202C39", scrim: "#0B0C0D",
            focusRing: "#A294FB", onAccent: "#151519", selection: "#8B7CF8"
        }
        const lightPalette = {
            bg: "#F5F5F6", bgElevated: "#F0F0F2", surface: "#FFFFFF",
            surfaceAlt: "#F4F4F5", surfaceHover: "#EDEDEF", surfaceActive: "#E5E5E8",
            border: "#DEDFE2", borderStrong: "#C7C8CC", textPrimary: "#222326",
            textSecondary: "#666970", textMuted: "#91949B", accent: "#6C5CE7",
            accentStrong: "#5748C9", accentSoft: "#ECEAF8", accentSoftHover: "#E2DEF6",
            success: "#34865A", successSoft: "#E7F2EB", warn: "#9B7417",
            warnSoft: "#F7F0DE", danger: "#BF5368", dangerSoft: "#F7E9EC",
            info: "#3977B7", infoSoft: "#E7EFF7", scrim: "#0B0C0D",
            focusRing: "#6C5CE7", onAccent: "#FFFFFF", selection: "#6C5CE7"
        }
        return (dark ? darkPalette : lightPalette)[name]
    }

    function c(name) {
        const version = _version
        return (version >= 0 && _engine[name]) ? _engine[name] : fallback(name)
    }

    readonly property color bg: c("bg")
    readonly property color bgElevated: c("bgElevated")
    readonly property color surface: c("surface")
    readonly property color surfaceAlt: c("surfaceAlt")
    readonly property color surfaceHover: c("surfaceHover")
    readonly property color surfaceActive: c("surfaceActive")
    readonly property color border: c("border")
    readonly property color borderStrong: c("borderStrong")
    readonly property color textPrimary: c("textPrimary")
    readonly property color textSecondary: c("textSecondary")
    readonly property color textMuted: c("textMuted")
    readonly property color accent: c("accent")
    readonly property color accentStrong: c("accentStrong")
    readonly property color accentSoft: c("accentSoft")
    readonly property color accentSoftHover: c("accentSoftHover")
    readonly property color success: c("success")
    readonly property color successSoft: c("successSoft")
    readonly property color warn: c("warn")
    readonly property color warnSoft: c("warnSoft")
    readonly property color danger: c("danger")
    readonly property color dangerSoft: c("dangerSoft")
    readonly property color info: c("info")
    readonly property color infoSoft: c("infoSoft")
    readonly property color scrim: c("scrim")
    readonly property color focusRing: c("focusRing")
    readonly property color onAccent: c("onAccent")
    readonly property color selection: c("selection")

    // Compact desktop design tokens. Color remains theme-engine driven; geometry does not.
    readonly property int radiusSmall: 4
    readonly property int radiusMedium: 6
    readonly property int radiusLarge: 8
    readonly property int radiusXLarge: 10

    readonly property int spacingXXSmall: 4
    readonly property int spacingXSmall: 6
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 12
    readonly property int spacingLarge: 16
    readonly property int spacingXLarge: 20
    readonly property int spacingXXLarge: 24

    readonly property int textTiny: 10
    readonly property int textSmall: 11
    readonly property int textBody: 12
    readonly property int textSection: 13
    readonly property int textTitle: 16

    readonly property int controlHeightSmall: 26
    readonly property int controlHeight: 30
    readonly property int sidebarWidth: 196
    readonly property int contentMargin: 20
}
