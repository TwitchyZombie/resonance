.pragma library
.import "ChristmasFarm.js" as Art

const chaseCycleLength = 17

function room(ctx, left, top, right, bottom, beat) {
    const plaster = ctx.createLinearGradient(0, top, 0, 500)
    plaster.addColorStop(0, "#66504a")
    plaster.addColorStop(0.52, "#ab8269")
    plaster.addColorStop(1, "#c39b79")
    ctx.fillStyle = plaster
    ctx.fillRect(left, top, right - left, 503 - top)
    Art.glow(ctx, 774, 390, 400, 1, 0.64, 0.30, 0.30 + beat.flash * 0.09)

    ctx.fillStyle = "#79503e"
    ctx.fillRect(left, 371, right - left, 129)
    for (let x = Math.floor(left / 48) * 48; x < right; x += 48) {
        ctx.fillStyle = "#654234"
        ctx.fillRect(x, 379, 2, 118)
        ctx.fillStyle = "#8e5f4a"
        ctx.fillRect(x + 3, 379, 2, 118)
    }
    ctx.fillStyle = "#9b7156"
    ctx.fillRect(left, 371, right - left, 8)
    ctx.fillStyle = "#4d342a"
    ctx.fillRect(left, 493, right - left, 11)
    ctx.fillStyle = "#55362b"
    ctx.fillRect(left, top, right - left, 51 - top)
    ctx.fillStyle = "#aa7757"
    ctx.fillRect(left, 45, right - left, 5)
    ctx.fillStyle = "#4a332c"
    ctx.fillRect(left, 51, right - left, 8)

    const floor = ctx.createLinearGradient(0, 504, 0, bottom)
    floor.addColorStop(0, "#9a6246")
    floor.addColorStop(1, "#694235")
    ctx.fillStyle = floor
    ctx.fillRect(left, 504, right - left, bottom - 504)
    ctx.strokeStyle = "#54392f"
    ctx.lineWidth = 2
    for (let x = left - 120; x < right + 120; x += 78) {
        ctx.beginPath()
        ctx.moveTo(x, 504)
        ctx.lineTo(560 + (x - 560) * 1.8, bottom)
        ctx.stroke()
    }
    Art.oval(ctx, 564, 607, 396, 39, "#583a35")
    Art.oval(ctx, 564, 603, 386, 34, "#8d4845")
    Art.oval(ctx, 564, 602, 372, 28, "#b56b53")
    Art.oval(ctx, 564, 602, 357, 23, "#8d4845")
    Art.oval(ctx, 564, 602, 326, 17, "#9a5148")
}

function stormSnow(ctx, x, y, width, height, time, count, unit) {
    for (let layer = 0; layer < 3; layer++) {
        const fall = 0.11 + layer * 0.085
        const drift = 0.15 + layer * 0.065
        const gust = Math.sin(time * 1.6) * (0.025 + layer * 0.013)
        const streak = unit * (0.008 + layer * 0.009)
        ctx.beginPath()
        for (let i = layer; i < count; i += 3) {
            const fx = (i * 0.618034 + time * drift + gust + 1) % 1
            const fy = (i * 0.754878 + time * fall) % 1
            const px = x + fx * width
            const py = y + fy * height
            ctx.moveTo(px, py)
            ctx.lineTo(px + streak, py + streak * 0.62)
        }
        ctx.lineCap = "round"
        ctx.lineWidth = unit * (0.002 + layer * 0.0018)
        ctx.strokeStyle = Qt.rgba(0.94, 0.98, 1, 0.29 + layer * 0.17)
        ctx.stroke()
    }
}

function morningWindow(ctx, time, snowstorm) {
    ctx.fillStyle = "#674439"
    ctx.fillRect(65, 112, 261, 245)
    const sky = ctx.createLinearGradient(0, 122, 0, 343)
    sky.addColorStop(0, "#a3c2cb")
    sky.addColorStop(0.68, "#f0c7a5")
    sky.addColorStop(1, "#ffe3bd")
    ctx.fillStyle = sky
    ctx.fillRect(77, 123, 235, 218)
    ctx.save()
    ctx.beginPath()
    ctx.rect(77, 123, 235, 218)
    ctx.clip()
    Art.glow(ctx, 134, 211, 66, 1, 0.83, 0.55, 0.64)
    Art.oval(ctx, 134, 211, 23, 23, "#ffe5aa")
    Art.polygon(ctx, [[72, 286], [128, 252], [172, 273], [242, 251], [319, 265],
                      [319, 348], [72, 348]], "#c9c7d0")
    Art.polygon(ctx, [[72, 305], [143, 274], [204, 297], [275, 270], [319, 296],
                      [319, 348], [72, 348]], "#eff0e9")
    for (const [x, y, size] of [[106, 319, 63], [148, 313, 48], [237, 320, 66], [283, 319, 80]])
        Art.evergreen(ctx, x, y, size, "#f2eee7", "#697e80")

    const cycle = time % 13
    const rise = Math.max(0, Math.min(1, (cycle - 0.65) / 1.15, (5.7 - cycle) / 0.9))
    if (rise > 0) {
        const peek = rise * rise * (3 - 2 * rise)
        ctx.save()
        ctx.translate(250, 367 + (1 - peek) * 79)
        ctx.rotate(Math.sin(cycle * 2.3) * peek * 0.055)
        ctx.scale(0.92, 0.92)
        Art.snowman(ctx, 0, 0, false)
        ctx.restore()
    }
    if (snowstorm)
        stormSnow(ctx, 77, 123, 235, 218, time, 79, 218)
    ctx.restore()
    ctx.fillStyle = "#b18664"
    ctx.fillRect(188, 123, 10, 219)
    ctx.fillRect(77, 228, 235, 9)
    ctx.fillStyle = "#e1b58a"
    ctx.fillRect(75, 121, 237, 4)
    ctx.fillRect(194, 124, 2, 218)
    Art.polygon(ctx, [[66, 111], [104, 113], [97, 172], [85, 226], [96, 253], [92, 343],
                      [61, 347], [56, 274]], "#914d48")
    Art.polygon(ctx, [[287, 113], [325, 111], [335, 274], [329, 347], [298, 343], [294, 253],
                      [308, 222], [295, 171]], "#914d48")
    Art.polygon(ctx, [[71, 113], [86, 113], [76, 221], [77, 252], [73, 334], [68, 334]], "#b56a5a")
    Art.polygon(ctx, [[305, 113], [318, 113], [324, 334], [317, 334], [315, 252],
                      [317, 222]], "#b56a5a")
    ctx.fillStyle = "#dbab72"
    ctx.fillRect(65, 223, 27, 5)
    ctx.fillRect(300, 223, 27, 5)
    ctx.fillStyle = "#bc8d64"
    ctx.fillRect(53, 345, 286, 9)
    ctx.fillStyle = "#513a32"
    ctx.fillRect(58, 354, 274, 7)
}

function pictureFrame(ctx, x, y, width, height) {
    ctx.fillStyle = "rgba(63,39,34,0.36)"
    ctx.fillRect(x + 4, y + 5, width, height)
    ctx.fillStyle = "#623e32"
    ctx.fillRect(x, y, width, height)
    ctx.fillStyle = "#bb8960"
    ctx.fillRect(x + 2, y + 2, width - 4, height - 4)
    ctx.fillStyle = "#e2c39a"
    ctx.fillRect(x + 6, y + 6, width - 12, height - 12)
}

