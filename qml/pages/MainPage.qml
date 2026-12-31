import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    id: page
    objectName: "mainPage"
    allowedOrientations: Orientation.All
    readonly property bool wide: width > height
    readonly property real unit: Math.min(wide ? width / 780 : width / 400,
                                          wide ? height / 390 : height / 700)

    function clockText(ms) {
        var seconds = Math.floor(Math.max(0, ms) / 1000)
        return Math.floor(seconds / 60) + ":" + ("0" + seconds % 60).slice(-2)
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: "#374148" }
            GradientStop { position: 0.48; color: "#151e24" }
            GradientStop { position: 1; color: "#263138" }
        }
    }

    Item {
        anchors.centerIn: parent
        width: (page.wide ? 780 : 400) * page.unit
        height: (page.wide ? 390 : 700) * page.unit

        Item {
            id: panel
            width: 400 * page.unit
            height: 345 * page.unit
            y: page.wide ? (parent.height - height) / 2 : 0

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 15 * page.unit
                text: "FROSTLINE"
                font.letterSpacing: 4 * page.unit
                font.pixelSize: 15 * page.unit
                font.bold: true
                color: "#e7bd89"
            }

            IconButton {
                objectName: "aboutButton"
                anchors.right: parent.right
                anchors.rightMargin: 12 * page.unit
                width: 48 * page.unit
                height: width
                icon.source: "image://theme/icon-m-about"
                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }

            Rectangle {
                id: bezel
                x: 19 * page.unit
                y: 49 * page.unit
                width: parent.width - 2 * x
                height: 225 * page.unit
                radius: 16 * page.unit
                gradient: Gradient {
                    GradientStop { position: 0; color: "#f6d4a0" }
                    GradientStop { position: 0.4; color: "#985831" }
                    GradientStop { position: 1; color: "#cf955b" }
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4 * page.unit
                    radius: 12 * page.unit
                    border.color: "#05090b"
                    border.width: 5 * page.unit
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#193741" }
                        GradientStop { position: 1; color: "#08151c" }
                    }

                    Item {
                        id: sleeve
                        x: 19 * page.unit
                        y: 20 * page.unit
                        width: 119 * page.unit
                        height: width
                        Rectangle {
                            anchors.fill: parent
                            color: "#283f49"
                            border.color: "#47616b"
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width * 0.83
                                height: width
                                radius: width / 2
                                color: "#10171a"
                                Repeater {
                                    model: 6
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: parent.width * (0.9 - index * 0.09)
                                        height: width
                                        radius: width / 2
                                        color: "transparent"
                                        border.color: "#34454a"
                                    }
                                }
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width * 0.36
                                    height: width
                                    radius: width / 2
                                    color: "#ce8f52"
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 7 * page.unit
                                        height: width
                                        radius: width / 2
                                        color: "#111a21"
                                    }
                                }
                            }
                        }
                        Image {
                            anchors.fill: parent
                            source: playerController.cover
                            fillMode: Image.PreserveAspectCrop
                            smooth: true
                            clip: true
                        }
                    }

                    Column {
                        anchors.left: sleeve.right
                        anchors.leftMargin: 15 * page.unit
                        anchors.right: parent.right
                        anchors.rightMargin: 16 * page.unit
                        anchors.verticalCenter: sleeve.verticalCenter
                        spacing: 8 * page.unit
                        Text {
                            width: parent.width
                            text: playerController.trackCount ? playerController.trackName : qsTr("No tracks")
                            textFormat: Text.PlainText
                            color: "#effcff"
                            font.bold: true
                            font.pixelSize: 21 * page.unit
                            maximumLineCount: 2
                            wrapMode: Text.Wrap
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: !playerController.trackCount ? qsTr("Add audio files to Music and reopen Frostline.")
                                  : playerController.artist || qsTr("Unknown artist")
                            textFormat: Text.PlainText
                            font.pixelSize: 16 * page.unit
                            color: "#97c9d4"
                            maximumLineCount: playerController.trackCount ? 2 : 4
                            wrapMode: Text.Wrap
                            elide: Text.ElideRight
                        }
                    }

                    Rectangle {
                        id: progress
                        x: sleeve.x
                        width: parent.width - 2 * x
                        height: 7 * page.unit
                        radius: height / 2
                        y: 159 * page.unit
                        color: "#304851"
                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            color: "#89e3ef"
                            width: playerController.duration > 0
                                   ? parent.width * Math.max(0, Math.min(1, playerController.position / playerController.duration)) : 0
                        }
                    }
                    Text {
                        anchors.left: progress.left
                        y: 175 * page.unit
                        color: "#bfe7eb"
                        font.pixelSize: 15 * page.unit
                        text: page.clockText(playerController.position)
                    }
                    Text {
                        anchors.right: progress.right
                        y: 175 * page.unit
                        color: "#bfe7eb"
                        font.pixelSize: 15 * page.unit
                        text: playerController.duration > 0 ? page.clockText(playerController.duration) : "--:--"
                    }
                }
            }

            Rectangle {
                anchors.left: bezel.left
                y: 289 * page.unit
                width: 190 * page.unit
                height: 44 * page.unit
                radius: height / 2
                color: shuffleButton.pressed ? "#384249" : "#10191e"
                border.color: playerController.shuffle ? "#9fdfed" : "#85674c"
                opacity: enabled ? 1 : 0.55
                enabled: playerController.trackCount > 1
                Text {
                    anchors.centerIn: parent
                    text: playerController.shuffle ? qsTr("Shuffle: on") : qsTr("Shuffle: off")
                    font.pixelSize: 15 * page.unit
                    color: playerController.shuffle ? "#9fdfed" : "#e7bd89"
                }
                MouseArea {
                    id: shuffleButton
                    anchors.fill: parent
                    onClicked: playerController.shuffle = !playerController.shuffle
                }
            }
            Text {
                anchors.right: bezel.right
                y: 301 * page.unit
                text: qsTr("Volume: %1%").arg(playerController.volume)
                color: "#e7bd89"
                font.pixelSize: 15 * page.unit
            }
        }

        ControlWheel {
            width: 324 * page.unit
            x: (page.wide ? 428 : 38) * page.unit
            y: (page.wide ? 33 : 353) * page.unit
        }
    }
}
