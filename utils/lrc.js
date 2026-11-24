.pragma library

// Port of Lyrics::parseLrc and Lyrics::indexForTime (plugin/src/Caelestia/Services/lyrics.cpp).

const creditKeywords = ["作词", "作曲", "编曲", "制作", "收录", "演奏", "词：", "曲：", "Lyricist", "Composer", "Arranger", "Producer", "Mixing", "Mastering"]

function parse(text) {
  const out = []
  if (!text) return out
  for (const line of String(text).split("\n")) {
    const re = /\[(\d+):(\d+(?:\.\d+)?)\]/g
    const times = []
    let m
    while ((m = re.exec(line)) !== null) times.push(Number(m[1]) * 60 + Number(m[2]))
    if (!times.length) continue
    const lyric = line.replace(/\[(\d+):(\d+(?:\.\d+)?)\]/g, "").trim()
    if (times[0] < 20) {
      const lower = lyric.toLowerCase()
      const isCredit = creditKeywords.some(k => lower.indexOf(k.toLowerCase()) >= 0)
      if (isCredit && (lyric.indexOf(":") >= 0 || lyric.indexOf("：") >= 0 || lyric.length < 25)) continue
    }
    for (const t of times) out.push({ time: t, text: lyric })
  }
  out.sort((a, b) => a.time - b.time)
  return out
}

// The last line whose time is at or before `time` (minus the offset, plus 0.1 s), or -1.
function indexForTime(lines, time, offset) {
  if (!lines.length) return -1
  const target = time - offset + 0.1
  let lo = 0, hi = lines.length
  while (lo < hi) {
    const mid = (lo + hi) >> 1
    if (lines[mid].time <= target) lo = mid + 1
    else hi = mid
  }
  return lo - 1
}
