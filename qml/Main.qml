import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.settings 1.1

ApplicationWindow {
    id: window

    visible: true
    visibility: Window.FullScreen
    width: 1100
    height: 700
    minimumWidth: 800
    minimumHeight: 520
    title: "ST OS"
    color: "#f4f7f9"

    Shortcut {
        sequence: "F11"
        onActivated: window.visibility =
            window.visibility === Window.FullScreen ? Window.Windowed : Window.FullScreen
    }

    property bool startMenuOpen: false
    property bool desktopContextOpen: false
    property real contextMenuX: 24
    property real contextMenuY: 60
    property string desktopCreateType: "folder"
    property string launcherSearch: ""
    property string launcherCategory: "All"
    property string storeSearch: ""
    property string storeCategory: "All"
    property string selectedStoreApp: "ST Notes"
    property string storeNotice: "Select an app to see its details."
    property var storeLibrary: []
    property var storeCatalog: [
        { name: "ST Notes", category: "Productivity", description: "A lightweight space for notes, quick ideas and everyday writing.", version: "0.1.0 preview", publisher: "ST Studio", glyph: "N", tint: "#4b9b79" },
        { name: "ST Calculator", category: "Utilities", description: "A clean calculator for everyday arithmetic and quick conversions.", version: "Planned", publisher: "ST Studio", glyph: "÷", tint: "#668fd0" },
        { name: "ST Music", category: "Multimedia", description: "A simple music library and local audio player concept.", version: "Planned", publisher: "ST Studio", glyph: "♫", tint: "#bd83bd" },
        { name: "ST Photos", category: "Multimedia", description: "Browse, organize and preview your image collection.", version: "Planned", publisher: "ST Studio", glyph: "▧", tint: "#d39a61" },
        { name: "ST Browser", category: "Internet", description: "A Safari-inspired web browser powered by Qt WebEngine.", version: "0.1.0 preview", publisher: "ST Studio", glyph: "◎", tint: "#5a9eb0" },
        { name: "ST DevTools", category: "Development", description: "A future toolkit for building and testing ST applications.", version: "Planned", publisher: "ST Studio", glyph: "</>", tint: "#7d83bb" }
    ]
    property var launcherApps: [
        { name: "Files", glyph: "▤", description: "Browse your folders", category: "System", tint: "#5b9fd2" },
        { name: "Disk Management", glyph: "▰", description: "Inspect disks and partitions", category: "System", tint: "#4386aa" },
        { name: "ST Terminal", glyph: ">_", description: "Command line for ST OS", category: "System", tint: "#238b68" },
        { name: "ST Settings", glyph: "⚙", description: "Personalize your system", category: "System", tint: "#8971c5" },
        { name: "ST Store", glyph: "▣", description: "Discover ST applications", category: "Utilities", tint: "#278b68" },
        { name: "ST Browser", glyph: "◎", description: "Browse the web with ST", category: "Internet", tint: "#5a9eb0" },
        { name: "About ST", glyph: "ST", description: "Version and system details", category: "Utilities", tint: "#d29a48" },
        { name: "ST Calculator", glyph: "÷", description: "Everyday calculations", category: "Utilities", tint: "#668fd0" },
        { name: "ST Text Editor", glyph: "T", description: "Write notes and plain text", category: "Productivity", tint: "#4b9b79" },
        { name: "ST Calendar", glyph: "▦", description: "Calendar and date overview", category: "Productivity", tint: "#d18b42" },
        { name: "ST Clock", glyph: "◷", description: "Clock and time tools", category: "Utilities", tint: "#668fd0" },
        { name: "ST PDF", glyph: "PDF", description: "PDF document workspace", category: "Productivity", tint: "#c75d62" },
        { name: "ST Archive", glyph: "▱", description: "Compressed file workspace", category: "Utilities", tint: "#9b85bd" },
        { name: "ST Photos", glyph: "▧", description: "Browse image collections", category: "Multimedia", tint: "#d39a61" },
        { name: "ST Music", glyph: "♫", description: "Local music library", category: "Multimedia", tint: "#bd83bd" },
        { name: "ST Video", glyph: "▶", description: "Local video library", category: "Multimedia", tint: "#5b9eaa" },
        { name: "ST Screenshot", glyph: "▣", description: "Desktop capture workspace", category: "Utilities", tint: "#5b9fd2" },
        { name: "ST Backup", glyph: "↥", description: "Backup and restore planning", category: "System", tint: "#4b9b79" },
        { name: "ST Recovery", glyph: "⟲", description: "System recovery workspace", category: "System", tint: "#c18a4d" },
        { name: "ST Driver Manager", glyph: "⌘", description: "Hardware driver overview", category: "System", tint: "#4386aa" },
        { name: "ST Startup Manager", glyph: "⏻", description: "Login startup applications", category: "System", tint: "#668fd0" },
        { name: "ST Process Manager", glyph: "▥", description: "Running process workspace", category: "System", tint: "#4386aa" },
        { name: "ST Power Manager", glyph: "ϟ", description: "Power and battery tools", category: "System", tint: "#d18b42" },
        { name: "ST Mail", glyph: "✉", description: "Email workspace", category: "Internet", tint: "#5a9eb0" },
        { name: "ST Network", glyph: "⌁", description: "Network connections", category: "System", tint: "#5a9eb0" },
        { name: "ST Bluetooth", glyph: "ᛒ", description: "Bluetooth devices", category: "System", tint: "#668fd0" },
        { name: "ST Remote Desktop", glyph: "▣", description: "Remote connection workspace", category: "Internet", tint: "#5a9eb0" },
        { name: "ST Update", glyph: "⟳", description: "System update workspace", category: "System", tint: "#4b9b79" },
        { name: "ST AI", glyph: "✳", description: "ST intelligent assistant", category: "Productivity", tint: "#8971c5" },
        { name: "ST Code", glyph: "</>", description: "Developer workspace", category: "Development", tint: "#7d83bb" },
        { name: "ST Clipboard", glyph: "▤", description: "Clipboard workspace", category: "Utilities", tint: "#d18b42" },
        { name: "ST Hardware", glyph: "◈", description: "Hardware information", category: "System", tint: "#4386aa" },
        { name: "ST Recorder", glyph: "●", description: "Audio recording workspace", category: "Multimedia", tint: "#c75d62" },
        { name: "ST Camera", glyph: "◎", description: "Camera workspace", category: "Multimedia", tint: "#5b9eaa" }
    ]
    function appIconSource(name) {
        var key = name.toLowerCase()
        var aliases = {
            "this pc": "this-pc", "home": "files", "files": "files",
            "settings": "settings", "st settings": "settings",
            "terminal": "terminal", "st terminal": "terminal",
            "disk management": "disk", "about st": "about",
            "st store": "store", "st browser": "browser",
            "text editor": "editor", "st text editor": "editor",
            "system monitor": "monitor", "driver manager": "hardware",
            "startup manager": "power", "process manager": "monitor",
            "power manager": "power", "remote desktop": "remote"
        }
        key = aliases[key] || key.replace(/^st /, "")
        var known = ["files","settings","terminal","disk","monitor","browser","calculator","editor","calendar","clock","pdf","archive","photos","music","video","screenshot","backup","recovery","network","bluetooth","update","ai","code","clipboard","hardware","camera","mail","power","remote","store","recorder","this-pc","about"]
        return known.indexOf(key) >= 0 ? "qrc:/qt/qml/STOS/icons/" + key + ".svg" : "qrc:/qt/qml/STOS/icons/monitor.svg"
    }

    function filteredLauncherApps() {
        var result = []
        for (var i = 0; i < launcherApps.length; ++i) {
            var app = launcherApps[i]
            var matchesCategory = launcherCategory === "All" || app.category === launcherCategory
            var q = launcherSearch.trim().toLowerCase()
            var matchesSearch = q.length === 0 || app.name.toLowerCase().indexOf(q) !== -1
                    || app.description.toLowerCase().indexOf(q) !== -1
            if (matchesCategory && matchesSearch)
                result.push(app)
        }
        return result
    }
    function openLauncherApp(name) {
        if (name === "Files") {
            activeApp = "Files"
        } else if (name === "Disk Management") {
            activeApp = "Disk Management"
        } else if (name === "ST Terminal") {
            activeApp = "Terminal"
        } else if (name === "ST Settings") {
            activeApp = "Settings"
        } else if (name === "ST Store") {
            activeApp = "ST Store"
        } else if (name === "ST Browser") {
            activeApp = "ST Browser"
        } else if (name === "About ST") {
            activeApp = "About ST"
        } else {
            activeApp = name
        }
        startMenuOpen = false
        launcherSearch = ""
        launcherCategory = "All"
    }
    function filteredStoreApps() {
        var result = []
        var q = storeSearch.trim().toLowerCase()
        for (var i = 0; i < storeCatalog.length; ++i) {
            var app = storeCatalog[i]
            var matchesCategory = storeCategory === "All" || app.category === storeCategory
            var matchesSearch = q.length === 0 || app.name.toLowerCase().indexOf(q) !== -1
                    || app.description.toLowerCase().indexOf(q) !== -1
                    || app.category.toLowerCase().indexOf(q) !== -1
            if (matchesCategory && matchesSearch)
                result.push(app)
        }
        return result
    }
    function storeAppInfo(name) {
        for (var i = 0; i < storeCatalog.length; ++i) {
            if (storeCatalog[i].name === name)
                return storeCatalog[i]
        }
        return storeCatalog.length > 0 ? storeCatalog[0] : null
    }
    function storeIsSaved(name) {
        return storeLibrary.indexOf(name) !== -1
    }
    function saveStoreApp(name) {
        if (storeIsSaved(name)) {
            storeNotice = name + " is already in your ST Library."
            return
        }
        var updatedLibrary = storeLibrary.slice(0)
        updatedLibrary.push(name)
        storeLibrary = updatedLibrary
        storeNotice = name + " saved to your local ST Library preview."
    }
    function desktopIconItems() {
        var items = [
            { name: "This PC", glyph: "PC", tint: "#6bb8e8", builtin: true },
            { name: "Files", glyph: "▤", tint: "#6bb8e8", builtin: true },
            { name: "Disk Management", glyph: "▰", tint: "#4386aa", builtin: true },
            { name: "Settings", glyph: "⚙", tint: "#8a72c5", builtin: true },
            { name: "Terminal", glyph: ">_", tint: "#79d9aa", builtin: true },
            { name: "ST Store", glyph: "▣", tint: "#278b68", builtin: true },
            { name: "ST Browser", glyph: "◎", tint: "#5a9eb0", builtin: true },
            { name: "About ST", glyph: "ST", tint: "#e8b96b", builtin: true }
        ]
        var custom = fileManager.desktopItems
        for (var i = 0; i < custom.length; ++i)
            items.push({ name: custom[i].name, glyph: custom[i].glyph, tint: custom[i].tint,
                         path: custom[i].path, isDir: custom[i].isDir, builtin: false })
        return items
    }
    function desktopIconPosition(name, index) {
        var positions = {}
        try { positions = JSON.parse(userPreferences.desktopIconPositions || "{}") } catch (e) { positions = {} }
        if (positions[name])
            return positions[name]
        return { x: 34, y: 165 + index * 82 }
    }
    function saveDesktopIconPosition(name, x, y) {
        var positions = {}
        try { positions = JSON.parse(userPreferences.desktopIconPositions || "{}") } catch (e) { positions = {} }
        positions[name] = { x: Math.max(8, Math.round(x)), y: Math.max(52, Math.round(y)) }
        userPreferences.desktopIconPositions = JSON.stringify(positions)
    }
    function createDesktopItem(type) {
        desktopCreateType = type
        desktopNameField.text = type === "folder" ? "New folder" : "New document"
        desktopContextOpen = false
        createDesktopDialog.open()
        desktopNameField.selectAll()
        desktopNameField.forceActiveFocus()
    }
    property string activeApp: ""
    property string settingsPage: "Appearance"
    property string dateFormat: userPreferences.dateFormat
    property bool reduceMotion: userPreferences.reduceMotion
    property bool showIconLabels: userPreferences.showIconLabels
    property int wallpaperDim: userPreferences.wallpaperDim

    Settings {
        id: userPreferences
        category: "Desktop"
        property string themeMode: "light"
        property string accentColor: "#278b68"
        property string fontFamily: "Noto Sans"
        property int fontScale: 100
        property string wallpaperStyle: "Saturn"
        property int dockScale: 100
        property int desktopIconScale: 100
        property bool showTopBar: true
        property bool showClock: true
        property bool showWelcome: true
        property bool showDesktopIcons: true
        property bool showDock: true
        property string dateFormat: "ddd, dd MMM"
        property bool reduceMotion: false
        property bool showIconLabels: true
        property int wallpaperDim: 0
        property string desktopIconPositions: "{}"
    }

    property string themeMode: userPreferences.themeMode
    property string accentColor: userPreferences.accentColor
    property string uiFontFamily: userPreferences.fontFamily
    property int fontScale: userPreferences.fontScale
    property string wallpaperStyle: userPreferences.wallpaperStyle
    property int dockScale: userPreferences.dockScale
    property int desktopIconScale: userPreferences.desktopIconScale
    property bool showTopBar: userPreferences.showTopBar
    property bool showClock: userPreferences.showClock
    property bool showWelcome: userPreferences.showWelcome
    property bool showDesktopIcons: userPreferences.showDesktopIcons
    property bool showDock: userPreferences.showDock
    property bool darkMode: clockText.length >= 0 &&
                            (themeMode === "dark" ||
                             (themeMode === "auto" &&
                              (new Date().getHours() >= 19 || new Date().getHours() < 7)))
    property color uiBackground: darkMode ? "#151d25" : "#f5f8fa"
    property color uiSurface: darkMode ? "#202b35" : "#ffffff"
    property color uiPanel: darkMode ? "#263440" : "#eaf0f4"
    property color uiText: darkMode ? "#edf3f6" : "#1d2b38"
    property color uiMuted: darkMode ? "#a4b4bf" : "#65798b"

    onThemeModeChanged: userPreferences.themeMode = themeMode
    onAccentColorChanged: userPreferences.accentColor = accentColor
    onUiFontFamilyChanged: {
        userPreferences.fontFamily = uiFontFamily
        appLauncher.setApplicationFont(uiFontFamily, fontScale)
    }
    onFontScaleChanged: {
        userPreferences.fontScale = fontScale
        appLauncher.setApplicationFont(uiFontFamily, fontScale)
    }

    Component.onCompleted: appLauncher.setApplicationFont(uiFontFamily, fontScale)
    onWallpaperStyleChanged: userPreferences.wallpaperStyle = wallpaperStyle
    onDockScaleChanged: userPreferences.dockScale = dockScale
    onDesktopIconScaleChanged: userPreferences.desktopIconScale = desktopIconScale
    onShowTopBarChanged: userPreferences.showTopBar = showTopBar
    onShowClockChanged: userPreferences.showClock = showClock
    onShowWelcomeChanged: userPreferences.showWelcome = showWelcome
    onShowDesktopIconsChanged: userPreferences.showDesktopIcons = showDesktopIcons
    onShowDockChanged: userPreferences.showDock = showDock
    onDateFormatChanged: { userPreferences.dateFormat = dateFormat; dateText = Qt.formatDateTime(new Date(), dateFormat) }
    onReduceMotionChanged: userPreferences.reduceMotion = reduceMotion
    onShowIconLabelsChanged: userPreferences.showIconLabels = showIconLabels
    onWallpaperDimChanged: userPreferences.wallpaperDim = wallpaperDim

    function resetDesktopSettings() {
        themeMode = "light"
        accentColor = "#278b68"
        uiFontFamily = "Noto Sans"
        fontScale = 100
        wallpaperStyle = "Saturn"
        dockScale = 100
        desktopIconScale = 100
        showTopBar = true
        showClock = true
        showWelcome = true
        showDesktopIcons = true
        showDock = true
        dateFormat = "ddd, dd MMM"
        reduceMotion = false
        showIconLabels = true
        wallpaperDim = 0
    }

    property string clockText: Qt.formatDateTime(new Date(), "hh:mm")
    property string dateText: Qt.formatDateTime(new Date(), "ddd, dd MMM")

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            window.clockText = Qt.formatDateTime(new Date(), "hh:mm")
            window.dateText = Qt.formatDateTime(new Date(), window.dateFormat)
        }
    }

    Rectangle {
        anchors.fill: parent
        color: window.uiBackground

        STWallpaper {
            anchors.fill: parent
            wallpaperStyle: window.wallpaperStyle
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: window.wallpaperDim / 100
            visible: window.wallpaperDim > 0
            z: 0.1
        }

        Rectangle {
            anchors.fill: parent
            visible: window.darkMode
            color: "#101820"
            opacity: 0.78
            z: 0
        }

        // Desktop right-click surface. It sits above the wallpaper and below desktop icons.
        MouseArea {
            id: desktopContextArea
            anchors.fill: parent
            z: 0
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: function(mouse) {
                if (mouse.button === Qt.RightButton) {
                    window.contextMenuX = Math.max(12, Math.min(mouse.x, parent.width - 232))
                    window.contextMenuY = Math.max(52, Math.min(mouse.y, parent.height - 270))
                    window.desktopContextOpen = true
                } else {
                    window.desktopContextOpen = false
                }
            }
        }

        // ST desktop context menu
        Rectangle {
            id: desktopContextMenu
            visible: window.desktopContextOpen
            x: window.contextMenuX
            y: window.contextMenuY
            width: 220
            height: 250
            radius: 14
            color: "#ffffff"
            border.color: "#d8e2e8"
            z: 100

            Column {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 3

                Label {
                    leftPadding: 10
                    topPadding: 5
                    bottomPadding: 5
                    text: "DESKTOP"
                    color: "#8796a1"
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.1
                }

                Repeater {
                    model: [
                        { title: "Open Terminal", glyph: ">_", target: "Terminal", tint: "#278b68" },
                        { title: "Open Files", glyph: "▤", target: "Files", tint: "#398bc5" },
                        { title: "New folder", glyph: "+", target: "", action: "folder", tint: "#c18a4d" },
                        { title: "New document", glyph: "▤", target: "", action: "document", tint: "#398bc5" },
                        { title: "Desktop Settings", glyph: "⚙", target: "Settings", tint: "#8064bd" }
                    ]

                    delegate: Rectangle {
                        width: parent.width
                        height: 39
                        radius: 9
                        color: contextItemMouse.containsMouse ? "#edf5f2" : "transparent"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            spacing: 11

                            Label {
                                width: 20
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.glyph
                                color: modelData.tint
                                font.pixelSize: 16
                                font.bold: true
                            }
                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.title
                                color: "#263746"
                                font.pixelSize: 11
                            }
                        }

                        MouseArea {
                            id: contextItemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData.action === "folder")
                                    window.createDesktopItem("folder")
                                else if (modelData.action === "document")
                                    window.createDesktopItem("document")
                                else {
                                    window.activeApp = modelData.target
                                    window.desktopContextOpen = false
                                }
                            }
                        }
                    }
                }
            }
        }

        Dialog {
            id: createDesktopDialog
            modal: true
            anchors.centerIn: parent
            width: 340
            title: window.desktopCreateType === "folder" ? "Create new folder" : "Create new document"
            standardButtons: Dialog.Ok | Dialog.Cancel
            contentItem: TextField {
                id: desktopNameField
                placeholderText: window.desktopCreateType === "folder" ? "Folder name" : "Document name"
                selectByMouse: true
            }
            onAccepted: {
                var ok = window.desktopCreateType === "folder"
                         ? fileManager.createDesktopFolder(desktopNameField.text)
                         : fileManager.createDesktopTextFile(desktopNameField.text)
                if (ok)
                    fileManager.refresh()
            }
        }

        // Top system bar
        Rectangle {
            id: topBar
            visible: window.showTopBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 42
            color: window.uiSurface
            opacity: 0.96

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 18

                Label {
                    text: "ST"
                    color: window.accentColor
                    font.pixelSize: 17
                    font.bold: true
                }
                Label {
                    text: "ST OS"
                    color: window.uiText
                    font.family: window.uiFontFamily
                    font.pixelSize: 12
                    font.bold: true
                }
                Label {
                    text: "DESKTOP PREVIEW"
                    color: window.uiMuted
                    font.family: window.uiFontFamily
                    font.pixelSize: 10
                    font.letterSpacing: 1.4
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: "●  SYSTEM ONLINE"
                    color: window.accentColor
                    font.family: window.uiFontFamily
                    font.pixelSize: 10
                    font.letterSpacing: 0.8
                }
                Label {
                    text: window.clockText + "   " + window.dateText
                    visible: window.showClock
                    color: window.uiText
                    font.family: window.uiFontFamily
                    font.pixelSize: 11 * window.fontScale / 100
                }
            }
        }

        // Desktop welcome text removed for a clean wallpaper-first workspace.

        // Desktop shortcuts: freely movable and their positions are persisted.
        Item {
            id: desktopIconLayer
            anchors.fill: parent
            visible: window.showDesktopIcons
            Repeater {
                model: window.desktopIconItems()
                delegate: Item {
                    id: desktopShortcut
                    property var savedPosition: window.desktopIconPosition(modelData.name, index)
                    x: savedPosition.x
                    y: savedPosition.y
                    width: 82 * window.desktopIconScale / 100
                    height: 76 * window.desktopIconScale / 100

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 0
                        width: 48 * window.desktopIconScale / 100
                        height: 48 * window.desktopIconScale / 100
                        radius: 15 * window.desktopIconScale / 100
                        color: "#ffffff"
                        border.color: "#d5e0e7"
                        Image {
                            anchors.centerIn: parent
                            width: 34 * window.desktopIconScale / 100
                            height: 34 * window.desktopIconScale / 100
                            visible: modelData.builtin
                            source: window.appIconSource(modelData.name)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                        Label {
                            anchors.centerIn: parent
                            visible: !modelData.builtin
                            text: modelData.glyph
                            color: modelData.tint
                            font.pixelSize: 22
                            font.bold: true
                        }
                    }
                    Label {
                        visible: window.showIconLabels
                        anchors.top: parent.top
                        anchors.topMargin: 53
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData.name
                        color: "#263746"
                        font.pixelSize: 11
                        width: 100
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                    }
                    MouseArea {
                        id: shortcutMouse
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton
                        drag.target: desktopShortcut
                        drag.threshold: 8
                        drag.minimumX: 4
                        drag.maximumX: desktopIconLayer.width - desktopShortcut.width - 4
                        drag.minimumY: 48
                        drag.maximumY: desktopIconLayer.height - desktopShortcut.height - 58
                        onReleased: window.saveDesktopIconPosition(modelData.name, desktopShortcut.x, desktopShortcut.y)
                        onClicked: {
                            if (modelData.builtin) {
                                if (modelData.name === "This PC")
                                    window.activeApp = "This PC"
                                else if (modelData.name === "Files" || modelData.name === "Disk Management" || modelData.name === "About ST" || modelData.name === "Settings" || modelData.name === "Terminal" || modelData.name === "ST Store" || modelData.name === "ST Browser")
                                    window.activeApp = modelData.name
                                else
                                    appLauncher.launch(modelData.name)
                            } else if (modelData.isDir) {
                                fileManager.openPath(modelData.path)
                                window.activeApp = "Files"
                            } else {
                                fileManager.openPath(modelData.path)
                            }
                        }
                    }
                }
            }
        }


        Rectangle {
            id: dock
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottomMargin: 14
            width: 310 * window.dockScale / 100
            height: 48 * window.dockScale / 100
            visible: window.showDock
            radius: 16
            color: window.uiSurface
            border.color: "#d3dee6"
            opacity: 0.97

            Row {
                anchors.centerIn: parent
                spacing: 9

                Repeater {
                    model: [
                        { glyph: "⌂", name: "Home", tint: "#269b70", tile: "#e1f4eb" },
                        { glyph: "▰", name: "Files", tint: "#398bc5", tile: "#e3f1fb" },
                        { glyph: ">_", name: "Terminal", tint: "#34495e", tile: "#e8edf2" },
                        { glyph: "⚙", name: "Settings", tint: "#8064bd", tile: "#eee8fa" },
                        { glyph: "▦", name: "ST Store", tint: "#238b68", tile: "#e1f3eb" },
                        { glyph: "◉", name: "ST Browser", tint: "#258ca5", tile: "#e1f2f5" }
                    ]

                    delegate: Rectangle {
                        width: 34 * window.dockScale / 100
                        height: 34 * window.dockScale / 100
                        radius: 11 * window.dockScale / 100
                        color: dockMouse.containsMouse ? Qt.darker(modelData.tile, 1.04) : modelData.tile
                        border.color: Qt.darker(modelData.tile, 1.10)
                        border.width: 1

                        Image {
                            anchors.centerIn: parent
                            width: 25 * window.dockScale / 100
                            height: 25 * window.dockScale / 100
                            source: window.appIconSource(modelData.name)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                        MouseArea {
                            id: dockMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                if (modelData.name === "Home")
                                    window.activeApp = ""
                                else if (modelData.name === "Files" || modelData.name === "About ST" || modelData.name === "Settings" || modelData.name === "Terminal" || modelData.name === "ST Store" || modelData.name === "ST Browser")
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
            color: window.startMenuOpen ? window.accentColor : (window.darkMode ? "#263440" : "#e8eff3")
            border.color: "#a8cfc0"

            Label {
                anchors.centerIn: parent
                text: "ST"
                color: window.accentColor
                font.family: window.uiFontFamily
                font.pixelSize: 15 * window.fontScale / 100
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: window.startMenuOpen = !window.startMenuOpen
            }
        }

        // ST application launcher
        Rectangle {
            id: launcherPanel
            visible: window.startMenuOpen
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 22
            anchors.bottomMargin: 82
            width: Math.min(560, parent.width - 32)
            height: Math.min(650, parent.height - 105)
            radius: 22
            color: window.uiSurface
            border.color: window.darkMode ? "#394956" : "#d4e1e6"
            z: 20

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 13

                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        text: "ST Launcher"
                        color: "#1d2b38"
                        font.pixelSize: 22
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Label {
                        text: window.launcherApps.length + " APPS"
                        color: "#278b68"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 1.1
                    }
                }

                Label {
                    text: "Find and open your applications"
                    color: "#718394"
                    font.pixelSize: 11
                }

                TextField {
                    id: launcherSearchField
                    Layout.fillWidth: true
                    placeholderText: "Search apps..."
                    text: window.launcherSearch
                    onTextChanged: window.launcherSearch = text
                    color: "#263746"
                    font.pixelSize: 12
                    leftPadding: 38
                    background: Rectangle {
                        radius: 11
                        color: "#f0f5f7"
                        border.color: launcherSearchField.activeFocus ? "#83c7ae" : "#dce6eb"
                    }
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 13
                        anchors.verticalCenter: parent.verticalCenter
                        text: "⌕"
                        color: "#718394"
                        font.pixelSize: 22
                    }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: ["All", "System", "Utilities", "Internet", "Productivity", "Multimedia", "Development"]
                        delegate: Rectangle {
                            width: categoryLabel.implicitWidth + 24
                            height: 30
                            radius: 9
                            color: window.launcherCategory === modelData ? "#dcefe8" : "#f0f4f6"
                            border.color: window.launcherCategory === modelData ? "#b5d9ca" : "#e2e9ed"
                            Label {
                                id: categoryLabel
                                anchors.centerIn: parent
                                text: modelData
                                color: window.launcherCategory === modelData ? "#207653" : "#65798b"
                                font.pixelSize: 10
                                font.bold: window.launcherCategory === modelData
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: window.launcherCategory = modelData
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#e5ecef"
                }

                ScrollView {
                    id: launcherScroll
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    ScrollBar.vertical.policy: ScrollBar.AsNeeded
                    ColumnLayout {
                        width: launcherScroll.availableWidth
                        GridLayout {
                            Layout.fillWidth: true
                            columns: launcherScroll.width > 500 ? 2 : 1
                            rowSpacing: 9
                            columnSpacing: 9

                    Repeater {
                        model: window.filteredLauncherApps()
                        delegate: Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 72
                            radius: 13
                            color: launcherAppMouse.containsMouse ? "#edf5f2" : "#f7f9fa"
                            border.color: launcherAppMouse.containsMouse ? "#c4e0d4" : "#e4ebef"

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 9
                                spacing: 9
                                Rectangle {
                                    width: 40
                                    height: 40
                                    radius: 12
                                    color: "#ffffff"
                                    border.color: "#e0e8ec"
                                    Image {
                                        anchors.centerIn: parent
                                        width: 28
                                        height: 28
                                        source: window.appIconSource(modelData.name)
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true
                                    }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        color: "#243442"
                                        font.pixelSize: 11
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.description
                                        color: "#7a8b98"
                                        font.pixelSize: 9
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                            MouseArea {
                                id: launcherAppMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: window.openLauncherApp(modelData.name)
                            }
                        }
                    }
                }

                    }
                }

                Label {
                    Layout.fillWidth: true
                    visible: window.filteredLauncherApps().length === 0
                    text: "No applications found."
                    color: "#7a8b98"
                    horizontalAlignment: Text.AlignHCenter
                    font.pixelSize: 11
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#e5ecef"
                }

                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        text: "ST OS"
                        color: "#278b68"
                        font.pixelSize: 10
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Label {
                        text: "DEVELOPER PREVIEW  ·  0.1.0"
                        color: "#82919c"
                        font.pixelSize: 9
                    }
                }
            }
        }

        // Prototype application window
        Rectangle {
            visible: window.activeApp !== ""
            anchors.centerIn: parent
            width: window.activeApp === "ST Browser" ? Math.min(1120, parent.width - 36) :
                   (window.activeApp === "Files" || window.activeApp === "This PC" || window.activeApp === "Disk Management" || window.activeApp.indexOf("ST ") === 0) ? Math.min(980, parent.width - 36) :
                   window.activeApp === "ST Store" ? Math.min(900, parent.width - 48) :
                   window.activeApp === "Settings" ? Math.min(900, parent.width - 40) : Math.min(560, parent.width - 80)
            height: window.activeApp === "ST Browser" ? Math.min(720, parent.height - 60) :
                    (window.activeApp === "Files" || window.activeApp === "This PC" || window.activeApp === "Disk Management" || window.activeApp.indexOf("ST ") === 0) ? Math.min(650, parent.height - 65) :
                    window.activeApp === "ST Store" ? Math.min(590, parent.height - 70) :
                    window.activeApp === "Settings" ? Math.min(650, parent.height - 60) : 360
            radius: 18
            color: "#ffffff"
            border.color: window.darkMode ? "#394956" : "#d1dce4"
            z: 10

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    height: 48
                    color: window.uiPanel
                    radius: 18

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 12

                        Label {
                            text: window.activeApp === "Settings" ? "ST Settings" : window.activeApp
                            color: window.uiText
                            font.family: window.uiFontFamily
                            font.pixelSize: 14 * window.fontScale / 100
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            width: 30
                            height: 30
                            radius: 9
                            color: closeMouse.containsMouse ? "#d96c76" : window.uiPanel
                            border.color: window.darkMode ? "#536572" : "#d5e0e7"
                            Label {
                                anchors.centerIn: parent
                                text: "×"
                                color: window.uiText
                                font.pixelSize: 20
                            }
                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: window.activeApp = ""
                            }
                        }
                    }
                }

                Loader {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    sourceComponent: window.activeApp === "This PC" ? thisPcComponent :
                                     window.activeApp === "Disk Management" ? diskManagementComponent :
                                     window.activeApp === "Files" ? filesComponent :
                                     window.activeApp === "ST Browser" ? browserComponent :
                                     window.activeApp === "ST Store" ? storeComponent :
                                     (window.activeApp === "Settings" ? settingsComponent :
                                     (window.activeApp === "Terminal" ? terminalComponent :
                                     (window.activeApp.indexOf("ST ") === 0 ? stAppHubComponent : genericComponent)))
                }

                Component {
                    id: settingsComponent

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 16

                        ColumnLayout {
                            Layout.preferredWidth: 154
                            Layout.fillHeight: true
                            spacing: 7

                            Label {
                                text: "ST SETTINGS"
                                color: window.accentColor
                                font.family: window.uiFontFamily
                                font.pixelSize: 10 * window.fontScale / 100
                                font.bold: true
                                font.letterSpacing: 1.2
                            }

                            Repeater {
                                model: ["Appearance", "Display", "Personalization", "Accessibility", "System", "About ST"]
                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    height: 38
                                    radius: 9
                                    color: window.settingsPage === modelData
                                           ? (window.darkMode ? "#354b55" : "#dceee8") : "transparent"
                                    border.color: window.settingsPage === modelData ? window.accentColor : "transparent"
                                    Label {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 11
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData
                                        color: window.settingsPage === modelData ? window.uiText : window.uiMuted
                                        font.family: window.uiFontFamily
                                        font.pixelSize: 11 * window.fontScale / 100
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
                                color: window.uiMuted
                                font.family: window.uiFontFamily
                                font.pixelSize: 9 * window.fontScale / 100
                            }
                        }

                        Rectangle {
                            Layout.fillHeight: true
                            width: 1
                            color: window.darkMode ? "#394956" : "#d5e0e7"
                        }

                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true

                            ColumnLayout {
                                width: parent.width
                                spacing: 14

                                Label {
                                    text: window.settingsPage
                                    color: window.uiText
                                    font.family: window.uiFontFamily
                                    font.pixelSize: 24 * window.fontScale / 100
                                    font.bold: true
                                }
                                Label {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    color: window.uiMuted
                                    font.family: window.uiFontFamily
                                    font.pixelSize: 11 * window.fontScale / 100
                                    text: window.settingsPage === "Appearance"
                                          ? "Choose the visual style, accent color and typography for your ST desktop."
                                          : window.settingsPage === "Display"
                                            ? "Control desktop elements and interface scale."
                                            : window.settingsPage === "Personalization"
                                              ? "Fine-tune the desktop layout and visual details."
                                              : window.settingsPage === "Accessibility"
                                                ? "Adjust readability and motion preferences."
                                                : window.settingsPage === "System"
                                                  ? "Manage local ST desktop preferences."
                                                  : "ST OS Developer Preview 0.1.0"
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    visible: window.settingsPage === "Appearance"

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: themeColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: themeColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 8
                                            Label {
                                                text: "COLOR MODE"
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            Label {
                                                text: "Switch between light, dark and automatic mode."
                                                color: window.uiMuted
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 10
                                            }
                                            ComboBox {
                                                Layout.fillWidth: true
                                                model: ["Light", "Dark", "Automatic"]
                                                currentIndex: window.themeMode === "dark" ? 1 : window.themeMode === "auto" ? 2 : 0
                                                onActivated: window.themeMode = currentIndex === 1 ? "dark" : currentIndex === 2 ? "auto" : "light"
                                            }
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: wallpaperColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: wallpaperColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 8
                                            Label {
                                                text: "DESKTOP WALLPAPER"
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            ComboBox {
                                                Layout.fillWidth: true
                                                model: ["Saturn", "Mint", "Ocean", "Sunset", "Midnight"]
                                                currentIndex: ["Saturn", "Mint", "Ocean", "Sunset", "Midnight"].indexOf(window.wallpaperStyle)
                                                onActivated: window.wallpaperStyle = model[currentIndex]
                                            }
                                            Label {
                                                text: "Choose the background atmosphere for your workspace."
                                                color: window.uiMuted
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 10
                                                wrapMode: Text.WordWrap
                                            }
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: accentColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: accentColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 9
                                            Label {
                                                text: "ACCENT COLOR"
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            RowLayout {
                                                spacing: 10
                                                Repeater {
                                                    model: ["#278b68", "#398bc5", "#8064bd", "#d18b42", "#d45d75", "#279ca0"]
                                                    delegate: Rectangle {
                                                        required property string modelData
                                                        width: 27
                                                        height: 27
                                                        radius: 14
                                                        color: modelData
                                                        border.width: window.accentColor === modelData ? 3 : 1
                                                        border.color: window.accentColor === modelData ? window.uiText : "#00000022"
                                                        MouseArea {
                                                            anchors.fill: parent
                                                            onClicked: window.accentColor = modelData
                                                        }
                                                    }
                                                }
                                            }
                                            Label {
                                                text: "Selected: " + window.accentColor
                                                color: window.uiMuted
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 9
                                            }
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: fontColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: fontColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 8
                                            Label {
                                                text: "TYPOGRAPHY"
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            ComboBox {
                                                Layout.fillWidth: true
                                                model: ["Noto Sans", "DejaVu Sans", "Liberation Sans", "Monospace"]
                                                currentIndex: Math.max(0, model.indexOf(window.uiFontFamily))
                                                onActivated: window.uiFontFamily = model[currentIndex]
                                            }
                                            Label {
                                                text: "Preview · ST OS — The desktop, your way."
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 14 * window.fontScale / 100
                                            }
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    visible: window.settingsPage === "Display"

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: scaleColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: scaleColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 8
                                            Label {
                                                text: "INTERFACE SCALE"
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            ComboBox {
                                                Layout.fillWidth: true
                                                model: ["Compact · 90%", "Normal · 100%", "Large · 110%", "Extra large · 120%"]
                                                currentIndex: window.fontScale === 90 ? 0 : window.fontScale === 110 ? 2 : window.fontScale === 120 ? 3 : 1
                                                onActivated: window.fontScale = [90, 100, 110, 120][currentIndex]
                                            }
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: sizingColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: sizingColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 8
                                            Label {
                                                text: "DOCK AND ICON SIZE"
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            Label {
                                                text: "Dock size: " + window.dockScale + "%"
                                                color: window.uiMuted
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 10
                                            }
                                            Slider {
                                                Layout.fillWidth: true
                                                from: 80
                                                to: 130
                                                stepSize: 10
                                                value: window.dockScale
                                                onMoved: window.dockScale = Math.round(value)
                                            }
                                            Label {
                                                text: "Desktop icon size: " + window.desktopIconScale + "%"
                                                color: window.uiMuted
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 10
                                            }
                                            Slider {
                                                Layout.fillWidth: true
                                                from: 80
                                                to: 130
                                                stepSize: 10
                                                value: window.desktopIconScale
                                                onMoved: window.desktopIconScale = Math.round(value)
                                            }
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: visibilityColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: visibilityColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 8
                                            Label {
                                                text: "DESKTOP ELEMENTS"
                                                color: window.uiText
                                                font.family: window.uiFontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            CheckBox {
                                                text: "Show top system bar"
                                                checked: window.showTopBar
                                                onToggled: window.showTopBar = checked
                                            }
                                            CheckBox {
                                                text: "Show clock and date"
                                                checked: window.showClock
                                                onToggled: window.showClock = checked
                                            }
                                            CheckBox {
                                                text: "Show welcome message"
                                                checked: window.showWelcome
                                                onToggled: window.showWelcome = checked
                                            }
                                            CheckBox {
                                                text: "Show desktop icons"
                                                checked: window.showDesktopIcons
                                                onToggled: window.showDesktopIcons = checked
                                            }
                                            CheckBox {
                                                text: "Show bottom dock"
                                                checked: window.showDock
                                                onToggled: window.showDock = checked
                                            }
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    visible: window.settingsPage === "Personalization"

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: personalColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: personalColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 9
                                            Label { text: "DESKTOP DETAILS"; color: window.uiText; font.family: window.uiFontFamily; font.pixelSize: 11; font.bold: true }
                                            CheckBox {
                                                text: "Show labels under desktop icons"
                                                checked: window.showIconLabels
                                                onToggled: window.showIconLabels = checked
                                            }
                                            Label { text: "DATE AND TIME FORMAT"; color: window.uiMuted; font.family: window.uiFontFamily; font.pixelSize: 10 }
                                            ComboBox {
                                                Layout.fillWidth: true
                                                model: ["ddd, dd MMM", "dddd, dd MMMM", "yyyy-MM-dd", "dd/MM/yyyy"]
                                                currentIndex: ["ddd, dd MMM", "dddd, dd MMMM", "yyyy-MM-dd", "dd/MM/yyyy"].indexOf(window.dateFormat)
                                                onActivated: window.dateFormat = model[currentIndex]
                                            }
                                            Label { text: "BACKGROUND DIMMING · " + window.wallpaperDim + "%"; color: window.uiMuted; font.family: window.uiFontFamily; font.pixelSize: 10 }
                                            Slider {
                                                Layout.fillWidth: true
                                                from: 0
                                                to: 50
                                                stepSize: 5
                                                value: window.wallpaperDim
                                                onMoved: window.wallpaperDim = Math.round(value / 5) * 5
                                            }
                                            Label { text: "Adds a subtle dark overlay to improve desktop icon and text contrast."; color: window.uiMuted; font.family: window.uiFontFamily; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    visible: window.settingsPage === "Accessibility"

                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: accessibilityColumn.implicitHeight + 24
                                        ColumnLayout {
                                            id: accessibilityColumn
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 9
                                            Label { text: "MOTION AND READABILITY"; color: window.uiText; font.family: window.uiFontFamily; font.pixelSize: 11; font.bold: true }
                                            CheckBox {
                                                text: "Reduce interface animations"
                                                checked: window.reduceMotion
                                                onToggled: window.reduceMotion = checked
                                            }
                                            CheckBox {
                                                text: "Keep desktop labels visible"
                                                checked: window.showIconLabels
                                                onToggled: window.showIconLabels = checked
                                            }
                                            Label { text: "Font size is controlled from Display. Terminal text remains monospace for readability."; color: window.uiMuted; font.family: window.uiFontFamily; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    visible: window.settingsPage === "System" || window.settingsPage === "About ST"
                                    Rectangle {
                                        Layout.fillWidth: true
                                        radius: 12
                                        color: window.uiPanel
                                        border.color: window.darkMode ? "#394956" : "#d5e0e7"
                                        implicitHeight: systemInfo.implicitHeight + 24
                                        ColumnLayout {
                                            id: systemInfo
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 6
                                            Label { text: "ST OS"; color: window.uiText; font.pixelSize: 16; font.bold: true }
                                            Label { text: "Version 0.1.0 · Developer Preview"; color: window.uiMuted; font.pixelSize: 10 }
                                            Label { text: "Desktop shell: ST Desktop"; color: window.uiMuted; font.pixelSize: 10 }
                                            Label { text: "Foundation: Linux"; color: window.uiMuted; font.pixelSize: 10 }
                                            Label { text: "Settings storage: local application preferences"; color: window.uiMuted; font.pixelSize: 10 }
                                        }
                                    }
                                    Button {
                                        text: "Reset all desktop settings"
                                        onClicked: window.resetDesktopSettings()
                                    }
                                }

                                Label {
                                    Layout.fillWidth: true
                                    visible: window.settingsPage !== "About ST"
                                    text: "Changes are saved automatically on this computer."
                                    color: window.accentColor
                                    font.family: window.uiFontFamily
                                    font.pixelSize: 9
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                }

                Component {
                    id: terminalComponent

                    Item {
                        anchors.fill: parent

                        function executeTerminalLine() {
                            var current = terminalConsole.text
                            var lineStart = current.lastIndexOf("\n") + 1
                            var commandLine = current.substring(lineStart).trim()
                            if (commandLine.startsWith("$"))
                                commandLine = commandLine.substring(1).trim()
                            if (commandLine.length === 0) {
                                terminalConsole.text += "\n$ "
                                terminalConsole.cursorPosition = terminalConsole.length
                                return
                            }

                            terminalConsole.text += "\n"
                            if (commandLine === "clear") {
                                terminalConsole.text = ""
                            } else if (commandLine === "exit") {
                                window.activeApp = ""
                                return
                            } else if (commandLine === "help") {
                                terminalConsole.text +=
                                    "ST SHELL — BUILT-IN COMMANDS\n" +
                                    "  help              Show this help\n" +
                                    "  clear             Clear the terminal\n" +
                                    "  exit              Close ST Terminal\n" +
                                    "  st help           Show ST command reference\n" +
                                    "  st version        Show system version\n" +
                                    "  st info           Show system information\n" +
                                    "  st apps           List ST applications\n" +
                                    "  st open <app>     Open an ST application\n" +
                                    "  st pwd            Show current directory\n" +
                                    "\nLinux commands such as ls, cd, pwd, cat and mkdir are also available.\n"
                            } else {
                                var result = appLauncher.runCommand(commandLine)
                                if (result === "__ST_CLEAR__")
                                    terminalConsole.text = ""
                                else if (result.length > 0)
                                    terminalConsole.text += result
                                if (!terminalConsole.text.endsWith("\n") && terminalConsole.text.length > 0)
                                    terminalConsole.text += "\n"
                            }

                            terminalConsole.text += "$ "
                            terminalConsole.cursorPosition = terminalConsole.length
                        }

                        TextArea {
                            id: terminalConsole
                            anchors.fill: parent
                            anchors.margins: 16
                            focus: true
                            selectByMouse: true
                            wrapMode: TextEdit.Wrap
                            color: "#dce8e4"
                            selectionColor: "#315b4b"
                            selectedTextColor: "#ffffff"
                            font.family: "monospace"
                            font.pixelSize: 12
                            padding: 18
                            text: "ST Terminal 0.2.0\nST Shell ready. Type 'help' for commands.\n\n$ "
                            background: Rectangle {
                                color: "#111a1d"
                                radius: 14
                                border.color: terminalConsole.activeFocus ? "#39785e" : "#26383a"
                                border.width: 1
                            }

                            Keys.onReturnPressed: function(event) {
                                event.accepted = true
                                parent.executeTerminalLine()
                            }
                            Keys.onEnterPressed: function(event) {
                                event.accepted = true
                                parent.executeTerminalLine()
                            }
                            Component.onCompleted: {
                                cursorPosition = length
                                forceActiveFocus()
                            }
                        }
                    }
                }

                Component {
                    id: diskManagementComponent
                    STDiskManagement {
                        anchors.fill: parent
                    }
                }

                Component {
                    id: filesComponent

                    STFileManager {
                        anchors.fill: parent
                    }
                }

                Component {
                    id: thisPcComponent

                    STThisPC {
                        anchors.fill: parent
                    }
                }

                Component {
                    id: browserComponent

                    STBrowser {
                        anchors.fill: parent
                    }
                }

                Component {
                    id: storeComponent

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 11

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                width: 42
                                height: 42
                                radius: 13
                                color: "#e3f2eb"
                                border.color: "#c5e1d3"
                                Label {
                                    anchors.centerIn: parent
                                    text: "▣"
                                    color: "#278b68"
                                    font.pixelSize: 23
                                    font.bold: true
                                }
                            }

                            ColumnLayout {
                                spacing: 2
                                Label {
                                    text: "ST Store"
                                    color: "#1d2b38"
                                    font.pixelSize: 21
                                    font.bold: true
                                }
                                Label {
                                    text: "Discover applications for your ST system"
                                    color: "#718394"
                                    font.pixelSize: 10
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Label {
                                text: "CATALOG PREVIEW"
                                color: "#278b68"
                                font.pixelSize: 9
                                font.bold: true
                                font.letterSpacing: 1.0
                            }
                        }

                        TextField {
                            id: storeSearchField
                            Layout.fillWidth: true
                            placeholderText: "Search the ST catalog..."
                            text: window.storeSearch
                            onTextChanged: window.storeSearch = text
                            color: "#263746"
                            font.pixelSize: 12
                            leftPadding: 38
                            background: Rectangle {
                                radius: 10
                                color: "#f2f6f7"
                                border.color: storeSearchField.activeFocus ? "#83c7ae" : "#dce6eb"
                            }
                            Label {
                                anchors.left: parent.left
                                anchors.leftMargin: 13
                                anchors.verticalCenter: parent.verticalCenter
                                text: "⌕"
                                color: "#718394"
                                font.pixelSize: 22
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Repeater {
                                model: ["All", "Productivity", "Utilities", "Multimedia", "Internet", "Development"]
                                delegate: Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 29
                                    radius: 8
                                    color: window.storeCategory === modelData ? "#dcefe8" : "#f1f5f6"
                                    border.color: window.storeCategory === modelData ? "#b5d9ca" : "#e2e9ed"
                                    Label {
                                        anchors.centerIn: parent
                                        text: modelData
                                        color: window.storeCategory === modelData ? "#207653" : "#65798b"
                                        font.pixelSize: 9
                                        font.bold: window.storeCategory === modelData
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: window.storeCategory = modelData
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 1
                            color: "#e5ecef"
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 12

                            ScrollView {
                                id: storeScroll
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true

                                GridLayout {
                                    id: storeGrid
                                    width: storeScroll.availableWidth
                                    columns: 2
                                    rowSpacing: 9
                                    columnSpacing: 9

                                    Repeater {
                                        model: window.filteredStoreApps()
                                        delegate: Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 112
                                            radius: 12
                                            color: window.selectedStoreApp === modelData.name ? "#eff7f3" : "#f8fafb"
                                            border.color: window.selectedStoreApp === modelData.name ? "#acd2c1" : "#e1e9ed"

                                            MouseArea {
                                                anchors.fill: parent
                                                onClicked: window.selectedStoreApp = modelData.name
                                            }

                                            ColumnLayout {
                                                anchors.fill: parent
                                                anchors.margins: 10
                                                spacing: 5

                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 8
                                                    Rectangle {
                                                        width: 34
                                                        height: 34
                                                        radius: 10
                                                        color: "#ffffff"
                                                        border.color: "#e2e9ed"
                                                        Image {
                                                            anchors.centerIn: parent
                                                            width: 23
                                                            height: 23
                                                            source: window.appIconSource(modelData.name)
                                                            fillMode: Image.PreserveAspectFit
                                                            smooth: true
                                                        }
                                                    }
                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        spacing: 1
                                                        Label {
                                                            Layout.fillWidth: true
                                                            text: modelData.name
                                                            color: "#243442"
                                                            font.pixelSize: 11
                                                            font.bold: true
                                                            elide: Text.ElideRight
                                                        }
                                                        Label {
                                                            text: modelData.category
                                                            color: "#7a8b98"
                                                            font.pixelSize: 9
                                                        }
                                                    }
                                                }

                                                Label {
                                                    Layout.fillWidth: true
                                                    text: modelData.description
                                                    color: "#65798b"
                                                    font.pixelSize: 9
                                                    wrapMode: Text.WordWrap
                                                    maximumLineCount: 2
                                                    elide: Text.ElideRight
                                                }

                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Item { Layout.fillWidth: true }
                                                    Button {
                                                        text: modelData.name === "ST Browser" ? "Open" :
                                                              (window.storeIsSaved(modelData.name) ? "Saved" : "Save to Library")
                                                        enabled: modelData.name === "ST Browser" || !window.storeIsSaved(modelData.name)
                                                        font.pixelSize: 9
                                                        onClicked: {
                                                            window.selectedStoreApp = modelData.name
                                                            if (modelData.name === "ST Browser")
                                                                window.activeApp = "ST Browser"
                                                            else
                                                                window.saveStoreApp(modelData.name)
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.preferredWidth: 222
                                Layout.fillHeight: true
                                radius: 13
                                color: "#f5f8f8"
                                border.color: "#e0e8eb"

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 13
                                    spacing: 9

                                    Label {
                                        text: "APP DETAILS"
                                        color: "#278b68"
                                        font.pixelSize: 9
                                        font.bold: true
                                        font.letterSpacing: 1
                                    }

                                    Rectangle {
                                        width: 48
                                        height: 48
                                        radius: 14
                                        color: "#ffffff"
                                        border.color: "#e0e8eb"
                                        Image {
                                            anchors.centerIn: parent
                                            width: 34
                                            height: 34
                                            source: window.appIconSource(window.selectedStoreApp)
                                            fillMode: Image.PreserveAspectFit
                                            smooth: true
                                        }
                                    }

                                    Label {
                                        Layout.fillWidth: true
                                        text: window.selectedStoreApp
                                        color: "#1d2b38"
                                        font.pixelSize: 17
                                        font.bold: true
                                        wrapMode: Text.WordWrap
                                    }

                                    Label {
                                        Layout.fillWidth: true
                                        text: window.storeAppInfo(window.selectedStoreApp).description
                                        color: "#65798b"
                                        font.pixelSize: 10
                                        wrapMode: Text.WordWrap
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        height: 1
                                        color: "#e1e9ed"
                                    }

                                    Label {
                                        text: "Publisher"
                                        color: "#82919c"
                                        font.pixelSize: 9
                                    }
                                    Label {
                                        text: window.storeAppInfo(window.selectedStoreApp).publisher
                                        color: "#344858"
                                        font.pixelSize: 10
                                    }
                                    Label {
                                        text: "Version"
                                        color: "#82919c"
                                        font.pixelSize: 9
                                    }
                                    Label {
                                        text: window.storeAppInfo(window.selectedStoreApp).version
                                        color: "#344858"
                                        font.pixelSize: 10
                                    }

                                    Item { Layout.fillHeight: true }

                                    Button {
                                        Layout.fillWidth: true
                                        text: window.selectedStoreApp === "ST Browser" ? "Open ST Browser" :
                                              (window.storeIsSaved(window.selectedStoreApp) ? "Saved to Library" : "Save to Library")
                                        enabled: window.selectedStoreApp === "ST Browser" || !window.storeIsSaved(window.selectedStoreApp)
                                        onClicked: {
                                            if (window.selectedStoreApp === "ST Browser")
                                                window.activeApp = "ST Browser"
                                            else
                                                window.saveStoreApp(window.selectedStoreApp)
                                        }
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        text: window.storeNotice
                                        color: "#278b68"
                                        font.pixelSize: 9
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                text: "ST Library: " + window.storeLibrary.length + " saved"
                                color: "#278b68"
                                font.pixelSize: 9
                                font.bold: true
                            }
                            Item { Layout.fillWidth: true }
                            Label {
                                text: "Preview catalog · No package downloads yet"
                                color: "#82919c"
                                font.pixelSize: 9
                            }
                        }
                    }
                }

                Component {
                    id: stAppHubComponent
                    STAppHub {
                        anchors.fill: parent
                        appName: window.activeApp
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
                            color: "#1d2b38"
                            font.pixelSize: 26
                            font.bold: true
                        }
                        Label {
                            Layout.fillWidth: true
                            text: "This application is part of the ST OS desktop prototype. Its full functionality will be developed in a later milestone."
                            color: "#65798b"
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
