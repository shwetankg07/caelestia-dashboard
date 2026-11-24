import QtQuick
import "../components/native/bezier.js" as Bezier
import "../components/native/indicators.js" as Indicators
import "../components/native/wavy.js" as Wavy
import "../components/native/analyse.js" as Analyse
import "../components/native/buttonrow.js" as ButtonRow
import "../components/native/spark.js" as Spark

// The math behind the QML stand-ins for Caelestia's C++ items.
QtObject {
  function near(a, b, eps) { return Math.abs(a - b) <= (eps || 1e-3) }

  function run(t) {
    t.check("bezier starts at 0", Bezier.value(0.4, 0, 0.2, 1, 0) === 0)
    t.check("bezier ends at 1", Bezier.value(0.4, 0, 0.2, 1, 1) === 1)
    t.check("linear bezier is identity", near(Bezier.value(1 / 3, 1 / 3, 2 / 3, 2 / 3, 0.3), 0.3), Bezier.value(1 / 3, 1 / 3, 2 / 3, 2 / 3, 0.3))
    t.check("ease-in-out is symmetric at 0.5", near(Bezier.value(0.42, 0, 0.58, 1, 0.5), 0.5))
    let mono = true, prev = -1
    for (let i = 0; i <= 50; i++) { const v = Bezier.value(0.4, 0, 0.2, 1, i / 50); if (v < prev - 1e-9) mono = false; prev = v }
    t.check("fast-out-slow-in is monotone", mono)

    let a = Indicators.advance(0, 0)
    t.check("advance(0) start = -20deg", near(a.start, -20 / 360), a.start)
    t.check("advance(0) end = 0", near(a.end, 0), a.end)
    a = Indicators.advance(1, 0)
    t.check("advance(1) end = (1520+4*250)/360", near(a.end, 2520 / 360), a.end)
    t.check("advance(1) start = (1500+4*250)/360", near(a.start, 2500 / 360), a.start)
    t.check("advance complete closes the gap", near(Indicators.advance(1, 1).start, Indicators.advance(1, 1).end))

    let r = Indicators.retreat(0, 0)
    t.check("retreat(0) rotation 0", near(r.rotation, 0), r.rotation)
    t.check("retreat(0) end = 0.10", near(r.end, 0.10), r.end)
    r = Indicators.retreat(0.5, 0)
    t.check("retreat(0.5) end = 0.87", near(r.end, 0.87), r.end)
    t.check("retreat(0.5) rotation = 540 + 2*90", near(r.rotation, 720), r.rotation)

    let s = Indicators.linear(0)
    t.check("linear(0) has 2 segments", s.length === 2)
    t.check("linear(0) all at 0", s.every(x => x.start === 0 && x.end === 0), JSON.stringify(s))
    s = Indicators.linear(1)
    t.check("linear(1) all at 1", s.every(x => x.start === 1 && x.end === 1), JSON.stringify(s))

    const lin = Wavy.linearPoints({ width: 100, height: 10, lineWidth: 4, amplitudeMultiplier: 0.5, frequency: 6, startX: 0, fullLength: 100, waveProgress: 0, value: 1 })
    t.check("linear wave spans x 2..98", lin.length === 97 && lin[0].x === 2 && lin[96].x === 98, lin.length)
    t.check("linear wave stays within amplitude", lin.every(p => p.y >= 3 - 1e-9 && p.y <= 7 + 1e-9))
    t.check("half value draws half", Wavy.linearPoints({ width: 100, height: 10, lineWidth: 4, amplitudeMultiplier: 0.5, frequency: 6, startX: 0, fullLength: 100, waveProgress: 0, value: 0.5 }).length === 49)

    const arc = Wavy.arcPoints({ width: 100, height: 100, lineWidth: 4, amplitudeMultiplier: 0.5, frequency: 6, startX: 0, fullLength: 0, waveProgress: 0, value: 1, startAngle: 0, fullAngle: 360, radius: -1 })
    t.check("arc uses max(64, ceil(r*angle)) segments", arc.length === Math.max(64, Math.ceil(46 * 2 * Math.PI)) + 1, arc.length)
    t.check("arc stays within radius 46 +- 2", arc.every(p => { const d = Math.hypot(p.x - 50, p.y - 50); return d >= 44 - 1e-6 && d <= 48 + 1e-6 }))
    t.check("zero value arc draws nothing", Wavy.arcPoints({ width: 100, height: 100, lineWidth: 4, amplitudeMultiplier: 0.5, frequency: 6, startX: 0, fullLength: 0, waveProgress: 0, value: 0, startAngle: 0, fullAngle: 360, radius: -1 }).length === 0)

    // RGBA bytes: 3 opaque red-ish pixels (two quantise together), 1 blue, 1 transparent white.
    const px = [200, 10, 10, 255, 203, 12, 9, 255, 10, 10, 250, 255, 0, 0, 0, 255, 255, 255, 255, 0]
    const res = Analyse.analyse(px)
    t.check("dominant colour is the 0xF8-quantised majority", res.dominant[0] === 200 && res.dominant[1] === 8 && res.dominant[2] === 8, JSON.stringify(res.dominant))
    t.check("transparent pixels are skipped", res.count === 4, res.count)
    let r1 = ButtonRow.layout([{ iw: 50, ih: 20, fill: true, exp: 0 }, { iw: 40, ih: 30, fill: false, exp: 0 }, { iw: 50, ih: 20, fill: true, exp: 0 }], 300, 10)
    t.check("button row shares the free width among fill items", JSON.stringify(r1.items.map(i => [i.x, i.width, i.height])) === JSON.stringify([[0, 120, 30], [130, 40, 30], [180, 120, 30]]), JSON.stringify(r1.items))
    t.check("button row implicit size", r1.implicitWidth === 160 && r1.implicitHeight === 30, r1.implicitWidth + "x" + r1.implicitHeight)
    r1 = ButtonRow.layout([{ iw: 50, ih: 20, fill: true, exp: 0 }, { iw: 40, ih: 20, fill: false, exp: 10 }, { iw: 50, ih: 20, fill: true, exp: 0 }], 300, 10)
    t.check("a morphing middle button takes half from each neighbour", JSON.stringify(r1.items.map(i => [i.x, i.width])) === JSON.stringify([[0, 115], [125, 50], [185, 115]]), JSON.stringify(r1.items))
    const sp = Spark.points([0, 512, 1024], 100, 50, 3, 0, 1024)
    t.check("sparkline steps from the right edge", JSON.stringify(sp) === JSON.stringify([{ x: 50, y: 50 }, { x: 100, y: 25 }, { x: 150, y: 0 }]), JSON.stringify(sp))
    t.check("sparkline needs 2 values", Spark.points([5], 100, 50, 3, 0, 10).length === 0)
    t.check("empty image has 0 luminance", Analyse.analyse([0, 0, 0, 0]).luminance === 0)
  }
}
