.pragma library

function oval(ctx, x, y, rx, ry, fill) {
    ctx.beginPath()
    ctx.ellipse(x - rx, y - ry, rx * 2, ry * 2)
    ctx.fillStyle = fill
    ctx.fill()
}

function sky(ctx, w, horizon, moonX, unit, time) {
    const light = ctx.createLinearGradient(0, 0, 0, horizon)
    light.addColorStop(0, "#070d18")
    light.addColorStop(0.65, "#172333")
    light.addColorStop(1, "#3a4650")
    ctx.fillStyle = light
    ctx.fillRect(0, 0, w, horizon + 2)

    const moonY = horizon * 0.38
    const radius = unit * 0.046
    const halo = ctx.createRadialGradient(moonX, moonY, radius * 0.4, moonX, moonY, radius * 4.8)
    halo.addColorStop(0, "rgba(208,223,230,0.54)")
    halo.addColorStop(0.37, "rgba(149,180,203,0.23)")
    halo.addColorStop(1, "transparent")
    ctx.fillStyle = halo
    ctx.fillRect(moonX - radius * 4.8, 0, radius * 9.6, horizon)
    oval(ctx, moonX, moonY, radius, radius, "#e5e7d9")
    for (const [dx, dy, size] of [[-0.35, -0.24, 0.31], [0.22, 0.33, 0.29],
                                  [0.34, -0.42, 0.19], [-0.44, 0.28, 0.17],
                                  [0.02, -0.44, 0.12], [0.34, 0.02, 0.13]]) {
        oval(ctx, moonX + radius * dx, moonY + radius * dy, radius * size,
             radius * size * 0.71, "rgba(112,129,133,0.26)")
    }

    for (let i = 0; i < 26; i++) {
        const speed = 0.052 + i % 5 * 0.016
        const x = w * (((i * 0.382 + time * speed) % 1) * 1.8 - 0.4)
        const y = horizon * (0.13 + (i * 0.231 % 1) * 0.85)
        const rx = w * (0.10 + i % 4 * 0.048)
        const ry = horizon * (0.08 + i % 4 * 0.056)
        ctx.save()
        ctx.translate(x, y)
        ctx.scale(1, ry / rx)
        const cloud = ctx.createRadialGradient(0, 0, rx * 0.11, 0, 0, rx)
        cloud.addColorStop(0, i % 5 === 0 ? "rgba(86,103,117,0.42)" : "rgba(8,15,25,0.81)")
        cloud.addColorStop(0.53, i % 5 === 0 ? "rgba(60,77,94,0.24)" : "rgba(14,23,35,0.52)")
        cloud.addColorStop(1, "transparent")
        ctx.fillStyle = cloud
        ctx.fillRect(-rx, -rx, rx * 2, rx * 2)
        ctx.restore()
    }
}

function moonReflection(ctx, w, h, horizon, moonX, time, energy) {
    for (let i = 0; i < 145; i++) {
        const depth = (i * 0.618034) % 1
        const seed = Math.sin(i * 12.9898) * 43758.5453
        const offset = (seed - Math.floor(seed) - 0.5) * 1.64
            + Math.sin(i * 2.39996 + time * (1.4 + depth)) * 0.18
        const width = w * (0.02 + depth * 0.13)
        const x = moonX + offset * width
        const y = horizon + (h - horizon) * depth
            + Math.sin(x / w * 31 - time * 4 + i) * h * depth * 0.018
        const length = w * (0.0016 + depth * 0.019) * (0.52 + i % 7 * 0.22)
        const glint = Math.max(0, Math.sin(i * 3.7 + time * 3.1))
        ctx.beginPath()
        ctx.moveTo(x - length, y)
        ctx.quadraticCurveTo(x, y - h * depth * 0.013, x + length, y + h * depth * 0.002)
        ctx.lineWidth = h * (0.0012 + depth * 0.005)
        ctx.strokeStyle = Qt.rgba(0.75, 0.84, 0.85,
                                  (0.14 + glint * (0.28 + energy * 0.11)) * (1 - Math.abs(offset) * 0.75))
        ctx.stroke()
    }
}