function wallPictures(ctx) {
    ctx.save()
    ctx.translate(469, 116)
    pictureFrame(ctx, 0, 0, 123, 92)
    ctx.fillStyle = "#80969f"
    ctx.fillRect(11, 11, 101, 70)
    Art.oval(ctx, 87, 29, 9, 9, "#f4dcaa")
    Art.polygon(ctx, [[11, 57], [34, 41], [69, 59], [112, 44], [112, 81], [11, 81]],
                "#d8d6ce")
    Art.evergreen(ctx, 28, 75, 33, "#f5e9d7", "#577669")
    Art.evergreen(ctx, 93, 75, 28, "#f5e9d7", "#577669")
    ctx.fillStyle = "#925d4a"
    ctx.fillRect(49, 58, 29, 17)
    Art.polygon(ctx, [[45, 60], [62, 45], [82, 60]], "#f2e5d3")
    ctx.fillStyle = "#f4ca7f"
    ctx.fillRect(54, 63, 6, 6)
    ctx.fillRect(67, 63, 6, 6)
    ctx.restore()

    ctx.save()
    ctx.translate(493, 231)
    pictureFrame(ctx, 0, 0, 88, 102)
    ctx.fillStyle = "#69796d"
    ctx.fillRect(11, 11, 66, 80)
    ctx.beginPath()
    ctx.moveTo(24, 30)
    ctx.quadraticCurveTo(43, 45, 65, 23)
    ctx.strokeStyle = "#394f42"
    ctx.lineWidth = 4
    ctx.stroke()
    for (const [x, y] of [[28, 32], [36, 35], [55, 31], [61, 26]]) {
        Art.oval(ctx, x, y, 7, 2, "#a3ae85")
        Art.oval(ctx, x + 2, y + 2, 2, 2, "#b45b56")
    }
    ctx.fillStyle = "#ecc88a"
    ctx.fillRect(42, 37, 2, 14)
    ctx.fillRect(39, 48, 8, 5)
    Art.oval(ctx, 43, 65, 14, 14, "#b95650")
    Art.oval(ctx, 39, 61, 4, 4, "#dd9080")
    Art.star(ctx, 45, 67, 7, "#f0c386")
    ctx.restore()
}

function windmillPicture(ctx) {
    ctx.save()
    ctx.translate(-176, 166)
    pictureFrame(ctx, 0, 0, 151, 152)
    ctx.beginPath()
    ctx.rect(10, 10, 131, 132)
    ctx.clip()

    const sky = ctx.createLinearGradient(0, 10, 0, 142)
    sky.addColorStop(0, "#3c4966")
    sky.addColorStop(0.75, "#8294ab")
    ctx.fillStyle = sky
    ctx.fillRect(10, 10, 131, 132)
    Art.oval(ctx, 116, 35, 10, 10, "#f2dbad")
    for (const [x, y] of [[22, 25], [48, 20], [91, 25], [127, 56], [32, 63]])
        Art.oval(ctx, x, y, 1.2, 1.2, "#e5ded5")
    Art.polygon(ctx, [[10, 114], [37, 95], [64, 111], [106, 96], [141, 111],
                      [141, 142], [10, 142]], "#dce1e7")
    Art.evergreen(ctx, 27, 128, 35, "#f1ebe7", "#596f70")
    Art.evergreen(ctx, 122, 129, 28, "#f1ebe7", "#596f70")

    ctx.translate(75, 132)
    ctx.scale(0.24, 0.24)
    ctx.translate(-895, -562)
    Art.windmill(ctx, 0, { age: 0, flash: 0.65 })
    ctx.restore()
}

function gramophone(ctx, time, level, beat) {
    ctx.save()
    ctx.translate(-101, 465)
    Art.oval(ctx, 0, 89, 60, 10, "rgba(62,39,32,0.36)")
    for (const side of [-1, 1]) {
        Art.polygon(ctx, [[side * 28, 8], [side * 42, 8], [side * 48, 87],
                          [side * 40, 90], [side * 34, 58]], "#674537")
    }
    ctx.fillStyle = "#78503c"
    ctx.fillRect(-40, 1, 80, 26)
    ctx.fillStyle = "#ae7852"
    ctx.fillRect(-36, 8, 72, 13)
    Art.oval(ctx, 0, 15, 4, 3, "#dbaf72")
    Art.polygon(ctx, [[-54, -6], [-43, -16], [44, -16], [54, -6], [51, 3], [-51, 3]],
                "#a47451")
    ctx.fillStyle = "#6b4535"
    ctx.fillRect(-51, -5, 102, 8)

    Art.polygon(ctx, [[-36, -24], [-28, -32], [32, -32], [40, -24], [37, -9],
                      [-36, -9]], "#7c4b37")
    ctx.fillStyle = "#b6784e"
    ctx.fillRect(-36, -24, 75, 5)
    Art.oval(ctx, -5, -29, 25, 7, "#342b2c")
    Art.oval(ctx, -5, -29, 19, 5, "#43363a")
    Art.oval(ctx, -5, -29, 6, 2.8, "#b85b51")
    const active = level > 0.018
    const rotation = active ? time * 8 : 0
    Art.oval(ctx, -5 + Math.cos(rotation) * 15, -29 + Math.sin(rotation) * 3.6,
             2.4, 0.75, "#776361")

    ctx.beginPath()
    ctx.moveTo(26, -29)
    ctx.bezierCurveTo(37, -49, 28, -59, 13, -63)
    ctx.lineWidth = 8
    ctx.strokeStyle = "#91613f"
    ctx.stroke()
    ctx.beginPath()
    ctx.moveTo(25, -61)
    ctx.bezierCurveTo(5, -64, -20, -66, -36, -91)
    ctx.lineTo(-52, -62)
    ctx.bezierCurveTo(-22, -57, -3, -57, 21, -52)
    ctx.closePath()
    ctx.fillStyle = "#cb934f"
    ctx.fill()
    Art.polygon(ctx, [[-36, -83], [-15, -68], [19, -59], [-5, -63], [-42, -73]],
                "#edc278")
    ctx.save()
    ctx.translate(-44, -76)
    ctx.rotate(0.48)
    Art.oval(ctx, 0, 0, 9, 19, "#eac079")
    Art.oval(ctx, -0.7, 0, 6.7, 15, "#92603c")
    Art.oval(ctx, -0.8, 2, 4.0, 10, "#654838")
    ctx.restore()

    if (active) {
        const energy = Math.min(1, level * 5)
        for (let i = 0; i < 3; i++) {
            const age = (time * 0.66 + i / 3) % 1
            const x = -48 - age * 25 + Math.sin(age * 7 + i) * 5
            const y = -84 - age * 49
            const size = 1 + energy * 0.35 + beat.flash * 0.30
            const color = Qt.rgba(1, 0.85, 0.57, Math.sin(age * Math.PI) * (0.43 + energy * 0.55))
            Art.oval(ctx, x, y, 3.9 * size, 2.7 * size, color)
            ctx.fillStyle = color
            ctx.fillRect(x + 2.7 * size, y - 11 * size, 1.25 * size, 11 * size)
            Art.polygon(ctx, [[x + 3 * size, y - 11 * size], [x + 8 * size, y - 8.5 * size],
                              [x + 7.4 * size, y - 5.5 * size], [x + 3 * size, y - 8 * size]],
                        color)
        }
    }
    ctx.restore()
}

