import QtQuick
import Quickshell
import Quickshell.Wayland
import "components"

// One screen's layer surface for the dashboard, hung under the Omarchy bar.
PanelWindow {
  id: win

  required property var bar
  property bool open: false
  signal closeRequested()
  signal panelHovered(bool inside)

  visible: state.dashboard || panel.card.offsetScale < 1
  color: "transparent"
  // Full height and a fixed size: tab changes resize the card inside, never the surface.
  anchors { top: true; bottom: true; left: true; right: true }
  margins.top: bar && typeof bar.barSizeFor === "function" && screen ? bar.barSizeFor(screen.name) : (bar ? bar.barSize : 0)
  exclusionMode: ExclusionMode.Ignore
  WlrLayershell.namespace: "shwetankg07-dashboard"
  WlrLayershell.layer: WlrLayer.Top
  WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
  mask: Region { item: panel.region }

  ScreenState { id: state; modelData: win.screen }
  onOpenChanged: state.dashboard = open
  // Caelestia's content closes the drawer itself (the profile-picture picker does).
  Connections {
    target: state
    function onDashboardChanged() { if (!state.dashboard && win.open) win.closeRequested() }
  }

  // The mask keeps input to the card, so hovering here is hovering the panel.
  HoverHandler { parent: win.contentItem; onHoveredChanged: win.panelHovered(hovered) }

  DashboardPanel { id: panel; anchors.fill: parent; screenState: state }
}
