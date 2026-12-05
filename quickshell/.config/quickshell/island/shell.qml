
import QtQuick
import QtQuick.Controls
import Quickshell
import "settings"
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import "icons"

// ==========================================
// MAIN PANEL WINDOW
// ==========================================

ShellRoot {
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

        function openWallpapers(): void {
            pill.openPicker("wallpapers")
        }

        function openThemes(): void {
            pill.openPicker("themes")
        }

        function toggleWallpapers(): void {
            pill.togglePicker("wallpapers")
        }

        function toggleThemes(): void {
            pill.togglePicker("themes")
        }

        function closePicker(): void {
            pill.closePicker()
        }
        function toggleSettings(): void {
    settingsWindow.visible = !settingsWindow.visible
      }
    }

    // ==========================================
    // HYPRLAND FOCUS
    // ==========================================



    // ==========================================
    // OUTSIDE CLICK DISMISSAL
    // ==========================================

    Timer {
        id: grabDelay

        interval: 60
        repeat: false
        running: pill.launcherOpen || pill.pickerOpen
    }

    HyprlandFocusGrab {
        id: focusGrab

        windows: [panelWindow]

        active: (pill.launcherOpen || pill.pickerOpen)
                && !grabDelay.running

        onCleared: {
            pill.closePicker()
            pill.launcherOpen = false
            searchField.text = ""
            themeSearchField.text = ""
        }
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

command: [Quickshell.shellDir + "/../../../../scripts/island-wallpaper-list"]
        running: true

        stdout: StdioCollector {
            id: wallpaperListOutput
        }

        onExited: {
            const output = wallpaperListOutput.text.trim()

            pill.wallpaperFiles = output.length > 0
                ? output.split(/\r?\n/).filter(path => path.length > 0)
                : []

            pill.paletteIndex = 0
            pill.palettes = ({})

            pill.loadNextPalette()

            if (!wallpaperReader.running)
                wallpaperReader.running = true
        }}
    // ==========================================
    // WALLPAPER PALETTE LOADER
    // ==========================================

    Process {
        id: paletteReader
command: [Quickshell.shellDir + "/../../../../scripts/island-wallpaper-colors", ""]
        running: false

        stdout: StdioCollector {
            id: paletteOutput
        }

        onExited: {
            const path = pill.wallpaperFiles[pill.paletteIndex]
            const colors = paletteOutput.text.trim().split("\n").filter(
                color => color.length > 0
            )

            if (path && colors.length > 0) {
                const updated = Object.assign({}, pill.palettes)
                updated[path] = colors
                pill.palettes = updated
            }

            pill.paletteIndex++
            pill.loadNextPalette()
        }
    }

    // ==========================================
    // CURRENT WALLPAPER READER
    // ==========================================

    Process {
        id: wallpaperReader

        command: ["cat", Quickshell.shellDir + "/current-wallpaper"]
        running: false

        stdout: StdioCollector {
            id: wallpaperReaderOutput
        }

        onExited: {
            const savedPath = wallpaperReaderOutput.text.trim()

            if (savedPath.length > 0) {
                const filename = savedPath.split("/").pop()

                const matchingWallpaper = pill.wallpaperFiles.find(
                    path => path === savedPath ||
                        path.endsWith("/" + filename)
                )

                if (matchingWallpaper)
                    pill.currentWallpaper = matchingWallpaper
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

        command: [Quickshell.shellDir + "/../../../../scripts/island-wallpaper-set", ""]
        running: false
    }

    // ==========================================
    // MAIN ISLAND PILL
    // ==========================================

    Rectangle {
        id: pill
        // --------------------------------------
        // ISLAND STATE
        // --------------------------------------

        property bool launcherOpen: false

        property string pickerMode: ""
        property bool pickerOpen: pickerMode !== ""

        property bool expanded: hover.hovered || launcherOpen || pickerOpen || osdVisible

        property var wallpaperFiles: []
        property var palettes: ({})
        // ACTIVE THEME BACKGROUND

readonly property color activeThemeColor: {
    const colors = palettes[currentWallpaper] || []

    if (colors.length === 0)
        return Qt.rgba(17 / 255, 17 / 255, 17 / 255, 0.78)

    let darkestColor = "#111111"
    let lowestBrightness = Infinity

    for (let i = 0; i < colors.length; i++) {
        const hex = colors[i].replace("#", "")

        if (hex.length !== 6)
            continue

        const r = parseInt(hex.substring(0, 2), 16)
        const g = parseInt(hex.substring(2, 4), 16)
        const b = parseInt(hex.substring(4, 6), 16)

        const brightness = (0.2126 * r) + (0.7152 * g) + (0.0722 * b)

        if (brightness < lowestBrightness) {
            lowestBrightness = brightness
            darkestColor = hex
        }
    }

    return Qt.rgba(
        parseInt(darkestColor.substring(0, 2), 16) / 255,
        parseInt(darkestColor.substring(2, 4), 16) / 255,
        parseInt(darkestColor.substring(4, 6), 16) / 255,
        .59
    )
}
        property int paletteIndex: 0

        property string currentWallpaper: ""

        // --------------------------------------
        // SYSTEM STATUS STATE
        // --------------------------------------

        property bool wifiConnected: false
        property string wifiName: "Disconnected"

        property bool bluetoothPowered: false

        property int batteryPercent: 0
        property string batteryState: "Unknown"
// ======================================
// OPTIONAL SYSTEM SLIDER
// ======================================

property string systemSliderMode: "none"
// Options: "none", "volume", "brightness"

property real volumeLevel: 50
property real brightnessLevel: 44

        // ======================================
        // INTEGRATED VOLUME / BRIGHTNESS OSD
        // ======================================

        property bool osdVisible: false
        property string osdMode: ""

        property int volumePercent: 0
        property bool volumeMuted: false
        property bool hasVolumeReading: false

        property int brightnessPercent: 0
        property bool hasBrightnessReading: false

        function showSystemOsd(mode) {
            if (launcherOpen || pickerOpen)
                return

            osdMode = mode
            osdVisible = true
            osdHideTimer.restart()
        }


        // ======================================
        // WIFI STATUS READER
        // ======================================

        Process {
            id: wifiReader

            command: [
                "nmcli",
                "-t",
                "-f",
                "ACTIVE,SSID",
                "device",
                "wifi"
            ]

            stdout: StdioCollector {
                id: wifiOutput
            }

            onExited: {
                const active = wifiOutput.text
                    .trim()
                    .split("\n")
                    .find(line => line.startsWith("yes:"))

                pill.wifiConnected = !!active

                pill.wifiName = active
                    ? active.substring(4) || "Connected"
                    : "Disconnected"
            }
        }

        // ======================================
        // BLUETOOTH STATUS READER
        // ======================================

        Process {
            id: bluetoothReader

            command: ["bluetoothctl", "show"]

            stdout: StdioCollector {
                id: bluetoothOutput
            }

            onExited: {
                pill.bluetoothPowered =
                    /Powered:\s*yes/i.test(bluetoothOutput.text)
            }
        }

        // ======================================
        // BATTERY PERCENTAGE READER
        // ======================================

        Process {
            id: batteryReader

            command: [
                "cat",
                "/sys/class/power_supply/BAT1/capacity"
            ]

            stdout: StdioCollector {
                id: batteryOutput
            }

            onExited: {
                const value = parseInt(batteryOutput.text.trim())

                if (!isNaN(value)) {
                    pill.batteryPercent = value
                }
            }
        }

        // ======================================
        // BATTERY STATUS READER
        // ======================================

        Process {
            id: batteryStateReader

            command: [
                "cat",
                "/sys/class/power_supply/BAT1/status"
            ]

            stdout: StdioCollector {
                id: batteryStateOutput
            }

            onExited: {
                pill.batteryState = batteryStateOutput.text.trim()
            }
        }

        // ======================================
        // WIFI TOGGLE
        // ======================================

        Process {
            id: wifiToggle
            running: false

            onExited: {
                wifiReader.running = true
            }
        }

        // ======================================
        // BLUETOOTH TOGGLE
        // ======================================

        Process {
            id: bluetoothToggle
            running: false

            onExited: {
                bluetoothReader.running = true
            }
        }

// ======================================
// VOLUME LEVEL READER
// ======================================

Process {
    id: volumeLevelReader

    command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]

    stdout: StdioCollector {
        onStreamFinished: {
            const output = text.trim()
            const match = output.match(/Volume:\s*([\d.]+)/)

            if (!match)
                return

            const newVolume = Math.max(
                0,
                Math.min(100, Math.round(Number(match[1]) * 100))
            )

            const newMuted = output.includes("[MUTED]")

            pill.volumeLevel = newVolume

            if (pill.hasVolumeReading &&
                (newVolume !== pill.volumePercent ||
                 newMuted !== pill.volumeMuted)) {
                pill.showSystemOsd("volume")
            }

            pill.volumePercent = newVolume
            pill.volumeMuted = newMuted
            pill.hasVolumeReading = true
        }
    }
}

// ======================================
// BRIGHTNESS LEVEL READER
// ======================================

Process {
    id: brightnessLevelReader

    command: ["brightnessctl", "-m"]

    stdout: StdioCollector {
        onStreamFinished: {
            const fields = text.trim().split(",")

            if (fields.length < 5)
                return

            const percent = Number(fields[3].replace("%", ""))

            if (isNaN(percent))
                return

            const newBrightness = Math.max(
                0,
                Math.min(100, Math.round(percent))
            )

            pill.brightnessLevel = newBrightness

            if (pill.hasBrightnessReading &&
                newBrightness !== pill.brightnessPercent) {
                pill.showSystemOsd("brightness")
            }

            pill.brightnessPercent = newBrightness
            pill.hasBrightnessReading = true
        }
    }
}

        // ======================================
        // OSD POLLING AND AUTO HIDE
        // ======================================

        Timer {
            interval: 400
            running: true
            repeat: true

            onTriggered: {
                if (!volumeLevelReader.running)
                    volumeLevelReader.running = true
            }
        }

        Timer {
            interval: 55
            running: true
            repeat: true

            onTriggered: {
                if (!brightnessLevelReader.running)
                    brightnessLevelReader.running = true
            }
        }

        Timer {
            id: osdHideTimer
            interval: 1600
            repeat: false

            onTriggered: {
                pill.osdVisible = false
                pill.osdMode = ""
            }
        }


// ======================================
// VOLUME SETTER
// ======================================

Process {
    id: volumeSetter
    running: false
}

// ======================================
// BRIGHTNESS SETTER
// ======================================

Process {
    id: brightnessSetter
    running: false
}
// ======================================
// SYSTEM SLIDER LEVEL REFRESH
// ======================================

Timer {
    interval: 1000
    running: true
    repeat: true

    onTriggered: {
        if (!volumeLevelReader.running)
            volumeLevelReader.running = true

        if (!brightnessLevelReader.running)
            brightnessLevelReader.running = true
    }
}

        // ======================================
        // SYSTEM STATUS REFRESH
        // ======================================

        Timer {
            interval: 5000
            running: true
            repeat: true

            onTriggered: {
                if (!wifiReader.running)
                    wifiReader.running = true

                if (!bluetoothReader.running)
                    bluetoothReader.running = true

                if (!batteryReader.running)
                    batteryReader.running = true

                if (!batteryStateReader.running)
                    batteryStateReader.running = true
            }
        }

        Component.onCompleted: {
            wifiReader.running = true
            bluetoothReader.running = true
            batteryReader.running = true
            batteryStateReader.running = true
volumeLevelReader.running = true
brightnessLevelReader.running = true
        }


        // ======================================
        // WALLPAPER FUNCTIONS
        // ======================================

        function loadNextPalette() {
            if (paletteReader.running)
                return

            if (paletteIndex >= wallpaperFiles.length)
                return

            paletteReader.command = [
    Quickshell.shellDir + "/../../../../scripts/island-wallpaper-colors",
    wallpaperFiles[paletteIndex]
]

            paletteReader.running = true
        }

        function selectWallpaper(path) {
           wallpaperSetter.command = [
    Quickshell.shellDir + "/../../../../scripts/island-wallpaper-set",
    path
]

            wallpaperSetter.running = true
        }


function openPicker(mode) {
    launcherOpen = false
    searchField.text = ""
    themeSearchField.text = ""

    pickerMode = mode

    const i = wallpaperFiles.indexOf(currentWallpaper)
    picker.currentIndex = i >= 0 ? i : 0

    Qt.callLater(() => {
        if (mode === "themes") {
            themeSearchField.forceActiveFocus()
        } else {
            picker.forceActiveFocus()
        }

        picker.scrollToCurrent()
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
themeSearchField.text = ""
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

        // ======================================
        // ISLAND GEOMETRY- size of the pill
        // ======================================

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top

       width: osdVisible ? 320 : launcherOpen ? 380 : pickerOpen ? 540 : expanded ? 520 : 90

height: osdVisible ? 60
    : launcherOpen ? 300
    : pickerOpen ? 160
    : hover.hovered ? 140
    : 28

        radius: expanded ? 28 : height / 2
        color: Qt.rgba(
    pill.activeThemeColor.r,
    pill.activeThemeColor.g,
    pill.activeThemeColor.b,
    settingsWindow.glassOpacity
)
        clip: true

        // ======================================
        // ISLAND ANIMATIONS
        // ======================================

        Behavior on width {
            NumberAnimation {
                duration: 450
                easing.type: Easing.OutBack
            }
        }

        Behavior on height {
            NumberAnimation {
                duration: 450
                easing.type: Easing.OutBack
            }
        }

        Behavior on radius {
            NumberAnimation {
                duration: 450
                easing.type: Easing.OutBack
            }
        }

        // ======================================
        // HOVER DETECTION
        // ======================================

        HoverHandler {
            id: hover
        }

        // ======================================
        // COLLAPSED CLOCK
        // ======================================

        Text {
            anchors.centerIn: parent

            text: Qt.formatTime(new Date(), "h:mm AP").replace(/ AM| PM/, "")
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

        // ======================================
        // INTEGRATED VOLUME / BRIGHTNESS DISPLAY
        // ======================================

        Item {
            id: integratedOsd
            anchors.fill: parent

            visible: pill.osdVisible
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            Row {
    anchors.fill: parent
    anchors.leftMargin: 16
    anchors.rightMargin: 16
    spacing: 12

    Item {
        width: 28
        height: parent.height

        IslandIcon {
            anchors.centerIn: parent

            name: pill.osdMode === "volume"
                ? (pill.volumeMuted ? "volume-x" : "volume-2")
                : "sun"

            iconSize: 22
        }
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 90
        spacing: 5

        Text {
            text: pill.osdMode === "volume"
                ? (pill.volumeMuted ? "Volume muted" : "Volume")
                : "Brightness"

            color: "white"
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        Rectangle {
            width: parent.width
            height: 4
            radius: 2
            color: "#45ffffff"

            Rectangle {
                width: parent.width * (
                    pill.osdMode === "volume"
                        ? pill.volumePercent
                        : pill.brightnessPercent
                ) / 100

                height: parent.height
                radius: 2

                color: pill.osdMode === "volume" && pill.volumeMuted
                    ? "#ff8585"
                    : "white"

                Behavior on width {
                    NumberAnimation {
                        duration: 120
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    Text {
        width: 38
        height: parent.height

        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignRight

        text: pill.osdMode === "volume"
            ? (pill.volumeMuted ? "OFF" : pill.volumePercent + "%")
            : pill.brightnessPercent + "%"

        color: "white"
        font.pixelSize: 11
        font.weight: Font.Medium
    }
}
        }

        // ======================================
        // DASHBOARD
        // ======================================

        Column {
            id: dashboard

            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            visible: hover.hovered && !pill.launcherOpen && !pill.pickerOpen && !pill.osdVisible
            opacity: visible ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }

            // ==================================
            // DASHBOARD TOP ROW
            // ==================================

            Row {
                width: parent.width
                height: 120
                spacing: 16

                // ==================================
                // SYSTEM STATUS WIDGETS
                // ==================================

                Row {
                    id: systemStatus

                    width: 210
                    height: 40
                    spacing: 24

                    // ----------------------------------
                    // WIFI WIDGET
                    // ----------------------------------

                    Item {
                        width: 24
                        height: 40

IslandIcon {
    anchors.centerIn: parent

    name: pill.wifiConnected ? "wifi" : "wifi-off"
    iconSize: 22
}

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                wifiToggle.command = [
                                    "nmcli",
                                    "radio",
                                    "wifi",
                                    pill.wifiConnected ? "off" : "on"
                                ]

                                wifiToggle.running = true
                            }
                        }
                    }

                    // ----------------------------------
                    // BLUETOOTH WIDGET
                    // ----------------------------------

                    Item {
                        width: 24
                        height: 40

                       IslandIcon {
    anchors.centerIn: parent
    name: "bluetooth"
    iconSize: 22
}
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                bluetoothToggle.command = [
                                    "bluetoothctl",
                                    "power",
                                    pill.bluetoothPowered ? "off" : "on"
                                ]

                                bluetoothToggle.running = true
                            }
                        }
              }

                    // ----------------------------------
                    // BATTERY WIDGET
                    // ----------------------------------

                    Row {
                        height: 40
                        spacing: 5

                       IslandIcon {
    anchors.verticalCenter: parent.verticalCenter

    name: pill.batteryState === "Charging"
        ? "battery-charging"
        : pill.batteryPercent <= 20
            ? "battery-low"
            : "battery-full"

    iconSize: 22
}

                        Text {
                            anchors.verticalCenter: parent.verticalCenter

                            text: pill.batteryPercent + "%"

                            color: "#ffffff"
                            font.pixelSize: 11
                            font.weight: Font.Medium
                        }
                    }
                }

                // ==================================
                // WEEKLY CALENDAR
                // ==================================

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

                                        text: Qt.formatDateTime(
                                            dayDate,
                                            "ddd"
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


        }

        // ==========================================
        // PICKER (Alt+W wallpapers / Alt+T themes)
        // ==========================================

        Item {
            id: pickerView

            anchors.fill: parent
            anchors.margins: 14

            readonly property string selectedPath:
    picker.currentIndex >= 0 && picker.currentIndex < picker.count
        ? picker.currentItem.modelData
        : ""

            opacity: pill.pickerOpen ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
            }

            // ---- picker header ----
            Text {
    id: pickerTitle

    visible: pill.pickerMode !== "Themes"

    anchors.top: parent.top
    anchors.left: parent.left

    text: ""

    color: "white"
    font.pixelSize: 12
    font.weight: Font.DemiBold
}

            // THEME SEARCH
TextField {
    id: themeSearchField

    visible: pill.pickerMode === "themes"

    anchors.top: pickerTitle.bottom
    anchors.topMargin: -16
    anchors.left: parent.left
    anchors.right: parent.right

    height: 28

    placeholderText: "Search themes..."
    placeholderTextColor: "#777777"

    color: "white"
    font.pixelSize: 11
    selectByMouse: true

    background: Rectangle {
        radius: 8
        color: "transparent"
        border.width: 0

    }
Keys.onLeftPressed: {
    picker.decrementCurrentIndex()
}

Keys.onRightPressed: {
    picker.incrementCurrentIndex()
}

Keys.onReturnPressed: {
    picker.applyCurrent()
}

Keys.onEnterPressed: {
    picker.applyCurrent()
}

    onTextChanged: {
        picker.currentIndex = 0
        picker.contentX = 0
    }
}
Text {
    anchors.right: parent.right
    anchors.verticalCenter: pickerTitle.verticalCenter

      text: (picker.currentIndex + 1) + "/" + picker.count
    color: "#8a8a8a"
    font.pixelSize: 10
}

            // ---- thumbnails ----
            ListView {
                id: picker

                property int cellWidth: 102

              anchors.top: pill.pickerMode === "themes"
    ? themeSearchField.bottom
    : pickerTitle.bottom

anchors.topMargin: pill.pickerMode === "themes" ? 8 : 12
                anchors.left: parent.left
                anchors.right: parent.right
                height: 70

                orientation: ListView.Horizontal
                spacing: 0
                clip: true
                interactive: true

                model: pill.pickerMode === "themes"
    ? pill.wallpaperFiles.filter(path =>
        pill.displayName(path).toLowerCase().includes(
            themeSearchField.text.trim().toLowerCase()
        )
    )
    : pill.wallpaperFiles
                focus: pill.pickerOpen

                function applyCurrent() {
    if (count > 0 && currentIndex >= 0 && currentIndex < count) {
        pill.selectWallpaper(model[currentIndex])
        pill.closePicker()
    }
}

                // keep the selection centered, but never scroll past the ends
                function scrollToCurrent() {
                    const target = Math.max(0, Math.min(
                        currentIndex * cellWidth - (width - cellWidth) / 2,
                        contentWidth - width
                    ))

                    scrollAnim.to = target
                    scrollAnim.restart()
                }

                onCurrentIndexChanged: scrollToCurrent()

                NumberAnimation {
                    id: scrollAnim

                    target: picker
                    property: "contentX"
                    duration: 180
                    easing.type: Easing.OutBack
                }

                Keys.onLeftPressed: decrementCurrentIndex()
                Keys.onRightPressed: incrementCurrentIndex()
                Keys.onReturnPressed: applyCurrent()
                Keys.onEnterPressed: applyCurrent()
                Keys.onEscapePressed: pill.closePicker()

                WheelHandler {
                    onWheel: event => {
                        if (event.angleDelta.y < 0 || event.angleDelta.x < 0) {
                            picker.incrementCurrentIndex()
                        } else {
                            picker.decrementCurrentIndex()
                        }
                    }
                }

                delegate: Item {
                    id: card

                    required property string modelData
                    required property int index

                    readonly property bool isCurrent: ListView.isCurrentItem
                    readonly property var swatches: pill.palettes[modelData] || []

                    width: picker.cellWidth
                    height: picker.height

                    ClippingRectangle {
                        anchors.centerIn: parent

                        width: card.isCurrent ? 100 : 82
                        height: card.isCurrent
                          ? (pill.pickerMode === "themes" ? 68 : 61)
                          : (pill.pickerMode === "themes" ? 58 : 50)
                        radius: card.isCurrent ? 12 : 9

                        color: "#1b1b1b"
                        border.width: card.isCurrent ? 2 : 0
                        border.color: "#8ad7e8"

                        opacity: card.isCurrent ? 1 : 0.75

                        Behavior on width {
                            NumberAnimation {
                                duration: 250
                                easing.type: Easing.OutBack
                            }
                        }

                        Behavior on height {
                            NumberAnimation {
                                duration: 250
                                easing.type: Easing.OutBack
                            }
                        }

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 250
                            }
                        }

                        // wallpaper view: the image
                        Image {
                            visible: pill.pickerMode === "wallpapers"
                            anchors.fill: parent

                            source: "file://" + card.modelData

                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            sourceSize.width: 240
                        }


                        // THEME COLOR SWATCHES
Column {
    visible: pill.pickerMode === "themes"
    anchors.centerIn: parent
    spacing: 8

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Repeater {
            model: card.swatches

            delegate: Rectangle {
                required property string modelData

                width: 10
                height: 10
                radius: 5
                color: modelData
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 95

        text: pill.displayName(card.modelData)
        color: "white"
        font.pixelSize: 9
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

            // ---- footer ----


            Text {
                anchors.right: parent.right
                anchors.bottom: parent.bottom

                text: "Enter to apply"
                color: "#777777"
                font.pixelSize: 9
            }
        }
        // ======================================
        // APPLICATION SEARCH
        // ======================================

        TextField {
            id: searchField

            anchors.top: parent.top
            anchors.topMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter

            width: 340
            height: 38

            placeholderText: "Search applications..."
            placeholderTextColor: "#777777"

            horizontalAlignment: TextInput.AlignHCenter

            color: "white"
            font.pixelSize: 16
            selectByMouse: true

            background: Item {}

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
                    appList.currentIndex = Math.min(
                        appList.currentIndex + 1,
                        appList.count - 1
                    )
                }
            }

            Keys.onUpPressed: {
                if (appList.count > 0) {
                    appList.currentIndex = Math.max(
                        appList.currentIndex - 1,
                        0
                    )
                }
            }

            Keys.onEscapePressed: {
                pill.launcherOpen = false
                searchField.text = ""
                searchField.focus = false
            }
        }

        // ======================================
        // APPLICATION LIST
        // ======================================

        ListView {
            id: appList

            anchors.top: searchField.bottom
            anchors.topMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter

            width: 340
            height: 230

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

            // ==================================
            // APPLICATION DELEGATE
            // ==================================

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: appList.width
                height: 40

                radius: 9

                color: appList.currentIndex === index
                    ? "#353535"
                    : "transparent"

                // ----------------------------------
                // APPLICATION ICON
                // ----------------------------------

                IconImage {
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter

                    implicitSize: 24
                    source: Quickshell.iconPath(modelData.icon, true)
                }

                // ----------------------------------
                // APPLICATION NAME
                // ----------------------------------

                Text {
                    anchors.centerIn: parent

                    width: parent.width - 100

                    text: modelData.name
                    color: "white"
                    font.pixelSize: 14

                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                }

                // ----------------------------------
                // APPLICATION INTERACTION
                // ----------------------------------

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
SettingsWindow {
    id: settingsWindow
    visible: false
    accentColor: pill.palettes[pill.currentWallpaper]
        && pill.palettes[pill.currentWallpaper].length > 1
        ? pill.palettes[pill.currentWallpaper][1]
        : pill.activeThemeColor
    }

} // Closes ShellRoot
