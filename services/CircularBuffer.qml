import QtQuick

// QML stand-in for Caelestia's C++ CircularBuffer: the last `capacity` values pushed.
QtObject {
  property int capacity: 0
  property var values: []
  readonly property int count: values.length
  readonly property real maximum: values.length ? Math.max(...values) : 0

  function push(v) {
    const next = values.concat([v])
    values = next.length > capacity ? next.slice(next.length - capacity) : next
  }
  function clear() { values = [] }
  function at(i) { return values[i] }
}
