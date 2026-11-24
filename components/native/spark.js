.pragma library

// SparklineItem::drawLine's points (plugin/src/Caelestia/Components/sparklineitem.cpp): the
// newest value at the right, sliding left by slideProgress steps.
function points(values, w, h, historyLength, slideProgress, maxValue) {
  if (values.length < 2 || historyLength < 2 || !(maxValue > 0)) return []
  const stepX = w / (historyLength - 1)
  const startX = w - (values.length - 1) * stepX - stepX * slideProgress + stepX
  return values.map((v, i) => ({ x: startX + i * stepX, y: h - (v / maxValue) * h }))
}
