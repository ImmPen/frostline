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
                    iconSource: "image://theme/icon-cover-previous-song"
                    onTriggered: playerController.previousTrack()
                }

                CoverAction {
                    iconSource: playerController.playing ? "image://theme/icon-cover-pause"
                                                         : "image://theme/icon-cover-play"
                    onTriggered: playerController.togglePlayback()
                }

                CoverAction {
                    iconSource: "image://theme/icon-cover-next-song"
                    onTriggered: playerController.nextTrack()
                }
            }
        }
    }

    allowedOrientations: defaultAllowedOrientations
}
