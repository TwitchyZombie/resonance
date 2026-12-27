.pragma library

const bulbColors = [
    [1, 0.30, 0.22], [1, 0.78, 0.36], [0.37, 0.91, 0.63], [0.43, 0.72, 1]
]

function polygon(ctx, points, color) {
    ctx.beginPath()
    ctx.moveTo(points[0][0], points[0][1])
    for (let i = 1; i < points.length; i++)
        ctx.lineTo(points[i][0], points[i][1])
    ctx.closePath()
    ctx.fillStyle = color
    ctx.fill()
}

function oval(ctx, x, y, rx, ry, color) {
    ctx.beginPath()
    ctx.ellipse(x - rx, y - ry, rx * 2, ry * 2)
    ctx.fillStyle = color
    ctx.fill()
}

function glow(ctx, x, y, radius, red, green, blue, opacity) {
    const halo = ctx.createRadialGradient(x, y, 0, x, y, radius)
    halo.addColorStop(0, Qt.rgba(red, green, blue, opacity))
    halo.addColorStop(1, Qt.rgba(red, green, blue, 0))
    ctx.fillStyle = halo
    ctx.fillRect(x - radius, y - radius, radius * 2, radius * 2)
}

function bulb(ctx, x, y, size, index, beat, position) {
    const [red, green, blue] = bulbColors[index % bulbColors.length]
    const arrival = 0.045 + position * 0.17
    const chase = 0.59 * Math.exp(-Math.pow((beat.age - arrival) / 0.036, 2))
    const light = Math.min(1, 0.25 + beat.flash * 0.72 + chase)
    const litSize = size * (0.85 + light * 0.26)
    glow(ctx, x, y, litSize * (2.8 + light * 3), red, green, blue, light * 0.88)
    oval(ctx, x, y, litSize, litSize * 1.24, Qt.rgba(red, green, blue, 0.45 + light * 0.55))
    oval(ctx, x - litSize * 0.19, y - litSize * 0.24, litSize * 0.32, litSize * 0.42,
         Qt.rgba(1, 0.94, 0.80, light))
}

function stringLights(ctx, x1, y1, x2, y2, sag, count, size, beat, start = 0, end = 1) {
    ctx.beginPath()
    ctx.moveTo(x1, y1)
    ctx.quadraticCurveTo((x1 + x2) / 2, (y1 + y2) / 2 + sag * 2, x2, y2)
    ctx.lineWidth = 1.5
    ctx.strokeStyle = "#223330"
    ctx.stroke()
    for (let i = 0; i < count; i++) {
        const t = (i + 0.45) / count
        bulb(ctx, x1 + (x2 - x1) * t, y1 + (y2 - y1) * t + 4 * sag * t * (1 - t) + 3,
             size, i, beat, start + (end - start) * t)
    }
}

function star(ctx, x, y, size, color) {
    const points = []
    for (let i = 0; i < 10; i++) {
        const angle = i * Math.PI / 5 - Math.PI / 2
        const radius = size * (i % 2 ? 0.43 : 1)
        points.push([x + Math.cos(angle) * radius, y + Math.sin(angle) * radius])
    }
    polygon(ctx, points, color)
}

function evergreen(ctx, x, y, height, snow, color) {
    ctx.save()
    ctx.translate(x, y)
    ctx.scale(height, height)
    ctx.fillStyle = "#4d3d3d"
    ctx.fillRect(-0.035, -0.28, 0.07, 0.28)
    for (let tier = 2; tier >= 0; tier--) {
        const top = -1 + tier * 0.19
        const width = 0.18 + tier * 0.06
        const bottom = top + 0.50
        polygon(ctx, [[0, top], [-width * 0.69, bottom - 0.08], [-width, bottom - 0.035],
                      [-width * 0.36, bottom], [width * 0.16, bottom - 0.015],
                      [width, bottom - 0.047], [width * 0.65, bottom - 0.11]], color)
        if (snow) {
            polygon(ctx, [[0, top], [-width * 0.86, bottom - 0.064], [-width * 0.44, bottom - 0.098],
                          [-width * 0.27, bottom - 0.068], [0.02, bottom - 0.122],
                          [width * 0.43, bottom - 0.09], [width * 0.77, bottom - 0.087]], snow)
        }
    }
    ctx.restore()
}