function stormRain(ctx, w, h, unit, time) {
    for (let layer = 0; layer < 3; layer++) {
        const speed = 0.95 + layer * 0.62
        const length = unit * (0.028 + layer * 0.026)
        ctx.beginPath()
        for (let i = layer; i < 255; i += 3) {
            const x = w * ((i * 0.618034 + time * speed * 0.24) % 1)
            const y = h * ((i * 0.754878 + time * speed) % 1)
            const slant = length * (0.39 + Math.sin(time * 3.4) * 0.08)
            ctx.moveTo(x, y)
            ctx.lineTo(x + slant, y + length * (0.65 + i % 5 * 0.13))
        }
        ctx.lineWidth = Math.max(0.55, unit * (0.0009 + layer * 0.00072))
        ctx.strokeStyle = Qt.rgba(0.70, 0.83, 0.91, 0.08 + layer * 0.055)
        ctx.stroke()
    }
}

function waveY(x, w, base, depth, time, energy) {
    return base + depth * (Math.sin(x / w * 16 + time * 2.4) * (0.68 + energy * 0.8)
                           + Math.sin(x / w * 34 - time * 3.2) * 0.39
                           + Math.sin(x / w * 57 + time * 4.8) * 0.15)
}

function water(ctx, w, h, horizon, time, energy) {
    const sea = ctx.createLinearGradient(0, horizon, 0, h)
    sea.addColorStop(0, "#344957")
    sea.addColorStop(0.26, "#1d3546")
    sea.addColorStop(0.72, "#132b39")
    sea.addColorStop(1, "#071824")
    ctx.fillStyle = sea
    ctx.fillRect(0, horizon, w, h - horizon)

    for (let i = 1; i <= 15; i++) {
        const depth = Math.pow(i / 15, 1.8)
        const crest = horizon + (h - horizon) * depth
        const swell = h * depth * (0.058 + energy * 0.025)
        const speed = time * (1.18 + depth * 0.52)
        ctx.beginPath()
        ctx.moveTo(0, waveY(0, w, crest, swell, speed + i, energy))
        for (let step = 1; step <= 40; step++) {
            const x = w * step / 40
            ctx.lineTo(x, waveY(x, w, crest, swell, speed + i, energy))
        }
        for (let step = 40; step >= 0; step--) {
            const x = w * step / 40
            const trough = crest + h * (0.002 + depth * 0.021)
            ctx.lineTo(x, waveY(x, w, trough, swell * 0.72, speed + i + 0.12, energy))
        }
        ctx.closePath()
        ctx.fillStyle = i % 3 === 0 ? "rgba(117,150,150,0.16)" : "rgba(10,32,42,0.23)"
        ctx.fill()
    }

    for (let i = 0; i < 325; i++) {
        const distance = Math.pow((i * 0.618034) % 1, 1.9)
        const phase = i * 2.39996
        const x = w * ((i * 0.754878 + time * (0.009 + distance * 0.009)) % 1)
        const y = horizon + (h - horizon) * distance
            + Math.sin(time * 2.9 + phase) * h * distance * 0.011
        const spread = w * (0.004 + distance * 0.068) * (0.52 + i % 7 * 0.14)
        const glint = Math.max(0, Math.sin(time * 2.3 + phase))
        ctx.beginPath()
        ctx.moveTo(x - spread, y)
        ctx.quadraticCurveTo(x, y - h * (0.001 + distance * 0.014), x + spread, y)
        ctx.lineWidth = Math.max(0.55, h * distance * 0.003)
        ctx.strokeStyle = i % 3 === 0
            ? Qt.rgba(0.78, 0.84, 0.81, 0.12 + glint * (0.23 + energy * 0.16))
            : Qt.rgba(0.035, 0.10, 0.14, 0.17 + glint * 0.18)
        ctx.stroke()
    }
}

function surfaceWake(ctx, x, y, unit, time, strength) {
    for (let i = 0; i < 6; i++) {
        const length = unit * (0.044 + i * 0.019) * strength
        const shift = i * unit * 0.009
        ctx.beginPath()
        ctx.moveTo(x - length - shift, y + shift * 0.53)
        ctx.quadraticCurveTo(x - length * 0.36, y + shift * 0.09 + Math.sin(time * 8 + i) * 2, x, y)
        ctx.strokeStyle = Qt.rgba(0.73, 0.86, 0.86, 0.27 - i * 0.03)
        ctx.lineWidth = unit * 0.002
        ctx.stroke()
    }
}

