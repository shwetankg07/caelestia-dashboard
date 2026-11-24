import QtQuick

// Holds a service open while this object lives, like Caelestia's C++ ServiceRef: a service
// polls only while its refCount is above zero.
QtObject {
  property QtObject service
  property QtObject held: null

  function hold(s) {
    if (held) held.refCount--
    held = s
    if (s) s.refCount++
  }

  onServiceChanged: hold(service)
  Component.onCompleted: if (held !== service) hold(service)
  Component.onDestruction: hold(null)
}
