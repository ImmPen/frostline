import QtQuick 2.0

Canvas {
    id: wheel
    height: width
    property int pressedZone: -1
    readonly property bool playing: playerController.playing
    readonly property int count: playerController.trackCount
    readonly property int volume: playerController.volume
    onPlayingChanged: requestPaint()
    onPressedZoneChanged: requestPaint()
    onCountChanged: requestPaint()
    onVolumeChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    // Zones run clockwise from the top, with play/pause at the centre.
    function zone(x, y) {
        var dx = x / width - 0.5
        var dy = y / height - 0.5
        var radius = Math.sqrt(dx * dx + dy * dy)
        if (radius > 0.5) return -1
        if (radius <= 0.205) return 4
        if (Math.abs(dx) > Math.abs(dy)) return dx > 0 ? 1 : 3
        return dy > 0 ? 2 : 0
    }

    function available(index) {
        switch (index) {
        case 0: return volume < 100
        case 1: return count > 1
        case 2: return volume > 0
        case 3:
        case 4: return count > 0
        default: return false
        }
    }

    MouseArea {
        anchors.fill: parent
        onPressed: {
            var index = wheel.zone(mouse.x, mouse.y)
            if (wheel.available(index)) wheel.pressedZone = index
        }
        onCanceled: wheel.pressedZone = -1
        onReleased: {
            var index = wheel.pressedZone
            wheel.pressedZone = -1
            if (wheel.zone(mouse.x, mouse.y) !== index || !wheel.available(index)) return
            switch (index) {
            case 0: playerController.volume += 10; break
            case 1: playerController.nextTrack(); break
            case 2: playerController.volume -= 10; break
            case 3: playerController.previousTrack(); break
            case 4: playerController.togglePlayback(); break
            }
        }
    }

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        ctx.save()
        ctx.translate(width / 2, height / 2)
        ctx.scale(width / 400, height / 400)

        function disc(radius, colors) {
            var gradient = ctx.createLinearGradient(0, -radius, 0, radius)
            for (var i = 0; i < colors.length; ++i)
                gradient.addColorStop(i / (colors.length - 1), colors[i])
            ctx.fillStyle = gradient
            ctx.beginPath()
            ctx.arc(0, 0, radius, 0, 2 * Math.PI)
            ctx.fill()
        }

        function triangle(x, size) {
            ctx.beginPath()
            ctx.moveTo(x - size, -size)
            ctx.lineTo(x + size * 0.7, 0)
            ctx.lineTo(x - size, size)
            ctx.closePath()
            ctx.fill()
        }

        var brass = ["#ffe4b3", "#b47140", "#774125", "#e3a76a", "#865034"]
        disc(200, ["#060809", "#536066"])
        disc(195, brass)
        disc(189, ["#101317", "#090c0f"])
        disc(185, ["#49545b", "#242d34", "#131a20"])
        ctx.save()
        for (var tick = 0; tick < 80; ++tick) {
            ctx.fillStyle = tick % 5 === 0 ? "#dba568" : "#778085"
            ctx.fillRect(-1, -178, 2, tick % 5 === 0 ? 11 : 5)
            ctx.rotate(Math.PI / 40)
        }
        ctx.restore()

        for (var button = 0; button < 4; ++button) {
            ctx.save()
            ctx.rotate(button * Math.PI / 2)
            ctx.fillStyle = "#11171c"
            ctx.rotate(Math.PI / 4)
            ctx.fillRect(-1, -160, 2, 75)
            ctx.rotate(-Math.PI / 4)
            ctx.translate(0, -130)
            ctx.fillStyle = !available(button) ? "#73797b"
                          : pressedZone === button ? "#95edff" : "#ffe0ae"
            if (button % 2 === 0) {
                ctx.fillRect(-16, -2.5, 32, 5)
                if (button === 0) ctx.fillRect(-2.5, -16, 5, 32)
            } else {
                ctx.rotate(-Math.PI / 2)
                triangle(-8, 11)
                triangle(7, 11)
                ctx.fillRect(14, -11, 4, 22)
            }
            ctx.restore()
        }

        disc(83, ["#060708", "#62696a"])
        disc(77, brass)
        disc(71, ["#562f1b", "#ffdaa2"])
        disc(68, pressedZone === 4 ? ["#8a542f", "#d2995a"] : ["#ffe0a7", "#ce8b4d", "#995730"])
        ctx.fillStyle = count > 0 ? "#19222a" : "#846345"
        if (playing) {
            ctx.fillRect(-17, -21, 11, 42)
            ctx.fillRect(6, -21, 11, 42)
        } else {
            triangle(8, 23)
        }
        ctx.restore()
    }
}
