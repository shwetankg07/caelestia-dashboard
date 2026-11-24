pragma Singleton

import QtQuick

// Stand-in for Caelestia's C++ Requests: HTTP GET with success and error callbacks.
QtObject {
  function get(url, onSuccess, onError) {
    const xhr = new XMLHttpRequest()
    xhr.onreadystatechange = function() {
      if (xhr.readyState !== XMLHttpRequest.DONE) return
      if (xhr.status >= 200 && xhr.status < 300) {
        if (onSuccess) onSuccess(xhr.responseText, { status: xhr.status })
      } else if (onError) {
        onError(xhr.status === 0 ? "Network error" : "HTTP " + xhr.status)
      }
    }
    xhr.open("GET", String(url))
    xhr.send()
  }
}
