import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var selectedPaths: []
    property string selectedPath: ""
    property string selectedName: ""
    property int selectionAnchor: -1
    property string viewMode: "List"
    property bool showPreview: true
    property var folderTabs: [fileManager.homePath]
    property int activeTabIndex: 0
    property var selectedDetails: root.selectedPath.length > 0
                                  ? fileManager.detailsForPath(root.selectedPath) : ({})

    function isSelected(path) {
        return selectedPaths.indexOf(path) >= 0
    }

    function clearSelection() {
        selectedPaths = []
        selectedPath = ""
        selectedName = ""
        selectionAnchor = -1
    }

    function selectEntry(row, name, path, modifiers) {
        if ((modifiers & Qt.ControlModifier) !== 0) {
            var next = selectedPaths.slice(0)
            var found = next.indexOf(path)
            if (found >= 0)
                next.splice(found, 1)
            else
                next.push(path)
            selectedPaths = next
            selectionAnchor = row
            if (next.length > 0) {
                selectedPath = found >= 0 ? next[next.length - 1] : path
                selectedName = selectedPath.split("/").pop()
            } else {
                selectedPath = ""
                selectedName = ""
            }
        } else if ((modifiers & Qt.ShiftModifier) !== 0 && selectionAnchor >= 0) {
            var range = []
            var first = Math.min(selectionAnchor, row)
            var last = Math.max(selectionAnchor, row)
            for (var i = first; i <= last; ++i) {
                var itemPath = fileManager.pathAt(i)
                if (itemPath.length > 0)
                    range.push(itemPath)
            }
            selectedPaths = range
            selectedPath = path
            selectedName = name
        } else {
            selectedPaths = [path]
            selectedPath = path
            selectedName = name
            selectionAnchor = row
        }
    }

    function selectAll() {
        var all = []
        for (var i = 0; i < fileManager.count; ++i) {
            var path = fileManager.pathAt(i)
            if (path.length > 0)
                all.push(path)
        }
        selectedPaths = all
        if (all.length > 0) {
            selectedPath = all[0]
            selectedName = all[0].split("/").pop()
        }
    }

    function syncTabPath() {
        var updated = folderTabs.slice(0)
        if (activeTabIndex >= 0 && activeTabIndex < updated.length) {
            updated[activeTabIndex] = fileManager.currentPath
            folderTabs = updated
        }
    }

    function addTab() {
        var updated = folderTabs.slice(0)
        updated.push(fileManager.currentPath)
        folderTabs = updated
        activeTabIndex = updated.length - 1
        clearSelection()
    }

    function activateTab(index) {
        if (index < 0 || index >= folderTabs.length)
            return
        activeTabIndex = index
        fileManager.navigate(folderTabs[index])
        clearSelection()
    }

    function closeTab(index) {
        if (folderTabs.length <= 1)
            return
        var updated = folderTabs.slice(0)
        updated.splice(index, 1)
        if (index < activeTabIndex)
            activeTabIndex--
        else if (index === activeTabIndex)
            activeTabIndex = Math.min(index, updated.length - 1)
        folderTabs = updated
        fileManager.navigate(folderTabs[activeTabIndex])
        clearSelection()
    }

    function displayPath(path) {
        if (path === "st-trash:///")
            return "Trash"
        if (path === "/")
            return "File System"
        var parts = path.split("/")
        return parts.length > 0 ? parts[parts.length - 1] : path
    }

    function copySelection() {
        if (selectedPaths.length > 0)
            fileManager.copyPaths(selectedPaths)
    }

    function cutSelection() {
        if (selectedPaths.length > 0)
            fileManager.cutPaths(selectedPaths)
    }

    function trashSelection() {
        if (selectedPaths.length > 0)
            trashDialog.open()
    }

    Component.onCompleted: fileManager.goHome()

    Connections {
        target: fileManager
        function onCurrentPathChanged() {
            root.syncTabPath()
            pathField.text = fileManager.isTrash ? "Trash" : fileManager.currentPath
            root.clearSelection()
        }
        function onSearchQueryChanged() {
            if (searchField.text !== fileManager.searchQuery)
                searchField.text = fileManager.searchQuery
        }
        function onCountChanged() {
            // A model reset can change row ordering; clear any stale row selection.
            root.clearSelection()
        }
    }

    Shortcut {
        sequence: "Ctrl+Shift+N"
        onActivated: if (!fileManager.isTrash) newFolderDialog.open()
    }
    Shortcut {
        sequence: "Ctrl+Shift+T"
        onActivated: root.addTab()
    }
    Shortcut {
        sequence: "Ctrl+C"
        onActivated: root.copySelection()
    }
    Shortcut {
        sequence: "Ctrl+X"
        onActivated: root.cutSelection()
    }
    Shortcut {
        sequence: "Ctrl+V"
        onActivated: if (fileManager.clipboardHasItem && !fileManager.isTrash) fileManager.paste()
    }
    Shortcut {
        sequence: "Ctrl+A"
        onActivated: root.selectAll()
    }
    Shortcut {
        sequence: "Delete"
        onActivated: {
            if (root.selectedPaths.length === 0)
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
    Shortcut {
        sequence: "F5"
        onActivated: fileManager.refresh()
    }

    Menu {
        id: itemMenu
        MenuItem {
            text: "Open"
            onTriggered: fileManager.openPath(root.selectedPath)
        }
        MenuSeparator {}
        MenuItem {
            text: "Copy"
            enabled: !fileManager.isTrash
            onTriggered: root.copySelection()
        }
        MenuItem {
            text: "Cut"
            enabled: !fileManager.isTrash
            onTriggered: root.cutSelection()
        }
        MenuItem {
            text: "Rename"
            enabled: !fileManager.isTrash && root.selectedPaths.length === 1
            onTriggered: {
                renameField.text = root.selectedName
                renameDialog.open()
            }
        }
        MenuItem {
            text: "Move to Trash"
            visible: !fileManager.isTrash
            onTriggered: root.trashSelection()
        }
        MenuItem {
            text: "Restore"
            visible: fileManager.isTrash
            onTriggered: fileManager.restorePaths(root.selectedPaths)
        }
        MenuItem {
            text: "Delete permanently"
            visible: fileManager.isTrash
            onTriggered: permanentDeleteDialog.open()
        }
        MenuSeparator {}
        MenuItem {
            text: "Properties"
            onTriggered: root.showPreview = true
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#ffffff"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // App title and quick actions.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 58
            color: "#ffffff"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 17
                anchors.rightMargin: 14
                spacing: 10

                Rectangle {
                    width: 39
                    height: 39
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
                        font.pixelSize: 18
                        font.bold: true
                    }
                    Label {
                        text: root.selectedPaths.length > 0
                              ? root.selectedPaths.length + " selected"
                              : "File manager"
                        color: "#84929a"
                        font.pixelSize: 9
                    }
                }

                Item { Layout.fillWidth: true }

                ToolButton {
                    text: "↻"
                    font.pixelSize: 18
                    ToolTip.text: "Refresh"
                    onClicked: fileManager.refresh()
                }

                ToolButton {
                    text: "Preview"
                    checkable: true
                    checked: root.showPreview
                    font.pixelSize: 9
                    onClicked: root.showPreview = checked
                }
            }
        }

        // Folder tabs.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 39
            color: "#f0f4f5"
            border.color: "#e3e9ec"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 5

                Repeater {
                    model: root.folderTabs
                    delegate: Rectangle {
                        Layout.preferredWidth: Math.min(190, Math.max(105, (root.width - 90) / Math.max(1, root.folderTabs.length)))
                        Layout.preferredHeight: 29
                        radius: 8
                        color: index === root.activeTabIndex ? "#ffffff" : "#e7edef"
                        border.color: index === root.activeTabIndex ? "#dce5e8" : "transparent"

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.activateTab(index)
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 3
                            spacing: 5
                            Label {
                                Layout.fillWidth: true
                                text: root.displayPath(modelData)
                                color: index === root.activeTabIndex ? "#344650" : "#7c8b93"
                                font.pixelSize: 9
                                elide: Text.ElideRight
                            }
                            ToolButton {
                                Layout.preferredWidth: 22
                                Layout.preferredHeight: 22
                                text: "×"
                                font.pixelSize: 14
                                onClicked: root.closeTab(index)
                            }
                        }
                    }
                }

                ToolButton {
                    text: "+"
                    font.pixelSize: 17
                    ToolTip.text: "New tab"
                    onClicked: root.addTab()
                }

                Item { Layout.fillWidth: true }
            }
        }

        // Navigation, address and search.
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            Layout.leftMargin: 12
            Layout.rightMargin: 12
            spacing: 5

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
                ToolTip.text: "Go up"
                onClicked: fileManager.goUp()
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 35
                radius: 9
                color: "#f3f6f7"
                border.color: pathField.activeFocus ? "#9bcdb8" : "#e0e8eb"

                TextField {
                    id: pathField
                    anchors.fill: parent
                    anchors.leftMargin: 7
                    anchors.rightMargin: 7
                    text: fileManager.isTrash ? "Trash" : fileManager.currentPath
                    placeholderText: "Folder path"
                    color: "#344650"
                    font.pixelSize: 10
                    selectByMouse: true
                    verticalAlignment: TextInput.AlignVCenter
                    background: Item {}
                    onAccepted: fileManager.navigate(text.trim())
                }
            }

            Rectangle {
                Layout.preferredWidth: 190
                Layout.preferredHeight: 35
                radius: 9
                color: "#f3f6f7"
                border.color: searchField.activeFocus ? "#9bcdb8" : "#e0e8eb"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 7
                    spacing: 5
                    Label {
                        text: "⌕"
                        color: "#829198"
                        font.pixelSize: 17
                    }
                    TextField {
                        id: searchField
                        Layout.fillWidth: true
                        placeholderText: "Search here"
                        text: fileManager.searchQuery
                        color: "#344650"
                        font.pixelSize: 10
                        background: Item {}
                        onTextEdited: fileManager.searchQuery = text
                    }
                }
            }

            ToolButton {
                text: "Hidden"
                font.pixelSize: 9
                ToolTip.text: "Show hidden files"
                checkable: true
                checked: fileManager.showHidden
                onClicked: fileManager.showHidden = checked
            }
        }

        // File action toolbar and view controls.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            color: "#f8fafb"
            border.color: "#e7edef"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 4

                Button {
                    text: "+ Folder"
                    visible: !fileManager.isTrash
                    font.pixelSize: 9
                    onClicked: newFolderDialog.open()
                }
                Button {
                    text: "+ File"
                    visible: !fileManager.isTrash
                    font.pixelSize: 9
                    onClicked: newFileDialog.open()
                }
                Button {
                    text: "Rename"
                    visible: !fileManager.isTrash
                    enabled: root.selectedPaths.length === 1
                    font.pixelSize: 9
                    onClicked: {
                        renameField.text = root.selectedName
                        renameDialog.open()
                    }
                }
                Button {
                    text: "Copy"
                    visible: !fileManager.isTrash
                    enabled: root.selectedPaths.length > 0
                    font.pixelSize: 9
                    onClicked: root.copySelection()
                }
                Button {
                    text: "Cut"
                    visible: !fileManager.isTrash
                    enabled: root.selectedPaths.length > 0
                    font.pixelSize: 9
                    onClicked: root.cutSelection()
                }
                Button {
                    text: "Paste"
                    visible: !fileManager.isTrash
                    enabled: fileManager.clipboardHasItem
                    font.pixelSize: 9
                    onClicked: fileManager.paste()
                }
                Button {
                    text: "Trash"
                    visible: !fileManager.isTrash
                    enabled: root.selectedPaths.length > 0
                    font.pixelSize: 9
                    onClicked: root.trashSelection()
                }
                Button {
                    text: "Restore"
                    visible: fileManager.isTrash
                    enabled: root.selectedPaths.length > 0
                    font.pixelSize: 9
                    onClicked: fileManager.restorePaths(root.selectedPaths)
                }
                Button {
                    text: "Delete"
                    visible: fileManager.isTrash
                    enabled: root.selectedPaths.length > 0
                    font.pixelSize: 9
                    onClicked: permanentDeleteDialog.open()
                }
                Button {
                    text: "Empty Trash"
                    visible: fileManager.isTrash
                    enabled: fileManager.count > 0
                    font.pixelSize: 9
                    onClicked: emptyTrashDialog.open()
                }

                Item { Layout.fillWidth: true }

                ComboBox {
                    id: sortBox
                    Layout.preferredWidth: 104
                    model: ["Name", "Modified", "Size"]
                    currentIndex: fileManager.sortMode === "Modified" ? 1 : fileManager.sortMode === "Size" ? 2 : 0
                    font.pixelSize: 9
                    onActivated: fileManager.sortMode = currentText
                }

                ToolButton {
                    text: "☷"
                    checkable: true
                    checked: root.viewMode === "List"
                    ToolTip.text: "List view"
                    onClicked: root.viewMode = "List"
                }
                ToolButton {
                    text: "▦"
                    checkable: true
                    checked: root.viewMode === "Grid"
                    ToolTip.text: "Icon view"
                    onClicked: root.viewMode = "Grid"
                }
            }
        }

        // Main browser: locations, items and preview.
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Rectangle {
                Layout.preferredWidth: 160
                Layout.fillHeight: true
                color: "#f7f9fa"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.topMargin: 12
                    anchors.bottomMargin: 10
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9
                    spacing: 3

                    Label {
                        text: "FAVORITES"
                        color: "#92a0a6"
                        font.pixelSize: 8
                        font.bold: true
                        font.letterSpacing: 1
                        leftPadding: 8
                        bottomPadding: 4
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
                            Layout.preferredHeight: 31
                            radius: 7
                            color: fileManager.currentPath === fileManager.standardPath(modelData.place)
                                   ? "#e3f1ea" : placeMouse.containsMouse ? "#edf2f4" : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 6
                                spacing: 8
                                Label {
                                    text: modelData.glyph
                                    color: "#458e70"
                                    font.pixelSize: 14
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.label
                                    color: "#40535d"
                                    font.pixelSize: 9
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
                        Layout.topMargin: 7
                        Layout.bottomMargin: 7
                    }

                    Label {
                        text: "DEVICES"
                        color: "#92a0a6"
                        font.pixelSize: 8
                        font.bold: true
                        font.letterSpacing: 1
                        leftPadding: 8
                        bottomPadding: 4
                    }

                    Repeater {
                        model: fileManager.storageVolumes
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 42
                            radius: 7
                            color: fileManager.currentPath === modelData.path
                                   ? "#e3f1ea" : volumeMouse.containsMouse ? "#edf2f4" : "transparent"

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 6
                                anchors.topMargin: 4
                                anchors.bottomMargin: 4
                                spacing: 1
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6
                                    Label {
                                        text: "▣"
                                        color: "#5b91a6"
                                        font.pixelSize: 13
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        color: "#40535d"
                                        font.pixelSize: 9
                                        elide: Text.ElideRight
                                    }
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.free + " free"
                                    color: "#87949a"
                                    font.pixelSize: 8
                                    leftPadding: 20
                                }
                            }

                            MouseArea {
                                id: volumeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: fileManager.navigate(modelData.path)
                            }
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

            // Files list or icon grid.
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                ListView {
                    id: entriesView
                    anchors.fill: parent
                    anchors.margins: 5
                    clip: true
                    model: fileManager
                    spacing: 1
                    visible: root.viewMode === "List"

                    delegate: Rectangle {
                        width: entriesView.width
                        height: 45
                        radius: 7
                        color: root.isSelected(path)
                               ? "#e4f2eb" : entryMouse.containsMouse ? "#f5f8f8" : "#ffffff"
                        border.color: root.isSelected(path) ? "#c4e0d3" : "transparent"

                        MouseArea {
                            id: entryMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: function(mouse) {
                                if (mouse.button === Qt.RightButton) {
                                    if (!root.isSelected(path))
                                        root.selectEntry(index, name, path, Qt.NoModifier)
                                    itemMenu.popup()
                                } else {
                                    root.selectEntry(index, name, path, mouse.modifiers)
                                }
                            }
                            onDoubleClicked: fileManager.openPath(path)
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 7

                            Rectangle {
                                width: 29
                                height: 29
                                radius: 8
                                color: isDir ? "#e5f2eb" : "#f0f4f6"
                                Label {
                                    anchors.centerIn: parent
                                    text: icon
                                    color: isDir ? "#398b68" : "#71838d"
                                    font.pixelSize: 15
                                    font.bold: true
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: name
                                color: "#2c3f49"
                                font.pixelSize: 9
                                elide: Text.ElideRight
                            }
                            Label {
                                Layout.preferredWidth: 76
                                text: type
                                color: "#7d8b92"
                                font.pixelSize: 8
                                elide: Text.ElideRight
                            }
                            Label {
                                Layout.preferredWidth: 112
                                text: modified
                                color: "#89969c"
                                font.pixelSize: 8
                            }
                            Label {
                                Layout.preferredWidth: 58
                                text: size
                                color: "#71818a"
                                font.pixelSize: 8
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }

                GridView {
                    id: gridView
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    model: fileManager
                    visible: root.viewMode === "Grid"
                    cellWidth: 112
                    cellHeight: 112

                    delegate: Rectangle {
                        width: gridView.cellWidth - 8
                        height: gridView.cellHeight - 8
                        radius: 11
                        color: root.isSelected(path)
                               ? "#e4f2eb" : gridMouse.containsMouse ? "#f5f8f8" : "#ffffff"
                        border.color: root.isSelected(path) ? "#c4e0d3" : "#e5ecef"

                        MouseArea {
                            id: gridMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: function(mouse) {
                                if (mouse.button === Qt.RightButton) {
                                    if (!root.isSelected(path))
                                        root.selectEntry(index, name, path, Qt.NoModifier)
                                    itemMenu.popup()
                                } else {
                                    root.selectEntry(index, name, path, mouse.modifiers)
                                }
                            }
                            onDoubleClicked: fileManager.openPath(path)
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 7
                            spacing: 4
                            Rectangle {
                                Layout.alignment: Qt.AlignHCenter
                                width: 49
                                height: 49
                                radius: 14
                                color: isDir ? "#e5f2eb" : "#f0f4f6"
                                Label {
                                    anchors.centerIn: parent
                                    text: icon
                                    color: isDir ? "#398b68" : "#71838d"
                                    font.pixelSize: 25
                                    font.bold: true
                                }
                            }
                            Label {
                                Layout.fillWidth: true
                                text: name
                                color: "#2c3f49"
                                font.pixelSize: 9
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideMiddle
                            }
                            Label {
                                Layout.fillWidth: true
                                text: isDir ? "Folder" : size
                                color: "#87949a"
                                font.pixelSize: 8
                                horizontalAlignment: Text.AlignHCenter
                            }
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

            // Preview and file details panel.
            Rectangle {
                visible: root.showPreview
                Layout.preferredWidth: 232
                Layout.fillHeight: true
                color: "#f7f9fa"
                border.color: "#e5ebee"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 9

                    RowLayout {
                        Layout.fillWidth: true
                        Label {
                            text: "PREVIEW"
                            color: "#8a989e"
                            font.pixelSize: 8
                            font.bold: true
                            font.letterSpacing: 1
                        }
                        Item { Layout.fillWidth: true }
                        ToolButton {
                            text: "×"
                            font.pixelSize: 15
                            onClicked: root.showPreview = false
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 142
                        radius: 12
                        color: "#edf2f3"
                        border.color: "#e1e8eb"

                        Image {
                            anchors.fill: parent
                            anchors.margins: 5
                            visible: root.selectedPath.length > 0
                                     && fileManager.previewKind(root.selectedPath) === "image"
                            source: root.selectedPath.length > 0
                                    ? fileManager.localFileUrl(root.selectedPath) : ""
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            cache: false
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 6
                            visible: root.selectedPath.length === 0
                                     || fileManager.previewKind(root.selectedPath) !== "image"

                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.selectedPath.length === 0 ? "▧" :
                                      fileManager.previewKind(root.selectedPath) === "folder" ? "▰" :
                                      fileManager.previewKind(root.selectedPath) === "pdf" ? "PDF" :
                                      fileManager.previewKind(root.selectedPath) === "video" ? "▶" :
                                      fileManager.previewKind(root.selectedPath) === "audio" ? "♫" : "▤"
                                color: "#7d9a8b"
                                font.pixelSize: 30
                                font.bold: true
                            }
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.selectedPath.length === 0 ? "Select an item" :
                                      fileManager.previewKind(root.selectedPath) === "text" ? "Text preview below" :
                                      fileManager.previewKind(root.selectedPath) === "pdf" ? "PDF document" :
                                      fileManager.previewKind(root.selectedPath) === "video" ? "Video file" :
                                      fileManager.previewKind(root.selectedPath) === "audio" ? "Audio file" :
                                      fileManager.previewKind(root.selectedPath) === "folder" ? "Folder" : "No preview"
                                color: "#8a989e"
                                font.pixelSize: 8
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.selectedName
                        color: "#273a44"
                        font.pixelSize: 12
                        font.bold: true
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.selectedDetails.type || ""
                        color: "#7e8d94"
                        font.pixelSize: 9
                    }

                    TextArea {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        visible: root.selectedPath.length > 0
                                 && fileManager.previewKind(root.selectedPath) === "text"
                        readOnly: true
                        selectByMouse: true
                        wrapMode: TextEdit.NoWrap
                        color: "#53636b"
                        font.family: "monospace"
                        font.pixelSize: 8
                        text: root.selectedPath.length > 0
                              ? fileManager.readTextFile(root.selectedPath) : ""
                        background: Rectangle {
                            color: "#ffffff"
                            radius: 8
                            border.color: "#e2e9ec"
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        rowSpacing: 7
                        columnSpacing: 5
                        visible: root.selectedPath.length > 0
                                 && fileManager.previewKind(root.selectedPath) !== "text"

                        Label { text: "Size"; color: "#89969c"; font.pixelSize: 8 }
                        Label {
                            Layout.fillWidth: true
                            text: root.selectedDetails.size || ""
                            color: "#52636c"
                            font.pixelSize: 8
                            elide: Text.ElideRight
                        }
                        Label { text: "Modified"; color: "#89969c"; font.pixelSize: 8 }
                        Label {
                            Layout.fillWidth: true
                            text: root.selectedDetails.modified || ""
                            color: "#52636c"
                            font.pixelSize: 8
                            elide: Text.ElideRight
                        }
                        Label { text: "Readable"; color: "#89969c"; font.pixelSize: 8 }
                        Label {
                            text: root.selectedDetails.readable ? "Yes" : "No"
                            color: "#52636c"
                            font.pixelSize: 8
                        }
                        Label { text: "Writable"; color: "#89969c"; font.pixelSize: 8 }
                        Label {
                            text: root.selectedDetails.writable ? "Yes" : "No"
                            color: "#52636c"
                            font.pixelSize: 8
                        }
                    }

                    Button {
                        Layout.fillWidth: true
                        visible: root.selectedPath.length > 0
                                 && ["pdf", "video", "audio", "other"].indexOf(fileManager.previewKind(root.selectedPath)) >= 0
                        text: "Open with default app"
                        font.pixelSize: 9
                        onClicked: fileManager.openPath(root.selectedPath)
                    }

                    Item { Layout.fillHeight: true }

                    Label {
                        Layout.fillWidth: true
                        text: root.selectedPaths.length > 1
                              ? root.selectedPaths.length + " items selected"
                              : fileManager.count + " items in this folder"
                        color: "#89969c"
                        font.pixelSize: 8
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        // Bottom status bar.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 27
            color: "#fbfcfc"
            border.color: "#e7edef"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12

                Label {
                    Layout.fillWidth: true
                    text: fileManager.errorMessage.length > 0
                          ? fileManager.errorMessage : fileManager.statusMessage
                    color: fileManager.errorMessage.length > 0 ? "#bf5a5a" : "#829099"
                    font.pixelSize: 8
                    elide: Text.ElideRight
                }
                Label {
                    text: fileManager.clipboardHasItem
                          ? fileManager.clipboardAction + " clipboard"
                          : fileManager.count + " items"
                    color: "#87949a"
                    font.pixelSize: 8
                }
            }
        }
    }

    Dialog {
        id: newFolderDialog
        title: "Create folder"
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
        id: newFileDialog
        title: "Create text file"
        modal: true
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        contentItem: TextField {
            id: newFileField
            width: 280
            placeholderText: "File name, e.g. notes.txt"
            onAccepted: newFileDialog.accept()
        }
        onOpened: {
            newFileField.text = ""
            newFileField.forceActiveFocus()
        }
        onAccepted: fileManager.createTextFile(newFileField.text)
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
        onAccepted: {
            if (root.selectedPaths.length === 1)
                fileManager.renamePath(root.selectedPaths[0], renameField.text)
        }
    }

    Dialog {
        id: trashDialog
        title: "Move selected items to Trash?"
        modal: true
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        Label {
            text: "Move " + root.selectedPaths.length + " selected item(s) to Trash? You can restore them later."
            wrapMode: Text.WordWrap
        }
        onAccepted: fileManager.movePathsToTrash(root.selectedPaths)
    }

    Dialog {
        id: permanentDeleteDialog
        title: "Delete permanently?"
        modal: true
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        Label {
            text: "Permanently delete " + root.selectedPaths.length + " selected item(s)? This cannot be undone."
            wrapMode: Text.WordWrap
        }
        onAccepted: fileManager.deletePathsPermanently(root.selectedPaths)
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
}
