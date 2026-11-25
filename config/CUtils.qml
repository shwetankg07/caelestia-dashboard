pragma Singleton

import QtQuick
import Quickshell

// Stand-in for Caelestia's C++ CUtils, for the calls the dashboard makes.
QtObject {
  readonly property string version: "dashboard-port (caelestia 1e44367)"

  // In C++ this only reads its argument, so a binding that calls it depends on it.
  function dependency(value) {}
  // NaN (a 0/0 ripple ratio) clamps to lo, so no NaN alpha reaches QColor.
  function clamp(v, lo, hi) { return isNaN(v) ? lo : Math.max(lo, Math.min(hi, v)) }
  // Also maps Quickshell's qs:@/qs/ scheme, which files loaded from the shell root use.
  function toLocalFile(url) {
    const s = String(url)
    if (s.startsWith("qs:@/qs/")) return Quickshell.shellDir + "/" + decodeURIComponent(s.slice(8))
    return decodeURIComponent(s.replace(/^file:\/\//, ""))
  }
  function enumToString(target, property, value) { return String(value === undefined ? target[property] : value) }

  // C++ copies synchronously and reports success; here the copy runs detached.
  function copyFile(from, to) {
    Quickshell.execDetached(["cp", "--", toLocalFile(from), toLocalFile(to)])
    return true
  }
}
