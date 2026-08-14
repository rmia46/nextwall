import QtQuick
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid

WallpaperItem {
    id: auroraRoot

    Rectangle {
        anchors.fill: parent
        color: "#0a0a10"
    }

    Image {
        id: backdropImage
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        source: auroraRoot.configuration ? (auroraRoot.configuration.WallpaperPath || "") : ""
        asynchronous: true
        cache: false

        Behavior on opacity {
            NumberAnimation { duration: 500 }
        }
    }

    Connections {
        target: auroraRoot.configuration

        function onWallpaperPathChanged() {
            if (backdropImage) {
                backdropImage.source = "";
                backdropImage.source = auroraRoot.configuration.WallpaperPath;
            }
        }
    }
}