function buoy(ctx, x, y, unit, time, beatAge) {
    ctx.save()
    ctx.translate(x, y)
    ctx.scale(unit / 560, unit / 560)
    ctx.rotate(Math.sin(time * 3.2) * 0.15)
    const blink = beatAge < 0.25 ? Math.exp(-beatAge / 0.090) : 0
    oval(ctx, 0, 3, 12, 3, "rgba(134,154,153,0.37)")
    oval(ctx, 0, 0, 7.5, 3.6, "#70514d")
    ctx.beginPath()
    ctx.moveTo(-5.8, -1)
    ctx.lineTo(-2.1, -23)
    ctx.lineTo(2.1, -23)
    ctx.lineTo(5.8, -1)
    ctx.moveTo(-4.4, -9)
    ctx.lineTo(4.4, -9)
    ctx.moveTo(-3.1, -17)
    ctx.lineTo(3.1, -17)
    ctx.lineWidth = 1.35
    ctx.strokeStyle = "#9b8981"
    ctx.stroke()
    if (blink > 0) {
        const halo = ctx.createRadialGradient(0, -25, 0, 0, -25, 18)
        halo.addColorStop(0, Qt.rgba(1, 0.18, 0.12, blink * 0.80))
        halo.addColorStop(0.42, Qt.rgba(0.88, 0.055, 0.025, blink * 0.25))
        halo.addColorStop(1, "transparent")
        ctx.fillStyle = halo
        ctx.fillRect(-18, -43, 36, 36)
        oval(ctx, 0, 5, 9, 1.8, Qt.rgba(0.82, 0.17, 0.12, blink * 0.22))
    }
    oval(ctx, 0, -25, 2.45, 2.15, blink > 0.10 ? "#ff6552" : "#522b33")
    ctx.restore()
}

function dinghy(ctx, x, y, unit, damage, time, heel) {
    ctx.save()
    ctx.translate(x, y)
    ctx.scale(unit / 560, unit / 560)
    surfaceWake(ctx, 19, 8, 250, time, 0.78 * (1 - damage))
    ctx.globalAlpha = 1 - damage * damage
    ctx.rotate(heel + damage * 1.46)
    ctx.translate(0, damage * 15)

    ctx.beginPath()
    ctx.moveTo(-29, -4)
    ctx.quadraticCurveTo(0, 0, 31, -9)
    ctx.quadraticCurveTo(22, 6, 14, 8)
    ctx.lineTo(-20, 8)
    ctx.closePath()
    ctx.fillStyle = "#76614c"
    ctx.fill()
    ctx.beginPath()
    ctx.moveTo(-28, -4)
    ctx.quadraticCurveTo(0, 0, 30, -8)
    ctx.lineWidth = 2.5
    ctx.strokeStyle = "#d9c8a9"
    ctx.stroke()

    ctx.fillStyle = "#4b4840"
    ctx.fillRect(-4, -55, 2, 56)
    ctx.beginPath()
    ctx.moveTo(-2, -54)
    ctx.quadraticCurveTo(13 + Math.sin(time * 4) * 2, -42, 22, -12)
    ctx.lineTo(-2, -9)
    ctx.closePath()
    const canvas = ctx.createLinearGradient(-4, -35, 22, -20)
    canvas.addColorStop(0, "#d8ceba")
    canvas.addColorStop(0.58, "#f1e7d0")
    canvas.addColorStop(1, "#b6b3aa")
    ctx.fillStyle = canvas
    ctx.fill()
    ctx.beginPath()
    ctx.moveTo(-2, -11)
    ctx.lineTo(23, -13)
    ctx.lineWidth = 1.5
    ctx.strokeStyle = "#756b5d"
    ctx.stroke()
    oval(ctx, 13, -5, 5, 5.2, "#3d4748")
    oval(ctx, 14, -10, 3.2, 3.6, "#ab8770")
    ctx.restore()
}

function dorsal(ctx, image, x, y, unit, time, reveal, heading) {
    if (Math.abs(heading) < 0.05 || reveal <= 0)
        return

    ctx.save()
    ctx.translate(x, y)
    ctx.scale(unit / 560, unit / 560)
    ctx.scale(heading, 1)
    surfaceWake(ctx, 12, 1, 460, time, reveal)

    // Sample the dorsal fin from the same image used in the breach.
    ctx.beginPath()
    ctx.rect(-55, -65, 110, 65)
    ctx.clip()
    ctx.drawImage(image, 553, 0, 264, 128, -45, -48 * reveal, 98, 48)
    ctx.restore()
}

