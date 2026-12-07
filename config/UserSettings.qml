pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "settings.js" as Settings

// Reads ~/.config/omarchy/caelestia.json and follows edits to it. A missing or broken
// file means the defaults in settings.js: no network lookups, no lock-screen previews.
Singleton {
  id: root

  readonly property string path: Quickshell.env("HOME") + "/.config/omarchy/caelestia.json"
  property var values: Settings.parse("")

  readonly property string weatherLocation: values.weatherLocation
  readonly property bool weatherAutoLocate: values.weatherAutoLocate
  readonly property bool onlineLyrics: values.onlineLyrics
  readonly property bool lockNotificationPreviews: values.lockNotificationPreviews

  FileView {
    path: root.path
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.values = Settings.parse(text())
    onLoadFailed: root.values = Settings.parse("")
  }
}
