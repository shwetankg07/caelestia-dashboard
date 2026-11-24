pragma Singleton

import QtQuick
import Quickshell

// Stand-in for Caelestia's C++ CUtils, for the calls the dashboard makes.
QtObject {
  readonly property string version: "dashboard-port (caelestia 1e44367)"

  // In C++ this only reads its argument, so a binding that calls it depends on it.
  function dependency(value) {}
  function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)) }
  function toLocalFile(url) { return decodeURIComponent(String(url).replace(/^file:\/\//, "")) }
  function enumToString(target, property, value) { return String(value === undefined ? target[property] : value) }

  // C++ copies synchronously and reports success; here the copy runs detached.
  function copyFile(from, to) {
    Quickshell.execDetached(["cp", "--", toLocalFile(from), toLocalFile(to)])
    return true
  }
}
