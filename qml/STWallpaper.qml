import QtQuick

Item {
    id: wallpaper
    anchors.fill: parent
    property string wallpaperStyle: "Mint"

    Canvas {
        id: artwork
        anchors.fill: parent
        renderTarget: Canvas.FramebufferObject
        antialiasing: true

        onPaint: {
            var ctx = getContext("2d")
            var w = width
            var h = height
            ctx.clearRect(0, 0, w, h)

            // Selectable ST wallpaper palettes.
            var palette = wallpaper.wallpaperStyle === "Ocean"
                ? ["#f1f7fc", "#d9eaf4", "#b8d5e7"]
                : wallpaper.wallpaperStyle === "Sunset"
                  ? ["#fff5ed", "#f7dfd1", "#eac4bd"]
                  : wallpaper.wallpaperStyle === "Midnight"
                    ? ["#182536", "#26394e", "#3b4b61"]
                    : ["#f7fafb", "#eaf3f0", "#dcebe6"]
            var base = ctx.createLinearGradient(0, 0, w, h)
            base.addColorStop(0.0, palette[0])
            base.addColorStop(0.45, palette[1])
            base.addColorStop(1.0, palette[2])
            ctx.fillStyle = base
            ctx.fillRect(0, 0, w, h)

            // Diffused light fields.
            var glow = ctx.createRadialGradient(w * 0.78, h * 0.19, 2, w * 0.78, h * 0.19, Math.max(w, h) * 0.72)
            var glowCenter = wallpaper.wallpaperStyle === "Midnight" ? "rgba(111,157,196,0.30)"
                : wallpaper.wallpaperStyle === "Sunset" ? "rgba(255,211,183,0.70)"
                : wallpaper.wallpaperStyle === "Ocean" ? "rgba(191,224,255,0.78)"
                : "rgba(255,255,255,0.96)"
            glow.addColorStop(0.0, glowCenter)
            glow.addColorStop(0.48, wallpaper.wallpaperStyle === "Midnight" ? "rgba(71,112,151,0.20)" : "rgba(212,239,226,0.43)")
            glow.addColorStop(1.0, "rgba(235,245,242,0)")
            ctx.fillStyle = glow
            ctx.fillRect(0, 0, w, h)

            var coolGlow = ctx.createRadialGradient(w * 0.08, h * 0.84, 0, w * 0.08, h * 0.84, Math.max(w, h) * 0.52)
            coolGlow.addColorStop(0.0, "rgba(255,255,255,0.82)")
            coolGlow.addColorStop(1.0, "rgba(255,255,255,0)")
            ctx.fillStyle = coolGlow
            ctx.fillRect(0, 0, w, h)

            // Tall translucent architectural fins in the distance.
            ctx.save()
            for (var n = 0; n < 8; ++n) {
                var x = w * (0.56 + n * 0.055)
                var top = h * (0.06 + (n % 3) * 0.055)
                var fin = ctx.createLinearGradient(x, top, x + w * 0.035, h * 0.84)
                fin.addColorStop(0, "rgba(255,255,255,0.48)")
                fin.addColorStop(0.5, "rgba(178,224,204,0.12)")
                fin.addColorStop(1, "rgba(255,255,255,0.20)")
                ctx.fillStyle = fin
                ctx.fillRect(x, top, w * 0.024, h * 0.71)
                ctx.strokeStyle = "rgba(255,255,255,0.55)"
                ctx.lineWidth = 1
                ctx.strokeRect(x, top, w * 0.024, h * 0.71)
            }
            ctx.restore()

            // Large glass orbit on the right.
            ctx.save()
            ctx.beginPath()
            ctx.arc(w * 0.79, h * 0.43, Math.min(w, h) * 0.285, 0, Math.PI * 2)
            var orbit = ctx.createLinearGradient(w * 0.58, h * 0.16, w * 0.98, h * 0.76)
            orbit.addColorStop(0, "rgba(255,255,255,0.82)")
            orbit.addColorStop(0.35, "rgba(58,177,125,0.70)")
            orbit.addColorStop(0.68, "rgba(207,239,223,0.68)")
            orbit.addColorStop(1, "rgba(255,255,255,0.84)")
            ctx.strokeStyle = orbit
            ctx.lineWidth = Math.max(12, Math.min(w, h) * 0.035)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(w * 0.79, h * 0.43, Math.min(w, h) * 0.255, -0.25, Math.PI * 1.62)
            ctx.strokeStyle = "rgba(255,255,255,0.78)"
            ctx.lineWidth = 2
            ctx.stroke()
            ctx.restore()

            // Rear emerald ribbon.
            ctx.save()
            ctx.beginPath()
            ctx.moveTo(-w * 0.08, h * 0.49)
            ctx.bezierCurveTo(w * 0.12, h * 0.28, w * 0.27, h * 0.78, w * 0.49, h * 0.57)
            ctx.bezierCurveTo(w * 0.68, h * 0.39, w * 0.79, h * 0.20, w * 1.08, h * 0.23)
            ctx.lineTo(w * 1.08, h * 0.46)
            ctx.bezierCurveTo(w * 0.82, h * 0.35, w * 0.70, h * 0.72, w * 0.49, h * 0.75)
            ctx.bezierCurveTo(w * 0.25, h * 0.89, w * 0.11, h * 0.47, -w * 0.08, h * 0.70)
            ctx.closePath()
            var greenGlass = ctx.createLinearGradient(0, h * 0.35, w, h * 0.80)
            greenGlass.addColorStop(0, "rgba(168,222,195,0.12)")
            greenGlass.addColorStop(0.27, "rgba(32,151,99,0.78)")
            greenGlass.addColorStop(0.55, "rgba(94,198,147,0.62)")
            greenGlass.addColorStop(0.78, "rgba(16,123,82,0.82)")
            greenGlass.addColorStop(1, "rgba(224,246,234,0.22)")
            ctx.fillStyle = greenGlass
            ctx.fill()
            ctx.strokeStyle = "rgba(255,255,255,0.74)"
            ctx.lineWidth = 2
            ctx.stroke()
            ctx.restore()

            // Silver-white ribbon sweeping across the green ring.
            ctx.save()
            ctx.beginPath()
            ctx.moveTo(-w * 0.1, h * 0.28)
            ctx.bezierCurveTo(w * 0.16, h * 0.39, w * 0.25, h * 0.74, w * 0.48, h * 0.62)
            ctx.bezierCurveTo(w * 0.72, h * 0.50, w * 0.79, h * 0.36, w * 1.1, h * 0.16)
            ctx.lineTo(w * 1.1, h * 0.31)
            ctx.bezierCurveTo(w * 0.82, h * 0.56, w * 0.70, h * 0.71, w * 0.48, h * 0.77)
            ctx.bezierCurveTo(w * 0.25, h * 0.88, w * 0.13, h * 0.48, -w * 0.1, h * 0.43)
            ctx.closePath()
            var silver = ctx.createLinearGradient(0, h * 0.2, w, h * 0.8)
            silver.addColorStop(0, "rgba(255,255,255,0.96)")
            silver.addColorStop(0.36, "rgba(225,237,235,0.80)")
            silver.addColorStop(0.61, "rgba(255,255,255,0.94)")
            silver.addColorStop(1, "rgba(197,218,213,0.72)")
            ctx.fillStyle = silver
            ctx.fill()
            ctx.strokeStyle = "rgba(255,255,255,0.96)"
            ctx.lineWidth = 2
            ctx.stroke()
            ctx.restore()

            // Low flowing glass wave and reflective stage.
            ctx.save()
            ctx.beginPath()
            ctx.moveTo(-w * 0.05, h * 0.68)
            ctx.bezierCurveTo(w * 0.18, h * 0.56, w * 0.34, h * 0.86, w * 0.56, h * 0.73)
            ctx.bezierCurveTo(w * 0.76, h * 0.62, w * 0.89, h * 0.80, w * 1.08, h * 0.64)
            ctx.lineTo(w * 1.08, h * 1.05)
            ctx.lineTo(-w * 0.05, h * 1.05)
            ctx.closePath()
            var floor = ctx.createLinearGradient(0, h * 0.68, 0, h)
            floor.addColorStop(0, "rgba(202,231,218,0.48)")
            floor.addColorStop(0.38, "rgba(248,252,250,0.88)")
            floor.addColorStop(1, "rgba(211,232,224,0.92)")
            ctx.fillStyle = floor
            ctx.fill()
            ctx.restore()

            // Fine luminous contours.
            ctx.save()
            for (var k = 0; k < 5; ++k) {
                ctx.beginPath()
                ctx.moveTo(-w * 0.08, h * (0.72 + k * 0.025))
                ctx.bezierCurveTo(w * 0.20, h * (0.62 + k * 0.02), w * 0.38, h * (0.88 + k * 0.012), w * 0.63, h * (0.75 + k * 0.018))
                ctx.bezierCurveTo(w * 0.82, h * (0.66 + k * 0.022), w * 0.94, h * (0.84 + k * 0.016), w * 1.08, h * (0.73 + k * 0.02))
                ctx.strokeStyle = k === 0 ? "rgba(255,255,255,0.82)" : "rgba(100,171,139,0.16)"
                ctx.lineWidth = k === 0 ? 2 : 1
                ctx.stroke()
            }
            ctx.restore()

            // Small light particles, fixed positions for a calm desktop.
            ctx.save()
            var particles = [
                [0.13,0.19,2.1],[0.22,0.31,1.2],[0.39,0.17,1.6],[0.53,0.27,1.1],
                [0.64,0.12,1.5],[0.91,0.19,2.0],[0.87,0.58,1.2],[0.72,0.83,1.4],
                [0.31,0.84,1.2],[0.08,0.69,1.4],[0.47,0.91,1.1]
            ]
            for (var p = 0; p < particles.length; ++p) {
                ctx.beginPath()
                ctx.arc(w * particles[p][0], h * particles[p][1], particles[p][2], 0, Math.PI * 2)
                ctx.fillStyle = "rgba(255,255,255,0.86)"
                ctx.fill()
            }
            ctx.restore()
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Connections {
            target: wallpaper
            function onWallpaperStyleChanged() { artwork.requestPaint() }
        }
    }
}
