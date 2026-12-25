import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property int selectedRow: -1
    property string selectedPath: ""
    property string selectedName: ""

    function clearSelection() {
        selectedRow = -1
        selectedPath = ""
        selectedName = ""
    }

    function choose(row, name, path) {
        selectedRow = row
        selectedPath = path
        selectedName = name
    }

    Component.onCompleted: fileManager.goHome()

    Shortcut {
        sequence: "Ctrl+Shift+N"
        onActivated: newFolderDialog.open()
    }
    Shortcut {
        sequence: "Ctrl+C"
        onActivated: if (root.selectedRow >= 0) fileManager.copyItem(root.selectedRow)
    }
    Shortcut {
        sequence: "Ctrl+X"
        onActivated: if (root.selectedRow >= 0) fileManager.cutItem(root.selectedRow)
    }
    Shortcut {
        sequence: "Ctrl+V"
        onActivated: if (fileManager.clipboardHasItem) fileManager.paste()
    }
    Shortcut {
        sequence: "Delete"
        onActivated: {
            if (root.selectedRow < 0)
                return
            if (fileManager.isTrash)
                permanentDeleteDialog.open()
            else
                trashDialog.open()
        }
    }
    Shortcut {
        sequence: "Alt+Up"
        onActivated: fileManager.goUp()
    }
    Shortcut {
        sequence: "Ctrl+L"
        onActivated: {
            pathField.forceActiveFocus()
            pathField.selectAll()
        }
    }

    Connections {
        target: fileManager
        function onCurrentPathChanged() { root.clearSelection() }
        function onCountChanged() {
            // Model resets can change row ordering, so never keep a stale row index.
            root.clearSelection()
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // App header
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 66
            color: "#ffffff"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                spacing: 11

                Rectangle {
                    width: 40
                    height: 40
                    radius: 12
                    color: "#e5f2eb"
                    border.color: "#cde4d8"
                    Label {
                        anchors.centerIn: parent
                        text: "▤"
                        color: "#278b68"
                        font.pixelSize: 22
                        font.bold: true
                    }
                }

                ColumnLayout {
                    spacing: 1
                    Label {
                        text: "ST Files"
                        color: "#20323c"
                        font.pixelSize: 19
                        font.bold: true
                    }
                    Label {
                        text: "Your files, organized your way."
                        color: "#84929a"
                        font.pixelSize: 9
                    }
                }

                Item { Layout.fillWidth: true }

                ToolButton {
                    text: "↻"
                    font.pixelSize: 19
                    ToolTip.text: "Refresh"
                    onClicked: fileManager.refresh()
                }

                ToolButton {
                    text: "Hidden"
                    checkable: true
                    checked: fileManager.showHidden
                    font.pixelSize: 10
                    onClicked: fileManager.showHidden = checked
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#e7edef"
        }

        // Address and search row
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            Layout.leftMargin: 14
            Layout.rightMargin: 14
            spacing: 6

            ToolButton {
                text: "⌂"
                font.pixelSize: 18
                ToolTip.text: "Home"
                onClicked: fileManager.goHome()
            }

            ToolButton {
                text: "↑"
                font.pixelSize: 17
                enabled: fileManager.canGoUp
                ToolTip.text: "Up one level"
                onClicked: fileManager.goUp()
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                radius: 10
                color: "#f2f6f7"
                border.color: pathField.activeFocus ? "#9bcdb8" : "#e0e8eb"

                TextField {
                    id: pathField
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    text: fileManager.currentPath
                    placeholderText: "Folder path"
                    color: "#344650"
                    font.pixelSize: 10
                    selectByMouse: true
                    verticalAlignment: TextInput.AlignVCenter
                    background: Item {}
                    onAccepted: fileManager.navigate(text)
                }
            }

            Rectangle {
                Layout.preferredWidth: 205
                Layout.preferredHeight: 36
                radius: 10
                color: "#f2f6f7"
                border.color: searchField.activeFocus ? "#9bcdb8" : "#e0e8eb"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 8
                    spacing: 5
                    Label {
                        text: "⌕"
                        color: "#829198"
                        font.pixelSize: 18
                    }
                    TextField {
                        id: searchField
                        Layout.fillWidth: true
                        placeholderText: "Search this folder"
                        text: fileManager.searchQuery
                        color: "#344650"
                        font.pixelSize: 10
                        background: Item {}
                        onTextChanged: fileManager.searchQuery = text
                    }
                }
            }
        }

        // File operation bar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 47
            color: "#f8fafb"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 6

                Button {
                    text: "+ New folder"
                    visible: !fileManager.isTrash
                    font.pixelSize: 10
                    onClicked: newFolderDialog.open()
                }
                Button {
                    text: "Rename"
                    visible: !fileManager.isTrash
                    enabled: root.selectedRow >= 0
                    font.pixelSize: 10
                    onClicked: {
                        renameField.text = root.selectedName
                        renameDialog.open()
                    }
                }
                Button {
                    text: "Copy"
                    visible: !fileManager.isTrash
                    enabled: root.selectedRow >= 0
                    font.pixelSize: 10
                    onClicked: fileManager.copyItem(root.selectedRow)
                }
                Button {
                    text: "Cut"
                    visible: !fileManager.isTrash
                    enabled: root.selectedRow >= 0
                    font.pixelSize: 10
                    onClicked: fileManager.cutItem(root.selectedRow)
                }
                Button {
                    text: "Paste"
                    visible: !fileManager.isTrash
                    enabled: fileManager.clipboardHasItem
                    font.pixelSize: 10
                    onClicked: fileManager.paste()
                }
                Button {
                    text: "Move to Trash"
                    visible: !fileManager.isTrash
                    enabled: root.selectedRow >= 0
                    font.pixelSize: 10
                    onClicked: trashDialog.open()
                }
                Button {
                    text: "Restore"
                    visible: fileManager.isTrash
                    enabled: root.selectedRow >= 0
                    font.pixelSize: 10
                    onClicked: fileManager.restoreItem(root.selectedRow)
                }
                Button {
                    text: "Delete permanently"
                    visible: fileManager.isTrash
                    enabled: root.selectedRow >= 0
                    font.pixelSize: 10
                    onClicked: permanentDeleteDialog.open()
                }
                Button {
                    text: "Empty Trash"
                    visible: fileManager.isTrash
                    enabled: fileManager.count > 0
                    font.pixelSize: 10
                    onClicked: emptyTrashDialog.open()
                }

                Item { Layout.fillWidth: true }

                Label {
                    text: fileManager.clipboardHasItem
                          ? fileManager.clipboardAction + " ready"
                          : fileManager.count + " items"
                    color: "#73848d"
                    font.pixelSize: 9
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#e7edef"
        }

        // Main file browser area
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Rectangle {
                Layout.preferredWidth: 166
                Layout.fillHeight: true
                color: "#f7f9fa"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.topMargin: 14
                    anchors.bottomMargin: 14
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 4

                    Label {
                        text: "FAVORITES"
                        color: "#92a0a6"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                        leftPadding: 9
                        bottomPadding: 5
                    }

                    Repeater {
                        model: [
                            { label: "Home", place: "Home", glyph: "⌂" },
                            { label: "Desktop", place: "Desktop", glyph: "▦" },
                            { label: "Documents", place: "Documents", glyph: "▤" },
                            { label: "Downloads", place: "Downloads", glyph: "↓" },
                            { label: "Pictures", place: "Pictures", glyph: "▧" },
                            { label: "Music", place: "Music", glyph: "♫" },
                            { label: "Videos", place: "Videos", glyph: "▶" },
                            { label: "Trash", place: "Trash", glyph: "⌫" }
                        ]

                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 35
                            radius: 8
                            color: fileManager.currentPath === fileManager.standardPath(modelData.place)
                                   ? "#e3f1ea" : placeMouse.containsMouse ? "#edf2f4" : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 9
                                anchors.rightMargin: 7
                                spacing: 9
                                Label {
                                    text: modelData.glyph
                                    color: "#458e70"
                                    font.pixelSize: 15
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.label
                                    color: "#40535d"
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: placeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: fileManager.navigate(fileManager.standardPath(modelData.place))
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#e3e9ec"
                        Layout.topMargin: 8
                        Layout.bottomMargin: 8
                    }

                    Label {
                        text: "LOCATION"
                        color: "#92a0a6"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1
                        leftPadding: 9
                        bottomPadding: 5
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 35
                        radius: 8
                        color: root.selectedPath === "/" ? "#e3f1ea" : rootMouse.containsMouse ? "#edf2f4" : "transparent"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 9
                            spacing: 9
                            Label { text: "◫"; color: "#458e70"; font.pixelSize: 15 }
                            Label { text: "File system"; color: "#40535d"; font.pixelSize: 10 }
                        }
                        MouseArea {
                            id: rootMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: fileManager.navigate("/")
                        }
                    }

                    Item { Layout.fillHeight: true }

                    Label {
                        Layout.fillWidth: true
                        text: "ST FILES  ·  PREVIEW"
                        color: "#9aa7ad"
                        font.pixelSize: 8
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                color: "#e5ebee"
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    color: "#ffffff"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 8

                        Label {
                            Layout.fillWidth: true
                            text: "NAME"
                            color: "#94a1a7"
                            font.pixelSize: 8
                            font.bold: true
                            font.letterSpacing: 0.8
                        }
                        Label {
                            Layout.preferredWidth: 96
                            text: "TYPE"
                            color: "#94a1a7"
                            font.pixelSize: 8
                            font.bold: true
                        }
                        Label {
                            Layout.preferredWidth: 128
                            text: "MODIFIED"
                            color: "#94a1a7"
                            font.pixelSize: 8
                            font.bold: true
                        }
                        Label {
                            Layout.preferredWidth: 68
                            horizontalAlignment: Text.AlignRight
                            text: "SIZE"
                            color: "#94a1a7"
                            font.pixelSize: 8
                            font.bold: true
                        }
                    }
                }

                ListView {
                    id: entriesView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: fileManager
                    spacing: 1

                    delegate: Rectangle {
                        width: entriesView.width
                        height: 48
                        radius: 7
                        color: root.selectedPath === path
                               ? "#e4f2eb" : entryMouse.containsMouse ? "#f5f8f8" : "#ffffff"
                        border.color: root.selectedPath === path ? "#c4e0d3" : "transparent"

                        MouseArea {
                            id: entryMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.choose(index, name, path)
                            onDoubleClicked: fileManager.openItem(index)
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 13
                            anchors.rightMargin: 13
                            spacing: 8

                            Rectangle {
                                width: 31
                                height: 31
                                radius: 9
                                color: isDir ? "#e5f2eb" : "#f0f4f6"
                                Label {
                                    anchors.centerIn: parent
                                    text: icon
                                    color: isDir ? "#398b68" : "#71838d"
                                    font.pixelSize: 16
                                    font.bold: true
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: name
                                color: "#2c3f49"
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }

                            Label {
                                Layout.preferredWidth: 96
                                text: type
                                color: "#7d8b92"
                                font.pixelSize: 9
                                elide: Text.ElideRight
                            }

                            Label {
                                Layout.preferredWidth: 128
                                text: modified
                                color: "#89969c"
                                font.pixelSize: 8
                            }

                            Label {
                                Layout.preferredWidth: 68
                                text: size
                                color: "#71818a"
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }

                    Label {
                        anchors.centerIn: parent
                        visible: fileManager.count === 0
                        text: fileManager.searchQuery.length > 0
                              ? "No matching items" : "This folder is empty"
                        color: "#9aa7ad"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // Status / error row
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 28
            color: "#fbfcfc"
            border.color: "#e7edef"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 13
                anchors.rightMargin: 13
                Label {
                    Layout.fillWidth: true
                    text: fileManager.errorMessage.length > 0
                          ? fileManager.errorMessage : fileManager.statusMessage
                    color: fileManager.errorMessage.length > 0 ? "#bf5a5a" : "#829099"
                    font.pixelSize: 9
                    elide: Text.ElideRight
                }
                Label {
                    text: fileManager.count + " items"
                    color: "#9aa7ad"
                    font.pixelSize: 9
                }
            }
        }
    }

    Dialog {
        id: newFolderDialog
        title: "Create new folder"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        contentItem: TextField {
            id: newFolderField
            width: 280
            placeholderText: "Folder name"
            onAccepted: newFolderDialog.accept()
        }
        onOpened: {
            newFolderField.text = ""
            newFolderField.forceActiveFocus()
        }
        onAccepted: fileManager.createFolder(newFolderField.text)
    }

    Dialog {
        id: renameDialog
        title: "Rename item"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        contentItem: TextField {
            id: renameField
            width: 280
            placeholderText: "New name"
            onAccepted: renameDialog.accept()
        }
        onOpened: renameField.forceActiveFocus()
        onAccepted: fileManager.renameItem(root.selectedRow, renameField.text)
    }

    Dialog {
        id: permanentDeleteDialog
        title: "Delete permanently?"
        modal: true
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        Label {
            text: "Permanently delete “" + root.selectedName + "”? This cannot be undone."
            wrapMode: Text.WordWrap
        }
        onAccepted: fileManager.deletePermanently(root.selectedRow)
    }

    Dialog {
        id: emptyTrashDialog
        title: "Empty Trash?"
        modal: true
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        Label {
            text: "Permanently delete every item currently in Trash? This cannot be undone."
            wrapMode: Text.WordWrap
        }
        onAccepted: fileManager.emptyTrash()
    }

    Dialog {
        id: trashDialog
        title: "Move to Trash?"
        modal: true
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        Label {
            text: "Move “" + root.selectedName + "” to Trash? You can restore it later from the system Trash."
            wrapMode: Text.WordWrap
        }
        onAccepted: fileManager.moveToTrash(root.selectedRow)
    }
}
