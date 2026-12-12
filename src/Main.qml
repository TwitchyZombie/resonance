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
    readonly property bool full: visibility === Window.FullScreen
    readonly property var modes: [qsTr("Spectrum"), qsTr("Waveform"), qsTr("Orbit"),
        qsTr("Tunnel"), qsTr("Particles"), qsTr("Waterfall"), qsTr("Terrain"), qsTr("Bloom")]
    function advance(step) { mode = (mode + step + modes.length) % modes.length }
    function toggleFull() { if (full) showNormal(); else showFullScreen() }

    Shortcut { sequence: "Left"; onActivated: win.advance(-1) }
    Shortcut { sequence: "Right"; onActivated: win.advance(1) }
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
                ColumnLayout {
                    spacing: 2
                    Label { text: "Resonance"; font.pixelSize: 28; font.weight: Font.DemiBold }
                    Label {
                        text: backend.demo ? qsTr("Demo signal") : qsTr("System audio")
                        opacity: 0.72
                        font.pixelSize: 13
                    }
                }
                Item { Layout.fillWidth: true }
                Button {
                    text: backend.demo ? qsTr("Use system audio") : qsTr("Demo")
                    onClicked: backend.demo = !backend.demo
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
                    property color accent: theme.accent
                    onAccentChanged: requestPaint()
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
                        const amount = (Math.sin(index * 0.065) + 1) / 2
                        return Qt.rgba(accent.r * (1 - amount) + 0.24 * amount,
                                       accent.g * (1 - amount) + 0.70 * amount,
                                       accent.b * (1 - amount) + 1.0 * amount, opacity)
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
                        const ambient = ctx.createRadialGradient(cx, cy, 0, cx, cy, Math.max(cx, cy))
                        ambient.addColorStop(0, "#1d213c")
                        ambient.addColorStop(1, "#090b16")
                        ctx.fillStyle = ambient
                        ctx.fillRect(0, 0, w, h)
                        ctx.lineWidth = 1
                        ctx.strokeStyle = "#252a42"
                        ctx.beginPath()
                        for (let i = 1; i < 8; i++) {
                            const x = w * i / 8, y = h * i / 8
                            ctx.moveTo(x, 0); ctx.lineTo(x, h)
                            ctx.moveTo(0, y); ctx.lineTo(w, y)
                        }
                        ctx.stroke()

                        switch (win.mode) {
                        case 0: {
                            const step = w * 0.86 / spectrum.length
                            for (let i = 0; i < spectrum.length; i++) {
                                const value = spectrum[i], x = w * 0.07 + i * step
                                const bar = 2 + value * h * 0.61, floor = h * 0.78
                                ctx.fillStyle = ink(i, 0.65 + value * 0.35)
                                ctx.fillRect(x, floor - bar, step * 0.64, bar)
                                ctx.fillStyle = ink(i, 0.2)
                                ctx.fillRect(x, floor + 5, step * 0.64, bar * 0.18)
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
                                ctx.lineWidth = trace === 0 ? 3 : 1
                                ctx.strokeStyle = ink(16 + trace * 12, trace === 0 ? 1 : 0.4)
                                ctx.stroke()
                            }
                            break
                        }
                        case 2: {
                            const base = scale * (0.18 + 0.035 * level)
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
                                const radius = scale * (0.025 + 0.49 * depth * depth)
                                ctx.beginPath()
                                for (let j = 0; j < 60; j++) {
                                    const a = j * turn / 60 + phase * 0.14 + depth
                                    const band = spectrum[j < 30 ? j * 2 : (59 - j) * 2]
                                    const r = radius * (1 + 0.43 * band)
                                    vertex(ctx, j, cx + Math.cos(a) * r * 1.23, cy + Math.sin(a) * r)
                                }
                                ctx.closePath()
                                ctx.strokeStyle = ink(ring * 5, 0.25 + depth * 0.62)
                                ctx.lineWidth = 1 + level * 2
                                ctx.stroke()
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
                                ctx.fillStyle = ink(i, 0.34 + band * 0.66)
                                ctx.beginPath()
                                ctx.arc(x, y, 1 + 4 * band, 0, turn)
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
                                    ctx.fillStyle = ink(i, value * value * (1 - age / 125))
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
                                ctx.lineWidth = 1.6
                                ctx.strokeStyle = ink(row * 5, 0.88 - depth * 0.47)
                                ctx.stroke()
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
                                ctx.strokeStyle = ink(layer * 12, 0.9 - layer * 0.063)
                                ctx.lineWidth = 2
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
                ProgressBar {
                    Accessible.name: qsTr("Audio level")
                    Layout.preferredWidth: 100
                    value: backend.level
                }
            }
        }
    }
}
