pragma Singleton

import QtQuick
import Quickshell

// The Caelestia config options the dashboard reads, at Caelestia's defaults
// (plugin/src/Caelestia/Config/*config.hpp).
QtObject {
  readonly property QtObject general: QtObject {
    readonly property real mediaGifSpeedAdjustment: 300
    readonly property string logo: ""
  }

  readonly property QtObject paths: QtObject {
    readonly property string mediaGif: Qt.resolvedUrl("../assets/bongocat.gif").toString().replace(/^file:\/\//, "")
    readonly property string lyricsDir: Quickshell.env("HOME") + "/Music/Lyrics/"
    readonly property string wallpaperDir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
  }

  readonly property QtObject border: QtObject {
    readonly property int thickness: 1
  }

  readonly property QtObject dashboard: QtObject {
    readonly property bool enabled: true
    readonly property bool showOnHover: true
    readonly property bool showDashboard: true
    readonly property bool showMedia: true
    readonly property bool showPerformance: true
    readonly property bool showWeather: true
    readonly property bool showClockSeconds: false
    readonly property int mediaUpdateInterval: 500
    readonly property int resourceUpdateInterval: 1000
    readonly property int dragThreshold: 50
    readonly property QtObject performance: QtObject {
      readonly property bool showBattery: true
      readonly property bool showGpu: true
      readonly property bool showCpu: true
      readonly property bool showMemory: true
      readonly property bool showStorage: true
      readonly property bool showNetwork: true
    }
  }

  readonly property QtObject services: QtObject {
    readonly property string weatherLocation: UserSettings.weatherLocation
    readonly property int weatherUnits: TemperatureUnit.Auto
    readonly property int sensorUnits: TemperatureUnit.Celsius
    readonly property int dataUnits: DataUnit.Binary
    readonly property int clockFormat: ClockFormat.Auto
    readonly property int gpuType: GpuType.Auto
    readonly property int visualiserBars: 60
    readonly property real audioIncrement: 0.1
    readonly property real maxVolume: 1.0
    readonly property string defaultPlayer: "Spotify"
    readonly property QtObject playerAliases: QtObject {
      readonly property var values: [{ from: "com.github.th_ch.youtube_music", to: "YT Music" }]
    }
  }

  readonly property QtObject utilities: QtObject {
    readonly property QtObject toasts: QtObject {
      readonly property bool nowPlaying: false
      readonly property bool audioOutputChanged: true
      readonly property bool audioInputChanged: true
    }
  }
}