function christmasWindow(ctx, time, beat) {
    const x = 378, y = 397, w = 166, h = 133
    glow(ctx, x + w / 2, y + h / 2, 129, 1, 0.64, 0.31, 0.28)
    ctx.fillStyle = "#412b32"
    ctx.fillRect(x - 9, y - 8, w + 18, h + 17)
    const glass = ctx.createLinearGradient(0, y, 0, y + h)
    glass.addColorStop(0, "#76505a")
    glass.addColorStop(0.53, "#bc7955")
    glass.addColorStop(1, "#f4ba70")
    ctx.fillStyle = glass
    ctx.fillRect(x, y, w, h)
    polygon(ctx, [[x, y], [x + 22, y], [x + 17, y + 65], [x + 26, y + h], [x, y + h]], "#974b50")
    polygon(ctx, [[x + w, y], [x + w - 22, y], [x + w - 17, y + 65], [x + w - 26, y + h],
                  [x + w, y + h]], "#974b50")

    evergreen(ctx, 461, 523, 106, null, "#194c3d")
    glow(ctx, 461, 415, 19 + beat.flash * 7, 1, 0.83, 0.36, 0.47 + beat.flash * 0.43)
    star(ctx, 461, 415, 8, "#ffe29a")
    const ornaments = [[457, 436], [466, 443], [452, 455], [470, 460], [460, 470], [475, 478],
                       [446, 474], [451, 486], [467, 489], [480, 496], [440, 495], [457, 501]]
    ornaments.forEach(([ox, oy], i) => bulb(ctx, ox, oy, 2.1, i, beat, 1 - i / (ornaments.length - 1)))
    for (const [px, py, color] of [[411, 510, "#bc5359"], [430, 517, "#568c79"], [486, 514, "#725889"]]) {
        ctx.fillStyle = color
        ctx.fillRect(px, py, 16, 527 - py)
        ctx.fillStyle = "#ffe1a3"
        ctx.fillRect(px + 6, py, 3, 527 - py)
    }
    ctx.save()
    ctx.beginPath()
    ctx.rect(x, y, w, h)
    ctx.clip()
    paintPeekingElf(ctx, 508, y + h, 0.25, time + 10)
    ctx.restore()
    ctx.strokeStyle = "#dcaf8e"
    ctx.lineWidth = 4
    ctx.strokeRect(x, y, w, h)
    ctx.fillStyle = "#d4a885"
    ctx.fillRect(x - 12, y + h, w + 24, 6)
    ctx.fillStyle = "#e6eaf6"
    ctx.fillRect(x - 12, y + h, w + 24, 3)
}

