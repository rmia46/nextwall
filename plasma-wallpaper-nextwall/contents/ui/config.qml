import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: root

    // Configuration properties
    property string cfg_ImageSource
    property alias cfg_SearchKeyword: keywordInput.text
    property string cfg_LastDownloadedTimestamp

    QQC2.ComboBox {
        id: sourceCombo
        Kirigami.FormData.label: "Wallpaper Source:"
        model: ["Bing", "Wallhaven", "NASA", "Pixabay", "Unsplash", "Pexels"]

        currentIndex: Math.max(0, model.indexOf(root.cfg_ImageSource))
        onActivated: {
            root.cfg_ImageSource = model[index];
        }
    }

    QQC2.TextField {
        id: keywordInput
        Kirigami.FormData.label: "Search Filter Term:"
        placeholderText: "e.g., mountains, minimal, nature"
        visible: root.cfg_ImageSource !== "Bing" && root.cfg_ImageSource !== "NASA"
    }

    QQC2.Button {
        text: "Fetch Next Wallpaper"
        icon.name: "media-skip-forward"
        onClicked: {
            root.cfg_LastDownloadedTimestamp = "0";
        }
    }
}