function chairPortraits(ctx) {
    ctx.save()
    ctx.translate(-17, 0)
    pictureFrame(ctx, 6, 150, 46, 56)
    ctx.fillStyle = "#687e69"
    ctx.fillRect(14, 158, 30, 40)
    ctx.save()
    ctx.translate(30, 195)
    ctx.scale(0.63, 0.63)
    runningElf(ctx, 0, 0, 0)
    ctx.restore()

    pictureFrame(ctx, 15, 218, 46, 56)
    ctx.fillStyle = "#8196a5"
    ctx.fillRect(23, 226, 30, 40)
    ctx.save()
    ctx.translate(38, 264)
    ctx.scale(0.28, 0.35)
    Art.snowman(ctx, 0, 0, true)
    ctx.restore()

    pictureFrame(ctx, 5, 286, 48, 45)
    ctx.fillStyle = "#ad7561"
    ctx.fillRect(13, 294, 32, 29)
    cookieMouse(ctx, 31, 315, 0.68, 1, 0, 0)
    cookie(ctx, 40, 317, 3.3, false)
    ctx.restore()
}

function mooseMount(ctx, time) {
    ctx.save()
    ctx.translate(1075, 211)
    ctx.scale(1.6, 2)

    Art.polygon(ctx, [[-34, -41], [34, -41], [40, -24], [32, 26], [0, 53],
                      [-32, 26], [-40, -24]], "#553a30")
    Art.polygon(ctx, [[-29, -36], [29, -36], [34, -23], [27, 23], [0, 46],
                      [-27, 23], [-34, -23]], "#936346")

    for (const side of [-1, 1]) {
        ctx.save()
        ctx.scale(side, 1)
        ctx.save()
        ctx.scale(0.65, 0.92)
        Art.polygon(ctx, [[12, -31], [29, -43], [41, -61], [39, -76], [47, -78],
                          [55, -67], [62, -82], [70, -83], [69, -66], [82, -75],
                          [88, -71], [78, -55], [91, -59], [95, -53], [84, -42],
                          [66, -39], [53, -40], [31, -28], [18, -22]], "#785741")
        Art.polygon(ctx, [[35, -43], [47, -60], [44, -73], [54, -62], [64, -75],
                          [63, -59], [82, -70], [72, -52], [88, -54], [79, -46],
                          [57, -44], [48, -47]], "#bb9469")
        ctx.restore()
        Art.polygon(ctx, [[17, -29], [37, -37], [50, -33], [43, -21], [31, -17],
                          [20, -21]], "#65443a")
        Art.polygon(ctx, [[27, -27], [42, -32], [36, -23], [29, -22]], "#a4745b")
        ctx.restore()
    }

    Art.polygon(ctx, [[-22, -34], [-11, -41], [13, -41], [25, -29], [24, -12],
                      [17, 23], [9, 40], [-4, 37], [-17, 24], [-24, -12]], "#69493a")
    Art.polygon(ctx, [[-16, -32], [-7, -37], [12, -36], [21, -26], [16, -8],
                      [9, -2], [3, 19], [-13, 14], [-18, -11]], "#9d7050")
    const blinkPhase = time % 8.6
    const eyeOpening = Math.min(1, Math.abs(blinkPhase - 5.3) / 0.13)
    for (const side of [-1, 1]) {
        const eyeX = side * 13
        Art.oval(ctx, eyeX, -19, 4, 0.55 + 2.65 * eyeOpening, "#3e2c29")
        if (eyeOpening > 0.3)
            Art.oval(ctx, eyeX - 1, -19 - eyeOpening, 1.2, 1.1 * eyeOpening, "#dbc39d")
    }
    Art.oval(ctx, 0, 13, 21, 18, "#795345")
    Art.oval(ctx, -1, 9, 19, 14, "#ae8164")
    Art.oval(ctx, -10, 7, 4.3, 2.9, "#533a32")
    Art.oval(ctx, 9, 7, 4.3, 2.9, "#533a32")
    Art.oval(ctx, 0, 22, 9, 1.8, "#684638")
    ctx.restore()
}

function holidayBells(ctx) {
    ctx.save()
    ctx.translate(1150, 321)
    for (const side of [-1, 1]) {
        ctx.save()
        ctx.scale(side, 1)
        ctx.rotate(0.23)
        Art.polygon(ctx, [[0, 4], [9, -4], [24, -6], [19, -1], [25, 0], [18, 4],
                          [23, 7], [11, 9]], "#49634e")
        Art.polygon(ctx, [[5, 9], [7, 22], [5, 27], [23, 27], [20, 22], [19, 14],
                          [15, 9]], "#d7a45d")
        Art.polygon(ctx, [[8, 14], [12, 12], [12, 23], [8, 24]], "#f0cb7d")
        Art.oval(ctx, 14, 27, 9, 2.6, "#9b6e47")
        Art.oval(ctx, 14, 29, 2.6, 2.3, "#e2b66e")
        Art.polygon(ctx, [[0, 5], [15, 0], [14, 10], [4, 8], [9, 17], [4, 15]],
                    "#b85550")
        ctx.restore()
    }
    Art.oval(ctx, 0, 6, 4, 3, "#d27865")
    ctx.restore()
}

function seating(ctx, x, widthScale, heightScale, armchair = false) {
    ctx.save()
    ctx.translate(x, 555)
    ctx.scale(widthScale, heightScale)
    ctx.translate(0, -555)
    Art.oval(ctx, 129, 544, 113, 22, "rgba(55,35,31,0.32)")
    const wood = "#50372e"
    Art.polygon(ctx, [[43, 489], [55, 491], [53, 530], [46, 533]], wood)
    Art.polygon(ctx, [[98, 511], [112, 510], [111, 551], [102, 554]], wood)
    Art.polygon(ctx, [[218, 484], [230, 481], [227, 517], [220, 520]], wood)

    // The seat and front edge angle toward the hearth.
    Art.polygon(ctx, [[30, 432], [175, 402], [235, 453], [231, 494], [103, 528],
                      [37, 488]], "#2f5143")
    Art.polygon(ctx, [[103, 493], [235, 457], [231, 494], [103, 528]], "#416553")
    Art.polygon(ctx, [[107, 508], [231, 476], [231, 483], [106, 516]], "#355949")
    ctx.beginPath()
    ctx.moveTo(36, 447)
    ctx.lineTo(26, 395)
    ctx.quadraticCurveTo(23, 382, 39, 378)
    ctx.lineTo(154, 356)
    ctx.quadraticCurveTo(172, 353, 177, 370)
    ctx.lineTo(188, 422)
    ctx.closePath()
    ctx.fillStyle = "#395d4d"
    ctx.fill()
    Art.polygon(ctx, [[35, 391], [158, 367], [172, 374], [183, 421], [45, 446]], "#527761")

    if (!armchair) {
        ctx.strokeStyle = "#355748"
        ctx.lineWidth = 2
        ctx.beginPath()
        ctx.moveTo(101, 379)
        ctx.quadraticCurveTo(109, 402, 113, 433)
        ctx.stroke()
    }
    for (const [x, y] of [[67, 405], [145, 390]]) {
        Art.oval(ctx, x, y, 3, 2.6, "#385d4d")
        Art.oval(ctx, x - 0.5, y - 0.6, 1.2, 0.8, "#77907a")
    }

    if (armchair) {
        Art.polygon(ctx, [[53, 445], [178, 419], [226, 457], [106, 490]], "#66896f")
        Art.polygon(ctx, [[106, 490], [226, 457], [226, 466], [108, 498]], "#4c705c")
    } else {
        Art.polygon(ctx, [[53, 445], [121, 431], [176, 471], [106, 490]], "#66896f")
        Art.polygon(ctx, [[124, 430], [178, 419], [226, 457], [178, 470]], "#5d8169")
        Art.polygon(ctx, [[106, 490], [176, 471], [177, 479], [108, 498]], "#4c705c")
        Art.polygon(ctx, [[178, 470], [226, 457], [226, 466], [178, 479]], "#496e59")
    }

    ctx.beginPath()
    ctx.moveTo(25, 471)
    ctx.lineTo(18, 437)
    ctx.quadraticCurveTo(17, 427, 28, 424)
    ctx.quadraticCurveTo(38, 421, 46, 428)
    ctx.lineTo(96, 465)
    ctx.quadraticCurveTo(108, 474, 107, 487)
    ctx.lineTo(103, 518)
    ctx.closePath()
    ctx.fillStyle = "#496f5c"
    ctx.fill()
    Art.polygon(ctx, [[25, 431], [37, 428], [96, 469], [101, 481], [89, 480],
                      [24, 441]], "#73937a")
    Art.polygon(ctx, [[171, 412], [193, 407], [238, 441], [235, 458],
                      [219, 464], [219, 450]], "#426954")
    Art.polygon(ctx, [[172, 412], [193, 407], [238, 441], [221, 448]], "#73937a")

    Art.polygon(ctx, [[116, 421], [146, 400], [158, 401], [173, 429],
                      [170, 437], [137, 446]], "#c29a62")
    Art.polygon(ctx, [[120, 423], [151, 404], [166, 431], [138, 441]], "#d9ae73")
    Art.polygon(ctx, [[130, 422], [148, 412], [156, 427], [139, 436]], "#bb8b5f")
    ctx.restore()
}

