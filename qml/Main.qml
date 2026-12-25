import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window

    visible: true
    visibility: Window.FullScreen
    width: 1100
    height: 700
    minimumWidth: 800
    minimumHeight: 520
    title: "ST OS"
    color: "#0b111b"

    Shortcut {
        sequence: "F11"
        onActivated: window.visibility =
            window.visibility === Window.FullScreen ? Window.Windowed : Window.FullScreen
    }

    property bool startMenuOpen: false
    property string activeApp: ""
    property string settingsPage: "Appearance"
    property string clockText: Qt.formatDateTime(new Date(), "hh:mm")
    property string dateText: Qt.formatDateTime(new Date(), "ddd, dd MMM")

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            window.clockText = Qt.formatDateTime(new Date(), "hh:mm")
            window.dateText = Qt.formatDateTime(new Date(), "ddd, dd MMM")
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#14253a" }
            GradientStop { position: 0.52; color: "#101a2b" }
            GradientStop { position: 1.0; color: "#080e18" }
        }

        // Ambient wallpaper shapes
        Rectangle {
            width: 520
            height: 520
            radius: 260
            x: parent.width * 0.48
            y: -250
            color: "#183e50"
            opacity: 0.22
        }
        Rectangle {
            width: 420
            height: 420
            radius: 210
            x: -180
            y: parent.height * 0.48
            color: "#25446a"
            opacity: 0.18
        }

        // Top system bar
        Rectangle {
            id: topBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 42
            color: "#101a28"
            opacity: 0.94

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 18

                Label {
                    text: "ST"
                    color: "#79e0b0"
                    font.pixelSize: 17
                    font.bold: true
                }
                Label {
                    text: "ST OS"
                    color: "#eaf2fb"
                    font.pixelSize: 12
                    font.bold: true
                }
                Label {
                    text: "DESKTOP PREVIEW"
                    color: "#8295aa"
                    font.pixelSize: 10
                    font.letterSpacing: 1.4
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: "●  SYSTEM ONLINE"
                    color: "#79e0b0"
                    font.pixelSize: 10
                    font.letterSpacing: 0.8
                }
                Label {
                    text: window.clockText + "   " + window.dateText
                    color: "#dce7f3"
                    font.pixelSize: 11
                }
            }
        }

        // Desktop identity
        Column {
            x: 34
            y: 76
            spacing: 7

            Label {
                text: "Good day."
                color: "#f0f5fb"
                font.pixelSize: 34
                font.weight: Font.Light
            }
            Label {
                text: "Welcome to your workspace."
                color: "#9db0c5"
                font.pixelSize: 13
            }
        }

        // Desktop shortcuts
        Column {
            x: 34
            y: 190
            spacing: 18

            Repeater {
                model: [
                    { name: "Files", glyph: "▤", tint: "#6bb8e8" },
                    { name: "Settings", glyph: "⚙", tint: "#b7a0ed" },
                    { name: "Terminal", glyph: ">_", tint: "#79d9aa" },
                    { name: "About ST", glyph: "ST", tint: "#e8b96b" }
                ]

                delegate: Item {
                    width: 76
                    height: 78

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 48
                        height: 48
                        radius: 15
                        color: "#24364a"
                        border.color: "#3b536d"

                        Label {
                            anchors.centerIn: parent
                            text: modelData.glyph
                            color: modelData.tint
                            font.pixelSize: modelData.name === "Terminal" ? 16 : 22
                            font.bold: true
                        }
                    }
                    Label {
                        anchors.top: parent.top
                        anchors.topMargin: 53
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.name
                        color: "#dce7f3"
                        font.pixelSize: 11
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (modelData.name === "About ST" || modelData.name === "Settings")
                                window.activeApp = modelData.name
                            else
                                appLauncher.launch(modelData.name)
                        }
                    }
                }
            }
        }

        // Main welcome card
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(500, parent.width - 250)
            height: 250
            radius: 24
            color: "#18283a"
            border.color: "#344b63"
            opacity: 0.96

            Column {
                anchors.centerIn: parent
                spacing: 13

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "ST"
                    color: "#79e0b0"
                    font.pixelSize: 42
                    font.bold: true
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Your space. Your system."
                    color: "#f1f6fc"
                    font.pixelSize: 23
                    font.weight: Font.Medium
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "A new desktop experience is taking shape."
                    color: "#a6b8cb"
                    font.pixelSize: 12
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 138
                    height: 3
                    radius: 2
                    color: "#79e0b0"
                    opacity: 0.8
                }
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "LINUX FOUNDATION  ·  ST DESKTOP"
                    color: "#7f96ad"
                    font.pixelSize: 9
                    font.letterSpacing: 1.2
                }
            }
        }

        // Bottom dock
        Rectangle {
            id: dock
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 17
            width: 350
            height: 62
            radius: 20
            color: "#18283a"
            border.color: "#3a5068"
            opacity: 0.97

            Row {
                anchors.centerIn: parent
                spacing: 13

                Repeater {
                    model: [
                        { glyph: "◈", name: "Home", tint: "#79e0b0" },
                        { glyph: "▤", name: "Files", tint: "#78bce9" },
                        { glyph: ">_", name: "Terminal", tint: "#d5dfea" },
                        { glyph: "⚙", name: "Settings", tint: "#b7a0ed" }
                    ]

                    delegate: Rectangle {
                        width: 43
                        height: 43
                        radius: 13
                        color: dockMouse.containsMouse ? "#30465d" : "#22364b"

                        Label {
                            anchors.centerIn: parent
                            text: modelData.glyph
                            color: modelData.tint
                            font.pixelSize: 20
                            font.bold: true
                        }
                        MouseArea {
                            id: dockMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData.name === "Home")
                                    window.activeApp = ""
                                else if (modelData.name === "About ST" || modelData.name === "Settings")
                                    window.activeApp = modelData.name
                                else
                                    appLauncher.launch(modelData.name)
                            }
                        }
                    }
                }
            }
        }

        // Launcher button
        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 22
            anchors.bottomMargin: 25
            width: 44
            height: 44
            radius: 14
            color: window.startMenuOpen ? "#315b55" : "#20364a"
            border.color: "#52746f"

            Label {
                anchors.centerIn: parent
                text: "ST"
                color: "#85e6b8"
                font.pixelSize: 15
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: window.startMenuOpen = !window.startMenuOpen
            }
        }

        // Launcher menu
        Rectangle {
            visible: window.startMenuOpen
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 22
            anchors.bottomMargin: 80
            width: 270
            height: 300
            radius: 18
            color: "#172638"
            border.color: "#3a526a"
            z: 5

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                Label {
                    text: "ST Launcher"
                    color: "#f0f5fb"
                    font.pixelSize: 19
                    font.bold: true
                }
                Label {
                    text: "Your applications"
                    color: "#8fa5bb"
                    font.pixelSize: 11
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: "#34485e" }

                Repeater {
                    model: ["Files", "Settings", "Terminal", "About ST"]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        height: 38
                        radius: 9
                        color: launcherMouse.containsMouse ? "#2a4057" : "transparent"

                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData
                            color: "#dce7f3"
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: launcherMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData === "About ST" || modelData === "Settings")
                                    window.activeApp = modelData
                                else
                                    appLauncher.launch(modelData)
                                window.startMenuOpen = false
                            }
                        }
                    }
                }
                Item { Layout.fillHeight: true }
                Label {
                    text: "ST OS  ·  Developer Preview"
                    color: "#7890a8"
                    font.pixelSize: 9
                }
            }
        }

        // Prototype application window
        Rectangle {
            visible: window.activeApp !== ""
            anchors.centerIn: parent
            width: Math.min(560, parent.width - 80)
            height: 360
            radius: 18
            color: "#172638"
            border.color: "#49627b"
            z: 10

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    height: 48
                    color: "#20344a"
                    radius: 18

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 12

                        Label {
                            text: window.activeApp
                            color: "#f0f5fb"
                            font.pixelSize: 14
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            width: 28
                            height: 28
                            radius: 8
                            color: closeMouse.containsMouse ? "#a84d5a" : "#344b61"
                            Label {
                                anchors.centerIn: parent
                                text: "×"
                                color: "#ffffff"
                                font.pixelSize: 19
                            }
                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: window.activeApp = ""
                            }
                        }
                    }
                }

                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    sourceComponent: window.activeApp === "Settings" ? settingsComponent : genericComponent
                }

                Component {
                    id: settingsComponent

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 18

                        ColumnLayout {
                            Layout.preferredWidth: 170
                            Layout.fillHeight: true
                            spacing: 7

                            Label {
                                text: "ST SETTINGS"
                                color: "#79e0b0"
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1.2
                            }

                            Repeater {
                                model: ["Appearance", "Display", "Sound", "Network", "System", "About ST"]

                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    height: 36
                                    radius: 9
                                    color: window.settingsPage === modelData ? "#29465a" : "transparent"
                                    border.color: window.settingsPage === modelData ? "#52758a" : "transparent"

                                    Label {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 11
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData
                                        color: window.settingsPage === modelData ? "#f0f5fb" : "#a8bbce"
                                        font.pixelSize: 11
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: window.settingsPage = modelData
                                    }
                                }
                            }
                            Item { Layout.fillHeight: true }
                            Label {
                                text: "ST OS  ·  0.1.0"
                                color: "#71879d"
                                font.pixelSize: 9
                            }
                        }

                        Rectangle {
                            Layout.fillHeight: true
                            width: 1
                            color: "#344b63"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 12

                            Label {
                                text: window.settingsPage
                                color: "#f0f5fb"
                                font.pixelSize: 23
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                color: "#a8bbce"
                                font.pixelSize: 12
                                text: window.settingsPage === "Appearance" ? "Personalize the look and feel of ST OS." :
                                      window.settingsPage === "Display" ? "Display preferences for the ST desktop." :
                                      window.settingsPage === "Sound" ? "Sound preferences and output devices." :
                                      window.settingsPage === "Network" ? "Network status and connection preferences." :
                                      window.settingsPage === "System" ? "System information and core preferences." :
                                      "Information about this ST OS preview."
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 74
                                radius: 11
                                color: "#20344a"
                                border.color: "#344b63"

                                Column {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 5

                                    Label {
                                        text: window.settingsPage === "Appearance" ? "Desktop theme" :
                                              window.settingsPage === "Display" ? "Screen layout" :
                                              window.settingsPage === "Sound" ? "Audio devices" :
                                              window.settingsPage === "Network" ? "Connection manager" :
                                              window.settingsPage === "System" ? "Operating system" : "Version"
                                        color: "#eaf2fb"
                                        font.pixelSize: 12
                                        font.bold: true
                                    }
                                    Label {
                                        text: window.settingsPage === "Appearance" ? "ST Dark  ·  Default preview theme" :
                                              window.settingsPage === "Display" ? "Resolution and scaling controls are planned." :
                                              window.settingsPage === "Sound" ? "Audio controls are planned." :
                                              window.settingsPage === "Network" ? "Network controls are planned." :
                                              window.settingsPage === "System" ? "Linux foundation  ·  ST desktop shell" :
                                              "ST OS Developer Preview 0.1.0"
                                        color: "#91a7bc"
                                        font.pixelSize: 10
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            Label {
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                text: "This is the independent ST Settings interface. These are currently preview screens; hardware and system-level controls will be connected to ST OS services in later development."
                                color: "#71879d"
                                font.pixelSize: 9
                            }
                        }
                    }
                }

                Component {
                    id: genericComponent

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 24
                        spacing: 12

                        Label {
                            text: window.activeApp
                            color: "#f0f5fb"
                            font.pixelSize: 26
                            font.bold: true
                        }
                        Label {
                            Layout.fillWidth: true
                            text: "This application is part of the ST OS desktop prototype. Its full functionality will be developed in a later milestone."
                            color: "#a8bbce"
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                        Item { Layout.fillHeight: true }
                        Label {
                            text: "ST DESKTOP  /  PREVIEW"
                            color: "#79e0b0"
                            font.pixelSize: 10
                            font.letterSpacing: 1
                        }
                    }
                }
            }
        }
    }
}