function farmhouse(ctx, time, beat) {
    oval(ctx, 529, 568, 249, 21, "#9faecb")

    // The chimney sits on the back slope, behind the front roof.
    ctx.fillStyle = "#78555d"
    ctx.fillRect(639, 191, 38, 115)
    ctx.fillStyle = "#533d50"
    ctx.fillRect(667, 191, 10, 115)
    ctx.fillStyle = "#ab7f79"
    for (let y = 202; y < 275; y += 13) {
        ctx.fillRect(639, y, 28, 1.5)
        ctx.fillRect(651 + (y % 2) * 9, y - 11, 1.5, 11)
    }
    ctx.fillStyle = "#4f3d50"
    ctx.fillRect(633, 184, 50, 12)
    oval(ctx, 658, 184, 28, 5, "#edf2fc")
    for (let i = 0; i < 5; i++) {
        const drift = (time * 0.62 + i * 0.2) % 1
        const x = 657 + 82 * drift + Math.sin(drift * 10) * drift * 8
        const y = 178 - 89 * drift
        oval(ctx, x, y, 5 + drift * 20, 3 + drift * 10, Qt.rgba(0.76, 0.78, 0.87, 0.25 * (1 - drift)))
    }

    const siding = ctx.createLinearGradient(0, 359, 0, 569)
    siding.addColorStop(0, "#6e4352")
    siding.addColorStop(1, "#8c575c")
    ctx.fillStyle = siding
    ctx.fillRect(324, 355, 386, 212)
    ctx.fillStyle = "#5d4253"
    for (let y = 377; y < 563; y += 13)
        ctx.fillRect(325, y, 384, 1.6)
    ctx.fillStyle = "#b47c74"
    ctx.fillRect(324, 359, 9, 202)
    ctx.fillRect(700, 359, 10, 202)

    ctx.save()
    ctx.beginPath()
    ctx.rect(633, 151, 50, 33)
    ctx.clip()
    paintPeekingElf(ctx, 658, 184, 0.21, time + 7)
    ctx.restore()

    polygon(ctx, [[411, 244], [642, 244], [744, 366], [291, 366]], "#273149")
    ctx.save()
    ctx.beginPath()
    ctx.moveTo(411, 244)
    ctx.lineTo(642, 244)
    ctx.lineTo(744, 366)
    ctx.lineTo(291, 366)
    ctx.closePath()
    ctx.clip()
    ctx.strokeStyle = "#47536a"
    ctx.lineWidth = 2
    for (let y = 281; y < 362; y += 13) {
        ctx.beginPath()
        ctx.moveTo(290, y)
        ctx.lineTo(744, y)
        ctx.stroke()
    }
    ctx.restore()
    polygon(ctx, [[407, 237], [645, 237], [749, 360], [721, 357], [693, 349], [676, 355],
                  [645, 349], [614, 356], [580, 351], [543, 358], [504, 354], [464, 360],
                  [437, 354], [406, 358], [368, 350], [336, 358], [284, 362]], "#d9e4f7")
    polygon(ctx, [[407, 237], [645, 237], [687, 288], [650, 276], [592, 286], [548, 274],
                  [483, 284], [424, 275], [366, 283]], "#edf2fc")
    ctx.fillStyle = "#463949"
    ctx.fillRect(299, 363, 438, 11)
    stringLights(ctx, 310, 369, 443, 372, 9, 9, 3.2, beat, 0, 0.33)
    stringLights(ctx, 443, 372, 579, 372, 9, 9, 3.2, beat, 0.33, 0.66)
    stringLights(ctx, 579, 372, 727, 369, 9, 10, 3.2, beat, 0.66, 1)

    christmasWindow(ctx, time, beat)
    ctx.fillStyle = "#593f4c"
    ctx.fillRect(592, 413, 78, 154)
    ctx.fillStyle = "#3c5156"
    ctx.fillRect(601, 422, 60, 145)
    ctx.strokeStyle = "#6d8680"
    ctx.lineWidth = 2
    ctx.strokeRect(610, 494, 42, 51)
    oval(ctx, 651, 484, 3, 3, "#edc486")
    ctx.beginPath()
    ctx.ellipse(611, 435, 40, 38)
    ctx.lineWidth = 8
    ctx.strokeStyle = "#699070"
    ctx.stroke()
    oval(ctx, 629, 467, 7, 4, "#cd5a60")
    oval(ctx, 638, 467, 7, 4, "#cd5a60")

    polygon(ctx, [[579, 561], [682, 561], [699, 578], [572, 578]], "#cbd8ed")
    oval(ctx, 363, 564, 42, 8, "#e1eafa")
    oval(ctx, 692, 568, 24, 6, "#e1eafa")
}