function present(ctx, x, y, width, height, paper, ribbon, time = -1) {
    Art.oval(ctx, x + width / 2, y + height + 2, width * 0.61, height * 0.14,
             "rgba(65,34,29,0.30)")
    ctx.fillStyle = paper
    ctx.fillRect(x, y, width, height)
    ctx.fillStyle = "rgba(255,222,168,0.18)"
    ctx.fillRect(x, y, width * 0.13, height)
    ctx.fillStyle = "rgba(62,36,37,0.22)"
    ctx.fillRect(x + width * 0.78, y, width * 0.22, height)
    if (time >= 0) {
        ctx.save()
        ctx.beginPath()
        ctx.rect(x - 10, y - width, width + 20, width)
        ctx.clip()
        Art.paintPeekingElf(ctx, x + width * 0.56, y, width / 195, time)
        ctx.restore()
    }
    ctx.fillStyle = paper
    ctx.fillRect(x - 3, y - 4, width + 6, height * 0.19)
    ctx.fillStyle = ribbon
    ctx.fillRect(x + width * 0.44, y - 4, width * 0.12, height + 4)
    ctx.fillRect(x, y + height * 0.44, width, height * 0.12)

    ctx.save()
    ctx.translate(x + width / 2, y - 4)
    ctx.scale(width, width)
    const fold = "rgba(76,44,43,0.38)"
    Art.polygon(ctx, [[0, 0], [-0.16, 0.24], [-0.19, 0.17], [-0.26, 0.17], [-0.08, -0.03]], ribbon)
    Art.polygon(ctx, [[0, 0], [0.19, 0.20], [0.19, 0.13], [0.26, 0.11], [0.07, -0.05]], ribbon)
    Art.polygon(ctx, [[-0.015, -0.025], [-0.22, -0.18], [-0.32, -0.12],
                      [-0.28, -0.035], [-0.12, 0.025]], ribbon)
    Art.polygon(ctx, [[0.015, -0.025], [0.19, -0.19], [0.31, -0.14],
                      [0.29, -0.055], [0.12, 0.025]], ribbon)
    Art.polygon(ctx, [[-0.06, -0.02], [-0.23, -0.12], [-0.25, -0.08], [-0.13, -0.04]], fold)
    Art.polygon(ctx, [[0.06, -0.02], [0.23, -0.13], [0.25, -0.09], [0.13, -0.04]], fold)
    ctx.fillStyle = ribbon
    ctx.fillRect(-0.057, -0.066, 0.114, 0.098)
    ctx.restore()
}

function tree(ctx, beat) {
    Art.oval(ctx, 348, 561, 139, 19, "#643e34")
    Art.oval(ctx, 353, 565, 113, 14, "#b47e63")
    Art.evergreen(ctx, 352, 552, 414, null, "#2b5545")
    Art.evergreen(ctx, 350, 543, 380, null, "#38664e")

    const garlands = [[315, 263, 383, 253, 16], [294, 341, 413, 329, 24],
                       [269, 417, 431, 399, 26], [247, 482, 448, 465, 25]]
    garlands.forEach(([x1, y1, x2, y2, sag], i) => {
        Art.stringLights(ctx, x1, y1, x2, y2, sag, 6 + i * 2, 3.0, beat, (3 - i) / 4, (4 - i) / 4)
    })
    for (const [x, y, i] of [[353, 222, 0], [334, 295, 1], [387, 305, 0], [314, 370, 2],
                             [359, 373, 0], [405, 366, 1], [296, 453, 1], [345, 461, 2],
                             [391, 443, 0], [437, 488, 1], [275, 509, 0], [377, 496, 2]]) {
        Art.oval(ctx, x, y, 7, 8, ["#bf5955", "#ddab63", "#7ba7a3"][i])
        Art.oval(ctx, x - 2, y - 3, 1.8, 2.5, "#f5d5a8")
    }
    Art.glow(ctx, 352, 142, 44, 1, 0.75, 0.34, 0.55 + beat.flash * 0.28)
    Art.star(ctx, 352, 142, 20, "#fada8c")
    present(ctx, 237, 506, 61, 47, "#a85250", "#ecc084")
    present(ctx, 291, 522, 66, 42, "#598379", "#ebc490")
    present(ctx, 380, 512, 63, 56, "#ad5453", "#e6c484")
    present(ctx, 341, 554, 51, 29, "#bf9163", "#8c4a48")
    present(ctx, 435, 547, 48, 37, "#81928b", "#e3ba86")
}

function wreath(ctx, x, y, radius) {
    ctx.beginPath()
    ctx.ellipse(x - radius, y - radius, radius * 2, radius * 2)
    ctx.lineWidth = 15
    ctx.strokeStyle = "#284c40"
    ctx.stroke()
    for (let i = 0; i < 32; i++) {
        const angle = i * Math.PI / 16
        ctx.save()
        ctx.translate(x + Math.cos(angle) * radius, y + Math.sin(angle) * radius)
        ctx.rotate(angle + 0.55)
        Art.oval(ctx, 0, 0, 10, 4, i % 2 ? "#477054" : "#365b49")
        if (i % 3 === 0)
            Art.oval(ctx, 6, 0, 3.4, 3.4, "#c7655e")
        ctx.restore()
    }
    Art.polygon(ctx, [[x - 24, y + radius - 5], [x, y + radius], [x + 25, y + radius - 6],
                      [x + 20, y + radius + 9], [x + 5, y + radius + 5],
                      [x + 13, y + radius + 26], [x + 2, y + radius + 19],
                      [x - 10, y + radius + 26], [x - 5, y + radius + 5],
                      [x - 23, y + radius + 10]], "#a34c4e")
}

