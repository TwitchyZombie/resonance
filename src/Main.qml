import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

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
    readonly property var paletteNames: [qsTr("Aurora"), qsTr("Ember"), qsTr("Ultraviolet")]
    function cyclePalette() { paletteIndex = (paletteIndex + 1) % paletteNames.length }
    readonly property bool full: visibility === Window.FullScreen
    readonly property var modes: [qsTr("Spectrum"), qsTr("Waveform"), qsTr("Orbit"),
        qsTr("Tunnel"), qsTr("Particles"), qsTr("Waterfall"), qsTr("Terrain"), qsTr("Bloom")]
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
    Shortcut { sequence: "4"; onActivated: win.mode = 3 }
    Shortcut { sequence: "5"; onActivated: win.mode = 4 }
    Shortcut { sequence: "6"; onActivated: win.mode = 5 }
    Shortcut { sequence: "7"; onActivated: win.mode = 6 }
    Shortcut { sequence: "8"; onActivated: win.mode = 7 }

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
                    property var history: []
                    property real phase: 0
                    readonly property var palettes: [
                        [Qt.rgba(0.17, 0.98, 0.76, 1), Qt.rgba(0.34, 0.49, 1, 1), Qt.rgba(0.83, 0.44, 1, 1)],
                        [Qt.rgba(1, 0.33, 0.42, 1), Qt.rgba(1, 0.61, 0.27, 1), Qt.rgba(1, 0.88, 0.55, 1)],
                        [Qt.rgba(0.39, 0.31, 1, 1), Qt.rgba(0.86, 0.28, 1, 1), Qt.rgba(0.55, 0.82, 1, 1)]
                    ]
                    readonly property var colors: palettes[win.paletteIndex]
                    onColorsChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()

                    Connections {
                        target: backend
                        function onFrameChanged() {
                            visual.history.push(backend.spectrum)
                            if (visual.history.length > 76)
                                visual.history.shift()
                            visual.phase += 0.016 + backend.level * 0.12
                            visual.requestPaint()
                        }
                    }
                    Connections {
                        target: win
                        function onModeChanged() { visual.requestPaint() }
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

                    onPaint: {
                        const ctx = getContext("2d")
                        const w = width, h = height, cx = w / 2, cy = h / 2
                        const scale = Math.min(w, h)
                        const spectrum = backend.spectrum, wave = backend.wave, level = backend.level
                        const turn = Math.PI * 2
                        ctx.reset()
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
                        case 3: {
                            for (let ring = 15; ring >= 0; ring--) {
                                const depth = (ring + (phase * 0.21) % 1) / 16
                                const radius = scale * (0.025 + 0.40 * depth * depth)
                                ctx.beginPath()
                                for (let j = 0; j < 60; j++) {
                                    const a = j * turn / 60 + phase * 0.14 + depth
                                    const band = spectrum[j < 30 ? j * 2 : (59 - j) * 2]
                                    const r = radius * (1 + 0.43 * band)
                                    vertex(ctx, j, cx + Math.cos(a) * r * 1.23, cy + Math.sin(a) * r)
                                }
                                ctx.closePath()
                                glowStroke(ctx, ring * 5, 1 + level * 2, 0.25 + depth * 0.62)
                            }
                            break
                        }
                        case 4: {
                            for (let i = 0; i < 220; i++) {
                                const band = spectrum[i % 64]
                                const a = i * 2.399963 + phase * (0.13 + (i % 5) * 0.021)
                                const spread = ((i * 73) % 221) / 220
                                const r = scale * (0.08 + 0.27 * spread + 0.16 * band)
                                const x = cx + Math.cos(a) * r * (1 + 0.4 * spread)
                                const y = cy + Math.sin(a) * r
                                const size = 1 + 4 * band
                                ctx.fillStyle = ink(i, band * 0.17)
                                ctx.beginPath()
                                ctx.arc(x, y, size * 2.7, 0, turn)
                                ctx.fill()
                                ctx.fillStyle = ink(i, 0.28 + band * 0.72)
                                ctx.beginPath()
                                ctx.arc(x, y, size, 0, turn)
                                ctx.fill()
                            }
                            break
                        }
                        case 5: {
                            const cellW = w * 0.86 / 64, cellH = h * 0.82 / 76
                            for (let age = 0; age < history.length; age++) {
                                const slice = history[history.length - 1 - age]
                                for (let i = 0; i < slice.length; i++) {
                                    const value = slice[i]
                                    if (value < 0.02) continue
                                    ctx.fillStyle = ink(i, Math.pow(value, 1.4) * (1 - age / 100))
                                    ctx.fillRect(w * 0.07 + i * cellW, h * 0.09 + age * cellH,
                                                 cellW + 0.5, cellH + 0.5)
                                }
                            }
                            break
                        }
                        case 6: {
                            for (let row = 13; row >= 0; row--) {
                                const data = history[Math.max(0, history.length - 1 - row * 3)] || spectrum
                                const depth = row / 13, span = w * (0.92 - depth * 0.46)
                                const base = h * (0.88 - depth * 0.58)
                                ctx.beginPath()
                                for (let i = 0; i < data.length; i++) {
                                    const x = cx + span * (i / 63 - 0.5)
                                    vertex(ctx, i, x, base - data[i] * h * (0.24 - depth * 0.11))
                                }
                                glowStroke(ctx, row * 5, 1.4, 0.88 - depth * 0.47)
                            }
                            break
                        }
                        case 7: {
                            for (let layer = 7; layer >= 0; layer--) {
                                ctx.beginPath()
                                for (let i = 0; i <= 180; i++) {
                                    const a = i * turn / 180
                                    const petals = 0.55 + 0.45 * Math.cos(6 * a + phase * 0.55 + layer * 0.25)
                                    const band = spectrum[(Math.floor(i / 3) + layer * 3) % 60]
                                    const r = scale * (0.11 + layer * 0.021 + petals * (0.07 + level * 0.11)
                                                       + band * 0.065)
                                    vertex(ctx, i, cx + Math.cos(a) * r, cy + Math.sin(a) * r)
                                }
                                ctx.closePath()
                                ctx.fillStyle = ink(layer * 12, 0.025 + level * 0.06)
                                ctx.fill()
                                glowStroke(ctx, layer * 12, 1.7, 0.9 - layer * 0.063)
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
                    visible: !backend.demo && (backend.state !== 1 || backend.level < 0.004)
                    color: "#e0e8ff"
                    font.pixelSize: 14
                    text: backend.state === 2 ? qsTr("System audio unavailable")
                        : backend.state === 0 ? qsTr("Connecting to system audio…")
                        : qsTr("Play something on your default audio output")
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
                    Layout.preferredWidth: 180
                    currentIndex: win.mode
                    model: win.modes
                    onActivated: index => win.mode = index
                    Accessible.name: qsTr("Visualization mode")
                }
                ToolButton { text: "›"; Accessible.name: qsTr("Next mode"); onClicked: win.advance(1) }
                Label {
                    visible: win.width >= 800 || backend.demo
                    text: qsTr("1–8 to switch · F for fullscreen")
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
    }
}
