import QtQuick 2.0
import Sailfish.Silica 1.0

ApplicationWindow {
    objectName: "applicationWindow"
    initialPage: Qt.resolvedUrl("pages/MainPage.qml")

    cover: Component {
        Cover {
            CoverActionList {
                enabled: playerController.trackCount > 0

                CoverAction {
                    iconSource: Qt.resolvedUrl("assets/cover/previous.png")
                    onTriggered: playerController.previousTrack()
                }

                CoverAction {
                    iconSource: playerController.playing ? Qt.resolvedUrl("assets/cover/pause.png")
                                                         : Qt.resolvedUrl("assets/cover/play.png")
                    onTriggered: playerController.togglePlayback()
                }

                CoverAction {
                    iconSource: Qt.resolvedUrl("assets/cover/next.png")
                    onTriggered: playerController.nextTrack()
                }
            }
        }
    }

    allowedOrientations: defaultAllowedOrientations
}
