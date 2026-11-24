pragma Singleton

import QtQuick

// Stand-in for Caelestia's C++ Tr (Caelestia.I18n): this port is English only.
QtObject {
  readonly property var locale: Qt.locale()

  function tr(s) { return s }
  function trCtx(s, ctx) { return s }
  function trN(singular, plural, n) { return (n === 1 ? singular : plural).replace(/%n/g, n) }
  function formatDateTime(date, format) { return locale.toString(date, format) }
}
