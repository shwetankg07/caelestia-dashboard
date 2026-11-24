import QtQuick
import Quickshell

// Test harness. Loads each p/tests/<Name>.qml named in DASH_TESTS and calls run(t).
// A test with `property bool async: true` calls t.finish() itself.
ShellRoot {
  id: root

  readonly property var names: (Quickshell.env("DASH_TESTS") || "").split(" ").filter(s => s !== "")
  property int failed: 0
  property int pending: 0
  property bool started: false

  Item { id: holder }

  Component {
    id: checker
    QtObject {
      property string test: ""
      property bool done: false
      function check(name, cond, detail) {
        if (cond) console.log("PASS " + test + ": " + name)
        else { root.failed++; console.log("FAIL " + test + ": " + name + (detail === undefined ? "" : " (got " + detail + ")")) }
      }
      function info(text) { console.log("INFO " + test + ": " + text) }
      function finish() { if (done) return; done = true; root.pending--; root.maybeDone() }
    }
  }

  function maybeDone() {
    if (started && pending <= 0) { console.log("DONE " + failed + " failed"); Qt.callLater(Qt.quit) }
  }

  Timer {
    interval: 100000
    running: true
    onTriggered: { root.failed++; console.log("FAIL harness: timeout, " + root.pending + " pending"); root.pending = 0; root.maybeDone() }
  }

  Component.onCompleted: Qt.callLater(function() {
    for (const n of names) {
      const c = Qt.createComponent(Qt.resolvedUrl("p/tests/" + n + ".qml"))
      if (c.status !== Component.Ready) { failed++; console.log("FAIL " + n + ": load " + c.errorString()); continue }
      const o = c.createObject(holder)
      if (!o) { failed++; console.log("FAIL " + n + ": create"); continue }
      const t = checker.createObject(root, { test: n })
      pending++
      try { o.run(t) } catch (e) { t.check("threw " + e, false) ; t.finish(); continue }
      if (!o.async) t.finish()
    }
    started = true
    maybeDone()
  })
}
