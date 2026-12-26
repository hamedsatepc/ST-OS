import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    property color ink: "#20323f"
    property color muted: "#788b98"
    property color accent: "#278b68"
    function openLocation(path) {
        if (!fileManager.navigate(path))
            errorLabel.text = fileManager.errorMessage
        else
            errorLabel.text = ""
    }

    Rectangle { anchors.fill: parent; color: "#f5f8fa" }
    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 76; color: "#ffffff"
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 22; anchors.rightMargin: 18; spacing: 12
                Rectangle {
                    width: 43; height: 43; radius: 12; color: "#e8f3fa"; border.color: "#cfe2ef"
                    Label { anchors.centerIn: parent; text: "▣"; color: "#397fae"; font.pixelSize: 24; font.bold: true }
                }
                ColumnLayout {
                    spacing: 2
                    Label { text: "This PC"; color: root.ink; font.pixelSize: 21; font.bold: true }
                    Label { text: "Devices, drives and folders"; color: root.muted; font.pixelSize: 10 }
                }
                Item { Layout.fillWidth: true }
                Button { text: "↻  Refresh"; onClicked: fileManager.refresh() }
            }
        }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 42; color: "#edf2f5"
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: 18; anchors.rightMargin: 18; spacing: 8
                Label { text: "⌂"; color: root.accent; font.pixelSize: 17 }
                Label { text: "This PC"; color: root.ink; font.pixelSize: 10; font.bold: true }
                Item { Layout.fillWidth: true }
                Label { text: fileManager.storageVolumes.length + " storage location(s)"; color: root.muted; font.pixelSize: 9 }
            }
        }
        ScrollView {
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            ScrollBar.vertical.policy: ScrollBar.AsNeeded
            ColumnLayout {
                width: parent.width; spacing: 16
                ColumnLayout {
                    Layout.fillWidth: true; Layout.leftMargin: 20; Layout.rightMargin: 20; Layout.topMargin: 18; spacing: 10
                    Label { text: "FOLDERS"; color: "#82929d"; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
                    GridLayout {
                        id: folderGrid
                        Layout.fillWidth: true
                        columns: width >= 720 ? 3 : width >= 460 ? 2 : 1
                        rowSpacing: 10
                        columnSpacing: 10
                        Repeater {
                            model: [
                                { name: "Desktop", glyph: "▧", tint: "#b28a54", place: "Desktop" },
                                { name: "Documents", glyph: "▤", tint: "#4b91c5", place: "Documents" },
                                { name: "Downloads", glyph: "⬇", tint: "#4b9b79", place: "Downloads" },
                                { name: "Pictures", glyph: "▧", tint: "#b47bb5", place: "Pictures" },
                                { name: "Music", glyph: "♫", tint: "#c18a4d", place: "Music" },
                                { name: "Videos", glyph: "▶", tint: "#5b9eaa", place: "Videos" },
                                { name: "Home", glyph: "⌂", tint: "#4b9b79", place: "Home" },
                                { name: "File System", glyph: "/", tint: "#70869a", place: "Root" },
                                { name: "Trash", glyph: "▱", tint: "#89949c", place: "Trash" }
                            ]
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 68
                                radius: 11
                                color: folderMouse.containsMouse ? "#edf5f2" : "#ffffff"
                                border.color: folderMouse.containsMouse ? "#b9d8ca" : "#e1e9ed"
                                Row {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 12
                                    Rectangle {
                                        width: 44
                                        height: 44
                                        radius: 10
                                        color: "#f1f5f7"
                                        anchors.verticalCenter: parent.verticalCenter
                                        Label {
                                            anchors.centerIn: parent
                                            text: modelData.glyph
                                            color: modelData.tint
                                            font.pixelSize: 21
                                            font.bold: true
                                        }
                                    }
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 3
                                        Label {
                                            text: modelData.name
                                            color: root.ink
                                            font.pixelSize: 11
                                            font.bold: true
                                        }
                                        Label {
                                            text: "Folder"
                                            color: root.muted
                                            font.pixelSize: 9
                                        }
                                    }
                                    Item { width: 1; height: 1 }
                                }
                                MouseArea {
                                    id: folderMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.openLocation(fileManager.standardPath(modelData.place))
                                }
                            }
                        }
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true; Layout.leftMargin: 20; Layout.rightMargin: 20; spacing: 10
                    Label { text: "DEVICES AND DRIVES"; color: "#82929d"; font.pixelSize: 9; font.bold: true; font.letterSpacing: 1.2 }
                    Repeater {
                        model: fileManager.storageVolumes
                        delegate: Rectangle {
                            Layout.fillWidth: true; Layout.preferredHeight: 104; radius: 12; color: "#ffffff"; border.color: "#e1e9ed"
                            RowLayout {
                                anchors.fill: parent; anchors.margins: 14; spacing: 13
                                Rectangle {
                                    width: 48; height: 48; radius: 12; color: "#eaf3f9"; border.color: "#d5e5ef"
                                    Label { anchors.centerIn: parent; text: "▰"; color: "#397fae"; font.pixelSize: 25 }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true; spacing: 5
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Label { text: modelData.name; color: root.ink; font.pixelSize: 11; font.bold: true }
                                        Item { Layout.fillWidth: true }
                                        Label { text: modelData.usedPercent + "% used"; color: root.muted; font.pixelSize: 9 }
                                    }
                                    Rectangle {
                                        Layout.fillWidth: true; height: 8; radius: 4; color: "#e9eef1"
                                        Rectangle {
                                            width: parent.width * modelData.usedPercent / 100; height: parent.height; radius: 4
                                            color: modelData.usedPercent >= 90 ? "#d77c69" : root.accent
                                        }
                                    }
                                    Label { text: modelData.free + " free of " + modelData.total; color: root.muted; font.pixelSize: 9 }
                                    Label { text: modelData.path + "   ·   " + modelData.filesystem; color: "#98a5ad"; font.pixelSize: 8 }
                                }
                                Button { text: "Open"; onClicked: root.openLocation(modelData.path) }
                            }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; Layout.preferredHeight: 55; radius: 10; color: "#edf5f2"; border.color: "#d6e9df"
                        visible: fileManager.storageVolumes.length === 0
                        Label { anchors.centerIn: parent; text: "No mounted storage devices were found."; color: "#658276"; font.pixelSize: 10 }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true; Layout.leftMargin: 20; Layout.rightMargin: 20; Layout.bottomMargin: 18; Layout.preferredHeight: 36
                    radius: 8; color: "#edf2f5"
                    Label {
                        anchors.left: parent.left; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter
                        text: "ST OS  /  THIS PC"; color: "#81919c"; font.pixelSize: 8; font.letterSpacing: 1
                    }
                    Label {
                        anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                        text: fileManager.storageVolumes.length + " drives"; color: "#81919c"; font.pixelSize: 8
                    }
                }
            }
        }
        Label {
            id: errorLabel
            Layout.fillWidth: true; Layout.leftMargin: 18; Layout.rightMargin: 18; Layout.bottomMargin: 5
            visible: text.length > 0; text: ""; color: "#b65e54"; font.pixelSize: 9; elide: Text.ElideRight
        }
    }
}