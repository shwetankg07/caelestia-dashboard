.pragma library

// Port of Caelestia's C++ FontBuilder (plugin/src/Caelestia/Config/fontbuilder.cpp).
// Every call returns a new builder, so a builder kept in a token can be shared safely.

function spec(font) {
  const axes = {}
  const src = font.variableAxes || {}
  for (const k in src) axes[k] = src[k]
  return {
    family: font.family,
    pointSize: font.pointSize > 0 ? font.pointSize : 13,
    weight: font.weight,
    italic: !!font.italic,
    capitalization: font.capitalization === undefined ? Font.MixedCase : font.capitalization,
    variableAxes: axes
  }
}

function Builder(s) { this.s = s }

Builder.prototype.next = function(edit) {
  const s = spec(this.s)
  edit(s)
  return new Builder(s)
}
Builder.prototype.family = function(f) { return this.next(s => { s.family = f }) }
Builder.prototype.size = function(pt) {
  pt = Math.trunc(Number(pt))
  if (!(pt > 0)) pt = 1
  return this.next(s => { s.pointSize = pt; s.variableAxes.opsz = pt })
}
Builder.prototype.weight = function(w) { return this.next(s => { s.weight = w; s.variableAxes.wght = w }) }
Builder.prototype.capitalisation = function(c) { return this.next(s => { s.capitalization = c }) }
Builder.prototype.vaxis = function(tag, v) { return this.next(s => { s.variableAxes[tag] = Number(v) }) }
Builder.prototype.vaxes = function(map) {
  return this.next(s => { for (const k in (map || {})) s.variableAxes[k] = Number(map[k]) })
}
Builder.prototype.fill = function(v) { return this.vaxis("FILL", v) }
Builder.prototype.grade = function(v) { return this.vaxis("GRAD", v) }
Builder.prototype.width = function(v) { return this.vaxis("wdth", v) }
Builder.prototype.scale = function(f) { return this.size(this.s.pointSize * f) }
Builder.prototype.build = function() { return Qt.font(spec(this.s)) }

function make(font) { return new Builder(spec(font)) }

// The font Caelestia's FontStyleBase::buildFont makes from one style entry.
function styleFont(family, size, weight, axes) {
  const a = {}
  for (const k in (axes || {})) a[k] = axes[k]
  a.opsz = size
  a.wght = weight
  return Qt.font({ family: family, pointSize: size, weight: weight, variableAxes: a })
}
