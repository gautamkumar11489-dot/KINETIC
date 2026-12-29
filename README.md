<div align="center">
  <h1>KINETIC Browser</h1>
  <p><strong>Three Experiences • One 120Hz Dual-Engine Android Browser</strong></p>

  <p>
    <a href="https://github.com">
      <img src="https://shields.io" alt="Version 2.3.0" />
    </a>
    <img src="https://shields.io" alt="Platform Android" />
    <img src="https://shields.io" alt="Kotlin 1.9.24" />
    <img src="https://shields.io" alt="GeckoView 133" />
    <a href="https://github.com">
      <img src="https://shields.io" alt="GitHub Actions" />
    </a>
    <img src="https://shields.io" alt="MIT License" />
  </p>

  <p>
    <a href="#-three-experiences--one-browser">Three Experiences</a> •
    <a href="#-key-features">Features</a> •
    <a href="#-gesture-guide">Gestures</a> •
    <a href="#-architecture--tech-stack">Architecture</a> •
    <a href="#-installation">Installation</a> •
    <a href="#-cloud-build-github-actions">Cloud Build</a> •
    <a href="#-privacy-disclaimer">Privacy</a>
  </p>
</div>

---

## Overview

**KINETIC** (`com.kinetic.browser`) is a fast, privacy-first, **120Hz dual-engine Android browser** crafted in a custom **Glass-Obsidian & Ultraviolet** design system (`#06050C` obsidian, `#141022` tonal glass surfaces, `#9D4EDD` ultraviolet glow, and `#00D2FF` electric azure).

Built specifically for one-handed mobile ergonomics and reproducible zero-PC cloud compilation (`Setup.sh` + GitHub Actions), KINETIC pairs the low-RAM speed of **Turbo Chromium (`WebView`)** with the strict tracker isolation of lazy-loaded **Shield Gecko (`GeckoView 133`)**—unifying everyday browsing, distraction-free short-form video, and an ephemeral zero-trace Agent workspace inside a single application.

---

## Three Experiences • One Browser

Switch seamlessly between three purpose-built experiences using the **Unified Sliding Experience Capsule** on the Home screen or Menu Drawer:

| Experience | Engine Core | Designed For |
| :--- | :--- | :--- |
| **01. Normal Mode** | **Turbo Chromium** + **Shield Gecko** | Everyday 120Hz browsing with instant engine switching, process-isolated Private Mode, live Shield Telemetry, swipe tab navigation, PiP, and background playback. |
| **02. Reel Mode** | **Dedicated WebView Shell** | Distraction-free 2-tab Ultraviolet shell (**Reels** + **Inbox**) over official Instagram login with a live `00:00` session timer and `?igsh=`-stripped Clean Share. |
| **03. Agent Mode** | **Isolated `GeckoSession`** | Zero-trace tactical workspace launching into a native **Agent Command Hub** (**Brave Search** default) with a RAM-only Co-Pilot (offline `TextToSpeech` reader, Clean Links sanitizer, optional Gemini Q&A) and automatic local wipe on exit. |

---

## Key Features

### Dual-Engine & Privacy Protection
* **Lazy-Loaded GeckoView 133:** `GeckoRuntime` initializes strictly on demand—consuming **0 MB of Gecko RAM at startup** until a Shield, Private, or Agent session is opened.
* **True Private Mode Isolation:** Private tabs run exclusively in `GeckoSession` instances configured with `usePrivateMode(true)`, keeping normal Turbo tab cookies and logins completely untouched when private tabs close.
* **KINETIC Shield & Live Telemetry:**
  * O(1) `HashSet` domain/subdomain ad & tracker blocking in Turbo Chromium + `ContentBlocking.EtpLevel.STRICT` and a built-in WebExtension (`KINETIC Shield`) in Shield Gecko.
  * Real-time Home screen telemetry cards displaying animated **Trackers Blocked** counts and estimated **Data Saved**.
* **URL Sanitizer & HTTPS-First:** Strips tracking query parameters (`utm_*`, `fbclid`, `gclid`, `igsh`, `igshid`, and host-scoped `si` tokens) while preserving raw percent-encoding.
* **1-Tap Burn Session:** Long-press the raised center **K** orb (with confirmation dialog) to immediately close all open tabs and wipe cookies, caches, and local web storage.

### Media, Background Audio & Picture-in-Picture
* **Screen-Off & Background Audio:** Foreground `MediaPlaybackService` with `MediaSessionCompat` lock-screen controls (`Previous`, `Play/Pause`, `Next`) and user-intent playback protection so audio continues seamlessly when locking the screen or switching apps.
* **Edge-to-Edge Picture-in-Picture (PiP):** Supports automatic PiP on Home swipe (toggleable in Settings) and manual PiP from the Menu Drawer, hiding player overlays in PiP and restoring page layout cleanly on exit.
* **Immersive Fullscreen Video:** Automatically rotates 16:9 landscape videos into `SENSOR_LANDSCAPE` while keeping 9:16 vertical Shorts/Reels upright.

