import QtQuick
import "../lib" as Lib
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import org.kde.kirigami as Kirigami
import org.kde.ksvg 1.0 as KSvg

Item {

   Lib.Card {
    width: parent.width
    height: parent.height
    //globalBool: true
    SourceMultimedia {
        id: multimedia
    }
    Item {
        id: maskSvg2
        width: parent.width
        height: parent.height
        visible: false
        Grid {
            width: parent.width
            height: parent.height
            columns: 3
            property var marg: topleft2.implicitWidth

            KSvg.SvgItem {
                id: topleft2
                imagePath: "dialogs/background"
                elementId: "topleft"
            }
            KSvg.SvgItem {
                id: top2
                imagePath: "dialogs/background"
                elementId: "top"
                width: parent.width - topleft2.implicitWidth *2
            }
            KSvg.SvgItem {
                id: topright
                imagePath: "dialogs/background"
                elementId: "topright"
            }

            KSvg.SvgItem {
                id: left2
                imagePath: "dialogs/background"
                elementId: "left"
                height: parent.height - topleft2.implicitHeight*2
            }
            KSvg.SvgItem {
                imagePath: "dialogs/background"
                elementId: "center"
                height: parent.height - topleft2.implicitHeight*2
                width: top2.width
            }
            KSvg.SvgItem {
                id: right
                imagePath: "dialogs/background"
                elementId: "right"
                height: left2.height
            }

            KSvg.SvgItem {
                id: bottomleft2
                imagePath: "dialogs/background"
                elementId: "bottomleft"
            }
            KSvg.SvgItem {
                id: bottom2
                imagePath: "dialogs/background"
                elementId: "bottom"
                width: top2.width
            }
            KSvg.SvgItem {
                id: bottomright
                imagePath: "dialogs/background"
                elementId: "bottomright"
            }
        }
    }
    Image {
        source: multimedia.cover
        width: parent.width
        height: parent.height
        opacity: 0.5
        fillMode: Image.PreserveAspectCrop
        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: maskSvg2
        }

    }


    Column {
        width:  parent.width - 20
        anchors.centerIn: parent
        spacing: 10

        Column {
            id: texts
            width: parent.width
            Kirigami.Heading {
                text: multimedia.trackName
                width: parent.width
                font.weight: Font.DemiBold
                level: 5
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
            }
            Kirigami.Heading {
                width: parent.width
                text: multimedia.artistName
                //font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                level: 5
            }
        }


        Row {
            id: control
            width: Kirigami.Units.iconSizes.small*3 + spacing*2
            spacing: 10
            anchors.horizontalCenter: parent.horizontalCenter
            Kirigami.Icon {
                width: Kirigami.Units.iconSizes.small
                height: width
                source: "media-skip-backward"
                MouseArea {
                    anchors.fill: parent
                    onClicked: multimedia.prevTrack()
                }
            }
            Kirigami.Icon {
                width: Kirigami.Units.iconSizes.small
                height: width
                source: multimedia.isPlaying ? "media-playback-pause" : "media-playback-start"
                MouseArea {
                    anchors.fill: parent
                    onClicked: multimedia.playPause()
                }
            }
            Kirigami.Icon {
                width: Kirigami.Units.iconSizes.small
                height: width
                source: "media-skip-forward"
                MouseArea {
                    anchors.fill: parent
                    onClicked: multimedia.nextTrack()
                }
            }
        }

        Item {
            id: progressBar
            width: parent.width - 8
            height: 22
            anchors.horizontalCenter: parent.horizontalCenter
            visible: multimedia.length > 0

            property bool isSeeking: false
            property bool holdingSeek: false
            property real seekRatio: 0
            readonly property real liveRatio: multimedia.length > 0
                ? Math.max(0, Math.min(1, multimedia.position / multimedia.length))
                : 0
            readonly property real displayRatio: (isSeeking || holdingSeek) ? seekRatio : liveRatio

            Timer {
                id: holdTimer
                interval: 350
                repeat: false
                onTriggered: progressBar.holdingSeek = false
            }

            Connections {
                target: multimedia
                function onPositionChanged() {
                    if (progressBar.holdingSeek) {
                        holdTimer.stop()
                        progressBar.holdingSeek = false
                    }
                }
            }

            Rectangle {
                id: track
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 4
                radius: 2
                color: Qt.rgba(1, 1, 1, 0.3)

                Rectangle {
                    width: progressBar.displayRatio * parent.width
                    height: parent.height
                    radius: 2
                    color: Qt.rgba(1, 1, 1, 0.92)
                }
            }

            Rectangle {
                id: handle
                width: seekArea.pressed || seekArea.containsMouse ? 12 : 8
                height: width
                radius: width / 2
                color: "#ffffff"
                visible: multimedia.canSeek
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(parent.width - width, progressBar.displayRatio * parent.width - width / 2))

                Behavior on width {
                    NumberAnimation { duration: 100 }
                }
            }

            MouseArea {
                id: seekArea
                anchors.fill: parent
                enabled: multimedia.canSeek && multimedia.length > 0
                hoverEnabled: true
                preventStealing: true
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

                function ratioFor(mx) {
                    return Math.max(0, Math.min(1, mx / width))
                }

                onPressed: (mouse) => {
                    holdTimer.stop()
                    progressBar.holdingSeek = false
                    progressBar.isSeeking = true
                    progressBar.seekRatio = ratioFor(mouse.x)
                }
                onPositionChanged: (mouse) => {
                    if (pressed) {
                        progressBar.seekRatio = ratioFor(mouse.x)
                    }
                }
                onReleased: (mouse) => {
                    const r = ratioFor(mouse.x)
                    progressBar.seekRatio = r
                    progressBar.holdingSeek = true
                    progressBar.isSeeking = false
                    multimedia.setPosition(Math.round(r * multimedia.length))
                    holdTimer.restart()
                }
                onCanceled: {
                    progressBar.isSeeking = false
                }
            }
        }
    }

   }
}
