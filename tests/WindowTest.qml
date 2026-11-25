import QtQuick
import Quickshell

// The panel window: opens under the bar, centred, with the card fully drawn,
// renders to tests/out/window.png, and unmaps once it has closed.
Item {
  property bool async: true
  readonly property var fakeBar: ({ barSize: 38, barSizeFor: name => 38 })

  function run(t) {
    const c = Qt.createComponent(Qt.resolvedUrl("../DashboardWindow.qml"))
    t.check("DashboardWindow loads", c.status === Component.Ready, c.errorString().trim().slice(0, 300))
    const b = Qt.createComponent(Qt.resolvedUrl("../BarWidget.qml"))
    t.check("BarWidget loads", b.status === Component.Ready, b.errorString().trim().slice(0, 300))
    if (c.status !== Component.Ready) { t.finish(); return }
    const w = c.createObject(this, { bar: fakeBar, screen: Quickshell.screens[0] })
    t.check("starts unmapped", w.visible === false)
    t.check("sits under the bar", w.margins.top === 38, w.margins.top)
    w.open = true
    later(900, () => {
      const card = w.contentItem.children.find(i => i.hasOwnProperty("offsetScale"))
      t.check("mapped while open", w.visible === true)
      t.check("card fully drawn", Math.abs(w.shown - card.height) < 1, w.shown + " vs " + card.height)
      t.check("card centred", Math.abs(card.x + card.width / 2 - w.width / 2) < 1, card.x)
      w.contentItem.grabToImage(r => {
        t.check("renders", r.saveToFile(Quickshell.shellDir + "/p/tests/out/window.png"))
        w.open = false
        later(900, () => { t.check("unmapped after close", w.visible === false); t.finish() })
      })
    })
  }

  function later(ms, f) {
    const tm = Qt.createQmlObject("import QtQuick; Timer {}", this)
    tm.interval = ms
    tm.triggered.connect(f)
    tm.start()
  }
}
