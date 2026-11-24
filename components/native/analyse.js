.pragma library

// Caelestia's ImageAnalyser::analyse (plugin/src/Caelestia/Images/imageanalyser.cpp) over
// RGBA bytes: the most common colour after keeping the top 5 bits of each channel, and the
// mean perceived luminance, both over pixels that are not fully transparent.
function analyse(rgba) {
  const counts = {}
  let total = 0, count = 0, best = 0, bestCount = 0
  for (let i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] === 0) continue
    const key = ((rgba[i] & 0xF8) << 16) | ((rgba[i + 1] & 0xF8) << 8) | (rgba[i + 2] & 0xF8)
    const n = (counts[key] || 0) + 1
    counts[key] = n
    if (n > bestCount) { best = key; bestCount = n }
    const r = rgba[i] / 255, g = rgba[i + 1] / 255, b = rgba[i + 2] / 255
    total += Math.sqrt(0.299 * r * r + 0.587 * g * g + 0.114 * b * b)
    count++
  }
  return { dominant: [(best >> 16) & 0xFF, (best >> 8) & 0xFF, best & 0xFF], luminance: count === 0 ? 0 : total / count, count: count }
}