const jawMask = [[1104, 279], [1123, 274], [1153, 289], [1195, 311],
                 [1213, 303], [1230, 359], [1178, 379], [1107, 362], [1089, 325]]
const jawCutout = jawMask.slice().reverse()

function jawPath(ctx, points) {
    if (!points.length)
        return
    ctx.moveTo(points[0][0], points[0][1])
    for (let i = 1; i < points.length; i++)
        ctx.lineTo(points[i][0], points[i][1])
    ctx.closePath()
}

function aboveWater(points, waterline) {
    const visible = []
    let previous = points[points.length - 1]
    let previousDepth = previous[1] - waterline(previous[0])
    for (const point of points) {
        const depth = point[1] - waterline(point[0])
        if ((depth <= 0) !== (previousDepth <= 0)) {
            const mix = previousDepth / (previousDepth - depth)
            const x = previous[0] + (point[0] - previous[0]) * mix
            visible.push([x, waterline(x)])
        }
        if (depth <= 0)
            visible.push(point)
        previous = point
        previousDepth = depth
    }
    return visible
}

function sharkAtSurface(ctx, image, w, h, x, y, unit, pitch, time, energy, leap, gape, roll) {
    const surface = h * 0.627
    const swell = h * 0.006
    const scale = unit / 560
    const widthScale = 415 / 1300
    const heightScale = 138 / 433
    const waterline = edge => waveY(edge, w, surface, swell, time, energy)
    const project = (point, angle = 0) => {
        const dx = point[0] - 1104
        const dy = point[1] - 279
        const px = (-238 + (1104 + Math.cos(angle) * dx - Math.sin(angle) * dy) * widthScale) * scale
        const py = (-101 + (279 + Math.sin(angle) * dx + Math.cos(angle) * dy) * heightScale) * scale
        return [x + Math.cos(pitch) * px - Math.sin(pitch) * py,
                y + Math.sin(pitch) * px + Math.cos(pitch) * py]
    }
    const positionImage = () => {
        ctx.translate(x, y)
        ctx.rotate(pitch)
        ctx.scale(scale, scale)
        ctx.translate(-238, -101)
        ctx.scale(widthScale, heightScale)
    }
    const bodyCut = jawCutout.map(point => project(point))
    const lowerJaw = jawMask.map(point => project(point, gape))

    // Each draw gets one clip, with the jaw and waterline already in scene coordinates.
    for (const submerged of [true, false]) {
        ctx.save()
        ctx.globalAlpha = submerged ? 0.085 : 1
        ctx.beginPath()
        if (submerged) {
            ctx.rect(0, 0, w, h)
        } else {
            ctx.moveTo(0, 0)
            ctx.lineTo(w, 0)
            for (let i = 64; i >= 0; i--) {
                const edge = w * i / 64
                ctx.lineTo(edge, waterline(edge))
            }
            ctx.closePath()
        }
        jawPath(ctx, submerged ? bodyCut : aboveWater(bodyCut, waterline))
        ctx.clip()
        positionImage()
        ctx.drawImage(image, 0, 0, 1300, 433)
        if (roll > 0) {
            oval(ctx, 1182, 198, 8.2, 7.0, Qt.rgba(0.77, 0.78, 0.72, roll))
            oval(ctx, 1182, 198 - 4.5 * roll, 5.1, 4.6 - roll * 2.5, "#22282a")
        }
        ctx.restore()

        const jaw = submerged ? lowerJaw : aboveWater(lowerJaw, waterline)
        if (jaw.length < 3)
            continue
        ctx.save()
        ctx.globalAlpha = submerged ? 0.085 : 1
        ctx.beginPath()
        jawPath(ctx, jaw)
        ctx.clip()
        positionImage()
        ctx.translate(1104, 279)
        ctx.rotate(gape)
        ctx.translate(-1104, -279)
        ctx.drawImage(image, 0, 0, 1300, 433)
        ctx.restore()
    }

    const left = x - unit * 0.28
    const right = x + unit * 0.34
    const foam = ctx.createLinearGradient(left, 0, right, 0)
    foam.addColorStop(0, "transparent")
    foam.addColorStop(0.42, Qt.rgba(0.7, 0.84, 0.83, leap * 0.55))
    foam.addColorStop(0.75, Qt.rgba(0.73, 0.86, 0.85, leap * 0.40))
    foam.addColorStop(1, "transparent")
    ctx.beginPath()
    ctx.moveTo(left, waveY(left, w, surface, swell, time, energy))
    for (let i = 1; i <= 24; i++) {
        const edge = left + (right - left) * i / 24
        ctx.lineTo(edge, waveY(edge, w, surface, swell, time, energy))
    }
    ctx.lineWidth = unit * 0.003
    ctx.strokeStyle = foam
    ctx.stroke()
}

