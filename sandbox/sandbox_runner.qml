import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import "../plasma-wallpaper-nextwall/contents/ui/providers.js" as Providers

ApplicationWindow {
    visible: true
    width: 900
    height: 700
    title: "NextWall Sandbox Test Environment"
    color: "#1e1e2e"

    // Mock configuration map
    property var mockConfig: {
        "ImageSource": "Bing",
        "SearchKeyword": "nature",
        "PixabayKey": "",
        "UnsplashKey": "",
        "PexelsKey": "",
        "NasaKey": "",
        "LastDownloadedTimestamp": "0",
        "CurrentLocalPath": "",
        "writeConfig": function() {
            console.log("[Config Saved] ImageSource: " + mockConfig.ImageSource + 
                        " | Keyword: " + mockConfig.SearchKeyword + 
                        " | LocalPath: " + mockConfig.CurrentLocalPath);
        }
    }

    // Wallpaper Canvas Area (Left Side)
    Rectangle {
        id: canvas
        width: parent.width - 320
        height: parent.height
        color: "#11111b"

        Image {
            id: wallpaperImage
            anchors.fill: parent
            fillMode: Image.PreserveAspectCrop
            source: mockConfig.CurrentLocalPath || ""
            asynchronous: true

            onStatusChanged: {
                if (status === Image.Ready) {
                    console.log("[Wallpaper Image] Loaded successfully from: " + source);
                } else if (status === Image.Error) {
                    console.warn("[Wallpaper Image] Error loading: " + source);
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#80000000"
            visible: fetcher.isFetching

            Column {
                anchors.centerIn: parent
                spacing: 10
                BusyIndicator {
                    anchors.horizontalCenter: parent
                }
                Text {
                    text: "Downloading wallpaper..."
                    color: "white"
                    font.pixelSize: 16
                }
            }
        }
    }

    // Settings Panel Area (Right Side)
    Rectangle {
        id: settingsPanel
        width: 320
        height: parent.height
        anchors.right: parent.right
        color: "#181825"
        border.color: "#313244"
        border.width: 1

        ScrollView {
            anchors.fill: parent
            anchors.margins: 15

            ColumnLayout {
                width: parent.width - 30
                spacing: 15

                Text {
                    text: "NextWall Settings"
                    color: "#cdd6f4"
                    font.bold: true
                    font.pixelSize: 20
                    Layout.alignment: Qt.AlignHCenter
                }

                Label {
                    text: "Wallpaper Source:"
                    color: "#a6adc8"
                }

                ComboBox {
                    id: sourceCombo
                    Layout.fillWidth: true
                    model: ["Bing", "Wallhaven", "NASA", "Pixabay", "Unsplash", "Pexels"]
                    onCurrentTextChanged: {
                        mockConfig.ImageSource = currentText;
                        fetcher.checkRefresh(true);
                    }
                }

                Label {
                    text: "Search Keyword:"
                    color: "#a6adc8"
                    visible: sourceCombo.currentText !== "Bing" && sourceCombo.currentText !== "NASA"
                }

                TextField {
                    id: keywordField
                    Layout.fillWidth: true
                    placeholderText: "e.g., mountains, dark"
                    text: mockConfig.SearchKeyword
                    visible: sourceCombo.currentText !== "Bing" && sourceCombo.currentText !== "NASA"
                    onEditingFinished: {
                        mockConfig.SearchKeyword = text;
                        fetcher.checkRefresh(true);
                    }
                }

                Label {
                    text: "API Key / Client ID:"
                    color: "#a6adc8"
                    visible: sourceCombo.currentText === "NASA" || sourceCombo.currentText === "Pixabay" || sourceCombo.currentText === "Unsplash" || sourceCombo.currentText === "Pexels"
                }

                TextField {
                    id: keyField
                    Layout.fillWidth: true
                    placeholderText: "Enter private key"
                    echoMode: TextInput.PasswordEchoOnEdit
                    visible: sourceCombo.currentText === "NASA" || sourceCombo.currentText === "Pixabay" || sourceCombo.currentText === "Unsplash" || sourceCombo.currentText === "Pexels"
                    onEditingFinished: {
                        if (sourceCombo.currentText === "NASA") mockConfig.NasaKey = text;
                        else if (sourceCombo.currentText === "Pixabay") mockConfig.PixabayKey = text;
                        else if (sourceCombo.currentText === "Unsplash") mockConfig.UnsplashKey = text;
                        else if (sourceCombo.currentText === "Pexels") mockConfig.PexelsKey = text;
                        fetcher.checkRefresh(true);
                    }
                }

                Button {
                    text: "Fetch Next Wallpaper"
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    onClicked: {
                        mockConfig.LastDownloadedTimestamp = "0";
                        fetcher.checkRefresh(true);
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#313244"
                }

                Text {
                    text: "Console Output / Status:"
                    color: "#a6adc8"
                    font.bold: true
                }

                TextArea {
                    id: logText
                    Layout.fillWidth: true
                    height: 150
                    readOnly: true
                    wrapMode: Text.WordWrap
                    font.family: "monospace"
                    text: "Sandbox ready.\n"
                    background: Rectangle {
                        color: "#11111b"
                        border.color: "#313244"
                    }
                    color: "#a6e3a1"
                }
            }
        }
    }

    function addLog(msg) {
        logText.text += "\n" + msg;
        console.log(msg);
    }

    // Logic Engine (Mocked from main.qml)
    Item {
        id: fetcher
        property string homePath: "/home/roman" // Static for sandbox
        property string pendingLocalPath: ""
        property string pendingTimestamp: ""
        property bool isFetching: false

        // Standalone QML does not support the executable data engine. 
        // We will simulate the cache file writing or fetch directly via QML Image caching.
        // In the sandbox, we'll assign the remote URL to CurrentLocalPath so it loads instantly!
        // This is perfectly safe since we are in a sandbox window.

        function checkRefresh(force) {
            if (isFetching) return;

            var lastTime = parseInt(mockConfig.LastDownloadedTimestamp || "0", 10);
            var now = Date.now();
            var oneDayMs = 24 * 60 * 60 * 1000;

            if (force || lastTime === 0 || (now - lastTime) >= oneDayMs || mockConfig.CurrentLocalPath === "") {
                fetchWallpaper(force);
            }
        }

        function fetchWallpaper(isManual) {
            isFetching = true;
            var sourceName = mockConfig.ImageSource || "Bing";
            addLog("Fetching from source: " + sourceName);

            var provider = Providers.getProvider(sourceName);
            if (!provider) {
                handleFallback("Unknown provider: " + sourceName);
                return;
            }

            var configObj = {
                query: mockConfig.SearchKeyword || "nature",
                isManualTrigger: isManual
            };

            if (sourceName === "NASA") configObj.key = mockConfig.NasaKey;
            else if (sourceName === "Pixabay") configObj.key = mockConfig.PixabayKey;
            else if (sourceName === "Unsplash") configObj.key = mockConfig.UnsplashKey;
            else if (sourceName === "Pexels") configObj.key = mockConfig.PexelsKey;

            try {
                var url = provider.url(configObj);
                addLog("Endpoint: " + url);

                var headers = provider.headers ? provider.headers(configObj) : null;
                
                var xhr = new XMLHttpRequest();
                xhr.open("GET", url, true);
                if (headers) {
                    for (var h in headers) {
                        xhr.setRequestHeader(h, headers[h]);
                    }
                }

                xhr.onreadystatechange = function() {
                    if (xhr.readyState === XMLHttpRequest.DONE) {
                        if (xhr.status === 200) {
                            try {
                                var json = JSON.parse(xhr.responseText);
                                var imageUrl = provider.parse(json);
                                if (imageUrl) {
                                    addLog("Resolved Image URL: " + imageUrl);
                                    // In the sandbox, set the image source directly to the remote URL!
                                    mockConfig.CurrentLocalPath = imageUrl;
                                    mockConfig.LastDownloadedTimestamp = String(Date.now());
                                    mockConfig.writeConfig();
                                    isFetching = false;
                                } else {
                                    throw new Error("Parsed image URL is empty");
                                }
                            } catch (e) {
                                handleFallback("Parse error: " + e.message);
                            }
                        } else {
                            handleFallback("HTTP error: " + xhr.status);
                        }
                    }
                };
                xhr.send();
            } catch (e) {
                handleFallback("Request initialization error: " + e.message);
            }
        }

        function handleFallback(reason) {
            addLog("Error: " + reason + ". Falling back to Bing...");
            var currentSource = mockConfig.ImageSource;
            if (currentSource === "Bing") {
                isFetching = false;
                return;
            }

            var provider = Providers.getProvider("Bing");
            try {
                var xhr = new XMLHttpRequest();
                xhr.open("GET", provider.url({}), true);
                xhr.onreadystatechange = function() {
                    if (xhr.readyState === XMLHttpRequest.DONE) {
                        if (xhr.status === 200) {
                            try {
                                var json = JSON.parse(xhr.responseText);
                                var imageUrl = provider.parse(json);
                                mockConfig.CurrentLocalPath = imageUrl;
                                mockConfig.LastDownloadedTimestamp = String(Date.now());
                                mockConfig.writeConfig();
                            } catch (e) {
                                addLog("Fallback parsing failed.");
                            }
                        }
                        isFetching = false;
                    }
                };
                xhr.send();
            } catch (e) {
                isFetching = false;
            }
        }
    }

    Component.onCompleted: {
        fetcher.checkRefresh(false);
    }
}
