.pragma library

// ButtonRow::relayout (plugin/src/Caelestia/Components/buttonrow.cpp). Each child is
// {iw, ih, fill, exp}: implicit size, its fillWidth property (undefined when it has none) and
// its shapeMorphExpansion. Returns each child's x, width and height, and the row's implicit size.
function layout(children, width, spacing) {
  const n = children.length
  const totalSpacing = (n - 1) * spacing
  let reserved = 0, unreserved = 0, fillCount = 0, maxHeight = 0
  for (const c of children) {
    maxHeight = Math.max(maxHeight, c.ih)
    if (c.fill === undefined) continue
    if (c.fill) { fillCount++; unreserved += c.iw }
    else reserved += c.iw
  }
  if (fillCount === 0) fillCount = 1
  const perItem = (width - totalSpacing - reserved) / fillCount
  const items = []
  let x = 0
  for (let i = 0; i < n; i++) {
    const base = children[i].fill ? perItem : children[i].iw
    let prev = i > 0 ? children[i - 1].exp : 0
    let next = i < n - 1 ? children[i + 1].exp : 0
    if (i > 1) prev /= 2
    if (i < n - 2) next /= 2
    const w = base + children[i].exp - prev - next
    items.push({ x: x, width: w, height: maxHeight })
    x += w + spacing
  }
  return { items: items, implicitWidth: reserved + unreserved + totalSpacing, implicitHeight: maxHeight }
}

// The row's implicit size alone. It never reads the row's width, the way the C++ one does not.
function implicitSize(children, spacing) {
  const r = layout(children, 0, spacing)
  return { width: r.implicitWidth, height: r.implicitHeight }
}
