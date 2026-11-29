import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets

// ==========================================
// MAIN PANEL WINDOW
// ==========================================

PanelWindow {
    id: panelWindow

    WlrLayershell.keyboardFocus: (pill.launcherOpen || pill.pickerOpen)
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

    // ==========================================
    // IPC HANDLER
    // ==========================================

    IpcHandler {
        target: "island"

        function openLauncher(): void {
            pill.pickerMode = ""
            pill.launcherOpen = true

            Qt.callLater(() => {
                searchField.forceActiveFocus(Qt.PopupFocusReason)
            })
        }

        function closeLauncher(): void {
            pill.launcherOpen = false
            searchField.text = ""
        }

        function openWallpapers(): void { pill.openPicker("wallpapers") }
        function openThemes(): void { pill.openPicker("themes") }
        function toggleWallpapers(): void { pill.togglePicker("wallpapers") }
        function toggleThemes(): void { pill.togglePicker("themes") }
        function closePicker(): void { pill.closePicker() }
    }

    // ==========================================
    // HYPRLAND FOCUS
    // ==========================================

    HyprlandFocusGrab {
        id: focusGrab
        windows: [panelWindow]
        active: pill.launcherOpen || pill.pickerOpen
    }

    // ==========================================
    // SYSTEM CLOCK
    // ==========================================

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // ==========================================
    // WALLPAPER FILE LOADER
    // ==========================================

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
                pill.wallpaperFiles = output.split("\n").filter(
                    path => path.length > 0
                )
            }
        }
    }

    // ==========================================
    // CURRENT WALLPAPER READER
    // ==========================================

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

    // ==========================================
    // WALLPAPER PREVIEW SYNC
    // ==========================================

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

    // ==========================================
    // WALLPAPER SELECTION PROCESS
    // ==========================================

    Process {
        id: wallpaperSetter

        command: ["/home/koaz/.local/bin/island-wallpaper-set", ""]
        running: false
    }

    // ==========================================
    // MAIN ISLAND PILL
    // ==========================================

    Rectangle {
        id: pill

        property bool launcherOpen: false

        // "" (closed), "wallpapers" or "themes"
        property string pickerMode: ""
        property bool pickerOpen: pickerMode !== ""

        property bool expanded: hover.hovered || launcherOpen || pickerOpen

        property var wallpaperFiles: []

        // wallpaper path -> list of palette colors (filled by the gallery)
        property var palettes: ({})

        property string currentWallpaper:
            "/home/koaz/Pictures/Wallpapers/bluejapan.jpg"

        function selectWallpaper(path) {
            wallpaperSetter.command = [
                "/home/koaz/.local/bin/island-wallpaper-set",
                path
            ]

            wallpaperSetter.running = true
        }

        function openPicker(mode) {
            launcherOpen = false
            searchField.text = ""
            pickerMode = mode

            const i = wallpaperFiles.indexOf(currentWallpaper)
            picker.currentIndex = i >= 0 ? i : 0

            Qt.callLater(() => {
                picker.forceActiveFocus()
            })
        }

        function closePicker() {
            pickerMode = ""
        }

        function togglePicker(mode) {
            if (pickerMode === mode) {
                closePicker()
            } else {
                openPicker(mode)
            }
        }

        function displayName(path) {
            const filename = path.substring(path.lastIndexOf("/") + 1)

            const names = {
                "bluejapan.jpg": "Blue Japan",
                "illiya-vjestica-W5FdAcHp7l8-unsplash.jpg": "Illyia",
                "japanrose.jpg": "Japan Rose",
                "joey-huang-QocSP_L-O4M-unsplash.jpg": "Joey Huang",
                "kevin-mueller-f3MIpowlx48-unsplash.jpg": "Kevin Mueller",
                "moutainjap.jpg": "Mountain Japan",
                "orangetree.jpg": "Orange Tree"
            }

            return names[filename] || filename
        }

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top

        width: expanded ? 520 : 90
        height: launcherOpen ? 350
            : pickerOpen ? 190
            : hover.hovered ? 280
            : 30

        radius: expanded ? 28 : height / 2
        color: "#111111"
        clip: true

        // ==========================================
        // ISLAND ANIMATIONS
        // ==========================================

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

        // ==========================================
        // HOVER DETECTION
        // ==========================================

        HoverHandler {
            id: hover
        }

        // ==========================================
        // COLLAPSED CLOCK
        // ==========================================

        Text {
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

        // ==========================================
        // DASHBOARD
        // ==========================================

        Column {
            id: dashboard

            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            visible: hover.hovered && !pill.launcherOpen && !pill.pickerOpen
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }

            // ==========================================
            // WALLPAPER PREVIEW AND WEEKLY CALENDAR
            // ==========================================

            Row {
                width: parent.width
                height: 122
                spacing: 14

                // ==========================================
                // CURRENT WALLPAPER PREVIEW
                // ==========================================

                Rectangle {
                    id: wallpaperPreview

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
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: 18
                        color: "transparent"
                        border.color: "#ffffff22"
                        border.width: 1
                    }
                }

                // ==========================================
                // WEEKLY CALENDAR
                // ==========================================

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
                                    const mondayOffset =
                                        (now.getDay() + 6) % 7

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

                                        text: Qt.formatDateTime(
                                            dayDate, "ddd"
                                        ).toUpperCase()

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

                                            color: isToday
                                                ? "#111111"
                                                : "#dddddd"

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

            // ==========================================
            // WALLPAPER GALLERY TITLE
            // ==========================================

            Text {
                text: "WALLPAPERS"
                color: "#888888"
                font.pixelSize: 9
                font.bold: true
                font.letterSpacing: 1.5
            }

            // ==========================================
            // WALLPAPER GALLERY
            // ==========================================

            ListView {
                id: wallpaperGallery

                width: parent.width
                height: 88

                orientation: ListView.Horizontal
                spacing: 5
                clip: true

                model: pill.wallpaperFiles

                // ==========================================
                // WALLPAPER CARD
                // ==========================================

                delegate: Item {
                    id: wallpaperDelegate

                    required property string modelData

                    property var paletteColors: []

                    width: 64
                    height: 88

                    // ==========================================
                    // WALLPAPER COLOR EXTRACTION
                    // ==========================================

                    Process {
                        id: paletteProcess

                        command: [
                            "/home/koaz/.local/bin/island-wallpaper-colors",
                            wallpaperDelegate.modelData
                        ]

                        running: true

                        stdout: StdioCollector {
                            id: paletteOutput
                        }

                        onExited: {
                            const output = paletteOutput.text.trim()

                            if (output.length > 0) {
                                wallpaperDelegate.paletteColors =
                                    output.split("\n").filter(
                                        color => /^#[0-9a-fA-F]{6}$/.test(color)
                                    )

                                // share the palette with the theme picker
                                const p = Object.assign({}, pill.palettes)
                                p[wallpaperDelegate.modelData] =
                                    wallpaperDelegate.paletteColors
                                pill.palettes = p
                            }
                        }
                    }

                    // ==========================================
                    // ROUNDED WALLPAPER THUMBNAIL
                    // ==========================================

                    Rectangle {
                        id: thumbnail

                        width: 64
                        height: 58

                        radius: 14
                        clip: true

                        color: "transparent"
                        border.width: 0

                        Image {
                            anchors.fill: parent

                            source: "file://" + modelData

                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            smooth: true
                            sourceSize.width: 160
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                pill.selectWallpaper(modelData)
                            }
                        }
                    }

                    // ==========================================
                    // WALLPAPER COLOR PALETTE SWATCHES
                    // ==========================================

                    Row {
                        anchors.top: thumbnail.bottom
                        anchors.topMargin: 5

                        width: 64
                        height: 8
                        spacing: 2

                        Repeater {
                            model: wallpaperDelegate.paletteColors

                            delegate: Rectangle {
                                required property string modelData

                                width: 10
                                height: 8

                                radius: 3
                                color: modelData
                            }
                        }
                    }

                    // ==========================================
                    // WALLPAPER NAME
                    // ==========================================

                    Text {
                        anchors.top: thumbnail.bottom
                        anchors.topMargin: 17

                        width: 64

                        text: pill.displayName(modelData)

                        color: "#dddddd"
                        font.pixelSize: 8
                        font.bold: true

                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // ==========================================
        // PICKER (Alt+W wallpapers / Alt+T themes)
        // ==========================================

        Item {
            id: pickerView

            anchors.fill: parent
            anchors.margins: 14

            opacity: pill.pickerOpen ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }

            Text {
                id: pickerTitle

                text: pill.pickerMode === "themes" ? "THEMES" : "WALLPAPERS"
                color: "#888888"
                font.pixelSize: 9
                font.bold: true
                font.letterSpacing: 1.5
            }

            Text {
                anchors.right: parent.right

                text: "\u2190 \u2192 browse    Enter apply    Esc close"
                color: "#666666"
                font.pixelSize: 9
            }

            ListView {
                id: picker

                anchors.top: pickerTitle.bottom
                anchors.topMargin: 12
                anchors.left: parent.left
                anchors.right: parent.right
                height: 130

                orientation: ListView.Horizontal
                spacing: 10
                clip: true

                model: pill.wallpaperFiles

                // keep the selected card centered
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: (width - 140) / 2
                preferredHighlightEnd: (width + 140) / 2
                highlightMoveDuration: 180

                focus: pill.pickerOpen

                function applyCurrent() {
                    if (count > 0 && currentIndex >= 0) {
                        pill.selectWallpaper(pill.wallpaperFiles[currentIndex])
                    }
                }

                Keys.onLeftPressed: decrementCurrentIndex()
                Keys.onRightPressed: incrementCurrentIndex()
                Keys.onReturnPressed: applyCurrent()
                Keys.onEnterPressed: applyCurrent()
                Keys.onEscapePressed: pill.closePicker()

                delegate: Item {
                    id: card

                    required property string modelData
                    required property int index

                    readonly property bool isCurrent: ListView.isCurrentItem
                    readonly property var swatches: pill.palettes[modelData] || []

                    width: 140
                    height: 130

                    Rectangle {
                        anchors.fill: parent

                        radius: 16
                        color: "#1b1b1b"
                        clip: true

                        border.width: card.isCurrent ? 2 : 1
                        border.color: card.isCurrent ? "#ffffff" : "#2c2c2c"

                        opacity: card.isCurrent ? 1 : 0.6

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 150
                            }
                        }

                        // wallpaper view: the image itself
                        Image {
                            visible: pill.pickerMode === "wallpapers"

                            anchors.fill: parent
                            anchors.margins: 2

                            source: "file://" + card.modelData

                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            sourceSize.width: 280
                        }

                        // theme view: the generated palette
                        Row {
                            visible: pill.pickerMode === "themes"

                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -12
                            spacing: 5

                            Repeater {
                                model: card.swatches

                                delegate: Rectangle {
                                    required property string modelData

                                    width: 14
                                    height: 14
                                    radius: 7
                                    color: modelData
                                }
                            }
                        }

                        // name strip
                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 24

                            color: pill.pickerMode === "wallpapers"
                                ? "#aa000000"
                                : "transparent"

                            Text {
                                anchors.centerIn: parent
                                width: parent.width - 12

                                text: pill.displayName(card.modelData)
                                color: "white"
                                font.pixelSize: 10
                                font.bold: true

                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            picker.currentIndex = card.index
                            pill.selectWallpaper(card.modelData)
                        }
                    }
                }
            }
        }

        // ==========================================
        // APPLICATION SEARCH
        // ==========================================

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

        // ==========================================
        // APPLICATION LIST
        // ==========================================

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

            // ==========================================
            // APPLICATION DELEGATE
            // ==========================================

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