function mantelClock(ctx, x, y) {
    Art.oval(ctx, x, y, 40, 40, "#63483d")
    Art.oval(ctx, x, y, 37, 37, "#ba8f62")
    Art.oval(ctx, x, y, 33, 33, "#eddbb6")
    for (let i = 0; i < 12; i++) {
        const angle = i * Math.PI / 6
        ctx.save()
        ctx.translate(x + Math.sin(angle) * 27, y - Math.cos(angle) * 27)
        ctx.rotate(angle)
        ctx.fillStyle = "#765a47"
        ctx.fillRect(-1.1, -1.8, 2.2, i % 3 === 0 ? 5.0 : 3.2)
        ctx.restore()
    }

    const now = new Date()
    const minutes = now.getMinutes() + now.getSeconds() / 60
    const hands = [
        [(now.getHours() + minutes / 60) * Math.PI / 6, 15, 3.2, "#4c403b"],
        [minutes * Math.PI / 30, 23, 2.2, "#4c403b"],
        [(now.getSeconds() + now.getMilliseconds() / 1000) * Math.PI / 30, 25, 1, "#aa5950"]
    ]
    ctx.lineCap = "round"
    for (const [angle, length, width, color] of hands) {
        ctx.beginPath()
        ctx.moveTo(x, y)
        ctx.lineTo(x + Math.sin(angle) * length, y - Math.cos(angle) * length)
        ctx.lineWidth = width
        ctx.strokeStyle = color
        ctx.stroke()
    }
    Art.oval(ctx, x, y, 2.8, 2.8, "#856549")
}

function stocking(ctx, x, y, color, time) {
    ctx.save()
    ctx.translate(x, y)
    ctx.rotate(Math.sin(time * 1.5 + x) * 0.034)
    ctx.strokeStyle = "#c69c68"
    ctx.lineWidth = 2
    ctx.beginPath()
    ctx.moveTo(3, 6)
    ctx.quadraticCurveTo(-8, -11, 9, -11)
    ctx.stroke()
    ctx.beginPath()
    ctx.moveTo(0, 5)
    ctx.lineTo(29, 5)
    ctx.lineTo(27, 43)
    ctx.quadraticCurveTo(31, 59, 14, 65)
    ctx.quadraticCurveTo(-8, 71, -15, 58)
    ctx.quadraticCurveTo(-21, 47, 0, 42)
    ctx.closePath()
    ctx.fillStyle = color
    ctx.fill()
    ctx.fillStyle = "#e9d5b6"
    ctx.fillRect(-3, 1, 35, 12)
    Art.star(ctx, 14, 30, 7, "#efc793")
    ctx.restore()
}

function fireplace(ctx, time, beat) {
    const stones = ["#988474", "#a18b77", "#ad9883", "#8d796f", "#b09b85"]
    ctx.fillStyle = "#6f5a51"
    ctx.fillRect(617, 273, 371, 238)
    for (let row = 0; row < 7; row++) {
        for (let i = 0; i < 7; i++) {
            const x = 622 + i * 53 + (row % 2) * 19
            const y = 280 + row * 32
            const length = Math.min(48 - ((i * 7 + row * 11) % 8), 984 - x)
            Art.polygon(ctx, [[x, y + 3], [x + 5, y], [x + length - 3, y + 1],
                              [x + length, y + 21], [x + length - 5, y + 26],
                              [x + 2, y + 26]], stones[(i * 3 + row * 2) % stones.length])
        }
    }
    ctx.beginPath()
    ctx.moveTo(690, 509)
    ctx.lineTo(690, 392)
    ctx.quadraticCurveTo(690, 347, 735, 347)
    ctx.lineTo(868, 347)
    ctx.quadraticCurveTo(913, 347, 913, 392)
    ctx.lineTo(913, 509)
    ctx.fillStyle = "#57413b"
    ctx.fill()
    ctx.strokeStyle = "#c1a48b"
    ctx.lineWidth = 6
    ctx.stroke()
    ctx.save()
    ctx.clip()
    ctx.fillStyle = "#30272b"
    ctx.fillRect(688, 347, 230, 167)
    Art.glow(ctx, 802, 485, 112, 1, 0.38, 0.16, 0.53 + beat.flash * 0.18)
    Art.oval(ctx, 801, 497, 97, 12, "#6b3831")
    for (let i = 0; i < 5; i++) {
        const x = 750 + i * 25
        const sway = Math.sin(time * (4.6 + i * 0.5) + i * 2)
        const height = 37 + (i % 3) * 18 + sway * 8 + beat.flash * 19
        const tipX = x + sway * 12
        ctx.beginPath()
        ctx.moveTo(x - 19, 492)
        ctx.bezierCurveTo(x - 29, 474, x + 13, 456, tipX, 490 - height)
        ctx.bezierCurveTo(tipX + 36, 492 - height * 0.65, x + 12, 470, x + 21, 490)
        ctx.quadraticCurveTo(x, 504, x - 19, 492)
        const flame = ctx.createLinearGradient(0, 490 - height, 0, 495)
        flame.addColorStop(0, "#ef7949")
        flame.addColorStop(0.72, "#f8b85b")
        flame.addColorStop(1, "#ffe7a2")
        ctx.fillStyle = flame
        ctx.fill()
    }
    Art.polygon(ctx, [[719, 491], [725, 482], [849, 496], [858, 506], [847, 510]], "#563630")
    Art.polygon(ctx, [[751, 500], [855, 482], [873, 490], [866, 503], [750, 512]], "#704437")
    for (let i = 0; i < 11; i++) {
        const rise = (time * (0.37 + i % 3 * 0.06) + i * 0.21) % 1
        Art.oval(ctx, 740 + i * 12 + Math.sin(rise * 8 + i) * 7, 482 - rise * 117,
                 1.8 - rise, 1.8 - rise, Qt.rgba(1, 0.65, 0.26, (1 - rise) * 0.75))
    }
    ctx.restore()

    Art.polygon(ctx, [[618, 504], [986, 504], [1004, 530], [602, 530]], "#c3a58b")
    ctx.fillStyle = "#826856"
    ctx.fillRect(602, 530, 402, 12)
    ctx.fillStyle = "#7a4f3e"
    ctx.fillRect(601, 261, 402, 19)
    ctx.fillStyle = "#b17d57"
    ctx.fillRect(591, 251, 422, 11)
    ctx.fillStyle = "#54372f"
    ctx.fillRect(608, 278, 389, 6)

    for (let i = 0; i < 32; i++) {
        const x = 618 + i * 12
        const y = 274 + 11 * Math.sin(i / 31 * Math.PI)
        Art.oval(ctx, x, y, 12, 6, i % 2 ? "#436650" : "#355744")
        if (i % 3 === 0)
            Art.oval(ctx, x + 2, y + 1, 3, 3, "#bb5d54")
    }
    Art.stringLights(ctx, 615, 277, 991, 277, 12, 19, 2.5, beat)
    stocking(ctx, 652, 296, "#a54549", time)
    stocking(ctx, 746, 300, "#4c7766", time)
    stocking(ctx, 840, 300, "#a54549", time)
    stocking(ctx, 933, 296, "#4c7766", time)

    wreath(ctx, 797, 159, 54)
    mantelClock(ctx, 797, 159)
    for (const [x, height] of [[638, 40], [665, 27], [684, 34]]) {
        ctx.fillStyle = "#e3c598"
        ctx.fillRect(x - 5, 250 - height, 10, height)
        Art.glow(ctx, x, 244 - height, 19, 1, 0.60, 0.25, 0.49)
        Art.oval(ctx, x, 244 - height, 3, 6, "#ffd685")
    }
    present(ctx, 900, 204, 66, 47, "#56806a", "#d8b976", time + 10)
}

