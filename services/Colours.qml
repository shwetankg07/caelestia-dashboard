pragma Singleton

import QtQuick
import qs.Commons as Commons

// Caelestia's Material 3 colour roles, derived from the live Omarchy theme instead of
// a wallpaper scheme. Transparency is off, as in Caelestia's defaults, so tPalette is
// the palette and layer() returns its colour unchanged.
QtObject {
  id: root

  function mix(a, b, t) {
    return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1)
  }

  function getLuminance(c) {
    if (c.r == 0 && c.g == 0 && c.b == 0) return 0
    return Math.sqrt(0.299 * (c.r ** 2) + 0.587 * (c.g ** 2) + 0.114 * (c.b ** 2))
  }

  function layer(c, layer) { return c }

  function on(c) {
    if (c.hslLightness < 0.5) return Qt.hsla(c.hslHue, c.hslSaturation, 0.9, 1)
    return Qt.hsla(c.hslHue, c.hslSaturation, 0.1, 1)
  }

  readonly property color bg: Commons.Color.background
  readonly property color fg: Commons.Color.foreground
  readonly property color accent: Commons.Color.accent
  readonly property bool light: getLuminance(bg) > 0.5

  readonly property QtObject palette: QtObject {
    readonly property color m3surface: root.bg
    readonly property color m3onSurface: root.fg
    readonly property color m3onSurfaceVariant: root.mix(root.fg, Commons.Color.muted, 0.4)
    readonly property color m3surfaceContainerLowest: root.mix(root.bg, root.fg, 0.04)
    readonly property color m3surfaceContainerLow: root.mix(root.bg, root.fg, 0.06)
    readonly property color m3surfaceContainer: root.mix(root.bg, root.fg, 0.08)
    readonly property color m3surfaceContainerHigh: root.mix(root.bg, root.fg, 0.11)
    readonly property color m3surfaceContainerHighest: root.mix(root.bg, root.fg, 0.14)
    readonly property color m3primary: root.accent
    readonly property color m3onPrimary: root.bg
    readonly property color m3primaryContainer: root.mix(root.bg, root.accent, 0.25)
    readonly property color m3onPrimaryContainer: root.mix(root.accent, root.fg, 0.5)
    readonly property color m3secondary: root.mix(root.accent, root.fg, 0.3)
    readonly property color m3onSecondary: root.bg
    readonly property color m3secondaryContainer: root.mix(root.bg, m3secondary, 0.25)
    readonly property color m3onSecondaryContainer: root.fg
    readonly property color m3tertiary: root.mix(Commons.Color.urgent, root.accent, 0.5)
    readonly property color m3onTertiary: root.bg
    readonly property color m3tertiaryContainer: root.mix(root.bg, m3tertiary, 0.25)
    readonly property color m3onTertiaryContainer: root.fg
    readonly property color m3error: Commons.Color.urgent
    readonly property color m3onError: root.bg
    readonly property color m3outline: Commons.Color.muted
    readonly property color m3outlineVariant: root.mix(root.bg, Commons.Color.muted, 0.5)
    readonly property color m3scrim: "#000000"
    readonly property color m3shadow: "#000000"
  }

  readonly property QtObject tPalette: palette
}
