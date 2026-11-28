import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: panelWindow

    WlrLayershell.keyboardFocus: pill.launcherOpen
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

    anchors.top: true
    margins.top: 8
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 22

    implicitWidth: 560
    implicitHeight: 380
    color: "transparent"

    mask: Region {
        item: pill
    }

    IpcHandler {
        target: "island"

        function openLauncher(): void {
            pill.launcherOpen = true

            Qt.callLater(() => {
                searchField.forceActiveFocus(Qt.PopupFocusReason)
            })
        }

        function closeLauncher(): void {
            pill.launcherOpen = false
            searchField.text = ""
        }
    }

    HyprlandFocusGrab {
        id: focusGrab

        windows: [panelWindow]
        active: pill.launcherOpen
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        id: pill

        property bool launcherOpen: false
        property bool expanded: hover.hovered || launcherOpen

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top

        width: expanded ? 520 : 90
        height: expanded ? 350 : 30

        radius: expanded ? 28 : height / 2
        color: "black"
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        Behavior on radius {
            NumberAnimation {
                duration: 250
                easing.type: Easing.OutCubic
            }
        }

        HoverHandler {
            id: hover
        }

        Text {
            id: timeText

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: pill.expanded ? 18 : 6

            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: "white"
            font.bold: true
            font.pixelSize: pill.expanded ? 36 : 14

            Behavior on anchors.topMargin {
                NumberAnimation {
                    duration: 250
                }
            }

            Behavior on font.pixelSize {
                NumberAnimation {
                    duration: 250
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: timeText.bottom
            anchors.topMargin: 5

            text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
            color: "#aaaaaa"
            font.pixelSize: 15

            opacity: pill.expanded ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }
        }

        TextField {
            id: searchField

            anchors.top: parent.top
            anchors.topMargin: 88
            anchors.horizontalCenter: parent.horizontalCenter

            width: 460
            height: 38

            placeholderText: "Search applications..."
            color: "white"
            font.pixelSize: 15
            selectByMouse: true

            background: Rectangle {
                color: "#202020"
                radius: 12
                border.color: "#383838"
            }

            opacity: pill.expanded ? 1 : 0
            enabled: pill.expanded

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }

            onTextChanged: {
                appList.currentIndex = 0
            }

            onAccepted: {
                if (appList.count > 0) {
                    appList.currentItem.modelData.execute()
                    text = ""
                    pill.launcherOpen = false
                }
            }

            Keys.onDownPressed: {
                if (appList.count > 0) {
                    appList.currentIndex =
                        Math.min(appList.currentIndex + 1, appList.count - 1)
                }
            }

            Keys.onUpPressed: {
                if (appList.count > 0) {
                    appList.currentIndex =
                        Math.max(appList.currentIndex - 1, 0)
                }
            }

            Keys.onEscapePressed: {
                pill.launcherOpen = false
                searchField.text = ""
                searchField.focus = false
            }
        }

        ListView {
            id: appList

            anchors.top: searchField.bottom
            anchors.topMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter

            width: 460
            height: 205

            clip: true
            spacing: 4

            model: ScriptModel {
                values: {
                    const query = searchField.text.trim().toLowerCase()

                    return DesktopEntries.applications.values.filter(app => {
                        return query.length === 0 ||
                            app.name.toLowerCase().includes(query) ||
                            app.genericName.toLowerCase().includes(query) ||
                            app.keywords.join(" ").toLowerCase().includes(query)
                    }).slice(0, 8)
                }
            }

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: appList.width
                height: 36

                radius: 9

                color: appList.currentIndex === index
                    ? "#353535"
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter

                    text: modelData.name
                    color: "white"
                    font.pixelSize: 14
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true

                    onEntered: {
                        appList.currentIndex = index
                    }

                    onClicked: {
                        modelData.execute()
                        searchField.text = ""
                        pill.launcherOpen = false
                    }
                }
            }

            opacity: pill.expanded ? 1 : 0
            visible: pill.expanded
        }
    }
}