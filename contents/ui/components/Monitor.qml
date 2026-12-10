import QtQuick
import "../lib" as Lib

Item {
    Lib.Card {
        width: parent.width
        height: parent.height
        Column {
            anchors.fill: parent
            anchors.topMargin: 6
            anchors.bottomMargin: 6
            MN_ram {
                id: ram
                width: parent.width
                height: parent.height/3
            }
            MN_cpu {
                id: cpu
                width: parent.width
                height: parent.height/3
            }
            MN_network {
                id: network
                width: parent.width
                height: parent.height/3
            }
        }

    }
}
