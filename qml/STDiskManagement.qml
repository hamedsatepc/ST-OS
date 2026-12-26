import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property color ink: "#263746"
    property color muted: "#81909b"
    property color accent: "#278b68"

    function formatBytes(value) {
        var bytes = Number(value || 0)
        if (bytes < 1024) return bytes + " B"
        var units = ["KB", "MB", "GB", "TB"]
        var index = -1
        do {
            bytes /= 1024
            index++
        } while (bytes >= 1024 && index < units.length - 1)
        return bytes.toFixed(1) + " " + units[index]
    }

    Component.onCompleted: fileManager.refreshDiskInfo()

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
                    anchors.rightMargin: 18
                    spacing: 14
                    Rectangle {
                        width: 44
                        height: 44
                        radius: 12
                        color: "#e8f3ee"
                        Label { anchors.centerIn: parent; text: "▤"; color: root.accent; font.pixelSize: 24; font.bold: true }
                    }
                    ColumnLayout {
                        spacing: 3
                        Label { text: "Disk Management"; color: root.ink; font.pixelSize: 20; font.bold: true }
                        Label { text: "Storage devices, partitions and file systems"; color: root.muted; font.pixelSize: 10 }
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "↻  Refresh"
                        onClicked: fileManager.refreshDiskInfo()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                color: "#edf3f6"
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 22
                    anchors.rightMargin: 22
                    Label { text: "STORAGE OVERVIEW"; color: root.muted; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.1 }
                    Item { Layout.fillWidth: true }
                    Label { text: fileManager.diskDevices.length + " physical device(s)"; color: root.muted; font.pixelSize: 10 }
                }
            }

            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                ColumnLayout {
                    width: parent.width
                    spacing: 14

                    Repeater {
                        model: fileManager.diskDevices
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.leftMargin: 18
                            Layout.rightMargin: 18
                            Layout.topMargin: 4
                            radius: 14
                            color: "#ffffff"
                            border.color: "#e0e8ed"
                            implicitHeight: diskContent.implicitHeight + 28

                            ColumnLayout {
                                id: diskContent
                                anchors.fill: parent
                                anchors.margins: 16
                                spacing: 12

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 12
                                    Rectangle {
                                        width: 46
                                        height: 46
                                        radius: 11
                                        color: "#edf4f8"
                                        Label { anchors.centerIn: parent; text: "▰"; color: "#4386aa"; font.pixelSize: 23 }
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 3
                                        Label {
                                            text: modelData.model.length > 0 ? modelData.model : modelData.name
                                            color: root.ink
                                            font.pixelSize: 14
                                            font.bold: true
                                        }
                                        Label {
                                            text: modelData.path + "  ·  " + modelData.type.toUpperCase()
                                            color: root.muted
                                            font.pixelSize: 10
                                        }
                                    }
                                    Label {
                                        text: root.formatBytes(modelData.sizeBytes)
                                        color: root.ink
                                        font.pixelSize: 12
                                        font.bold: true
                                    }
                                }

                                Flow {
                                    Layout.fillWidth: true
                                    spacing: 7
                                    Repeater {
                                        model: [
                                            { key: "Interface", value: modelData.transport.length ? modelData.transport.toUpperCase() : "—" },
                                            { key: "Device", value: modelData.removable ? "Removable" : "Internal" },
                                            { key: "Media", value: modelData.rotational ? "HDD" : "SSD / Flash" }
                                        ]
                                        delegate: Rectangle {
                                            width: tagLabel.implicitWidth + 18
                                            height: 25
                                            radius: 7
                                            color: "#f1f5f7"
                                            Label {
                                                id: tagLabel
                                                anchors.centerIn: parent
                                                text: modelData.key + ": " + modelData.value
                                                color: "#657887"
                                                font.pixelSize: 9
                                            }
                                        }
                                    }
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: "#edf1f3" }

                                Label {
                                    text: "PARTITIONS"
                                    color: root.muted
                                    font.pixelSize: 9
                                    font.bold: true
                                    font.letterSpacing: 1
                                }

                                Repeater {
                                    model: modelData.partitions
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: 68
                                        radius: 10
                                        color: "#f8fafb"
                                        border.color: "#e8eef1"
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 10
                                            Rectangle {
                                                width: 34
                                                height: 34
                                                radius: 8
                                                color: "#e8f3ee"
                                                Label { anchors.centerIn: parent; text: "▱"; color: root.accent; font.pixelSize: 18 }
                                            }
                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 3
                                                Label {
                                                    text: modelData.label.length ? modelData.label : modelData.name
                                                    color: root.ink
                                                    font.pixelSize: 11
                                                    font.bold: true
                                                }
                                                Label {
                                                    text: modelData.path + "  ·  " + (modelData.filesystem.length ? modelData.filesystem : "Unknown filesystem")
                                                    color: root.muted
                                                    font.pixelSize: 9
                                                }
                                                Label {
                                                    text: modelData.mountpoint.length ? "Mounted at " + modelData.mountpoint : "Not mounted"
                                                    color: modelData.mountpoint.length ? root.accent : "#b27a48"
                                                    font.pixelSize: 9
                                                }
                                            }
                                            Label {
                                                text: root.formatBytes(modelData.sizeBytes)
                                                color: root.ink
                                                font.pixelSize: 10
                                                font.bold: true
                                            }
                                        }
                                    }
                                }

                                Label {
                                    visible: modelData.partitions.length === 0
                                    text: "No partition entries reported for this device."
                                    color: root.muted
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }

                    Rectangle {
                        visible: fileManager.diskDevices.length === 0
                        Layout.fillWidth: true
                        Layout.leftMargin: 18
                        Layout.rightMargin: 18
                        Layout.topMargin: 20
                        height: 120
                        radius: 14
                        color: "#ffffff"
                        border.color: "#e0e8ed"
                        Column {
                            anchors.centerIn: parent
                            spacing: 8
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "No storage devices found"; color: root.ink; font.pixelSize: 14; font.bold: true }
                            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Check that lsblk is installed, then refresh."; color: root.muted; font.pixelSize: 10 }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.leftMargin: 18
                        Layout.rightMargin: 18
                        Layout.bottomMargin: 16
                        radius: 10
                        color: "#fff8eb"
                        border.color: "#f0dfbf"
                        implicitHeight: warningText.implicitHeight + 22
                        Label {
                            id: warningText
                            anchors.fill: parent
                            anchors.margins: 11
                            text: "Read-only preview: this version does not format, delete, resize or modify partitions. Those operations will require a separate confirmation and safety workflow."
                            color: "#8b6a36"
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
    }
}
