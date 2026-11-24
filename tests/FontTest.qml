import QtQuick
import qs.Commons as Commons
import "../config"
import "../services"
import "../config/FontBuilder.js" as FontBuilder

QtObject {
  function run(t) {
    const body = FontBuilder.make(Tokens.font.body.medium).size(20).build()
    t.check("size() sets pointSize", body.pointSize === 20, body.pointSize)
    t.check("size() sets the opsz axis", body.variableAxes.opsz === 20, JSON.stringify(body.variableAxes))
    t.check("title.small is Medium", Tokens.font.title.small.weight === Font.Medium, Tokens.font.title.small.weight)
    t.check("icon.large is int(32/1.33) = 24pt", Tokens.font.icon.large.pointSize === 24, Tokens.font.icon.large.pointSize)
    t.check("icon.size(30) builds 30pt", Tokens.font.icon.size(30).build().pointSize === 30)
    t.check("builders chain weight", Tokens.font.body.builders.small.weight(Font.Bold).build().weight === Font.Bold)
    t.check("clock font is Rubik", Tokens.font.clock.build().family === "Rubik", Tokens.font.clock.build().family)
    t.check("mediaTabWidth = 1000", Tokens.sizes.dashboard.mediaTabWidth === 1000)
    t.check("rounding.extraLarge = 28", Tokens.rounding.extraLarge === 28)
    t.check("curve is a 6-point bezier", Tokens.anim.expressiveDefaultSpatial.bezierCurve.length === 6)
    t.check("emphasized curve has 12 points", Tokens.anim.emphasized.bezierCurve.length === 12)
    t.check("durations.expressiveSlowEffects = 300", Tokens.anim.durations.expressiveSlowEffects === 300)
    t.check("gif speed adjustment = 300", Config.general.mediaGifSpeedAdjustment === 300)
    t.check("m3primary follows the theme accent", Qt.colorEqual(Colours.palette.m3primary, Commons.Color.accent))
    t.check("m3surface follows the theme background", Qt.colorEqual(Colours.palette.m3surface, Commons.Color.background))
  }
}
