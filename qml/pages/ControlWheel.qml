import QtQuick 2.0

Item {
    id: wheel
    height: width
    property int pressedZone: -1
    readonly property bool playing: playerController.playing
    readonly property int count: playerController.trackCount
    readonly property int volume: playerController.volume
    readonly property real unit: width / 400

    Repeater {
        model: ["wheel-outer", "wheel-inner"]
        MetalImage {
            anchors.fill: parent
            asset: modelData
        }
    }

    // Artwork coordinates use a 400 x 400 design grid, in hit-zone order.
    Repeater {
        model: [
            { part: "sector-top", left: 86, top: 36, w: 228, h: 110 },
            { part: "sector-right", left: 254, top: 86, w: 110, h: 228 },
            { part: "sector-bottom", left: 86, top: 254, w: 228, h: 110 },
            { part: "sector-left", left: 36, top: 86, w: 110, h: 228 },
            { part: "button-center", left: 118, top: 118, w: 164, h: 164 }
        ]
        Item {
            x: modelData.left * wheel.unit
            y: modelData.top * wheel.unit
            width: modelData.w * wheel.unit
            height: modelData.h * wheel.unit
            readonly property bool down: wheel.pressedZone === index

            MetalImage {
                anchors.fill: parent
                asset: modelData.part + "-normal"
                visible: !parent.down
            }
            MetalImage {
                anchors.fill: parent
                asset: modelData.part + "-pressed"
                visible: parent.down
            }
        }
    }

    Repeater {
        model: ["+", "next", "-", "previous", wheel.playing ? "pause" : "play"]
        Item {
            width: (index === 4 ? 60 : 40) * wheel.unit
            height: width
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: [0, 120, 0, -120, 0][index] * wheel.unit
            anchors.verticalCenterOffset: [-120, 0, 120, 0, 0][index] * wheel.unit
            opacity: wheel.available(index) ? 1 : 0.42
            scale: wheel.pressedZone === index ? 0.9 : 1

            Image {
                anchors.fill: parent
                source: index === 0 || index === 2 ? "" : "../assets/cover/" + modelData + ".png"
                fillMode: Image.PreserveAspectFit
            }
            Rectangle {
                visible: index === 0 || index === 2
                anchors.centerIn: parent
                width: 32 * wheel.unit
                height: 5 * wheel.unit
                color: "#ffd28b"
                Rectangle {
                    visible: index === 0
                    anchors.centerIn: parent
                    width: parent.height
                    height: parent.width
                    color: parent.color
                }
            }
        }
    }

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
}