function windmill(ctx, time, beat) {
    // Scale around the foot of the tower so it stays on the snow.
    ctx.save()
    ctx.translate(895, 562)
    ctx.scale(1.644, 1.644)
    ctx.translate(-904, -562)

    oval(ctx, 901, 567, 98, 15, "#9faecb")
    polygon(ctx, [[856, 562], [885, 342], [926, 342], [958, 562]], "#69647f")
    polygon(ctx, [[916, 352], [926, 342], [958, 562], [937, 562]], "#514c68")
    polygon(ctx, [[874, 352], [903, 303], [938, 352]], "#4f4d6a")
    polygon(ctx, [[869, 348], [903, 299], [939, 348], [927, 344], [918, 345],
                  [900, 337], [885, 345]], "#e2ebfa")
    ctx.fillStyle = "#4f4760"
    ctx.fillRect(882, 472, 48, 90)
    ctx.fillStyle = "#41485d"
    ctx.fillRect(886, 476, 40, 86)
    ctx.strokeStyle = "#686d85"
    ctx.lineWidth = 1.5
    for (let x = 896; x < 926; x += 10) {
        ctx.beginPath()
        ctx.moveTo(x, 477)
        ctx.lineTo(x, 561)
        ctx.stroke()
    }
    oval(ctx, 917, 522, 2.5, 2.5, "#edc486")
    ctx.fillStyle = "#ffc885"
    ctx.fillRect(898, 416, 17, 21)
    ctx.strokeStyle = "#9d796e"
    ctx.lineWidth = 2
    ctx.strokeRect(898, 416, 17, 21)
    stringLights(ctx, 879, 389, 933, 389, 12, 6, 2.9, beat)
    stringLights(ctx, 871, 447, 942, 447, 9, 7, 2.9, beat, 1, 0)

    ctx.save()
    ctx.translate(904, 345)
    ctx.rotate(0.65 + time * 0.36)
    for (let i = 0; i < 4; i++) {
        ctx.rotate(Math.PI / 2)
        polygon(ctx, [[-3, 4], [3, 4], [3, -122], [-3, -122]], "#323d58")
        polygon(ctx, [[3, -120], [21, -111], [25, -36], [3, -23]], "#8192b1")
        ctx.strokeStyle = "#404c69"
        ctx.lineWidth = 2
        for (let y = -109; y < -34; y += 12) {
            ctx.beginPath()
            ctx.moveTo(3, y)
            ctx.lineTo(21, y + 3)
            ctx.stroke()
        }
        for (let j = 0; j < 5; j++)
            bulb(ctx, 3, -40 - j * 18, 2.5, i + j, beat, j / 4)
    }
    oval(ctx, 0, 0, 10, 10, "#525371")
    oval(ctx, 0, 0, 4, 4, "#d7dff1")
    ctx.restore()
    ctx.restore()
}

function lightOnSnow(ctx, beat) {
    const patches = [
        [365, 584, 46, 0], [446, 583, 52, 1], [527, 585, 48, 2], [613, 587, 42, 3],
        [683, 584, 38, 0], [826, 586, 36, 3], [873, 588, 38, 2], [922, 586, 39, 1],
        [969, 584, 37, 0]
    ]
    for (const [x, y, radius, color] of patches) {
        const [red, green, blue] = bulbColors[color]
        ctx.save()
        ctx.translate(x, y)
        ctx.scale(1, 0.30)
        glow(ctx, 0, 0, radius, red, green, blue, 0.16 + beat.flash * 0.12)
        ctx.restore()
    }
}

function snowman(ctx, x, y, groundShadow = true) {
    ctx.save()
    ctx.translate(x, y)
    if (groundShadow)
        oval(ctx, 6, 0, 41, 7, "#a7b6d3")

    ctx.strokeStyle = "#66505a"
    ctx.lineCap = "round"
    ctx.lineWidth = 3
    ctx.beginPath()
    ctx.moveTo(-15, -48)
    ctx.lineTo(-39, -66)
    ctx.lineTo(-44, -77)
    ctx.moveTo(-39, -66)
    ctx.lineTo(-50, -68)
    ctx.moveTo(16, -48)
    ctx.lineTo(39, -65)
    ctx.lineTo(44, -74)
    ctx.moveTo(39, -65)
    ctx.lineTo(50, -68)
    ctx.stroke()

    const snow = ctx.createLinearGradient(-24, -70, 25, -25)
    snow.addColorStop(0, "#f8f4f7")
    snow.addColorStop(1, "#b7c8e3")
    oval(ctx, 0, -19, 28, 20, snow)
    oval(ctx, 0, -45, 21, 17, snow)
    oval(ctx, 0, -69, 17, 16, snow)

    polygon(ctx, [[-16, -59], [16, -60], [16, -53], [11, -51], [15, -36], [8, -34],
                  [4, -51], [-16, -52]], "#a3495c")
    polygon(ctx, [[11, -65], [26, -62], [11, -61]], "#e59855")
    for (const [px, py] of [[-5, -70], [7, -71], [1, -45], [1, -35], [1, -23]])
        oval(ctx, px, py, 1.8, 1.8, "#464659")
    polygon(ctx, [[-12, -79], [-14, -100], [9, -102], [13, -81]], "#30364c")
    polygon(ctx, [[-13, -86], [12, -88], [13, -82], [-13, -81]], "#a3495c")
    oval(ctx, 0, -81, 20, 3.5, "#30364c")
    ctx.restore()
}