function bloodPool(ctx, x, y, unit, age, time) {
    const opacity = Math.min(1, age * 2.6) * Math.max(0, 1 - age / 8)
    const spread = unit * (0.11 + 0.105 * age)
    const depth = unit * (0.021 + 0.017 * age)
    ctx.save()
    ctx.translate(x + age * unit * 0.016, y + age * unit * 0.006)
    ctx.scale(spread, depth)
    const stain = ctx.createRadialGradient(-0.22, -0.1, 0.03, 0, 0, 1.12)
    stain.addColorStop(0, Qt.rgba(0.43, 0.04, 0.07, opacity * 0.88))
    stain.addColorStop(0.5, Qt.rgba(0.32, 0.045, 0.072, opacity * 0.72))
    stain.addColorStop(1, "transparent")
    ctx.beginPath()
    for (let i = 0; i <= 72; i++) {
        const angle = i / 72 * Math.PI * 2
        const radius = 0.92 + Math.sin(angle * 4 + time * 2.2) * 0.085
            + Math.sin(angle * 9 - time * 1.6) * 0.055
        const px = Math.cos(angle) * radius
        const py = Math.sin(angle) * radius
        if (i === 0)
            ctx.moveTo(px, py)
        else
            ctx.lineTo(px, py)
    }
    ctx.closePath()
    ctx.fillStyle = stain
    ctx.fill()
    ctx.restore()

    for (let i = 0; i < 23; i++) {
        const span = ((i * 0.618034) % 1) - 0.5
        const px = x + age * unit * 0.016 + span * spread * 1.7
        const py = y + Math.sin(i * 2.39 + time * 2.8) * depth * (0.34 + i % 6 * 0.077)
        oval(ctx, px, py, unit * (0.004 + i % 7 * 0.0028), unit * 0.0017,
             Qt.rgba(0.45, 0.10, 0.13, opacity * (0.19 + i % 5 * 0.065)))
    }
}

function lensStain(ctx, x, y, radius, tilt, aspect, seed, opacity, run) {
    if (run > 0) {
        const trail = ctx.createLinearGradient(0, y - run, 0, y)
        trail.addColorStop(0, "transparent")
        trail.addColorStop(0.28, Qt.rgba(0.24, 0.015, 0.024, opacity * 0.26))
        trail.addColorStop(1, Qt.rgba(0.33, 0.018, 0.025, opacity * 0.63))
        ctx.beginPath()
        ctx.moveTo(x - radius * 0.31, y - run)
        ctx.bezierCurveTo(x + radius * 0.14, y - run * 0.72,
                          x - radius * 0.18, y - run * 0.36, x, y)
        ctx.lineWidth = radius * 0.39
        ctx.lineCap = "round"
        ctx.strokeStyle = trail
        ctx.stroke()
    }
    ctx.save()
    ctx.translate(x, y)
    ctx.rotate(tilt)
    ctx.scale(radius, radius * aspect)

    const stain = ctx.createRadialGradient(-0.22, -0.28, 0.04, 0, 0, 1.16)
    stain.addColorStop(0, Qt.rgba(0.59, 0.08, 0.09, opacity * 0.48))
    stain.addColorStop(0.53, Qt.rgba(0.47, 0.042, 0.05, opacity * 0.71))
    stain.addColorStop(0.85, Qt.rgba(0.24, 0.012, 0.028, opacity * 0.81))
    stain.addColorStop(1, Qt.rgba(0.17, 0.012, 0.02, opacity * 0.54))
    ctx.beginPath()
    for (let i = 0; i <= 36; i++) {
        const angle = Math.PI * 2 * i / 36
        const edge = 0.83 + Math.sin(angle * 3 + seed) * 0.10
            + Math.cos(angle * 7 + seed * 0.4) * 0.08 + Math.sin(angle * 11 - seed) * 0.048
        const px = Math.cos(angle) * edge
        const py = Math.sin(angle) * edge
        if (i === 0)
            ctx.moveTo(px, py)
        else
            ctx.lineTo(px, py)
    }
    ctx.closePath()
    ctx.fillStyle = stain
    ctx.fill()
    if (radius > 6) {
        ctx.beginPath()
        ctx.moveTo(-0.59, -0.21)
        ctx.quadraticCurveTo(-0.55, -0.44, -0.32, -0.54)
        ctx.lineWidth = 0.052
        ctx.strokeStyle = Qt.rgba(0.96, 0.64, 0.61, opacity * 0.32)
        ctx.stroke()
    }
    ctx.restore()
}

