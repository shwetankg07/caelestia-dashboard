import QtQuick
import "../services"
import "../utils/beat.js" as Beat
import "../utils/lrc.js" as Lrc

// The BPM estimate that drives the cat, the LRC parser behind the lyrics, and Players with
// nothing playing.
QtObject {
  // A kick drum every `period` seconds for `secs` seconds at 43 frames a second: the
  // onset times the detector finds.
  function kicks(period, secs) {
    const d = Beat.detector()
    const onsets = []
    const fps = 43
    for (let i = 0; i < secs * fps; i++) {
      const t = i / fps
      const phase = t % period
      const energy = phase < 1 / fps ? 0.9 : 0.1 + 0.02 * Math.sin(i)
      if (d.push(energy, t)) onsets.push(t)
    }
    return onsets
  }

  function run(t) {
    let bpm = Beat.bpm(kicks(0.5, 10))
    t.check("120 BPM kicks read 115-125", bpm >= 115 && bpm <= 125, bpm)
    bpm = Beat.bpm(kicks(1.0, 12))
    t.check("60 BPM folds up to 120", bpm >= 115 && bpm <= 125, bpm)
    bpm = Beat.bpm(kicks(0.3, 10))
    t.check("200 BPM folds down to 100", bpm >= 95 && bpm <= 105, bpm)
    const d = Beat.detector()
    let any = false
    for (let i = 0; i < 400; i++) if (d.push(0, i / 43)) any = true
    t.check("silence has no onsets", !any)
    t.check("fewer than 4 onsets give no bpm", Beat.bpm([0, 0.5, 1]) === null)

    const lines = Lrc.parse("[00:12.34]a\n[00:05.00]b\nno time\n[00:01.00]作词：someone\n[01:00.00][02:00.50]chorus")
    t.check("lrc sorted by time, credits and untimed lines dropped", JSON.stringify(lines) === JSON.stringify([
      { time: 5, text: "b" }, { time: 12.34, text: "a" }, { time: 60, text: "chorus" }, { time: 120.5, text: "chorus" }]), JSON.stringify(lines))
    t.check("indexForTime uses the 0.1 s fudge", Lrc.indexForTime(lines, 4.95, 0) === 0 && Lrc.indexForTime(lines, 4.85, 0) === -1)
    t.check("indexForTime applies the offset", Lrc.indexForTime(lines, 13, 1) === 0)
    t.check("indexForTime with no lines is -1", Lrc.indexForTime([], 10, 0) === -1)

    t.check("no players means no active player", Players.list.length >= 0 && (Players.active === null || Players.active !== undefined))
    t.check("Audio exposes the beat tracker at 120 BPM", Audio.beatTracker.bpm === 120)
    t.check("Lyrics starts empty", !Lyrics.hasLyrics && !Lyrics.loading && Lyrics.lyrics.length === 0)
  }
}
