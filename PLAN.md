# Execution Roadmap: NextWall

- [x] **Manifest & Package Scaffolding**: KPackage layout (`plasma-wallpaper-nextwall/`) registered under ID `org.kde.plasma.nextwall`.
- [x] **Configuration Schema**: KConfig schema (`main.xml`) supporting `Category`, `PixabayKey`, `Image`, and `PreviewImage`.
- [x] **Pixabay Provider Module**: `contents/ui/pixabay.js` for query formatting and candidate URL parsing.
- [x] **Preview & Desktop Promotion UI**: `contents/ui/config.qml` with dynamic category selector, candidate preview canvas, and desktop application button.
- [x] **Pure Wallpaper Renderer**: `contents/ui/main.qml` using `WallpaperItem` + `#000000` solid background container and cross-fading `Image`.
