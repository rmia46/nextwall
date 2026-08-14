# Architectural Specification: NextWall (KDE Plasma 6 / Qt6)

## System Overview
NextWall is a lightweight, responsive KDE Plasma 6 wallpaper plugin built on standard Qt Quick 3 primitives and Kirigami controls.

```text
               ┌────────────────────────────────────────────────────────┐
               │                Kirigami Config UI                      │
               │   - Category Dropdown (Nature, Space, Cars, etc.)     │
               │   - Private Pixabay API Key Input                      │
               │   - Candidate Preview Frame (16:9)                    │
               │   - Candidate -> Desktop Promotion Action              │
               └───────────────────────────┬────────────────────────────┘
                                           │
                                           ▼
               ┌────────────────────────────────────────────────────────┐
               │           Modular JS Engine (pixabay.js)               │
               │   - Category query formatter                           │
               │   - Pixabay HD API response parser                     │
               └───────────────────────────┬────────────────────────────┘
                                           │
                                           ▼
               ┌────────────────────────────────────────────────────────┐
               │             Plasma 6 Wallpaper Renderer                │
               │   - Dark container (#0a0a10)                           │
               │   - Asynchronous Image with smooth cross-fade          │
               └───────────────────────────┴────────────────────────────┘
```