function cookie(ctx, x, y, size, bitten) {
    ctx.save()
    ctx.translate(x, y)
    ctx.scale(size, size)
    ctx.beginPath()
    if (bitten) {
        ctx.arc(0, 0, 1, -0.08, Math.PI * 2 - 1.54)
        ctx.quadraticCurveTo(-0.10, -0.67, 0.26, -0.63)
        ctx.quadraticCurveTo(0.25, -0.40, 0.49, -0.40)
        ctx.quadraticCurveTo(0.56, -0.12, 0.76, -0.26)
        ctx.quadraticCurveTo(0.80, -0.07, 0.997, -0.08)
        ctx.closePath()
    } else {
        ctx.arc(0, 0, 1, 0, Math.PI * 2)
    }
    ctx.fillStyle = "#bc7e48"
    ctx.fill()
    ctx.strokeStyle = "#e1a86c"
    ctx.lineWidth = 0.10
    ctx.stroke()
    for (const [cx, cy] of [[-0.48, -0.44], [-0.18, 0.03], [0.48, 0.18], [-0.46, 0.55], [0.17, 0.68]])
        Art.oval(ctx, cx, cy, 0.10, 0.075, "#6c4437")
    ctx.restore()
}

function santaSnack(ctx) {
    Art.oval(ctx, 547, 610, 88, 11, "#663e34")
    ctx.fillStyle = "#604038"
    ctx.fillRect(488, 559, 9, 49)
    ctx.fillRect(591, 559, 9, 49)
    Art.oval(ctx, 543, 555, 75, 22, "#613d34")
    Art.oval(ctx, 543, 550, 75, 21, "#b17b57")
    Art.oval(ctx, 532, 551, 48, 14, "#dbd5ba")
    Art.oval(ctx, 532, 549, 43, 11, "#f3e6c8")
    cookie(ctx, 513, 546, 9, false)
    cookie(ctx, 529, 552, 9, false)
    cookie(ctx, 551, 548, 14, true)
    Art.oval(ctx, 566, 550, 1.5, 1.1, "#b0784a")
    Art.oval(ctx, 571, 547, 1.3, 1.0, "#b0784a")

    Art.polygon(ctx, [[574, 508], [598, 508], [595, 542], [578, 542]], "#c2c3ae")
    Art.polygon(ctx, [[576, 520], [596, 520], [593, 541], [579, 541]], "#f8e7ca")
    Art.oval(ctx, 586, 507, 12, 4, "#d8d8c3")
    Art.oval(ctx, 586, 520, 9, 2.5, "#fff0d3")
}

function runningElf(ctx, x, ground, stride) {
    const lift = Math.abs(Math.sin(stride)) * 5
    ctx.save()
    ctx.translate(x, ground - lift)
    ctx.lineCap = "round"
    for (const direction of [-1, 1]) {
        const swing = Math.sin(stride) * direction
        const footX = swing * 12
        const footY = -2 - Math.max(0, swing) * 7
        ctx.beginPath()
        ctx.moveTo(-1, -14)
        ctx.lineTo(swing * 6, -8)
        ctx.lineTo(footX, footY)
        ctx.lineWidth = 4.5
        ctx.strokeStyle = direction < 0 ? "#61445a" : "#80394c"
        ctx.stroke()
        Art.oval(ctx, footX + 2, footY, 4.5, 2.2, "#473841")
    }
    Art.polygon(ctx, [[-8, -12], [-6, -27], [6, -29], [9, -16], [5, -12]], "#ac4052")
    ctx.beginPath()
    ctx.moveTo(2, -24)
    ctx.lineTo(-3 - Math.sin(stride) * 6, -18)
    ctx.lineTo(5 - Math.sin(stride) * 9, -16)
    ctx.lineWidth = 3.9
    ctx.strokeStyle = "#cb5660"
    ctx.stroke()
    Art.oval(ctx, 5 - Math.sin(stride) * 9, -16, 2.2, 2.0, "#f1bf96")
    Art.polygon(ctx, [[-5, -26], [2, -24], [8, -28], [6, -32], [-5, -31]], "#f1dbb6")
    Art.polygon(ctx, [[1, -36], [-9, -40], [-5, -32], [2, -31]], "#d99579")
    Art.oval(ctx, 4, -34, 7, 7.3, "#efb28c")
    Art.oval(ctx, 8.5, -35, 1.2, 1.3, "#443744")
    Art.polygon(ctx, [[-4, -37], [-7, -51], [-16, -53], [-8, -57], [2, -51],
                      [11, -40], [10, -37]], "#a73450")
    Art.oval(ctx, -16, -53, 2.8, 2.8, "#f2dec0")
    Art.polygon(ctx, [[-4, -40], [11, -42], [12, -38], [-4, -36]], "#f2dec0")
    ctx.restore()
}

function runningCat(ctx, x, ground, stride) {
    const leap = Math.abs(Math.sin(stride)) * 5
    ctx.save()
    ctx.translate(x, ground - leap)
    ctx.lineCap = "round"
    ctx.strokeStyle = "#9b5e40"
    ctx.lineWidth = 7
    ctx.beginPath()
    ctx.moveTo(-23, -19)
    ctx.bezierCurveTo(-39, -18, -47, -23, -52, -34 + Math.sin(stride) * 8)
    ctx.stroke()

    for (let leg = 0; leg < 4; leg++) {
        const hip = -19 + leg * 12
        const swing = Math.sin(stride + leg * 1.65)
        const paw = hip + swing * 12
        const pawY = -2 - Math.max(0, swing) * 7
        ctx.beginPath()
        ctx.moveTo(hip, -16)
        ctx.quadraticCurveTo(hip + swing * 3, -7, paw, pawY)
        ctx.lineWidth = 5.4
        ctx.strokeStyle = leg % 2 ? "#bd774a" : "#975e48"
        ctx.stroke()
        Art.oval(ctx, paw + 2, pawY, 3.8, 2.5, "#d49462")
    }

    Art.oval(ctx, -4, -18, 26, 11, "#b97549")
    Art.oval(ctx, 20, -21, 12, 11, "#d1915b")
    Art.polygon(ctx, [[12, -25], [11, -40], [22, -29]], "#b57150")
    Art.polygon(ctx, [[22, -30], [29, -40], [31, -26]], "#b57150")
    Art.polygon(ctx, [[24, -30], [29, -36], [29, -28]], "#e3a084")
    Art.oval(ctx, 28, -18, 8, 5, "#edc093")
    Art.oval(ctx, 25, -23, 2.1, 2.1, "#4c5544")
    Art.oval(ctx, 35, -19, 2, 1.6, "#865454")
    for (const stripe of [-16, -8, 0]) {
        ctx.beginPath()
        ctx.moveTo(stripe, -27)
        ctx.quadraticCurveTo(stripe + 5, -24, stripe + 4, -20)
        ctx.strokeStyle = "#905840"
        ctx.lineWidth = 2.6
        ctx.stroke()
    }
    ctx.restore()
}

