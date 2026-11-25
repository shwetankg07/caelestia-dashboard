import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Ui
import "hover.js" as Hover

// The bar clock. Hovering it drops Caelestia's dashboard down from the bar.
BarWidget {
  id: root
  moduleName: "shwetankg07.dashboard"

  property var hover: Hover.initial()
  readonly property var screen: root.QsWindow.window ? root.QsWindow.window.screen : null

  // open/close/opened is the shape Omarchy's bar routes panel hotkeys through.
  readonly property bool opened: hover.mode !== "closed"
  function open() { if (hover.mode === "closing") send("toggle"); if (hover.mode === "closed") send("toggle") }
  function close() { if (hover.mode !== "closed") send("toggle") }
  function toggle() { send("toggle") }

  function send(ev) {
    hover = Hover.next(hover, ev)
    if (hover.mode === "closing") grace.restart()
    else grace.stop()
  }

  // The copy on the focused monitor answers IPC, whichever copy owns the target.
  function focused() {
    var items = bar && typeof bar.moduleWidgets === "function" ? bar.moduleWidgets(moduleName) : [root]
    var name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
    for (var i = 0; i < items.length; i++) if (items[i].screen && items[i].screen.name === name) return items[i]
    return items[0] || root
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Timer { id: grace; interval: Hover.graceMs; onTriggered: root.send("timeout") }
  SystemClock { id: clock; precision: SystemClock.Minutes }
  HoverHandler { onHoveredChanged: root.send(hovered ? "enterClock" : "leaveClock") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: clock.date.toLocaleString(Qt.locale(I18n.formatLocale), root.setting("format", "ddd d MMM HH:mm"))
    hasVisualContent: text !== ""
    horizontalMargin: 8.75
    verticalPadding: 8.75
    pressFeedbackButtons: Qt.NoButton
  }

  LazyLoader {
    active: root.screen !== null
    DashboardWindow {
      bar: root.bar
      screen: root.screen
      open: root.opened
      onCloseRequested: root.close()
      onPanelHovered: inside => root.send(inside ? "enterPanel" : "leavePanel")
    }
  }

  ShellIpc {
    target: "shwetankg07.dashboard"
    function toggle(): void { root.focused().toggle() }
    function open(): void { root.focused().open() }
    function close(): void { root.focused().close() }
    function status(): string {
      var items = root.bar && typeof root.bar.moduleWidgets === "function" ? root.bar.moduleWidgets(root.moduleName) : [root]
      return items.some(w => w.opened) ? "open" : "closed"
    }
  }
}
