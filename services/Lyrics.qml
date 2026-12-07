pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../config"
import "../utils/lrc.js" as Lrc

// Port of Caelestia's C++ Lyrics service (plugin/src/Caelestia/Services/lyrics.cpp): synced
// lyrics for the playing track from ~/Music/Lyrics, then lrclib, then NetEase, plus online
// candidates for the picker. Requests go through curl so they carry Caelestia's headers.
// Not ported: the on-disk lyrics cache and the per-track offset/selection memory.
Singleton {
  id: root

  readonly property var invalidCandidate: ({ backend: LyricsBackend.Auto, id: "", title: "", artist: "", album: "", duration: 0 })

  property var lyrics: []
  property var lines: []
  property int backend: LyricsBackend.Auto
  property int preferredBackend: LyricsBackend.Auto
  property var lyricCandidates: []
  property var selectedCandidate: invalidCandidate
  property bool loading: false
  property bool hasLyrics: false
  property real offset: 0
  property string trackArtist
  property string trackTitle
  property string trackAlbum
  property real trackDuration: 0
  property int requestId: 0
  property bool internalSelect: false

  readonly property string lyricsDir: Config.paths.lyricsDir.replace(/^~(?=\/|$)/, Quickshell.env("HOME")).replace(/\/+$/, "")
  readonly property var lrclibHeaders: ["User-Agent: caelestia-shell (https://github.com/caelestia-dots/shell)"]
  readonly property var netEaseHeaders: ["User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:120.0) Gecko/20100101 Firefox/120.0", "Referer: https://music.163.com/"]

  function indexForTime(time) { return Lrc.indexForTime(lines, time, offset) }
  function timeForIndex(index) { return index < 0 || index >= lines.length ? -1 : lines[index].time + offset }

  function setTrack(artist, title, album, duration) {
    const a = String(artist || "").trim(), t = String(title || "").trim()
    if (a === trackArtist && t === trackTitle && album === trackAlbum && duration === trackDuration) return
    trackArtist = a
    trackTitle = t
    trackAlbum = album || ""
    trackDuration = duration || 0
    debounce.restart()
  }

  function clearTrack() {
    requestId++
    trackArtist = ""
    trackTitle = ""
    trackAlbum = ""
    trackDuration = 0
    lyricCandidates = []
    hasLyrics = false
    loading = false
  }

  function refresh() { debounce.restart() }

  function setLines(parsed, source) {
    lines = parsed
    lyrics = parsed.map(l => l.text)
    backend = source
    hasLyrics = parsed.length > 0
  }

  function candidate(b, id, title, artist, album, duration) {
    return { backend: b, id: String(id), title: title || "", artist: artist || "", album: album || "", duration: duration || 0 }
  }

  function appendCandidates(add) {
    const next = lyricCandidates.slice()
    for (const c of add)
      if (!next.some(x => x.backend === c.backend && x.id === c.id)) next.push(c)
    if (next.length !== lyricCandidates.length) lyricCandidates = next
  }

  function select(c) {
    internalSelect = true
    selectedCandidate = c
    internalSelect = false
  }

  function containsCi(hay, needle) { return String(hay).toLowerCase().indexOf(String(needle).toLowerCase()) >= 0 }

  function query(params) {
    return Object.keys(params).map(k => encodeURIComponent(k) + "=" + encodeURIComponent(params[k])).join("&")
  }

  // GET with curl; onDone(text) on success, onFail() otherwise. Stale replies are dropped.
  function fetch(url, headers, rid, onDone, onFail) {
    const args = ["curl", "-sSfL", "--proto", "=https", "--proto-redir", "=https", "--max-time", "10", "--max-filesize", "524288", "-H", "Accept: application/json"]
    for (const h of headers) args.push("-H", h)
    args.push(url)
    const p = fetcher.createObject(root, { command: args })
    p.done.connect((ok, text) => {
      p.destroy()
      if (rid !== root.requestId) return
      if (ok) onDone(text)
      else if (onFail) onFail()
    })
    p.running = true
  }

  function doLoad() {
    if (trackArtist === "" && trackTitle === "") {
      hasLyrics = false
      lyricCandidates = []
      loading = false
      return
    }
    const rid = ++requestId
    loading = true
    hasLyrics = false
    lyricCandidates = []
    offset = 0
    select(invalidCandidate)
    // Online lookups send the track's title, artist, album and length to LRCLIB and
    // NetEase, so they only run once the user turns on onlineLyrics (config/settings.js).
    if (!UserSettings.onlineLyrics) { tryLocal(rid); return }
    searchLrclibCandidates(rid)
    searchNetEaseCandidates(rid)
    if (preferredBackend === LyricsBackend.LRCLIB) tryLrclib(rid)
    else if (preferredBackend === LyricsBackend.NetEase) tryNetEase(rid)
    else tryLocal(rid)
  }

  function chainNext(failed, rid) {
    if (rid !== requestId) return
    if (!UserSettings.onlineLyrics) { loading = false; return }
    if (preferredBackend !== LyricsBackend.Auto) { loading = false; return }
    if (failed === LyricsBackend.Local) tryLrclib(rid)
    else if (failed === LyricsBackend.LRCLIB) tryNetEase(rid)
    else loading = false
  }

  function tryLocal(rid) {
    backend = LyricsBackend.Local
    if (lyricsDir === "") { chainNext(LyricsBackend.Local, rid); return }
    const p = localFinder.createObject(root, {
      command: ["sh", "-c", "f=\"$1/$(printf %s \"$2\" | tr / _) - $(printf %s \"$3\" | tr / _).lrc\"; [ -f \"$f\" ] && { printf '%s\\n' \"$f\"; exit; }; find -L \"$1\" -type f -name '*.lrc' 2>/dev/null", "sh", lyricsDir, trackArtist, trackTitle]
    })
    p.done.connect((ok, text) => {
      p.destroy()
      if (rid !== root.requestId) return
      const paths = text.split("\n").filter(s => s !== "")
      const name = path => path.slice(path.lastIndexOf("/") + 1)
      const match = paths.find(path => (root.trackArtist === "" || root.containsCi(name(path), root.trackArtist)) && (root.trackTitle === "" || root.containsCi(name(path), root.trackTitle)))
      if (!match) { root.chainNext(LyricsBackend.Local, rid); return }
      root.readLocal(match, rid, true)
    })
    p.running = true
  }

  function readLocal(path, rid, chain) {
    const p = localFinder.createObject(root, { command: ["cat", "--", path] })
    p.done.connect((ok, text) => {
      p.destroy()
      if (rid !== root.requestId) return
      const parsed = ok ? Lrc.parse(text) : []
      if (parsed.length === 0) {
        if (chain) root.chainNext(LyricsBackend.Local, rid)
        else root.loading = false
        return
      }
      root.setLines(parsed, LyricsBackend.Local)
      const c = root.candidate(LyricsBackend.Local, path, root.trackTitle, root.trackArtist, root.trackAlbum, root.trackDuration)
      root.appendCandidates([c])
      if (chain) root.select(c)
      root.loading = false
    })
    p.running = true
  }

  function tryLrclib(rid) {
    backend = LyricsBackend.LRCLIB
    const params = { track_name: trackTitle, artist_name: trackArtist }
    if (trackAlbum !== "") params.album_name = trackAlbum
    if (trackDuration > 0 && isFinite(trackDuration)) params.duration = Math.round(trackDuration)
    fetch("https://lrclib.net/api/get?" + query(params), lrclibHeaders, rid, text => {
      let obj = {}
      try { obj = JSON.parse(text) } catch (e) {}
      const parsed = Lrc.parse(obj.syncedLyrics || "")
      if (parsed.length === 0) { chainNext(LyricsBackend.LRCLIB, rid); return }
      setLines(parsed, LyricsBackend.LRCLIB)
      const c = candidate(LyricsBackend.LRCLIB, Math.trunc(obj.id), obj.trackName, obj.artistName, obj.albumName, obj.duration)
      appendCandidates([c])
      select(c)
      loading = false
    }, () => chainNext(LyricsBackend.LRCLIB, rid))
  }

  function tryNetEase(rid) {
    backend = LyricsBackend.NetEase
    fetch("https://music.163.com/api/search/get?" + query({ s: trackTitle + " " + trackArtist, type: 1, limit: 5 }), netEaseHeaders, rid, text => {
      let songs = []
      try { songs = JSON.parse(text).result.songs || [] } catch (e) {}
      const best = songs.find(s => s.artists && s.artists.length && (containsCi(trackArtist, s.artists[0].name) || containsCi(s.artists[0].name, trackArtist)))
      if (!best) { chainNext(LyricsBackend.NetEase, rid); return }
      fetchNetEaseLyricsById(String(Math.trunc(best.id)), rid)
    }, () => chainNext(LyricsBackend.NetEase, rid))
  }

  function searchLrclibCandidates(rid) {
    fetch("https://lrclib.net/api/search?" + query({ track_name: trackTitle, artist_name: trackArtist }), lrclibHeaders, rid, text => {
      let arr = []
      try { arr = JSON.parse(text) } catch (e) {}
      appendCandidates(arr.filter(o => o.syncedLyrics !== null || o.plainLyrics !== null)
        .map(o => candidate(LyricsBackend.LRCLIB, Math.trunc(o.id), o.trackName, o.artistName, o.albumName, o.duration)))
    })
  }

  function searchNetEaseCandidates(rid) {
    fetch("https://music.163.com/api/search/get?" + query({ s: trackTitle + " " + trackArtist, type: 1, limit: 5 }), netEaseHeaders, rid, text => {
      let songs = []
      try { songs = JSON.parse(text).result.songs || [] } catch (e) {}
      appendCandidates(songs.map(s => candidate(LyricsBackend.NetEase, Math.trunc(s.id), s.name, (s.artists || []).map(a => a.name).join(", "))))
    })
  }

  function fetchLrclibById(id, rid) {
    fetch("https://lrclib.net/api/get/" + encodeURIComponent(id), lrclibHeaders, rid, text => {
      let obj = {}
      try { obj = JSON.parse(text) } catch (e) {}
      if (obj.syncedLyrics) setLines(Lrc.parse(obj.syncedLyrics), LyricsBackend.LRCLIB)
      loading = false
    }, () => { loading = false })
  }

  function fetchNetEaseLyricsById(id, rid) {
    fetch("https://music.163.com/api/song/lyric?" + query({ id: id, lv: 1, kv: 1, tv: -1 }), netEaseHeaders, rid, text => {
      let lrc = ""
      try { lrc = JSON.parse(text).lrc.lyric || "" } catch (e) {}
      if (lrc !== "") setLines(Lrc.parse(lrc), LyricsBackend.NetEase)
      loading = false
    }, () => { loading = false })
  }

  // Picking a candidate in the media tab loads it, as Lyrics::setSelectedCandidate does.
  onSelectedCandidateChanged: {
    if (internalSelect || !selectedCandidate || selectedCandidate.id === "") return
    const c = selectedCandidate
    if (c.backend !== LyricsBackend.Local && !UserSettings.onlineLyrics) return
    const rid = ++requestId
    backend = c.backend
    loading = true
    if (c.backend === LyricsBackend.LRCLIB) fetchLrclibById(c.id, rid)
    else if (c.backend === LyricsBackend.NetEase) fetchNetEaseLyricsById(c.id, rid)
    else if (c.backend === LyricsBackend.Local) readLocal(c.id, rid, false)
  }

  Connections {
    target: UserSettings
    function onOnlineLyricsChanged() { root.refresh() }
  }

  Timer {
    id: debounce
    interval: 50
    onTriggered: root.doLoad()
  }

  // One process per request; emits done(ok, stdout) once it has exited and its output closed.
  Component {
    id: fetcher

    Process {
      id: proc

      signal done(bool ok, string text)
      property bool exited: false
      property bool ok: false
      property string out: ""
      property bool streamDone: false

      function finish() { if (exited && streamDone) done(ok, out) }

      stdout: StdioCollector {
        onStreamFinished: { proc.out = text; proc.streamDone = true; proc.finish() }
      }
      onExited: code => { proc.ok = code === 0; proc.exited = true; proc.finish() }
    }
  }

  // Local lookups use the same process shape; find exits 0 even with no matches.
  property Component localFinder: fetcher
}