### 120Hz Glass-Obsidian UI & Full Browser Suite
* **One-Handed Bottom Dock:** `58dp` curved bottom navigation bar paired with a raised `64dp` center **K** orb and `48dp` minimum touch targets.
* **Full-Screen Searchable Managers:** Dedicated dark Ultraviolet screens for **History**, **Bookmarks**, and **Downloads** with live search filtering, timestamps, and individual item deletion.
* **Complete Settings & Tools:** Includes **Search Engine** selector (`Google`, `Brave Search`, `DuckDuckGo`, `Startpage`), **Default Engine** preference, **Auto-PiP** toggle, **HTTPS-First**, **Strict SSL**, **Fingerprint Protection**, **Reader Mode**, **Desktop Site**, inline **Find-in-Page**, **Page Translate**, long-press link/image context menus, and separate **Cache / Cookies / History** clearers.

---

## Gesture Guide

| Gesture | Location | Action |
| :--- | :--- | :--- |
| **Swipe Left / Right** | Bottom Dock or Top URL Bar | Slide smoothly between open tabs |
| **Swipe Left / Right** | Tab Card in Tab Switcher | Dismiss and close the tab card |
| **Pull Down** | Top of Webpage (`scrollY == 0`) | Reload active page |
| **Tap** | Center **K** Orb | Return active tab to KINETIC Home |
| **Long-Press** | Center **K** Orb | Trigger **Burn Session** confirmation wipe |
| **Long-Press** | Custom Speed-Dial Tile | Remove shortcut from Home grid |
| **Long-Press** | Webpage Link or Image | Open contextual actions (New Tab, Private Tab, Copy, Share, Save Image) |

---

## Screenshots

> *Add your device captures inside a `docs/screenshots/` folder in your repository to display them here:*

| Home & Telemetry | Reel Mode | Agent Command Hub |
| :---: | :---: | :---: |
| `docs/screenshots/home.png` | `docs/screenshots/reels.png` | `docs/screenshots/agent.png` |

---

## Architecture & Tech Stack

* **Language:** Kotlin `1.9.24`
* **Android SDK:** `compileSdk 34` • `targetSdk 34` • `minSdk 26` (Android 8.0+) • `arm64-v8a`
* **UI & Animation:** Native Android XML Layouts, Material Components `1.12.0`, `SwipeRefreshLayout 1.1.0`, `1.7dp` uniform stroke-line vector icons, and hardware-accelerated `120Hz` `ViewPropertyAnimator` / `OvershootInterpolator` choreography.
* **Browser Engines:**
  * Android System `WebView` + `androidx.webkit:webkit:1.11.0`
  * Mozilla `org.mozilla.geckoview:geckoview-arm64-v8a:133.0.20241209150345` + built-in WebExtension (`resource://android/assets/shield/`)

### Repository & Generated Project Layout
```text
KINETIC/
├── .github/workflows/build-apk.yml              # Automated Gradle 8.7 cloud build & release workflow
├── Setup.sh                                     # Self-contained full project generator script
├── README.md                                    # Project documentation
└── app/src/main/
    ├── AndroidManifest.xml                      # Permissions, PiP config, MediaPlayback FGS
    ├── assets/shield/                           # Built-in GeckoView WebExtension (adblock, YT & PiP bridge)
    ├── java/com/kinetic/browser/
    │   ├── KineticApplication.kt                # File-backed crash telemetry & recovery handler
    │   ├── KineticStore.kt                      # SharedPreferences persistence (settings, history, bookmarks)
    │   ├── UrlSanitizer.kt                      # Tracking parameter stripper, search routing & translate URLs
    │   ├── AdBlockList.kt                       # O(1) tracker & ad host matcher
    │   ├── BrowserTab.kt                        # Tab state & dual-engine TabManager
    │   ├── GeckoEngineHolder.kt                 # Lazy GeckoRuntime & native WebExtension message port
    │   ├── MediaPlaybackService.kt              # Android 14+ foreground service & MediaSession controls
    │   └── MainActivity.kt                      # Normal, Reel & Agent experiences + 120Hz UI controller
    └── res/                                     # Glass-Obsidian drawables, 1.7dp icons, animations & layouts
```

---

## Installation

1. Visit the [**Latest Releases**](https://github.com) page on your Android device (`arm64-v8a`, Android 8.0+).
2. Download **`KINETIC.apk`**.
3. Open the APK and enable **Install unknown apps** for your browser or file manager if prompted.
4. Launch **KINETIC** and allow notifications when prompted to enable lock-screen media controls and download progress notifications.

---

## Cloud Build (GitHub Actions)

KINETIC is engineered as a zero-PC, single-script generator pipeline:

1. Fork or clone [`gautamkumar11489-dot/KINETIC`](https://github.com).
2. Ensure **Settings → Actions → General → Workflow permissions** is set to **Read and write permissions**.
3. Push any update to `Setup.sh` on `main` (or run **Build & Release KINETIC APK** manually under the **Actions** tab).