function mouseHole(ctx, x, blinkTime) {
    ctx.beginPath()
    ctx.moveTo(x - 15, 504)
    ctx.lineTo(x - 15, 492)
    ctx.quadraticCurveTo(x - 15, 477, x, 477)
    ctx.quadraticCurveTo(x + 15, 477, x + 15, 492)
    ctx.lineTo(x + 15, 504)
    ctx.closePath()
    ctx.fillStyle = "#261d23"
    ctx.fill()
    ctx.strokeStyle = "#54372e"
    ctx.lineWidth = 2
    ctx.stroke()

    if (blinkTime < 0)
        return
    const phase = blinkTime % 1.65
    const opening = Math.min(1, Math.abs(phase - 0.55) / 0.09)
    for (const offset of [-4, 4])
        Art.oval(ctx, x + offset, 491, 2.4, 2.7 * opening + 0.25, "#eed5a1")
}

function cookieMouse(ctx, x, y, size, facing, stride, sniff) {
    ctx.save()
    ctx.translate(x, y)
    ctx.scale(facing * size, size)
    ctx.beginPath()
    ctx.moveTo(-9, -4)
    ctx.bezierCurveTo(-17, 1, -23, -2, -25, -7 + Math.sin(stride) * 2)
    ctx.strokeStyle = "#c28e86"
    ctx.lineWidth = 1.8
    ctx.lineCap = "round"
    ctx.stroke()
    for (const hip of [-7, 5])
        Art.oval(ctx, hip + Math.sin(stride + hip) * 2, 0, 3.5, 1.8, "#a57d74")
    Art.oval(ctx, -4, -6, 11, 7, "#8d7878")
    Art.oval(ctx, 6, -12, 4.6, 5.5, "#9c8181")
    Art.oval(ctx, 6, -12, 2.8, 3.5, "#d29e9a")
    Art.polygon(ctx, [[3, -11], [10, -10], [17 + sniff, -5], [11, -2], [3, -3]],
                "#ab9390")
    Art.oval(ctx, 10, -7.5, 1.5, 1.5, "#32262a")
    Art.oval(ctx, 16.5 + sniff, -5, 1.5, 1.3, "#593a40")
    ctx.restore()
}

function cookieRaid(ctx, cycle, catArrival) {
    const holeX = 539
    const escape = (cycle - catArrival) / 0.70
    const approach = Math.min(1, cycle / 2.35)
    mouseHole(ctx, holeX, cycle - catArrival - 0.70)
    if (escape >= 1) {
        santaSnack(ctx)
        return
    }

    const path = escape > 0 ? 1 - escape : approach
    // Walk beneath the table, pause, then spring around its left edge onto the tabletop.
    const floor = Math.min(1, path / 0.61)
    const hop = Math.max(0, (path - 0.77) / 0.23)
    const arc = Math.sin(hop * Math.PI)
    const x = holeX - 19 * floor - 19 * hop - 33 * arc
    const y = 497 + 101 * floor - 53 * hop - 43 * arc
    const sniff = path === 1 ? Math.sin(cycle * 24) : 0
    const direction = escape > 0 ? -1 : 1
    const facing = hop > 0.56 ? direction : -direction
    if (hop > 0)
        santaSnack(ctx)
    cookieMouse(ctx, x, y, Math.min(1, path / 0.11), facing, floor * 44, sniff)
    if (hop === 0)
        santaSnack(ctx)
}

function rugChase(ctx, left, right, cycle) {
    const progress = (cycle - 3) / 7
    if (progress < 0 || progress > 1)
        return

    const ground = 626
    const elfX = left - 35 + progress * (right - left + 192)
    const catX = elfX - 80 - 12 * Math.cos(progress * Math.PI * 2)
    Art.oval(ctx, catX, ground + 1, 33, 4, "rgba(56,33,32,0.32)")
    Art.oval(ctx, elfX, ground - 5, 13, 3, "rgba(56,33,32,0.32)")
    runningCat(ctx, catX, ground, cycle * 16)
    runningElf(ctx, elfX, ground - 6, cycle * 19)
}

function paint(ctx, w, h, time, beatAge, musicLevel, snowstorm = false) {
    if (w <= 0 || h <= 0)
        return

    const roomLeft = -192
    const roomRight = 1175
    const roomWidth = roomRight - roomLeft
    const roomHeight = 650
    const scale = Math.min(w / roomWidth, h / roomHeight)
    const left = roomLeft + (roomWidth - w / scale) / 2
    const top = (roomHeight - h / scale) / 2
    const right = left + w / scale
    const beat = { age: beatAge, flash: Math.exp(-beatAge / 0.09) }
    const chaseCycle = time % chaseCycleLength
    const catArrival = 3 + 7 * 92 / (right - left + 192)

    ctx.save()
    ctx.translate(-left * scale, -top * scale)
    ctx.scale(scale, scale)
    room(ctx, left, top, right, roomHeight - top, beat)
    morningWindow(ctx, time, snowstorm)
    wallPictures(ctx)
    windmillPicture(ctx)
    chairPortraits(ctx)
    mooseMount(ctx, time)
    holidayBells(ctx)
    gramophone(ctx, time, musicLevel, beat)
    seating(ctx, -14, 1, 1)
    fireplace(ctx, time, beat)
    seating(ctx, 1171, -0.67, 0.88, true)
    tree(ctx, beat)
    cookieRaid(ctx, chaseCycle, catArrival)
    rugChase(ctx, left, right, chaseCycle)
    ctx.restore()
}

function catAtWindow(ctx, x, sill, time, unit) {
    const cycle = time % chaseCycleLength
    const rise = Math.max(0, Math.min(1, (cycle - 10.65) / 0.8, (16.25 - cycle) / 0.68))
    if (rise === 0)
        return

    const peek = rise * rise * (3 - 2 * rise)
    const zoom = unit / 435
    ctx.save()
    ctx.translate(x, sill + (1 - peek) * 64 * zoom)
    ctx.scale(zoom, zoom)
    Art.oval(ctx, 0, 7, 25, 27, "#b97549")
    Art.polygon(ctx, [[-25, -23], [-27, -51], [-8, -36], [9, -36], [25, -51],
                      [26, -22]], "#ad6949")
    Art.polygon(ctx, [[-22, -35], [-23, -45], [-13, -36]], "#e3a084")
    Art.polygon(ctx, [[15, -36], [22, -45], [22, -33]], "#e3a084")
    Art.oval(ctx, 0, -20, 27, 19, "#d1915b")
    for (const stripe of [-1, 0, 1]) {
        const center = stripe * 8
        Art.polygon(ctx, [[center - 3, -37], [center + 3, -37], [center, -29]], "#905840")
    }
    for (const side of [-1, 1]) {
        const eyeX = side * 10
        Art.oval(ctx, eyeX, -22, 4.5, 4.7, "#d6cc88")
        Art.oval(ctx, eyeX + Math.sin(cycle * 2.1), -22, 1.9, 3.7, "#3d493e")
        Art.oval(ctx, side * 6, -13, 7.6, 5.4, "#edc093")
        Art.oval(ctx, side * 16, -1, 7.4, 5.2, "#d59a68")
        ctx.beginPath()
        ctx.moveTo(side * 14, -14)
        ctx.lineTo(side * 30, -17)
        ctx.moveTo(side * 14, -12)
        ctx.lineTo(side * 29, -10)
        ctx.lineWidth = 1
        ctx.strokeStyle = "#f1d2ac"
        ctx.stroke()
    }
    Art.polygon(ctx, [[-3.4, -16], [3.4, -16], [0, -12]], "#865454")
    ctx.restore()
}

