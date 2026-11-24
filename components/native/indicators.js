.pragma library
.import "bezier.js" as Bezier

// Port of Caelestia's CircularIndicatorManager and LinearIndicatorManager
// (plugin/src/Caelestia/Components/*indicatormanager.cpp), which follow Material's
// indeterminate progress animations.

function frac(playtime, start, duration) {
  return Math.max(0, Math.min(1, (playtime - start) / duration))
}

function fastOutSlowIn(x) { return Bezier.value(0.4, 0, 0.2, 1, x) }

// Returns fractions of a full turn: {start, end}.
function advance(progress, completeEnd) {
  const playtime = progress * 5400
  let start = 1520 * progress - 20
  let end = 1520 * progress
  const expand = [0, 1350, 2700, 4050]
  const collapse = [667, 2017, 3367, 4717]
  for (let i = 0; i < 4; i++) {
    end += fastOutSlowIn(frac(playtime, expand[i], 667)) * 250
    start += fastOutSlowIn(frac(playtime, collapse[i], 667)) * 250
  }
  start += (end - start) * completeEnd
  return { start: start / 360, end: end / 360 }
}

// Returns {start, end, rotation}; start is always 0 and rotation is in degrees.
function retreat(progress, completeEnd) {
  const playtime = progress * 6000
  let rotation = 1080 * progress
  for (const delay of [0, 1500, 3000, 4500]) rotation += fastOutSlowIn(frac(playtime, delay, 500)) * 90
  const f = fastOutSlowIn(frac(playtime, 0, 3000)) - fastOutSlowIn(frac(playtime, 3000, 3000))
  let end = 0.10 + (0.87 - 0.10) * f
  if (completeEnd > 0) end *= 1 - completeEnd
  return { start: 0, end: end, rotation: rotation }
}

const linearCurves = [[0.2, 0, 0.8, 1], [0.4, 0, 1, 1], [0, 0, 0.65, 1], [0.1, 0, 0.45, 1]]
const linearDurations = [533, 567, 850, 750]
const linearDelays = [1267, 1000, 333, 0]

// Returns the two disjoint segments as [{start, end}].
function linear(progress) {
  const playtime = progress * 1800
  const out = []
  for (let i = 0; i < 2; i++) {
    const s = 2 * i, e = s + 1
    const cs = linearCurves[s], ce = linearCurves[e]
    out.push({
      start: Math.max(0, Math.min(1, Bezier.value(cs[0], cs[1], cs[2], cs[3], frac(playtime, linearDelays[s], linearDurations[s])))),
      end: Math.max(0, Math.min(1, Bezier.value(ce[0], ce[1], ce[2], ce[3], frac(playtime, linearDelays[e], linearDurations[e]))))
    })
  }
  return out
}
