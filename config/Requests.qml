pragma Singleton

import QtQuick

// Stand-in for Caelestia's C++ Requests: HTTPS GET with success and error callbacks.
// Every request has a deadline and a size cap, and plain HTTP is refused.
QtObject {
  id: root

  readonly property int timeoutMs: 10000
  readonly property int maxBytes: 512 * 1024

  property Component deadline: Component { Timer { repeat: false } }

  function get(url, onSuccess, onError) {
    const target = String(url)
    if (target.indexOf("https://") !== 0) { if (onError) onError("Only HTTPS is allowed"); return }

    const xhr = new XMLHttpRequest()
    const timer = deadline.createObject(root, { interval: timeoutMs })
    let finished = false
    // Marks the request done before anything else, so an abort() that fires
    // onreadystatechange again cannot report twice.
    function stop() {
      if (finished) return false
      finished = true
      timer.stop()
      timer.destroy()
      return true
    }
    function fail(reason, abort) {
      if (!stop()) return
      if (abort) xhr.abort()
      if (onError) onError(reason)
    }

    timer.triggered.connect(() => fail("Timed out", true))

    xhr.onreadystatechange = function() {
      if (finished) return
      if (xhr.readyState === XMLHttpRequest.HEADERS_RECEIVED) {
        const length = Number(xhr.getResponseHeader("Content-Length"))
        if (isFinite(length) && length > maxBytes) { fail("Response too large", true); return }
      }
      if (xhr.readyState === XMLHttpRequest.LOADING && xhr.responseText.length > maxBytes) {
        fail("Response too large", true); return
      }
      if (xhr.readyState !== XMLHttpRequest.DONE) return
      if (xhr.responseText.length > maxBytes) { fail("Response too large", false); return }
      if (xhr.status >= 200 && xhr.status < 300) {
        if (stop() && onSuccess) onSuccess(xhr.responseText, { status: xhr.status })
      } else {
        fail(xhr.status === 0 ? "Network error" : "HTTP " + xhr.status, false)
      }
    }
    xhr.open("GET", target)
    xhr.send()
    timer.start()
  }
}
