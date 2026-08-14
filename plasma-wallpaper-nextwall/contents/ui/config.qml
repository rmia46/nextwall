import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "pixabay.js" as Pixabay

Kirigami.FormLayout {
    id: nextwallConfig

    property var configDialog
    property var wallpaperConfiguration

    property string cfg_Category
    property alias cfg_PixabayKey: keyInput.text
    property string cfg_Image
    property string cfg_PreviewImage

    signal configurationChanged()

    property string activePreview: nextwallConfig.cfg_PreviewImage || nextwallConfig.cfg_Image || ""
    property string infoMessage: ""
    property bool isBusy: false

    QQC2.Label {
        Kirigami.FormData.label: "Engine:"
        text: "NextWall Pixabay Engine"
        font.bold: true
    }

    QQC2.TextField {
        id: keyInput
        Kirigami.FormData.label: "Pixabay API Key:"
        placeholderText: "Enter private Pixabay API key"
        echoMode: QQC2.TextField.PasswordEchoOnEdit
    }

    QQC2.ComboBox {
        id: categoryCombo
        Kirigami.FormData.label: "Category:"
        model: Pixabay.Categories
        currentIndex: Math.max(0, model.indexOf(nextwallConfig.cfg_Category || "Nature"))
        onActivated: function(idx) {
            nextwallConfig.cfg_Category = model[idx];
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Actions:"
        spacing: 10

        QQC2.Button {
            text: nextwallConfig.isBusy ? "Fetching..." : "Fetch Next Wallpaper"
            icon.name: "media-skip-forward"
            enabled: !nextwallConfig.isBusy && keyInput.text.trim().length > 0
            onClicked: nextwallConfig.requestCandidate()
        }

        QQC2.Button {
            text: "Apply Wallpaper"
            icon.name: "dialog-ok-apply"
            enabled: nextwallConfig.activePreview !== "" && nextwallConfig.activePreview !== nextwallConfig.cfg_Image
            onClicked: nextwallConfig.applyCandidate()
        }
    }

    QQC2.Label {
        visible: nextwallConfig.infoMessage !== ""
        text: nextwallConfig.infoMessage
        color: nextwallConfig.infoMessage.indexOf("Error") !== -1 ? "#f38ba8" : "#a6adc8"
        font.pixelSize: 11
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
    }

    Item {
        Kirigami.FormData.label: "Candidate Preview:"
        Layout.fillWidth: true
        implicitWidth: 320
        implicitHeight: 180

        QQC2.Frame {
            anchors.fill: parent
            padding: 0

            Rectangle {
                anchors.fill: parent
                color: "#161622"
            }

            Image {
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                source: nextwallConfig.activePreview
                asynchronous: true
                smooth: true
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 24
                color: "#dd000000"

                Text {
                    anchors.centerIn: parent
                    text: nextwallConfig.activePreview === "" ? "No candidate fetched" : "Candidate Preview"
                    color: "#ffffff"
                    font.pixelSize: 11
                }
            }
        }
    }

    function requestCandidate() {
        var key = keyInput.text.trim();
        if (!key) {
            nextwallConfig.infoMessage = "Error: Pixabay API Key is required.";
            return;
        }

        nextwallConfig.isBusy = true;
        nextwallConfig.infoMessage = "Querying Pixabay API...";

        var selectedCategory = nextwallConfig.cfg_Category || "Nature";
        var endpoint = Pixabay.getApiUrl(key, selectedCategory);

        var req = new XMLHttpRequest();
        req.open("GET", endpoint, true);
        req.onreadystatechange = function() {
            if (req.readyState === XMLHttpRequest.DONE) {
                if (req.status === 200) {
                    try {
                        var json = JSON.parse(req.responseText);
                        var images = Pixabay.parseCandidateUrls(json);
                        if (images.length === 0) {
                            nextwallConfig.isBusy = false;
                            nextwallConfig.infoMessage = "Error: No candidates found for " + selectedCategory;
                            return;
                        }

                        var chosenUrl = images[Math.floor(Math.random() * images.length)];
                        nextwallConfig.cfg_PreviewImage = chosenUrl;
                        nextwallConfig.activePreview = chosenUrl;
                        nextwallConfig.isBusy = false;
                        nextwallConfig.infoMessage = "Candidate loaded into preview! Click Apply Wallpaper.";
                    } catch (e) {
                        nextwallConfig.isBusy = false;
                        nextwallConfig.infoMessage = "Error parsing response: " + e.message;
                    }
                } else {
                    nextwallConfig.isBusy = false;
                    nextwallConfig.infoMessage = "Error fetching candidate (HTTP " + req.status + ").";
                }
            }
        };
        req.send();
    }

    function applyCandidate() {
        if (nextwallConfig.activePreview !== "") {
            nextwallConfig.cfg_Image = nextwallConfig.activePreview;
            nextwallConfig.configurationChanged();
            nextwallConfig.infoMessage = "Wallpaper applied to desktop!";
        }
    }
}
