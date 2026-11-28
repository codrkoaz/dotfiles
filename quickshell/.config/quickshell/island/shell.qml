import QtQuick
import Quickshell

PanelWindow {
    anchors.top: true
    margins.top: 8
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 22

    implicitWidth: 560
    implicitHeight: 220
    color: "transparent"
    mask: Region { item: pill }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        id: pill
        property bool expanded: hover.hovered

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: expanded ? 520 : 90
        height: expanded ? 180 : 30
        radius: expanded ? 28 : height / 2
        color: "black"
        clip: true

        Behavior on width  { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
        Behavior on radius { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        HoverHandler { id: hover }

        Text {
            id: timeText
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: pill.expanded ? 20 : 6
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: "white"
            font.bold: true
            font.pixelSize: pill.expanded ? 40 : 14

            Behavior on anchors.topMargin { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
            Behavior on font.pixelSize    { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: timeText.bottom
            anchors.topMargin: 6
            text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
            color: "#aaaaaa"
            font.pixelSize: 16
            opacity: pill.expanded ? 1 : 0

            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }
}
