pragma Singleton

import QtQuick

// Caelestia splits config into global and per-monitor parts; this port has one config.
QtObject {
  readonly property QtObject general: Config.general
  readonly property QtObject paths: Config.paths
  readonly property QtObject dashboard: Config.dashboard
  readonly property QtObject services: Config.services
  readonly property QtObject utilities: Config.utilities
}
