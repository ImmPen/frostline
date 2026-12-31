import QtQuick 2.0
import Sailfish.Silica 1.0

Page {
    objectName: "mainPage"
    allowedOrientations: Orientation.All

    PageHeader {
        id: pageHeader
        objectName: "pageHeader"
        title: qsTr("Frostline")
        extraContent.children: [
            IconButton {
                objectName: "aboutButton"
                icon.source: "image://theme/icon-m-about"
                anchors.verticalCenter: parent.verticalCenter

                onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
            }
        ]
    }

    Column {
        anchors.top: pageHeader.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 2 * Theme.paddingLarge
        spacing: Theme.paddingMedium

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: playerController.trackCount > 0
                  ? playerController.trackName
                  : qsTr("Add audio files to Music and reopen Frostline.")
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            visible: playerController.trackCount > 0
            text: qsTr("Position: %1 ms").arg(playerController.position)
        }

        Row {
            id: transport
            width: parent.width
            spacing: Theme.paddingSmall

            Button {
                width: (transport.width - 2 * transport.spacing) / 3
                text: qsTr("Previous")
                enabled: playerController.trackCount > 0
                onClicked: playerController.previousTrack()
            }

            Button {
                width: (transport.width - 2 * transport.spacing) / 3
                text: playerController.playing ? qsTr("Pause") : qsTr("Play")
                enabled: playerController.trackCount > 0
                onClicked: playerController.togglePlayback()
            }

            Button {
                width: (transport.width - 2 * transport.spacing) / 3
                text: qsTr("Next")
                enabled: playerController.trackCount > 1
                onClicked: playerController.nextTrack()
            }
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Volume: %1%").arg(playerController.volume)
        }

        Row {
            id: volumeControls
            width: parent.width
            spacing: Theme.paddingSmall

            Button {
                width: (volumeControls.width - volumeControls.spacing) / 2
                text: qsTr("Volume −")
                enabled: playerController.volume > 0
                onClicked: playerController.volume -= 10
            }

            Button {
                width: (volumeControls.width - volumeControls.spacing) / 2
                text: qsTr("Volume +")
                enabled: playerController.volume < 100
                onClicked: playerController.volume += 10
            }
        }

        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            enabled: playerController.trackCount > 1
            text: playerController.shuffle ? qsTr("Shuffle: on") : qsTr("Shuffle: off")
            onClicked: playerController.shuffle = !playerController.shuffle
        }
    }
}
