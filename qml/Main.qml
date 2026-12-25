import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window

    visible: true
    width: 1100
    height: 700
    minimumWidth: 800
    minimumHeight: 520
    title: "ST OS"

    color: "#10151d"

    Rectangle {
        anchors.fill: parent
        color: "#10151d"

        Rectangle {
            anchors.fill: parent
            anchors.margins: 18
            radius: 22
            color: "#171f2b"
            border.color: "#293648"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 20

                RowLayout {
                    Layout.fillWidth: true

                    ColumnLayout {
                        spacing: 3

                        Label {
                            text: "ST OS"
                            color: "#f2f6fc"
                            font.pixelSize: 30
                            font.bold: true
                        }

                        Label {
                            text: "A new desktop experience"
                            color: "#9aabc0"
                            font.pixelSize: 13
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "DEVELOPER PREVIEW  ·  0.1.0"
                        color: "#7dd3a7"
                        font.pixelSize: 11
                        font.letterSpacing: 1.2
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 16
                    color: "#202b3a"
                    border.color: "#34445a"

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 12

                        Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Welcome to ST OS"
                            color: "#f2f6fc"
                            font.pixelSize: 28
                            font.bold: true
                        }

                        Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: "The first interface prototype is running."
                            color: "#a9b8ca"
                            font.pixelSize: 14
                        }

                        Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Linux foundation  /  ST desktop"
                            color: "#7dd3a7"
                            font.pixelSize: 12
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: "ST"
                        color: "#7dd3a7"
                        font.bold: true
                        font.pixelSize: 14
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "Built with Qt 6"
                        color: "#8495aa"
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
