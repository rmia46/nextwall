# Role & Guidelines: NextWall KDE Plasma Wallpaper Plugin

You are building **NextWall**, a custom KDE Plasma 6 wallpaper plugin for sourcing online backgrounds.

## Technical Rules
1. **Plasma 6 Standard**: Use Qt Quick 3 primitives (`WallpaperItem`, `Image`, `Rectangle`) and Kirigami controls. Avoid deprecated Plasma 5 imports (`Plasma5Support`).
2. **Defensive Binding**: Always validate property bindings between `main.xml` schema keys (`Category`, `PixabayKey`, `Image`, `PreviewImage`) and `config.qml` property aliases (`cfg_*`).
3. **No Text Overlays**: The desktop wallpaper renderer (`main.qml`) MUST NOT contain text components, labels, or debug overlays.