function reindeer(ctx, x, stride, airborne, lead) {
    ctx.save()
    ctx.translate(x, airborne ? Math.sin(stride) * 4 : 0)
    ctx.strokeStyle = "#482f39"
    ctx.lineWidth = 3
    ctx.lineCap = "round"
    for (let i = 0; i < 4; i++) {
        const hip = -11 + i * 7
        const swing = airborne ? Math.sin(stride + i * 1.7) : 0
        ctx.beginPath()
        ctx.moveTo(hip, -15)
        ctx.lineTo(hip + swing * 5, -7)
        ctx.lineTo(hip + swing * 11 - 2, -1)
        ctx.stroke()
    }
    oval(ctx, 0, -18, 17, 8, "#985f53")
    polygon(ctx, [[-13, -15], [-21, -31], [-13, -36], [-4, -21]], "#a5705c")
    oval(ctx, -22, -31, 10, 5, "#aa765f")
    oval(ctx, -29, -30, 4, 3, lead ? "#ff6257" : "#50343c")
    if (lead)
        glow(ctx, -29, -30, 12, 1, 0.28, 0.23, 0.70)
    oval(ctx, -22, -33, 1.3, 1.3, "#31273b")
    polygon(ctx, [[-15, -34], [-10, -43], [-10, -34]], "#ae7d64")
    polygon(ctx, [[14, -20], [22, -25], [19, -18]], "#dba98a")
    ctx.strokeStyle = "#dcab89"
    ctx.lineWidth = 1.8
    ctx.beginPath()
    ctx.moveTo(-22, -35)
    ctx.lineTo(-26, -46)
    ctx.lineTo(-24, -50)
    ctx.moveTo(-25, -44)
    ctx.lineTo(-30, -48)
    ctx.moveTo(-17, -36)
    ctx.lineTo(-17, -47)
    ctx.lineTo(-13, -52)
    ctx.moveTo(-17, -46)
    ctx.lineTo(-20, -51)
    ctx.stroke()
    ctx.strokeStyle = "#de4f56"
    ctx.lineWidth = 2.6
    ctx.beginPath()
    ctx.moveTo(-13, -29)
    ctx.lineTo(-9, -20)
    ctx.stroke()
    oval(ctx, -9, -20, 2.4, 2.4, "#f8d291")
    ctx.restore()
}

function sleigh(ctx, x, y, time, airborne) {
    ctx.save()
    ctx.translate(x, y)
    ctx.scale(0.83, 0.83)
    ctx.strokeStyle = "#c99567"
    ctx.lineWidth = 1.6
    ctx.beginPath()
    ctx.moveTo(-193, -23)
    ctx.quadraticCurveTo(-78, -12, 11, -33)
    ctx.stroke()
    for (let i = 0; i < 3; i++)
        reindeer(ctx, -202 + i * 54, time * 11 - i * 0.85, airborne, i === 0)

    // The runner and the reindeer's hooves share the roof baseline.
    ctx.strokeStyle = "#f1bd73"
    ctx.lineWidth = 3.5
    ctx.beginPath()
    ctx.moveTo(-40, -12)
    ctx.quadraticCurveTo(-48, -2, -32, -2)
    ctx.lineTo(49, -2)
    ctx.moveTo(-18, -2)
    ctx.lineTo(-15, -14)
    ctx.moveTo(34, -2)
    ctx.lineTo(30, -14)
    ctx.stroke()
    oval(ctx, 31, -31, 19, 17, "#9c694e")
    oval(ctx, 5, -35, 13, 16, "#c6404b")
    oval(ctx, 2, -53, 9, 9, "#f0ba91")
    oval(ctx, -1, -49, 8, 7, "#fbebdf")
    polygon(ctx, [[-8, -58], [1, -72], [12, -60], [9, -55]], "#cf424b")
    oval(ctx, 1, -70, 3.5, 3.5, "#fff0e3")
    ctx.fillStyle = "#fff0e3"
    ctx.fillRect(-8, -59, 18, 3.5)
    oval(ctx, -12, -35, 6, 3.7, "#6b3343")

    ctx.beginPath()
    ctx.moveTo(-36, -29)
    ctx.quadraticCurveTo(-33, -19, -19, -21)
    ctx.lineTo(17, -21)
    ctx.quadraticCurveTo(35, -22, 47, -39)
    ctx.quadraticCurveTo(56, -18, 41, -12)
    ctx.lineTo(-19, -12)
    ctx.quadraticCurveTo(-34, -12, -36, -29)
    ctx.closePath()
    ctx.fillStyle = "#ab3549"
    ctx.fill()
    ctx.strokeStyle = "#edb171"
    ctx.lineWidth = 2
    ctx.stroke()
    ctx.restore()
}

