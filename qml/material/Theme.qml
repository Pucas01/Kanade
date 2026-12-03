import QtQuick
pragma Singleton

QtObject {

    id: theme

    property color artworkSeed: "transparent"
    readonly property bool useArtwork: activeKind === "artwork"
    property color accentSeed: app.accentColor ? app.accentColor : "transparent"
    readonly property bool useAccent: activeKind === "accent"
    readonly property bool useSource: useArtwork || useAccent
    readonly property color defaultSeed: "#b75f38"
    property string activeKind: "default"
    property var seedSteps: []
    property var schemeSteps: []
    property real seedProgress: 1
    readonly property int seedIndex: Math.min(seedSteps.length - 1, Math.max(0, Math.round(seedProgress * (seedSteps.length - 1))))
    readonly property color effectiveSeed: seedSteps.length ? pathColor(seedSteps, seedProgress) : defaultSeed
    readonly property bool desktopPalette: followDesktop && activeKind === "desktop"
    readonly property bool desktopStandard: desktopPalette && app.colorVariant === "tonalSpot" && app.colorContrast === 0
    readonly property real textContrast: app.colorContrast <= 0.5 ? 4.5 + 5 * app.colorContrast : 7 + 8 * (app.colorContrast - 0.5)
    readonly property string schemeKey: dark + "/" + app.colorVariant + "/" + app.colorContrast
    readonly property string modeKey: app.artworkAccent + "/" + app.accentColor + "/" + followDesktop
    property NumberAnimation seedMotion

    seedMotion: NumberAnimation {
        target: theme
        property: "seedProgress"
        from: 0
        to: 1
        duration: springEffectsMs
        easing.type: Easing.BezierSpline
        easing.bezierCurve: springEffects
    }

    property Connections desktopConnection

    desktopConnection: Connections {
        function onChanged() {
            theme.acceptMode();
        }

        target: desktopTheme
    }

    readonly property var roles: schemeSteps.length ? schemeSteps[Math.min(seedIndex, schemeSteps.length - 1)] : ({
    })
    readonly property int spaceSmall: 4
    readonly property int space: 8
    readonly property int spaceMedium: 12
    readonly property int spaceLarge: 16
    readonly property int spaceExtraLarge: 24
    readonly property int shapeNone: 0
    readonly property int shapeExtraSmall: 4
    readonly property int shapeSmall: 8
    readonly property int shapeMedium: 12
    readonly property int shapeLarge: 16
    readonly property int shapeLargeIncreased: 20
    readonly property int shapeExtraLarge: 28
    readonly property int shapeExtraLargeIncreased: 32
    readonly property int shapeExtraExtraLarge: 48
    readonly property var elevationKey: [[0, 0, 0], [1, 2, 0], [1, 2, 0], [1, 3, 0], [2, 3, 0], [4, 4, 0]]
    readonly property var elevationAmbient: [[0, 0, 0], [1, 3, 1], [2, 6, 2], [4, 8, 3], [6, 10, 4], [8, 12, 6]]
    readonly property real elevationKeyOpacity: 0.3
    readonly property real elevationAmbientOpacity: 0.15
    readonly property bool precisePointer: app.precisePointer
    readonly property int minimumTarget: precisePointer ? 0 : 48
    readonly property var buttonHeights: precisePointer ? ({
        "xsmall": 32,
        "small": 36,
        "medium": 56,
        "large": 96
    }) : ({
        "xsmall": 32,
        "small": 40,
        "medium": 56,
        "large": 96
    })
    readonly property var buttonSquare: ({
        "xsmall": shapeMedium,
        "small": shapeMedium,
        "medium": shapeLarge,
        "large": shapeExtraLarge
    })
    readonly property var buttonIcon: ({
        "xsmall": 20,
        "small": 20,
        "medium": 24,
        "large": 32
    })
    readonly property var iconButtonHeights: ({
        "xsmall": 32,
        "small": 40,
        "medium": 56,
        "large": 96
    })
    readonly property var iconButtonIcon: ({
        "xsmall": 20,
        "small": 24,
        "medium": 24,
        "large": 32
    })
    readonly property var buttonInset: ({
        "xsmall": 16,
        "small": 16,
        "medium": 24,
        "large": 48
    })
    readonly property var buttonGap: ({
        "xsmall": 8,
        "small": 8,
        "medium": 8,
        "large": 12
    })
    readonly property var iconButtonSpace: ({
        "xsmall": [4, 6, 10],
        "small": [4, 8, 14],
        "medium": [12, 16, 24],
        "large": [16, 32, 48]
    })
    readonly property var buttonPressed: ({
        "xsmall": shapeSmall,
        "small": shapeSmall,
        "medium": shapeMedium,
        "large": shapeLarge
    })
    readonly property var buttonOutline: ({
        "xsmall": 1,
        "small": 1,
        "medium": 1,
        "large": 2
    })
    readonly property var buttonLabel: ({
        "xsmall": labelLarge,
        "small": labelLarge,
        "medium": titleMedium,
        "large": headlineSmall
    })
    readonly property var buttonLabelRole: ({
        "xsmall": "labelLarge",
        "small": "labelLarge",
        "medium": "titleMedium",
        "large": "headlineSmall"
    })
    readonly property real opticalCentering: 0.11
    readonly property var sliderTrack: ({
        "xsmall": 16,
        "small": 24,
        "medium": 40,
        "large": 56,
        "xlarge": 96
    })
    readonly property var sliderHandleHeight: ({
        "xsmall": 44,
        "small": 44,
        "medium": 52,
        "large": 68,
        "xlarge": 108
    })
    readonly property int sliderHandle: 4
    readonly property int sliderHandlePressed: 2
    readonly property int sliderGap: 6
    readonly property int sliderStop: 4
    readonly property real disabledTrackOpacity: 0.12
    readonly property int listRest: shapeExtraSmall
    readonly property int listHovered: shapeMedium
    readonly property int listActive: shapeLarge
    readonly property int listSegmentedGap: 2
    readonly property var appBarHeight: ({
        "small": 64,
        "medium": 112,
        "large": 120
    })
    readonly property var appBarHeightSubtitled: ({
        "small": 64,
        "medium": 136,
        "large": 152
    })
    readonly property var appBarSubtitle: ({
        "small": labelMedium,
        "medium": labelLarge,
        "large": titleMedium
    })
    readonly property int sideSheetPadding: 24
    readonly property int sideSheetTopSpacing: 12
    readonly property int toolbarHeight: 64
    readonly property int toolbarInset: 16
    readonly property int toolbarSpacingMin: 4
    readonly property int checkboxSize: 18
    readonly property int checkboxCorner: 2
    readonly property int radioSize: 20
    readonly property int selectionStateLayer: 40
    readonly property int selectionTarget: 48
    readonly property int tabIndicatorPrimary: 3
    readonly property int tabIndicatorSecondary: 2
    readonly property int chipHeight: 32
    readonly property int chipIcon: 18
    readonly property int chipAvatar: 24
    readonly property int extendedFabHeight: 56
    readonly property int extendedFabInset: 16
    readonly property int extendedFabGap: 8
    readonly property bool expressiveMotion: app.motionScheme !== "standard"
    readonly property var springs: app.motionSprings(expressiveMotion)
    readonly property var springFastSpatial: springs.fastSpatial.curve
    readonly property var springSpatial: springs.defaultSpatial.curve
    readonly property var springSlowSpatial: springs.slowSpatial.curve
    readonly property var springFastEffects: springs.fastEffects.curve
    readonly property var springEffects: springs.defaultEffects.curve
    readonly property var springSlowEffects: springs.slowEffects.curve
    readonly property int springFastSpatialMs: app.motion ? springs.fastSpatial.ms : 0
    readonly property int springSpatialMs: app.motion ? springs.defaultSpatial.ms : 0
    readonly property int springSlowSpatialMs: app.motion ? springs.slowSpatial.ms : 0
    readonly property int springFastEffectsMs: app.motion ? springs.fastEffects.ms : 0
    readonly property int springEffectsMs: app.motion ? springs.defaultEffects.ms : 0
    readonly property int springSlowEffectsMs: app.motion ? springs.slowEffects.ms : 0
    readonly property var loadingMorphSpring: springs.loadingMorph.curve
    readonly property int loadingMorphSpringMs: app.motion ? springs.loadingMorph.ms : 0
    readonly property string fontFamily: "Google Sans Flex"
    readonly property int regularWidth: 100
    readonly property int displayLarge: 57
    readonly property int displayMedium: 45
    readonly property int displaySmall: 36
    readonly property int headlineLarge: 32
    readonly property int headlineMedium: 28
    readonly property int headlineSmall: 24
    readonly property int titleLarge: 22
    readonly property int titleMedium: 16
    readonly property int titleSmall: 14
    readonly property int bodySmall: 12
    readonly property int rowHeight: app.viewCompactDensity ? 56 : 72
    readonly property int rowArtwork: app.viewCompactDensity ? 40 : 56
    readonly property int gridCell: app.viewCompactDensity ? 148 : 180
    readonly property int bodyLarge: 16
    readonly property int bodyMedium: 14
    readonly property int labelLarge: 14
    readonly property int labelMedium: 12
    readonly property int labelSmall: 11
    readonly property var typeScale: ({
        "displayLarge": [57, 64, -0.2, 0, Font.Normal, Font.Medium],
        "displayMedium": [45, 52, 0, 0, Font.Normal, Font.Medium],
        "displaySmall": [36, 44, 0, 0, Font.Normal, Font.Medium],
        "headlineLarge": [32, 40, 0, 0, Font.Normal, Font.Medium],
        "headlineMedium": [28, 36, 0, 0, Font.Normal, Font.Medium],
        "headlineSmall": [24, 32, 0, 0, Font.Normal, Font.Medium],
        "titleLarge": [22, 28, 0, 0, Font.Normal, Font.Medium],
        "titleMedium": [16, 24, 0.2, 0.15, Font.Medium, Font.Bold],
        "titleSmall": [14, 20, 0.1, 0.1, Font.Medium, Font.Bold],
        "bodyLarge": [16, 24, 0.5, 0.15, Font.Normal, Font.Medium],
        "bodyMedium": [14, 20, 0.2, 0.25, Font.Normal, Font.Medium],
        "bodySmall": [12, 16, 0.4, 0.4, Font.Normal, Font.Medium],
        "labelLarge": [14, 20, 0.1, 0.1, Font.Medium, Font.Bold],
        "labelMedium": [12, 16, 0.5, 0.5, Font.Medium, Font.Bold],
        "labelSmall": [11, 16, 0.5, 0.5, Font.Medium, Font.Bold]
    })
    readonly property color focusRing: secondary
    readonly property color textSelection: Qt.rgba(primary.r, primary.g, primary.b, 0.4)
    readonly property int focusRingWidth: 3
    readonly property int focusRingOffset: 2
    readonly property int focusRingOutset: focusRingWidth + focusRingOffset
    readonly property real hoverOpacity: 0.08
    readonly property real focusOpacity: 0.1
    readonly property real pressedOpacity: 0.1
    readonly property real draggedOpacity: 0.16
    readonly property real disabledContainerOpacity: 0.1
    readonly property real disabledSurfaceOpacity: 0.12
    readonly property real disabledContentOpacity: 0.38
    readonly property bool followDesktop: app.theme === "system" && desktopTheme.available
    readonly property bool dark: followDesktop ? desktopTheme.dark : app.theme === "dark" || (app.theme === "system" && Application.styleHints.colorScheme === Qt.Dark)
    readonly property color background: desktopStandard ? desktopTheme.colors.background : role("background", dark ? "#181211" : "#fff8f6")
    readonly property color surface: desktopStandard ? desktopTheme.colors.background : role("surface", dark ? "#181211" : "#fff8f6")
    readonly property color surfaceLow: desktopStandard ? desktopTheme.colors.surface : role("surfaceContainerLow", dark ? "#201a18" : "#fff1ec")
    readonly property color container: desktopStandard ? desktopTheme.colors.container : role("surfaceContainer", dark ? "#2b2320" : "#f6e5de")
    readonly property color high: desktopStandard ? desktopTheme.colors.high : role("surfaceContainerHigh", dark ? "#382c28" : "#efddd5")
    readonly property color highest: role("surfaceContainerHighest", dark ? "#433733" : "#e9d8d0")
    readonly property color text: desktopStandard ? desktopTheme.colors.text : role("onSurface", dark ? "#f5ded5" : "#281912")
    readonly property color muted: desktopStandard ? desktopTheme.colors.muted : role("onSurfaceVariant", dark ? "#d5bfb5" : "#705c53")
    readonly property color outline: desktopStandard ? desktopTheme.colors.outline : role("outline", blend(outlineVariant, muted, 0.5))
    readonly property color outlineVariant: desktopStandard ? desktopTheme.colors.outlineVariant : role("outlineVariant", dark ? "#57443b" : "#dcc5b9")
    readonly property color primary: desktopStandard ? desktopTheme.colors.primary : role("primary", dark ? "#ffb596" : "#964829")
    readonly property color primaryText: desktopStandard ? desktopTheme.colors.primaryText : role("onPrimary", dark ? "#572008" : "#ffffff")
    readonly property color primaryContainer: desktopStandard ? desktopTheme.colors.primaryContainer : role("primaryContainer", dark ? "#75351b" : "#ffdbcb")
    readonly property color containerText: desktopStandard ? desktopTheme.colors.containerText : role("onPrimaryContainer", dark ? "#ffdbcb" : "#743419")
    readonly property color secondaryContainer: role("secondaryContainer", dark ? "#54432a" : "#f5e0bb")
    readonly property color tertiary: role("tertiary", dark ? "#b8ceb0" : "#3b5236")
    readonly property color tertiaryText: role("onTertiary", dark ? "#243420" : "#ffffff")
    readonly property color tertiaryContainer: role("tertiaryContainer", dark ? "#3b5236" : "#d4eacb")
    readonly property color tertiaryContainerText: role("onTertiaryContainer", dark ? "#d4eacb" : "#233a1f")
    readonly property color secondaryContainerText: role("onSecondaryContainer", dark ? "#f5e0bb" : "#221a04")
    readonly property color secondary: desktopStandard ? desktopTheme.colors.secondary : role("secondary", dark ? "#d8c4a0" : "#6c5b3b")
    readonly property color secondaryText: role("onSecondary", dark ? "#3b2f15" : "#ffffff")
    readonly property color inverseSurface: role("inverseSurface", dark ? "#f5ded5" : "#3c2c25")
    readonly property color inverseSurfaceText: role("inverseOnSurface", dark ? "#392e2a" : "#ffede6")
    readonly property color inversePrimary: role("inversePrimary", dark ? "#964829" : "#ffb596")
    readonly property color error: role("error", dark ? "#ffb4ab" : "#ba1a1a")
    readonly property color errorText: role("onError", dark ? "#690005" : "#ffffff")
    readonly property color scrim: role("scrim", "#000000")
    readonly property real scrimOpacity: 0.32
    readonly property color errorContainer: role("errorContainer", dark ? "#93000a" : "#ffdad6")
    readonly property color errorContainerText: role("onErrorContainer", dark ? "#ffdad6" : "#410002")
    readonly property color primaryFixed: role("primaryFixed", "#ffdbcb")
    readonly property color primaryFixedText: role("onPrimaryFixed", "#360f00")
    readonly property color primaryFixedVariantText: role("onPrimaryFixedVariant", "#743419")
    readonly property int fast: springFastEffectsMs
    readonly property int normal: springEffectsMs
    readonly property int slow: springSlowEffectsMs
    readonly property int enterDuration: springFastEffectsMs
    readonly property int exitDuration: springFastEffectsMs
    readonly property var enterCurve: springFastEffects
    readonly property var exitCurve: springFastEffects
    readonly property var fastSpatialCurve: springFastSpatial
    readonly property var effectsCurve: springEffects
    readonly property var fastEffectsCurve: springFastEffects
    readonly property var curve: springSpatial

    function clear(c) {
        return Qt.rgba(c.r, c.g, c.b, 0);
    }

    function validSeed(c) {
        return c.a >= 0.999 && isFinite(c.r) && isFinite(c.g) && isFinite(c.b);
    }

    function oklch(c) {
        function linear(v) {
            return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        }

        const r = linear(c.r), g = linear(c.g), b = linear(c.b);
        const l = Math.cbrt(0.412221 * r + 0.536333 * g + 0.051446 * b);
        const m = Math.cbrt(0.211903 * r + 0.6807 * g + 0.107397 * b);
        const s = Math.cbrt(0.0883025 * r + 0.281719 * g + 0.629979 * b);
        const a = 1.978 * l - 2.42859 * m + 0.450594 * s;
        const bb = 0.025904 * l + 0.782772 * m - 0.808676 * s;
        return [0.210454 * l + 0.793618 * m - 0.00407205 * s, Math.hypot(a, bb), Math.atan2(bb, a)];
    }

    function fromOklch(l, c, h) {
        function rgb(v) {
            v = Math.max(0, Math.min(1, v));
            return v <= 0.0031308 ? 12.92 * v : 1.055 * Math.pow(v, 1 / 2.4) - 0.055;
        }

        const a = c * Math.cos(h), b = c * Math.sin(h);
        const ll = Math.pow(l + 0.396338 * a + 0.215804 * b, 3);
        const mm = Math.pow(l - 0.105561 * a - 0.0638542 * b, 3);
        const ss = Math.pow(l - 0.0894842 * a - 1.29149 * b, 3);
        return Qt.rgba(rgb(4.07674 * ll - 3.30771 * mm + 0.23097 * ss), rgb(-1.26844 * ll + 2.60976 * mm - 0.341319 * ss), rgb(-0.00419609 * ll - 0.703419 * mm + 1.70761 * ss), 1);
    }

    function perceptualColor(from, to, t) {
        if (t <= 0)
            return from;

        if (t >= 1)
            return to;

        const a = oklch(from), b = oklch(to);
        if (a[1] < 0.01)
            a[2] = b[2];

        if (b[1] < 0.01)
            b[2] = a[2];

        let arc = b[2] - a[2];
        while (arc > Math.PI)arc -= 2 * Math.PI
        while (arc < -Math.PI)arc += 2 * Math.PI
        return fromOklch(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + arc * t);
    }

    function pathColor(path, progress) {
        if (path.length === 1)
            return path[0];

        const position = Math.max(0, Math.min(path.length - 1, progress * (path.length - 1)));
        const first = Math.floor(position), last = Math.min(path.length - 1, first + 1);
        return perceptualColor(path[first], path[last], position - first);
    }

    function perceptualSteps(from, to) {
        const out = [];
        const segments = app.colorVariant === "content" ? 2 : 12;
        for (let i = 0; i <= segments; ++i) out.push(perceptualColor(from, to, i / segments))
        return out;
    }

    function standardDefaultRoles(generated) {
        function asColor(hex) {
            return Qt.rgba(parseInt(hex.slice(1, 3), 16) / 255, parseInt(hex.slice(3, 5), 16) / 255, parseInt(hex.slice(5, 7), 16) / 255, 1);
        }

        const old = dark ? ({
            "background": "#181211",
            "surface": "#181211",
            "surfaceContainerLow": "#201a18",
            "surfaceContainer": "#2b2320",
            "surfaceContainerHigh": "#382c28",
            "surfaceContainerHighest": "#433733",
            "onSurface": "#f5ded5",
            "onSurfaceVariant": "#d5bfb5",
            "outlineVariant": "#57443b",
            "primary": "#ffb596",
            "onPrimary": "#572008",
            "primaryContainer": "#75351b",
            "onPrimaryContainer": "#ffdbcb",
            "secondary": "#d8c4a0",
            "onSecondary": "#3b2f15",
            "secondaryContainer": "#54432a",
            "onSecondaryContainer": "#f5e0bb",
            "tertiary": "#b8ceb0",
            "onTertiary": "#243420",
            "tertiaryContainer": "#3b5236",
            "onTertiaryContainer": "#d4eacb",
            "inverseSurface": "#f5ded5",
            "inverseOnSurface": "#392e2a",
            "inversePrimary": "#964829",
            "error": "#ffb4ab",
            "onError": "#690005",
            "errorContainer": "#93000a",
            "onErrorContainer": "#ffdad6",
            "primaryFixed": "#ffdbcb",
            "onPrimaryFixed": "#360f00",
            "onPrimaryFixedVariant": "#743419"
        }) : ({
            "background": "#fff8f6",
            "surface": "#fff8f6",
            "surfaceContainerLow": "#fff1ec",
            "surfaceContainer": "#f6e5de",
            "surfaceContainerHigh": "#efddd5",
            "surfaceContainerHighest": "#e9d8d0",
            "onSurface": "#281912",
            "onSurfaceVariant": "#705c53",
            "outlineVariant": "#dcc5b9",
            "primary": "#964829",
            "onPrimary": "#ffffff",
            "primaryContainer": "#ffdbcb",
            "onPrimaryContainer": "#743419",
            "secondary": "#6c5b3b",
            "onSecondary": "#ffffff",
            "secondaryContainer": "#f5e0bb",
            "onSecondaryContainer": "#221a04",
            "tertiary": "#3b5236",
            "onTertiary": "#ffffff",
            "tertiaryContainer": "#d4eacb",
            "onTertiaryContainer": "#233a1f",
            "inverseSurface": "#3c2c25",
            "inverseOnSurface": "#ffede6",
            "inversePrimary": "#ffb596",
            "error": "#ba1a1a",
            "onError": "#ffffff",
            "errorContainer": "#ffdad6",
            "onErrorContainer": "#410002",
            "primaryFixed": "#ffdbcb",
            "onPrimaryFixed": "#360f00",
            "onPrimaryFixedVariant": "#743419"
        });
        for (const name in old) old[name] = asColor(old[name])
        old.outline = generated.outline;
        return Object.assign({
        }, generated, old);
    }

    function refreshSchemes() {
        if (!seedSteps.length)
            return ;

        const maps = [];
        for (let i = 0; i < seedSteps.length; ++i) {
            let map = app.colorScheme(seedSteps[i], dark);
            if (i === seedSteps.length - 1 && activeKind === "default" && app.colorVariant === "tonalSpot" && app.colorContrast === 0)
                map = standardDefaultRoles(map);

            maps.push(map);
        }
        schemeSteps = maps;
    }

    function acceptSeed(seed, kind) {
        if (!validSeed(seed))
            return ;

        if (seedSteps.length && seed.toString() === seedSteps[seedSteps.length - 1].toString() && activeKind === kind)
            return ;

        const from = seedSteps.length ? effectiveSeed : seed;
        seedMotion.stop();
        activeKind = kind;
        seedSteps = app.motion && seedSteps.length ? perceptualSteps(from, seed) : [seed];
        seedProgress = app.motion && seedSteps.length > 1 ? 0 : 1;
        refreshSchemes();
        if (app.motion && seedSteps.length > 1)
            seedMotion.start();

    }

    function acceptMode() {
        if (app.artworkAccent && validSeed(artworkSeed))
            acceptSeed(artworkSeed, "artwork");
        else if (validSeed(accentSeed))
            acceptSeed(accentSeed, "accent");
        else if (followDesktop)
            acceptSeed(desktopTheme.colors.primary, "desktop");
        else
            acceptSeed(defaultSeed, "default");
    }

    function role(name, fallback) {
        if (!schemeSteps.length)
            return fallback;

        if (schemeSteps.length === 1)
            return schemeSteps[0][name] === undefined ? fallback : schemeSteps[0][name];

        const position = Math.max(0, Math.min(schemeSteps.length - 1, seedProgress * (schemeSteps.length - 1)));
        const first = Math.floor(position), last = Math.min(schemeSteps.length - 1, first + 1);
        const a = schemeSteps[first][name], b = schemeSteps[last][name];
        if (a === undefined || b === undefined)
            return fallback;

        return perceptualColor(a, b, position - first);
    }

    function blend(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    function luminance(c) {
        function linear(v) {
            return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        }

        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b);
    }

    function contrast(a, b) {
        let x = luminance(a), y = luminance(b);
        return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05);
    }

    function readable(seed, surfaces) {
        const end = dark ? Qt.rgba(1, 1, 1, 1) : Qt.rgba(0, 0, 0, 1);
        for (let i = 0; i <= 100; ++i) {
            const color = blend(seed, end, i / 100);
            if (surfaces.every((s) => {
                return contrast(color, s) >= 4.5;
            }))
                return color;

        }
        return end;
    }

    function shapeFull(size) {
        return size / 2;
    }

    function shapeInside(outer, padding) {
        return Math.max(0, outer - padding);
    }

    function opticalShift(startRadius, endRadius) {
        return opticalCentering * (startRadius - endRadius);
    }

    function sliderQuiet(amount) {
        return Qt.rgba(text.r, text.g, text.b, amount);
    }

    function weightFor(emphasized, label, size, named) {
        const role = typeScale[typeRole(size, label, named)];
        return emphasized ? role[5] : role[4];
    }

    function typeRole(size, label, named) {
        if (named && typeScale[named])
            return named;

        if (label)
            return size <= 11 ? "labelSmall" : size <= 12 ? "labelMedium" : "labelLarge";

        if (size >= 51)
            return "displayLarge";

        if (size >= 40)
            return "displayMedium";

        if (size >= 34)
            return "displaySmall";

        if (size >= 30)
            return "headlineLarge";

        if (size >= 26)
            return "headlineMedium";

        if (size >= 23)
            return "headlineSmall";

        if (size >= 20)
            return "titleLarge";

        if (size >= 15)
            return "bodyLarge";

        if (size >= 13)
            return "bodyMedium";

        return "bodySmall";
    }

    function lineFor(size, label, named) {
        const role = typeScale[typeRole(size, label, named)];
        return Math.round(size * (role[1] / role[0]));
    }

    function trackingFor(size, label, named, emphasized) {
        return typeScale[typeRole(size, label, named)][emphasized ? 3 : 2];
    }

    function scrimColor(amount) {
        return Qt.rgba(scrim.r, scrim.g, scrim.b, amount === undefined ? scrimOpacity : amount);
    }

    onArtworkSeedChanged: {
        if (app.artworkAccent) {
            acceptMode();
        }
    }
    onAccentSeedChanged: acceptMode()
    onModeKeyChanged: acceptMode()
    onSchemeKeyChanged: refreshSchemes()
    Component.onCompleted: acceptMode()
}