function lensSpatter(ctx, w, h, unit, age) {
    if (age < 0 || age > 6.4)
        return
    const fade = Math.min(1, (6.4 - age) / 2.1)
    const stains = [[0.89, 0.25, 0.061, 0.46], [0.76, 0.77, 0.059, 0.87],
                    [0.96, 0.67, 0.092, 1.19], [0.63, 0.36, 0.031, 0.59],
                    [0.47, 0.89, 0.042, 0.63], [0.29, 0.64, 0.022, 0.74]]
    stains.forEach(([x, y, size, aspect], i) => {
        const arrival = (i % 4) * 0.032
        const opacity = fade * Math.min(1, Math.max(0, age - arrival) * 18)
        const slip = Math.max(0, age - 0.45 - i * 0.12)
        const run = unit * slip * slip * (i % 2 === 0 ? 0.0039 : 0.0018)
        lensStain(ctx, w * x + run * 0.10, h * y + run, unit * size,
                  -0.72 + i * 0.29, aspect, i * 3.7, opacity, run)
    })

    for (let i = 0; i < 69; i++) {
        const sling = (i * 0.618034) % 1
        const reach = (i * 0.754878) % 1
        const y = 0.50 + (sling - 0.5) * (0.40 + reach * 0.68)
        const x = 0.57 + reach * 0.52 - Math.sin(i * 2.39) * 0.20
        const radius = unit * (0.0015 + (i * 0.414214 % 1) ** 3 * 0.016)
        const opacity = fade * Math.min(1, Math.max(0, age - reach * 0.17) * 15) * (0.48 + sling * 0.48)
        lensStain(ctx, w * x, h * y, radius, -0.85 + sling * 2.4,
                  0.52 + reach * 0.79, i * 2.39996, opacity, 0)
    }
}

function splashPlume(ctx, x, y, unit, age, energy) {
    if (age < 0 || age >= 1.05)
        return
    const height = unit * Math.sin(age / 1.05 * Math.PI) * (0.25 + energy * 0.09)
    const width = unit * (0.07 + age * 0.16)
    const opacity = Math.min(1, age * 10) * (1 - age / 1.05)
    const water = ctx.createLinearGradient(0, y - height, 0, y + unit * 0.017)
    water.addColorStop(0, Qt.rgba(0.91, 0.97, 0.96, opacity * 0.90))
    water.addColorStop(0.55, Qt.rgba(0.79, 0.91, 0.92, opacity * 0.82))
    water.addColorStop(1, Qt.rgba(0.56, 0.79, 0.81, opacity * 0.11))

    for (let i = 0; i < 11; i++) {
        const angle = i / 5 - 1
        const reach = 0.43 + i * 0.618034 % 1 * 0.57
        const root = x + angle * width * 0.42
        const tipX = x + angle * width * (0.77 + reach)
        const tipY = y - height * reach * (1 - Math.abs(angle) * 0.26)
        ctx.beginPath()
        ctx.moveTo(root - width * 0.17, y + unit * 0.011)
        ctx.bezierCurveTo(root - width * 0.13, tipY + height * 0.34,
                          tipX - width * 0.18, tipY + height * 0.14, tipX, tipY)
        ctx.bezierCurveTo(tipX - width * 0.07, tipY + height * 0.21,
                          root + width * 0.14, y - height * 0.18, root + width * 0.15, y)
        ctx.closePath()
        ctx.fillStyle = water
        ctx.fill()
    }
}

