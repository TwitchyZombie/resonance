import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import "ChristmasFarm.js" as ChristmasFarm
import "ChristmasMorning.js" as ChristmasMorning
import "SharkAttack.js" as SharkAttack

ApplicationWindow {
    id: win
    width: 1100
    height: 720
    minimumWidth: 680
    minimumHeight: 450
    visible: true
    title: "Resonance"
    color: theme.background
    Material.theme: theme.light ? Material.Light : Material.Dark
    Material.accent: theme.accent
    Material.background: theme.background
    Material.foreground: theme.foreground

    property int mode: 0
    property int paletteIndex: 0
    property bool weatherWindowOverlay: false
    property bool moonPulse: false
    readonly property var paletteNames: [qsTr("Aurora"), qsTr("Ember"), qsTr("Ultraviolet")]
    function cyclePalette() { paletteIndex = (paletteIndex + 1) % paletteNames.length }
    readonly property bool full: visibility === Window.FullScreen
    readonly property bool windowScene: mode >= 6 && mode <= 13
    readonly property bool christmasScene: mode === 12 || mode === 13
    readonly property var modes: [qsTr("Spectrum"), qsTr("Waveform"), qsTr("Orbit"),
        qsTr("Ninja Run"), qsTr("Bongo Gorilla"), qsTr("Rex Footprint"), qsTr("Storm Clouds"), qsTr("Rainbow Rain"), qsTr("Midnight Lighthouse"), qsTr("Aftershock"), qsTr("Harvest Night"), qsTr("Firefly Hollow"), qsTr("Christmas Eve"), qsTr("Christmas Morning"), qsTr("Shark Attack")]
    function advance(step) { mode = (mode + step + modes.length) % modes.length }
    function toggleFull() { if (full) showNormal(); else showFullScreen() }

    Shortcut { sequence: "Left"; onActivated: win.advance(-1) }
    Shortcut { sequence: "Right"; onActivated: win.advance(1) }
    Shortcut { sequence: "P"; onActivated: win.cyclePalette() }
    Shortcut { sequence: "F"; onActivated: win.toggleFull() }
    Shortcut { sequence: "Escape"; enabled: win.full; onActivated: win.showNormal() }
    Shortcut { sequence: "1"; onActivated: win.mode = 0 }
    Shortcut { sequence: "2"; onActivated: win.mode = 1 }
    Shortcut { sequence: "3"; onActivated: win.mode = 2 }
    Shortcut { sequence: "N"; onActivated: win.mode = 3 }
    Shortcut { sequence: "B"; onActivated: win.mode = 4 }
    Shortcut { sequence: "R"; onActivated: win.mode = 5 }
    Shortcut { sequence: "C"; onActivated: win.mode = 6 }
    Shortcut { sequence: "W"; onActivated: win.mode = 7 }
    Shortcut { sequence: "L"; onActivated: win.mode = 8 }
    Shortcut { sequence: "X"; onActivated: win.mode = 9 }
    Shortcut { sequence: "H"; onActivated: win.mode = 10 }
    Shortcut { sequence: "G"; onActivated: win.mode = 11 }
    Shortcut { sequence: "J"; onActivated: win.mode = 12 }
    Shortcut { sequence: "M"; onActivated: win.mode = 13 }
    Shortcut { sequence: "S"; onActivated: win.mode = 14 }

    Item {
        anchors.fill: parent
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: win.full ? 0 : 22
            spacing: 12

            RowLayout {
                visible: !win.full
                Layout.fillWidth: true
                spacing: 12
                Image {
                    source: "qrc:/resonance.svg"
                    sourceSize.width: 44
                    sourceSize.height: 44
                    Layout.preferredWidth: 44
                    Layout.preferredHeight: 44
                }
                ColumnLayout {
                    spacing: 2
                    Label { text: "Resonance"; font.pixelSize: 28; font.weight: Font.DemiBold }
                    RowLayout {
                        spacing: 6
                        Rectangle {
                            Layout.preferredWidth: 6
                            Layout.preferredHeight: 6
                            radius: 3
                            color: theme.accent
                            opacity: 0.35 + 0.65 * Math.min(1, backend.level * 4)
                        }
                        Label {
                            text: backend.demo ? qsTr("Demo signal") : qsTr("System audio")
                            opacity: 0.72
                            font.pixelSize: 12
                        }
                    }
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: backend.demo ? qsTr("Use system audio") : qsTr("Demo")
                    onClicked: backend.demo = !backend.demo
                }
                Button {
                    text: win.paletteNames[win.paletteIndex]
                    Accessible.name: qsTr("Change color palette")
                    onClicked: win.cyclePalette()
                }
                Button { text: qsTr("Fullscreen"); onClicked: win.toggleFull() }
            }

            Rectangle {
                id: stage
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: win.full ? 0 : theme.radius
                color: "#090b16"
                border.color: "#30354a"
                border.width: win.full ? 0 : 1

                Canvas {
                    id: visual
                    objectName: "visual"
                    anchors.fill: parent
                    anchors.margins: win.full ? 0 : 1
                    property real phase: 0
                    property real bassAverage: 0
                    property real sprintProgress: 1
                    property var footprintRipples: []
                    readonly property url footprintPhoto: "qrc:/rex-footprint.jpg"
                    property bool footprintPhotoReady: false
                    readonly property url blastPlumeImage: "qrc:/aftershock-plume.png"
                    property bool blastPlumeReady: false
                    readonly property url sharkImage: "qrc:/great-white.png"
                    property bool sharkImageReady: false
                    property real rainBass: 0
                    property double lastRainPulse: 0
                    property double rainFrameTime: 0
                    property real rainTravel: 0
                    property real rainBeatRate: 0
                    property real stormBass: 0
                    property double stormFlashTime: 0
                    property real stormFlashStrength: 0
                    property real stormFlashX: 0.5
                    property var stormBolt: []
                    property double nightSceneStart: 0
                    property double blastStart: 0
                    property real blastBass: 0
                    property real harvestBass: 0
                    property double harvestFlightTime: 0
                    property double harvestReturnTime: 0
                    property double harvestStarBeatTime: 0
                    readonly property var harvestStars: makeHarvestStars()
                    property real frogBass: 0
                    property double frogCroakTime: 0
                    property int croakingFrog: -1
                    property real sceneBass: 0
                    property double sceneBeatTime: 0
                    property double lastSystemAudioFrame: 0
                    property double elfPeekStart: 0
                    readonly property var frogPads: [[0.18, 0.921, 0.030], [0.32, 0.886, 0.024],
                                                    [0.44, 0.938, 0.034]]
                    readonly property int blastDescentMs: 520
                    property real blastExposure: 0

                    SequentialAnimation {
                        id: blastWhiteout
                        PauseAnimation { duration: visual.blastDescentMs }
                        PropertyAction { target: visual; property: "blastExposure"; value: 1 }
                        PauseAnimation { duration: 150 }
                        NumberAnimation {
                            target: visual
                            property: "blastExposure"
                            from: 1
                            to: 0
                            duration: 330
                            easing.type: Easing.OutQuad
                        }
                    }
                    readonly property var palettes: [
                        [Qt.rgba(0.17, 0.98, 0.76, 1), Qt.rgba(0.34, 0.49, 1, 1), Qt.rgba(0.83, 0.44, 1, 1)],
                        [Qt.rgba(1, 0.33, 0.42, 1), Qt.rgba(1, 0.61, 0.27, 1), Qt.rgba(1, 0.88, 0.55, 1)],
                        [Qt.rgba(0.39, 0.31, 1, 1), Qt.rgba(0.86, 0.28, 1, 1), Qt.rgba(0.55, 0.82, 1, 1)]
                    ]
                    readonly property var colors: palettes[win.paletteIndex]
                    onAvailableChanged: {
                        if (available) {
                            loadImage(footprintPhoto)
                            loadImage(blastPlumeImage)
                            loadImage(sharkImage)
                        }
                    }
                    onImageLoaded: {
                        footprintPhotoReady = isImageLoaded(footprintPhoto)
                        blastPlumeReady = isImageLoaded(blastPlumeImage)
                        sharkImageReady = isImageLoaded(sharkImage)
                        requestPaint()
                    }
                    onColorsChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()

                    Timer {
                        interval: 33
                        running: win.christmasScene || win.mode === 6 || win.mode === 14
                        repeat: true
                        onTriggered: visual.requestPaint()
                    }

                    Connections {
                        target: backend
                        function onFrameChanged() {
                            const spectrum = backend.spectrum
                            if (win.mode === 13 && !backend.demo && backend.state === 1)
                                visual.lastSystemAudioFrame = Date.now()
                            if (win.mode === 3)
                                visual.advanceNinja(spectrum, backend.level)
                            if (win.mode === 5 || (win.mode >= 7 && win.mode <= 10))
                                visual.advanceRainBeat(spectrum, backend.level)
                            if (win.mode === 6)
                                visual.advanceStorm(spectrum, backend.level)
                            if (win.mode === 9)
                                visual.advanceBlast(spectrum, backend.level)
                            if (win.mode === 10)
                                visual.advanceHarvest(spectrum, backend.level)
                            if (win.mode === 11)
                                visual.advanceFrogs(spectrum, backend.level)
                            if (win.christmasScene || win.mode === 14)
                                visual.advanceSceneBeat(spectrum, backend.level)
                            visual.phase += 0.016 + backend.level * 0.12
                            if (!win.christmasScene && win.mode !== 6 && win.mode !== 14)
                                visual.requestPaint()
                        }
                    }
                    Connections {
                        target: win
                        function onWeatherWindowOverlayChanged() {
                            if (win.mode === 12 && win.weatherWindowOverlay)
                                visual.elfPeekStart = Date.now()
                            visual.requestPaint()
                        }
                        function onMoonPulseChanged() { visual.requestPaint() }
                        function onModeChanged() {
                            visual.footprintRipples = []
                            visual.rainBass = 0
                            visual.lastRainPulse = 0
                            visual.rainFrameTime = 0
                            visual.rainTravel = 0
                            visual.rainBeatRate = 0
                            visual.stormBass = 0
                            visual.stormFlashTime = 0
                            visual.stormBolt = []
                            blastWhiteout.stop()
                            visual.blastExposure = 0
                            visual.blastStart = 0
                            visual.blastBass = 0
                            visual.harvestBass = 0
                            visual.harvestFlightTime = 0
                            visual.harvestReturnTime = 0
                            visual.harvestStarBeatTime = 0
                            visual.frogBass = 0
                            visual.frogCroakTime = 0
                            visual.croakingFrog = -1
                            visual.sceneBass = 0
                            visual.sceneBeatTime = 0
                            if (win.mode === 12 && win.weatherWindowOverlay)
                                visual.elfPeekStart = Date.now()
                            if (win.mode === 6 || win.mode === 8 || win.mode === 10 || win.mode === 14 || win.christmasScene)
                                visual.nightSceneStart = Date.now()
                            visual.requestPaint()
                        }
                    }

                    function ink(index, opacity) {
                        const point = 1 + Math.sin(index * 0.048 - 1.35)
                        const segment = point < 1 ? 0 : 1
                        const mix = point - segment
                        const from = colors[segment], to = colors[segment + 1]
                        return Qt.rgba(from.r + (to.r - from.r) * mix,
                                       from.g + (to.g - from.g) * mix,
                                       from.b + (to.b - from.b) * mix, opacity)
                    }
                    function glowStroke(ctx, index, width, opacity) {
                        ctx.strokeStyle = ink(index, opacity * 0.13)
                        ctx.lineWidth = width + 8
                        ctx.stroke()
                        ctx.strokeStyle = ink(index, opacity)
                        ctx.lineWidth = width
                        ctx.stroke()
                    }
                    function vertex(ctx, index, x, y) {
                        if (index === 0) ctx.moveTo(x, y)
                        else ctx.lineTo(x, y)
                    }

                    function advanceNinja(spectrum, level) {
                        let bass = 0
                        for (let i = 0; i < 14; i++)
                            bass = Math.max(bass, spectrum[i])
                        bass *= level
                        sprintProgress = Math.min(1, sprintProgress + 0.065)
                        if (sprintProgress >= 1 && bass > Math.max(0.11, bassAverage + 0.075))
                            sprintProgress = 0
                        bassAverage += (bass - bassAverage) * 0.1
                    }

                    function strokeLimb(ctx, sx, sy, jointX, jointY, ex, ey, width, color) {
                        ctx.beginPath()
                        ctx.moveTo(sx, sy)
                        ctx.lineTo(jointX, jointY)
                        ctx.lineTo(ex, ey)
                        ctx.lineWidth = width + 0.021
                        ctx.strokeStyle = "#080c19"
                        ctx.stroke()
                        ctx.lineWidth = width
                        ctx.strokeStyle = color
                        ctx.stroke()
                    }

                    function paintNinja(ctx, w, h, spectrum, level) {
                        const horizon = h * 0.80
                        const boost = Math.sin(sprintProgress * Math.PI)
                        const cameraLead = Math.sin(phase * 0.68) * 0.25
                                         + Math.sin(phase * 1.36) * 0.035
                        const travel = phase + cameraLead * 1.8
                        const sky = ctx.createLinearGradient(0, 0, 0, horizon)
                        sky.addColorStop(0, "#080b1e")
                        sky.addColorStop(1, "#30304c")
                        ctx.fillStyle = sky
                        ctx.fillRect(0, 0, w, h)

                        const moonX = w * 0.73, moonY = h * 0.27
                        const moon = Math.min(w, h) * 0.145
                        const halo = ctx.createRadialGradient(moonX, moonY, moon, moonX, moonY, moon * 2.5)
                        halo.addColorStop(0, ink(32, 0.38))
                        halo.addColorStop(1, ink(32, 0))
                        ctx.fillStyle = halo
                        ctx.fillRect(0, 0, w, horizon)
                        ctx.beginPath()
                        ctx.arc(moonX, moonY, moon, 0, Math.PI * 2)
                        ctx.fillStyle = "#dbe1ec"
                        ctx.fill()
                        for (let i = 0; i < 4; i++) {
                            const offset = i * moon * 0.16
                            const extent = Math.sqrt(moon * moon - offset * offset)
                            ctx.fillStyle = "#949eb8"
                            ctx.fillRect(moonX - extent, moonY + offset, extent * 2, 1 + i)
                        }

                        for (let layer = 0; layer < 2; layer++) {
                            const step = w / (layer === 0 ? 24 : 15)
                            const scroll = travel * (layer === 0 ? 0.57 : 1.45)
                            const shift = scroll % 1
                            for (let i = 0; i < 26; i++) {
                                const building = i + Math.floor(scroll)
                                const x = (i - shift) * step
                                const height = h * (0.06 + (building * 71 % 17) * 0.011)
                                const y = horizon - height
                                ctx.fillStyle = layer === 0 ? "#24283e" : "#151a2e"
                                ctx.fillRect(x, y, step * 0.93, height)
                                ctx.fillStyle = ink(48 + building % 18, 0.14 + spectrum[building % 64] * 0.42)
                                ctx.fillRect(x + step * 0.21, y + 9, step * 0.12, 2)
                                ctx.fillRect(x + step * 0.56, y + 9, step * 0.12, 2)
                            }
                        }

                        for (let i = 0; i < 30; i++) {
                            const x = w * (1 - (i * 0.618 + travel * (0.024 + i % 5 * 0.011)) % 1)
                            const y = h * (0.13 + 0.62 * ((i * 29) % 31) / 31)
                            ctx.fillStyle = ink(i * 3, 0.10 + spectrum[i] * 0.28 + boost * 0.35)
                            ctx.fillRect(x, y, w * (0.015 + spectrum[i] * 0.04 + boost * 0.12), 1)
                        }

                        ctx.fillStyle = "#080c19"
                        ctx.fillRect(0, horizon, w, h - horizon)
                        ctx.fillStyle = ink(48, 0.7)
                        ctx.fillRect(0, horizon, w, 2)
                        for (let i = 0; i < 18; i++) {
                            const x = (i - (travel * 2.6) % 1) * w / 17
                            ctx.fillStyle = ink(48, 0.26)
                            ctx.fillRect(x, horizon + h * 0.047, w * 0.026, 2)
                        }

                        const size = Math.min(w * 0.58, h * 0.81)
                        const stride = phase * 6.3
                        ctx.save()
                        ctx.translate(w * (0.52 - cameraLead + boost * 0.045),
                                      horizon - size * (0.29 - Math.cos(stride * 2) * 0.009))
                        ctx.scale(size, size)
                        ctx.rotate(0.12 + boost * 0.14)
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"

                        for (let leg = 0; leg < 2; leg++) {
                            const angle = stride + leg * Math.PI
                            const swing = Math.sin(angle)
                            const lift = Math.max(0, Math.cos(angle))
                            const footX = -0.086 + swing * (0.19 + boost * 0.09)
                            const footY = 0.293 - lift * 0.104
                            const color = leg === 0 ? "#2b2f36" : "#454b54"
                            strokeLimb(ctx, -0.067, 0.015, footX * 0.55 + 0.049,
                                      0.137 - lift * 0.035, footX, footY, 0.064, color)
                            ctx.beginPath()
                            ctx.moveTo(footX - 0.025, footY)
                            ctx.lineTo(footX + 0.048, footY - 0.006)
                            ctx.strokeStyle = "#151d34"
                            ctx.lineWidth = 0.036
                            ctx.stroke()
                        }

                        const armSwing = Math.cos(stride) * 0.025
                        strokeLimb(ctx, 0.036, -0.143, -0.103, -0.131 + armSwing,
                                  -0.229, -0.155 + armSwing - boost * 0.027, 0.043, "#30343e")

                        // The scabbard follows the hip and tilts back as he accelerates.
                        ctx.save()
                        ctx.translate(-0.052, 0.054)
                        ctx.rotate(0.23 + boost * 0.15)
                        ctx.beginPath()
                        ctx.moveTo(-0.307, 0.022)
                        ctx.quadraticCurveTo(-0.153, 0.036, 0.004, 0.007)
                        ctx.lineWidth = 0.026
                        ctx.strokeStyle = "#0a0d17"
                        ctx.stroke()
                        ctx.lineWidth = 0.012
                        ctx.strokeStyle = "#555558"
                        ctx.stroke()
                        ctx.fillStyle = "#9b8863"
                        ctx.fillRect(-0.305, 0.012, 0.021, 0.017)
                        ctx.fillRect(-0.006, -0.014, 0.014, 0.037)
                        ctx.fillStyle = "#252831"
                        ctx.fillRect(0.008, -0.005, 0.075, 0.015)
                        ctx.fillStyle = "#a89469"
                        for (let i = 0; i < 4; i++)
                            ctx.fillRect(0.018 + i * 0.016, -0.005, 0.005, 0.015)
                        ctx.restore()

                        ctx.beginPath()
                        ctx.moveTo(-0.056, -0.219)
                        ctx.bezierCurveTo(-0.17, -0.20, -0.23, -0.28 + armSwing, -0.39 - boost * 0.08, -0.23)
                        ctx.quadraticCurveTo(-0.28, -0.224, -0.22, -0.177 + armSwing)
                        ctx.quadraticCurveTo(-0.119, -0.17, -0.056, -0.204)
                        ctx.fillStyle = "#654a30"
                        ctx.fill()

                        const cloth = ctx.createLinearGradient(-0.11, -0.02, 0.13, -0.19)
                        cloth.addColorStop(0, "#171921")
                        cloth.addColorStop(0.58, "#373940")
                        cloth.addColorStop(1, "#686973")
                        ctx.beginPath()
                        ctx.moveTo(-0.13, 0.037)
                        ctx.quadraticCurveTo(-0.043, -0.15, 0.023, -0.176)
                        ctx.quadraticCurveTo(0.099, -0.175, 0.123, -0.123)
                        ctx.lineTo(-0.025, 0.066)
                        ctx.closePath()
                        ctx.fillStyle = cloth
                        ctx.fill()
                        ctx.lineWidth = 0.009
                        ctx.strokeStyle = "#10172a"
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(-0.114, 0.015)
                        ctx.lineTo(-0.027, 0.047)
                        ctx.lineWidth = 0.022
                        ctx.strokeStyle = "#927957"
                        ctx.stroke()

                        const armor = ctx.createLinearGradient(-0.045, -0.05, 0.088, -0.156)
                        armor.addColorStop(0, "#443a2d")
                        armor.addColorStop(1, "#a18b60")
                        ctx.beginPath()
                        ctx.moveTo(0.029, -0.167)
                        ctx.lineTo(0.092, -0.152)
                        ctx.lineTo(0.066, -0.099)
                        ctx.lineTo(-0.035, 0.005)
                        ctx.lineTo(-0.079, -0.014)
                        ctx.lineTo(-0.035, -0.101)
                        ctx.closePath()
                        ctx.fillStyle = armor
                        ctx.fill()
                        ctx.strokeStyle = "#292723"
                        ctx.lineWidth = 0.006
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(0.012, -0.101)
                        ctx.lineTo(0.049, -0.084)
                        ctx.moveTo(-0.017, -0.068)
                        ctx.lineTo(0.018, -0.052)
                        ctx.moveTo(-0.044, -0.035)
                        ctx.lineTo(-0.013, -0.022)
                        ctx.stroke()

                        ctx.beginPath()
                        ctx.moveTo(0.006, -0.194)
                        ctx.bezierCurveTo(-0.028, -0.28, 0.035, -0.339, 0.107, -0.319)
                        ctx.quadraticCurveTo(0.163, -0.303, 0.167, -0.248)
                        ctx.lineTo(0.179, -0.226)
                        ctx.lineTo(0.139, -0.181)
                        ctx.quadraticCurveTo(0.086, -0.169, 0.033, -0.182)
                        ctx.closePath()
                        const hood = ctx.createLinearGradient(0.019, -0.198, 0.127, -0.31)
                        hood.addColorStop(0, "#14171d")
                        hood.addColorStop(1, "#52565c")
                        ctx.fillStyle = hood
                        ctx.fill()
                        ctx.strokeStyle = "#737883"
                        ctx.lineWidth = 0.005
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(0.055, -0.259)
                        ctx.lineTo(0.166, -0.263)
                        ctx.lineTo(0.171, -0.241)
                        ctx.lineTo(0.087, -0.23)
                        ctx.closePath()
                        ctx.fillStyle = "#a58167"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(0.119, -0.25)
                        ctx.lineTo(0.157, -0.254)
                        ctx.lineWidth = 0.007
                        ctx.strokeStyle = "#17172b"
                        ctx.stroke()

                        ctx.beginPath()
                        ctx.moveTo(0.073, -0.228)
                        ctx.lineTo(0.175, -0.233)
                        ctx.lineTo(0.151, -0.197)
                        ctx.lineTo(0.10, -0.193)
                        ctx.closePath()
                        ctx.fillStyle = "#46474a"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(0.101, -0.223)
                        ctx.lineTo(0.115, -0.2)
                        ctx.moveTo(0.121, -0.226)
                        ctx.lineTo(0.133, -0.2)
                        ctx.moveTo(0.141, -0.229)
                        ctx.lineTo(0.151, -0.207)
                        ctx.strokeStyle = "#202227"
                        ctx.lineWidth = 0.004
                        ctx.stroke()

                        const elbowY = -0.093 + armSwing - boost * 0.02
                        const wristY = -0.105 + armSwing - boost * 0.039
                        strokeLimb(ctx, 0.066, -0.131, -0.079, elbowY,
                                  -0.224, wristY, 0.057, "#47494e")
                        ctx.beginPath()
                        ctx.moveTo(-0.118, elbowY - 0.005)
                        ctx.lineTo(-0.2, wristY + 0.002)
                        ctx.lineWidth = 0.036
                        ctx.strokeStyle = "#807155"
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(-0.186, wristY - 0.014)
                        ctx.lineTo(-0.186, wristY + 0.019)
                        ctx.lineWidth = 0.009
                        ctx.strokeStyle = "#25262b"
                        ctx.stroke()
                        ctx.restore()
                    }

                    function paintNeonJungle(ctx, w, h, spectrum, level) {
                        const wash = ctx.createRadialGradient(w * 0.5, h * 0.53, 0,
                                                              w * 0.5, h * 0.53, Math.max(w, h) * 0.68)
                        wash.addColorStop(0, "#182239")
                        wash.addColorStop(0.56, "#101a2b")
                        wash.addColorStop(1, "#070c17")
                        ctx.fillStyle = wash
                        ctx.fillRect(0, 0, w, h)

                        ctx.save()
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        const bass = Math.max(spectrum[2], spectrum[6], spectrum[10])
                        for (let i = 0; i < 10; i++) {
                            const x = w * (0.018 + 0.964 * i / 9)
                            const sway = Math.sin(phase * 0.52 + i * 2) * w * 0.016
                            const length = h * (0.24 + (i * 13 % 7) * 0.037)
                            const flash = bass * level * (0.55 + (i % 3) * 0.25)
                            ctx.beginPath()
                            ctx.moveTo(x, -5)
                            ctx.bezierCurveTo(x + w * 0.043, length * 0.25,
                                              x - w * 0.035, length * 0.67, x + sway, length)
                            glowStroke(ctx, i * 11 + flash * 26, 1.4, 0.25 + flash * 0.68)
                        }

                        // Mirror three tiers of palm fronds around the open center.
                        for (let side = -1; side <= 1; side += 2) {
                            ctx.save()
                            ctx.translate(side < 0 ? w * 0.025 : w * 0.975, 0)
                            ctx.scale(-side, 1)
                            for (let frond = 0; frond < 6; frond++) {
                                const originX = w * (frond % 2 === 0 ? -0.055 : 0.015)
                                const originY = h * (0.28 + frond * 0.147)
                                const length = w * (0.19 + (frond % 3) * 0.034)
                                const rise = h * (0.12 + (frond % 2) * 0.085)
                                const response = spectrum[15 + frond * 6 + (side > 0 ? 3 : 0)]
                                const flash = Math.min(1, response * (0.35 + level))
                                const tint = frond * 19 + (side > 0 ? 26 : 0) + flash * 35
                                ctx.beginPath()
                                ctx.moveTo(originX, originY)
                                for (let i = 1; i <= 20; i++) {
                                    const t = i / 20
                                    ctx.lineTo(originX + length * t, originY - rise * t * (2 - t))
                                }
                                glowStroke(ctx, tint, 1.5, 0.30 + flash * 0.60)

                                ctx.beginPath()
                                for (let i = 1; i <= 8; i++) {
                                    const t = i / 9
                                    const x = originX + length * t
                                    const y = originY - rise * t * (2 - t)
                                    const leaf = h * (0.12 - t * 0.10)
                                    ctx.moveTo(x, y)
                                    ctx.quadraticCurveTo(x - leaf * 0.12, y - leaf * 0.53,
                                                         x + leaf * 0.25, y - leaf)
                                    ctx.quadraticCurveTo(x + leaf * 0.52, y - leaf * 0.4, x, y)
                                    ctx.quadraticCurveTo(x + leaf * 0.42, y + leaf * 0.21,
                                                         x + leaf * 0.59, y + leaf * 0.65)
                                    ctx.quadraticCurveTo(x + leaf * 0.11, y + leaf * 0.43, x, y)
                                }
                                glowStroke(ctx, tint + 9, 1, 0.20 + flash * 0.71)
                            }
                            ctx.restore()
                        }
                        ctx.restore()
                    }

                    function paintBongoGorilla(ctx, w, h, spectrum, level) {
                        const size = Math.min(w * 0.93, h * 1.28)
                        ctx.save()
                        ctx.translate(w / 2, h * 0.53)
                        ctx.scale(size, size)

                        const fur = ctx.createLinearGradient(-0.29, -0.34, 0.21, 0.25)
                        fur.addColorStop(0, "#535267")
                        fur.addColorStop(0.52, "#222436")
                        fur.addColorStop(1, "#141525")
                        const skin = ctx.createLinearGradient(0, -0.25, 0, 0.13)
                        skin.addColorStop(0, "#727486")
                        skin.addColorStop(1, "#3b3e53")

                        // Broad shoulders and a seated silhouette behind the drums.
                        ctx.beginPath()
                        ctx.moveTo(-0.11, -0.25)
                        ctx.bezierCurveTo(-0.33, -0.26, -0.40, -0.07, -0.36, 0.10)
                        ctx.quadraticCurveTo(-0.42, 0.27, -0.27, 0.31)
                        ctx.lineTo(0.27, 0.31)
                        ctx.quadraticCurveTo(0.42, 0.27, 0.36, 0.10)
                        ctx.bezierCurveTo(0.40, -0.07, 0.33, -0.26, 0.11, -0.25)
                        ctx.closePath()
                        ctx.fillStyle = fur
                        ctx.fill()
                        ctx.lineWidth = 0.007
                        ctx.strokeStyle = ink(38, 0.66)
                        ctx.stroke()

                        for (let side = -1; side <= 1; side += 2) {
                            ctx.beginPath()
                            ctx.moveTo(side * 0.015, -0.085)
                            ctx.bezierCurveTo(side * 0.16, -0.18, side * 0.27, -0.078, side * 0.22, 0.056)
                            ctx.quadraticCurveTo(side * 0.14, 0.11, side * 0.024, 0.065)
                            ctx.closePath()
                            ctx.fillStyle = skin
                            ctx.fill()

                            ctx.beginPath()
                            ctx.ellipse(side * 0.135 - 0.012, 0.030, 0.024, 0.013)
                            ctx.fillStyle = "#414155"
                            ctx.fill()
                            ctx.beginPath()
                            ctx.ellipse(side * 0.135 - 0.004, 0.033, 0.008, 0.006)
                            ctx.fillStyle = "#27283b"
                            ctx.fill()

                            for (let row = 0; row < 2; row++) {
                                const y = 0.074 + row * 0.036
                                ctx.beginPath()
                                ctx.moveTo(side * 0.009, y)
                                ctx.quadraticCurveTo(side * 0.044, y + 0.020, side * 0.077, y + 0.004)
                                ctx.lineWidth = 0.004
                                ctx.strokeStyle = "#65667b"
                                ctx.stroke()
                            }
                        }

                        ctx.beginPath()
                        ctx.moveTo(-0.128, -0.142)
                        ctx.bezierCurveTo(-0.18, -0.23, -0.128, -0.34, 0, -0.352)
                        ctx.bezierCurveTo(0.128, -0.34, 0.18, -0.23, 0.128, -0.142)
                        ctx.quadraticCurveTo(0.09, -0.053, 0, -0.061)
                        ctx.quadraticCurveTo(-0.09, -0.053, -0.128, -0.142)
                        ctx.fillStyle = fur
                        ctx.fill()
                        ctx.strokeStyle = ink(35, 0.58)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(-0.105, -0.243)
                        ctx.quadraticCurveTo(-0.067, -0.28, 0, -0.244)
                        ctx.quadraticCurveTo(0.067, -0.28, 0.105, -0.243)
                        ctx.quadraticCurveTo(0.078, -0.208, 0.09, -0.184)
                        ctx.bezierCurveTo(0.168, -0.087, -0.168, -0.087, -0.09, -0.184)
                        ctx.quadraticCurveTo(-0.078, -0.208, -0.105, -0.243)
                        ctx.fillStyle = skin
                        ctx.fill()

                        // The bandana sits under the padded headphone bridge.
                        ctx.beginPath()
                        ctx.moveTo(-0.134, -0.291)
                        ctx.quadraticCurveTo(0, -0.263, 0.133, -0.289)
                        ctx.lineTo(0.141, -0.267)
                        ctx.quadraticCurveTo(0.009, -0.244, -0.138, -0.267)
                        ctx.closePath()
                        ctx.fillStyle = "#a83f50"
                        ctx.fill()
                        ctx.strokeStyle = "#e87d79"
                        ctx.lineWidth = 0.003
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(0.111, -0.276)
                        ctx.quadraticCurveTo(0.162, -0.294, 0.218, -0.259)
                        ctx.lineTo(0.184, -0.252)
                        ctx.quadraticCurveTo(0.151, -0.263, 0.134, -0.266)
                        ctx.quadraticCurveTo(0.169, -0.256, 0.197, -0.224)
                        ctx.lineTo(0.168, -0.23)
                        ctx.quadraticCurveTo(0.131, -0.241, 0.111, -0.276)
                        ctx.fillStyle = "#8d354c"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(-0.108, -0.275)
                        ctx.quadraticCurveTo(0, -0.253, 0.109, -0.275)
                        ctx.strokeStyle = "#ef9290"
                        ctx.stroke()

                        ctx.beginPath()
                        ctx.moveTo(-0.15, -0.22)
                        ctx.bezierCurveTo(-0.17, -0.45, 0.17, -0.45, 0.15, -0.22)
                        ctx.lineWidth = 0.021
                        ctx.strokeStyle = "#111221"
                        ctx.stroke()
                        ctx.lineWidth = 0.008
                        ctx.strokeStyle = "#64667e"
                        ctx.stroke()
                        for (let side = -1; side <= 1; side += 2) {
                            const cupX = side * 0.148
                            const pulse = spectrum[side < 0 ? 7 : 28]
                            ctx.beginPath()
                            ctx.ellipse(cupX - 0.037, -0.267, 0.074, 0.117)
                            ctx.fillStyle = "#111221"
                            ctx.fill()
                            ctx.lineWidth = 0.006
                            ctx.strokeStyle = "#6b6e86"
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.ellipse(cupX - 0.026, -0.252, 0.052, 0.086)
                            ctx.fillStyle = "#292b46"
                            ctx.fill()
                            ctx.lineWidth = 0.012
                            ctx.strokeStyle = ink(side < 0 ? 8 : 51, pulse * 0.20)
                            ctx.stroke()
                            ctx.lineWidth = 0.004
                            ctx.strokeStyle = ink(side < 0 ? 8 : 51, 0.46 + pulse * 0.52)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.ellipse(cupX - 0.009, -0.217, 0.018, 0.018)
                            ctx.fillStyle = ink(side < 0 ? 8 : 51, 0.54 + pulse * 0.46)
                            ctx.fill()
                        }

                        for (let side = -1; side <= 1; side += 2) {
                            ctx.beginPath()
                            ctx.moveTo(side * 0.096, -0.248)
                            ctx.quadraticCurveTo(side * 0.065, -0.264, side * 0.022, -0.229)
                            ctx.quadraticCurveTo(side * 0.057, -0.215, side * 0.086, -0.225)
                            ctx.closePath()
                            ctx.fillStyle = "#171724"
                            ctx.fill()
                            ctx.beginPath()
                            ctx.moveTo(side * 0.089, -0.241)
                            ctx.lineTo(side * 0.029, -0.227)
                            ctx.lineWidth = 0.009
                            ctx.strokeStyle = "#9193a3"
                            ctx.stroke()
                            ctx.fillStyle = "#f3bc7c"
                            ctx.fillRect(side * 0.054 - 0.005, -0.226, 0.010, 0.005)
                            ctx.beginPath()
                            ctx.ellipse(side * 0.019 - 0.014, -0.183, 0.028, 0.018)
                            ctx.fillStyle = "#171724"
                            ctx.fill()
                        }
                        ctx.beginPath()
                        ctx.moveTo(-0.055, -0.137)
                        ctx.quadraticCurveTo(0, -0.157, 0.055, -0.137)
                        ctx.quadraticCurveTo(0.038, -0.108 + level * 0.027, 0, -0.105 + level * 0.027)
                        ctx.quadraticCurveTo(-0.038, -0.108 + level * 0.027, -0.055, -0.137)
                        ctx.fillStyle = "#1b1522"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(-0.044, -0.137)
                        ctx.quadraticCurveTo(0, -0.151, 0.044, -0.137)
                        ctx.lineTo(0.034, -0.104)
                        ctx.lineTo(0.023, -0.132)
                        ctx.quadraticCurveTo(0, -0.125, -0.023, -0.132)
                        ctx.lineTo(-0.034, -0.104)
                        ctx.closePath()
                        ctx.fillStyle = "#e1d2bc"
                        ctx.fill()

                        for (let side = -1; side <= 1; side += 2) {
                            const band = side < 0 ? 0 : 23
                            let hit = 0
                            for (let i = band; i < band + 12; i++)
                                hit = Math.max(hit, spectrum[i])
                            const swing = 0.5 + 0.5 * Math.sin(phase * 6 + side * Math.PI / 2)
                            const energy = Math.min(1, hit * level * 1.6)
                            const windUp = 1 - Math.pow(swing, 3)
                            const strike = energy * Math.pow(swing, 4)
                            const x = side * 0.115, top = 0.163
                            const radius = side < 0 ? 0.104 : 0.088
                            // Quiet hands hover over the heads. Loud beats widen the arc.
                            const lift = 0.006 + (0.015 * hit + 0.15 * energy) * windUp
                            const handY = top - 0.039 - lift + strike * 0.015

                            const shell = ctx.createLinearGradient(x - radius, 0, x + radius, 0)
                            shell.addColorStop(0, "#49293b")
                            shell.addColorStop(0.40, "#b06b54")
                            shell.addColorStop(1, "#552c3d")
                            ctx.beginPath()
                            ctx.moveTo(x - radius, top)
                            ctx.quadraticCurveTo(x - radius * 0.91, 0.25, x - radius * 0.73, 0.296)
                            ctx.quadraticCurveTo(x, 0.334, x + radius * 0.73, 0.296)
                            ctx.quadraticCurveTo(x + radius * 0.91, 0.25, x + radius, top)
                            ctx.closePath()
                            ctx.fillStyle = shell
                            ctx.fill()
                            for (let lug = -2; lug <= 2; lug++) {
                                const offset = lug * radius * 0.37
                                ctx.beginPath()
                                ctx.moveTo(x + offset, top + 0.015)
                                ctx.lineTo(x + offset * 0.81, 0.272)
                                ctx.lineWidth = 0.005
                                ctx.strokeStyle = "#d4a681"
                                ctx.stroke()
                            }
                            ctx.beginPath()
                            ctx.ellipse(x - radius, top - 0.029, radius * 2, 0.058)
                            ctx.fillStyle = "#d2a783"
                            ctx.fill()
                            ctx.lineWidth = 0.008
                            ctx.strokeStyle = ink(26 + side * 9, 0.45 + strike * 0.55)
                            ctx.stroke()
                            ctx.beginPath()
                            const pulseWidth = radius * (0.39 + strike * 0.55)
                            const pulseHeight = 0.012 + strike * 0.013
                            ctx.ellipse(x - pulseWidth, top - pulseHeight, pulseWidth * 2, pulseHeight * 2)
                            ctx.fillStyle = ink(26 + side * 9, strike * 0.69)
                            ctx.fill()

                            ctx.beginPath()
                            ctx.moveTo(side * 0.24, -0.162)
                            ctx.quadraticCurveTo(side * 0.37, handY - 0.084, x + side * 0.022, handY)
                            ctx.lineWidth = 0.123
                            ctx.strokeStyle = "#141525"
                            ctx.stroke()
                            ctx.lineWidth = 0.104
                            ctx.strokeStyle = fur
                            ctx.stroke()
                            ctx.save()
                            ctx.translate(x, handY - strike * 0.012)
                            ctx.rotate(side * (0.34 - strike * 0.55))
                            ctx.scale(side, 1)

                            const hand = ctx.createLinearGradient(0, -0.037, 0, 0.05)
                            hand.addColorStop(0, "#35364b")
                            hand.addColorStop(0.53, "#76788b")
                            hand.addColorStop(1, "#4a4b62")

                            // The thumb hooks inward as the four fingers fan toward the drum.
                            ctx.beginPath()
                            ctx.moveTo(-0.023, -0.025)
                            ctx.bezierCurveTo(-0.044, -0.028, -0.068, -0.004, -0.073, 0.013)
                            ctx.quadraticCurveTo(-0.075, 0.025, -0.061, 0.025)
                            ctx.quadraticCurveTo(-0.045, 0.018, -0.031, 0.007)
                            ctx.closePath()
                            ctx.fillStyle = hand
                            ctx.fill()
                            ctx.lineWidth = 0.004
                            ctx.strokeStyle = "#28293d"
                            ctx.stroke()

                            ctx.beginPath()
                            ctx.moveTo(0.032, -0.04)
                            ctx.bezierCurveTo(0.055, -0.03, 0.06, 0.002, 0.039, 0.019)
                            ctx.quadraticCurveTo(0, 0.039, -0.04, 0.017)
                            ctx.quadraticCurveTo(-0.053, -0.004, -0.029, -0.027)
                            ctx.quadraticCurveTo(0.004, -0.028, 0.032, -0.04)
                            ctx.closePath()
                            ctx.fill()
                            ctx.stroke()

                            for (let finger = 0; finger < 4; finger++) {
                                const base = (finger - 1.5) * 0.022
                                const tip = base * (1 + strike * 0.54)
                                const reach = 0.030 + strike * (0.020 - Math.abs(finger - 1) * 0.005)
                                const endY = reach - (1 - strike) * finger * 0.003
                                ctx.beginPath()
                                ctx.moveTo(base, 0.009)
                                ctx.quadraticCurveTo(base * 1.07, 0.026, tip, endY)
                                ctx.lineWidth = 0.025
                                ctx.strokeStyle = "#28293d"
                                ctx.stroke()
                                ctx.lineWidth = 0.018
                                ctx.strokeStyle = hand
                                ctx.stroke()
                                ctx.beginPath()
                                ctx.moveTo(base - 0.004, 0.018)
                                ctx.lineTo(base + 0.005, 0.020)
                                ctx.lineWidth = 0.002
                                ctx.strokeStyle = "#b2a8b8"
                                ctx.stroke()
                            }
                            ctx.restore()
                        }
                        // The soles face the viewer while he sits behind the bongos.
                        for (let side = -1; side <= 1; side += 2) {
                            ctx.save()
                            ctx.translate(side * 0.286, 0.254)
                            ctx.rotate(side * (0.28 + Math.sin(phase * 3) * level * 0.09))
                            ctx.scale(side, 1)
                            ctx.beginPath()
                            ctx.moveTo(-0.069, 0.006)
                            ctx.bezierCurveTo(-0.093, -0.036, -0.071, -0.094, -0.033, -0.095)
                            ctx.bezierCurveTo(0.019, -0.102, 0.069, -0.063, 0.071, -0.021)
                            ctx.quadraticCurveTo(0.072, 0.057, 0.026, 0.087)
                            ctx.quadraticCurveTo(-0.031, 0.12, -0.069, 0.006)
                            ctx.closePath()
                            ctx.fillStyle = "#171827"
                            ctx.fill()
                            const sole = ctx.createLinearGradient(0, -0.08, 0, 0.088)
                            sole.addColorStop(0, "#9290a3")
                            sole.addColorStop(0.51, "#656476")
                            sole.addColorStop(1, "#4b4a61")
                            ctx.beginPath()
                            ctx.moveTo(-0.054, -0.016)
                            ctx.bezierCurveTo(-0.071, -0.068, 0.037, -0.077, 0.052, -0.02)
                            ctx.quadraticCurveTo(0.06, 0.044, 0.029, 0.074)
                            ctx.quadraticCurveTo(-0.021, 0.104, -0.048, 0.04)
                            ctx.quadraticCurveTo(-0.038, 0.016, -0.054, -0.016)
                            ctx.closePath()
                            ctx.fillStyle = sole
                            ctx.fill()
                            for (let toe = 0; toe < 5; toe++) {
                                const x = -0.066 + toe * 0.024
                                const y = -0.103 + toe * 0.007
                                const width = 0.034 - toe * 0.003
                                ctx.beginPath()
                                ctx.ellipse(x, y, width, 0.044 - toe * 0.004)
                                ctx.fillStyle = sole
                                ctx.fill()
                                ctx.lineWidth = 0.003
                                ctx.strokeStyle = "#454358"
                                ctx.stroke()
                            }
                            ctx.beginPath()
                            ctx.moveTo(-0.032, -0.027)
                            ctx.quadraticCurveTo(0.001, -0.043, 0.035, -0.026)
                            ctx.moveTo(-0.019, 0.043)
                            ctx.quadraticCurveTo(0.007, 0.026, 0.033, 0.042)
                            ctx.lineWidth = 0.004
                            ctx.strokeStyle = "#514f63"
                            ctx.stroke()
                            ctx.restore()
                        }
                        ctx.restore()
                    }

                    function advanceRainBeat(spectrum, level) {
                        const now = Date.now()
                        const bass = Math.max(spectrum[3], spectrum[8], spectrum[13]) * level
                        const threshold = Math.max(0.085, rainBass + 0.065)
                        const beatInterval = now - lastRainPulse
                        if (bass > threshold && beatInterval >= 185) {
                            if (lastRainPulse && beatInterval <= 2000)
                                rainBeatRate += (1000 / beatInterval - rainBeatRate) * 0.43
                            if (win.mode === 5)
                                footprintRipples.push({ time: now, strength: Math.min(1, bass * 1.6) })
                            lastRainPulse = now
                        }
                        const elapsed = rainFrameTime ? Math.min(0.08, Math.max(0, (now - rainFrameTime) / 1000)) : 0
                        const quiet = Math.max(0, now - lastRainPulse - 850) / 900
                        const pace = rainBeatRate * Math.exp(-quiet)
                        rainTravel += elapsed * (0.38 + pace * 0.48 + bass * 0.34)
                        if (quiet > 2)
                            rainBeatRate = 0
                        rainFrameTime = now
                        while (footprintRipples.length && now - footprintRipples[0].time > 1500)
                            footprintRipples.shift()
                        rainBass += (bass - rainBass) * 0.12
                    }

                    function paintRexFootprint(ctx, w, h, spectrum) {
                        ctx.fillStyle = "#1e1916"
                        ctx.fillRect(0, 0, w, h)
                        if (!footprintPhotoReady)
                            return

                        // Leave enough room for the claw tips and heel on wide displays.
                        const photoW = Math.min(w, h * 1.8)
                        const left = (w - photoW) / 2
                        ctx.drawImage(footprintPhoto, left, 0, photoW, h)
                        if (left > 0) {
                            const fade = Math.min(55, photoW * 0.08)
                            const edge = ctx.createLinearGradient(left, 0, left + fade, 0)
                            edge.addColorStop(0, "#1e1916")
                            edge.addColorStop(1, Qt.rgba(0.118, 0.098, 0.086, 0))
                            ctx.fillStyle = edge
                            ctx.fillRect(left, 0, fade, h)
                            const other = ctx.createLinearGradient(left + photoW - fade, 0, left + photoW, 0)
                            other.addColorStop(0, Qt.rgba(0.118, 0.098, 0.086, 0))
                            other.addColorStop(1, "#1e1916")
                            ctx.fillStyle = other
                            ctx.fillRect(left + photoW - fade, 0, fade, h)
                        }

                        ctx.lineCap = "round"
                        for (let i = 0; i < 66; i++) {
                            const band = spectrum[18 + i % 46]
                            const layer = (i % 7) / 6
                            const fall = (i * 0.618 + rainTravel * (0.32 + layer * 0.65)) % 1
                            const px = w * ((i * 0.371 + fall * 0.08) % 1)
                            const py = h * (fall * 1.16 - 0.13)
                            const length = h * (0.014 + layer * 0.046 + band * 0.023)
                            ctx.beginPath()
                            ctx.moveTo(px, py)
                            ctx.lineTo(px + length * 0.23, py + length)
                            glowStroke(ctx, i * 17 + band * 24, 0.55 + layer * 0.6,
                                       0.12 + layer * 0.16 + band * 0.25)
                        }

                        ctx.save()
                        ctx.translate(left, 0)
                        ctx.scale(photoW / 600, h / 400)
                        // Waterline traced from the photo in a 600 × 400 coordinate space.
                        ctx.beginPath()
                        ctx.moveTo(172, 138)
                        ctx.bezierCurveTo(195, 153, 204, 163, 223, 180)
                        ctx.bezierCurveTo(236, 193, 241, 215, 257, 218)
                        ctx.bezierCurveTo(272, 210, 265, 181, 269, 155)
                        ctx.bezierCurveTo(268, 126, 278, 102, 283, 78)
                        ctx.quadraticCurveTo(291, 50, 299, 50)
                        ctx.bezierCurveTo(305, 70, 319, 103, 321, 123)
                        ctx.bezierCurveTo(325, 145, 322, 162, 329, 174)
                        ctx.quadraticCurveTo(334, 190, 331, 218)
                        ctx.bezierCurveTo(355, 214, 368, 193, 384, 184)
                        ctx.bezierCurveTo(407, 178, 418, 153, 426, 136)
                        ctx.bezierCurveTo(427, 172, 425, 197, 416, 220)
                        ctx.bezierCurveTo(399, 232, 399, 247, 385, 262)
                        ctx.bezierCurveTo(369, 282, 367, 313, 348, 338)
                        ctx.bezierCurveTo(319, 371, 307, 360, 279, 367)
                        ctx.bezierCurveTo(250, 360, 222, 351, 216, 324)
                        ctx.bezierCurveTo(218, 296, 194, 276, 185, 254)
                        ctx.bezierCurveTo(180, 235, 176, 213, 170, 198)
                        ctx.quadraticCurveTo(164, 160, 172, 138)
                        ctx.closePath()
                        ctx.clip()

                        const now = Date.now()
                        for (const pulse of footprintRipples) {
                            const progress = Math.max(0, (now - pulse.time) / 1500)
                            if (progress >= 1)
                                continue
                            const radius = 5 + progress * 335
                            const energy = (1 - progress) * pulse.strength
                            for (let crest = 0; crest < 3; crest++) {
                                const r = radius - crest * 16
                                if (r < 3)
                                    continue
                                const alpha = energy * (1 - crest * 0.24)
                                ctx.beginPath()
                                ctx.ellipse(296 - r, 261 - r * 0.82, r * 2, r * 1.64)
                                ctx.strokeStyle = Qt.rgba(0.04, 0.05, 0.04, alpha * 0.66)
                                ctx.lineWidth = 4 - crest * 0.7
                                ctx.stroke()
                                ctx.strokeStyle = ink(28 + crest * 9, alpha)
                                ctx.lineWidth = 1.4
                                ctx.stroke()
                            }
                        }
                        ctx.restore()
                    }

                    function advanceStorm(spectrum, level) {
                        const now = Date.now()
                        const bass = Math.max(spectrum[3], spectrum[8], spectrum[13]) * level
                        if (bass > Math.max(0.10, stormBass + 0.065) && now - stormFlashTime >= 280) {
                            stormFlashTime = now
                            stormFlashStrength = Math.min(1, 0.22 + bass)
                            stormFlashX = 0.22 + Math.random() * 0.56
                            const bolt = []
                            if (bass > 0.18 && Math.random() < 0.30) {
                                let x = stormFlashX
                                for (let i = 0; i <= 10; i++) {
                                    x += (Math.random() - 0.46) * 0.085
                                    bolt.push([x, 0.25 + i * 0.061])
                                }
                            }
                            stormBolt = bolt
                        }
                        stormBass += (bass - stormBass) * 0.12
                    }

                    function paintStormTwister(ctx, w, h, flash) {
                        const visibility = Math.max(0, flash - 0.11)
                        if (visibility === 0)
                            return

                        const size = Math.min(w, h)
                        const x = w * 0.31 + Math.sin(phase * 0.19) * size * 0.025
                        const drift = Math.sin(phase * 0.46) * size * 0.033
                        const top = h * 0.48, ground = h * 0.92
                        const span = ground - top
                        const light = ctx.createRadialGradient(x, top + span * 0.48, 0,
                                                               x, top + span * 0.48, span * 0.81)
                        light.addColorStop(0, ink(50, visibility * 0.37))
                        light.addColorStop(1, ink(50, 0))
                        ctx.fillStyle = light
                        ctx.fillRect(x - span, top - span * 0.2, span * 2, span * 1.35)

                        const funnel = ctx.createLinearGradient(0, top, 0, ground)
                        funnel.addColorStop(0, Qt.rgba(0.055, 0.068, 0.105, 0))
                        funnel.addColorStop(0.22, Qt.rgba(0.055, 0.068, 0.105, visibility * 1.11))
                        funnel.addColorStop(0.86, Qt.rgba(0.024, 0.033, 0.057, Math.min(1, visibility * 1.29)))
                        funnel.addColorStop(1, Qt.rgba(0.03, 0.039, 0.061, visibility * 0.38))
                        ctx.beginPath()
                        ctx.moveTo(x - size * 0.15, top)
                        ctx.bezierCurveTo(x - size * 0.12, top + span * 0.32,
                                          x + size * 0.028, top + span * 0.65,
                                          x + drift - size * 0.010, ground)
                        ctx.quadraticCurveTo(x + drift, ground + size * 0.010,
                                             x + drift + size * 0.014, ground)
                        ctx.bezierCurveTo(x + size * 0.062 + drift, top + span * 0.72,
                                          x - size * 0.015, top + span * 0.34,
                                          x + size * 0.12, top)
                        ctx.closePath()
                        ctx.fillStyle = funnel
                        ctx.fill()

                        ctx.strokeStyle = ink(51, visibility * 0.17)
                        ctx.lineWidth = 1
                        for (let i = 0; i < 8; i++) {
                            const t = 0.16 + i * 0.095
                            const y = top + t * span
                            const width = size * (0.071 * (1 - t) + 0.011)
                            const middle = x + drift * t - size * (1 - t) * 0.036
                            ctx.beginPath()
                            ctx.moveTo(middle - width, y)
                            ctx.quadraticCurveTo(middle + width * 0.26, y + width * 0.28,
                                                 middle + width, y - width * 0.13)
                            ctx.stroke()
                        }
                    }

                    function paintFarm(ctx, w, h, light, daylight, damage,
                                       zoom = 1, anchorX = 0.66, anchorY = 0.91, millZoom = 1) {
                        const hill = h * 0.93
                        ctx.beginPath()
                        ctx.moveTo(0, hill)
                        ctx.bezierCurveTo(w * 0.24, h * 0.88, w * 0.34, h * 0.96, w * 0.59, h * 0.91)
                        ctx.quadraticCurveTo(w * 0.83, h * 0.86, w, h * 0.90)
                        ctx.lineTo(w, h)
                        ctx.lineTo(0, h)
                        ctx.closePath()
                        ctx.fillStyle = daylight ? "#253a37" : "#0b1019"
                        ctx.fill()
                        paintFarmBuildings(ctx, w, h, light, damage, zoom, anchorX, anchorY, millZoom)
                    }

                    function paintFarmBuildings(ctx, w, h, light, damage, zoom, anchorX, anchorY, millZoom) {
                        if (damage >= 1)
                            return

                        const size = Math.min(h, w * 0.68) * zoom
                        ctx.save()
                        ctx.translate(w * anchorX, h * anchorY)
                        ctx.scale(size, size)
                        ctx.lineJoin = "round"
                        const wall = Qt.rgba(0.071 + light * 0.17, 0.083 + light * 0.16,
                                             0.114 + light * 0.14, 1)
                        const roof = Qt.rgba(0.036 + light * 0.09, 0.045 + light * 0.10,
                                             0.070 + light * 0.13, 1)

                        ctx.save()
                        const houseFall = Math.min(1, damage * 1.18)
                        ctx.translate(houseFall * 0.052, houseFall * houseFall * 0.092)
                        ctx.rotate(houseFall * 0.78)
                        ctx.globalAlpha = 1 - houseFall
                        ctx.fillStyle = wall
                        ctx.fillRect(-0.125, -0.091, 0.164, 0.101)
                        ctx.fillRect(-0.012, -0.145, 0.020, 0.063)
                        ctx.beginPath()
                        ctx.moveTo(-0.143, -0.086)
                        ctx.lineTo(-0.089, -0.139)
                        ctx.lineTo(0.007, -0.139)
                        ctx.lineTo(0.057, -0.086)
                        ctx.closePath()
                        ctx.fillStyle = roof
                        ctx.fill()
                        ctx.strokeStyle = Qt.rgba(0.58, 0.65, 0.78, 0.14 + light * 0.42)
                        ctx.lineWidth = 0.0025
                        ctx.stroke()

                        ctx.fillStyle = "#0c1018"
                        ctx.fillRect(-0.056, -0.047, 0.024, 0.057)
                        for (const x of [-0.107, -0.014]) {
                            ctx.fillStyle = "#d59960"
                            ctx.fillRect(x, -0.064, 0.029, 0.023)
                            ctx.fillStyle = "#745039"
                            ctx.fillRect(x + 0.013, -0.064, 0.003, 0.023)
                            ctx.fillRect(x, -0.054, 0.029, 0.003)
                        }

                        ctx.restore()
                        const millFall = Math.max(0, (damage - 0.16) / 0.84)
                        ctx.translate(0.15 + millFall * 0.036, millFall * millFall * 0.077)
                        ctx.rotate(millFall * 1.57)
                        ctx.scale(millZoom, millZoom)
                        ctx.translate(-0.15, 0)
                        ctx.globalAlpha = 1 - millFall
                        ctx.beginPath()
                        ctx.moveTo(0.106, 0)
                        ctx.lineTo(0.126, -0.135)
                        ctx.lineTo(0.165, -0.135)
                        ctx.lineTo(0.190, 0)
                        ctx.closePath()
                        ctx.fillStyle = wall
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(0.119, -0.132)
                        ctx.lineTo(0.145, -0.169)
                        ctx.lineTo(0.174, -0.132)
                        ctx.closePath()
                        ctx.fillStyle = roof
                        ctx.fill()
                        ctx.fillStyle = "#0c1018"
                        ctx.fillRect(0.140, -0.051, 0.018, 0.052)

                        ctx.translate(0.145, -0.143)
                        ctx.rotate(phase * 0.073)
                        ctx.strokeStyle = roof
                        ctx.lineWidth = 0.006
                        for (let blade = 0; blade < 4; blade++) {
                            ctx.rotate(Math.PI / 2)
                            ctx.beginPath()
                            ctx.moveTo(0, 0)
                            ctx.lineTo(0, -0.112)
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.moveTo(0, -0.026)
                            ctx.lineTo(0.020, -0.042)
                            ctx.lineTo(0.019, -0.104)
                            ctx.lineTo(0, -0.111)
                            ctx.closePath()
                            ctx.fillStyle = wall
                            ctx.fill()
                            ctx.lineWidth = 0.003
                            ctx.stroke()
                            for (let slat = 0; slat < 4; slat++) {
                                const y = -0.050 - slat * 0.014
                                ctx.beginPath()
                                ctx.moveTo(0, y)
                                ctx.lineTo(0.019, y)
                                ctx.stroke()
                            }
                        }
                        ctx.beginPath()
                        ctx.arc(0, 0, 0.008, 0, Math.PI * 2)
                        ctx.fillStyle = roof
                        ctx.fill()
                        ctx.restore()
                    }

                    function paintStormClouds(ctx, w, h, spectrum, age, rainTime) {
                        const flash = stormFlashStrength * Math.exp(-age / 200)
                        const center = stormFlashX * w
                        const sky = ctx.createLinearGradient(0, 0, 0, h)
                        sky.addColorStop(0, "#070912")
                        sky.addColorStop(0.58, "#232a3a")
                        sky.addColorStop(1, "#111623")
                        ctx.fillStyle = sky
                        ctx.fillRect(0, 0, w, h)

                        // A broad glow behind the cloud banks makes the flashes feel embedded.
                        if (flash > 0.004) {
                            const glow = ctx.createRadialGradient(center, h * 0.34, 0, center, h * 0.34, w * 0.42)
                            glow.addColorStop(0, ink(42, flash * 0.79))
                            glow.addColorStop(0.45, ink(55, flash * 0.34))
                            glow.addColorStop(1, ink(55, 0))
                            ctx.fillStyle = glow
                            ctx.fillRect(0, 0, w, h)
                        }

                        for (let bank = 0; bank < 3; bank++) {
                            if (bank === 1 && age < 185 && stormBolt.length) {
                                const opacity = Math.exp(-age / 91) * 0.96
                                ctx.beginPath()
                                for (let i = 0; i < stormBolt.length; i++) {
                                    const point = stormBolt[i]
                                    vertex(ctx, i, point[0] * w, point[1] * h)
                                }
                                const branch = stormBolt[4]
                                ctx.moveTo(branch[0] * w, branch[1] * h)
                                ctx.lineTo((branch[0] - 0.067) * w, (branch[1] + 0.042) * h)
                                ctx.lineTo((branch[0] - 0.091) * w, (branch[1] + 0.15) * h)
                                const fork = stormBolt[6]
                                ctx.moveTo(fork[0] * w, fork[1] * h)
                                ctx.lineTo((fork[0] + 0.047) * w, (fork[1] + 0.069) * h)
                                ctx.lineTo((fork[0] + 0.109) * w, (fork[1] + 0.088) * h)
                                glowStroke(ctx, 51, 2.1, opacity)
                                ctx.strokeStyle = Qt.rgba(0.87, 0.93, 1, opacity)
                                ctx.lineWidth = 1
                                ctx.stroke()
                            }
                            for (let i = 0; i < 13; i++) {
                                const drift = phase * (0.004 + bank * 0.004)
                                const x = w * (((i * 0.173 + bank * 0.38 + drift) % 1) * 1.5 - 0.25)
                                const y = h * (0.18 + bank * 0.092 + Math.sin(i * 1.63 + bank) * 0.13)
                                const radius = Math.min(w, h) * (0.16 + (i * 37 % 17) * 0.009)
                                const lit = flash * Math.exp(-Math.abs(x - center) / (w * 0.17))
                                ctx.save()
                                ctx.translate(x, y)
                                ctx.scale(1.7 + (i % 4) * 0.24, 0.66 + bank * 0.09)
                                const vapor = ctx.createRadialGradient(0, -radius * 0.13, 0, 0, 0, radius)
                                vapor.addColorStop(0, Qt.rgba(0.07 + lit * 0.44, 0.08 + lit * 0.47,
                                                             0.117 + lit * 0.50, 0.88))
                                vapor.addColorStop(0.5, Qt.rgba(0.12 + lit * 0.39, 0.13 + lit * 0.41,
                                                               0.18 + lit * 0.47, 0.66))
                                vapor.addColorStop(1, Qt.rgba(0.12, 0.13, 0.18, 0))
                                ctx.fillStyle = vapor
                                ctx.fillRect(-radius, -radius, radius * 2, radius * 2)

                                ctx.scale(radius, radius)
                                const crown = 0.54 + (i * 7 % 9) * 0.043
                                const ridge = ctx.createLinearGradient(0, -crown, 0, 0.57)
                                ridge.addColorStop(0, Qt.rgba(0.25 + lit * 0.54, 0.28 + lit * 0.51,
                                                              0.35 + lit * 0.54, 0.66))
                                ridge.addColorStop(0.40, Qt.rgba(0.14 + lit * 0.32, 0.17 + lit * 0.34,
                                                                 0.23 + lit * 0.38, 0.86))
                                ridge.addColorStop(0.76, Qt.rgba(0.05 + lit * 0.11, 0.07 + lit * 0.13,
                                                                 0.11 + lit * 0.17, 0.87))
                                ridge.addColorStop(1, Qt.rgba(0.05, 0.07, 0.11, 0))
                                ctx.beginPath()
                                ctx.moveTo(-0.96, 0.22)
                                ctx.bezierCurveTo(-0.91, -0.035, -0.76, -0.23, -0.56, -0.21)
                                ctx.bezierCurveTo(-0.48, -0.43, -0.33, -0.54, -0.16, -0.42)
                                ctx.bezierCurveTo(-0.056, -crown, 0.19, -crown, 0.32, -0.44)
                                ctx.bezierCurveTo(0.51, -0.54, 0.70, -0.38, 0.72, -0.20)
                                ctx.bezierCurveTo(0.84, -0.21, 0.92, 0.025, 0.98, 0.15)
                                ctx.quadraticCurveTo(0.68, 0.44, 0.16, 0.51)
                                ctx.quadraticCurveTo(-0.57, 0.55, -0.96, 0.22)
                                ctx.closePath()
                                ctx.fillStyle = ridge
                                ctx.fill()

                                // Catch some light along the tops of the billows.
                                ctx.beginPath()
                                ctx.moveTo(-0.75, -0.12)
                                ctx.quadraticCurveTo(-0.71, -0.21, -0.57, -0.18)
                                ctx.bezierCurveTo(-0.48, -0.41, -0.31, -0.48, -0.16, -0.40)
                                ctx.bezierCurveTo(-0.06, -crown + 0.043, 0.18, -crown + 0.043, 0.30, -0.43)
                                ctx.moveTo(0.38, -0.39)
                                ctx.quadraticCurveTo(0.62, -0.48, 0.70, -0.23)
                                ctx.lineWidth = 0.012
                                ctx.strokeStyle = Qt.rgba(0.51, 0.62, 0.80, 0.09 + lit * 0.38)
                                ctx.stroke()
                                ctx.restore()
                            }
                        }

                        paintStormTwister(ctx, w, h, flash)
                        paintFarm(ctx, w, h, flash, false, 0)
                        ctx.lineWidth = 1
                        for (let i = 0; i < 74; i++) {
                            const fall = (i * 0.618 + rainTime * (0.37 + i % 5 * 0.085)) % 1
                            const y = h * (1.18 * fall - 0.15)
                            const x = w * ((i * 0.371 + fall * 0.09) % 1)
                            const streak = h * (0.025 + spectrum[22 + i % 42] * 0.052)
                            ctx.beginPath()
                            ctx.moveTo(x, y)
                            ctx.lineTo(x + streak * 0.23, y + streak)
                            ctx.strokeStyle = Qt.rgba(0.58, 0.69, 0.84, 0.15 + flash * 0.20)
                            ctx.stroke()
                        }
                    }

                    function clipWeatherPanes(ctx, w, h, frame, mullion, sill, divider) {
                        const paneHeight = divider - frame - mullion / 2
                        const paneWidth = (w - frame * 2 - mullion) / 2
                        ctx.beginPath()
                        for (let side = 0; side < 2; side++) {
                            const x = frame + side * (paneWidth + mullion)
                            ctx.rect(x, frame, paneWidth, paneHeight)
                            ctx.rect(x, divider + mullion / 2, paneWidth,
                                     h - sill - divider - mullion / 2)
                        }
                        ctx.clip()
                    }

                    function paintWindowRain(ctx, w, h, unit, time, flash) {
                        for (let i = 0; i < 72; i++) {
                            const running = i % 7 === 0
                            const progress = (i * 0.618034 + time / (2.8 + i % 5 * 0.43)) % 1
                            const run = Math.max(0, (progress - 0.23) / 0.77)
                            const radius = unit * (0.0016 + Math.pow((i * 0.381966) % 1, 2) * 0.0059)
                            const x = w * ((i * 0.754878) % 1) + Math.sin(run * 7 + i) * radius
                            const y = h * ((i * 0.414214 + (running ? run * run * 0.32 : 0)) % 1)
                            const opacity = running ? Math.min(1, (1 - progress) * 12) : 0.83
                            const height = radius * (running ? 1.22 + run * 0.77 : 0.68 + (i % 4) * 0.12)

                            if (running && run > 0) {
                                const trail = unit * (0.008 + run * 0.072)
                                const trailX = x - Math.sin(run * 7 + i) * radius
                                const water = ctx.createLinearGradient(0, y - trail, 0, y)
                                water.addColorStop(0, "transparent")
                                water.addColorStop(0.59, Qt.rgba(0.59, 0.7, 0.82, opacity * 0.15))
                                water.addColorStop(1, Qt.rgba(0.72, 0.83, 0.94, opacity * (0.27 + flash * 0.28)))
                                ctx.beginPath()
                                ctx.moveTo(trailX, y - trail)
                                ctx.bezierCurveTo(trailX - radius, y - trail * 0.76,
                                                  x + radius * 0.5, y - trail * 0.37, x, y)
                                ctx.lineWidth = Math.max(0.6, radius * 0.39)
                                ctx.strokeStyle = water
                                ctx.stroke()
                            }

                            const lens = ctx.createLinearGradient(x, y - height, x, y + height)
                            lens.addColorStop(0, Qt.rgba(0.035, 0.07, 0.12, opacity * 0.87))
                            lens.addColorStop(0.48, Qt.rgba(0.43, 0.56, 0.69, opacity * 0.11))
                            lens.addColorStop(0.78, Qt.rgba(0.49, 0.64, 0.77, opacity * 0.31))
                            lens.addColorStop(1, Qt.rgba(0.75, 0.86, 0.95, opacity * (0.54 + flash * 0.27)))
                            ctx.beginPath()
                            ctx.moveTo(x - radius, y + height * 0.12)
                            ctx.bezierCurveTo(x - radius * 1.05, y - height * 0.64,
                                              x - radius * 0.48, y - height, x + radius * 0.08, y - height)
                            ctx.bezierCurveTo(x + radius * 0.72, y - height * 0.88,
                                              x + radius * 1.19, y - height * 0.14, x + radius * 0.92, y + height * 0.43)
                            ctx.bezierCurveTo(x + radius * 0.57, y + height * 1.12,
                                              x - radius * 0.8, y + height * 1.04, x - radius, y + height * 0.12)
                            ctx.fillStyle = lens
                            ctx.fill()

                            if (radius > unit * 0.0032) {
                                ctx.beginPath()
                                ctx.moveTo(x - radius * 0.63, y - height * 0.3)
                                ctx.quadraticCurveTo(x - radius * 0.46, y - height * 0.68,
                                                     x - radius * 0.07, y - height * 0.71)
                                ctx.lineWidth = Math.max(0.65, radius * 0.19)
                                ctx.strokeStyle = Qt.rgba(0.8, 0.9, 1, opacity * (0.55 + flash * 0.4))
                                ctx.stroke()
                            }
                        }
                    }

                    function paintWeatherWindow(ctx, w, h, flash, glareX, glareY, warm, elfAge = -1, rainTime = -1) {
                        const unit = Math.min(w, h)
                        const frame = unit * 0.044
                        const mullion = unit * 0.016
                        const sill = frame * 1.39
                        const divider = h * 0.55

                        const glass = ctx.createLinearGradient(0, 0, w, h)
                        glass.addColorStop(0, Qt.rgba(0.62, 0.73, 0.90, 0.050))
                        glass.addColorStop(0.42, Qt.rgba(0.45, 0.57, 0.74, 0.005))
                        glass.addColorStop(1, Qt.rgba(0.04, 0.04, 0.07, 0.16))
                        ctx.fillStyle = glass
                        ctx.fillRect(frame, frame, w - frame * 2, h - frame - sill)

                        if (flash > 0.008) {
                            ctx.save()
                            clipWeatherPanes(ctx, w, h, frame, mullion, sill, divider)

                            // A broad blue reflection and a thinner glint on the inner glass.
                            ctx.translate(glareX, glareY)
                            ctx.rotate(-0.37)
                            ctx.scale(1.72, 0.73)
                            const halo = ctx.createRadialGradient(0, 0, 0, 0, 0, unit * 0.35)
                            halo.addColorStop(0, warm ? Qt.rgba(1, 0.86, 0.59, flash * 0.76)
                                                      : Qt.rgba(0.81, 0.89, 1, flash * 0.33))
                            halo.addColorStop(0.27, warm ? Qt.rgba(1, 0.75, 0.42, flash * 0.37)
                                                         : Qt.rgba(0.70, 0.81, 1, flash * 0.19))
                            halo.addColorStop(1, Qt.rgba(0.51, 0.65, 0.93, 0))
                            ctx.fillStyle = halo
                            ctx.fillRect(-unit * 0.35, -unit * 0.35, unit * 0.70, unit * 0.70)

                            ctx.rotate(-0.43)
                            const glint = ctx.createRadialGradient(0, 0, 0, 0, 0, unit * 0.29)
                            glint.addColorStop(0, warm ? Qt.rgba(1, 0.95, 0.76, flash * 0.65)
                                                       : Qt.rgba(0.93, 0.96, 1, flash * 0.30))
                            glint.addColorStop(0.32, warm ? Qt.rgba(1, 0.80, 0.49, flash * 0.30)
                                                          : Qt.rgba(0.76, 0.86, 1, flash * 0.13))
                            glint.addColorStop(1, Qt.rgba(0.63, 0.76, 1, 0))
                            ctx.scale(1, 0.10)
                            ctx.fillStyle = glint
                            ctx.fillRect(-unit * 0.29, -unit * 0.29, unit * 0.58, unit * 0.58)
                            ctx.restore()
                        }

                        if (rainTime >= 0) {
                            ctx.save()
                            clipWeatherPanes(ctx, w, h, frame, mullion, sill, divider)
                            paintWindowRain(ctx, w, h, unit, rainTime, flash)
                            ctx.restore()
                        }

                        if (elfAge >= 0) {
                            ctx.save()
                            clipWeatherPanes(ctx, w, h, frame, mullion, sill, divider)
                            ChristmasFarm.paintPeekingElf(ctx, w * 0.17, h - sill, unit / 650, elfAge)
                            ctx.restore()
                        }

                        const jamb = ctx.createLinearGradient(0, 0, frame, frame)
                        jamb.addColorStop(0, "#211916")
                        jamb.addColorStop(0.66, "#30241f")
                        jamb.addColorStop(1, "#171311")
                        ctx.fillStyle = jamb
                        ctx.fillRect(0, 0, w, frame)
                        ctx.fillRect(0, frame, frame, h - frame)
                        ctx.fillRect(w - frame, frame, frame, h - frame)
                        ctx.fillRect(0, h - sill, w, sill)

                        // Slim sash bars leave the farmhouse and horizon in view.
                        const vertical = ctx.createLinearGradient(w / 2 - mullion / 2, 0, w / 2 + mullion / 2, 0)
                        vertical.addColorStop(0, "#171312")
                        vertical.addColorStop(0.32, "#44332a")
                        vertical.addColorStop(1, "#201815")
                        ctx.fillStyle = vertical
                        ctx.fillRect(w / 2 - mullion / 2, frame, mullion, h - frame - sill)
                        const sash = ctx.createLinearGradient(0, divider - mullion / 2, 0, divider + mullion / 2)
                        sash.addColorStop(0, "#49382e")
                        sash.addColorStop(1, "#191411")
                        ctx.fillStyle = sash
                        ctx.fillRect(frame, divider - mullion / 2, w - frame * 2, mullion)

                        ctx.strokeStyle = "#594438"
                        ctx.lineWidth = Math.max(1, unit * 0.002)
                        ctx.strokeRect(frame - 1, frame - 1, w - frame * 2 + 2, h - frame - sill + 2)
                        ctx.fillStyle = "#513d30"
                        ctx.fillRect(0, h - sill, w, Math.max(2, sill * 0.13))
                    }

                    function paintRainbowRain(ctx, w, h, spectrum) {
                        const sky = ctx.createLinearGradient(0, 0, 0, h)
                        sky.addColorStop(0, "#496a8b")
                        sky.addColorStop(0.56, "#91adbc")
                        sky.addColorStop(1, "#c7c9ac")
                        ctx.fillStyle = sky
                        ctx.fillRect(0, 0, w, h)

                        const radius = Math.min(h * 0.66, w * 0.41)
                        const colors = [[0.88, 0.34, 0.34], [0.97, 0.59, 0.33], [0.98, 0.83, 0.42],
                                        [0.47, 0.80, 0.48], [0.35, 0.68, 0.84], [0.38, 0.49, 0.81],
                                        [0.62, 0.46, 0.76]]
                        const age = Math.max(0, Date.now() - lastRainPulse)
                        const pulse = Math.min(1, age / 520)
                        const spread = Math.sin(pulse * Math.PI / 2) * h * 0.115
                        ctx.lineWidth = Math.max(1, radius * 0.025)
                        for (let pass = 0; pass < 2; pass++) {
                            const opacity = pass === 0 ? 0.48 : (1 - pulse) * 0.57
                            if (opacity <= 0)
                                continue
                            for (let i = 0; i < colors.length; i++) {
                                const color = colors[i]
                                const lift = pass === 0 ? 0 : spread
                                ctx.beginPath()
                                ctx.arc(w * 0.51, h * 0.94 - lift * 0.46,
                                        radius * (1 - i * 0.026) + lift, Math.PI, Math.PI * 2)
                                ctx.strokeStyle = Qt.rgba(color[0], color[1], color[2], opacity)
                                ctx.stroke()
                            }
                        }

                        // Leave clear gaps so each cloud has its own silhouette.
                        const clouds = [[0.12, 0.25, 0.76], [0.34, 0.14, 0.79], [0.65, 0.22, 1],
                                        [0.89, 0.15, 0.66], [0.17, 0.47, 0.66], [0.87, 0.44, 0.80]]
                        const size = Math.min(h, w * 0.74)
                        for (let i = 0; i < clouds.length; i++) {
                            const cloud = clouds[i]
                            const drift = Math.sin(phase * 0.16 + i * 1.4) * w * 0.023
                            ctx.save()
                            ctx.translate(cloud[0] * w + drift, cloud[1] * h)
                            ctx.scale(size * cloud[2], size * cloud[2])
                            const billow = ctx.createLinearGradient(0, -0.105, 0, 0.051)
                            billow.addColorStop(0, "#fffdf1")
                            billow.addColorStop(0.52, "#e4ebea")
                            billow.addColorStop(1, "#8c9eac")
                            ctx.beginPath()
                            ctx.moveTo(-0.171, 0.029)
                            ctx.bezierCurveTo(-0.163, -0.014, -0.128, -0.054, -0.094, -0.039)
                            ctx.bezierCurveTo(-0.081, -0.075, -0.052, -0.10, -0.024, -0.08)
                            ctx.bezierCurveTo(0.005, -0.124, 0.060, -0.111, 0.078, -0.063)
                            ctx.bezierCurveTo(0.118, -0.077, 0.151, -0.048, 0.151, -0.015)
                            ctx.quadraticCurveTo(0.187, -0.015, 0.177, 0.024)
                            ctx.bezierCurveTo(0.121, 0.048, -0.112, 0.047, -0.171, 0.029)
                            ctx.closePath()
                            ctx.fillStyle = billow
                            ctx.fill()
                            ctx.beginPath()
                            ctx.moveTo(-0.129, -0.031)
                            ctx.quadraticCurveTo(-0.110, -0.051, -0.091, -0.037)
                            ctx.bezierCurveTo(-0.079, -0.071, -0.051, -0.089, -0.024, -0.077)
                            ctx.bezierCurveTo(0.010, -0.115, 0.053, -0.101, 0.076, -0.061)
                            ctx.strokeStyle = Qt.rgba(1, 0.99, 0.95, 0.53)
                            ctx.lineWidth = 0.002
                            ctx.stroke()
                            ctx.restore()
                        }

                        paintFarm(ctx, w, h, 0.92, true, 0)
                        ctx.lineWidth = 0.8
                        for (let i = 0; i < 80; i++) {
                            const layer = (i % 6) / 5
                            const fall = (i * 0.618 + rainTravel * (0.31 + layer * 0.59)) % 1
                            const x = w * ((i * 0.371 + fall * 0.10) % 1)
                            const y = h * (fall * 1.14 - 0.12)
                            const length = h * (0.018 + layer * 0.029 + spectrum[21 + i % 40] * 0.031)
                            ctx.beginPath()
                            ctx.moveTo(x, y)
                            ctx.lineTo(x + length * 0.24, y + length)
                            ctx.strokeStyle = Qt.rgba(0.87, 0.96, 1, 0.16 + layer * 0.20)
                            ctx.stroke()
                        }
                    }

                    function paintDistantDolphins(ctx, w, h, horizon) {
                        const unit = Math.min(w, h)
                        for (let i = 0; i < 3; i++) {
                            const cycle = (rainTravel * 0.18 + 0.035 + i * 0.16) % 1
                            const duration = 0.25
                            const progress = Math.min(1, cycle / duration)
                            const splash = Math.max(0, (cycle - duration) / 0.11)
                            const waterline = horizon + h * (0.105 + i * 0.027)
                            const x = w * (0.42 + i * 0.095 + progress * 0.18)
                            const scale = unit * (0.061 + i * 0.008)
                            if (cycle < duration) {
                                const lift = h * (0.063 + i * 0.011)
                                const y = waterline - 4 * progress * (1 - progress) * lift
                                const angle = Math.atan2(4 * lift * (2 * progress - 1), w * 0.18)
                                ctx.save()
                                ctx.beginPath()
                                ctx.rect(0, 0, w, waterline)
                                ctx.clip()
                                ctx.translate(x, y)
                                ctx.rotate(angle)
                                ctx.scale(scale, scale)
                                ctx.beginPath()
                                ctx.moveTo(-0.62, 0.029)
                                ctx.quadraticCurveTo(-0.40, -0.002, -0.22, -0.105)
                                ctx.quadraticCurveTo(-0.14, -0.16, -0.051, -0.171)
                                ctx.quadraticCurveTo(-0.055, -0.27, -0.15, -0.32)
                                ctx.quadraticCurveTo(-0.015, -0.30, 0.057, -0.177)
                                ctx.bezierCurveTo(0.235, -0.184, 0.36, -0.132, 0.39, -0.058)
                                ctx.lineTo(0.53, -0.022)
                                ctx.quadraticCurveTo(0.563, 0.012, 0.49, 0.018)
                                ctx.lineTo(0.36, 0.001)
                                ctx.quadraticCurveTo(0.263, 0.070, 0.175, 0.071)
                                ctx.quadraticCurveTo(0.12, 0.194, -0.028, 0.19)
                                ctx.lineTo(0.052, 0.087)
                                ctx.quadraticCurveTo(-0.24, 0.119, -0.51, 0.06)
                                ctx.quadraticCurveTo(-0.59, 0.144, -0.70, 0.139)
                                ctx.quadraticCurveTo(-0.632, 0.086, -0.62, 0.029)
                                ctx.quadraticCurveTo(-0.666, -0.046, -0.73, -0.061)
                                ctx.quadraticCurveTo(-0.652, -0.093, -0.62, 0.029)
                                ctx.closePath()
                                ctx.fillStyle = "#192435"
                                ctx.fill()
                                ctx.strokeStyle = "#626a80"
                                ctx.lineWidth = 0.023
                                ctx.stroke()
                                ctx.restore()
                            } else if (splash < 1) {
                                const wake = scale * (0.22 + splash * 0.82)
                                ctx.beginPath()
                                ctx.ellipse(x - wake, waterline - wake * 0.12, wake * 2, wake * 0.24)
                                ctx.lineWidth = 1.2
                                ctx.strokeStyle = Qt.rgba(0.76, 0.81, 0.89, (1 - splash) * 0.50)
                                ctx.stroke()
                                const spray = scale * Math.sin(splash * Math.PI) * 0.47
                                ctx.beginPath()
                                ctx.moveTo(x - wake * 0.15, waterline)
                                ctx.quadraticCurveTo(x - wake * 0.32, waterline - spray, x - wake * 0.52, waterline)
                                ctx.moveTo(x + wake * 0.09, waterline)
                                ctx.quadraticCurveTo(x + wake * 0.29, waterline - spray * 0.72,
                                                     x + wake * 0.45, waterline)
                                ctx.stroke()
                            }
                        }
                    }

                    function paintMidnightLighthouse(ctx, w, h, spectrum, rotation) {
                        const horizon = h * 0.55
                        const unit = Math.min(w, h)
                        const sky = ctx.createLinearGradient(0, 0, 0, horizon)
                        sky.addColorStop(0, "#101426")
                        sky.addColorStop(0.64, "#35364f")
                        sky.addColorStop(1, "#767189")
                        ctx.fillStyle = sky
                        ctx.fillRect(0, 0, w, horizon)

                        const moonX = w * 0.69, moonY = h * 0.23
                        const moonRadius = unit * 0.087
                        const beatAge = Math.max(0, Date.now() - lastRainPulse)
                        const moonBeat = win.moonPulse ? Math.exp(-beatAge / 270) : 0
                        const hue = ink(rainTravel * 38, 1)
                        const tint = moonBeat * 0.70
                        const red = 0.933 + (hue.r - 0.933) * tint
                        const green = 0.894 + (hue.g - 0.894) * tint
                        const blue = 0.796 + (hue.b - 0.796) * tint
                        const halo = ctx.createRadialGradient(moonX, moonY, moonRadius * 0.5,
                                                              moonX, moonY, moonRadius * 3.2)
                        halo.addColorStop(0, Qt.rgba(red, green, blue, 0.45 + moonBeat * 0.15))
                        halo.addColorStop(1, Qt.rgba(0.79, 0.79, 0.88, 0))
                        ctx.fillStyle = halo
                        ctx.fillRect(0, 0, w, horizon)
                        ctx.beginPath()
                        ctx.arc(moonX, moonY, moonRadius, 0, Math.PI * 2)
                        ctx.fillStyle = Qt.rgba(red, green, blue, 1)
                        ctx.fill()
                        if (moonBeat > 0.015) {
                            // The limb stays circular as the terminator sweeps across the disc.
                            const shadow = moonBeat * (0.60 + 0.15 * Math.sin(rainTravel * 1.82))
                            const edge = moonX + moonRadius * (2 * shadow - 1) * 4 / 3
                            ctx.save()
                            ctx.clip()
                            ctx.beginPath()
                            ctx.arc(moonX, moonY, moonRadius, -Math.PI / 2, Math.PI / 2, true)
                            ctx.bezierCurveTo(edge, moonY + moonRadius, edge, moonY - moonRadius,
                                              moonX, moonY - moonRadius)
                            ctx.closePath()
                            const dusk = ctx.createLinearGradient(moonX - moonRadius, 0, moonX + moonRadius, 0)
                            dusk.addColorStop(0, "#22273b")
                            dusk.addColorStop(1, "#4c5267")
                            ctx.fillStyle = dusk
                            ctx.fill()
                            ctx.restore()
                        }
                        const seconds = Math.max(0, (Date.now() - nightSceneStart) / 1000)
                        for (let i = 0; i < 67; i++) {
                            const x = w * ((i * 149 + 54) % 431) / 431
                            const y = h * (0.035 + ((i * 71 + 13) % 101) / 292)
                            if (Math.hypot(x - moonX, y - moonY) < moonRadius * 1.24)
                                continue
                            const twinkle = 0.5 + 0.5 * Math.sin(seconds * (1.16 + i % 7 * 0.31) + i * 2.4)
                            const bright = i % 11 === 0
                            const opacity = (bright ? 0.30 : 0.13) + twinkle * (bright ? 0.64 : 0.35)
                            ctx.fillStyle = Qt.rgba(0.89, 0.91, 1, opacity)
                            const dot = bright ? 1.6 + twinkle * 0.45 : 0.7 + twinkle * 0.40
                            ctx.fillRect(x - dot / 2, y - dot / 2, dot, dot)
                            if (bright && twinkle > 0.70) {
                                const ray = (1 + twinkle * 2.2) * Math.max(1, unit / 720)
                                ctx.fillStyle = Qt.rgba(0.81, 0.87, 1, (twinkle - 0.70) * 1.5)
                                ctx.fillRect(x - ray, y - 0.45, ray * 2, 0.9)
                                ctx.fillRect(x - 0.45, y - ray, 0.9, ray * 2)
                            }
                        }

                        const interval = 13
                        const meteorAge = (seconds + interval - 1.5) % interval
                        if (meteorAge < 1.05) {
                            const pass = Math.floor((seconds + interval - 1.5) / interval)
                            const progress = meteorAge / 1.05
                            const x = w * (0.13 + pass % 3 * 0.076 + progress * 0.33)
                            const y = h * (0.056 + pass % 2 * 0.043 + progress * 0.17)
                            const length = w * (0.04 + Math.sin(progress * Math.PI) * 0.14)
                            const tailX = x - length, tailY = y - length * h * 0.52 / w
                            const opacity = Math.sin(progress * Math.PI) * 0.92
                            const trail = ctx.createLinearGradient(tailX, tailY, x, y)
                            trail.addColorStop(0, Qt.rgba(0.59, 0.68, 1, 0))
                            trail.addColorStop(0.74, Qt.rgba(0.67, 0.80, 1, opacity * 0.39))
                            trail.addColorStop(1, Qt.rgba(1, 0.95, 0.80, opacity))
                            ctx.beginPath()
                            ctx.moveTo(tailX, tailY)
                            ctx.lineTo(x, y)
                            ctx.lineCap = "round"
                            ctx.strokeStyle = trail
                            ctx.lineWidth = Math.max(1.2, unit * 0.003)
                            ctx.stroke()
                            ctx.fillStyle = Qt.rgba(1, 0.97, 0.84, opacity)
                            ctx.beginPath()
                            ctx.arc(x, y, Math.max(1, unit * 0.0025), 0, Math.PI * 2)
                            ctx.fill()
                        }

                        // Layered ridges leave a valley beneath the moon.
                        const ridges = [
                            [[0, 0.43], [0.06, 0.39], [0.12, 0.405], [0.22, 0.285], [0.28, 0.34],
                             [0.34, 0.30], [0.43, 0.397], [0.49, 0.377], [0.59, 0.465], [0.69, 0.502],
                             [0.76, 0.468], [0.87, 0.325], [0.92, 0.381], [0.96, 0.355], [1, 0.402]],
                            [[0, 0.49], [0.075, 0.453], [0.15, 0.477], [0.245, 0.392], [0.30, 0.44],
                             [0.35, 0.425], [0.45, 0.501], [0.55, 0.485], [0.64, 0.52], [0.73, 0.53],
                             [0.81, 0.494], [0.895, 0.422], [0.95, 0.457], [1, 0.435]]
                        ]
                        const foothill = horizon + h * 0.012
                        for (let layer = 0; layer < ridges.length; layer++) {
                            const ridge = ridges[layer]
                            ctx.beginPath()
                            for (let i = 0; i < ridge.length; i++)
                                vertex(ctx, i, ridge[i][0] * w, ridge[i][1] * h)
                            ctx.lineTo(w, foothill)
                            ctx.lineTo(0, foothill)
                            ctx.closePath()
                            const rock = ctx.createLinearGradient(0, h * 0.29, 0, foothill)
                            rock.addColorStop(0, layer === 0 ? "#5f6177" : "#3e475e")
                            rock.addColorStop(1, layer === 0 ? "#3b4057" : "#202a3d")
                            ctx.fillStyle = rock
                            ctx.fill()

                            ctx.fillStyle = layer === 0 ? "#40455f" : "#273248"
                            for (const peak of layer === 0 ? [3, 5, 11] : [3, 11]) {
                                const summit = ridge[peak], shoulder = ridge[peak + 1]
                                const spread = shoulder[0] - summit[0]
                                ctx.beginPath()
                                ctx.moveTo(summit[0] * w, summit[1] * h)
                                ctx.lineTo(shoulder[0] * w, shoulder[1] * h)
                                ctx.lineTo((shoulder[0] + spread * 0.52) * w, foothill)
                                ctx.lineTo((summit[0] + spread * 0.12) * w, foothill - h * 0.022)
                                ctx.lineTo((summit[0] + spread * 0.35) * w, (summit[1] + 0.052) * h)
                                ctx.closePath()
                                ctx.fill()
                            }
                        }

                        const water = ctx.createLinearGradient(0, horizon, 0, h)
                        water.addColorStop(0, "#45455e")
                        water.addColorStop(0.51, "#242c43")
                        water.addColorStop(1, "#121a2a")
                        ctx.fillStyle = water
                        ctx.fillRect(0, horizon + h * 0.012, w, h - horizon)

                        for (let i = 0; i < 44; i++) {
                            const depth = i / 44
                            const spread = w * (0.018 + depth * 0.070)
                            const wave = Math.sin(phase * 0.92 + i * 1.7)
                            const x = moonX + wave * spread * 0.54
                            const y = horizon + h * (0.018 + 0.43 * depth)
                            const length = spread * (0.31 + (i * 19 % 7) * 0.105)
                            ctx.fillStyle = Qt.rgba(red * 0.965, green * 0.962, blue * 0.93,
                                                    (1 - depth) * (0.14 + spectrum[i] * 0.26))
                            ctx.fillRect(x - length / 2, y, length, 1 + depth * 2)
                        }

                        paintDistantDolphins(ctx, w, h, horizon)

                        const pulse = Math.min(1, Math.max(0, Date.now() - lastRainPulse) / 920)
                        const pointX = w * 0.27, pointY = h * 0.76
                        const towerW = unit * 0.084, towerH = unit * 0.25
                        const lampY = pointY - towerH
                        // Project a rotating horizontal beam into the lighthouse view.
                        const heading = Math.sin(rotation)
                        const depth = Math.cos(rotation)
                        const facingView = Math.max(0, -depth)
                        const perspective = 1 / (1 + depth * 0.43)
                        const beamEndX = pointX + heading * w * 0.64 * perspective
                        const beamEndY = horizon + (lampY - horizon) * perspective

                        const reflectionX = pointX + heading * w * 0.43
                        for (let i = 0; i < 17; i++) {
                            const distance = i / 17
                            const y = horizon + h * (0.045 + distance * 0.33)
                            const scatter = Math.sin(phase + i * 1.81) * unit * 0.031
                            const length = unit * (0.022 + distance * 0.22) * (0.65 + facingView * 0.80)
                            const opacity = (0.04 + facingView * 0.21) * (1 - distance * 0.87)
                            ctx.fillStyle = Qt.rgba(1, 0.82, 0.54, opacity)
                            const x = pointX + (reflectionX - pointX) * (0.36 + distance * 0.64)
                            ctx.fillRect(x + scatter - length / 2, y, length, 1 + distance * 2)
                        }

                        if (Math.abs(heading) > 0.025) {
                            const endWidth = unit * perspective * (0.023 + Math.abs(depth) * 0.058)
                            const endHeight = unit * perspective * 0.067
                            const endCapX = beamEndX + Math.sign(heading) * endWidth
                            const beam = ctx.createLinearGradient(pointX, lampY, beamEndX, beamEndY)
                            beam.addColorStop(0, Qt.rgba(1, 0.86, 0.60, 0.37 + facingView * 0.29))
                            beam.addColorStop(0.49, Qt.rgba(1, 0.85, 0.62, 0.12 + facingView * 0.24))
                            beam.addColorStop(1, Qt.rgba(0.91, 0.83, 0.67, 0))
                            ctx.beginPath()
                            ctx.moveTo(pointX, lampY - towerW * 0.09)
                            ctx.quadraticCurveTo(beamEndX - heading * endWidth, beamEndY - endHeight,
                                                 beamEndX, beamEndY - endHeight)
                            ctx.bezierCurveTo(endCapX, beamEndY - endHeight,
                                              endCapX, beamEndY + endHeight,
                                              beamEndX, beamEndY + endHeight)
                            ctx.quadraticCurveTo(beamEndX - heading * endWidth, beamEndY + endHeight,
                                                 pointX, lampY + towerW * 0.09)
                            ctx.closePath()
                            ctx.fillStyle = beam
                            ctx.fill()
                        }

                        if (facingView > 0.22) {
                            const strength = Math.pow(facingView, 4)
                            const glowRadius = unit * (0.075 + strength * 0.15)
                            const glow = ctx.createRadialGradient(pointX, lampY, 0, pointX, lampY, glowRadius)
                            glow.addColorStop(0, Qt.rgba(1, 0.93, 0.73, strength * 0.64))
                            glow.addColorStop(0.38, Qt.rgba(1, 0.85, 0.60, strength * 0.27))
                            glow.addColorStop(1, Qt.rgba(1, 0.82, 0.54, 0))
                            ctx.fillStyle = glow
                            ctx.fillRect(pointX - glowRadius, lampY - glowRadius, glowRadius * 2, glowRadius * 2)
                        }

                        if (pulse < 1) {
                            for (let swell = 0; swell < 3; swell++) {
                                const progress = pulse - swell * 0.15
                                if (progress < 0)
                                    continue
                                const radius = w * (0.042 + progress * 0.19)
                                const y = pointY + h * (0.07 + progress * 0.15)
                                ctx.beginPath()
                                ctx.moveTo(pointX - radius, y - h * 0.025)
                                ctx.bezierCurveTo(pointX - radius * 0.4, y + radius * 0.23,
                                                  pointX + radius * 0.7, y + radius * 0.05,
                                                  pointX + radius, y - h * 0.025)
                                ctx.lineWidth = 1.4 + (1 - progress) * 1.8
                                ctx.strokeStyle = ink(33 + swell * 7, (1 - progress) * 0.48)
                                ctx.stroke()
                            }
                        }

                        ctx.beginPath()
                        ctx.moveTo(0, h * 0.81)
                        ctx.lineTo(w * 0.064, h * 0.802)
                        ctx.lineTo(w * 0.106, h * 0.776)
                        ctx.lineTo(w * 0.162, h * 0.768)
                        ctx.lineTo(w * 0.210, h * 0.749)
                        ctx.lineTo(pointX + towerW * 0.72, pointY - h * 0.018)
                        ctx.lineTo(w * 0.337, h * 0.789)
                        ctx.lineTo(w * 0.351, h * 0.806)
                        ctx.lineTo(w * 0.39, h * 0.81)
                        ctx.lineTo(w * 0.365, h * 0.842)
                        ctx.lineTo(w * 0.309, h * 0.856)
                        ctx.lineTo(w * 0.24, h * 0.87)
                        ctx.lineTo(w * 0.14, h * 0.88)
                        ctx.lineTo(0, h * 0.94)
                        ctx.closePath()

                        const rock = ctx.createLinearGradient(0, h * 0.74, 0, h * 0.92)
                        rock.addColorStop(0, "#485365")
                        rock.addColorStop(0.43, "#2e3847")
                        rock.addColorStop(1, "#101722")
                        ctx.fillStyle = rock
                        ctx.fill()
                        ctx.save()
                        ctx.clip()
                        const facets = [
                            ["#454d59", [[0, .818], [.107, .772], [.143, .797], [.095, .827], [0, .855]]],
                            ["#555967", [[.105, .775], [.214, .749], [.246, .762], [.192, .792], [.143, .797]]],
                            ["#414955", [[.214, .749], [.306, .741], [.339, .788], [.276, .786], [.246, .762]]],
                            ["#242d3b", [[.143, .797], [.192, .792], [.177, .828], [.114, .853], [.095, .827]]],
                            ["#394350", [[.193, .792], [.246, .762], [.276, .786], [.249, .823], [.177, .828]]],
                            ["#515963", [[.276, .786], [.339, .788], [.351, .807], [.310, .821], [.249, .823]]],
                            ["#26313c", [[.249, .823], [.310, .821], [.390, .810], [.362, .849], [.289, .866], [.236, .851]]],
                            ["#202935", [[0, .855], [.095, .827], [.114, .853], [.076, .897], [0, .916]]],
                            ["#191f2b", [[.114, .853], [.177, .828], [.249, .823], [.236, .851], [.184, .875], [.076, .897]]]
                        ]
                        for (const [color, face] of facets) {
                            ctx.beginPath()
                            for (let i = 0; i < face.length; i++)
                                vertex(ctx, i, w * face[i][0], h * face[i][1])
                            ctx.closePath()
                            ctx.fillStyle = color
                            ctx.fill()
                        }

                        ctx.beginPath()
                        ctx.moveTo(0, h * 0.850)
                        ctx.lineTo(w * 0.089, h * 0.824)
                        ctx.lineTo(w * 0.145, h * 0.817)
                        ctx.lineTo(w * 0.188, h * 0.797)
                        ctx.moveTo(w * 0.118, h * 0.863)
                        ctx.lineTo(w * 0.178, h * 0.839)
                        ctx.lineTo(w * 0.244, h * 0.834)
                        ctx.lineTo(w * 0.295, h * 0.810)
                        ctx.lineTo(w * 0.347, h * 0.812)
                        ctx.moveTo(w * 0.243, h * 0.862)
                        ctx.lineTo(w * 0.280, h * 0.846)
                        ctx.lineTo(w * 0.330, h * 0.841)
                        ctx.strokeStyle = Qt.rgba(0.66, 0.70, 0.77, 0.23 + facingView * 0.17)
                        ctx.lineWidth = 1.2
                        ctx.stroke()
                        ctx.restore()

                        const wash = (1 - pulse) * 0.48
                        ctx.beginPath()
                        ctx.moveTo(w * 0.10, h * 0.904)
                        ctx.quadraticCurveTo(w * 0.168, h * 0.872, w * 0.237, h * 0.880)
                        ctx.moveTo(w * 0.308, h * 0.864)
                        ctx.quadraticCurveTo(w * 0.377, h * 0.851, w * 0.392, h * 0.823)
                        ctx.strokeStyle = Qt.rgba(0.65, 0.78, 0.88, 0.19 + wash)
                        ctx.stroke()

                        ctx.save()
                        ctx.translate(pointX, pointY)
                        const wall = ctx.createLinearGradient(-towerW / 2, 0, towerW / 2, 0)
                        wall.addColorStop(0, "#3c3b44")
                        wall.addColorStop(0.6, "#a19a85")
                        wall.addColorStop(1, "#555661")
                        ctx.beginPath()
                        ctx.moveTo(-towerW * 0.51, 0)
                        ctx.lineTo(-towerW * 0.31, -towerH)
                        ctx.lineTo(towerW * 0.31, -towerH)
                        ctx.lineTo(towerW * 0.51, 0)
                        ctx.closePath()
                        ctx.fillStyle = wall
                        ctx.fill()
                        ctx.save()
                        ctx.clip()
                        ctx.fillStyle = "#62434a"
                        ctx.fillRect(-towerW, -towerH * 0.65, 2 * towerW, towerH * 0.18)
                        ctx.fillStyle = "#242832"
                        ctx.fillRect(-towerW * 0.12, -towerH * 0.28, towerW * 0.24, towerH * 0.29)
                        ctx.restore()
                        ctx.fillStyle = "#222836"
                        ctx.fillRect(-towerW * 0.55, -towerH * 0.97, towerW * 1.10, towerH * 0.055)
                        ctx.fillStyle = "#ffe5a0"
                        ctx.fillRect(-towerW * 0.29, -towerH * 1.09, towerW * 0.58, towerH * 0.13)
                        ctx.fillStyle = "#564838"
                        ctx.fillRect(-towerW * 0.045, -towerH * 1.09, towerW * 0.09, towerH * 0.13)
                        ctx.beginPath()
                        ctx.moveTo(-towerW * 0.42, -towerH * 1.08)
                        ctx.lineTo(0, -towerH * 1.23)
                        ctx.lineTo(towerW * 0.42, -towerH * 1.08)
                        ctx.closePath()
                        ctx.fillStyle = "#202733"
                        ctx.fill()
                        ctx.restore()
                    }

                    function advanceBlast(spectrum, level) {
                        const now = Date.now()
                        const bass = Math.max(spectrum[3], spectrum[8], spectrum[13]) * level
                        if (now - blastStart > 12000 && bass > Math.max(0.10, blastBass + 0.062)) {
                            blastStart = now
                            blastWhiteout.restart()
                        }
                        blastBass += (bass - blastBass) * 0.12
                    }

                    function paintAftershockGround(ctx, w, h, x, horizon, contactY, light) {
                        const acreage = ctx.createLinearGradient(0, horizon, 0, h)
                        acreage.addColorStop(0, "#4d3a39")
                        acreage.addColorStop(0.41, "#392e33")
                        acreage.addColorStop(1, "#1e1d29")
                        ctx.fillStyle = acreage
                        ctx.fillRect(0, horizon, w, h - horizon)

                        ctx.beginPath()
                        ctx.moveTo(0, horizon + h * 0.036)
                        ctx.lineTo(0, horizon - h * 0.043)
                        ctx.lineTo(w * 0.08, horizon - h * 0.067)
                        ctx.lineTo(w * 0.19, horizon - h * 0.041)
                        ctx.lineTo(w * 0.27, horizon - h * 0.057)
                        ctx.lineTo(w * 0.39, horizon - h * 0.011)
                        ctx.lineTo(w * 0.54, horizon + h * 0.007)
                        ctx.lineTo(w * 0.65, horizon - h * 0.032)
                        ctx.lineTo(w * 0.79, horizon - h * 0.040)
                        ctx.lineTo(w * 0.88, horizon - h * 0.061)
                        ctx.lineTo(w, horizon - h * 0.029)
                        ctx.lineTo(w, horizon + h * 0.02)
                        ctx.closePath()
                        ctx.fillStyle = "#382e3a"
                        ctx.fill()

                        ctx.save()
                        ctx.beginPath()
                        ctx.rect(0, horizon, w, h - horizon)
                        ctx.clip()
                        ctx.translate(x, contactY)
                        ctx.scale(1, 0.23)
                        const radius = Math.min(w, h) * 0.67
                        const firelight = ctx.createRadialGradient(0, 0, 0, 0, 0, radius)
                        firelight.addColorStop(0, Qt.rgba(1, 0.73, 0.40, light * 0.66))
                        firelight.addColorStop(0.43, Qt.rgba(0.88, 0.41, 0.25, light * 0.32))
                        firelight.addColorStop(1, Qt.rgba(0.82, 0.36, 0.31, 0))
                        ctx.fillStyle = firelight
                        ctx.fillRect(-radius, -radius, radius * 2, radius * 2)
                        ctx.restore()

                        for (let i = 0; i < 13; i++) {
                            const start = w * (0.10 + i * 0.064)
                            const end = w * (i * 0.12 - 0.27)
                            ctx.beginPath()
                            ctx.moveTo(x + (start - x) * 0.35, horizon + h * 0.025)
                            ctx.quadraticCurveTo(start, h * 0.79, end, h)
                            ctx.strokeStyle = Qt.rgba(0.70, 0.50, 0.43, 0.12 + light * 0.18)
                            ctx.lineWidth = 1 + (i % 3) * 0.46
                            ctx.stroke()
                        }
                        for (let i = 0; i < 42; i++) {
                            const px = w * ((i * 131 + 31) % 239) / 239
                            const y = horizon + h * (0.036 + ((i * 73) % 97) / 412)
                            const length = w * (0.003 + i % 9 * 0.0015)
                            ctx.fillStyle = Qt.rgba(0.14, 0.11, 0.15, 0.36)
                            ctx.fillRect(px, y, length, 1 + i % 3)
                        }

                        // The approach curves around the field before narrowing at the skyline.
                        const roadX = t => x + w * (0.075 * t - 0.105 * Math.sin(t * Math.PI))
                        const roadY = t => contactY + (h - contactY) * t
                        const halfWidth = t => w * (0.004 + 0.082 * Math.pow(t, 1.42))
                        ctx.beginPath()
                        for (let i = 0; i <= 24; i++) {
                            const t = i / 24
                            vertex(ctx, i, roadX(t) - halfWidth(t), roadY(t))
                        }
                        for (let i = 24; i >= 0; i--) {
                            const t = i / 24
                            ctx.lineTo(roadX(t) + halfWidth(t), roadY(t))
                        }
                        ctx.closePath()
                        const asphalt = ctx.createLinearGradient(0, contactY, 0, h)
                        asphalt.addColorStop(0, "#44383d")
                        asphalt.addColorStop(1, "#25232e")
                        ctx.fillStyle = asphalt
                        ctx.fill()
                        ctx.lineWidth = 1.2
                        ctx.strokeStyle = Qt.rgba(0.65, 0.52, 0.46, 0.28 + light * 0.19)
                        ctx.stroke()

                        for (let i = 1; i < 11; i++) {
                            const begin = Math.pow(i / 11, 1.7)
                            const end = Math.pow((i + 0.42) / 11, 1.7)
                            ctx.beginPath()
                            ctx.moveTo(roadX(begin), roadY(begin))
                            ctx.lineTo(roadX(end), roadY(end))
                            ctx.lineWidth = 0.45 + begin * 1.65
                            ctx.strokeStyle = Qt.rgba(0.91, 0.74, 0.52, 0.24 + light * 0.19)
                            ctx.stroke()
                        }
                    }

                    function paintBlastCloudDeck(ctx, w, h, center, age, flash) {
                        const gap = age >= 0 ? 1 - Math.exp(-age * 3.6) : 0
                        const haze = Math.max(0, 1 - Math.max(0, age) / 7)
                        for (let layer = 0; layer < 2; layer++) {
                            for (let i = 0; i < 8; i++) {
                                const origin = w * (-0.12 + i * 0.17 + layer * 0.059)
                                const direction = origin < center ? -1 : 1
                                const distance = Math.abs(origin - center) / w
                                const push = gap * Math.max(0.04, 0.28 - distance * 0.32)
                                const x = origin + direction * w * push
                                const y = h * (0.24 + layer * 0.11 + Math.sin(i * 1.8 + layer) * 0.047
                                               - gap * (0.031 + layer * 0.018))
                                const cloudW = w * (0.16 + (i % 3) * 0.026)
                                const cloudH = h * (0.076 + (i * 11 % 7) * 0.011)
                                const light = (flash * 0.74 + gap * haze * 0.19)
                                              * Math.exp(-Math.abs(x - center) / (w * 0.33))
                                ctx.save()
                                ctx.translate(x, y)
                                ctx.scale(cloudW, cloudH)
                                const body = ctx.createLinearGradient(0, -0.78, 0, 0.65)
                                body.addColorStop(0, Qt.rgba(0.23 + light * 0.32, 0.21 + light * 0.17,
                                                             0.32 + light * 0.12, 0.79))
                                body.addColorStop(0.62, Qt.rgba(0.13 + light * 0.56, 0.12 + light * 0.27,
                                                                0.21 + light * 0.24, 0.85))
                                body.addColorStop(1, Qt.rgba(0.22, 0.17, 0.28, 0))
                                ctx.beginPath()
                                ctx.moveTo(-1, 0.24)
                                ctx.bezierCurveTo(-0.84, -0.16, -0.64, -0.43, -0.46, -0.32)
                                ctx.bezierCurveTo(-0.31, -0.70, -0.09, -0.64, 0.05, -0.49)
                                ctx.bezierCurveTo(0.26, -0.66, 0.49, -0.47, 0.55, -0.20)
                                ctx.quadraticCurveTo(0.81, -0.34, 1, 0.17)
                                ctx.quadraticCurveTo(0.62, 0.57, 0.19, 0.48)
                                ctx.quadraticCurveTo(-0.48, 0.66, -1, 0.24)
                                ctx.closePath()
                                ctx.fillStyle = body
                                ctx.fill()
                                ctx.restore()
                            }
                        }
                    }

                    function paintCityBuilding(ctx, width, height, code, light, power) {
                        const side = width * 0.23
                        ctx.fillStyle = Qt.rgba(0.13 + light * 0.16, 0.12 + light * 0.08,
                                                0.17 + light * 0.04, 1)
                        ctx.fillRect(0, -height, width, height)
                        ctx.beginPath()
                        ctx.moveTo(width, -height)
                        ctx.lineTo(width + side, -height - side * 0.48)
                        ctx.lineTo(width + side, -side * 0.48)
                        ctx.lineTo(width, 0)
                        ctx.closePath()
                        ctx.fillStyle = "#231f2b"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(0, -height)
                        ctx.lineTo(side, -height - side * 0.48)
                        ctx.lineTo(width + side, -height - side * 0.48)
                        ctx.lineTo(width, -height)
                        ctx.closePath()
                        ctx.fillStyle = Qt.rgba(0.25 + light * 0.28, 0.20 + light * 0.13,
                                                0.25 + light * 0.07, 1)
                        ctx.fill()
                        ctx.fillStyle = Qt.rgba(0.93, 0.70, 0.46, power * 0.58)
                        for (let floor = 0; floor < 5; floor++) {
                            for (let column = 0; column < 2; column++) {
                                if ((floor * 3 + column + code * 7) % 5 < 2)
                                    continue
                                ctx.fillRect(width * (0.18 + column * 0.42),
                                             -height * (0.84 - floor * 0.16),
                                             width * 0.15, Math.max(1, height * 0.038))
                            }
                        }
                    }

                    function paintAftershockCity(ctx, w, h, center, contactY, age, light) {
                        for (let row = 0; row < 2; row++) {
                            const street = contactY + h * (row - 0.65) * 0.038
                            const step = w * (row ? 0.034 : 0.028)
                            for (let i = 0; i < 19; i++) {
                                const x = w * (row ? 0.13 : 0.18) + i * step
                                const distance = Math.abs(x - center) / w
                                const direction = x < center ? -1 : 1
                                const code = i + row * 19
                                const width = step * (0.58 + (code * 11 % 7) * 0.048)
                                const roadGap = w * 0.019
                                if (x < center + roadGap && x + width * 1.23 > center - roadGap)
                                    continue
                                const height = h * (0.038 + (code * 37 % 13) * 0.008 + (row ? 0.014 : 0))
                                const impact = age - (0.19 + distance * 2.1)
                                const collapse = Math.min(1, Math.max(0, impact / (0.43 + code % 6 * 0.039)))
                                if (collapse < 1) {
                                    ctx.save()
                                    ctx.beginPath()
                                    ctx.rect(0, 0, w, street + 1)
                                    ctx.clip()
                                    ctx.translate(x, street)
                                    const power = Math.max(0, 1 - collapse * 7)
                                    const breakup = Math.max(0, (collapse - 0.18) / 0.82)
                                    ctx.rotate(direction * Math.min(collapse, 0.18) * 0.7)
                                    if (breakup === 0) {
                                        paintCityBuilding(ctx, width, height, code, light, power)
                                    } else {
                                        for (let section = 0; section < 3; section++) {
                                            const fall = Math.min(1, breakup * (1.05 + section * 0.22))
                                            const top = -height * (1 - section / 3)
                                            const roof = section === 0 ? width * 0.12 : 0
                                            const drift = width * breakup * (1.34 - section * 0.38)
                                            ctx.save()
                                            ctx.translate(direction * drift, height * fall * fall * 1.22)
                                            ctx.rotate(direction * breakup * (0.48 - section * 0.28))
                                            ctx.beginPath()
                                            ctx.rect(-1, top - roof, width * 1.24 + 2, height / 3 + roof + 0.5)
                                            ctx.clip()
                                            ctx.globalAlpha = 1 - breakup * breakup
                                            paintCityBuilding(ctx, width, height, code, light, power)
                                            ctx.restore()
                                        }
                                    }
                                    ctx.restore()
                                }

                                if (impact > 0.10 && impact < 0.73) {
                                    const flight = (impact - 0.10) / 0.63
                                    ctx.fillStyle = Qt.rgba(0.50, 0.35, 0.34, (1 - flight) * 0.58)
                                    for (let chip = 0; chip < 3; chip++) {
                                        const drift = flight * width * (1.2 + (code + chip * 5) % 7 * 0.38)
                                        const chipY = street - height * (0.84 - chip * 0.19)
                                                    + flight * height * (flight * 1.5 - 0.5)
                                        ctx.save()
                                        ctx.translate(x + width * 0.48 + direction * drift, chipY)
                                        ctx.rotate(direction * (chip + 2) * flight)
                                        ctx.fillRect(0, 0, width * 0.10, Math.max(1, height * 0.035))
                                        ctx.restore()
                                    }
                                }

                                if (impact > 0 && impact < 0.88) {
                                    const dustTime = impact / 0.88
                                    const radius = width * (0.46 + dustTime * 2.95)
                                    const dustX = x + direction * dustTime * width * 1.9
                                    const dustY = street - height * 0.14 - radius * 0.16
                                    const dust = ctx.createRadialGradient(dustX, dustY, 0, dustX, dustY, radius)
                                    dust.addColorStop(0, Qt.rgba(0.49, 0.32, 0.33, Math.sin(dustTime * Math.PI) * 0.75))
                                    dust.addColorStop(1, Qt.rgba(0.48, 0.28, 0.33, 0))
                                    ctx.save()
                                    ctx.translate(dustX, dustY)
                                    ctx.scale(1.52, 0.76)
                                    ctx.translate(-dustX, -dustY)
                                    ctx.fillStyle = dust
                                    ctx.fillRect(dustX - radius, dustY - radius, radius * 2, radius * 2)
                                    ctx.restore()
                                }
                            }
                        }
                    }

                    function paintAftershock(ctx, w, h, age) {
                        const horizon = h * 0.665, skyline = h * 0.775, x = w * 0.43
                        const unit = Math.min(w, h)
                        const ignited = age >= 0
                        const flash = ignited ? Math.exp(-age * 3.8) : 0
                        const rise = ignited ? 1 - Math.exp(-age * 0.98) : 0
                        const fade = ignited ? Math.max(0, 1 - age / 11.5) : 0
                        const heat = ctx.createLinearGradient(0, 0, 0, h)
                        heat.addColorStop(0, "#15182a")
                        heat.addColorStop(0.58, "#323044")
                        heat.addColorStop(0.82, "#60464b")
                        heat.addColorStop(1, "#241e28")
                        ctx.fillStyle = heat
                        ctx.fillRect(0, 0, w, h)

                        for (let i = 0; i < 28; i++) {
                            const sx = w * ((i * 157 + 61) % 433) / 433
                            const sy = h * (0.025 + ((i * 71) % 109) / 443)
                            ctx.fillStyle = Qt.rgba(0.91, 0.83, 0.91, 0.21 + (i % 4) * 0.075)
                            ctx.fillRect(sx, sy, i % 8 === 0 ? 2 : 1, 1)
                        }

                        // The bright core gives way to a rising column and a spreading cap.
                        if (ignited && age < 11) {
                            const glowRadius = unit * (0.43 + rise * 0.38)
                            const glow = ctx.createRadialGradient(x, skyline, 0, x, skyline, glowRadius)
                            glow.addColorStop(0, Qt.rgba(1, 0.82, 0.43, 0.38 * fade + flash * 0.44))
                            glow.addColorStop(0.32, Qt.rgba(1, 0.41, 0.31, 0.49 * fade))
                            glow.addColorStop(0.65, Qt.rgba(0.81, 0.25, 0.63, 0.31 * fade))
                            glow.addColorStop(1, Qt.rgba(0.50, 0.17, 0.67, 0))
                            ctx.fillStyle = glow
                            ctx.fillRect(0, 0, w, h)
                        }
                        paintBlastCloudDeck(ctx, w, h, x, age, flash)
                        paintAftershockGround(ctx, w, h, x, horizon, skyline, Math.max(fade * 0.74, flash))

                        if (ignited && age < 11) {
                            const cloudHeight = h * (0.22 + rise * 0.53)
                            const cloudWidth = cloudHeight * (0.72 + rise * 0.30)
                            const driftAway = Math.min(1, Math.max(0, (age - 8.1) / 2.9))
                            const cloudOpacity = Math.min(1, age * 2.5) * (1 - driftAway * driftAway)
                                               * (0.46 + fade * 0.54)
                            if (blastPlumeReady) {
                                ctx.save()
                                ctx.globalAlpha = cloudOpacity
                                ctx.drawImage(blastPlumeImage, x - cloudWidth * 0.51,
                                              skyline - cloudHeight + h * 0.015, cloudWidth, cloudHeight)
                                ctx.restore()
                            }

                            if (age < 1.5) {
                                const fire = unit * (0.038 + (1 - Math.exp(-age * 4.7)) * 0.19)
                                const fireY = skyline - fire * 0.51
                                const intensity = Math.exp(-age * 2.45)
                                const core = ctx.createRadialGradient(x, fireY, 0, x, fireY, fire)
                                core.addColorStop(0, Qt.rgba(1, 0.99, 0.89, Math.min(1, intensity * 1.5)))
                                core.addColorStop(0.31, Qt.rgba(1, 0.88, 0.58, intensity * 0.92))
                                core.addColorStop(0.63, Qt.rgba(1, 0.44, 0.23, intensity * 0.62))
                                core.addColorStop(1, Qt.rgba(0.70, 0.16, 0.27, 0))
                                ctx.fillStyle = core
                                ctx.fillRect(x - fire, fireY - fire, fire * 2, fire * 2)
                            }
                        }

                        paintAftershockCity(ctx, w, h, x, skyline, age, Math.max(flash, fade * 0.48))

                        const travel = Math.max(0, (age - 0.20) / 1.15)
                        if (travel < 1.15 && age > 0.20) {
                            const width = w * (0.032 + travel * 0.76)
                            const height = h * (0.014 + travel * travel * 0.25)
                            const waveY = skyline + travel * travel * h * 0.11
                            const strength = 1 - travel / 1.15
                            for (let i = 0; i < 22; i++) {
                                const angle = i * Math.PI / 21
                                const dustX = x + Math.cos(angle) * width
                                const dustY = waveY + Math.sin(angle) * height
                                const size = unit * (0.023 + travel * 0.11 + (i * 17 % 9) * 0.004)
                                ctx.save()
                                ctx.translate(dustX, dustY)
                                ctx.scale(1.6, 0.53)
                                const plume = ctx.createRadialGradient(0, 0, 0, 0, 0, size)
                                plume.addColorStop(0, Qt.rgba(0.71, 0.46, 0.39, strength * 0.37))
                                plume.addColorStop(0.45, Qt.rgba(0.55, 0.35, 0.35, strength * 0.25))
                                plume.addColorStop(1, Qt.rgba(0.34, 0.22, 0.28, 0))
                                ctx.fillStyle = plume
                                ctx.fillRect(-size, -size, size * 2, size * 2)
                                ctx.restore()
                            }
                        }

                        const farmImpact = age - 1.04
                        const damage = Math.min(1, Math.max(0, farmImpact / 0.58))
                        paintFarm(ctx, w, h, Math.max(flash, fade * 0.52), false, damage)
                        if (farmImpact > 0 && farmImpact < 1.05) {
                            const progress = farmImpact / 1.05
                            for (let i = 0; i < 5; i++) {
                                const dx = w * (0.60 + i * 0.039 + progress * (0.03 + i * 0.012))
                                const dy = h * (0.91 - Math.sin(progress * Math.PI) * (0.029 + i % 3 * 0.017))
                                const radius = unit * (0.034 + progress * 0.11 + i % 3 * 0.011)
                                const dust = ctx.createRadialGradient(dx, dy, 0, dx, dy, radius)
                                dust.addColorStop(0, Qt.rgba(0.57, 0.40, 0.39, Math.sin(progress * Math.PI) * 0.78))
                                dust.addColorStop(1, Qt.rgba(0.46, 0.32, 0.37, 0))
                                ctx.fillStyle = dust
                                ctx.fillRect(dx - radius, dy - radius, radius * 2, radius * 2)
                            }
                        }
                    }

                    function paintFallingBlast(ctx, w, h, progress) {
                        const unit = Math.min(w, h)
                        const fall = Math.pow(progress, 1.65)
                        const x = w * (0.48 - fall * 0.05)
                        const y = h * (-0.055 + fall * 0.83)
                        const tailX = x + w * 0.015
                        const tailY = y - h * (0.12 + fall * 0.17)
                        const trail = ctx.createLinearGradient(tailX, tailY, x, y)
                        trail.addColorStop(0, Qt.rgba(0.76, 0.48, 0.39, 0))
                        trail.addColorStop(0.65, Qt.rgba(1, 0.52, 0.27, 0.37))
                        trail.addColorStop(1, Qt.rgba(1, 0.87, 0.61, 0.87))
                        ctx.lineCap = "round"
                        ctx.beginPath()
                        ctx.moveTo(tailX, tailY)
                        ctx.lineTo(x, y)
                        ctx.lineWidth = unit * 0.017
                        ctx.strokeStyle = trail
                        ctx.stroke()

                        ctx.save()
                        ctx.translate(x, y)
                        ctx.rotate(0.1)
                        ctx.scale(unit, unit)
                        ctx.beginPath()
                        ctx.moveTo(-0.017, -0.029)
                        ctx.lineTo(0.017, -0.029)
                        ctx.quadraticCurveTo(0.024, -0.002, 0.020, 0.025)
                        ctx.quadraticCurveTo(0, 0.051, -0.020, 0.025)
                        ctx.quadraticCurveTo(-0.024, -0.002, -0.017, -0.029)
                        ctx.closePath()
                        ctx.fillStyle = "#272332"
                        ctx.fill()
                        ctx.lineWidth = 0.003
                        ctx.strokeStyle = "#f4aa72"
                        ctx.stroke()
                        ctx.restore()
                    }

                    function paintAftershockRain(ctx, w, h, level) {
                        const beat = Math.exp(-Math.max(0, Date.now() - lastRainPulse) / 210)
                        const intensity = 0.56 + beat * 0.29 + level * 0.15
                        const unit = Math.min(w, h)
                        const colors = [[0.70, 1, 0.26], [0.31, 0.97, 0.90], [1, 0.42, 0.71],
                                        [0.97, 0.91, 0.31], [0.55, 0.63, 1]]
                        for (let i = 0; i < 36; i++) {
                            const depth = (i * 17 % 29) / 28
                            const travel = rainTravel * (0.46 + depth * 0.49) + i * 0.237
                            const fall = travel % 1
                            const run = Math.floor(travel)
                            const x = w * ((i * 0.371 + run * 0.173 + fall * 0.105) % 1)
                            const ground = h * (0.71 + depth * 0.27)
                            const color = colors[(i + run) % colors.length]
                            const opacity = intensity * (0.29 + depth * 0.48)
                            const width = unit * (0.003 + depth * 0.009)
                            if (fall > 0.90) {
                                const splash = (fall - 0.90) / 0.10
                                const radius = width * (0.8 + splash * 4)
                                ctx.beginPath()
                                ctx.ellipse(x - radius, ground - radius * 0.18, radius * 2, radius * 0.36)
                                ctx.lineWidth = 1 + depth
                                ctx.strokeStyle = Qt.rgba(color[0], color[1], color[2], opacity * (1 - splash))
                                ctx.stroke()
                                continue
                            }

                            const y = -h * 0.09 + fall / 0.90 * (ground + h * 0.09)
                            const length = unit * (0.035 + depth * 0.115)
                            const trail = ctx.createLinearGradient(x - length * 0.16, y - length, x, y)
                            trail.addColorStop(0, Qt.rgba(color[0], color[1], color[2], 0))
                            trail.addColorStop(0.73, Qt.rgba(color[0], color[1], color[2], opacity * 0.35))
                            trail.addColorStop(1, Qt.rgba(color[0], color[1], color[2], opacity * 0.84))
                            ctx.beginPath()
                            ctx.moveTo(x - length * 0.16, y - length)
                            ctx.lineTo(x, y)
                            ctx.lineCap = "round"
                            ctx.lineWidth = width * 0.83
                            ctx.strokeStyle = trail
                            ctx.stroke()
                            ctx.beginPath()
                            ctx.moveTo(x - width * 0.36, y - width * 2.0)
                            ctx.bezierCurveTo(x + width * 0.23, y - width * 1.01,
                                              x + width * 0.76, y - width * 0.34, x + width * 0.46, y + width * 0.22)
                            ctx.bezierCurveTo(x + width * 0.18, y + width * 0.7,
                                              x - width * 0.61, y + width * 0.41, x - width * 0.59, y - width * 0.02)
                            ctx.quadraticCurveTo(x - width * 0.57, y - width * 0.62, x - width * 0.36, y - width * 2)
                            ctx.fillStyle = Qt.rgba(color[0], color[1], color[2], opacity)
                            ctx.fill()
                        }
                    }

                    function paintAftershockWindowDust(ctx, w, h, age) {
                        const time = age - 1.44
                        if (time <= 0 || time > 6.1)
                            return

                        const unit = Math.min(w, h)
                        const frame = unit * 0.044
                        ctx.save()
                        clipWeatherPanes(ctx, w, h, frame, unit * 0.016, frame * 1.39, h * 0.55)

                        const front = Math.min(1, time / 0.46)
                        const clearing = Math.min(1, Math.max(0, (time - 3.10) / 1.28))
                        const density = 1 - clearing * clearing * (3 - 2 * clearing)
                        if (density > 0) {
                            const topEdge = h * (1.02 - front * 1.28)
                            const veil = ctx.createLinearGradient(0, topEdge, 0, topEdge + h * 0.22)
                            veil.addColorStop(0, Qt.rgba(0.54, 0.40, 0.34, 0))
                            veil.addColorStop(0.56, Qt.rgba(0.41, 0.30, 0.27, density * 0.57))
                            veil.addColorStop(1, Qt.rgba(0.35, 0.27, 0.25, density * 0.96))
                            ctx.fillStyle = veil
                            ctx.fillRect(0, 0, w, h)

                            for (let i = 0; i < 16; i++) {
                                const drift = time * (0.16 + i % 4 * 0.031)
                                const x = w * (1.26 * ((i * 0.618 + drift) % 1) - 0.13)
                                const y = h * (0.12 + (i * 19 % 13) * 0.073)
                                const radius = unit * (0.14 + i % 5 * 0.031)
                                const opacity = density * Math.min(1, Math.max(0, (y - topEdge) / (h * 0.22)))
                                const plume = ctx.createRadialGradient(x, y, 0, x, y, radius)
                                plume.addColorStop(0, Qt.rgba(0.57, 0.43, 0.37, opacity * 0.35))
                                plume.addColorStop(0.51, Qt.rgba(0.48, 0.35, 0.31, opacity * 0.23))
                                plume.addColorStop(1, Qt.rgba(0.41, 0.30, 0.28, 0))
                                ctx.fillStyle = plume
                                ctx.fillRect(x - radius, y - radius, radius * 2, radius * 2)
                            }
                        }

                        const rush = Math.min(1, time / 0.56)
                        const haze = Math.sin(rush * Math.PI) * 0.57
                        if (haze > 0.006) {
                            for (let i = 0; i < 12; i++) {
                                const x = w * (0.42 + (i / 11 - 0.42) * (0.36 + rush * 0.88))
                                const y = h * (0.94 - rush * (0.24 + (i * 13 % 11) * 0.034))
                                const radius = unit * (0.048 + rush * 0.18 + i % 3 * 0.016)
                                const dust = ctx.createRadialGradient(x, y, 0, x, y, radius)
                                dust.addColorStop(0, Qt.rgba(0.61, 0.43, 0.33, haze))
                                dust.addColorStop(0.58, Qt.rgba(0.47, 0.32, 0.30, haze * 0.49))
                                dust.addColorStop(1, Qt.rgba(0.42, 0.29, 0.28, 0))
                                ctx.fillStyle = dust
                                ctx.fillRect(x - radius, y - radius, radius * 2, radius * 2)
                            }
                        }

                        for (let i = 0; i < 86; i++) {
                            const delay = (i * 31 % 41) * 0.011
                            const settled = Math.max(0, time - delay)
                            const opacity = Math.min(1, settled * 12) * Math.max(0, 1 - settled / 5.6)
                            if (opacity <= 0)
                                continue
                            const px = w * ((i * 97 + 23) % 293) / 293
                            const depth = ((i * 71 + 5) % 197) / 197
                            const py = h * (0.39 + 0.53 * Math.sqrt(depth))
                            const size = unit * (0.0012 + (i * 11 % 17) * 0.00038)
                            ctx.beginPath()
                            ctx.ellipse(px, py, size * 1.7, size)
                            ctx.fillStyle = Qt.rgba(0.48, 0.33, 0.29, opacity * (0.24 + depth * 0.42))
                            ctx.fill()
                            if (i % 6 === 0) {
                                ctx.beginPath()
                                ctx.moveTo(px + size, py + size * 0.35)
                                ctx.lineTo(px + size * 0.20, py + size * (1.4 + Math.min(1, settled) * 1.65))
                                ctx.lineWidth = size * 0.68
                                ctx.strokeStyle = Qt.rgba(0.36, 0.25, 0.23, opacity * 0.36)
                                ctx.stroke()
                            }
                        }
                        ctx.restore()
                    }

                    function paintAftershockWindowBlackout(ctx, w, h, age, level) {
                        const fade = Math.min(1, Math.max(0, (age - 4.70) / 1.35))
                        if (fade <= 0)
                            return

                        const unit = Math.min(w, h)
                        const frame = unit * 0.044
                        ctx.save()
                        clipWeatherPanes(ctx, w, h, frame, unit * 0.016, frame * 1.39, h * 0.55)
                        const opacity = fade * fade * (3 - 2 * fade)
                        ctx.fillStyle = Qt.rgba(0, 0, 0, opacity)
                        ctx.fillRect(0, 0, w, h)
                        ctx.globalAlpha = opacity
                        paintAftershockRain(ctx, w, h, level)
                        ctx.restore()
                    }

                    function advanceHarvest(spectrum, level) {
                        const now = Date.now()
                        const bass = Math.max(spectrum[4], spectrum[10], spectrum[13]) * level
                        const age = now - harvestFlightTime
                        if (now - harvestStarBeatTime >= 160 && bass > Math.max(0.088, harvestBass + 0.052))
                            harvestStarBeatTime = now
                        if (age > 5200 && bass > Math.max(0.15, harvestBass + 0.075)) {
                            harvestFlightTime = now
                            harvestReturnTime = 0
                        } else if (harvestFlightTime && !harvestReturnTime && age > 1250
                                   && (bass < 0.11 || age > 3500)) {
                            harvestReturnTime = now
                        }
                        harvestBass += (bass - harvestBass) * 0.12
                    }

                    function paintHarvestCrow(ctx, x, y, size, direction, flight, seconds) {
                        ctx.save()
                        ctx.translate(x, y)
                        ctx.scale(size * direction, size)
                        ctx.fillStyle = "#11151e"
                        ctx.beginPath()
                        ctx.ellipse(-0.022, -0.032, 0.048, 0.025)
                        ctx.ellipse(0.010, -0.044, 0.026, 0.025)
                        ctx.moveTo(0.030, -0.041)
                        ctx.lineTo(0.054, -0.032)
                        ctx.lineTo(0.032, -0.028)
                        ctx.closePath()
                        ctx.moveTo(-0.016, -0.017)
                        ctx.lineTo(-0.050, -0.007)
                        ctx.lineTo(-0.033, -0.025)
                        ctx.closePath()
                        ctx.fill()
                        if (flight) {
                            const flap = Math.sin(seconds * 25) * 0.075
                            ctx.beginPath()
                            ctx.moveTo(0.002, -0.028)
                            ctx.quadraticCurveTo(-0.004, -0.06 + flap * 0.6, -0.048, -0.10 + flap)
                            ctx.quadraticCurveTo(-0.063, -0.094 + flap, -0.055, -0.064 + flap)
                            ctx.quadraticCurveTo(-0.049, -0.038 + flap * 0.45, -0.016, -0.013)
                            ctx.closePath()
                            ctx.fill()
                        } else {
                            ctx.strokeStyle = "#161822"
                            ctx.lineWidth = 0.003
                            ctx.beginPath()
                            ctx.moveTo(0.004, -0.011)
                            ctx.lineTo(0.004, 0.002)
                            ctx.moveTo(0.014, -0.010)
                            ctx.lineTo(0.016, 0.002)
                            ctx.stroke()
                        }
                        ctx.restore()
                    }

                    function paintHarvestPumpkin(ctx, x, y, size, light) {
                        ctx.save()
                        ctx.translate(x, y)
                        ctx.scale(size, size)
                        const glow = ctx.createRadialGradient(0, 0.045, 0, 0, 0.045, 1.05)
                        glow.addColorStop(0, Qt.rgba(1, 0.55, 0.20, 0.12 + light * 0.34))
                        glow.addColorStop(1, Qt.rgba(1, 0.42, 0.13, 0))
                        ctx.fillStyle = glow
                        ctx.fillRect(-1.05, -1.05, 2.10, 2.15)
                        const skin = ctx.createLinearGradient(0, -0.58, 0, 0.40)
                        skin.addColorStop(0, "#b56b39")
                        skin.addColorStop(1, "#552a29")
                        for (let lobe = -1; lobe <= 1; lobe++) {
                            ctx.beginPath()
                            ctx.ellipse(lobe * 0.23 - 0.32, -0.51 + Math.abs(lobe) * 0.065, 0.64, 0.88)
                            ctx.fillStyle = skin
                            ctx.fill()
                            ctx.lineWidth = 0.033
                            ctx.strokeStyle = "#713828"
                            ctx.stroke()
                        }
                        ctx.beginPath()
                        ctx.moveTo(-0.075, -0.49)
                        ctx.lineTo(-0.03, -0.69)
                        ctx.lineTo(0.077, -0.66)
                        ctx.lineTo(0.043, -0.48)
                        ctx.closePath()
                        ctx.fillStyle = "#625a38"
                        ctx.fill()
                        ctx.fillStyle = Qt.rgba(1, 0.68 + light * 0.24, 0.22 + light * 0.25, 1)
                        ctx.beginPath()
                        ctx.moveTo(-0.29, -0.052)
                        ctx.lineTo(-0.18, -0.23)
                        ctx.lineTo(-0.079, -0.052)
                        ctx.closePath()
                        ctx.moveTo(0.07, -0.052)
                        ctx.lineTo(0.19, -0.23)
                        ctx.lineTo(0.29, -0.052)
                        ctx.closePath()
                        ctx.moveTo(-0.30, 0.045)
                        ctx.quadraticCurveTo(0, 0.21, 0.30, 0.04)
                        ctx.quadraticCurveTo(0.16, 0.31, -0.13, 0.24)
                        ctx.closePath()
                        ctx.fill()
                        ctx.fillStyle = "#7b3928"
                        ctx.fillRect(-0.035, 0.11, 0.084, 0.064)
                        ctx.restore()
                    }

                    function makeHarvestStars() {
                        const stars = []
                        let seed = 382291
                        const random = () => {
                            seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0
                            return seed / 4294967296
                        }
                        const colors = [[0.65, 0.83, 1], [1, 0.78, 0.43], [0.81, 0.66, 1],
                                        [1, 0.63, 0.76], [0.64, 0.94, 0.85]]
                        for (let i = 0; i < 92; i++) {
                            const group = i % 5
                            const cluster = i < 46
                            const centerX = [0.14, 0.28, 0.41, 0.90, 0.80][group]
                            const centerY = [0.18, 0.24, 0.13, 0.30, 0.11][group]
                            const x = cluster ? centerX + (random() + random() - 1) * 0.15 : random()
                            const y = cluster ? centerY + (random() + random() - 1) * 0.14
                                              : 0.025 + random() * 0.45
                            const accent = random() < 0.32
                            stars.push({ x: x, y: y, size: 0.65 + Math.pow(random(), 2.8) * 2.4,
                                         phase: random() * Math.PI * 2, rate: 0.7 + random() * 2.6,
                                         delay: random() * 115, band: 44 + Math.floor(random() * 20),
                                         accent: accent, color: colors[Math.floor(random() * colors.length)] })
                        }
                        return stars
                    }

                    function paintHarvestStars(ctx, w, h, moonX, moonY, moonSize, spectrum) {
                        const now = Date.now()
                        const seconds = Math.max(0, (now - nightSceneStart) / 1000)
                        for (const star of harvestStars) {
                            const x = w * star.x, y = h * star.y
                            if (Math.hypot(x - moonX, y - moonY) < moonSize * 1.24)
                                continue
                            const shimmer = 0.5 + 0.5 * Math.sin(seconds * star.rate + star.phase)
                            const age = now - harvestStarBeatTime - star.delay
                            const hit = age < 0 ? 0 : Math.exp(-age / 155)
                            const treble = spectrum[star.band]
                            const color = star.color
                            const tint = star.accent ? 0.20 + hit * 0.76 : hit * 0.14
                            const red = 0.90 + (color[0] - 0.90) * tint
                            const green = 0.91 + (color[1] - 0.91) * tint
                            const blue = 1 + (color[2] - 1) * tint
                            const opacity = Math.min(1, 0.12 + shimmer * 0.24 + treble * 0.24
                                                     + hit * (star.accent ? 0.50 : 0.23))
                            const size = star.size * (0.78 + shimmer * 0.24 + hit * 0.37)
                            ctx.fillStyle = Qt.rgba(red, green, blue, opacity)
                            ctx.fillRect(x - size / 2, y - size / 2, size, size)
                            if (star.accent && star.size > 1.65 && hit > 0.20) {
                                const ray = size * (0.62 + hit * 1.03)
                                ctx.fillStyle = Qt.rgba(red, green, blue, hit * 0.46)
                                ctx.fillRect(x - ray, y - 0.45, ray * 2, 0.9)
                                ctx.fillRect(x - 0.45, y - ray, 0.9, ray * 2)
                            }
                        }
                    }

                    function paintHarvestClouds(ctx, w, h, moonX, moonY) {
                        const seconds = Math.max(0, (Date.now() - nightSceneStart) / 1000)
                        const clouds = [[0.09, 0.35, 0.16, 0.011], [0.33, 0.18, 0.18, 0.008],
                                        [0.58, 0.39, 0.14, 0.015], [0.76, 0.24, 0.15, 0.010]]
                        for (let i = 0; i < clouds.length; i++) {
                            const [start, altitude, width, speed] = clouds[i]
                            const x = w * (((start + 0.25 + seconds * speed) % 1.50) - 0.25)
                            const y = h * (altitude + 0.012 * Math.sin(seconds * 0.19 + i))
                            const rim = 0.18 + 0.30 * Math.exp(-Math.hypot(x - moonX, y - moonY) / (h * 0.29))
                            ctx.save()
                            ctx.translate(x, y)
                            ctx.scale(w * width, h * (0.052 + i % 3 * 0.009))
                            const vapor = ctx.createLinearGradient(0, -0.61, 0, 0.63)
                            vapor.addColorStop(0, Qt.rgba(0.60, 0.63, 0.78, rim * 0.60))
                            vapor.addColorStop(0.45, Qt.rgba(0.36, 0.39, 0.52, rim))
                            vapor.addColorStop(1, Qt.rgba(0.24, 0.28, 0.42, 0))
                            ctx.beginPath()
                            ctx.moveTo(-1, 0.22)
                            ctx.bezierCurveTo(-0.76, 0.15, -0.74, -0.24, -0.45, -0.20)
                            ctx.bezierCurveTo(-0.34, -0.48, -0.06, -0.56, 0.14, -0.33)
                            ctx.bezierCurveTo(0.31, -0.45, 0.53, -0.31, 0.56, -0.11)
                            ctx.quadraticCurveTo(0.77, -0.07, 1, 0.24)
                            ctx.quadraticCurveTo(0.38, 0.51, -0.21, 0.45)
                            ctx.quadraticCurveTo(-0.65, 0.48, -1, 0.22)
                            ctx.closePath()
                            ctx.fillStyle = vapor
                            ctx.fill()
                            ctx.restore()
                        }
                    }

                    function paintHarvestWitch(ctx, w, h, moonX, moonY) {
                        const seconds = Math.max(0, (Date.now() - nightSceneStart) / 1000)
                        const age = (seconds + 19 - 3.1) % 19
                        if (age >= 2.8)
                            return

                        const progress = age / 2.8
                        const unit = Math.min(w, h)
                        const x = moonX + w * (progress - 0.5) * 0.56
                        const y = moonY + unit * (0.040 - progress * 0.092 + Math.sin(progress * Math.PI * 3) * 0.009)
                        const scale = unit * (0.82 + 0.18 * Math.sin(progress * Math.PI))
                        ctx.save()
                        ctx.translate(x, y)
                        ctx.rotate(-0.12 + Math.sin(progress * Math.PI * 2) * 0.075)
                        ctx.scale(scale, scale)
                        ctx.globalAlpha = Math.min(1, progress * 12, (1 - progress) * 12)

                        ctx.strokeStyle = "#14131d"
                        ctx.lineWidth = 0.004
                        ctx.lineCap = "round"
                        ctx.beginPath()
                        ctx.moveTo(-0.066, 0.018)
                        ctx.lineTo(0.077, 0.015)
                        ctx.stroke()
                        ctx.fillStyle = "#17131c"
                        ctx.beginPath()
                        ctx.moveTo(-0.056, 0.016)
                        ctx.quadraticCurveTo(-0.073, 0.001, -0.103, 0.006)
                        ctx.lineTo(-0.093, 0.020)
                        ctx.lineTo(-0.110, 0.027)
                        ctx.quadraticCurveTo(-0.076, 0.043, -0.056, 0.022)
                        ctx.closePath()
                        ctx.fill()

                        // Cloak, crouched rider and the crooked point of the hat.
                        ctx.beginPath()
                        ctx.moveTo(0.016, -0.040)
                        ctx.quadraticCurveTo(-0.009, -0.039, -0.028, -0.021)
                        ctx.quadraticCurveTo(-0.041, -0.009, -0.071, -0.005)
                        ctx.quadraticCurveTo(-0.061, 0.010, -0.037, 0.010)
                        ctx.lineTo(-0.011, 0.021)
                        ctx.quadraticCurveTo(0.013, 0.029, 0.019, 0.013)
                        ctx.lineTo(0.034, 0.015)
                        ctx.lineTo(0.040, 0.029)
                        ctx.lineTo(0.054, 0.027)
                        ctx.lineTo(0.054, 0.022)
                        ctx.lineTo(0.043, 0.019)
                        ctx.lineTo(0.039, 0.002)
                        ctx.lineTo(0.018, 0.002)
                        ctx.lineTo(0.031, -0.020)
                        ctx.lineTo(0.037, -0.025)
                        ctx.lineTo(0.045, -0.027)
                        ctx.lineTo(0.038, -0.033)
                        ctx.lineTo(0.037, -0.045)
                        ctx.quadraticCurveTo(0.028, -0.052, 0.019, -0.045)
                        ctx.closePath()
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(-0.001, -0.044)
                        ctx.lineTo(0.016, -0.052)
                        ctx.lineTo(0.021, -0.077)
                        ctx.lineTo(0.004, -0.091)
                        ctx.quadraticCurveTo(0.028, -0.093, 0.037, -0.075)
                        ctx.lineTo(0.041, -0.053)
                        ctx.lineTo(0.060, -0.048)
                        ctx.quadraticCurveTo(0.048, -0.039, -0.001, -0.044)
                        ctx.fill()

                        ctx.beginPath()
                        ctx.moveTo(0.017, -0.022)
                        ctx.quadraticCurveTo(0.027, -0.014, 0.038, -0.010)
                        ctx.lineTo(0.050, 0.014)
                        ctx.lineWidth = 0.006
                        ctx.stroke()
                        ctx.restore()
                    }

                    function paintHarvestNight(ctx, w, h, spectrum, level) {
                        const unit = Math.min(w, h)
                        const beat = Math.min(1, Math.max(spectrum[4], spectrum[10]) * level * 1.5)
                        const sky = ctx.createLinearGradient(0, 0, 0, h)
                        sky.addColorStop(0, "#0b1326")
                        sky.addColorStop(0.65, "#3c3d51")
                        sky.addColorStop(1, "#161722")
                        ctx.fillStyle = sky
                        ctx.fillRect(0, 0, w, h)
                        const moonX = w * 0.72, moonY = h * 0.23
                        const moonSize = unit * 0.073
                        const halo = ctx.createRadialGradient(moonX, moonY, moonSize * 0.55,
                                                              moonX, moonY, moonSize * 3.6)
                        halo.addColorStop(0, Qt.rgba(0.85, 0.86, 0.95, 0.31))
                        halo.addColorStop(1, Qt.rgba(0.61, 0.66, 0.86, 0))
                        ctx.fillStyle = halo
                        ctx.fillRect(0, 0, w, h)
                        ctx.beginPath()
                        ctx.arc(moonX, moonY, moonSize, 0, Math.PI * 2)
                        ctx.fillStyle = "#efe7ce"
                        ctx.fill()
                        paintHarvestStars(ctx, w, h, moonX, moonY, moonSize, spectrum)
                        paintHarvestClouds(ctx, w, h, moonX, moonY)
                        paintHarvestWitch(ctx, w, h, moonX, moonY)

                        for (let ridge = 0; ridge < 2; ridge++) {
                            const y = h * (0.64 + ridge * 0.12)
                            ctx.beginPath()
                            ctx.moveTo(0, y)
                            ctx.bezierCurveTo(w * 0.16, y - h * 0.082, w * 0.27, y + h * 0.073, w * 0.46, y)
                            ctx.bezierCurveTo(w * 0.68, y - h * 0.077, w * 0.86, y - h * 0.028, w, y + h * 0.024)
                            ctx.lineTo(w, h)
                            ctx.lineTo(0, h)
                            ctx.closePath()
                            ctx.fillStyle = ridge === 0 ? "#313447" : "#202731"
                            ctx.fill()
                        }
                        paintFarm(ctx, w, h, 0.55 + beat * 0.40, false, 0, 2.2, 0.60, 0.89, 1.18)

                        // Stagger the corn in rows, with the taller stalks in front.
                        ctx.lineCap = "round"
                        for (let row = 0; row < 3; row++) {
                            for (let i = 0; i < 21; i++) {
                                const stalk = i + row * 21
                                const x = w * (-0.015 + i * 0.025 + row * 0.008)
                                const base = h * (0.79 + row * 0.057 + (i * 13 % 7) * 0.004)
                                const tall = h * (0.072 + row * 0.022 + (stalk * 17 % 11) * 0.006)
                                const band = (2 - row) * 20 + i % 20
                                const energy = spectrum[band]
                                const gust = Math.sin(phase * (0.57 + row * 0.10) - i * 0.47)
                                const sway = unit * (gust * (0.008 + energy * 0.036)
                                                     + (row === 2 ? beat * 0.041 : 0))
                                ctx.beginPath()
                                ctx.moveTo(x, base)
                                ctx.quadraticCurveTo(x - sway * 0.44, base - tall * 0.53, x + sway, base - tall)
                                ctx.strokeStyle = row === 2 ? "#807356" : "#60604c"
                                ctx.lineWidth = 1.3 + row * 0.6
                                ctx.stroke()
                                if (i % 3 === 0) {
                                    const earY = base - tall * 0.57
                                    ctx.beginPath()
                                    ctx.ellipse(x + sway * 0.31 - unit * 0.004, earY - unit * 0.014,
                                                unit * 0.010, unit * 0.025)
                                    ctx.fillStyle = row === 2 ? "#917552" : "#72664b"
                                    ctx.fill()
                                }
                                ctx.fillStyle = row === 2 ? "#554f3c" : "#444838"
                                for (let leaf = 0; leaf < 3; leaf++) {
                                    const side = (leaf + i) % 2 ? -1 : 1
                                    const fraction = 0.34 + leaf * 0.17
                                    const y = base - tall * fraction
                                    const leafX = x + sway * fraction * fraction
                                    const reach = (0.26 - leaf * 0.035) * tall
                                    ctx.beginPath()
                                    ctx.moveTo(leafX, y)
                                    ctx.quadraticCurveTo(leafX + side * reach * 0.54, y - reach * 0.75,
                                                         leafX + side * reach, y - reach * 0.54)
                                    ctx.quadraticCurveTo(leafX + side * reach * 0.43, y - reach * 0.28,
                                                         leafX, y + reach * 0.27)
                                    ctx.fill()
                                }
                            }
                        }

                        ctx.save()
                        ctx.translate(w * 0.28, h * 0.77)
                        ctx.scale(unit, unit)
                        ctx.lineWidth = 0.008
                        ctx.strokeStyle = "#26222b"
                        ctx.beginPath()
                        ctx.moveTo(0, 0)
                        ctx.lineTo(0, -0.205)
                        ctx.moveTo(-0.108, -0.167)
                        ctx.lineTo(0.115, -0.155)
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(-0.104, -0.174)
                        ctx.lineTo(-0.039, -0.179)
                        ctx.quadraticCurveTo(0.002, -0.204, 0.036, -0.178)
                        ctx.lineTo(0.111, -0.164)
                        ctx.lineTo(0.102, -0.137)
                        ctx.lineTo(0.034, -0.147)
                        ctx.lineTo(0.027, -0.082)
                        ctx.lineTo(0.006, -0.092)
                        ctx.lineTo(-0.003, -0.078)
                        ctx.lineTo(-0.033, -0.092)
                        ctx.lineTo(-0.045, -0.151)
                        ctx.lineTo(-0.099, -0.134)
                        ctx.closePath()
                        ctx.fillStyle = "#62423f"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.ellipse(-0.026, -0.230, 0.049, 0.061)
                        ctx.fillStyle = "#9b805d"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.moveTo(-0.045, -0.218)
                        ctx.lineTo(-0.026, -0.222)
                        ctx.lineTo(-0.020, -0.252)
                        ctx.lineTo(0.013, -0.256)
                        ctx.lineTo(0.024, -0.229)
                        ctx.lineTo(0.047, -0.223)
                        ctx.closePath()
                        ctx.fillStyle = "#2e2830"
                        ctx.fill()
                        ctx.fillRect(-0.015, -0.207, 0.008, 0.005)
                        ctx.fillRect(0.006, -0.207, 0.008, 0.005)
                        ctx.restore()

                        for (let rail = 0; rail < 2; rail++) {
                            ctx.beginPath()
                            for (let i = 0; i < 9; i++) {
                                const x = w * (i * 0.070 - 0.020)
                                const y = h * (0.898 - i * 0.010 + (i % 3) * 0.004 - rail * 0.036)
                                vertex(ctx, i, x, y)
                            }
                            ctx.lineWidth = unit * (0.010 - rail * 0.002)
                            ctx.strokeStyle = rail === 1 ? "#69504b" : "#4c3938"
                            ctx.stroke()
                        }
                        for (let i = 0; i < 8; i++) {
                            const x = w * (0.021 + i * 0.073)
                            const base = h * (0.962 - i * 0.010)
                            const tall = unit * (0.128 - i * 0.005)
                            ctx.strokeStyle = "#57413d"
                            ctx.lineWidth = unit * 0.015
                            ctx.beginPath()
                            ctx.moveTo(x, base)
                            ctx.lineTo(x - unit * 0.004, base - tall)
                            ctx.stroke()
                        }
                        const now = Date.now()
                        const returnAge = harvestReturnTime ? now - harvestReturnTime : 0
                        const airborne = harvestFlightTime > 0 && returnAge < 1050
                        for (let i = 0; i < 3; i++) {
                            const x = w * (0.092 + i * 0.151)
                            const y = h * (0.850 - i * 0.021)
                            if (i !== 2 || !airborne) {
                                paintHarvestCrow(ctx, x, y, unit, i % 2 ? -1 : 1, false, 0)
                                continue
                            }

                            const flightAge = (harvestReturnTime || now) - harvestFlightTime
                            const up = Math.min(1, flightAge / 1200)
                            const departure = up * (2 - up)
                            const circle = Math.max(0, flightAge - 1200) / 620
                            const returnProgress = returnAge / 1050
                            const home = 1 - returnProgress * returnProgress
                            const dx = (-0.17 * departure + Math.sin(circle) * 0.031) * home
                            const dy = (-0.36 * departure + (1 - Math.cos(circle)) * 0.031) * home
                            const direction = harvestReturnTime || (up >= 1 && Math.cos(circle) > 0) ? 1 : -1
                            paintHarvestCrow(ctx, x + w * dx, y + h * dy, unit, direction, true,
                                             (now - harvestFlightTime) / 1000)
                        }

                        const fireX = w * 0.91, fireY = h * 0.923
                        const fireSize = unit * (0.063 + beat * 0.036)
                        const glow = ctx.createRadialGradient(fireX, fireY - fireSize * 0.34, 0,
                                                             fireX, fireY, fireSize * 2.34)
                        glow.addColorStop(0, Qt.rgba(1, 0.55, 0.20, 0.57 + beat * 0.21))
                        glow.addColorStop(0.38, Qt.rgba(1, 0.38, 0.14, 0.26 + beat * 0.16))
                        glow.addColorStop(1, Qt.rgba(0.95, 0.28, 0.10, 0))
                        ctx.fillStyle = glow
                        ctx.fillRect(fireX - fireSize * 3, fireY - fireSize * 3, fireSize * 6, fireSize * 4)
                        ctx.strokeStyle = "#66402c"
                        ctx.lineWidth = unit * 0.009
                        ctx.beginPath()
                        ctx.moveTo(fireX - fireSize * 0.43, fireY + 2)
                        ctx.lineTo(fireX + fireSize * 0.39, fireY - 3)
                        ctx.moveTo(fireX - fireSize * 0.30, fireY - 4)
                        ctx.lineTo(fireX + fireSize * 0.43, fireY + 2)
                        ctx.stroke()
                        for (let tongue = 0; tongue < 3; tongue++) {
                            const width = fireSize * (0.43 - tongue * 0.11)
                            const height = fireSize * (0.92 - tongue * 0.22)
                            const flutter = Math.sin(phase * 8.7 + tongue * 2) * fireSize * 0.13
                            ctx.beginPath()
                            ctx.moveTo(fireX - width, fireY)
                            ctx.quadraticCurveTo(fireX - width * 0.94, fireY - height * 0.58,
                                                 fireX + flutter, fireY - height)
                            ctx.quadraticCurveTo(fireX + width, fireY - height * 0.55, fireX + width, fireY)
                            ctx.closePath()
                            ctx.fillStyle = ["#a55139", "#e88648", "#ffe09c"][tongue]
                            ctx.fill()
                        }
                        for (let i = 0; i < 23; i++) {
                            const treble = spectrum[40 + i]
                            const drift = (phase * (0.12 + i % 5 * 0.037) + i * 0.177) % 1
                            const x = fireX + unit * (Math.sin(i * 1.83 + drift * 3) * drift * 0.068)
                            const y = fireY - unit * (0.054 + drift * (0.18 + beat * 0.08 + treble * 0.18))
                            ctx.fillStyle = Qt.rgba(1, 0.65 + treble * 0.19, 0.35,
                                                    (1 - drift) * (0.23 + treble * 0.73))
                            ctx.fillRect(x, y, 1 + i % 3 + treble, 1 + i % 2 + treble * 2)
                        }

                        const pumpkins = [[0.45, 0.909, 0.050], [0.535, 0.919, 0.039],
                                          [0.71, 0.911, 0.055], [0.84, 0.918, 0.043]]
                        for (let i = 0; i < pumpkins.length; i++) {
                            const [x, y, size] = pumpkins[i]
                            const band = 19 + i * 6
                            const candle = Math.min(1, Math.max(spectrum[band], spectrum[band + 3])
                                                        * (0.72 + 0.26 * Math.sin(phase * 2.4 + i * 3)) + 0.08)
                            paintHarvestPumpkin(ctx, w * x, h * y, unit * size, candle)
                        }
                    }

                    function advanceSceneBeat(spectrum, level) {
                        const now = Date.now()
                        const bass = Math.max(spectrum[1], spectrum[4], spectrum[8]) * level
                        if (now - sceneBeatTime >= 170 && bass > Math.max(0.045, sceneBass + 0.035))
                            sceneBeatTime = now
                        sceneBass += (bass - sceneBass) * 0.11
                    }

                    function advanceFrogs(spectrum, level) {
                        const now = Date.now()
                        const bass = Math.max(spectrum[4], spectrum[9], spectrum[13]) * level
                        if (now - frogCroakTime >= 400 && bass > Math.max(0.065, frogBass + 0.037)) {
                            croakingFrog = (croakingFrog + 1) % frogPads.length
                            frogCroakTime = now
                        }
                        frogBass += (bass - frogBass) * 0.10
                    }

                    function paintLilyPad(ctx, x, y, size) {
                        ctx.save()
                        ctx.translate(x, y)
                        ctx.scale(size, size)
                        ctx.beginPath()
                        ctx.moveTo(0.08, 0.01)
                        ctx.lineTo(0.86, -0.24)
                        ctx.bezierCurveTo(0.56, -0.55, -0.50, -0.48, -0.87, -0.18)
                        ctx.bezierCurveTo(-1.32, 0.22, -0.57, 0.51, 0.21, 0.39)
                        ctx.quadraticCurveTo(0.82, 0.32, 0.93, 0.11)
                        ctx.closePath()
                        ctx.fillStyle = "#446948"
                        ctx.fill()
                        ctx.strokeStyle = "#83a573"
                        ctx.lineWidth = 0.052
                        ctx.stroke()
                        ctx.beginPath()
                        ctx.moveTo(-0.77, -0.09)
                        ctx.quadraticCurveTo(-0.35, -0.15, 0.08, 0.01)
                        ctx.moveTo(-0.55, 0.20)
                        ctx.quadraticCurveTo(-0.31, 0.07, 0.08, 0.01)
                        ctx.strokeStyle = "#6e8f5c"
                        ctx.stroke()
                        ctx.restore()
                    }

                    function paintPondFrog(ctx, x, y, size, croak) {
                        ctx.save()
                        ctx.translate(x, y)
                        ctx.scale(size, size)
                        if (croak > 0) {
                            const glow = ctx.createRadialGradient(0, -0.29, 0, 0, -0.29, 1.65)
                            glow.addColorStop(0, Qt.rgba(0.94, 1, 0.45, croak * 0.79))
                            glow.addColorStop(1, "transparent")
                            ctx.fillStyle = glow
                            ctx.fillRect(-1.65, -1.94, 3.3, 3.3)
                        }

                        ctx.beginPath()
                        ctx.ellipse(-0.66, -0.37, 0.45, 0.48)
                        ctx.ellipse(0.21, -0.37, 0.45, 0.48)
                        ctx.fillStyle = "#29483b"
                        ctx.fill()
                        ctx.beginPath()
                        ctx.ellipse(-0.48, -0.79, 0.96, 0.86)
                        ctx.fillStyle = "#52774d"
                        ctx.fill()

                        const throat = 0.23 + croak * 0.20
                        ctx.beginPath()
                        ctx.ellipse(-throat, -0.43, throat * 2, 0.35 + croak * 0.27)
                        ctx.fillStyle = Qt.rgba(0.58 + croak * 0.41, 0.66 + croak * 0.31,
                                                0.35 + croak * 0.22, 1)
                        ctx.fill()

                        ctx.beginPath()
                        ctx.ellipse(-0.54, -0.91, 1.08, 0.55)
                        ctx.ellipse(-0.51, -1.04, 0.34, 0.36)
                        ctx.ellipse(0.17, -1.04, 0.34, 0.36)
                        ctx.fillStyle = "#759659"
                        ctx.fill()
                        for (const eye of [-0.34, 0.34]) {
                            ctx.beginPath()
                            ctx.ellipse(eye - 0.099, -0.95, 0.198, 0.17)
                            ctx.fillStyle = "#dfc274"
                            ctx.fill()
                            ctx.beginPath()
                            ctx.ellipse(eye - 0.066, -0.891, 0.132, 0.060)
                            ctx.fillStyle = "#182820"
                            ctx.fill()
                        }
                        ctx.beginPath()
                        ctx.moveTo(-0.35, -0.58)
                        ctx.quadraticCurveTo(0, -0.43, 0.35, -0.58)
                        ctx.strokeStyle = "#2d4838"
                        ctx.lineWidth = 0.048
                        ctx.stroke()
                        ctx.restore()
                    }

                    function paintFireflyHollow(ctx, w, h, spectrum) {
                        const unit = Math.min(w, h)
                        const bass = Math.max(spectrum[4], spectrum[9])
                        const sky = ctx.createLinearGradient(0, 0, 0, h)
                        sky.addColorStop(0, "#131932")
                        sky.addColorStop(0.49, "#4a3d60")
                        sky.addColorStop(0.7, "#b77868")
                        sky.addColorStop(1, "#343747")
                        ctx.fillStyle = sky
                        ctx.fillRect(0, 0, w, h)

                        const moonX = w * 0.25, moonY = h * 0.29
                        const moonRadius = unit * 0.052
                        const halo = ctx.createRadialGradient(moonX, moonY, moonRadius,
                                                              moonX, moonY, moonRadius * 3.8)
                        halo.addColorStop(0, Qt.rgba(0.93, 0.78, 0.68, 0.63))
                        halo.addColorStop(1, "transparent")
                        ctx.fillStyle = halo
                        ctx.fillRect(0, 0, w, h)
                        ctx.beginPath()
                        ctx.arc(moonX, moonY, moonRadius, 0, Math.PI * 2)
                        ctx.fillStyle = "#ffe2bd"
                        ctx.fill()

                        for (let ridge = 0; ridge < 3; ridge++) {
                            const y = h * (0.60 + ridge * 0.093)
                            ctx.beginPath()
                            ctx.moveTo(0, y)
                            ctx.bezierCurveTo(w * 0.19, y - h * 0.16, w * 0.28, y + h * 0.081, w * 0.44, y)
                            ctx.bezierCurveTo(w * 0.64, y - h * 0.15, w * 0.80, y + h * 0.025, w, y - h * 0.05)
                            ctx.lineTo(w, h)
                            ctx.lineTo(0, h)
                            ctx.closePath()
                            ctx.fillStyle = ["#534759", "#333d50", "#202f38"][ridge]
                            ctx.fill()
                        }
                        // One continuous meadow supports the buildings and surrounds the pond.
                        const meadow = ctx.createLinearGradient(0, h * 0.74, 0, h)
                        meadow.addColorStop(0, "#354740")
                        meadow.addColorStop(1, "#172723")
                        ctx.beginPath()
                        ctx.moveTo(0, h * 0.83)
                        ctx.bezierCurveTo(w * 0.22, h * 0.76, w * 0.38, h * 0.86, w * 0.57, h * 0.79)
                        ctx.bezierCurveTo(w * 0.72, h * 0.735, w * 0.88, h * 0.765, w, h * 0.79)
                        ctx.lineTo(w, h)
                        ctx.lineTo(0, h)
                        ctx.closePath()
                        ctx.fillStyle = meadow
                        ctx.fill()

                        ctx.save()
                        ctx.beginPath()
                        ctx.moveTo(w * 0.24, h * 0.835)
                        ctx.bezierCurveTo(w * 0.34, h * 0.816, w * 0.44, h * 0.843, w * 0.48, h * 0.866)
                        ctx.bezierCurveTo(w * 0.52, h * 0.89, w * 0.59, h * 0.894, w * 0.55, h * 0.928)
                        ctx.bezierCurveTo(w * 0.50, h * 0.969, w * 0.34, h * 0.978, w * 0.24, h * 0.963)
                        ctx.bezierCurveTo(w * 0.17, h * 0.952, w * 0.11, h * 0.969, w * 0.085, h * 0.932)
                        ctx.bezierCurveTo(w * 0.056, h * 0.893, w * 0.12, h * 0.855, w * 0.24, h * 0.835)
                        ctx.closePath()
                        const bank = ctx.createLinearGradient(0, h * 0.83, 0, h * 0.975)
                        bank.addColorStop(0, "#303b37")
                        bank.addColorStop(0.55, "#3d4b40")
                        bank.addColorStop(1, "#33423a")
                        ctx.strokeStyle = bank
                        ctx.lineWidth = Math.max(2, unit * 0.014)
                        ctx.stroke()
                        ctx.clip()
                        const water = ctx.createLinearGradient(0, h * 0.83, 0, h * 0.974)
                        water.addColorStop(0, "#594d63")
                        water.addColorStop(0.5, "#374755")
                        water.addColorStop(1, "#213b44")
                        ctx.fillStyle = water
                        ctx.fillRect(0, h * 0.81, w, h * 0.18)

                        const reflection = ctx.createRadialGradient(moonX, h * 0.90, 0,
                                                                    moonX, h * 0.90, unit * 0.14)
                        reflection.addColorStop(0, Qt.rgba(0.92, 0.68, 0.53, 0.23))
                        reflection.addColorStop(1, "transparent")
                        ctx.fillStyle = reflection
                        ctx.fillRect(0, h * 0.81, w, h * 0.18)

                        ctx.lineCap = "round"
                        for (let i = 0; i < 25; i++) {
                            const depth = ((i * 37) % 101) / 101
                            const drift = Math.sin(phase * 0.75 + i * 1.4)
                            const x = moonX + w * ((((i * 29) % 53) / 53 - 0.5) * 0.34 + drift * 0.008)
                            const y = h * (0.839 + depth * 0.127)
                            const halfWidth = w * (0.009 + ((i * 11) % 17) * 0.0018) * (1 + bass * 0.8)
                            const shimmer = 0.5 + 0.5 * drift
                            ctx.beginPath()
                            ctx.moveTo(x - halfWidth, y)
                            ctx.quadraticCurveTo(x, y + unit * (0.001 + bass * 0.005), x + halfWidth, y)
                            ctx.strokeStyle = Qt.rgba(1, 0.79, 0.64, 0.08 + shimmer * 0.13 + bass * 0.23)
                            ctx.lineWidth = Math.max(1, unit * (0.001 + depth * 0.002))
                            ctx.stroke()
                        }
                        const extraPads = [[0.125, 0.909, 0.017], [0.22, 0.86, 0.016],
                                           [0.265, 0.943, 0.020], [0.385, 0.908, 0.017],
                                           [0.502, 0.921, 0.014]]
                        for (const [x, y, size] of extraPads)
                            paintLilyPad(ctx, w * x, h * y, unit * size)

                        const croakProgress = Math.min(1, (Date.now() - frogCroakTime) / 380)
                        for (let i = 0; i < frogPads.length; i++) {
                            const [x, y, size] = frogPads[i]
                            const padX = w * x
                            const padY = h * y + Math.sin(phase * 0.6 + i * 2) * unit * 0.002
                            const padSize = unit * size
                            const croak = i === croakingFrog ? Math.sin(Math.PI * croakProgress) : 0
                            if (croak > 0) {
                                const ripple = padSize * (1.05 + croakProgress * 1.1)
                                ctx.beginPath()
                                ctx.ellipse(padX - ripple, padY - ripple * 0.34,
                                            ripple * 2, ripple * 0.68)
                                ctx.strokeStyle = Qt.rgba(0.87, 0.97, 0.55, (1 - croakProgress) * 0.66)
                                ctx.lineWidth = Math.max(1, unit * 0.0018)
                                ctx.stroke()
                            }
                            paintLilyPad(ctx, padX, padY, padSize)
                        }
                        ctx.restore()

                        // A low shadow joins both foundations to the meadow.
                        const farmX = w * 0.74
                        const farmBase = h * 0.865
                        ctx.beginPath()
                        ctx.ellipse(farmX - unit * 0.28, farmBase - unit * 0.01,
                                    unit * 0.63, unit * 0.057)
                        const groundShadow = ctx.createLinearGradient(0, farmBase - unit * 0.01,
                                                                      0, farmBase + unit * 0.047)
                        groundShadow.addColorStop(0, Qt.rgba(0.04, 0.10, 0.08, 0.65))
                        groundShadow.addColorStop(1, "transparent")
                        ctx.fillStyle = groundShadow
                        ctx.fill()
                        paintFarmBuildings(ctx, w, h, 0.62 + bass * 0.26, 0, 1.6, 0.74, 0.865, 1)

                        for (let i = 0; i < frogPads.length; i++) {
                            const [x, y, size] = frogPads[i]
                            const padY = h * y + Math.sin(phase * 0.6 + i * 2) * unit * 0.002
                            const croak = i === croakingFrog ? Math.sin(Math.PI * croakProgress) : 0
                            paintPondFrog(ctx, w * x, padY, unit * size * 0.73, croak)
                        }

                        // Reeds and cattails grow in clumps on the left, right and near banks.
                        const reedClumps = [[0.085, 0.886], [0.074, 0.934], [0.164, 0.979],
                                            [0.36, 0.983], [0.48, 0.966], [0.57, 0.937], [0.59, 0.899]]
                        for (const [bankX, bankY] of reedClumps) {
                            for (let i = 0; i < 6; i++) {
                                const x = w * (bankX + (i - 2.5) * 0.005)
                                const y = h * (bankY + (i % 3) * 0.004)
                                const height = unit * (0.016 + ((i * 13) % 23) * 0.0011)
                                const sway = Math.sin(phase * 0.50 + i * 0.45) * height * 0.18
                                ctx.beginPath()
                                ctx.moveTo(x, y)
                                ctx.quadraticCurveTo(x + height * 0.15, y - height * 0.55, x + sway, y - height)
                                ctx.strokeStyle = i % 2 ? "#53664b" : "#354f41"
                                ctx.lineWidth = Math.max(1, unit * 0.0028)
                                ctx.stroke()

                                if (i === 1 || i === 4) {
                                    const stalkHeight = height * 1.54
                                    const topX = x + sway * 1.8
                                    const topY = y - stalkHeight
                                    ctx.beginPath()
                                    ctx.moveTo(x, y)
                                    ctx.quadraticCurveTo(x, y - stalkHeight * 0.56, topX, topY)
                                    ctx.strokeStyle = "#89966a"
                                    ctx.stroke()

                                    ctx.save()
                                    ctx.translate(topX, topY)
                                    ctx.rotate(sway / height)
                                    ctx.lineCap = "round"
                                    ctx.beginPath()
                                    ctx.moveTo(0, 0)
                                    ctx.lineTo(0, stalkHeight * 0.28)
                                    ctx.strokeStyle = "#694836"
                                    ctx.lineWidth = Math.max(2, unit * 0.007)
                                    ctx.stroke()
                                    ctx.beginPath()
                                    ctx.moveTo(-unit * 0.0014, 0)
                                    ctx.lineTo(-unit * 0.0014, stalkHeight * 0.22)
                                    ctx.strokeStyle = "#9d6c4c"
                                    ctx.lineWidth = Math.max(1, unit * 0.002)
                                    ctx.stroke()
                                    ctx.restore()
                                }
                            }
                        }
                        for (let i = 0; i < 36; i++) {
                            const x = w * (0.065 + ((i * 53) % 127) / 147
                                           + Math.sin(phase * (0.36 + i % 5 * 0.07) + i) * 0.026)
                            const y = h * (0.66 + ((i * 37) % 101) / 340
                                           + Math.cos(phase * 0.68 + i * 1.6) * 0.028)
                            const blink = Math.pow(0.5 + 0.5 * Math.sin(phase * 1.25 + i * 1.74), 3)
                            const light = Math.min(1, 0.10 + blink * 0.62 + spectrum[42 + i % 22] * 0.82)
                            const radius = Math.max(1, unit * (0.0025 + light * 0.002))
                            const glow = ctx.createRadialGradient(x, y, 0, x, y, radius * 5)
                            glow.addColorStop(0, Qt.rgba(0.87, 1, 0.52, light * 0.68))
                            glow.addColorStop(1, "transparent")
                            ctx.fillStyle = glow
                            ctx.fillRect(x - radius * 5, y - radius * 5, radius * 10, radius * 10)
                            ctx.beginPath()
                            ctx.arc(x, y, radius, 0, Math.PI * 2)
                            ctx.fillStyle = Qt.rgba(1, 0.97, 0.66, light)
                            ctx.fill()
                        }
                    }

                    onPaint: {
                        const ctx = getContext("2d")
                        const w = width, h = height, cx = w / 2, cy = h / 2
                        const scale = Math.min(w, h)
                        const spectrum = backend.spectrum, wave = backend.wave, level = backend.level
                        const turn = Math.PI * 2
                        ctx.reset()
                        if (win.mode === 14) {
                            const now = Date.now()
                            const time = Math.max(0, (now - nightSceneStart) / 1000)
                            const beatAge = Math.max(0, (now - sceneBeatTime) / 1000)
                            SharkAttack.paint(ctx, w, h, time, spectrum, level,
                                              sharkImageReady ? sharkImage : null, beatAge)
                            return
                        }
                        if (win.mode === 13) {
                            const now = Date.now()
                            const time = Math.max(0, (now - nightSceneStart) / 1000)
                            const beatAge = Math.max(0, (now - sceneBeatTime) / 1000)
                            const musicLevel = !backend.demo && backend.state === 1
                                && now - lastSystemAudioFrame < 250 ? level : 0
                            if (win.weatherWindowOverlay)
                                ChristmasMorning.paintThroughWindow(ctx, w, h, time, beatAge, musicLevel)
                            else
                                ChristmasMorning.paint(ctx, w, h, time, beatAge, musicLevel)
                            return
                        }
                        if (win.mode === 12) {
                            const now = Date.now()
                            ChristmasFarm.paint(ctx, w, h, spectrum, Math.max(0, (now - nightSceneStart) / 1000),
                                                Math.max(0, (now - sceneBeatTime) / 1000))
                            if (win.weatherWindowOverlay)
                                paintWeatherWindow(ctx, w, h, 0, 0, 0, true, Math.max(0, (now - elfPeekStart) / 1000))
                            return
                        }
                        if (win.mode === 11) {
                            paintFireflyHollow(ctx, w, h, spectrum)
                            if (win.weatherWindowOverlay)
                                paintWeatherWindow(ctx, w, h, 0, 0, 0, false)
                            return
                        }
                        if (win.mode === 10) {
                            paintHarvestNight(ctx, w, h, spectrum, level)
                            if (win.weatherWindowOverlay)
                                paintWeatherWindow(ctx, w, h, 0, 0, 0, false)
                            return
                        }
                        if (win.mode === 9) {
                            const descent = blastDescentMs / 1000
                            const age = blastStart ? (Date.now() - blastStart) / 1000 - descent : -descent
                            paintAftershock(ctx, w, h, age)
                            if (blastStart && age < 0)
                                paintFallingBlast(ctx, w, h, Math.max(0, 1 + age / descent))
                            paintAftershockRain(ctx, w, h, level)
                            if (win.weatherWindowOverlay) {
                                const glare = age >= 0 ? Math.exp(-age * 3.8) : 0
                                paintWeatherWindow(ctx, w, h, glare, w * 0.43, h * 0.63, true)
                                paintAftershockWindowDust(ctx, w, h, age)
                                paintAftershockWindowBlackout(ctx, w, h, age, level)
                            }
                            return
                        }
                        if (win.mode === 8) {
                            const rotation = rainTravel * 1.52
                            paintMidnightLighthouse(ctx, w, h, spectrum, rotation)
                            if (win.weatherWindowOverlay) {
                                const facing = Math.max(0, -Math.cos(rotation))
                                const glare = Math.pow(facing, 5)
                                const x = w * (0.32 + Math.sin(rotation) * 0.19)
                                const y = h * 0.76 - scale * 0.26
                                paintWeatherWindow(ctx, w, h, glare, x, y, true)
                            }
                            return
                        }
                        if (win.mode === 7) {
                            paintRainbowRain(ctx, w, h, spectrum)
                            if (win.weatherWindowOverlay)
                                paintWeatherWindow(ctx, w, h, 0, 0, 0, false)
                            return
                        }
                        if (win.mode === 6) {
                            const now = Date.now()
                            const age = Math.max(0, now - stormFlashTime)
                            const rainTime = Math.max(0, (now - nightSceneStart) / 1000)
                            paintStormClouds(ctx, w, h, spectrum, age, rainTime)
                            if (win.weatherWindowOverlay)
                                paintWeatherWindow(ctx, w, h, stormFlashStrength * Math.exp(-age / 152),
                                                   w * (stormFlashX * 0.91 + 0.065), h * 0.34, false, -1, rainTime)
                            return
                        }
                        if (win.mode === 5) {
                            paintRexFootprint(ctx, w, h, spectrum)
                            return
                        }
                        if (win.mode === 4) {
                            paintNeonJungle(ctx, w, h, spectrum, level)
                            paintBongoGorilla(ctx, w, h, spectrum, level)
                            return
                        }
                        if (win.mode === 3) {
                            paintNinja(ctx, w, h, spectrum, level)
                            return
                        }
                        ctx.fillStyle = "#070914"
                        ctx.fillRect(0, 0, w, h)
                        const haloX = cx + Math.sin(phase * 0.22) * w * 0.13
                        const haloY = cy + Math.cos(phase * 0.18) * h * 0.12
                        const ambient = ctx.createRadialGradient(haloX, haloY, 0,
                                                                 haloX, haloY, Math.max(cx, cy))
                        ambient.addColorStop(0, ink(30, 0.13 + level * 0.24))
                        ambient.addColorStop(0.5, ink(53, 0.08 + level * 0.05))
                        ambient.addColorStop(1, ink(53, 0))
                        ctx.fillStyle = ambient
                        ctx.fillRect(0, 0, w, h)
                        for (let i = 0; i < 76; i++) {
                            const x = w * ((i * 137 + 41) % 809) / 809
                            const y = h * ((i * 97 + 67) % 337) / 337
                            const flicker = 0.12 + (1 + Math.sin(i * 1.7 + phase * 0.8)) * 0.08
                            ctx.fillStyle = ink(i, flicker)
                            ctx.fillRect(x, y, i % 7 === 0 ? 2 : 1, i % 7 === 0 ? 2 : 1)
                        }

                        switch (win.mode) {
                        case 0: {
                            const step = w * 0.86 / spectrum.length
                            const floor = h * 0.78
                            const wash = ctx.createLinearGradient(0, floor, 0, h)
                            wash.addColorStop(0, ink(40, 0.16))
                            wash.addColorStop(1, ink(40, 0))
                            ctx.fillStyle = wash
                            ctx.fillRect(w * 0.05, floor, w * 0.90, h - floor)
                            for (let i = 0; i < spectrum.length; i++) {
                                const value = spectrum[i], x = w * 0.07 + i * step
                                const bar = 2 + Math.pow(value, 1.32) * h * 0.61
                                const top = floor - bar
                                const gradient = ctx.createLinearGradient(0, top, 0, floor)
                                gradient.addColorStop(0, ink(i, 0.96))
                                gradient.addColorStop(1, ink(i + 13, 0.24))
                                ctx.fillStyle = ink(i, value * 0.13)
                                ctx.fillRect(x - 2, top - 2, step * 0.66 + 4, bar + 2)
                                ctx.fillStyle = gradient
                                ctx.fillRect(x, top, step * 0.66, bar)
                                ctx.fillStyle = Qt.rgba(0.82, 0.93, 1, 0.18 + value * 0.63)
                                ctx.fillRect(x, top, step * 0.66, Math.min(2, bar))
                                ctx.fillStyle = ink(i, value * 0.25)
                                ctx.fillRect(x, floor + 5, step * 0.66, bar * 0.16)
                            }
                            break
                        }
                        case 1: {
                            for (let trace = 2; trace >= 0; trace--) {
                                ctx.beginPath()
                                for (let i = 0; i < wave.length; i++) {
                                    const x = w * (0.05 + 0.90 * i / (wave.length - 1))
                                    const y = cy + wave[i] * h * (trace === 0 ? 0.43 : 0.28)
                                              + trace * 11 * Math.cos(i * 0.033 + phase)
                                    vertex(ctx, i, x, y)
                                }
                                glowStroke(ctx, 16 + trace * 12, trace === 0 ? 2.4 : 1,
                                           trace === 0 ? 1 : 0.43)
                            }
                            break
                        }
                        case 2: {
                            const base = scale * (0.18 + 0.035 * level)
                            const disc = ctx.createRadialGradient(cx, cy, base * 0.65, cx, cy, base)
                            disc.addColorStop(0, ink(32, 0))
                            disc.addColorStop(1, ink(32, 0.2 + level * 0.25))
                            ctx.beginPath()
                            ctx.arc(cx, cy, base, 0, turn)
                            ctx.fillStyle = disc
                            ctx.fill()
                            glowStroke(ctx, 22, 1, 0.6)
                            for (let i = 0; i < 128; i++) {
                                const a = i * turn / 128 + phase * 0.27
                                const j = i < 64 ? i : 127 - i
                                const reach = base + 4 + spectrum[j] * scale * 0.24
                                ctx.strokeStyle = ink(j, 0.8)
                                ctx.lineWidth = 2.2
                                ctx.beginPath()
                                ctx.moveTo(cx + Math.cos(a) * base, cy + Math.sin(a) * base)
                                ctx.lineTo(cx + Math.cos(a) * reach, cy + Math.sin(a) * reach)
                                ctx.stroke()
                            }
                            break
                        }
                        }
                    }
                }

                TapHandler { onDoubleTapped: win.toggleFull() }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 16
                    visible: !backend.demo && backend.state !== 1
                    color: "#e0e8ff"
                    font.pixelSize: 14
                    text: backend.state === 2 ? qsTr("System audio unavailable")
                        : qsTr("Connecting to system audio…")
                }
            }

            RowLayout {
                visible: !win.full
                Layout.fillWidth: true
                spacing: 10
                ToolButton { text: "‹"; Accessible.name: qsTr("Previous mode"); onClicked: win.advance(-1) }
                ComboBox {
                    id: modePicker
                    objectName: "modePicker"
                    Layout.preferredWidth: 210
                    currentIndex: win.mode
                    model: win.modes
                    onActivated: index => win.mode = index
                    Accessible.name: qsTr("Visualization mode")
                }
                ToolButton { text: "›"; Accessible.name: qsTr("Next mode"); onClicked: win.advance(1) }
                ColumnLayout {
                    visible: win.windowScene
                    spacing: 0
                    CheckBox {
                        objectName: "weatherWindowOverlay"
                        text: qsTr("Window overlay")
                        checked: win.weatherWindowOverlay
                        onToggled: win.weatherWindowOverlay = checked
                    }
                    CheckBox {
                        objectName: "moonPulse"
                        visible: win.mode === 8
                        text: qsTr("Moon pulse")
                        checked: win.moonPulse
                        onToggled: win.moonPulse = checked
                    }
                }
                Label {
                    visible: !win.windowScene && (win.width >= 800 || backend.demo)
                    text: qsTr("← / → to switch · F for fullscreen")
                    opacity: 0.66
                }
                Item { Layout.fillWidth: true }
                Button {
                    visible: !backend.demo
                    text: qsTr("Reconnect")
                    onClicked: backend.connectAudio()
                }
                RowLayout {
                    Layout.preferredWidth: 112
                    Layout.maximumWidth: 112
                    spacing: 3
                    Accessible.role: Accessible.ProgressBar
                    Accessible.name: qsTr("Audio level")
                    Repeater {
                        model: 12
                        Rectangle {
                            required property int index
                            Layout.fillWidth: true
                            Layout.preferredHeight: 6 + index
                            Layout.alignment: Qt.AlignVCenter
                            radius: 2
                            color: backend.level * 13 > index ? theme.accent : theme.foreground
                            opacity: backend.level * 13 > index ? 0.72 + index / 45 : 0.12
                        }
                    }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "white"
            opacity: visual.blastExposure
            visible: win.mode === 9 && opacity > 0
            Accessible.ignored: true
        }
    }
}
