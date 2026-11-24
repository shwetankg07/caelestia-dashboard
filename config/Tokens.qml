pragma Singleton

import QtQuick
import "FontBuilder.js" as FontBuilder

// Caelestia's design tokens with their default values, from
// plugin/src/Caelestia/Config/tokens.hpp and appearanceconfig.hpp (scales all 1).
QtObject {
  id: root

  readonly property FontLoader sansLoader: FontLoader {
    source: Qt.resolvedUrl("../assets/google-sans-flex/GoogleSansFlex.ttf")
  }
  readonly property string sans: sansLoader.status === FontLoader.Ready ? sansLoader.name : "Google Sans Flex"

  readonly property QtObject rounding: QtObject {
    readonly property real scale: 1
    readonly property int extraSmall: 4
    readonly property int small: 8
    readonly property int medium: 12
    readonly property int large: 16
    readonly property int largeIncreased: 20
    readonly property int extraLarge: 28
    readonly property int extraLargeIncreased: 32
    readonly property int extraExtraLarge: 48
    readonly property int full: 2147483647
  }

  readonly property QtObject spacing: QtObject {
    readonly property int extraSmall: 4
    readonly property int small: 8
    readonly property int medium: 12
    readonly property int large: 16
    readonly property int largeIncreased: 20
    readonly property int extraLarge: 28
    readonly property int extraLargeIncreased: 32
    readonly property int extraExtraLarge: 48
  }

  readonly property QtObject padding: QtObject {
    readonly property int extraSmall: 4
    readonly property int small: 8
    readonly property int medium: 12
    readonly property int large: 16
    readonly property int largeIncreased: 20
    readonly property int extraLarge: 28
    readonly property int extraLargeIncreased: 32
    readonly property int extraExtraLarge: 48
  }

  readonly property QtObject anim: QtObject {
    function curve(points) { return { type: Easing.BezierSpline, bezierCurve: points } }

    readonly property var emphasized: curve([0.05, 0, 2 / 15, 0.06, 1 / 6, 0.4, 5 / 24, 0.82, 0.25, 1, 1, 1])
    readonly property var emphasizedAccel: curve([0.3, 0, 0.8, 0.15, 1, 1])
    readonly property var emphasizedDecel: curve([0.05, 0.7, 0.1, 1, 1, 1])
    readonly property var standard: curve([0.2, 0, 0, 1, 1, 1])
    readonly property var standardAccel: curve([0.3, 0, 1, 1, 1, 1])
    readonly property var standardDecel: curve([0, 0, 0, 1, 1, 1])
    readonly property var expressiveFastSpatial: curve([0.42, 1.67, 0.21, 0.9, 1, 1])
    readonly property var expressiveDefaultSpatial: curve([0.38, 1.21, 0.22, 1, 1, 1])
    readonly property var expressiveSlowSpatial: curve([0.39, 1.29, 0.35, 0.98, 1, 1])
    readonly property var expressiveFastEffects: curve([0.31, 0.94, 0.34, 1, 1, 1])
    readonly property var expressiveDefaultEffects: curve([0.34, 0.8, 0.34, 1, 1, 1])
    readonly property var expressiveSlowEffects: curve([0.34, 0.88, 0.34, 1, 1, 1])

    readonly property QtObject durations: QtObject {
      readonly property real scale: 1
      readonly property int small: 200
      readonly property int normal: 400
      readonly property int large: 600
      readonly property int extraLarge: 1000
      readonly property int expressiveFastSpatial: 350
      readonly property int expressiveDefaultSpatial: 500
      readonly property int expressiveSlowSpatial: 650
      readonly property int expressiveFastEffects: 150
      readonly property int expressiveDefaultEffects: 200
      readonly property int expressiveSlowEffects: 300
    }
  }

  // One Caelestia font style: three sizes as fonts, plus a builder for each.
  component FontStyle: QtObject {
    required property string family
    required property var sizes   // [[size, weight], ...] for large, medium, small
    property var axes: ({ ROND: 25 })

    readonly property font large: FontBuilder.styleFont(family, sizes[0][0], sizes[0][1], axes)
    readonly property font medium: FontBuilder.styleFont(family, sizes[1][0], sizes[1][1], axes)
    readonly property font small: FontBuilder.styleFont(family, sizes[2][0], sizes[2][1], axes)
    readonly property var builders: ({
      large: FontBuilder.make(large),
      medium: FontBuilder.make(medium),
      small: FontBuilder.make(small)
    })
  }

  readonly property QtObject font: QtObject {
    readonly property FontStyle headline: FontStyle {
      family: root.sans
      sizes: [[32, Font.Medium], [28, Font.Medium], [24, Font.Medium]]
    }
    readonly property FontStyle title: FontStyle {
      family: root.sans
      sizes: [[22, Font.Medium], [16, Font.Medium], [14, Font.Medium]]
    }
    readonly property FontStyle body: FontStyle {
      family: root.sans
      sizes: [[16, Font.Normal], [14, Font.Normal], [12, Font.Normal]]
    }
    readonly property FontStyle label: FontStyle {
      family: root.sans
      sizes: [[14, Font.Medium], [12, Font.Medium], [11, Font.Normal]]
    }
    // Icon sizes are Material's dp sizes divided by 1.33, truncated, as in Caelestia.
    readonly property FontStyle icon: FontStyle {
      family: "Material Symbols Rounded"
      sizes: [[24, Font.Normal], [18, Font.Normal], [15, Font.Normal]]
      readonly property font extraLarge: FontBuilder.styleFont(family, 36, Font.Normal, axes)

      function size(pointSize) { return FontBuilder.make(small).size(pointSize) }
      Component.onCompleted: builders.extraLarge = FontBuilder.make(extraLarge)
    }
    readonly property var clock: FontBuilder.make(Qt.font({ family: "Rubik" }))
  }

  readonly property QtObject sizes: QtObject {
    readonly property QtObject dashboard: QtObject {
      readonly property int tabIndicatorHeight: 3
      readonly property int tabIndicatorSpacing: 5
      readonly property int userWidth: 340
      readonly property int logoSize: 30
      readonly property int uptimeSize: 30
      readonly property int dateTimeWidth: 110
      readonly property int mediaWidth: 200
      readonly property int mediaProgressSweep: 180
      readonly property int mediaProgressThickness: 6
      readonly property int resourceProgressThickness: 6
      readonly property int weatherWidth: 275
      readonly property int mediaCoverArtSize: 200
      readonly property int mediaTabWidth: 1000
      readonly property int mediaTabHeight: 320
      readonly property int mediaSectionWidth: 300
      readonly property int perfHeroCardWidth: 400
      readonly property int perfUsageShapeSize: 100
      readonly property int perfStorageTextWidth: 160
      readonly property int perfNetworkCardWidth: 390
      readonly property int perfNetworkCardHeight: 220
      readonly property int perfBattWidth: 150
      readonly property int perfBattWidthSingle: 400
      readonly property int perfBattHeight: 160
      readonly property int perfPlaceholderWidth: 700
    }
  }
}