function spray(ctx, x, y, unit, age, energy, count, force) {
    for (let i = 0; i < count; i++) {
        const angle = (i * 0.618034) % 1
        const speed = 0.23 + (i * 0.414214 % 1) * 0.58
        const velocityX = (angle - 0.5) * unit * speed * 1.85 * force
        const velocityY = unit * speed * (0.76 + energy * 0.35) * force
        const delay = (i % 9) * 0.023
        const t = age - delay
        if (t < 0 || t > 1.27)
            continue
        const px = x + velocityX * t
        const py = y - velocityY * t + unit * 0.69 * t * t
        if (py > y + unit * 0.03)
            continue
        const alpha = (1 - t / 1.27) * (0.40 + i % 4 * 0.15)
        ctx.beginPath()
        ctx.moveTo(px, py)
        ctx.lineTo(px - velocityX * 0.022, py - (unit * 1.38 * t - velocityY) * 0.022)
        ctx.strokeStyle = Qt.rgba(0.79, 0.88, 0.87, alpha)
        ctx.lineWidth = Math.max(0.65, unit * (0.0015 + i % 4 * 0.00085))
        ctx.lineCap = "round"
        ctx.stroke()
    }
}

function impactFoam(ctx, x, y, unit, time, age) {
    const opacity = Math.min(1, Math.max(0, age) * 6, Math.max(0, 1 - age / 2.5))
    const spread = unit * (0.11 + age * 0.18)
    for (let i = 0; i < 68; i++) {
        const angle = i * 2.39996
        const distance = ((i * 0.618034) % 1) ** 0.65
        const px = x + Math.cos(angle) * spread * distance
        const py = y + Math.sin(angle) * spread * distance * 0.22 + Math.sin(time * 6 + i) * unit * 0.008
        const width = unit * (0.003 + i % 7 * 0.0018) * (1 - distance * 0.4)
        const alpha = opacity * (1 - distance * 0.72) * (0.23 + i % 4 * 0.12)
        oval(ctx, px, py, width, width * 0.19, Qt.rgba(0.78, 0.88, 0.86, alpha))
    }
}

function foreground(ctx, w, h, time, energy) {
    const base = h * 0.80
    const depth = h * 0.062
    const near = ctx.createLinearGradient(0, base - depth, 0, h)
    near.addColorStop(0, "rgba(71,104,110,0.36)")
    near.addColorStop(0.42, "rgba(31,59,71,0.67)")
    near.addColorStop(1, "rgba(13,32,41,0.88)")
    ctx.beginPath()
    ctx.moveTo(0, waveY(0, w, base, depth, time, energy))
    for (let i = 1; i <= 85; i++) {
        const x = w * i / 85
        ctx.lineTo(x, waveY(x, w, base, depth, time, energy))
    }
    ctx.lineTo(w, h)
    ctx.lineTo(0, h)
    ctx.closePath()
    ctx.fillStyle = near
    ctx.fill()

    for (let i = 0; i < 34; i++) {
        const x = w * ((i * 0.618034 + time * 0.021) % 1)
        const length = w * (0.012 + i % 6 * 0.004)
        const offset = h * (0.006 + i % 6 * 0.013)
        const crest = waveY(x, w, base, depth, time, energy)
        ctx.beginPath()
        ctx.moveTo(x, crest + offset)
        ctx.quadraticCurveTo(x + length * 0.47, crest + offset - h * 0.008,
                             x + length, waveY(x + length, w, base, depth, time, energy) + offset)
        ctx.lineWidth = Math.max(0.75, h * 0.0022)
        ctx.strokeStyle = Qt.rgba(0.63, 0.77, 0.76, 0.11 + i % 4 * 0.078)
        ctx.stroke()
    }
}

