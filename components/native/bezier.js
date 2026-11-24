.pragma library

// y for x on a cubic bezier easing from (0,0) to (1,1), like QEasingCurve::valueForProgress
// with one BezierSpline segment.
function axis(p1, p2, t) {
  const u = 1 - t
  return 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t
}

function value(x1, y1, x2, y2, x) {
  if (x <= 0) return 0
  if (x >= 1) return 1
  let lo = 0, hi = 1, t = x
  for (let i = 0; i < 40; i++) {
    t = (lo + hi) / 2
    if (axis(x1, x2, t) < x) lo = t
    else hi = t
  }
  return axis(y1, y2, t)
}
