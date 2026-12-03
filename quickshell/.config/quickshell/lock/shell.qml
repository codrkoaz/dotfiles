
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

ShellRoot {
    id: root

    property bool unlocking: false

    WlSessionLock {
        id: sessionLock
        locked: true

        WlSessionLockSurface {
            color: "#111111"

            Rectangle {
                anchors.fill: parent
                color: "#111111"

                Image {
                    id: wallpaperImage
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Process {
                    id: wallpaperReader
                    command: ["cat", "/tmp/island-wallpaper"]
                    running: true

                    stdout: StdioCollector {
                        id: wallpaperOutput
                    }

                    onExited: {
                        const path = wallpaperOutput.text.trim()
                        if (path.length > 0)
                            wallpaperImage.source = "file://" + path
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: "#55000000"
                }

                PamContext {
                    id: pam
                    config: "island-lock"

                    onPamMessage: {
                        if (responseRequired) {
                            respond(passwordField.text)
                            passwordField.text = ""
                        } else if (message.length > 0) {
                            statusText.text = message
                        }
                    }

                    onCompleted: result => {
                        if (result === PamResult.Success) {
                            root.unlocking = true
                            unlockTimer.start()
                        } else {
                            statusText.text = "Incorrect password. Try again."
                            passwordField.text = ""
                            passwordField.forceActiveFocus()
                        }
                    }

                    onError: error => {
                        statusText.text = "Authentication error."
                        passwordField.text = ""
                    }
                }

                Timer {
                    id: unlockTimer
                    interval: 300
                    repeat: false
                    onTriggered: sessionLock.locked = false
                }

                Rectangle {
                    id: islandPill

                    anchors.centerIn: parent
                    width: 390
                    height: 76
                    radius: 38

                    color: "#dd171717"
                    border.width: 1
                    border.color: "#40ffffff"

                    opacity: root.unlocking ? 0 : 1
                    scale: root.unlocking ? 0.85 : 1

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 250
                            easing.type: Easing.OutCubic
                        }
                    }

                    Behavior on scale {
                        NumberAnimation {
                            duration: 250
                            easing.type: Easing.OutBack
                        }
                    }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 25
                        anchors.rightMargin: 25
                        spacing: 18

                        Text {
                            width: 32
                            height: parent.height

                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignHCenter

                            text: passwordField.text.length === 0
                                  ? "🔒" : "•••"

                            color: "#ffffff"
                            font.pixelSize: 19
                        }

                        TextField {
                            id: passwordField

                            width: 260
                            height: parent.height

                            focus: true
                            verticalAlignment: TextInput.AlignVCenter

                            placeholderText: "Enter password"
                            placeholderTextColor: "#999999"

                            color: "#ffffff"
                            font.pixelSize: 16

                            echoMode: TextInput.Password
                            selectByMouse: false

                            background: Rectangle {
                                color: "transparent"
                            }

                            enabled: !pam.active && !root.unlocking

                            onAccepted: {
                                if (text.length > 0 && !pam.active) {
                                    statusText.text = ""

                                    if (!pam.start())
                                        statusText.text =
                                            "Could not start authentication."
                                }
                            }

                            Component.onCompleted: forceActiveFocus()
                        }
                    }
                }

                Text {
                    id: statusText

                    anchors.top: islandPill.bottom
                    anchors.topMargin: 18
                    anchors.horizontalCenter: parent.horizontalCenter

                    color: "#ffffff"
                    font.pixelSize: 12
                    text: ""
                }
            }
        }
    }
}
