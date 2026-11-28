
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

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

    // LOAD ALL WALLPAPER FILES

    Process {
        id: wallpaperListProcess

        command: ["/home/koaz/.local/bin/island-wallpaper-list"]
        running: true

        stdout: StdioCollector {
            id: wallpaperListOutput
        }

        onExited: {
            const output = wallpaperListOutput.text.trim()

            if (output.length > 0) {
                pill.wallpaperFiles = output.split("\n").filter(path => path.length > 0)
            }
        }
    }

    // READ THE CURRENT WALLPAPER

    Process {
        id: wallpaperReader

        command: ["cat", "/tmp/island-wallpaper"]
        running: false

        stdout: StdioCollector {
            id: wallpaperReaderOutput
        }

        onExited: {
            const path = wallpaperReaderOutput.text.trim()

            if (path.length > 0) {
                pill.currentWallpaper = path
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true

        onTriggered: {
            if (!wallpaperReader.running) {
                wallpaperReader.running = true
            }
        }
    }

    // APPLY SELECTED WALLPAPER

    Process {
        id: wallpaperSetter

        command: ["/home/koaz/.local/bin/island-wallpaper-set", ""]
        running: false
    }

    Rectangle {
        id: pill

        property bool launcherOpen: false
        property bool expanded: hover.hovered || launcherOpen

        property var wallpaperFiles: []
        property string currentWallpaper:
            "/home/koaz/Pictures/Wallpapers/bluejapan.jpg"

        function selectWallpaper(path) {
            wallpaperSetter.command = [
                "/home/koaz/.local/bin/island-wallpaper-set",
                path
            ]

            currentWallpaper = path
            wallpaperSetter.running = true
        }

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top

        width: expanded ? 520 : 90
        height: launcherOpen ? 350 : hover.hovered ? 270 : 30

        radius: expanded ? 28 : height / 2
        color: "#111111"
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

        // SMALL CLOCK

        Text {
            id: timeText

            anchors.centerIn: parent

            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: "white"
            font.bold: true
            font.pixelSize: 14

            opacity: pill.expanded ? 0 : 1

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }
        }

        // WALLPAPER AND CALENDAR DASHBOARD

        Column {
            id: dashboard

            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            visible: hover.hovered && !pill.launcherOpen
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }

            // TOP ROW: WALLPAPER PREVIEW AND CALENDAR

            Row {
                width: parent.width
                height: 122
                spacing: 14

                // CURRENT WALLPAPER PREVIEW

                Rectangle {
                    id: wallpaperCard

                    width: 210
                    height: 122

                    radius: 18
                    color: "#222222"
                    clip: true

                    Image {
                        anchors.fill: parent

                        source: "file://" + pill.currentWallpaper

                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: false

                        onStatusChanged: {
                            if (status === Image.Error) {
                                console.log("Wallpaper preview failed to load")
                            }
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: 18
                        color: "transparent"
                        border.color: "#ffffff22"
                        border.width: 1
                    }
                }

                // WEEKLY CALENDAR

                Item {
                    id: calendarArea

                    width: 268
                    height: 122

                    Row {
                        anchors.fill: parent
                        spacing: 3

                        Repeater {
                            model: 7

                            delegate: Item {
                                required property int index

                                width: 35
                                height: 122

                                property var dayDate: {
                                    const now = clock.date
                                    const mondayOffset = (now.getDay() + 6) % 7

                                    return new Date(
                                        now.getFullYear(),
                                        now.getMonth(),
                                        now.getDate() - mondayOffset + index
                                    )
                                }

                                property bool isToday:
                                    dayDate.getDate() === clock.date.getDate()
                                    && dayDate.getMonth() === clock.date.getMonth()
                                    && dayDate.getFullYear() === clock.date.getFullYear()

                                property bool isPast:
                                    dayDate.getTime() <
                                    new Date(
                                        clock.date.getFullYear(),
                                        clock.date.getMonth(),
                                        clock.date.getDate()
                                    ).getTime()

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 13

                                    opacity: isToday ? 1 : isPast ? 0.25 : 0.55

                                    Behavior on opacity {
                                        NumberAnimation {
                                            duration: 250
                                        }
                                    }

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter

                                        text: Qt.formatDateTime(dayDate, "ddd").toUpperCase()

                                        color: isToday ? "white" : "#aaaaaa"
                                        font.pixelSize: 9
                                        font.bold: isToday
                                    }

                                    Rectangle {
                                        width: 30
                                        height: 30

                                        anchors.horizontalCenter: parent.horizontalCenter

                                        radius: 15
                                        color: isToday ? "white" : "transparent"

                                        Text {
                                            anchors.centerIn: parent

                                            text: Qt.formatDateTime(dayDate, "d")
                                            color: isToday ? "#111111" : "#dddddd"

                                            font.pixelSize: 12
                                            font.bold: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // WALLPAPER GALLERY LABEL

            Text {
                text: "WALLPAPERS"
                color: "#888888"
                font.pixelSize: 9
                font.bold: true
                font.letterSpacing: 1.5
            }

            // CLICKABLE WALLPAPER THUMBNAILS

            ListView {
                id: wallpaperGallery

                width: parent.width
                height: 80

                orientation: ListView.Horizontal
                spacing: 6
                clip: true

                model: pill.wallpaperFiles

                delegate: Item {
                    required property string modelData

                    width: 64
                    height: 78

                    Rectangle {
                        id: thumbnail

                        width: 64
                        height: 58

                        radius: 9
                        clip: true
                        color: "#252525"

                        border.width: pill.currentWallpaper === modelData ? 2 : 1
                        border.color: pill.currentWallpaper === modelData
                            ? "white"
                            : "#444444"

                        Image {
                            anchors.fill: parent

                            source: "file://" + modelData

                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                pill.selectWallpaper(modelData)
                            }
                        }
                    }

                    Text {
                        anchors.top: thumbnail.bottom
                        anchors.topMargin: 4
                        width: 64

                        text: modelData.substring(
                            modelData.lastIndexOf("/") + 1
                        ).replace(/\.[^.]+$/, "")

                        color: "#aaaaaa"
                        font.pixelSize: 8
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // APPLICATION SEARCH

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

            opacity: pill.launcherOpen ? 1 : 0
            visible: opacity > 0
            enabled: pill.launcherOpen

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

        // APPLICATION LIST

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
                height: 40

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

                IconImage {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter

                    implicitSize: 24
                    source: Quickshell.iconPath(modelData.icon, true)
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

            opacity: pill.launcherOpen ? 1 : 0
            visible: pill.launcherOpen
        }
    }
}