function paint(ctx, w, h, time, spectrum, level, sharkImage, beatAge) {
    const unit = Math.min(h, w * 0.68)
    const horizon = h * 0.37
    const cycle = time % 24
    const circleStart = 0.45
    const dive = 11.8
    const attack = 14.15
    const attackAge = cycle - attack
    const energy = Math.min(1, level * 0.45 + Math.max(spectrum[2], spectrum[6]) * level * 1.35)
    const moonX = w * 0.31
    sky(ctx, w, horizon, moonX, unit, time)
    water(ctx, w, h, horizon, time, energy)
    moonReflection(ctx, w, h, horizon, moonX, time, energy)
    const buoyX = w * 0.46
    buoy(ctx, buoyX, waveY(buoyX, w, h * 0.459, h * 0.012, time, energy),
         unit, time, beatAge)

    const lunge = attackAge / 1.6
    const escape = Math.max(0, Math.min(1, (attackAge - 0.76) / 0.84))
    const boatX = w * (0.685 + escape * 0.057) + Math.sin(time * 2.2) * unit * 0.014
    const boatSwell = h * (0.030 + energy * 0.01)
    const boatY = waveY(boatX, w, h * (0.567 + escape * 0.055), boatSwell, time, energy)
    const ahead = waveY(boatX + unit * 0.043, w, boatY, boatSwell, time, energy)
    const behind = waveY(boatX - unit * 0.043, w, boatY, boatSwell, time, energy)
    const heel = Math.atan2(ahead - behind, unit * 0.086) * 0.84 + Math.sin(time * 4.3) * 0.20
    const biteAge = attackAge - 0.83
    if (biteAge > 0 && biteAge < 8)
        bloodPool(ctx, w * 0.715, h * 0.628, unit, biteAge, time)
    if (attackAge < 4.45)
        dinghy(ctx, boatX, boatY, unit, escape, time, heel)

    const splashAge = attackAge - 0.05
    const breachX = w * 0.57
    const breachY = h * 0.642
    splashPlume(ctx, breachX, breachY, unit, splashAge, energy)

    if (sharkImage && cycle > circleStart && cycle < dive) {
        const approach = (cycle - circleStart) / (dive - circleStart)
        const angle = approach * Math.PI * 5 - 1.1
        const depth = Math.cos(angle)
        const reveal = Math.min(1, (cycle - circleStart) / 0.85, (dive - cycle) / 1.05)
        const finX = w * (0.66 + Math.sin(angle) * (0.22 - approach * 0.063))
        const finY = h * (0.567 + depth * (0.089 - approach * 0.019))
        dorsal(ctx, sharkImage, finX, finY, unit * (0.81 + depth * 0.23),
               time, reveal, depth)
    }

    if (sharkImage && lunge > 0 && lunge < 1) {
        const leap = Math.sin(lunge * Math.PI)
        const recoil = Math.max(0, 1 - Math.abs(biteAge - 0.12) / 0.20)
        const gape = 0.53 * Math.min(1, Math.max(0, attackAge / 0.62))
            - 0.82 * Math.min(1, Math.max(0, (biteAge + 0.06) / 0.13))
        const roll = Math.max(0, Math.min(1, (attackAge - 0.42) / 0.22, (1.23 - attackAge) / 0.31))
        const x = w * (0.47 + lunge * 0.225 - recoil * 0.012)
        sharkAtSurface(ctx, sharkImage, w, h, x, h * (0.81 - leap * 0.169 - recoil * 0.012), unit,
                       -0.65 + lunge * 1.02 - recoil * 0.055, time, energy, leap, gape, roll)
    }

    if (splashAge >= 0 && splashAge < 4) {
        const wake = Math.min(1, splashAge * 3) * (1 - splashAge / 4)
        surfaceWake(ctx, w * 0.65, h * 0.66, unit * 2.1, time, wake)
        if (splashAge < 2.5) {
            impactFoam(ctx, breachX - unit * 0.09, breachY + unit * 0.016, unit * 1.45, time, splashAge)
            impactFoam(ctx, breachX + unit * 0.14, breachY + unit * 0.032, unit * 1.2, time, splashAge)
        }
        const impactAge = splashAge - 0.91
        if (impactAge > 0 && impactAge < 2.5)
            impactFoam(ctx, w * 0.72, h * 0.665, unit * 1.25, time, impactAge)
        spray(ctx, breachX - unit * 0.065, breachY, unit, splashAge, energy, 210, 1.33)
        spray(ctx, w * 0.72, h * 0.65, unit, impactAge, energy, 165, 1.1)
    }
    foreground(ctx, w, h, time, energy)
    stormRain(ctx, w, h, unit, time)
    lensSpatter(ctx, w, h, unit, biteAge - 0.09)
}
