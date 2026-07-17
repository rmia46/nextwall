# Architectural Plan: NextWall Wallpaper Hub (KDE Plasma 6 / Qt6)

This document outlines the phased execution strategy for constructing the **NextWall** wallpaper plugin for KDE Plasma 6.

## Phase 1: Environment & Package Manifest (Scaffolding)
- [ ] **Task 1.1**: Create the core KPackage folder layout structure:
  ```text
  plasma-wallpaper-nextwall/
  ├── metadata.json
  └── contents/
      ├── config/
      │   └── main.xml
      └── ui/
          ├── main.qml
          ├── config.qml
          └── providers.js     <-- Modular Engine Layer
  ```
- [ ] **Task 1.2**: Author `metadata.json` ensuring `KPackageStructure` is explicitly configured as `Plasma/Wallpaper`. Set the unique plugin ID to `org.kde.plasma.nextwall`.
- [ ] **Task 1.3**: Define the configuration schema inside `contents/config/main.xml`. Declare user properties:
  - `ImageSource` (String, default "Bing")
  - `SearchKeyword` (String, default "nature")
  - `PixabayKey`, `UnsplashKey`, `PexelsKey`, `NasaKey` (Strings, default empty)
  - `LastDownloadedTimestamp` (String, default "0")
  - `CurrentLocalPath` (String, default "")

## Phase 2: Configuration UI Setup (`config.qml`)
- [ ] **Task 2.1**: Build the user settings interface using QtQuick Controls (Column/Row Layouts).
- [ ] **Task 2.2**: Implement a dropdown menu (`ComboBox`) for selecting the active source: **Bing, Wallhaven, NASA, Pixabay, Unsplash, Pexels**.
- [ ] **Task 2.3**: Design dynamic input sections. Show a `TextField` for `SearchKeyword` *only* if the source supports filtering (Pixabay, Unsplash, Pexels, Wallhaven).
- [ ] **Task 2.4**: Add a security configuration tab with text fields for entering private API keys. Use an inline link to help users find where to get their free keys.
- [ ] **Task 2.5**: Place a primary action Button labeled **"Fetch Next Wallpaper"** using the `media-skip-forward` system icon to manually force an instant wallpaper rotation.

## Phase 3: Modular Provider Engine Architecture (`providers.js`)
- [ ] **Task 3.1**: Create a JavaScript module utilizing a dictionary wrapper mapping each platform to explicit URL builders and response parsers:
  ```javascript
  const Providers = {
      bing: {
          url: () => "https://bing.com",
          parse: (json) => "https://bing.com" + json.images[0].url
      },
      wallhaven: {
          url: (cfg) => `https://wallhaven.cc{cfg.query}&purity=100`,
          parse: (json) => json.data[Math.floor(Math.random() * json.data.length)].path
      },
      nasa: {
          url: (cfg) => {
              // Handle NASA APOD. Since it only updates once a day, 
              // query a random historical date if user requests a manual refresh.
              let targetUrl = `https://nasa.gov{cfg.key || 'DEMO_KEY'}`;
              if (cfg.isManualTrigger) {
                  let randomYear = Math.floor(Math.random() * (2025 - 2015 + 1)) + 2015;
                  let randomMonth = String(Math.floor(Math.random() * 12) + 1).padStart(2, '0');
                  let randomDay = String(Math.floor(Math.random() * 28) + 1).padStart(2, '0');
                  targetUrl += `&date=${randomYear}-${randomMonth}-${randomDay}`;
              }
              return targetUrl;
          },
          parse: (json) => json.hdurl || json.url
      },
      pixabay: {
          url: (cfg) => `https://pixabay.com{cfg.key}&q=${encodeURIComponent(cfg.query)}&orientation=horizontal&editors_choice=true`,
          parse: (json) => json.hits[Math.floor(Math.random() * json.hits.length)].largeImageURL
      },
      unsplash: {
          url: (cfg) => `https://unsplash.com{cfg.key}&query=${cfg.query}&orientation=landscape`,
          parse: (json) => json.urls.full
      },
      pexels: {
          url: (cfg) => `https://pexels.com{cfg.query}&orientation=landscape&per_page=40`,
          headers: (cfg) => ({ "Authorization": cfg.key }),
          parse: (json) => json.photos[Math.floor(Math.random() * json.photos.length)].src.original
      }
  }
  ```

## Phase 4: Network Fetch, Storage Caching, and Daily Automation
- [ ] **Task 4.1**: Implement the asynchronous network coordinator inside `main.qml` using `XMLHttpRequest`. Ensure it maps correct headers if required by the target provider (e.g., Pexels Authorization header).
- [ ] **Task 4.2**: Add defensive `try/catch` checks around all network loops. If a call fails due to an invalid user key or rate limit, automatically fall back to the public **Bing** endpoint.
- [ ] **Task 4.3**: Download images locally to a designated cache folder (e.g., `~/.cache/nextwall/current_wallpaper.jpg`). Write the file path string (`file://...`) directly into Plasma's canvas renderer.
- [ ] **Task 4.4**: Implement the Daily Cycle: Run a background QML `Timer` checking the system clock state every 30 minutes. If the delta between the system time and `LastDownloadedTimestamp` exceeds 24 hours (86,400 seconds), programmatically trigger a silent background refresh.

## Phase 5: Installation & Verification Tests
- [ ] **Task 5.1**: Register the engine using the Plasma package development CLI:
  ```bash
  kpackagetool6 --type Plasma/Wallpaper -i .
  ```
- [ ] **Task 5.2**: Launch desktop settings, activate **NextWall**, and run manual target verification across all 6 distinct network sources to confirm canvas rendering accuracy.

