import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtWebEngine

Item {
    id: browser

    property int currentTab: 0
    property var bookmarks: []

    function activePage() {
        return browserPages.itemAt(currentTab)
    }

    function navigate(value) {
        var input = value.trim()
        if (input.length === 0)
            return

        var target = ""
        if (/^[a-zA-Z][a-zA-Z0-9+.-]*:\/\//.test(input)) {
            target = input
        } else if (input.indexOf(" ") === -1 && (input.indexOf(".") > 0 || input === "localhost")) {
            target = "https://" + input
        } else {
            target = "https://duckduckgo.com/?q=" + encodeURIComponent(input)
        }

        var page = activePage()
        if (page) {
            page.url = target
            addressField.text = target
            addressField.focus = false
        }
    }

    function addTab() {
        tabsModel.append({ "title": "Start Page", "url": "" })
        currentTab = tabsModel.count - 1
        addressField.text = ""
    }

    function closeTab(tabIndex) {
        if (tabsModel.count <= 1) {
            tabsModel.setProperty(0, "title", "Start Page")
            tabsModel.setProperty(0, "url", "")
            currentTab = 0
            addressField.text = ""
            return
        }

        tabsModel.remove(tabIndex)
        if (currentTab >= tabsModel.count)
            currentTab = tabsModel.count - 1
        else if (tabIndex < currentTab)
            currentTab = Math.max(0, currentTab - 1)

        var page = activePage()
        addressField.text = page && page.url.toString() !== "about:blank" ? page.url.toString() : ""
    }

    function goHome() {
        var page = activePage()
        if (!page)
            return
        page.url = "about:blank"
        tabsModel.setProperty(currentTab, "title", "Start Page")
        addressField.text = ""
    }

    function toggleBookmark() {
        var page = activePage()
        if (!page || page.url.toString() === "about:blank")
            return

        var current = page.url.toString()
        var updated = bookmarks.slice(0)
        var at = updated.indexOf(current)
        if (at >= 0)
            updated.splice(at, 1)
        else
            updated.push(current)
        bookmarks = updated
    }

    ListModel {
        id: tabsModel
        ListElement { title: "Start Page"; url: "" }
    }

    Rectangle {
        anchors.fill: parent
        color: "#f7f9fa"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Safari-inspired tab strip
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            color: "#edf1f3"
            border.color: "#e1e7ea"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 7

                Repeater {
                    model: tabsModel
                    delegate: Rectangle {
                        Layout.preferredWidth: Math.min(190, Math.max(116, browser.width / 5))
                        Layout.preferredHeight: 30
                        radius: 9
                        color: index === browser.currentTab ? "#ffffff" : "#e4e9ec"
                        border.color: index === browser.currentTab ? "#dce4e8" : "transparent"

                        MouseArea {
                            anchors.fill: parent
                            onClicked: browser.currentTab = index
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 5
                            spacing: 7

                            Label {
                                Layout.fillWidth: true
                                text: model.title || "New Tab"
                                color: "#344550"
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }

                            ToolButton {
                                Layout.preferredWidth: 22
                                Layout.preferredHeight: 22
                                text: "×"
                                font.pixelSize: 15
                                onClicked: browser.closeTab(index)
                            }
                        }


                    }
                }

                ToolButton {
                    text: "+"
                    font.pixelSize: 20
                    onClicked: browser.addTab()
                }

                Item { Layout.fillWidth: true }
                Label {
                    text: "ST BROWSER"
                    color: "#84929a"
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.1
                }
            }
        }

        // Navigation toolbar
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 58
            color: "#ffffff"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 13
                anchors.rightMargin: 13
                spacing: 5

                ToolButton {
                    text: "‹"
                    font.pixelSize: 25
                    enabled: browser.activePage() ? browser.activePage().canGoBack : false
                    onClicked: browser.activePage().goBack()
                }
                ToolButton {
                    text: "›"
                    font.pixelSize: 25
                    enabled: browser.activePage() ? browser.activePage().canGoForward : false
                    onClicked: browser.activePage().goForward()
                }
                ToolButton {
                    text: browser.activePage() && browser.activePage().loading ? "×" : "↻"
                    font.pixelSize: 18
                    onClicked: {
                        var page = browser.activePage()
                        if (page) {
                            if (page.loading)
                                page.stop()
                            else
                                page.reload()
                        }
                    }
                }
                ToolButton {
                    text: "⌂"
                    font.pixelSize: 19
                    onClicked: browser.goHome()
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 37
                    radius: 12
                    color: "#f1f4f5"
                    border.color: addressField.activeFocus ? "#9dcfba" : "#e3e9ec"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 9
                        spacing: 8

                        Label {
                            text: "⌕"
                            color: "#7c8b93"
                            font.pixelSize: 19
                        }

                        TextField {
                            id: addressField
                            Layout.fillWidth: true
                            placeholderText: "Search or enter website name"
                            color: "#293943"
                            selectedTextColor: "#ffffff"
                            selectionColor: "#438f70"
                            font.pixelSize: 11
                            selectByMouse: true
                            background: Item {}
                            onAccepted: browser.navigate(text)
                        }

                        Label {
                            text: browser.activePage() && browser.activePage().url.toString().indexOf("https://") === 0 ? "●" : "○"
                            color: browser.activePage() && browser.activePage().url.toString().indexOf("https://") === 0 ? "#278b68" : "#9aa7ad"
                            font.pixelSize: 10
                        }
                    }
                }

                ToolButton {
                    text: browser.activePage() && browser.bookmarks.indexOf(browser.activePage().url.toString()) >= 0 ? "★" : "☆"
                    font.pixelSize: 18
                    onClicked: browser.toggleBookmark()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 2
            color: "#e9eff1"

            Rectangle {
                height: parent.height
                width: browser.activePage() && browser.activePage().loading
                       ? parent.width * browser.activePage().loadProgress / 100 : 0
                color: "#36a879"
            }
        }

        // Web content and ST start page
        Item {
            id: webHost
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Repeater {
                id: browserPages
                model: tabsModel

                delegate: WebEngineView {
                    anchors.fill: parent
                    visible: index === browser.currentTab
                    url: model.url === "" ? "about:blank" : model.url
                    backgroundColor: "#ffffff"

                    onUrlChanged: {
                        if (index < tabsModel.count) {
                            var currentUrl = url.toString()
                            if (tabsModel.get(index).url !== currentUrl)
                                tabsModel.setProperty(index, "url", currentUrl === "about:blank" ? "" : currentUrl)
                        }
                        if (index === browser.currentTab)
                            addressField.text = url.toString() === "about:blank" ? "" : url.toString()
                    }

                    onTitleChanged: {
                        if (index < tabsModel.count && title.length > 0)
                            tabsModel.setProperty(index, "title", title)
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                visible: tabsModel.count > browser.currentTab
                         && (tabsModel.get(browser.currentTab).url === ""
                             || tabsModel.get(browser.currentTab).url === "about:blank")
                color: "#f8fafb"

                ColumnLayout {
                    anchors.centerIn: parent
                    width: Math.min(540, parent.width - 50)
                    spacing: 15

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 70
                        height: 70
                        radius: 23
                        color: "#e4f2eb"
                        border.color: "#cde5d8"
                        Label {
                            anchors.centerIn: parent
                            text: "S"
                            color: "#278b68"
                            font.pixelSize: 39
                            font.bold: true
                        }
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "ST Browser"
                        color: "#263943"
                        font.pixelSize: 27
                        font.weight: Font.Medium
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "A clearer way to explore the web."
                        color: "#7a8a92"
                        font.pixelSize: 12
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 12
                        Repeater {
                            model: [
                                { name: "DuckDuckGo", url: "https://duckduckgo.com", glyph: "D" },
                                { name: "Wikipedia", url: "https://www.wikipedia.org", glyph: "W" },
                                { name: "GitHub", url: "https://github.com", glyph: "⌘" }
                            ]

                            delegate: Rectangle {
                                width: 112
                                height: 76
                                radius: 14
                                color: shortcutMouse.containsMouse ? "#edf5f1" : "#ffffff"
                                border.color: "#e1e8eb"

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 6
                                    Label {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.glyph
                                        color: "#278b68"
                                        font.pixelSize: 20
                                        font.bold: true
                                    }
                                    Label {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: modelData.name
                                        color: "#52646e"
                                        font.pixelSize: 10
                                    }
                                }

                                MouseArea {
                                    id: shortcutMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: browser.navigate(modelData.url)
                                }
                            }
                        }
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Enter a search or web address above to get started."
                        color: "#9aa6ac"
                        font.pixelSize: 10
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 25
            color: "#ffffff"
            border.color: "#e5ebee"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                Label {
                    text: "ST Browser  ·  Preview"
                    color: "#829099"
                    font.pixelSize: 9
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: browser.activePage() && browser.activePage().loading
                          ? "Loading " + browser.activePage().loadProgress + "%"
                          : "Ready"
                    color: "#829099"
                    font.pixelSize: 9
                }
            }
        }
    }

    onCurrentTabChanged: {
        var page = activePage()
        addressField.text = page && page.url.toString() !== "about:blank" ? page.url.toString() : ""
    }
}
