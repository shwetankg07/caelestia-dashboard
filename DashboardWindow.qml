import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.Commons as Commons
import "config"
import "components"
import "modules/dashboard" as Dash

// Caelestia's dashboard drawer, hung under the Omarchy bar on one screen.
// The card and its two concave corners are one shape that grows down from the
// bar's bottom edge as the Wrapper slides in.
PanelWindow {
  id: win

  required property var bar
  property bool open: false
  signal closeRequested()
  signal panelHovered(bool inside)

  readonly property real barSize: bar && typeof bar.barSizeFor === "function" && screen ? bar.barSizeFor(screen.name) : (bar ? bar.barSize : 0)
  // How much of the card is below the bar edge right now.
  readonly property real shown: Math.max(0, wrapper.y + wrapper.height)
  readonly property real rr: Math.min(Tokens.rounding.extraLarge, shown / 2)

  visible: state.dashboard || wrapper.offsetScale < 1
  color: "transparent"
  anchors { top: true; left: true; right: true }
  margins.top: barSize
  exclusionMode: ExclusionMode.Ignore
  implicitHeight: Math.max(1, wrapper.implicitHeight)
  WlrLayershell.namespace: "shwetankg07-dashboard"
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region { item: bg }

  ScreenState { id: state; modelData: win.screen }
  onOpenChanged: state.dashboard = open
  // Caelestia's content closes the drawer itself (the profile-picture picker does).
  Connections {
    target: state
    function onDashboardChanged() { if (!state.dashboard && win.open) win.closeRequested() }
  }

  // The mask keeps input to the card, so hovering this is hovering the panel.
  // It sits on the parent so the Wrapper's own hover areas do not hide it.
  HoverHandler { parent: win.contentItem; onHoveredChanged: win.panelHovered(hovered) }

  Shape {
    id: bg
    readonly property real w: wrapper.width
    readonly property real h: win.shown
    readonly property real r: win.rr

    x: wrapper.x - r
    width: w + 2 * r
    height: h
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
      fillColor: Commons.Color.bar.background
      strokeWidth: -1
      startX: 0
      startY: 0
      PathArc { x: bg.r; y: bg.r; radiusX: bg.r; radiusY: bg.r }
      PathLine { x: bg.r; y: bg.h - bg.r }
      PathArc { x: 2 * bg.r; y: bg.h; radiusX: bg.r; radiusY: bg.r; direction: PathArc.Counterclockwise }
      PathLine { x: bg.w; y: bg.h }
      PathArc { x: bg.w + bg.r; y: bg.h - bg.r; radiusX: bg.r; radiusY: bg.r; direction: PathArc.Counterclockwise }
      PathLine { x: bg.w + bg.r; y: bg.r }
      PathArc { x: bg.w + 2 * bg.r; y: 0; radiusX: bg.r; radiusY: bg.r }
      PathLine { x: 0; y: 0 }
    }

  }

  Dash.Wrapper {
    id: wrapper
    screenState: state
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
  }
}
