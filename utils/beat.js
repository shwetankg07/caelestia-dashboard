.pragma library

// Tempo estimate for the bongo cat. Caelestia measures BPM with aubio on the raw audio
// (plugin/src/Caelestia/Services/beattracker.cpp); this port has only cava's bars, so it
// finds kick-drum onsets in the bass bars and takes the median gap between them.

// An onset is a frame whose bass energy is over 1.5x its average across the last second
// (43 frames), at least 0.25 s after the previous onset.
function detector() {
  return {
    hist: [],
    sum: 0,
    last: -Infinity,
    push: function(energy, t) {
      const avg = this.hist.length ? this.sum / this.hist.length : 0
      this.hist.push(energy)
      this.sum += energy
      if (this.hist.length > 43) this.sum -= this.hist.shift()
      if (energy > 0.05 && energy > 1.5 * avg && t - this.last >= 0.25) {
        this.last = t
        return true
      }
      return false
    }
  }
}

// 60 / median gap of the last 8 onsets, folded into 70..180 BPM. null with under 4 onsets.
function bpm(onsetTimes) {
  const times = onsetTimes.slice(-8)
  if (times.length < 4) return null
  const gaps = []
  for (let i = 1; i < times.length; i++) gaps.push(times[i] - times[i - 1])
  gaps.sort((a, b) => a - b)
  const mid = gaps.length >> 1
  const median = gaps.length % 2 ? gaps[mid] : (gaps[mid - 1] + gaps[mid]) / 2
  if (!(median > 0)) return null
  let b = 60 / median
  while (b < 70) b *= 2
  while (b >= 180) b /= 2
  return b
}
