<div align="center">
  <h1>KINETIC Browser</h1>
  <p><strong>Three Experiences • One 120Hz Dual-Engine Android Browser</strong></p>

  <p>
    <a href="https://github.com">
      <img src="https://shields.io" alt="Version 2.4.0" />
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
    <a href="#three-experiences--one-browser">Three Experiences</a> •
    <a href="#key-features">Features</a> •
    <a href="#gesture-guide">Gestures</a> •
    <a href="#screenshots">Screenshots</a> •
    <a href="#architecture--tech-stack">Architecture</a> •
    <a href="#installation">Installation</a> •
    <a href="#cloud-build-github-actions">Cloud Build</a>
  </p>
</div>

---

## Overview

**KINETIC** (`com.kinetic.browser`) is a fast, privacy-first, **120Hz dual-engine Android browser** featuring real **physics-driven spring motion (`DynamicAnimation`)**, a **Live 3-Theme Engine**, and zero-PC cloud compilation (`Setup.sh` + GitHub Actions).

Built for one-handed mobile ergonomics, KINETIC pairs the low-RAM responsiveness of **Turbo Chromium (`WebView`)** with the strict tracker isolation of lazy-loaded **Shield Gecko (`GeckoView 133`)**—unifying everyday browsing, distraction-free short-form video, and an offline + AI Agent Co-Pilot inside a single application.

---

## Three Experiences • One Browser

Switch seamlessly between three purpose-built experiences using the **Spring-Animated Sliding Experience Capsule** on the Home screen or Menu Drawer:

| Experience | Engine Core | Designed For |
| :--- | :--- | :--- |
| **01. Normal Mode** | **Turbo Chromium** + **Shield Gecko** | Everyday 120Hz browsing with domain-highlighted URLs, instant engine switching, process-isolated Private Mode, live Engine & Shield Telemetry, swipe tab navigation, PiP, and background playback. |
| **02. Reel Mode** | **Ad-Filtered WebView Shell** | Distraction-free 2-tab shell (**Reels** + **Inbox**) with blocked third-party cookies, `AdBlockList` filtering, **Zen Mode** overlay dimmer, **1.0x–2.0x** playback speed control, quick mute, and `?igsh=`-stripped Clean Share. |
| **03. Agent Mode** | **Isolated `GeckoSession`** | Zero-trace tactical workspace launching into a native **Agent Command Hub** (**Brave Search** default) with a **Co-Pilot** featuring keyless offline tools (**Local TL;DR + reading time**, **Clean Link Vault**, **1.0x–2.0x TTS Audio Player**) plus optional RAM-only **Gemini 2.5 Flash** Q&A. |

---

## Key Features

### Live 3-Theme Engine & Physics Motion
* **Instant Theme Switching (`KineticThemeManager`):** Switch live in Settings between **Ultraviolet Obsidian** (`#06050C` / `#9D4EDD`), **AMOLED Stealth** (`#000000` pure black / `#E2E8F0`), and **Electric Volt** (`#070A09` / `#C6FF00`).
* **Real Spring Physics & Haptics:** Powered by `androidx.dynamicanimation` (`SpringAnimation`) with tactile `HapticFeedbackConstants` on mode capsule switches, button presses, and tab swipes.
* **Cohesive Bottom Sheets & Monogram Tiles:** Styled KINETIC bottom sheets across all menus and confirmations, domain-highlighted URL bar (`SpannableString`), and crisp letter-monogram icons for custom Speed-Dial shortcuts.

### Dual-Engine & Privacy Protection
* **Lazy-Loaded GeckoView 133 with Safe Fallback:** `GeckoRuntime` initializes strictly on demand—consuming **0 MB of Gecko RAM at startup**—and gracefully falls back to Turbo Chromium if initialization fails on unsupported devices.
* **True Private Mode Isolation:** Private tabs run exclusively in `GeckoSession` instances configured with `usePrivateMode(true)`, keeping normal Turbo tab cookies and logins completely untouched.
* **KINETIC Shield & Document-Start Spoofing:**
  * O(1) `HashSet` domain/subdomain ad & tracker blocking in Turbo Chromium + `ContentBlocking.EtpLevel.STRICT` and a built-in WebExtension (`KINETIC Shield`) in Shield Gecko.
  * Early hardware/WebGL fingerprint protection injected via `WebViewCompat.addDocumentStartJavaScript`.
  * Real-time Home screen telemetry cards displaying animated **Trackers Blocked** counts and **Active Engine / Shield Status**.