function santaFlight(ctx, left, right, time) {
    // Enter from the right, settle on the ridge, then lift off to the left.
    const cycle = time % 19
    if (cycle < 6.2) {
        const t = cycle / 6.2
        const approach = 1 - Math.pow(1 - t, 1.65)
        const x = right + 215 + (604 - right - 215) * approach
        const y = 151 + 86 * t * t - 86 * Math.sin(Math.PI * t)
        sleigh(ctx, x, y, time, true)
    } else if (cycle < 10.6) {
        sleigh(ctx, 604, 237, time, false)
    } else if (cycle < 16) {
        const t = (cycle - 10.6) / 5.4
        const x = 604 + (left - 70 - 604) * t * t
        const y = 237 - 142 * Math.sin(t * Math.PI / 2)
        sleigh(ctx, x, y, time, true)
    }
}

function snow(ctx, left, top, right, bottom, time, bass) {
    const width = right - left
    const height = bottom - top
    for (let i = 0; i < 132; i++) {
        const depth = i % 5
        const x = left + width * (((i * 193 + 47) % 997) / 997)
                  + Math.sin(time * 0.62 + i * 1.7) * (5 + depth * 3)
        const y = top + (i * 71 + time * (12 + depth * 9)) % height
        const radius = 0.75 + depth * 0.43 + bass * 0.36
        oval(ctx, x, y, radius, radius, Qt.rgba(0.89, 0.93, 1, 0.24 + depth * 0.11))
    }
}

function paintPeekingElf(ctx, x, sillY, scale, seconds) {
    const cycle = seconds % 11
    if (cycle < 0.35 || cycle >= 5)
        return

    const rise = Math.min(1, (cycle - 0.35) / 0.88, (5 - cycle) / 0.68)
    const peek = rise * rise * (3 - 2 * rise)
    ctx.save()
    ctx.translate(x, sillY + (1 - peek) * 137 * scale)
    ctx.scale(scale, scale)
    ctx.rotate(Math.sin(cycle * 2.4) * 0.055 * peek)

    // The mittens grip the sill while the elf looks into the room.
    oval(ctx, 1, 9, 29, 40, "#9d2d48")
    polygon(ctx, [[-23, -17], [-9, -10], [0, -17], [11, -10], [24, -20],
                  [17, -32], [-17, -31]], "#f5e3c6")
    oval(ctx, -28, -7, 9, 7, "#b5364b")
    oval(ctx, 28, -7, 9, 7, "#b5364b")
    oval(ctx, -31, -3, 7, 5, "#f6e6cf")
    oval(ctx, 30, -3, 7, 5, "#f6e6cf")

    polygon(ctx, [[-23, -54], [-38, -60], [-34, -48], [-23, -43]], "#df9a7d")
    polygon(ctx, [[22, -55], [38, -62], [34, -49], [23, -43]], "#df9a7d")
    oval(ctx, 0, -48, 25, 24, "#f1b995")
    polygon(ctx, [[-24, -50], [-25, -67], [24, -69], [24, -52], [15, -62], [7, -55],
                  [-2, -62], [-13, -56], [-19, -60]], "#69434b")

    polygon(ctx, [[-27, -65], [-20, -91], [-5, -115], [15, -126], [34, -113],
                  [18, -112], [15, -92], [27, -67]], "#b82f4c")
    polygon(ctx, [[-27, -66], [-22, -74], [19, -76], [29, -68], [25, -61], [-24, -60]], "#f7e7d0")
    oval(ctx, 33, -113, 6, 6, "#f9ecd9")

    const blink = Math.abs(cycle - 2.65) < 0.075
    const glance = Math.sin(cycle * 2.1) * 1.8
    for (const eye of [-9, 9]) {
        oval(ctx, eye, -47, 4.8, blink ? 0.7 : 5.7, blink ? "#674052" : "#fff0dd")
        if (!blink)
            oval(ctx, eye + glance, -46, 2.6, 3.4, "#3d3448")
    }
    oval(ctx, -15, -39, 5, 3, "#eaa087")
    oval(ctx, 15, -39, 5, 3, "#eaa087")
    ctx.beginPath()
    ctx.moveTo(-5, -35)
    ctx.quadraticCurveTo(0, -31, 6, -35)
    ctx.lineWidth = 1.8
    ctx.strokeStyle = "#944958"
    ctx.stroke()
    ctx.restore()
}

