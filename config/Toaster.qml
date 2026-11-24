pragma Singleton

import QtQuick

// Caelestia's toasts are its own popups, which are not part of this port.
QtObject {
  function toast(title, message, icon, type, timeout) {}
}
