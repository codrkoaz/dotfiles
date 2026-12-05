import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    property string name: ""
    property int iconSize: 22
    property color iconColor: "white"

    implicitWidth: iconSize
    implicitHeight: iconSize

    IconImage {
        anchors.fill: parent
        source: Qt.resolvedUrl("svg/" + root.name + ".svg")
        implicitSize: root.iconSize
        smooth: true
    }
}