function paint(ctx, w, h, spectrum, time, beatAge) {
    if (w <= 0 || h <= 0)
        return

    const scale = Math.min(w / 1100, h / 650)
    const left = (1100 - w / scale) / 2
    const top = (650 - h / scale) / 2
    const right = 1100 - left
    const bottom = 650 - top
    ctx.save()
    ctx.translate(-left * scale, -top * scale)
    ctx.scale(scale, scale)

    const sky = ctx.createLinearGradient(0, top, 0, 565)
    sky.addColorStop(0, "#141830")
    sky.addColorStop(0.58, "#343553")
    sky.addColorStop(1, "#7d6b89")
    ctx.fillStyle = sky
    ctx.fillRect(left, top, right - left, bottom - top)

    glow(ctx, 187, 130, 115, 0.76, 0.80, 1, 0.51)
    oval(ctx, 187, 130, 36, 36, "#fff0d1")
    oval(ctx, 173, 120, 9, 6, "#efddc6")
    oval(ctx, 198, 142, 12, 8, "#efe0cd")
    for (let i = 0; i < 80; i++) {
        const x = left + ((i * 187 + 53) % 769) / 769 * (right - left)
        const y = top + ((i * 79 + 31) % 521) / 521 * (310 - top)
        if (Math.hypot(x - 187, y - 130) > 42)
            oval(ctx, x, y, 0.8 + (i % 4) * 0.22, 0.8 + (i % 4) * 0.22,
                 Qt.rgba(0.90, 0.89, 1, 0.25 + (1 + Math.sin(time + i)) * 0.19))
    }

    for (let ridge = 0; ridge < 2; ridge++) {
        const y = 420 + ridge * 65
        ctx.beginPath()
        ctx.moveTo(left, y + 17)
        ctx.bezierCurveTo(130, y - 125, 297, y + 15, 454, y - 24)
        ctx.bezierCurveTo(658, y - 108, 824, y + 88, right, y - 54)
        ctx.lineTo(right, bottom)
        ctx.lineTo(left, bottom)
        ctx.closePath()
        ctx.fillStyle = ridge ? "#727b9b" : "#514e72"
        ctx.fill()
    }
    for (let i = 0; i < 18; i++) {
        const x = left + (i + 0.35) / 18 * (right - left)
        const y = 523 + 20 * Math.sin(i * 0.72)
        evergreen(ctx, x, y, 53 + ((i * 43) % 59), "#a0adca", "#485670")
    }

    ctx.beginPath()
    ctx.moveTo(left, 564)
    ctx.bezierCurveTo(212, 492, 323, 566, 555, 551)
    ctx.bezierCurveTo(795, 519, 891, 557, right, 536)
    ctx.lineTo(right, bottom)
    ctx.lineTo(left, bottom)
    ctx.closePath()
    const field = ctx.createLinearGradient(0, 518, 0, bottom)
    field.addColorStop(0, "#dae5f8")
    field.addColorStop(1, "#a7b5d4")
    ctx.fillStyle = field
    ctx.fill()
    for (const [x, y, width] of [[128, 598, 127], [275, 626, 98], [540, 616, 188], [956, 613, 165]])
        oval(ctx, x, y, width, 7, "#cbd7ee")

    for (const [x, y, height] of [[66, 568, 187], [164, 584, 226], [238, 555, 127], [1003, 574, 155], [1061, 597, 220]]) {
        oval(ctx, x + height * 0.14, y, height * 0.32, 8, "#a9b7d3")
        evergreen(ctx, x, y, height, "#dce8f9", "#355c61")
    }

    const beat = { age: beatAge, flash: Math.exp(-beatAge / 0.07) }
    windmill(ctx, time, beat)
    farmhouse(ctx, time, beat)
    lightOnSnow(ctx, beat)
    snowman(ctx, 775, 607)
    santaFlight(ctx, left, right, time)
    snow(ctx, left, top, right, bottom, time, Math.max(spectrum[4], spectrum[9]))
    ctx.restore()
}
