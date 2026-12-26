import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property string appName: "ST Utility"
    property color ink: "#263746"
    property color muted: "#81909b"
    property color accent: "#278b68"
    property string notice: "Ready"
    property string noteText: ""
    property string expression: ""
    property string resultText: "0"
    property bool showClock: ["ST Clock", "ST Calendar"].includes(appName)

    function description() {
        var map = {
            "ST Calculator": "Everyday arithmetic and quick calculations.",
            "ST Text Editor": "A lightweight workspace for plain-text notes.",
            "ST Calendar": "A simple calendar and date overview.",
            "ST Clock": "Local time, stopwatch and timer workspace.",
            "ST PDF": "PDF document workspace. Open a PDF from ST Files.",
            "ST Archive": "Archive workspace for compressed files.",
            "ST Photos": "Image library. Browse pictures from ST Files.",
            "ST Music": "Local music library and playback workspace.",
            "ST Video": "Local video library and playback workspace.",
            "ST Screenshot": "Capture and save desktop screenshots.",
            "ST Backup": "Backup planning and destination overview.",
            "ST Recovery": "System recovery and restore-point workspace.",
            "ST Driver Manager": "Hardware driver inventory and status.",
            "ST Startup Manager": "Review applications launched at login.",
            "ST Process Manager": "Inspect and manage running processes.",
            "ST Power Manager": "Power profile and battery workspace.",
            "ST Mail": "Email account workspace.",
            "ST Network": "Network connection overview.",
            "ST Bluetooth": "Nearby Bluetooth device workspace.",
            "ST Remote Desktop": "Remote connection workspace.",
            "ST Software Center": "Discover and manage ST applications.",
            "ST Update": "System update status and maintenance.",
            "ST AI": "Your local and online assistant workspace.",
            "ST Code": "A lightweight developer workspace.",
            "ST Clipboard": "Clipboard history workspace.",
            "ST Hardware": "Hardware inventory and diagnostics.",
            "ST Recorder": "Audio recording workspace.",
            "ST Camera": "Camera capture workspace."
        }
        return map[appName] || "A built-in ST application."
    }

    function launchRelated() {
        if (appName === "ST Photos" || appName === "ST Music" || appName === "ST Video" || appName === "ST PDF" || appName === "ST Archive")
            fileManager.navigate(fileManager.standardPath("Home"))
        else if (appName === "ST Network" || appName === "ST Bluetooth" || appName === "ST Power Manager" || appName === "ST Driver Manager")
            notice = "Open ST Settings to review system configuration."
        else if (appName === "ST Software Center")
            notice = "ST Store is the application catalog."
        else
            notice = "This workspace is ready."
    }

    Rectangle {
        anchors.fill: parent
        color: "#f4f7f9"
        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 82
                color: "#ffffff"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 22
                    anchors.rightMargin: 22
                    spacing: 14
                    Rectangle {
                        width: 44; height: 44; radius: 12
                        color: "#f5f8fa"
                        border.color: "#e2e9ed"
                        Image {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            source: "qrc:/qt/qml/STOS/icons/" + root.appName.replace(/^ST /, "").toLowerCase().replace("text editor", "editor").replace("driver manager", "hardware").replace("startup manager", "power").replace("power manager", "power").replace("remote desktop", "remote") + ".svg"
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }
                    ColumnLayout {
                        spacing: 3
                        Label { text: root.appName; color: root.ink; font.pixelSize: 19; font.bold: true }
                        Label { text: root.description(); color: root.muted; font.pixelSize: 10 }
                    }
                    Item { Layout.fillWidth: true }
                    Label { text: "ST BUILT-IN"; color: root.accent; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
                }
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                ColumnLayout {
                    width: Math.min(parent.width, 760)
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 12

                    Rectangle {
                        visible: root.appName === "ST Calculator"
                        Layout.fillWidth: true
                        Layout.leftMargin: 14
                        Layout.rightMargin: 14
                        Layout.topMargin: 8
                        Layout.bottomMargin: 8
                        radius: 14
                        color: "#ffffff"
                        border.color: "#e0e8ed"
                        implicitHeight: calcColumn.implicitHeight + 28
                        ColumnLayout {
                            id: calcColumn
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10
                            Label { text: root.expression.length ? root.expression : "0"; Layout.fillWidth: true; horizontalAlignment: Text.AlignRight; color: root.muted; font.pixelSize: 16 }
                            Label { text: root.resultText; Layout.fillWidth: true; horizontalAlignment: Text.AlignRight; color: root.ink; font.pixelSize: 30; font.bold: true }
                            GridLayout {
                                Layout.fillWidth: true
                                columns: 4
                                rowSpacing: 7
                                columnSpacing: 7
                                Repeater {
                                    model: ["7","8","9","÷","4","5","6","×","1","2","3","−","C","0",".","+","="]
                                    delegate: Button {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 44
                                        text: modelData
                                        onClicked: {
                                            if (modelData === "C") { root.expression = ""; root.resultText = "0" }
                                            else if (modelData === "=") {
                                                var parts = root.expression.match(/^\s*(-?\d+(?:\.\d+)?)\s*([+−×÷])\s*(-?\d+(?:\.\d+)?)\s*$/)
                                                if (parts) {
                                                    var x = Number(parts[1]), y = Number(parts[3]), op = parts[2], value = 0
                                                    if (op === "+") value = x + y
                                                    else if (op === "−") value = x - y
                                                    else if (op === "×") value = x * y
                                                    else if (op === "÷") value = y === 0 ? NaN : x / y
                                                    root.resultText = isFinite(value) ? String(value) : "Error"
                                                } else root.resultText = "Use: 12 + 5"
                                            } else {
                                                root.expression += modelData
                                                root.resultText = root.expression
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        visible: root.appName === "ST Text Editor"
                        Layout.fillWidth: true
                        Layout.leftMargin: 14
                        Layout.rightMargin: 14
                        Layout.topMargin: 8
                        Layout.bottomMargin: 8
                        radius: 14
                        color: "#ffffff"
                        border.color: "#e0e8ed"
                        implicitHeight: 340
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            Label { text: "UNTITLED NOTE"; color: root.muted; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
                            TextArea {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: root.noteText
                                onTextChanged: root.noteText = text
                                placeholderText: "Start writing..."
                                wrapMode: TextEdit.Wrap
                                background: Rectangle { color: "#fbfcfd"; radius: 9; border.color: "#e8eef1" }
                            }
                            Label { text: "Draft in this window · Save-to-file integration is not enabled yet."; color: root.muted; font.pixelSize: 9 }
                        }
                    }

                    Rectangle {
                        visible: root.appName !== "ST Calculator" && root.appName !== "ST Text Editor"
                        Layout.fillWidth: true
                        Layout.margins: 18
                        radius: 14
                        color: "#ffffff"
                        border.color: "#e0e8ed"
                        implicitHeight: overviewColumn.implicitHeight + 30
                        ColumnLayout {
                            id: overviewColumn
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12
                            Label { text: root.appName === "ST Clock" ? Qt.formatTime(new Date(), "hh:mm:ss") : Qt.formatDate(new Date(), "dddd, dd MMMM yyyy"); color: root.ink; font.pixelSize: 26; font.bold: true }
                            Label { text: root.description(); color: root.muted; font.pixelSize: 11; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            Rectangle { Layout.fillWidth: true; height: 1; color: "#edf1f3" }
                            Label { text: "QUICK ACTIONS"; color: root.muted; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1 }
                            Flow {
                                Layout.fillWidth: true
                                spacing: 8
                                Repeater {
                                    model: root.appName === "ST Photos" || root.appName === "ST Music" || root.appName === "ST Video" || root.appName === "ST PDF" || root.appName === "ST Archive"
                                           ? ["Browse Home folder", "Open ST Files"]
                                           : root.appName === "ST Network" || root.appName === "ST Bluetooth" || root.appName === "ST Power Manager" || root.appName === "ST Driver Manager"
                                             ? ["Open ST Settings", "Refresh status"]
                                             : root.appName === "ST Software Center" ? ["Open ST Store", "Browse catalog"]
                                             : ["Refresh", "About this app"]
                                    delegate: Button {
                                        text: modelData
                                        onClicked: {
                                            if (modelData === "Browse Home folder" || modelData === "Open ST Files") {
                                                fileManager.navigate(fileManager.standardPath("Home"))
                                                root.notice = "Home folder selected. Open ST Files to browse."
                                            } else if (modelData === "Open ST Store") root.notice = "Use the ST Store icon in the dock."
                                            else if (modelData === "Open ST Settings") root.notice = "Use the ST Settings icon in the dock."
                                            else root.notice = root.appName + " is up to date."
                                        }
                                    }
                                }
                            }
                            Label { text: root.notice; color: root.accent; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }
                    }
                }
            }
        }
    }
}
