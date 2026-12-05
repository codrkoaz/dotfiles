
import QtQuick
import QtQuick.Controls
import Quickshell

FloatingWindow {
    id: settingsWindow

    title: "MiniHud Settings"

    width: 600
    height: 450

    minimumSize.width: 600
    minimumSize.height: 450

    color: "#17191a"

    // THEME COLORS
    property color accentColor: "#8b9b91"
    property color panelColor: "#202223"
    property color secondaryColor: "#292c2d"
    property color textColor: "#e5e5e5"
    property color mutedColor: "#85898a"

    // APPEARANCE SETTINGS
    property real glassOpacity: 0.75
    property real blurStrength: 0.65

    property string selectedCategory: "Bar & Island"
    property string searchText: ""

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "#17191a"
        border.width: 1
        border.color: "#30ffffff"

        Row {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            // SIDEBAR
            Rectangle {
                width: 220
                height: parent.height
                radius: 12
                color: "#1d2021"

                Column {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    TextField {
                        width: parent.width
                        height: 36
                        placeholderText: "Search Settings"
                        placeholderTextColor: mutedColor
                        color: textColor
                        onTextChanged: searchText = text

                        background: Rectangle {
                            radius: 8
                            color: secondaryColor
                        }
                    }

                    Repeater {
                        model: [
                            "Bar & Island",
                            "Media",
                            "Clock & Date",
                            "Appearance",
                            "Motion",
                            "Launcher",
                            "Notifications",
                            "Control Center",
                            "Lock Screen",
                            "System"
                        ]

                        delegate: Rectangle {
                            required property string modelData

                            width: 196
                            height: 40
                            radius: 9

                            color: selectedCategory === modelData
                                ? secondaryColor
                                : "transparent"

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                spacing: 10

                                Rectangle {
                                    width: 26
                                    height: 26
                                    radius: 13
                                    anchors.verticalCenter: parent.verticalCenter

                                    color: selectedCategory === modelData
                                        ? accentColor
                                        : "#303536"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "●"
                                        color: "#17191a"
                                        font.pixelSize: 10
                                    }
                                }

                                Text {
                                    text: modelData
                                    color: textColor
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.pixelSize: 12
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: selectedCategory = modelData
                            }
                        }
                    }
                }
            }

            // MAIN CONTENT
            Rectangle {
                width: parent.width - 232
                height: parent.height
                radius: 12
                color: "#1b1e1f"
                clip: true

                Column {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 14

                    // NAVIGATION
                    Row {
                        width: parent.width
                        height: 30
                        spacing: 18

                        Text {
                            text: "‹"
                            color: mutedColor
                            font.pixelSize: 24
                        }

                        Text {
                            text: "›"
                            color: mutedColor
                            font.pixelSize: 24
                        }
                    }

                    // CATEGORY HEADER
                    Rectangle {
                        width: parent.width
                        height: 125
                        radius: 12
                        color: panelColor

                        Column {
                            anchors.centerIn: parent
                            spacing: 9

                            Rectangle {
                                width: 48
                                height: 48
                                radius: 24
                                color: Qt.alpha(accentColor, 0.18)
                                anchors.horizontalCenter: parent.horizontalCenter

                                Text {
                                    anchors.centerIn: parent
                                    text: "▰"
                                    color: accentColor
                                    font.pixelSize: 24
                                }
                            }

                            Text {
                                text: selectedCategory
                                color: textColor
                                font.pixelSize: 19
                                font.bold: true
                                anchors.horizontalCenter: parent.horizontalCenter
                            }

                            Text {
                                text: "Customize your Dynamic Island experience."
                                color: mutedColor
                                font.pixelSize: 12
                                anchors.horizontalCenter: parent.horizontalCenter
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: "#20ffffff"
                    }

                    // SETTINGS CONTENT
                    Flickable {
                        id: settingsFlickable

                        width: parent.width
                        height: parent.height - 190

                        clip: true
                        contentWidth: width
                        contentHeight: settingsContent.implicitHeight
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: settingsContent

                            width: settingsFlickable.width
                            spacing: 20

                            Text {
                                text: selectedCategory
                                color: textColor
                                font.pixelSize: 15
                                font.bold: true
                            }

                            // APPEARANCE
                            Column {
                                width: parent.width
                                spacing: 22

                                visible: selectedCategory === "Appearance"

                                Text {
                                    text: "Glass & Transparency"
                                    color: mutedColor
                                    font.pixelSize: 12
                                }

                                // GLASS OPACITY
                                Column {
                                    width: parent.width
                                    spacing: 8

                                    Row {
                                        width: parent.width
                                        height: 22

                                        Text {
                                            text: "Glass opacity"
                                            color: textColor
                                            font.pixelSize: 13
                                        }

                                        Text {
                                            anchors.right: parent.right
                                            text: Math.round(glassOpacity * 100) + "%"
                                            color: accentColor
                                            font.pixelSize: 13
                                            font.bold: true
                                        }
                                    }

                                    Slider {
    id: opacitySlider

    width: parent.width

    from: 0.10
    to: 1.00

    value: settingsWindow.glassOpacity

    onMoved: {
        settingsWindow.glassOpacity = value
    }
}}

                                // BLUR STRENGTH
                                Column {
                                    width: parent.width
                                    spacing: 8

                                    Row {
                                        width: parent.width
                                        height: 22

                                        Text {
                                            text: "Blur strength"
                                            color: textColor
                                            font.pixelSize: 13
                                        }

                                        Text {
                                            anchors.right: parent.right
                                            text: Math.round(blurStrength * 100) + "%"
                                            color: accentColor
                                            font.pixelSize: 13
                                            font.bold: true
                                        }
                                    }

                                    Slider {
                                        id: blurSlider

                                        width: parent.width
                                        from: 0
                                        to: 1
                                        value: blurStrength

                                        onMoved: settingsWindow.blurStrength = value
                                    }
                                }

                                // LIVE PREVIEW
                                Rectangle {
                                    width: parent.width
                                    height: 120
                                    radius: 12

                                    color: Qt.alpha(panelColor, glassOpacity)

                                    border.width: 1
                                    border.color: Qt.alpha(accentColor, 0.4)

                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 10

                                        Text {
                                            text: "MiniHud Preview"
                                            color: textColor
                                            font.pixelSize: 15
                                            font.bold: true
                                            anchors.horizontalCenter: parent.horizontalCenter
                                        }

                                        Rectangle {
                                            width: 150
                                            height: 32
                                            radius: 16
                                            color: Qt.alpha(accentColor, 0.25)
                                            anchors.horizontalCenter: parent.horizontalCenter

                                            Text {
                                                anchors.centerIn: parent
                                                text: "Dynamic Island"
                                                color: textColor
                                                font.pixelSize: 11
                                            }
                                        }

                                        Text {
                                            text: "Opacity "
                                                + Math.round(glassOpacity * 100)
                                                + "%  •  Blur "
                                                + Math.round(blurStrength * 100)
                                                + "%"
                                            color: mutedColor
                                            font.pixelSize: 11
                                            anchors.horizontalCenter: parent.horizontalCenter
                                        }
                                    }
                                }
                            }

                            // OTHER CATEGORIES
                            Text {
                                visible: selectedCategory !== "Appearance"

                                text: "Settings for " + selectedCategory
                                    + " will be added here."

                                color: mutedColor
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }
        }
    }
}
