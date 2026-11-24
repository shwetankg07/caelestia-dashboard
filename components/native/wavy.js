.pragma library

// The point lists Caelestia's WavyLine paints (plugin/src/Caelestia/Components/wavyline.cpp).

function linearPoints(p) {
  const amplitude = p.lineWidth * p.amplitudeMultiplier
  const phase = p.waveProgress * 2 * Math.PI
  const centerY = p.height / 2
  const len = p.fullLength > 0 ? p.fullLength : 1
  const start = p.lineWidth / 2
  const fullEnd = p.width - p.lineWidth / 2
  const drawEnd = start + (fullEnd - start) * p.value
  const out = []
  for (let x = Math.trunc(p.lineWidth / 2); x <= drawEnd; x++) {
    const theta = p.frequency * 2 * Math.PI * (x + p.startX) / len + phase
    out.push({ x: x, y: centerY + amplitude * Math.sin(theta) })
  }
  return out
}

function arcPoints(p) {
  const fullAngle = p.fullAngle * Math.PI / 180
  if (fullAngle <= 0) return []
  const amplitude = p.lineWidth * p.amplitudeMultiplier
  const cx = p.width / 2, cy = p.height / 2
  const radius = p.radius > 0 ? p.radius : (Math.min(p.width, p.height) - p.lineWidth - 2 * amplitude) / 2
  if (radius <= 0) return []
  const phase = p.waveProgress * 2 * Math.PI
  const len = p.fullLength > 0 ? p.fullLength : radius * fullAngle
  const drawAngle = fullAngle * p.value
  if (drawAngle <= 0) return []
  const segments = Math.max(64, Math.ceil(radius * drawAngle))
  const dTheta = drawAngle / segments
  const startAngle = p.startAngle * Math.PI / 180
  const out = []
  for (let i = 0; i <= segments; i++) {
    const theta = startAngle + i * dTheta
    const phi = p.frequency * 2 * Math.PI * (i * dTheta * radius + p.startX) / len + phase
    const r = radius + amplitude * Math.sin(phi)
    out.push({ x: cx + r * Math.cos(theta), y: cy + r * Math.sin(theta) })
  }
  return out
}
