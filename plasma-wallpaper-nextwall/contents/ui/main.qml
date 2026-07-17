import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.wallpapers.image
import "providers.js" as Providers

WallpaperItem {
    id: root

    // Properties for state tracking
    property string homePath: ""
    property string pendingLocalPath: ""
    property string pendingTimestamp: ""
    property bool isFetching: false

    // Image element to render the wallpaper
    Image {
        id: wallpaperImage
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        source: root.configuration.CurrentLocalPath || ""
        asynchronous: true
        
        // Visual indicator of loading state
        opacity: root.isFetching ? 0.8 : 1.0
        Behavior on opacity {
            NumberAnimation { duration: 500 }
        }
    }

    // Command runner DataSource
    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []

        onNewData: function(source, data) {
            disconnectSource(source);
            var stdout = data["stdout"] ? data["stdout"] : "";
            var exitCode = data["exit code"] !== undefined ? data["exit code"] : 0;

            if (source === "echo -n $HOME") {
                root.homePath = stdout.trim();
                // Check if we need to fetch a new wallpaper on startup
                root.checkRefresh(false);
            } else if (source.indexOf("curl") !== -1) {
                root.isFetching = false;
                if (exitCode === 0 && root.pendingLocalPath !== "") {
                    root.configuration.CurrentLocalPath = root.pendingLocalPath;
                    root.configuration.LastDownloadedTimestamp = root.pendingTimestamp;
                    root.configuration.writeConfig();
                } else {
                    root.handleFallback("Curl failed with exit code: " + exitCode);
                }
            }
        }
    }

    // 30-minute interval timer for checking daily rotation
    Timer {
        id: refreshTimer
        interval: 1800000 // 30 minutes
        running: true
        repeat: true
        onTriggered: {
            root.checkRefresh(false);
        }
    }

    // Monitor configuration changes
    Connections {
        target: root.configuration
        function onImageSourceChanged() { root.checkRefresh(true); }
        function onSearchKeywordChanged() { root.checkRefresh(true); }
        function onPixabayKeyChanged() { root.checkRefresh(true); }
        function onUnsplashKeyChanged() { root.checkRefresh(true); }
        function onPexelsKeyChanged() { root.checkRefresh(true); }
        function onNasaKeyChanged() { root.checkRefresh(true); }
        function onLastDownloadedTimestampChanged() {
            if (root.configuration.LastDownloadedTimestamp === "0") {
                root.checkRefresh(true);
            }
        }
    }

    Component.onCompleted: {
        // First resolve the home directory path
        executable.connectSource("echo -n $HOME");
    }

    // Business Logic Functions

    function checkRefresh(force) {
        if (root.homePath === "") {
            return; // Wait until homePath is resolved
        }

        if (root.isFetching) {
            return; // Avoid concurrent fetches
        }

        var lastTime = parseInt(root.configuration.LastDownloadedTimestamp || "0", 10);
        var now = Date.now();
        var oneDayMs = 24 * 60 * 60 * 1000;

        if (force || lastTime === 0 || (now - lastTime) >= oneDayMs || root.configuration.CurrentLocalPath === "") {
            fetchWallpaper(force);
        }
    }

    function fetchWallpaper(isManual) {
        root.isFetching = true;
        var sourceName = root.configuration.ImageSource || "Bing";
        var provider = Providers.getProvider(sourceName);

        if (!provider) {
            handleFallback("Unknown provider: " + sourceName);
            return;
        }

        var configObj = {
            query: root.configuration.SearchKeyword || "nature",
            isManualTrigger: isManual
        };

        // Inject appropriate keys
        if (sourceName === "NASA") configObj.key = root.configuration.NasaKey;
        else if (sourceName === "Pixabay") configObj.key = root.configuration.PixabayKey;
        else if (sourceName === "Unsplash") configObj.key = root.configuration.UnsplashKey;
        else if (sourceName === "Pexels") configObj.key = root.configuration.PexelsKey;

        try {
            var url = provider.url(configObj);
            var headers = provider.headers ? provider.headers(configObj) : null;
            
            // Perform async metadata request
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
                                downloadImageFile(imageUrl, headers);
                            } else {
                                throw new Error("Parsed image URL is empty");
                            }
                        } catch (e) {
                            handleFallback("JSON parse or image URL resolution error: " + e.message);
                        }
                    } else {
                        handleFallback("Metadata fetch HTTP error: " + xhr.status);
                    }
                }
            };
            xhr.send();
        } catch (e) {
            handleFallback("Initiating request failed: " + e.message);
        }
    }

    function downloadImageFile(imageUrl, headers) {
        var timestamp = Date.now();
        var cacheDir = root.homePath + "/.cache/nextwall";
        var filename = "wallpaper_" + timestamp + ".jpg";
        var fullPath = cacheDir + "/" + filename;

        var headerStr = "";
        if (headers) {
            for (var key in headers) {
                headerStr += " -H \"" + key + ": " + headers[key] + "\"";
            }
        }

        var cmd = "bash -c 'mkdir -p \"" + cacheDir + "\" && rm -f \"" + cacheDir + "\"/wallpaper_* && curl -L -s" + headerStr + " -o \"" + fullPath + "\" \"" + imageUrl + "\"'";
        
        root.pendingLocalPath = "file://" + fullPath;
        root.pendingTimestamp = String(timestamp);

        executable.connectSource(cmd);
    }

    function handleFallback(reason) {
        console.warn("NextWall Fallback triggered. Reason: " + reason);
        
        // If we failed and are already on Bing, or cannot fetch, avoid looping
        var currentSource = root.configuration.ImageSource;
        if (currentSource === "Bing") {
            root.isFetching = false;
            return;
        }

        // Silent fallback to Bing API
        root.isFetching = true;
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
                            downloadImageFile(imageUrl, null);
                        } catch (e) {
                            root.isFetching = false;
                        }
                    } else {
                        root.isFetching = false;
                    }
                }
            };
            xhr.send();
        } catch (e) {
            root.isFetching = false;
        }
    }
}
