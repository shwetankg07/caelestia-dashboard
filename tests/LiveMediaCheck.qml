import QtQuick
import "../services"
import "../config"

// Live check, run by name only (tests/run.sh LiveMediaCheck): it starts cava and makes one
// weather and one lyrics lookup over the network.
Item {
  property bool async: true
  property int frames: 0

  Component { id: cavaRef; ServiceRef { service: Audio.cava } }
  Connections { target: Audio.cava; function onFrame() { frames++ } }
  Timer { id: wait; interval: 12000 }

  function run(t) {
    const ref = cavaRef.createObject(this)
    Weather.reload()
    Lyrics.setTrack("Rick Astley", "Never Gonna Give You Up", "", 213)
    wait.triggered.connect(() => {
      t.info("cava frames " + frames + ", bars " + Audio.cava.values.length + ", bpm " + Audio.beatTracker.bpm)
      t.check("cava streams frames while held", frames > 100, frames)
      t.check("cava gives 60 bars", Audio.cava.values.length === 60)
      ref.destroy()
      t.info("weather " + Weather.city + " " + Weather.temp + " " + Weather.description)
      t.check("weather loads a city and temperature", Weather.city !== "" && Weather.description !== "")
      t.info("lyrics backend " + Lyrics.backend + " lines " + Lyrics.lyrics.length + " candidates " + Lyrics.lyricCandidates.length + " first " + JSON.stringify(Lyrics.lyrics.slice(0, 2)))
      t.check("lyrics found online", Lyrics.hasLyrics && Lyrics.lyrics.length > 10 && !Lyrics.loading)
      t.check("lyrics candidates listed", Lyrics.lyricCandidates.length > 0)
      Qt.callLater(() => { t.check("cava stops when released", !Audio.cava.running); t.finish() })
    })
    wait.start()
  }
}