function nearbyFlakes(ctx, w, h, time, unit) {
    for (let i = 0; i < 24; i++) {
        const speed = 0.18 + (i % 5) * 0.028
        const x = ((i * 0.618034 + time * speed + Math.sin(time * 2 + i) * 0.05 + 1) % 1) * w
        const y = ((i * 0.754878 + time * (speed - 0.07)) % 1) * h
        const radius = unit * (0.006 + (i % 4) * 0.0025)
        Art.oval(ctx, x, y, radius * 1.55, radius * 0.85, "rgba(215,238,250,0.22)")
        Art.oval(ctx, x, y, radius, radius * 0.69, "rgba(248,252,255,0.76)")
        if (i % 3 === 0) {
            ctx.beginPath()
            for (let arm = 0; arm < 3; arm++) {
                const angle = arm * Math.PI / 3 + time * 0.72 + i
                const dx = Math.cos(angle) * radius * 1.65
                const dy = Math.sin(angle) * radius * 1.65
                ctx.moveTo(x - dx, y - dy)
                ctx.lineTo(x + dx, y + dy)
            }
            ctx.lineWidth = radius * 0.24
            ctx.strokeStyle = "rgba(241,251,255,0.68)"
            ctx.stroke()
        }
    }
}

function windowIce(ctx, inset, top, glassWidth, glassHeight, unit) {
    const frostWidth = unit * 0.16
    const frostHeight = unit * 0.12
    for (const side of [0, 1]) {
        ctx.save()
        ctx.translate(inset + side * glassWidth, top + glassHeight)
        ctx.scale(side === 0 ? 1 : -1, -1)
        const frost = ctx.createRadialGradient(0, 0, 0, 0, 0, frostWidth)
        frost.addColorStop(0, "rgba(218,240,249,0.77)")
        frost.addColorStop(1, "rgba(218,240,249,0)")
        ctx.fillStyle = frost
        ctx.fillRect(0, 0, frostWidth, frostHeight)
        ctx.beginPath()
        for (let i = 0; i < 5; i++) {
            const x = frostWidth * (0.08 + i * 0.14)
            const tip = frostHeight * (0.73 - i * 0.105)
            ctx.moveTo(x, 0)
            ctx.lineTo(x * 0.8, tip)
            ctx.moveTo(x * 0.9, tip * 0.5)
            ctx.lineTo(x + frostWidth * 0.08, tip * 0.73)
        }
        ctx.lineWidth = unit * 0.0019
        ctx.strokeStyle = "rgba(231,248,255,0.53)"
        ctx.stroke()
        ctx.restore()
    }

    for (const [offset, length] of [[0.014, 0.05], [0.034, 0.084], [0.055, 0.038],
                                    [0.84, 0.036], [0.868, 0.067], [0.89, 0.047],
                                    [0.958, 0.076], [0.979, 0.043]]) {
        const x = inset + glassWidth * offset
        const width = unit * 0.016
        const height = unit * length
        Art.polygon(ctx, [[x - width / 2, top], [x + width / 2, top],
                          [x + width * 0.26, top + height * 0.61],
                          [x - width * 0.12, top + height]], "rgba(189,220,236,0.79)")
        Art.polygon(ctx, [[x - width * 0.28, top], [x, top],
                          [x - width * 0.12, top + height * 0.8]], "#e4f4fa")
    }
}

function paintThroughWindow(ctx, w, h, time, beatAge, musicLevel) {
    if (w <= 0 || h <= 0)
        return

    const unit = Math.min(w, h)
    const shutter = unit * 0.12
    const frame = unit * 0.035
    const sill = unit * 0.055
    const inset = shutter + frame
    const glassWidth = w - 2 * inset
    const glassHeight = h - frame - sill
    ctx.save()
    ctx.translate(inset, frame)
    paint(ctx, glassWidth, glassHeight, time, beatAge, musicLevel, true)
    catAtWindow(ctx, glassWidth * 0.74, glassHeight, time, unit)

    const reflection = ctx.createLinearGradient(0, 0, glassWidth, glassHeight)
    reflection.addColorStop(0, "rgba(175,209,229,0.18)")
    reflection.addColorStop(0.55, "rgba(175,209,229,0.03)")
    reflection.addColorStop(1, "rgba(96,137,165,0.13)")
    ctx.fillStyle = reflection
    ctx.fillRect(0, 0, glassWidth, glassHeight)
    ctx.restore()

    ctx.fillStyle = "#37424b"
    ctx.fillRect(shutter, 0, w - 2 * shutter, frame)
    ctx.fillRect(shutter, frame, frame, glassHeight)
    ctx.fillRect(w - inset, frame, frame, glassHeight)
    ctx.lineWidth = frame * 0.2
    ctx.strokeStyle = "#82949a"
    ctx.strokeRect(inset - 1, frame - 1, glassWidth + 2, glassHeight + 2)

    const bar = frame * 0.39
    ctx.fillStyle = "#52636a"
    ctx.fillRect((w - bar) / 2, frame, bar, glassHeight)
    ctx.fillRect(inset, frame + (glassHeight - bar) / 2, glassWidth, bar)

    for (const x of [0, w - shutter]) {
        ctx.fillStyle = "#273e3b"
        ctx.fillRect(x, 0, shutter, h)
        ctx.fillStyle = "#4c6860"
        ctx.fillRect(x + frame * 0.32, frame * 0.42, shutter - frame * 0.64, h - sill)
        const slat = unit * 0.048
        for (let y = frame; y + slat < h - sill; y += slat) {
            ctx.fillStyle = "#39534e"
            ctx.fillRect(x + frame * 0.55, y, shutter - frame * 1.1, slat * 0.78)
            ctx.fillStyle = "#729087"
            ctx.fillRect(x + frame * 0.55, y, shutter - frame * 1.1, slat * 0.12)
        }
        const hingeX = x === 0 ? x + shutter - frame * 0.75 : x
        for (const y of [h * 0.23, h * 0.69]) {
            ctx.fillStyle = "#29353a"
            ctx.fillRect(hingeX, y, frame * 0.75, bar)
            Art.oval(ctx, hingeX + frame * 0.38, y + bar / 2, bar * 0.19, bar * 0.19,
                     "#a3afa9")
        }
    }

    ctx.fillStyle = "#465760"
    ctx.fillRect(0, h - sill, w, sill)
    Art.polygon(ctx, [[0, h - sill * 1.03], [w * 0.13, h - sill * 1.18],
                      [w * 0.29, h - sill * 1.02], [w * 0.45, h - sill * 1.10],
                      [w * 0.61, h - sill * 0.99], [w * 0.83, h - sill * 1.13],
                      [w, h - sill * 1.02], [w, h - sill * 0.58],
                      [w * 0.67, h - sill * 0.46], [w * 0.38, h - sill * 0.61],
                      [0, h - sill * 0.48]], "#d6e4ea")
    windowIce(ctx, inset, frame, glassWidth, glassHeight, unit)
    stormSnow(ctx, 0, 0, w, h, time, 119, unit)
    nearbyFlakes(ctx, w, h, time, unit)
}