* **URL Sanitizer, Branded Error Views & Burn Session:** Strips tracking query parameters (`utm_*`, `fbclid`, `gclid`, `igsh`, `igshid`, and host-scoped `si` tokens), displays inline error/SSL interstitials with **Retry** and **Switch Engine** actions, and offers 1-tap **Burn Session** from both the Menu Drawer and center **K** orb.

### Media, Background Audio & Picture-in-Picture
* **Screen-Off & Background Audio:** Android 12+ compliant foreground `MediaPlaybackService` with `MediaSessionCompat` lock-screen controls (`Previous`, `Play/Pause`, `Next`) and per-tab Gecko `MediaSession` tracking.
* **Edge-to-Edge Picture-in-Picture (PiP):** Supports automatic PiP on Home swipe (toggleable in Settings) and manual PiP from the Menu Drawer, hiding player overlays in PiP and restoring page layout cleanly on exit.
* **Immersive Fullscreen Video:** Automatically rotates 16:9 landscape videos into `SENSOR_LANDSCAPE` while keeping 9:16 vertical Shorts/Reels upright.

---

## Gesture Guide

| Gesture | Location | Action |
| :--- | :--- | :--- |
| **Swipe Left / Right** | Bottom Dock or Top URL Bar | Slide smoothly between open tabs |
| **Swipe Left / Right** | Tab Card in Tab Switcher | Dismiss and close the tab card with spring physics |
| **Pull Down** | Top of Webpage (`scrollY == 0`) | Reload active page |
| **Tap** | Center **K** Orb | Return active tab to KINETIC Home |
| **Long-Press** | Center **K** Orb | Trigger **Burn Session** confirmation wipe |
| **Long-Press** | Custom Speed-Dial Tile | Remove shortcut from Home grid |
| **Long-Press** | Webpage Link or Image | Open contextual actions (New Tab, Private Tab, Copy, Share, Save Image) |

---

## Screenshots

<p align="center">
  <img src="docs/screenshots/home.png" alt="Home & Telemetry" width="230" />
  <img src="docs/screenshots/reels.png" alt="Reel Mode" width="230" />
  <img src="docs/screenshots/agent.png" alt="Agent Command Hub" width="230" />
</p>

---

## Architecture & Tech Stack

* **Language:** Kotlin `1.9.24`
* **Android SDK:** `compileSdk 34` • `targetSdk 34` • `minSdk 26` (Android 8.0+) • `arm64-v8a`
* **UI & Animation:** Native Android XML Layouts, Material Components `1.12.0`, `DynamicAnimation 1.0.0` (`SpringAnimation`), `SwipeRefreshLayout 1.1.0`, and `1.7dp` uniform stroke-line vector icons.
* **Browser Engines:**
  * Android System `WebView` + `androidx.webkit:webkit:1.11.0`
  * Mozilla `org.mozilla.geckoview:geckoview-arm64-v8a:133.0.20241209150345` + built-in WebExtension (`resource://android/assets/shield/`)

### Repository & Generated Project Layout
```text
KINETIC/
├── .github/workflows/build-apk.yml              # Automated Gradle 8.7 cloud build & release workflow
├── Setup.sh                                     # Self-contained full project generator script (v2.4.0)
├── README.md                                    # Project documentation
├── docs/screenshots/                            # Device screenshots (home.png, reels.png, agent.png)
└── app/src/main/
    ├── AndroidManifest.xml                      # Permissions, PiP config, MediaPlayback FGS
    ├── assets/shield/                           # Built-in GeckoView WebExtension (adblock, YT & PiP bridge)
    ├── java/com/kinetic/browser/
    │   ├── KineticApplication.kt                # File-backed crash telemetry & recovery handler
    │   ├── KineticStore.kt                      # SharedPreferences persistence (themes, settings, history, downloads)
    │   ├── KineticThemeManager.kt               # Live 3-theme palette engine (Ultraviolet, AMOLED, Electric Volt)
    │   ├── UrlSanitizer.kt                      # Tracking parameter stripper, search routing & translate URLs
    │   ├── AdBlockList.kt                       # O(1) tracker & ad host matcher
    │   ├── BrowserTab.kt                        # Tab state & dual-engine TabManager
    │   ├── GeckoEngineHolder.kt                 # Lazy GeckoRuntime & native WebExtension message port
    │   ├── MediaPlaybackService.kt              # Android 14+ foreground service & MediaSession controls
    │   └── MainActivity.kt                      # Normal, Reel & Agent experiences + 120Hz spring UI controller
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
