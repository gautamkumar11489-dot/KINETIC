#!/usr/bin/env bash
set -euo pipefail

echo "Initializing KINETIC Browser v1.1.0 (com.kinetic.browser) Milestone 2 project..."

# Create directory tree
mkdir -p app/src/main/java/com/kinetic/browser
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/mipmap-anydpi-v26
mkdir -p app/src/main/assets/shield

# =============================================================================
# 1. Root Gradle Configuration
# =============================================================================
cat << 'EOF' > settings.gradle
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        maven { url "https://maven.mozilla.org/maven2/" }
    }
}

rootProject.name = "KINETIC"
include(":app")
EOF

cat << 'EOF' > build.gradle
plugins {
    id 'com.android.application' version '8.4.2' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.24' apply false
}
EOF

cat << 'EOF' > gradle.properties
org.gradle.jvmargs=-Xmx3072m -Dfile.encoding=UTF-8
org.gradle.parallel=true
org.gradle.caching=true
android.useAndroidX=true
android.enableJetifier=false
kotlin.code.style=official
android.nonTransitiveRClass=true
EOF

# =============================================================================
# 2. App Module Gradle Configuration (v1.1.0 / versionCode 2)
# =============================================================================
cat << 'EOF' > app/build.gradle
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}

android {
    namespace 'com.kinetic.browser'
    compileSdk 34

    defaultConfig {
        applicationId "com.kinetic.browser"
        minSdk 26
        targetSdk 34
        versionCode 2
        versionName "1.1.0"

        ndk {
            abiFilters "arm64-v8a"
        }
    }

    buildTypes {
        release {
            signingConfig signingConfigs.debug
            minifyEnabled false
            shrinkResources false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
        debug {
            minifyEnabled false
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = '17'
    }

    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }
}

dependencies {
    implementation 'androidx.core:core-ktx:1.13.1'
    implementation 'androidx.appcompat:appcompat:1.7.0'
    implementation 'com.google.android.material:material:1.12.0'
    implementation 'androidx.activity:activity-ktx:1.9.0'
    implementation 'androidx.webkit:webkit:1.11.0'
    implementation 'androidx.media:media:1.7.0'
    implementation 'org.mozilla.geckoview:geckoview:133.0.+'
}
EOF

cat << 'EOF' > app/proguard-rules.pro
-keep class org.mozilla.geckoview.** { *; }
-keep class com.kinetic.browser.** { *; }
EOF

# =============================================================================
# 3. AndroidManifest.xml (Android 14+ Media Playback Service + PiP)
# =============================================================================
cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.WAKE_LOCK" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:name=".SpotApplication"
        android:allowBackup="false"
        android:hardwareAccelerated="true"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:supportsRtl="true"
        android:theme="@style/Theme.Kinetic"
        android:usesCleartextTraffic="true">

        <activity
            android:name=".MainActivity"
            android:configChanges="keyboard|keyboardHidden|orientation|screenSize|screenLayout|smallestScreenSize|uiMode"
            android:exported="true"
            android:launchMode="singleTask"
            android:supportsPictureInPicture="true"
            android:windowSoftInputMode="adjustResize">

            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>

            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="http" />
                <data android:scheme="https" />
            </intent-filter>
        </activity>

        <service
            android:name=".MediaPlaybackService"
            android:exported="false"
            android:foregroundServiceType="mediaPlayback" />
    </application>
</manifest>
EOF

# =============================================================================
# 4. Neon Cyber-AI Color System, Strings & Themes (Zero Emojis)
# =============================================================================
cat << 'EOF' > app/src/main/res/values/colors.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="void_black">#07070A</color>
    <color name="elevated_surface">#101016</color>
    <color name="border_subtle">#1F202E</color>
    <color name="ice_white">#F4F5F8</color>
    <color name="muted_slate">#8A8D9F</color>
    <color name="metallic_slate">#3A3D4C</color>

    <!-- AI Tri-Neon Palette -->
    <color name="hyper_cyan">#00F0FF</color>
    <color name="neural_violet">#A855F7</color>
    <color name="neon_magenta">#FF2A6D</color>

    <color name="cyan_tint">#1A00F0FF</color>
    <color name="violet_tint">#1AA855F7</color>
    <color name="magenta_tint">#1AFF2A6D</color>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">KINETIC</string>
    <string name="omnibox_hint">Search DuckDuckGo or enter URL</string>
    <string name="turbo_label">TURBO</string>
    <string name="shield_label">SHIELD</string>
    <string name="new_turbo_tab">+ Turbo</string>
    <string name="new_shield_tab">+ Shield</string>
    <string name="open_tabs">Open Tabs</string>
    <string name="desktop_mode">Desktop site</string>
    <string name="burn_session">Burn session</string>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.Kinetic" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="android:windowBackground">@color/void_black</item>
        <item name="android:colorBackground">@color/void_black</item>
        <item name="colorPrimary">@color/hyper_cyan</item>
        <item name="colorPrimaryVariant">@color/void_black</item>
        <item name="colorOnPrimary">@color/void_black</item>
        <item name="colorSecondary">@color/neural_violet</item>
        <item name="colorSurface">@color/elevated_surface</item>
        <item name="colorOnSurface">@color/ice_white</item>
        <item name="android:statusBarColor">@color/void_black</item>
        <item name="android:navigationBarColor">@color/void_black</item>
        <item name="android:windowLightStatusBar">false</item>
    </style>

    <style name="KineticBottomSheetDialog" parent="Theme.MaterialComponents.BottomSheetDialog">
        <item name="android:windowIsFloating">false</item>
        <item name="android:statusBarColor">@android:color/transparent</item>
        <item name="android:navigationBarColor">@color/elevated_surface</item>
        <item name="bottomSheetStyle">@style/KineticBottomSheetStyle</item>
    </style>

    <style name="KineticBottomSheetStyle" parent="Widget.Design.BottomSheet.Modal">
        <item name="android:background">@drawable/bg_bottom_sheet</item>
    </style>
</resources>
EOF

# =============================================================================
# 5. Custom Geometric Vector Icons (24dp) & Adaptive App Icons
# =============================================================================
cat << 'EOF' > app/src/main/res/drawable/ic_launcher_background.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#07070A"
        android:pathData="M0,0h108v108h-108z" />
    <path
        android:fillColor="#101016"
        android:pathData="M18,10 H90 C94.4,10 98,13.6 98,18 V90 C98,94.4 94.4,98 90,98 H18 C13.6,98 10,94.4 10,90 V18 C10,13.6 13.6,10 18,10 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_launcher_foreground.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <!-- Brushed Metallic Slate Spine -->
    <path
        android:fillColor="#3A3D4C"
        android:pathData="M34,26 L46,26 L38,82 L26,82 Z" />
    <!-- Neural Violet Lower Prism Facet -->
    <path
        android:fillColor="#A855F7"
        android:pathData="M49,54 L61,54 L76,82 L61,82 Z" />
    <!-- Hyper Cyan Upper Kinetic Blade -->
    <path
        android:fillColor="#00F0FF"
        android:pathData="M43,53 L69,26 L83,26 L56,55 Z" />
    <!-- Hyper Cyan Leading Edge -->
    <path
        android:fillColor="#00F0FF"
        android:pathData="M41,26 L46,26 L38,82 L34,82 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

cat << 'EOF' > app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_kinetic_logo.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="76dp"
    android:height="76dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#101016"
        android:strokeColor="#1F202E"
        android:strokeWidth="2.5"
        android:pathData="M24,6 H84 C94,6 102,14 102,24 V84 C102,94 94,102 84,102 H24 C14,102 6,94 6,84 V24 C6,14 14,6 24,6 Z" />
    <path
        android:fillColor="#3A3D4C"
        android:pathData="M34,26 L46,26 L38,82 L26,82 Z" />
    <path
        android:fillColor="#A855F7"
        android:pathData="M49,54 L61,54 L76,82 L61,82 Z" />
    <path
        android:fillColor="#00F0FF"
        android:pathData="M43,53 L69,26 L83,26 L56,55 Z" />
    <path
        android:fillColor="#00F0FF"
        android:pathData="M41,26 L46,26 L38,82 L34,82 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_bolt.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00F0FF"
        android:pathData="M13.2,2 L4.5,13.2 H11.2 L9.8,22 L19.5,10.2 H12.6 L13.2,2 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_shield.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#A855F7"
        android:pathData="M12,2 L4,5.5 V11.4 C4,16.5 7.4,21.1 12,22.5 C16.6,21.1 20,16.5 20,11.4 V5.5 L12,2 Z M12,4.4 L17.8,6.9 V11.4 C17.8,15.3 15.3,18.9 12,20.2 C8.7,18.9 6.2,15.3 6.2,11.4 V6.9 L12,4.4 Z" />
    <path
        android:fillColor="#A855F7"
        android:pathData="M12,7 L8.5,8.5 V11.5 C8.5,14.1 10,16.4 12,17.4 C14,16.4 15.5,14.1 15.5,11.5 V8.5 L12,7 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_flame.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FF2A6D"
        android:pathData="M12.6,2.2 C12.6,2.2 17.5,6.1 17.5,11.2 C17.5,12.1 17.3,13 16.9,13.7 C17.8,12.9 18.4,11.6 18.4,10.2 C19.9,11.8 20.5,13.8 20.1,16 C19.4,19.4 16.3,22 12.6,22 C8.1,22 4.5,18.4 4.5,14 C4.5,10.4 7.1,7.5 9.2,5.3 C10.6,3.9 11.7,2.8 12.6,2.2 Z M12.2,12.4 C10.7,13.7 9.8,15 9.8,16.5 C9.8,18.1 11,19.2 12.5,19.2 C14.1,19.2 15.2,18 15.2,16.4 C15.2,14.9 14,13.6 12.2,12.4 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_lock.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00F0FF"
        android:pathData="M17,10 H16 V7 C16,4.8 14.2,3 12,3 C9.8,3 8,4.8 8,7 V10 H7 C5.9,10 5,10.9 5,12 V19 C5,20.1 5.9,21 7,21 H17 C18.1,21 19,20.1 19,19 V12 C19,10.9 18.1,10 17,10 Z M10,7 C10,5.9 10.9,5 12,5 C13.1,5 14,5.9 14,7 V10 H10 V7 Z M13,16.7 V18 H11 V16.7 C10.4,16.4 10,15.8 10,15 C10,13.9 10.9,13 12,13 C13.1,13 14,13.9 14,15 C14,15.8 13.6,16.4 13,16.7 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_desktop.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#8A8D9F"
        android:pathData="M21,3 H3 C1.9,3 1,3.9 1,5 V16 C1,17.1 1.9,18 3,18 H10 L8.5,20.5 V21 H15.5 V20.5 L14,18 H21 C22.1,18 23,17.1 23,16 V5 C23,3.9 22.1,3 21,3 Z M21,15.5 H3 V5.5 H21 V15.5 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_close.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#8A8D9F"
        android:pathData="M18.3,5.71 L12,12 L5.7,5.71 L4.29,7.12 L10.59,13.41 L4.29,19.71 L5.7,21.12 L12,14.83 L18.3,21.12 L19.71,19.71 L13.41,13.41 L19.71,7.12 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_tile_search.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00F0FF"
        android:pathData="M10.5,3 C6.36,3 3,6.36 3,10.5 C3,14.64 6.36,18 10.5,18 C12.24,18 13.84,17.4 15.12,16.4 L19.86,21.14 L21.27,19.73 L16.53,14.99 C17.46,13.73 18,12.18 18,10.5 C18,6.36 14.64,3 10.5,3 Z M10.5,5.2 C13.43,5.2 15.8,7.57 15.8,10.5 C15.8,13.43 13.43,15.8 10.5,15.8 C7.57,15.8 5.2,13.43 5.2,10.5 C5.2,7.57 7.57,5.2 10.5,5.2 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_tile_wiki.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F4F5F8"
        android:pathData="M3,5 H6.2 L8.7,14.5 L11,7 H13 L15.3,14.5 L17.8,5 H21 L16.7,19 H14.3 L12,11.6 L9.7,19 H7.3 L3,5 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_tile_code.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#A855F7"
        android:pathData="M8.7,16.6 L4.1,12 L8.7,7.4 L7.3,6 L1.3,12 L7.3,18 L8.7,16.6 Z M15.3,16.6 L19.9,12 L15.3,7.4 L16.7,6 L22.7,12 L16.7,18 L15.3,16.6 Z M13.4,5.2 L10.2,18.8 L11.9,19.2 L15.1,5.6 L13.4,5.2 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_tile_media.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FF2A6D"
        android:pathData="M21,6.5 C21,5.1 19.9,4 18.5,4 H5.5 C4.1,4 3,5.1 3,6.5 V17.5 C3,18.9 4.1,20 5.5,20 H18.5 C19.9,20 21,18.9 21,17.5 V6.5 Z M10,15.5 V8.5 L16,12 L10,15.5 Z" />
</vector>
EOF

# Media Notification Control Vectors
cat << 'EOF' > app/src/main/res/drawable/ic_play.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F4F5F8"
        android:pathData="M8,5 V19 L19,12 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_pause.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F4F5F8"
        android:pathData="M6,5 H10 V19 H6 Z M14,5 H18 V19 H14 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_prev.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F4F5F8"
        android:pathData="M6,6 H8 V18 H6 Z M9.5,12 L18,18 V6 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_next.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F4F5F8"
        android:pathData="M6,18 L14.5,12 L6,6 Z M16,6 H18 V18 H16 Z" />
</vector>
EOF

# UI Shapes (Zero blur, crisp 1dp Neon Cyber-AI borders)
cat << 'EOF' > app/src/main/res/drawable/bg_surface_card.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_surface" />
    <stroke android:width="1dp" android:color="@color/border_subtle" />
    <corners android:radius="14dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_omnibox.xml
<?xml version="1.0" encoding="utf-8"?>
<selector xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:state_focused="true">
        <shape android:shape="rectangle">
            <solid android:color="@color/void_black" />
            <stroke android:width="1.2dp" android:color="@color/hyper_cyan" />
            <corners android:radius="20dp" />
        </shape>
    </item>
    <item>
        <shape android:shape="rectangle">
            <solid android:color="@color/void_black" />
            <stroke android:width="1dp" android:color="@color/border_subtle" />
            <corners android:radius="20dp" />
        </shape>
    </item>
</selector>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_omnibox_focused.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/void_black" />
    <stroke android:width="1.2dp" android:color="@color/hyper_cyan" />
    <corners android:radius="20dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_turbo.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/cyan_tint" />
    <stroke android:width="1dp" android:color="@color/hyper_cyan" />
    <corners android:radius="18dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_shield.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/violet_tint" />
    <stroke android:width="1dp" android:color="@color/neural_violet" />
    <corners android:radius="18dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_burn.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/magenta_tint" />
    <stroke android:width="1dp" android:color="@color/neon_magenta" />
    <corners android:radius="18dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_counter.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/void_black" />
    <stroke android:width="1.5dp" android:color="@color/ice_white" />
    <corners android:radius="8dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_blocked_badge.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/violet_tint" />
    <stroke android:width="1dp" android:color="@color/neural_violet" />
    <corners android:radius="10dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_bottom_sheet.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_surface" />
    <stroke android:width="1dp" android:color="@color/border_subtle" />
    <corners android:topLeftRadius="20dp" android:topRightRadius="20dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_row_active_cyan.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/void_black" />
    <stroke android:width="1.2dp" android:color="@color/hyper_cyan" />
    <corners android:radius="12dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_row_active_violet.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/void_black" />
    <stroke android:width="1.2dp" android:color="@color/neural_violet" />
    <corners android:radius="12dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_row_inactive.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/void_black" />
    <stroke android:width="1dp" android:color="@color/border_subtle" />
    <corners android:radius="12dp" />
</shape>
EOF

# Hyper Cyan -> Neural Violet Progress Gradient
cat << 'EOF' > app/src/main/res/drawable/progress_volt.xml
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:id="@android:id/background">
        <shape>
            <solid android:color="@color/border_subtle" />
        </shape>
    </item>
    <item android:id="@android:id/progress">
        <clip>
            <shape>
                <gradient
                    android:angle="0"
                    android:endColor="@color/neural_violet"
                    android:startColor="@color/hyper_cyan"
                    android:type="linear" />
            </shape>
        </clip>
    </item>
</layer-list>
EOF

# =============================================================================
# 6. XML Layouts (100% Zero Emojis, Vector Icons Only)
# =============================================================================
cat << 'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/rootContainer"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/void_black"
    android:orientation="vertical">

    <!-- Main Viewport -->
    <FrameLayout
        android:id="@+id/viewportContainer"
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:background="@color/void_black">

        <FrameLayout
            android:id="@+id/engineHost"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:background="@color/void_black"
            android:visibility="gone" />

        <!-- Native KINETIC Home Start Screen -->
        <ScrollView
            android:id="@+id/homeScreen"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:background="@color/void_black"
            android:fillViewport="true"
            android:overScrollMode="never">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_horizontal"
                android:orientation="vertical"
                android:paddingStart="24dp"
                android:paddingTop="56dp"
                android:paddingEnd="24dp"
                android:paddingBottom="32dp">

                <ImageView
                    android:layout_width="76dp"
                    android:layout_height="76dp"
                    android:contentDescription="@string/app_name"
                    android:src="@drawable/ic_kinetic_logo" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="16dp"
                    android:letterSpacing="0.24"
                    android:text="KINETIC"
                    android:textColor="@color/ice_white"
                    android:textSize="26sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp"
                    android:letterSpacing="0.14"
                    android:text="DUAL-ENGINE  /  ZERO TELEMETRY"
                    android:textColor="@color/muted_slate"
                    android:textSize="11sp" />

                <!-- Session Trackers Blocked Pill -->
                <LinearLayout
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="24dp"
                    android:background="@drawable/bg_surface_card"
                    android:gravity="center_vertical"
                    android:orientation="horizontal"
                    android:paddingStart="14dp"
                    android:paddingTop="10dp"
                    android:paddingEnd="16dp"
                    android:paddingBottom="10dp">

                    <ImageView
                        android:layout_width="18dp"
                        android:layout_height="18dp"
                        android:contentDescription="@string/shield_label"
                        android:src="@drawable/ic_shield" />

                    <TextView
                        android:id="@+id/homeBlockedCountText"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="8dp"
                        android:text="0"
                        android:textColor="@color/neural_violet"
                        android:textSize="15sp"
                        android:textStyle="bold" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="6dp"
                        android:text="Ads &amp; Trackers Blocked"
                        android:textColor="@color/ice_white"
                        android:textSize="13sp" />
                </LinearLayout>

                <!-- 4 Quick-Launch Tiles (2x2 Grid, Vector Icons) -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="36dp"
                    android:orientation="horizontal">

                    <LinearLayout
                        android:id="@+id/tileDuckDuckGo"
                        android:layout_width="0dp"
                        android:layout_height="92dp"
                        android:layout_marginEnd="6dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_surface_card"
                        android:clickable="true"
                        android:focusable="true"
                        android:gravity="center"
                        android:orientation="vertical"
                        android:padding="12dp">

                        <ImageView
                            android:layout_width="26dp"
                            android:layout_height="26dp"
                            android:contentDescription="DuckDuckGo"
                            android:src="@drawable/ic_tile_search" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="8dp"
                            android:text="DuckDuckGo"
                            android:textColor="@color/ice_white"
                            android:textSize="13sp"
                            android:textStyle="bold" />
                    </LinearLayout>

                    <LinearLayout
                        android:id="@+id/tileWikipedia"
                        android:layout_width="0dp"
                        android:layout_height="92dp"
                        android:layout_marginStart="6dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_surface_card"
                        android:clickable="true"
                        android:focusable="true"
                        android:gravity="center"
                        android:orientation="vertical"
                        android:padding="12dp">

                        <ImageView
                            android:layout_width="26dp"
                            android:layout_height="26dp"
                            android:contentDescription="Wikipedia"
                            android:src="@drawable/ic_tile_wiki" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="8dp"
                            android:text="Wikipedia"
                            android:textColor="@color/ice_white"
                            android:textSize="13sp"
                            android:textStyle="bold" />
                    </LinearLayout>
                </LinearLayout>

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="12dp"
                    android:orientation="horizontal">

                    <LinearLayout
                        android:id="@+id/tileGitHub"
                        android:layout_width="0dp"
                        android:layout_height="92dp"
                        android:layout_marginEnd="6dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_surface_card"
                        android:clickable="true"
                        android:focusable="true"
                        android:gravity="center"
                        android:orientation="vertical"
                        android:padding="12dp">

                        <ImageView
                            android:layout_width="26dp"
                            android:layout_height="26dp"
                            android:contentDescription="GitHub"
                            android:src="@drawable/ic_tile_code" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="8dp"
                            android:text="GitHub"
                            android:textColor="@color/ice_white"
                            android:textSize="13sp"
                            android:textStyle="bold" />
                    </LinearLayout>

                    <LinearLayout
                        android:id="@+id/tileYouTube"
                        android:layout_width="0dp"
                        android:layout_height="92dp"
                        android:layout_marginStart="6dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_surface_card"
                        android:clickable="true"
                        android:focusable="true"
                        android:gravity="center"
                        android:orientation="vertical"
                        android:padding="12dp">

                        <ImageView
                            android:layout_width="26dp"
                            android:layout_height="26dp"
                            android:contentDescription="YouTube"
                            android:src="@drawable/ic_tile_media" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="8dp"
                            android:text="YouTube"
                            android:textColor="@color/ice_white"
                            android:textSize="13sp"
                            android:textStyle="bold" />
                    </LinearLayout>
                </LinearLayout>

                <TextView
                    android:id="@+id/homeEngineHint"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="28dp"
                    android:text="TURBO Chromium active  |  Tap engine badge for SHIELD Gecko"
                    android:textColor="@color/muted_slate"
                    android:textSize="11sp" />
            </LinearLayout>
        </ScrollView>
    </FrameLayout>

    <!-- Thin 2dp Neon Gradient Progress Bar -->
    <ProgressBar
        android:id="@+id/pageProgressBar"
        style="?android:attr/progressBarStyleHorizontal"
        android:layout_width="match_parent"
        android:layout_height="2dp"
        android:max="100"
        android:progress="0"
        android:progressDrawable="@drawable/progress_volt"
        android:visibility="invisible" />

    <!-- Single Clean 56dp One-Handed Bottom Thumb Bar -->
    <LinearLayout
        android:id="@+id/bottomBar"
        android:layout_width="match_parent"
        android:layout_height="56dp"
        android:background="@color/elevated_surface"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="8dp"
        android:paddingEnd="8dp">

        <!-- 1-Tap Engine Switcher Pill -->
        <FrameLayout
            android:id="@+id/engineTogglePill"
            android:layout_width="38dp"
            android:layout_height="36dp"
            android:background="@drawable/bg_pill_turbo"
            android:clickable="true"
            android:focusable="true">

            <ImageView
                android:id="@+id/engineToggleIcon"
                android:layout_width="20dp"
                android:layout_height="20dp"
                android:layout_gravity="center"
                android:contentDescription="@string/turbo_label"
                android:src="@drawable/ic_bolt" />
        </FrameLayout>

        <!-- Unified URL / Search Omnibox -->
        <LinearLayout
            android:id="@+id/omniboxContainer"
            android:layout_width="0dp"
            android:layout_height="40dp"
            android:layout_marginStart="6dp"
            android:layout_marginEnd="6dp"
            android:layout_weight="1"
            android:background="@drawable/bg_omnibox"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingStart="10dp"
            android:paddingEnd="6dp">

            <ImageView
                android:id="@+id/lockIcon"
                android:layout_width="14dp"
                android:layout_height="14dp"
                android:layout_marginEnd="6dp"
                android:contentDescription="HTTPS"
                android:src="@drawable/ic_lock"
                android:visibility="gone" />

            <EditText
                android:id="@+id/urlInput"
                android:layout_width="0dp"
                android:layout_height="match_parent"
                android:layout_weight="1"
                android:background="@android:color/transparent"
                android:ellipsize="end"
                android:hint="@string/omnibox_hint"
                android:imeOptions="actionGo"
                android:inputType="textUri"
                android:maxLines="1"
                android:selectAllOnFocus="true"
                android:singleLine="true"
                android:textColor="@color/ice_white"
                android:textColorHint="@color/muted_slate"
                android:textSize="13sp" />

            <!-- Compact Blocked Tracker Badge (Vector + Count) -->
            <LinearLayout
                android:id="@+id/tabBlockedBadge"
                android:layout_width="wrap_content"
                android:layout_height="22dp"
                android:layout_marginStart="4dp"
                android:background="@drawable/bg_blocked_badge"
                android:gravity="center_vertical"
                android:orientation="horizontal"
                android:paddingStart="5dp"
                android:paddingEnd="6dp"
                android:visibility="gone">

                <ImageView
                    android:layout_width="12dp"
                    android:layout_height="12dp"
                    android:contentDescription="@string/shield_label"
                    android:src="@drawable/ic_shield" />

                <TextView
                    android:id="@+id/tabBlockedCountText"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="3dp"
                    android:text="0"
                    android:textColor="@color/neural_violet"
                    android:textSize="10sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <!-- 1-Tap Desktop Site Toggle -->
            <ImageView
                android:id="@+id/desktopToggleBtn"
                android:layout_width="28dp"
                android:layout_height="28dp"
                android:layout_marginStart="2dp"
                android:clickable="true"
                android:contentDescription="@string/desktop_mode"
                android:focusable="true"
                android:padding="5dp"
                android:src="@drawable/ic_desktop"
                android:visibility="gone" />
        </LinearLayout>

        <!-- Tab Counter Button -->
        <TextView
            android:id="@+id/tabCounterBtn"
            android:layout_width="32dp"
            android:layout_height="32dp"
            android:layout_marginEnd="6dp"
            android:background="@drawable/bg_tab_counter"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:text="1"
            android:textColor="@color/ice_white"
            android:textSize="12sp"
            android:textStyle="bold" />

        <!-- 1-Tap Burn Wipe Button -->
        <FrameLayout
            android:id="@+id/burnButton"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:background="@drawable/bg_pill_burn"
            android:clickable="true"
            android:contentDescription="@string/burn_session"
            android:focusable="true">

            <ImageView
                android:layout_width="19dp"
                android:layout_height="19dp"
                android:layout_gravity="center"
                android:contentDescription="@string/burn_session"
                android:src="@drawable/ic_flame" />
        </FrameLayout>
    </LinearLayout>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_tab_switcher.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:background="@drawable/bg_bottom_sheet"
    android:orientation="vertical"
    android:paddingStart="16dp"
    android:paddingTop="14dp"
    android:paddingEnd="16dp"
    android:paddingBottom="24dp">

    <View
        android:layout_width="36dp"
        android:layout_height="4dp"
        android:layout_gravity="center_horizontal"
        android:layout_marginBottom="14dp"
        android:background="@color/border_subtle" />

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingBottom="12dp">

        <TextView
            android:id="@+id/tabSheetHeader"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:text="@string/open_tabs"
            android:textColor="@color/ice_white"
            android:textSize="15sp"
            android:textStyle="bold" />

        <LinearLayout
            android:id="@+id/newTurboTabBtn"
            android:layout_width="wrap_content"
            android:layout_height="34dp"
            android:layout_marginEnd="8dp"
            android:background="@drawable/bg_pill_turbo"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingStart="10dp"
            android:paddingEnd="12dp">

            <ImageView
                android:layout_width="14dp"
                android:layout_height="14dp"
                android:contentDescription="@string/new_turbo_tab"
                android:src="@drawable/ic_bolt" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="4dp"
                android:text="@string/new_turbo_tab"
                android:textColor="@color/hyper_cyan"
                android:textSize="12sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/newShieldTabBtn"
            android:layout_width="wrap_content"
            android:layout_height="34dp"
            android:background="@drawable/bg_pill_shield"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingStart="10dp"
            android:paddingEnd="12dp">

            <ImageView
                android:layout_width="14dp"
                android:layout_height="14dp"
                android:contentDescription="@string/new_shield_tab"
                android:src="@drawable/ic_shield" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="4dp"
                android:text="@string/new_shield_tab"
                android:textColor="@color/neural_violet"
                android:textSize="12sp"
                android:textStyle="bold" />
        </LinearLayout>
    </LinearLayout>

    <ScrollView
        android:layout_width="match_parent"
        android:layout_height="wrap_content">

        <LinearLayout
            android:id="@+id/tabListContainer"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical" />
    </ScrollView>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/item_tab_row.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/tabRowRoot"
    android:layout_width="match_parent"
    android:layout_height="56dp"
    android:layout_marginBottom="8dp"
    android:background="@drawable/bg_tab_row_inactive"
    android:clickable="true"
    android:focusable="true"
    android:gravity="center_vertical"
    android:orientation="horizontal"
    android:paddingStart="10dp"
    android:paddingEnd="8dp">

    <FrameLayout
        android:id="@+id/tabEngineBadgeContainer"
        android:layout_width="32dp"
        android:layout_height="32dp"
        android:background="@drawable/bg_pill_turbo">

        <ImageView
            android:id="@+id/tabEngineBadgeIcon"
            android:layout_width="16dp"
            android:layout_height="16dp"
            android:layout_gravity="center"
            android:contentDescription="@string/turbo_label"
            android:src="@drawable/ic_bolt" />
    </FrameLayout>

    <LinearLayout
        android:layout_width="0dp"
        android:layout_height="wrap_content"
        android:layout_marginStart="10dp"
        android:layout_marginEnd="8dp"
        android:layout_weight="1"
        android:orientation="vertical">

        <TextView
            android:id="@+id/tabTitle"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:ellipsize="end"
            android:maxLines="1"
            android:text="KINETIC Home"
            android:textColor="@color/ice_white"
            android:textSize="13sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tabUrl"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:ellipsize="end"
            android:maxLines="1"
            android:text="kinetic://home"
            android:textColor="@color/muted_slate"
            android:textSize="11sp" />
    </LinearLayout>

    <ImageView
        android:id="@+id/tabCloseBtn"
        android:layout_width="34dp"
        android:layout_height="34dp"
        android:clickable="true"
        android:contentDescription="Close tab"
        android:focusable="true"
        android:padding="9dp"
        android:src="@drawable/ic_close" />
</LinearLayout>
EOF

# =============================================================================
# 7. Bundled GeckoView Shield WebExtension + YouTube 0ms Ad-Skipper
# =============================================================================
cat << 'EOF' > app/src/main/assets/shield/manifest.json
{
  "manifest_version": 2,
  "name": "KINETIC Shield",
  "version": "1.1.0",
  "description": "Zero-telemetry ad/tracker blocker and YouTube 0ms ad-skipper for KINETIC Shield Mode.",
  "browser_specific_settings": {
    "gecko": {
      "id": "kinetic-shield@kinetic.browser"
    }
  },
  "permissions": [
    "webRequest",
    "webRequestBlocking",
    "<all_urls>",
    "geckoViewAddons",
    "nativeMessaging"
  ],
  "background": {
    "scripts": ["background.js"]
  },
  "content_scripts": [
    {
      "matches": [
        "*://*.youtube.com/*",
        "*://youtube.com/*"
      ],
      "js": ["youtube_shield.js"],
      "run_at": "document_start"
    }
  ]
}
EOF

cat << 'EOF' > app/src/main/assets/shield/background.js
(function () {
  "use strict";

  const BLOCKED_PATTERNS = [
    "*://*.doubleclick.net/*",
    "*://doubleclick.net/*",
    "*://*.googlesyndication.com/*",
    "*://googlesyndication.com/*",
    "*://*.googleadservices.com/*",
    "*://googleadservices.com/*",
    "*://*.google-analytics.com/*",
    "*://google-analytics.com/*",
    "*://*.googletagmanager.com/*",
    "*://googletagmanager.com/*",
    "*://static.doubleclick.net/*",
    "*://s0.2mdn.net/*",
    "*://pubads.g.doubleclick.net/*",
    "*://imasdk.googleapis.com/*",
    "*://*.facebook.net/*",
    "*://facebook.net/*",
    "*://*.scorecardresearch.com/*",
    "*://scorecardresearch.com/*",
    "*://*.ads-twitter.com/*",
    "*://ads-twitter.com/*",
    "*://*.amazon-adsystem.com/*",
    "*://amazon-adsystem.com/*",
    "*://*.taboola.com/*",
    "*://taboola.com/*",
    "*://*.outbrain.com/*",
    "*://outbrain.com/*",
    "*://*.criteo.com/*",
    "*://criteo.com/*"
  ];

  browser.webRequest.onBeforeRequest.addListener(
    function (details) {
      try {
        browser.runtime.sendNativeMessage("kinetic_shield", {
          type: "blocked",
          url: details.url || ""
        });
      } catch (e) {
        // Native channel optional
      }
      return { cancel: true };
    },
    { urls: BLOCKED_PATTERNS },
    ["blocking"]
  );
})();
EOF

cat << 'EOF' > app/src/main/assets/shield/youtube_shield.js
(function () {
  "use strict";
  if (window.__kineticYtShield) return;
  window.__kineticYtShield = true;

  // Keep YouTube background playback active when screen locks
  try {
    var blockVis = function (e) {
      e.stopImmediatePropagation();
    };
    window.addEventListener("visibilitychange", blockVis, true);
    document.addEventListener("visibilitychange", blockVis, true);
    window.addEventListener("webkitvisibilitychange", blockVis, true);
    document.addEventListener("webkitvisibilitychange", blockVis, true);
    Object.defineProperty(document, "hidden", {
      get: function () { return false; },
      configurable: true
    });
    Object.defineProperty(document, "visibilityState", {
      get: function () { return "visible"; },
      configurable: true
    });
  } catch (e) {}

  var STYLE_ID = "kinetic-yt-cosmetic-shield";
  function injectCosmeticCss() {
    if (document.getElementById(STYLE_ID)) return;
    var style = document.createElement("style");
    style.id = STYLE_ID;
    style.textContent = [
      "ytd-ad-slot-renderer,",
      "ytm-promoted-sparkles-web-renderer,",
      "ytd-promoted-sparkles-web-renderer,",
      "ytd-display-ad-renderer,",
      "ytm-companion-ad-renderer,",
      "ytd-in-feed-ad-layout-renderer,",
      "#masthead-ad,",
      ".ytp-ad-overlay-container,",
      ".ytp-ad-image-overlay,",
      "ytm-promoted-video-renderer { display: none !important; }"
    ].join("\n");
    (document.head || document.documentElement).appendChild(style);
  }

  var wasMutedBeforeAd = null;

  function sweepAds() {
    try {
      injectCosmeticCss();

      var skipSelectors = [
        ".ytp-ad-skip-button",
        ".ytp-ad-skip-button-modern",
        ".ytp-skip-ad-button",
        ".ytp-ad-skip-button-slot button"
      ];
      for (var i = 0; i < skipSelectors.length; i++) {
        var btn = document.querySelector(skipSelectors[i]);
        if (btn && btn.offsetParent !== null) {
          btn.click();
        }
      }

      var player = document.querySelector(".html5-video-player");
      var video = document.querySelector("video.html5-main-video") || document.querySelector("video");
      if (player && video) {
        var isAdShowing =
          player.classList.contains("ad-showing") ||
          player.classList.contains("ad-interrupting");

        if (isAdShowing) {
          if (wasMutedBeforeAd === null) {
            wasMutedBeforeAd = video.muted;
          }
          video.muted = true;
          if (isFinite(video.duration) && video.duration > 0) {
            video.currentTime = video.duration;
          }
        } else if (wasMutedBeforeAd !== null) {
          video.muted = wasMutedBeforeAd;
          wasMutedBeforeAd = null;
        }
      }
    } catch (e) {
      // Non-blocking guard
    }
  }

  window.addEventListener("DOMContentLoaded", sweepAds);
  setInterval(sweepAds, 200);
  sweepAds();
})();
EOF

# =============================================================================
# 8. Kotlin Source Files
# =============================================================================

# SpotApplication.kt — File-backed crash handler
cat << 'EOF' > app/src/main/java/com/kinetic/browser/SpotApplication.kt
package com.kinetic.browser

import android.app.Application
import android.content.Context
import java.io.File
import java.io.PrintWriter
import java.io.StringWriter
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class SpotApplication : Application() {

    override fun onCreate() {
        super.onCreate()
        val previousHandler = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
            try {
                val sw = StringWriter()
                val pw = PrintWriter(sw)
                val timestamp = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(Date())
                pw.println("KINETIC Crash Report ($timestamp)")
                pw.println("Thread: ${thread.name}")
                pw.println()
                throwable.printStackTrace(pw)
                pw.flush()
                getCrashFile(applicationContext).writeText(sw.toString())
            } catch (_: Exception) {
                // Never throw inside uncaught exception handler
            } finally {
                previousHandler?.uncaughtException(thread, throwable)
            }
        }
    }

    companion object {
        private const val CRASH_LOG_FILE = "kinetic_last_crash.txt"

        private fun getCrashFile(context: Context): File =
            File(context.filesDir, CRASH_LOG_FILE)

        fun consumeCrashLog(context: Context): String? {
            val file = getCrashFile(context)
            if (!file.exists()) return null
            val content = try {
                file.readText()
            } catch (_: Exception) {
                null
            }
            try {
                file.delete()
            } catch (_: Exception) {
            }
            return content?.takeIf { it.isNotBlank() }
        }
    }
}
EOF

# UrlSanitizer.kt — Tracking query parameter stripper + omnibox resolver
cat << 'EOF' > app/src/main/java/com/kinetic/browser/UrlSanitizer.kt
package com.kinetic.browser

import android.net.Uri
import java.util.Locale

object UrlSanitizer {

    const val HOME_URL = "kinetic://home"

    private val TRACKING_PARAMS = setOf(
        "utm_source",
        "utm_medium",
        "utm_campaign",
        "utm_term",
        "utm_content",
        "fbclid",
        "gclid",
        "msclkid",
        "mc_eid",
        "igshid",
        "si"
    )

    private val DOMAIN_REGEX = Regex(
        "^(localhost|[a-zA-Z0-9-]+(\\.[a-zA-Z0-9-]+)+)(:\\d{1,5})?(/.*)?$"
    )

    fun normalizeInput(rawInput: String): String {
        val trimmed = rawInput.trim()
        if (trimmed.isEmpty() || trimmed.equals(HOME_URL, ignoreCase = true)) {
            return HOME_URL
        }

        val lower = trimmed.lowercase(Locale.US)
        if (lower.startsWith("http://") || lower.startsWith("https://")) {
            return sanitize(trimmed)
        }

        if (!trimmed.contains(" ") && DOMAIN_REGEX.matches(trimmed)) {
            return sanitize("https://$trimmed")
        }

        return "https://duckduckgo.com/?q=${Uri.encode(trimmed)}"
    }

    fun sanitize(url: String): String {
        if (url.isBlank() || url.equals(HOME_URL, ignoreCase = true)) {
            return url
        }
        val uri = try {
            Uri.parse(url)
        } catch (_: Exception) {
            return url
        }
        val scheme = uri.scheme?.lowercase(Locale.US)
        if (scheme != "http" && scheme != "https") {
            return url
        }
        if (uri.encodedQuery.isNullOrEmpty()) {
            return url
        }

        val paramNames = try {
            uri.queryParameterNames
        } catch (_: Exception) {
            return url
        }

        val hasTracking = paramNames.any { it.lowercase(Locale.US) in TRACKING_PARAMS }
        if (!hasTracking) {
            return url
        }

        val builder = uri.buildUpon().clearQuery()
        for (name in paramNames) {
            if (name.lowercase(Locale.US) !in TRACKING_PARAMS) {
                val values = uri.getQueryParameters(name)
                if (values.isEmpty()) {
                    builder.appendQueryParameter(name, "")
                } else {
                    for (value in values) {
                        builder.appendQueryParameter(name, value)
                    }
                }
            }
        }
        return builder.build().toString()
    }

    fun extractHost(url: String): String {
        if (url == HOME_URL) return HOME_URL
        return try {
            Uri.parse(url).host?.removePrefix("www.") ?: url
        } catch (_: Exception) {
            url
        }
    }

    fun isYouTubeUrl(url: String?): Boolean {
        if (url.isNullOrBlank()) return false
        val host = try {
            Uri.parse(url).host?.lowercase(Locale.US)
        } catch (_: Exception) {
            null
        } ?: return false
        return host == "youtube.com" || host.endsWith(".youtube.com")
    }
}
EOF

# AdBlockList.kt — Expanded Brave-Style & YouTube Ad-Server Blocklist
cat << 'EOF' > app/src/main/java/com/kinetic/browser/AdBlockList.kt
package com.kinetic.browser

import android.net.Uri
import java.util.Locale

object AdBlockList {

    private val BLOCKED_DOMAINS = setOf(
        "doubleclick.net",
        "static.doubleclick.net",
        "pubads.g.doubleclick.net",
        "googlesyndication.com",
        "pagead2.googlesyndication.com",
        "googleadservices.com",
        "adservice.google.com",
        "google-analytics.com",
        "googletagmanager.com",
        "imasdk.googleapis.com",
        "s0.2mdn.net",
        "ads.youtube.com",
        "facebook.net",
        "connect.facebook.net",
        "pixel.facebook.com",
        "scorecardresearch.com",
        "ads-twitter.com",
        "amazon-adsystem.com",
        "analytics.tiktok.com",
        "ads.yahoo.com",
        "taboola.com",
        "outbrain.com",
        "criteo.com",
        "pubmatic.com",
        "rubiconproject.com",
        "openx.net",
        "quantserve.com",
        "hotjar.com",
        "mixpanel.com",
        "segment.io",
        "amplitude.com"
    )

    fun isBlocked(url: String?): Boolean {
        if (url.isNullOrBlank()) return false
        val host = try {
            Uri.parse(url).host?.lowercase(Locale.US)
        } catch (_: Exception) {
            null
        } ?: return false

        if (host in BLOCKED_DOMAINS) return true

        var dotIndex = host.indexOf('.')
        while (dotIndex != -1) {
            val parent = host.substring(dotIndex + 1)
            if (parent in BLOCKED_DOMAINS) return true
            dotIndex = host.indexOf('.', dotIndex + 1)
        }
        return false
    }
}
EOF

# BrowserTab.kt & TabManager.kt (includes isDesktopMode)
cat << 'EOF' > app/src/main/java/com/kinetic/browser/BrowserTab.kt
package com.kinetic.browser

import java.util.UUID

enum class EngineType {
    TURBO_CHROMIUM,
    SHIELD_GECKO
}

data class BrowserTab(
    val id: String = UUID.randomUUID().toString(),
    var url: String = UrlSanitizer.HOME_URL,
    var title: String = "KINETIC Home",
    var blockedCount: Int = 0,
    var engineType: EngineType = EngineType.TURBO_CHROMIUM,
    var isDesktopMode: Boolean = false,
    var progress: Int = 0,
    var isLoading: Boolean = false,
    var canGoBack: Boolean = false,
    var canGoForward: Boolean = false
) {
    val isHome: Boolean
        get() = url == UrlSanitizer.HOME_URL
}

class TabManager {

    private val _tabs = mutableListOf(BrowserTab())
    val tabs: List<BrowserTab>
        get() = _tabs

    var activeIndex: Int = 0
        private set

    var sessionBlockedCount: Int = 0
        private set

    val activeTab: BrowserTab
        get() = _tabs[activeIndex.coerceIn(0, _tabs.lastIndex)]

    fun createTab(
        url: String = UrlSanitizer.HOME_URL,
        engineType: EngineType = EngineType.TURBO_CHROMIUM
    ): BrowserTab {
        val tab = BrowserTab(
            url = url,
            title = if (url == UrlSanitizer.HOME_URL) "KINETIC Home" else url,
            engineType = engineType
        )
        _tabs.add(tab)
        activeIndex = _tabs.lastIndex
        return tab
    }

    fun selectTab(index: Int): BrowserTab? {
        if (index !in _tabs.indices) return null
        activeIndex = index
        return _tabs[activeIndex]
    }

    fun switchRelative(delta: Int): BrowserTab? {
        if (_tabs.size <= 1) return null
        val next = (activeIndex + delta + _tabs.size) % _tabs.size
        activeIndex = next
        return _tabs[activeIndex]
    }

    fun closeTab(tabId: String): BrowserTab? {
        val idx = _tabs.indexOfFirst { it.id == tabId }
        if (idx == -1) return null
        val removed = _tabs.removeAt(idx)
        if (_tabs.isEmpty()) {
            _tabs.add(BrowserTab())
            activeIndex = 0
        } else if (activeIndex >= _tabs.size) {
            activeIndex = _tabs.lastIndex
        } else if (idx < activeIndex) {
            activeIndex -= 1
        }
        return removed
    }

    fun incrementBlocked(tabId: String) {
        sessionBlockedCount += 1
        _tabs.firstOrNull { it.id == tabId }?.let {
            it.blockedCount += 1
        }
    }

    fun toggleActiveEngine(): EngineType {
        val tab = activeTab
        val next = if (tab.engineType == EngineType.TURBO_CHROMIUM) {
            EngineType.SHIELD_GECKO
        } else {
            EngineType.TURBO_CHROMIUM
        }
        tab.engineType = next
        return next
    }

    fun resetAllForBurn(): List<String> {
        val removedIds = _tabs.map { it.id }
        _tabs.clear()
        _tabs.add(BrowserTab(engineType = EngineType.TURBO_CHROMIUM))
        activeIndex = 0
        sessionBlockedCount = 0
        return removedIds
    }
}
EOF

# GeckoEngineHolder.kt — Strictly Lazy-Loaded GeckoRuntime + Bundled Shield WebExtension
cat << 'EOF' > app/src/main/java/com/kinetic/browser/GeckoEngineHolder.kt
package com.kinetic.browser

import android.content.Context
import org.mozilla.geckoview.ContentBlocking
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoRuntimeSettings
import org.mozilla.geckoview.StorageController
import org.mozilla.geckoview.WebExtension

object GeckoEngineHolder {

    private const val SHIELD_EXT_URI = "resource://android/assets/shield/"
    private const val SHIELD_EXT_ID = "kinetic-shield@kinetic.browser"

    @Volatile
    private var runtime: GeckoRuntime? = null

    @Volatile
    private var extensionInstalled: Boolean = false

    @Volatile
    var onExtensionBlocked: (() -> Unit)? = null

    val isInitialized: Boolean
        get() = runtime != null

    @Synchronized
    fun getOrCreateRuntime(context: Context): GeckoRuntime {
        runtime?.let { return it }

        val contentBlockingSettings = ContentBlocking.Settings.Builder()
            .antiTracking(ContentBlocking.AntiTracking.STRICT)
            .cookieBehavior(ContentBlocking.CookieBehavior.ACCEPT_FIRST_PARTY)
            .strictSocialTrackingProtection(true)
            .enhancedTrackingProtectionLevel(ContentBlocking.EtpLevel.STRICT)
            .build()

        val settings = GeckoRuntimeSettings.Builder()
            .contentBlocking(contentBlockingSettings)
            .preferredColorScheme(GeckoRuntimeSettings.COLOR_SCHEME_DARK)
            .javaScriptEnabled(true)
            .build()

        val created = GeckoRuntime.create(context.applicationContext, settings)
        runtime = created
        installShieldExtension(created)
        return created
    }

    private fun installShieldExtension(geckoRuntime: GeckoRuntime) {
        if (extensionInstalled) return
        extensionInstalled = true

        val messageDelegate = object : WebExtension.MessageDelegate {
            override fun onMessage(
                nativeApp: String,
                message: Any,
                sender: WebExtension.MessageSender
            ): GeckoResult<Any>? {
                onExtensionBlocked?.invoke()
                return null
            }
        }

        geckoRuntime.webExtensionController
            .ensureBuiltIn(SHIELD_EXT_URI, SHIELD_EXT_ID)
            .accept(
                { extension ->
                    extension?.setMessageDelegate(messageDelegate, "kinetic_shield")
                },
                { _ ->
                    // ETP_STRICT remains active even if extension install fails
                }
            )
    }

    fun clearStorageIfInitialized() {
        runtime?.storageController?.clearData(StorageController.ClearFlags.ALL)
    }
}
EOF

# MediaPlaybackService.kt — Android 14+ Foreground Media Service + Lock-Screen MediaSessionCompat
cat << 'EOF' > app/src/main/java/com/kinetic/browser/MediaPlaybackService.kt
package com.kinetic.browser

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.support.v4.media.MediaMetadataCompat
import android.support.v4.media.session.MediaSessionCompat
import android.support.v4.media.session.PlaybackStateCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import androidx.media.app.NotificationCompat.MediaStyle

class MediaPlaybackService : Service() {

    private lateinit var mediaSession: MediaSessionCompat
    private var wakeLock: PowerManager.WakeLock? = null
    private var currentTitle: String = "KINETIC Media"
    private var currentSubtitle: String = "Background Playback"
    private var isPlaying: Boolean = false
    private var isForegroundStarted: Boolean = false

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        initMediaSession()
    }

    private fun initMediaSession() {
        mediaSession = MediaSessionCompat(this, "KineticMediaSession").apply {
            setCallback(object : MediaSessionCompat.Callback() {
                override fun onPlay() {
                    onPlayPauseCommand?.invoke()
                }

                override fun onPause() {
                    onPlayPauseCommand?.invoke()
                }

                override fun onSkipToNext() {
                    onNextCommand?.invoke()
                }

                override fun onSkipToPrevious() {
                    onPrevCommand?.invoke()
                }

                override fun onStop() {
                    stopPlaybackService()
                }
            })
            isActive = true
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!isForegroundStarted) {
            promoteForeground()
        }
        when (intent?.action) {
            ACTION_UPDATE -> {
                currentTitle = intent.getStringExtra(EXTRA_TITLE)?.takeIf { it.isNotBlank() }
                    ?: "KINETIC Media"
                currentSubtitle = intent.getStringExtra(EXTRA_SUBTITLE)?.takeIf { it.isNotBlank() }
                    ?: "Background Playback"
                isPlaying = intent.getBooleanExtra(EXTRA_IS_PLAYING, true)
                updateWakeLock(isPlaying)
                updateSessionState()
                promoteForeground()
            }
            ACTION_PLAY_PAUSE -> {
                onPlayPauseCommand?.invoke()
            }
            ACTION_PREV -> {
                onPrevCommand?.invoke()
            }
            ACTION_NEXT -> {
                onNextCommand?.invoke()
            }
            ACTION_STOP -> {
                stopPlaybackService()
            }
        }
        return START_NOT_STICKY
    }

    private fun updateWakeLock(playing: Boolean) {
        try {
            if (playing) {
                if (wakeLock == null) {
                    val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
                    wakeLock = pm?.newWakeLock(
                        PowerManager.PARTIAL_WAKE_LOCK,
                        "KINETIC::MediaPlaybackLock"
                    )
                }
                if (wakeLock?.isHeld == false) {
                    wakeLock?.acquire(4 * 60 * 60 * 1000L)
                }
            } else {
                if (wakeLock?.isHeld == true) {
                    wakeLock?.release()
                }
            }
        } catch (_: Exception) {
        }
    }

    private fun updateSessionState() {
        val state = if (isPlaying) {
            PlaybackStateCompat.STATE_PLAYING
        } else {
            PlaybackStateCompat.STATE_PAUSED
        }
        val playbackState = PlaybackStateCompat.Builder()
            .setActions(
                PlaybackStateCompat.ACTION_PLAY or
                    PlaybackStateCompat.ACTION_PAUSE or
                    PlaybackStateCompat.ACTION_PLAY_PAUSE or
                    PlaybackStateCompat.ACTION_SKIP_TO_NEXT or
                    PlaybackStateCompat.ACTION_SKIP_TO_PREVIOUS or
                    PlaybackStateCompat.ACTION_STOP
            )
            .setState(state, PlaybackStateCompat.PLAYBACK_POSITION_UNKNOWN, 1.0f)
            .build()

        mediaSession.setPlaybackState(playbackState)
        mediaSession.setMetadata(
            MediaMetadataCompat.Builder()
                .putString(MediaMetadataCompat.METADATA_KEY_TITLE, currentTitle)
                .putString(MediaMetadataCompat.METADATA_KEY_ARTIST, currentSubtitle)
                .build()
        )
    }

    private fun buildNotification(): Notification {
        val contentIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            },
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val prevPending = servicePendingIntent(ACTION_PREV, 1)
        val playPausePending = servicePendingIntent(ACTION_PLAY_PAUSE, 2)
        val nextPending = servicePendingIntent(ACTION_NEXT, 3)

        val playPauseIcon = if (isPlaying) R.drawable.ic_pause else R.drawable.ic_play
        val playPauseLabel = if (isPlaying) "Pause" else "Play"

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_bolt)
            .setContentTitle(currentTitle)
            .setContentText(currentSubtitle)
            .setContentIntent(contentIntent)
            .setOngoing(isPlaying)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .addAction(R.drawable.ic_prev, "Previous", prevPending)
            .addAction(playPauseIcon, playPauseLabel, playPausePending)
            .addAction(R.drawable.ic_next, "Next", nextPending)
            .setStyle(
                MediaStyle()
                    .setMediaSession(mediaSession.sessionToken)
                    .setShowActionsInCompactView(0, 1, 2)
            )
            .build()
    }

    private fun servicePendingIntent(action: String, requestCode: Int): PendingIntent {
        val intent = Intent(this, MediaPlaybackService::class.java).apply {
            this.action = action
        }
        return PendingIntent.getService(
            this,
            requestCode,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
    }

    private fun promoteForeground() {
        try {
            val notification = buildNotification()
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                ServiceCompat.startForeground(
                    this,
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
            isForegroundStarted = true
        } catch (_: Exception) {
            // Gracefully handle Android 14+ foreground service restriction
        }
    }

    private fun stopPlaybackService() {
        isForegroundStarted = false
        updateWakeLock(false)
        try {
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {
        }
        stopSelf()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "KINETIC Media Playback",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Background audio and lock-screen media controls"
                setShowBadge(false)
            }
            val nm = getSystemService(NotificationManager::class.java)
            nm?.createNotificationChannel(channel)
        }
    }

    override fun onDestroy() {
        updateWakeLock(false)
        try {
            mediaSession.isActive = false
            mediaSession.release()
        } catch (_: Exception) {
        }
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val CHANNEL_ID = "kinetic_media_playback"
        private const val NOTIFICATION_ID = 4102

        const val ACTION_UPDATE = "com.kinetic.browser.MEDIA_UPDATE"
        const val ACTION_PLAY_PAUSE = "com.kinetic.browser.MEDIA_PLAY_PAUSE"
        const val ACTION_PREV = "com.kinetic.browser.MEDIA_PREV"
        const val ACTION_NEXT = "com.kinetic.browser.MEDIA_NEXT"
        const val ACTION_STOP = "com.kinetic.browser.MEDIA_STOP"

        const val EXTRA_TITLE = "extra_title"
        const val EXTRA_SUBTITLE = "extra_subtitle"
        const val EXTRA_IS_PLAYING = "extra_is_playing"

        @Volatile
        var onPlayPauseCommand: (() -> Unit)? = null

        @Volatile
        var onNextCommand: (() -> Unit)? = null

        @Volatile
        var onPrevCommand: (() -> Unit)? = null

        fun update(context: Context, title: String, subtitle: String, isPlaying: Boolean) {
            try {
                val intent = Intent(context, MediaPlaybackService::class.java).apply {
                    action = ACTION_UPDATE
                    putExtra(EXTRA_TITLE, title)
                    putExtra(EXTRA_SUBTITLE, subtitle)
                    putExtra(EXTRA_IS_PLAYING, isPlaying)
                }
                if (isPlaying) {
                    ContextCompat.startForegroundService(context, intent)
                } else {
                    context.startService(intent)
                }
            } catch (_: Exception) {
            }
        }

        fun stop(context: Context) {
            try {
                context.stopService(Intent(context, MediaPlaybackService::class.java))
            } catch (_: Exception) {
            }
        }
    }
}
EOF

# MainActivity.kt — Milestone 2 Pro Dual-Engine Browser, 120Hz Springs, YT 0ms Skip, Desktop Mode, PiP & Background Media
cat << 'EOF' > app/src/main/java/com/kinetic/browser/MainActivity.kt
package com.kinetic.browser

import android.Manifest
import android.annotation.SuppressLint
import android.app.PictureInPictureParams
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.graphics.Color
import android.hardware.display.DisplayManager
import android.os.Build
import android.os.Bundle
import android.util.Rational
import android.view.GestureDetector
import android.view.KeyEvent
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.animation.OvershootInterpolator
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.webkit.CookieManager
import android.webkit.JavascriptInterface
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebStorage
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.activity.OnBackPressedCallback
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.interpolator.view.animation.FastOutSlowInInterpolator
import androidx.webkit.WebSettingsCompat
import androidx.webkit.WebViewFeature
import com.google.android.material.bottomsheet.BottomSheetDialog
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.ContentBlocking
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSessionSettings
import org.mozilla.geckoview.GeckoView
import org.mozilla.geckoview.MediaSession
import java.io.ByteArrayInputStream
import kotlin.math.abs

class MainActivity : AppCompatActivity() {

    private val tabManager = TabManager()

    // Per-tab engine views (strictly at most ONE engine active per tab)
    private val webViews = mutableMapOf<String, WebView>()
    private val geckoViews = mutableMapOf<String, GeckoView>()
    private val geckoSessions = mutableMapOf<String, GeckoSession>()

    private lateinit var rootContainer: LinearLayout
    private lateinit var viewportContainer: FrameLayout
    private lateinit var engineHost: FrameLayout
    private lateinit var homeScreen: ScrollView
    private lateinit var homeBlockedCountText: TextView
    private lateinit var homeEngineHint: TextView
    private lateinit var pageProgressBar: ProgressBar
    private lateinit var bottomBar: LinearLayout
    private lateinit var engineTogglePill: FrameLayout
    private lateinit var engineToggleIcon: ImageView
    private lateinit var omniboxContainer: LinearLayout
    private lateinit var lockIcon: ImageView
    private lateinit var urlInput: EditText
    private lateinit var tabBlockedBadge: LinearLayout
    private lateinit var tabBlockedCountText: TextView
    private lateinit var desktopToggleBtn: ImageView
    private lateinit var tabCounterBtn: TextView
    private lateinit var burnButton: FrameLayout

    private lateinit var swipeDetector: GestureDetector
    private var defaultWebViewUserAgent: String? = null

    // Background media & PiP state
    @Volatile
    private var isMediaPlaying: Boolean = false
    private var activeGeckoMediaSession: MediaSession? = null
    private var currentMediaTitle: String = "KINETIC Media"
    private var currentMediaSubtitle: String = "Background Playback"
    private var requestedNotifPermission: Boolean = false

    private val springOvershoot = OvershootInterpolator(2.1f)
    private val tabSlideInterpolator = FastOutSlowInInterpolator()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableHighestRefreshRate()
        setContentView(R.layout.activity_main)

        bindViews()
        setupHomeTiles()
        setupBottomBar()
        setupBackNavigation()
        setupExtensionBlockCallback()
        setupMediaServiceCommands()

        handleIncomingIntent(intent)
        renderActiveTab(animateDirection = 0)
        checkPreviousCrashLog()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
    }

    private fun enableHighestRefreshRate() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val displayManager = getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager
                val display = displayManager?.getDisplay(android.view.Display.DEFAULT_DISPLAY)
                val modes = display?.supportedModes
                if (!modes.isNullOrEmpty()) {
                    val current = display.mode
                    val bestMode = modes
                        .filter {
                            it.physicalWidth == current.physicalWidth &&
                                it.physicalHeight == current.physicalHeight
                        }
                        .maxByOrNull { it.refreshRate }
                        ?: modes.maxByOrNull { it.refreshRate }
                    if (bestMode != null) {
                        val params = window.attributes
                        params.preferredDisplayModeId = bestMode.modeId
                        window.attributes = params
                    }
                }
            } catch (_: Exception) {
                // Gracefully fall back to system refresh rate
            }
        }
    }

    private fun bindViews() {
        rootContainer = findViewById(R.id.rootContainer)
        viewportContainer = findViewById(R.id.viewportContainer)
        engineHost = findViewById(R.id.engineHost)
        homeScreen = findViewById(R.id.homeScreen)
        homeBlockedCountText = findViewById(R.id.homeBlockedCountText)
        homeEngineHint = findViewById(R.id.homeEngineHint)
        pageProgressBar = findViewById(R.id.pageProgressBar)
        bottomBar = findViewById(R.id.bottomBar)
        engineTogglePill = findViewById(R.id.engineTogglePill)
        engineToggleIcon = findViewById(R.id.engineToggleIcon)
        omniboxContainer = findViewById(R.id.omniboxContainer)
        lockIcon = findViewById(R.id.lockIcon)
        urlInput = findViewById(R.id.urlInput)
        tabBlockedBadge = findViewById(R.id.tabBlockedBadge)
        tabBlockedCountText = findViewById(R.id.tabBlockedCountText)
        desktopToggleBtn = findViewById(R.id.desktopToggleBtn)
        tabCounterBtn = findViewById(R.id.tabCounterBtn)
        burnButton = findViewById(R.id.burnButton)
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun attachSpringFeedback(view: View) {
        view.setOnTouchListener { v, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    v.animate()
                        .scaleX(0.93f)
                        .scaleY(0.93f)
                        .setDuration(75L)
                        .start()
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    v.animate()
                        .scaleX(1f)
                        .scaleY(1f)
                        .setDuration(150L)
                        .setInterpolator(springOvershoot)
                        .start()
                }
            }
            false
        }
    }

    private fun setupHomeTiles() {
        val tiles = listOf(
            R.id.tileDuckDuckGo to "https://duckduckgo.com",
            R.id.tileWikipedia to "https://en.wikipedia.org",
            R.id.tileGitHub to "https://github.com",
            R.id.tileYouTube to "https://m.youtube.com"
        )
        for ((id, targetUrl) in tiles) {
            val tile = findViewById<View>(id)
            attachSpringFeedback(tile)
            tile.setOnClickListener {
                navigateActiveTab(targetUrl)
            }
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun setupBottomBar() {
        attachSpringFeedback(engineTogglePill)
        attachSpringFeedback(tabCounterBtn)
        attachSpringFeedback(burnButton)
        attachSpringFeedback(desktopToggleBtn)

        engineTogglePill.setOnClickListener {
            toggleEngineForActiveTab()
        }

        desktopToggleBtn.setOnClickListener {
            toggleDesktopModeForActiveTab()
        }

        urlInput.setOnFocusChangeListener { _, hasFocus ->
            omniboxContainer.setBackgroundResource(
                if (hasFocus) R.drawable.bg_omnibox_focused else R.drawable.bg_omnibox
            )
        }

        urlInput.setOnEditorActionListener { _, actionId, event ->
            val isActionSubmit = actionId == EditorInfo.IME_ACTION_GO ||
                actionId == EditorInfo.IME_ACTION_DONE ||
                actionId == EditorInfo.IME_ACTION_SEARCH ||
                actionId == EditorInfo.IME_ACTION_SEND
            val isEnterKey = event?.keyCode == KeyEvent.KEYCODE_ENTER &&
                event.action == KeyEvent.ACTION_DOWN
            if (isActionSubmit || isEnterKey) {
                val input = urlInput.text?.toString().orEmpty()
                hideKeyboard()
                urlInput.clearFocus()
                navigateActiveTab(input)
                true
            } else {
                false
            }
        }

        tabCounterBtn.setOnClickListener {
            showTabSwitcherSheet()
        }

        burnButton.setOnClickListener {
            executeBurnWipe()
        }

        // Horizontal swipe left/right on bottom bar switches between open tabs with 120Hz animation
        swipeDetector = GestureDetector(
            this,
            object : GestureDetector.SimpleOnGestureListener() {
                override fun onFling(
                    e1: MotionEvent?,
                    e2: MotionEvent,
                    velocityX: Float,
                    velocityY: Float
                ): Boolean {
                    if (e1 == null) return false
                    val diffX = e2.x - e1.x
                    val diffY = e2.y - e1.y
                    if (abs(diffX) > abs(diffY) && abs(diffX) > 90f && abs(velocityX) > 150f) {
                        val delta = if (diffX < 0) 1 else -1
                        if (tabManager.switchRelative(delta) != null) {
                            renderActiveTab(animateDirection = delta)
                            Toast.makeText(
                                this@MainActivity,
                                "Tab ${tabManager.activeIndex + 1} of ${tabManager.tabs.size}",
                                Toast.LENGTH_SHORT
                            ).show()
                        }
                        return true
                    }
                    return false
                }
            }
        )

        val swipeListener = View.OnTouchListener { _, event ->
            swipeDetector.onTouchEvent(event)
            false
        }
        bottomBar.setOnTouchListener(swipeListener)
        urlInput.setOnTouchListener(swipeListener)
    }

    private fun setupBackNavigation() {
        onBackPressedDispatcher.addCallback(
            this,
            object : OnBackPressedCallback(true) {
                override fun handleOnBackPressed() {
                    val tab = tabManager.activeTab
                    if (!tab.isHome) {
                        when (tab.engineType) {
                            EngineType.TURBO_CHROMIUM -> {
                                val wv = webViews[tab.id]
                                if (wv != null && wv.canGoBack()) {
                                    wv.goBack()
                                    return
                                }
                            }
                            EngineType.SHIELD_GECKO -> {
                                val session = geckoSessions[tab.id]
                                if (session != null && tab.canGoBack) {
                                    session.goBack()
                                    return
                                }
                            }
                        }
                        tab.url = UrlSanitizer.HOME_URL
                        tab.title = "KINETIC Home"
                        tab.isLoading = false
                        tab.progress = 0
                        destroyEnginesForTab(tab.id)
                        stopMediaPlaybackState()
                        renderActiveTab(animateDirection = 0)
                        return
                    }

                    isEnabled = false
                    onBackPressedDispatcher.onBackPressed()
                }
            }
        )
    }

    private fun setupExtensionBlockCallback() {
        GeckoEngineHolder.onExtensionBlocked = {
            runOnUiThread {
                val active = tabManager.activeTab
                if (active.engineType == EngineType.SHIELD_GECKO) {
                    tabManager.incrementBlocked(active.id)
                    updateBlockedCounters()
                }
            }
        }
    }

    private fun setupMediaServiceCommands() {
        MediaPlaybackService.onPlayPauseCommand = {
            runOnUiThread {
                val tab = tabManager.activeTab
                when (tab.engineType) {
                    EngineType.SHIELD_GECKO -> {
                        val ms = activeGeckoMediaSession
                        if (ms != null) {
                            if (isMediaPlaying) ms.pause() else ms.play()
                        }
                    }
                    EngineType.TURBO_CHROMIUM -> {
                        webViews[tab.id]?.evaluateJavascript(
                            "(function(){var m=document.querySelector('video,audio');if(m){if(m.paused){m.play();}else{m.pause();}}})();",
                            null
                        )
                    }
                }
            }
        }

        MediaPlaybackService.onNextCommand = {
            runOnUiThread {
                val tab = tabManager.activeTab
                when (tab.engineType) {
                    EngineType.SHIELD_GECKO -> activeGeckoMediaSession?.nextTrack()
                    EngineType.TURBO_CHROMIUM -> {
                        webViews[tab.id]?.evaluateJavascript(
                            "(function(){var b=document.querySelector('.ytp-next-button');if(b){b.click();return;}var m=document.querySelector('video,audio');if(m){m.currentTime=Math.min(m.duration||0,m.currentTime+15);}})();",
                            null
                        )
                    }
                }
            }
        }

        MediaPlaybackService.onPrevCommand = {
            runOnUiThread {
                val tab = tabManager.activeTab
                when (tab.engineType) {
                    EngineType.SHIELD_GECKO -> activeGeckoMediaSession?.previousTrack()
                    EngineType.TURBO_CHROMIUM -> {
                        webViews[tab.id]?.evaluateJavascript(
                            "(function(){var m=document.querySelector('video,audio');if(m){m.currentTime=Math.max(0,m.currentTime-15);}})();",
                            null
                        )
                    }
                }
            }
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (requestedNotifPermission) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                requestedNotifPermission = true
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    901
                )
            }
        }
    }

    private fun onMediaPlaybackUpdated(playing: Boolean, title: String?, subtitle: String) {
        isMediaPlaying = playing
        if (!title.isNullOrBlank()) {
            currentMediaTitle = title
        }
        currentMediaSubtitle = subtitle
        if (playing) {
            requestNotificationPermissionIfNeeded()
            MediaPlaybackService.update(this, currentMediaTitle, currentMediaSubtitle, true)
        } else {
            MediaPlaybackService.update(this, currentMediaTitle, currentMediaSubtitle, false)
        }
    }

    private fun stopMediaPlaybackState() {
        isMediaPlaying = false
        activeGeckoMediaSession = null
        MediaPlaybackService.stop(this)
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (isMediaPlaying &&
            !tabManager.activeTab.isHome &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)
        ) {
            try {
                val params = PictureInPictureParams.Builder()
                    .setAspectRatio(Rational(16, 9))
                    .build()
                enterPictureInPictureMode(params)
            } catch (_: Exception) {
            }
        }
    }

    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        if (isInPictureInPictureMode) {
            bottomBar.visibility = View.GONE
            pageProgressBar.visibility = View.GONE
        } else {
            bottomBar.visibility = View.VISIBLE
            updateProgressBar(tabManager.activeTab)
        }
    }

    private fun handleIncomingIntent(intent: Intent?) {
        val dataUrl = intent?.dataString
        if (!dataUrl.isNullOrBlank() && (dataUrl.startsWith("http://") || dataUrl.startsWith("https://"))) {
            navigateActiveTab(dataUrl)
        }
    }

    private fun navigateActiveTab(rawInput: String) {
        val resolved = UrlSanitizer.normalizeInput(rawInput)
        val tab = tabManager.activeTab
        tab.url = resolved
        if (resolved == UrlSanitizer.HOME_URL) {
            tab.title = "KINETIC Home"
            tab.isLoading = false
            tab.progress = 0
            destroyEnginesForTab(tab.id)
            renderActiveTab(animateDirection = 0)
            return
        }

        tab.title = resolved
        tab.isLoading = true
        tab.progress = 15

        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> {
                destroyGeckoForTab(tab.id)
                val wv = getOrCreateWebView(tab)
                attachEngineView(wv)
                wv.loadUrl(resolved, mapOf("DNT" to "1", "Sec-GPC" to "1"))
            }
            EngineType.SHIELD_GECKO -> {
                destroyWebViewForTab(tab.id)
                val gv = getOrCreateGeckoView(tab)
                attachEngineView(gv)
                geckoSessions[tab.id]?.loadUri(resolved)
            }
        }
        updateChromeForActiveTab()
    }

    private fun toggleEngineForActiveTab() {
        val tab = tabManager.activeTab
        val newEngine = tabManager.toggleActiveEngine()

        if (tab.isHome) {
            updateChromeForActiveTab()
            val label = if (newEngine == EngineType.TURBO_CHROMIUM) {
                "TURBO Chromium ready"
            } else {
                "SHIELD Gecko ready"
            }
            Toast.makeText(this, label, Toast.LENGTH_SHORT).show()
            return
        }

        val currentUrl = UrlSanitizer.sanitize(tab.url)
        tab.url = currentUrl

        when (newEngine) {
            EngineType.TURBO_CHROMIUM -> {
                destroyGeckoForTab(tab.id)
                val wv = getOrCreateWebView(tab)
                attachEngineView(wv)
                wv.loadUrl(currentUrl, mapOf("DNT" to "1", "Sec-GPC" to "1"))
                Toast.makeText(this, "Switched to TURBO Chromium", Toast.LENGTH_SHORT).show()
            }
            EngineType.SHIELD_GECKO -> {
                destroyWebViewForTab(tab.id)
                val gv = getOrCreateGeckoView(tab)
                attachEngineView(gv)
                geckoSessions[tab.id]?.loadUri(currentUrl)
                Toast.makeText(this, "Switched to SHIELD Gecko", Toast.LENGTH_SHORT).show()
            }
        }
        updateChromeForActiveTab()
    }

    private fun toggleDesktopModeForActiveTab() {
        val tab = tabManager.activeTab
        if (tab.isHome) return
        tab.isDesktopMode = !tab.isDesktopMode

        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> {
                webViews[tab.id]?.let { wv ->
                    wv.settings.userAgentString = if (tab.isDesktopMode) {
                        DESKTOP_CHROME_UA
                    } else {
                        defaultWebViewUserAgent ?: WebSettings.getDefaultUserAgent(this)
                    }
                    wv.reload()
                }
            }
            EngineType.SHIELD_GECKO -> {
                geckoSessions[tab.id]?.let { session ->
                    if (tab.isDesktopMode) {
                        session.settings.userAgentMode =
                            GeckoSessionSettings.USER_AGENT_MODE_DESKTOP
                        session.settings.userAgentOverride = DESKTOP_FIREFOX_UA
                    } else {
                        session.settings.userAgentMode =
                            GeckoSessionSettings.USER_AGENT_MODE_MOBILE
                        session.settings.userAgentOverride = null
                    }
                    session.reload()
                }
            }
        }

        updateChromeForActiveTab()
        val status = if (tab.isDesktopMode) "Desktop site enabled" else "Mobile site enabled"
        Toast.makeText(this, status, Toast.LENGTH_SHORT).show()
    }

    private fun animateViewportTransition(targetView: View, direction: Int) {
        val shiftDp = if (direction == 0) 0f else direction * 44f
        val shiftPx = shiftDp * resources.displayMetrics.density
        targetView.animate().cancel()
        targetView.translationX = shiftPx
        targetView.alpha = 0.5f
        targetView.animate()
            .translationX(0f)
            .alpha(1f)
            .setDuration(160L)
            .setInterpolator(tabSlideInterpolator)
            .start()
    }

    private fun renderActiveTab(animateDirection: Int) {
        val tab = tabManager.activeTab
        if (tab.isHome) {
            // Fix Omnibox focus bug: clear focus, hide keyboard, and clear text on Home
            urlInput.clearFocus()
            hideKeyboard()
            urlInput.setText("")

            engineHost.removeAllViews()
            engineHost.visibility = View.GONE
            homeScreen.visibility = View.VISIBLE
            animateViewportTransition(homeScreen, animateDirection)
        } else {
            homeScreen.visibility = View.GONE
            engineHost.visibility = View.VISIBLE
            when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> {
                    val existing = webViews[tab.id]
                    val wv = existing ?: getOrCreateWebView(tab)
                    attachEngineView(wv)
                    if (existing == null) {
                        wv.loadUrl(
                            UrlSanitizer.sanitize(tab.url),
                            mapOf("DNT" to "1", "Sec-GPC" to "1")
                        )
                    }
                }
                EngineType.SHIELD_GECKO -> {
                    val existing = geckoViews[tab.id]
                    val gv = existing ?: getOrCreateGeckoView(tab)
                    attachEngineView(gv)
                    if (existing == null) {
                        geckoSessions[tab.id]?.loadUri(UrlSanitizer.sanitize(tab.url))
                    }
                }
            }
            animateViewportTransition(engineHost, animateDirection)
        }
        updateChromeForActiveTab()
    }

    private fun attachEngineView(view: View) {
        homeScreen.visibility = View.GONE
        engineHost.visibility = View.VISIBLE
        if (engineHost.childCount == 1 && engineHost.getChildAt(0) === view) {
            return
        }
        (view.parent as? ViewGroup)?.removeView(view)
        engineHost.removeAllViews()
        engineHost.addView(
            view,
            FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        )
    }

    inner class KineticMediaBridge(private val tabId: String) {
        @JavascriptInterface
        fun onMediaState(playing: Boolean, title: String?) {
            runOnUiThread {
                if (tabManager.activeTab.id == tabId) {
                    val resolvedTitle = title?.takeIf { it.isNotBlank() } ?: tabManager.activeTab.title
                    onMediaPlaybackUpdated(playing, resolvedTitle, "KINETIC Turbo")
                }
            }
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun getOrCreateWebView(tab: BrowserTab): WebView {
        webViews[tab.id]?.let { return it }

        if (defaultWebViewUserAgent == null) {
            defaultWebViewUserAgent = try {
                WebSettings.getDefaultUserAgent(this)
            } catch (_: Exception) {
                null
            }
        }

        val webView = object : WebView(this) {
            override fun onWindowVisibilityChanged(visibility: Int) {
                super.onWindowVisibilityChanged(
                    if (isMediaPlaying && !isFinishing) View.VISIBLE else visibility
                )
            }
        }.apply {
            setBackgroundColor(Color.parseColor("#07070A"))
            setLayerType(View.LAYER_TYPE_HARDWARE, null)

            settings.apply {
                javaScriptEnabled = true
                domStorageEnabled = true
                databaseEnabled = false
                setSupportZoom(true)
                builtInZoomControls = true
                displayZoomControls = false
                useWideViewPort = true
                loadWithOverviewMode = true
                mixedContentMode = WebSettings.MIXED_CONTENT_COMPATIBILITY_MODE
                mediaPlaybackRequiresUserGesture = false
                setSupportMultipleWindows(false)
                if (tab.isDesktopMode) {
                    userAgentString = DESKTOP_CHROME_UA
                }
            }

            if (WebViewFeature.isFeatureSupported(WebViewFeature.ALGORITHMIC_DARKENING)) {
                WebSettingsCompat.setAlgorithmicDarkeningAllowed(settings, true)
            }

            addJavascriptInterface(KineticMediaBridge(tab.id), "KineticMedia")

            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(
                    view: WebView,
                    request: WebResourceRequest
                ): Boolean {
                    val raw = request.url?.toString() ?: return false
                    val sanitized = UrlSanitizer.sanitize(raw)
                    if (sanitized != raw) {
                        view.loadUrl(sanitized, mapOf("DNT" to "1", "Sec-GPC" to "1"))
                        return true
                    }
                    return false
                }

                override fun shouldInterceptRequest(
                    view: WebView,
                    request: WebResourceRequest
                ): WebResourceResponse? {
                    val reqUrl = request.url?.toString()
                    if (!request.isForMainFrame && AdBlockList.isBlocked(reqUrl)) {
                        runOnUiThread {
                            tabManager.incrementBlocked(tab.id)
                            updateBlockedCounters()
                        }
                        return WebResourceResponse(
                            "text/plain",
                            "utf-8",
                            ByteArrayInputStream(ByteArray(0))
                        )
                    }
                    return super.shouldInterceptRequest(view, request)
                }

                override fun onPageCommitVisible(view: WebView, url: String?) {
                    super.onPageCommitVisible(view, url)
                    if (UrlSanitizer.isYouTubeUrl(url)) {
                        view.evaluateJavascript(YOUTUBE_AD_SKIP_JS, null)
                    }
                }

                override fun onPageFinished(view: WebView, url: String?) {
                    super.onPageFinished(view, url)
                    if (!url.isNullOrBlank()) {
                        tab.url = url
                    }
                    tab.title = view.title?.takeIf { it.isNotBlank() } ?: tab.url
                    tab.isLoading = false
                    tab.progress = 100
                    tab.canGoBack = view.canGoBack()
                    tab.canGoForward = view.canGoForward()

                    view.evaluateJavascript(TURBO_MEDIA_BRIDGE_JS, null)
                    if (UrlSanitizer.isYouTubeUrl(url)) {
                        view.evaluateJavascript(YOUTUBE_AD_SKIP_JS, null)
                    }

                    if (tabManager.activeTab.id == tab.id) {
                        updateChromeForActiveTab()
                    }
                }
            }

            webChromeClient = object : WebChromeClient() {
                override fun onProgressChanged(view: WebView, newProgress: Int) {
                    tab.progress = newProgress
                    tab.isLoading = newProgress < 100
                    if (tabManager.activeTab.id == tab.id) {
                        updateProgressBar(tab)
                    }
                }

                override fun onReceivedTitle(view: WebView, title: String?) {
                    if (!title.isNullOrBlank()) {
                        tab.title = title
                    }
                }
            }
        }

        CookieManager.getInstance().setAcceptCookie(true)
        CookieManager.getInstance().setAcceptThirdPartyCookies(webView, false)

        webViews[tab.id] = webView
        return webView
    }

    private fun getOrCreateGeckoView(tab: BrowserTab): GeckoView {
        geckoViews[tab.id]?.let { return it }

        val runtime = GeckoEngineHolder.getOrCreateRuntime(this)

        val sessionSettingsBuilder = GeckoSessionSettings.Builder()
            .useTrackingProtection(true)
        if (tab.isDesktopMode) {
            sessionSettingsBuilder
                .userAgentMode(GeckoSessionSettings.USER_AGENT_MODE_DESKTOP)
                .userAgentOverride(DESKTOP_FIREFOX_UA)
        }

        val session = GeckoSession(sessionSettingsBuilder.build())

        session.navigationDelegate = object : GeckoSession.NavigationDelegate {
            override fun onLocationChange(
                session: GeckoSession,
                url: String?,
                perms: List<GeckoSession.PermissionDelegate.ContentPermission>,
                hasUserGesture: Boolean
            ) {
                if (!url.isNullOrBlank() && url != "about:blank") {
                    tab.url = url
                    if (tabManager.activeTab.id == tab.id) {
                        updateChromeForActiveTab()
                    }
                }
            }

            override fun onCanGoBack(session: GeckoSession, canGoBack: Boolean) {
                tab.canGoBack = canGoBack
            }

            override fun onCanGoForward(session: GeckoSession, canGoForward: Boolean) {
                tab.canGoForward = canGoForward
            }

            override fun onLoadRequest(
                session: GeckoSession,
                request: GeckoSession.NavigationDelegate.LoadRequest
            ): GeckoResult<AllowOrDeny> {
                val sanitized = UrlSanitizer.sanitize(request.uri)
                if (sanitized != request.uri &&
                    request.target == GeckoSession.NavigationDelegate.TARGET_WINDOW_CURRENT
                ) {
                    session.loadUri(sanitized)
                    return GeckoResult.fromValue(AllowOrDeny.DENY)
                }
                return GeckoResult.fromValue(AllowOrDeny.ALLOW)
            }

            override fun onNewSession(
                session: GeckoSession,
                uri: String
            ): GeckoResult<GeckoSession>? {
                session.loadUri(UrlSanitizer.sanitize(uri))
                return null
            }
        }

        session.progressDelegate = object : GeckoSession.ProgressDelegate {
            override fun onPageStart(session: GeckoSession, url: String) {
                tab.isLoading = true
                tab.progress = 15
                if (tabManager.activeTab.id == tab.id) {
                    updateProgressBar(tab)
                }
            }

            override fun onPageStop(session: GeckoSession, success: Boolean) {
                tab.isLoading = false
                tab.progress = 100
                if (tabManager.activeTab.id == tab.id) {
                    updateChromeForActiveTab()
                }
            }

            override fun onProgressChange(session: GeckoSession, progress: Int) {
                tab.progress = progress
                tab.isLoading = progress < 100
                if (tabManager.activeTab.id == tab.id) {
                    updateProgressBar(tab)
                }
            }
        }

        session.contentDelegate = object : GeckoSession.ContentDelegate {
            override fun onTitleChange(session: GeckoSession, title: String?) {
                if (!title.isNullOrBlank()) {
                    tab.title = title
                }
            }
        }

        session.contentBlockingDelegate = object : ContentBlocking.Delegate {
            override fun onContentBlocked(
                session: GeckoSession,
                event: ContentBlocking.BlockEvent
            ) {
                runOnUiThread {
                    tabManager.incrementBlocked(tab.id)
                    updateBlockedCounters()
                }
            }
        }

        session.mediaSessionDelegate = object : MediaSession.Delegate {
            override fun onActivated(session: GeckoSession, mediaSession: MediaSession) {
                activeGeckoMediaSession = mediaSession
            }

            override fun onDeactivated(session: GeckoSession, mediaSession: MediaSession) {
                if (activeGeckoMediaSession === mediaSession) {
                    stopMediaPlaybackState()
                }
            }

            override fun onMetadata(
                session: GeckoSession,
                mediaSession: MediaSession,
                meta: MediaSession.Metadata
            ) {
                activeGeckoMediaSession = mediaSession
                val title = meta.title?.takeIf { it.isNotBlank() } ?: tab.title
                val artist = meta.artist?.takeIf { it.isNotBlank() } ?: "KINETIC Shield"
                currentMediaTitle = title
                currentMediaSubtitle = artist
                if (isMediaPlaying) {
                    MediaPlaybackService.update(this@MainActivity, title, artist, true)
                }
            }

            override fun onPlay(session: GeckoSession, mediaSession: MediaSession) {
                activeGeckoMediaSession = mediaSession
                onMediaPlaybackUpdated(true, currentMediaTitle.ifBlank { tab.title }, currentMediaSubtitle)
            }

            override fun onPause(session: GeckoSession, mediaSession: MediaSession) {
                activeGeckoMediaSession = mediaSession
                onMediaPlaybackUpdated(false, currentMediaTitle.ifBlank { tab.title }, currentMediaSubtitle)
            }

            override fun onStop(session: GeckoSession, mediaSession: MediaSession) {
                if (activeGeckoMediaSession === mediaSession) {
                    stopMediaPlaybackState()
                }
            }
        }

        session.permissionDelegate = object : GeckoSession.PermissionDelegate {
            override fun onContentPermissionRequest(
                session: GeckoSession,
                perm: GeckoSession.PermissionDelegate.ContentPermission
            ): GeckoResult<Int> {
                return when (perm.permission) {
                    GeckoSession.PermissionDelegate.PERMISSION_AUTOPLAY_AUDIBLE,
                    GeckoSession.PermissionDelegate.PERMISSION_AUTOPLAY_INAUDIBLE,
                    GeckoSession.PermissionDelegate.PERMISSION_MEDIA_KEY_SYSTEM_ACCESS ->
                        GeckoResult.fromValue(
                            GeckoSession.PermissionDelegate.ContentPermission.VALUE_ALLOW
                        )
                    else ->
                        GeckoResult.fromValue(
                            GeckoSession.PermissionDelegate.ContentPermission.VALUE_DENY
                        )
                }
            }

            override fun onMediaPermissionRequest(
                session: GeckoSession,
                uri: String,
                video: Array<out GeckoSession.PermissionDelegate.MediaSource>?,
                audio: Array<out GeckoSession.PermissionDelegate.MediaSource>?,
                callback: GeckoSession.PermissionDelegate.MediaCallback
            ) {
                val videoSource: GeckoSession.PermissionDelegate.MediaSource? =
                    video?.firstOrNull() as GeckoSession.PermissionDelegate.MediaSource?
                val audioSource: GeckoSession.PermissionDelegate.MediaSource? =
                    audio?.firstOrNull() as GeckoSession.PermissionDelegate.MediaSource?

                runOnUiThread {
                    AlertDialog.Builder(this@MainActivity)
                        .setTitle("Media Permission")
                        .setMessage("Allow $uri to access camera or microphone?")
                        .setPositiveButton("Allow") { _, _ ->
                            callback.grant(videoSource, audioSource)
                        }
                        .setNegativeButton("Deny") { _, _ ->
                            callback.reject()
                        }
                        .setOnCancelListener {
                            callback.reject()
                        }
                        .show()
                }
            }
        }

        session.open(runtime)

        val geckoView = GeckoView(this).apply {
            setBackgroundColor(Color.parseColor("#07070A"))
            setSession(session)
        }

        geckoSessions[tab.id] = session
        geckoViews[tab.id] = geckoView
        return geckoView
    }

    private fun destroyWebViewForTab(tabId: String) {
        webViews.remove(tabId)?.let { wv ->
            (wv.parent as? ViewGroup)?.removeView(wv)
            wv.stopLoading()
            wv.loadUrl("about:blank")
            wv.clearHistory()
            wv.removeAllViews()
            wv.destroy()
        }
    }

    private fun destroyGeckoForTab(tabId: String) {
        geckoViews.remove(tabId)?.let { gv ->
            (gv.parent as? ViewGroup)?.removeView(gv)
            gv.releaseSession()
        }
        geckoSessions.remove(tabId)?.let { session ->
            session.close()
        }
    }

    private fun destroyEnginesForTab(tabId: String) {
        destroyWebViewForTab(tabId)
        destroyGeckoForTab(tabId)
    }

    private fun updateChromeForActiveTab() {
        val tab = tabManager.activeTab

        if (tab.engineType == EngineType.TURBO_CHROMIUM) {
            engineToggleIcon.setImageResource(R.drawable.ic_bolt)
            engineTogglePill.setBackgroundResource(R.drawable.bg_pill_turbo)
            homeEngineHint.text = "TURBO Chromium active  |  Tap engine badge for SHIELD Gecko"
        } else {
            engineToggleIcon.setImageResource(R.drawable.ic_shield)
            engineTogglePill.setBackgroundResource(R.drawable.bg_pill_shield)
            homeEngineHint.text = "SHIELD Gecko active (ETP Strict)  |  Tap engine badge for TURBO"
        }

        if (!urlInput.hasFocus()) {
            if (tab.isHome) {
                urlInput.setText("")
            } else {
                urlInput.setText(tab.url)
            }
        }

        lockIcon.visibility = if (!tab.isHome && tab.url.startsWith("https://")) {
            View.VISIBLE
        } else {
            View.GONE
        }

        if (tab.isHome) {
            desktopToggleBtn.visibility = View.GONE
        } else {
            desktopToggleBtn.visibility = View.VISIBLE
            val tint = if (tab.isDesktopMode) R.color.hyper_cyan else R.color.muted_slate
            desktopToggleBtn.setColorFilter(ContextCompat.getColor(this, tint))
        }

        tabCounterBtn.text = tabManager.tabs.size.toString()
        updateBlockedCounters()
        updateProgressBar(tab)
    }

    private fun updateBlockedCounters() {
        val tab = tabManager.activeTab
        homeBlockedCountText.text = tabManager.sessionBlockedCount.toString()

        if (!tab.isHome && tab.blockedCount > 0) {
            tabBlockedBadge.visibility = View.VISIBLE
            tabBlockedCountText.text = tab.blockedCount.toString()
        } else {
            tabBlockedBadge.visibility = View.GONE
        }
    }

    private fun updateProgressBar(tab: BrowserTab) {
        if (isInPictureInPictureMode) {
            pageProgressBar.visibility = View.GONE
            return
        }
        if (!tab.isHome && tab.isLoading && tab.progress in 1..99) {
            pageProgressBar.visibility = View.VISIBLE
            pageProgressBar.progress = tab.progress
        } else {
            pageProgressBar.visibility = View.INVISIBLE
            pageProgressBar.progress = 0
        }
    }

    private fun showTabSwitcherSheet() {
        val dialog = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
        val sheetView = LayoutInflater.from(this).inflate(R.layout.dialog_tab_switcher, null)
        val header = sheetView.findViewById<TextView>(R.id.tabSheetHeader)
        val newTurboBtn = sheetView.findViewById<View>(R.id.newTurboTabBtn)
        val newShieldBtn = sheetView.findViewById<View>(R.id.newShieldTabBtn)
        val listContainer = sheetView.findViewById<LinearLayout>(R.id.tabListContainer)

        attachSpringFeedback(newTurboBtn)
        attachSpringFeedback(newShieldBtn)

        newTurboBtn.setOnClickListener {
            tabManager.createTab(
                url = UrlSanitizer.HOME_URL,
                engineType = EngineType.TURBO_CHROMIUM
            )
            dialog.dismiss()
            renderActiveTab(animateDirection = 1)
        }

        newShieldBtn.setOnClickListener {
            tabManager.createTab(
                url = UrlSanitizer.HOME_URL,
                engineType = EngineType.SHIELD_GECKO
            )
            dialog.dismiss()
            renderActiveTab(animateDirection = 1)
        }

        fun populateRows() {
            listContainer.removeAllViews()
            header.text = "Open Tabs (${tabManager.tabs.size})"
            tabManager.tabs.forEachIndexed { index, tab ->
                val row = LayoutInflater.from(this)
                    .inflate(R.layout.item_tab_row, listContainer, false)
                val rowRoot = row.findViewById<LinearLayout>(R.id.tabRowRoot)
                val badgeContainer = row.findViewById<FrameLayout>(R.id.tabEngineBadgeContainer)
                val badgeIcon = row.findViewById<ImageView>(R.id.tabEngineBadgeIcon)
                val title = row.findViewById<TextView>(R.id.tabTitle)
                val url = row.findViewById<TextView>(R.id.tabUrl)
                val closeBtn = row.findViewById<ImageView>(R.id.tabCloseBtn)

                val isSelected = index == tabManager.activeIndex
                val isTurbo = tab.engineType == EngineType.TURBO_CHROMIUM

                rowRoot.setBackgroundResource(
                    when {
                        isSelected && isTurbo -> R.drawable.bg_tab_row_active_cyan
                        isSelected && !isTurbo -> R.drawable.bg_tab_row_active_violet
                        else -> R.drawable.bg_tab_row_inactive
                    }
                )

                badgeContainer.setBackgroundResource(
                    if (isTurbo) R.drawable.bg_pill_turbo else R.drawable.bg_pill_shield
                )
                badgeIcon.setImageResource(
                    if (isTurbo) R.drawable.ic_bolt else R.drawable.ic_shield
                )

                title.text = tab.title
                val host = UrlSanitizer.extractHost(tab.url)
                url.text = if (tab.isDesktopMode && !tab.isHome) "$host  |  Desktop" else host

                rowRoot.setOnClickListener {
                    tabManager.selectTab(index)
                    dialog.dismiss()
                    renderActiveTab(animateDirection = 0)
                }

                closeBtn.setOnClickListener {
                    destroyEnginesForTab(tab.id)
                    tabManager.closeTab(tab.id)
                    renderActiveTab(animateDirection = 0)
                    if (tabManager.tabs.size == 1 && tabManager.activeTab.isHome) {
                        dialog.dismiss()
                    } else {
                        populateRows()
                    }
                }

                listContainer.addView(row)
            }
        }

        populateRows()
        dialog.setContentView(sheetView)
        dialog.show()
    }

    private fun executeBurnWipe() {
        hideKeyboard()
        urlInput.clearFocus()

        viewportContainer.animate()
            .scaleX(0.92f)
            .scaleY(0.92f)
            .alpha(0.15f)
            .setDuration(180L)
            .withEndAction {
                stopMediaPlaybackState()

                // 1. Destroy all active WebViews & GeckoSessions
                val removedTabIds = tabManager.resetAllForBurn()
                removedTabIds.forEach { destroyEnginesForTab(it) }
                webViews.keys.toList().forEach { destroyWebViewForTab(it) }
                geckoViews.keys.toList().forEach { destroyGeckoForTab(it) }

                // 2. Safely wipe WebView cache, cookies & storage without touching live Gecko sockets
                try {
                    WebView(this@MainActivity).apply {
                        clearCache(true)
                        destroy()
                    }
                    CookieManager.getInstance().removeAllCookies(null)
                    CookieManager.getInstance().flush()
                    WebStorage.getInstance().deleteAllData()
                } catch (_: Exception) {
                }

                // 3. Wipe GeckoRuntime storage ONLY if already initialized
                if (GeckoEngineHolder.isInitialized) {
                    GeckoEngineHolder.clearStorageIfInitialized()
                }

                // 4. Render fresh KINETIC start tab
                renderActiveTab(animateDirection = 0)

                viewportContainer.animate()
                    .scaleX(1f)
                    .scaleY(1f)
                    .alpha(1f)
                    .setDuration(140L)
                    .start()

                Toast.makeText(this, "Session burned and wiped clean", Toast.LENGTH_SHORT).show()
            }
            .start()
    }

    private fun checkPreviousCrashLog() {
        val crashLog = SpotApplication.consumeCrashLog(this) ?: return
        AlertDialog.Builder(this)
            .setTitle("KINETIC Recovered From Crash")
            .setMessage(crashLog.take(2500))
            .setPositiveButton("Copy Log") { _, _ ->
                val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
                clipboard?.setPrimaryClip(ClipData.newPlainText("KINETIC Crash Log", crashLog))
                Toast.makeText(this, "Crash log copied", Toast.LENGTH_SHORT).show()
            }
            .setNegativeButton("Dismiss", null)
            .show()
    }

    private fun hideKeyboard() {
        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
        imm?.hideSoftInputFromWindow(urlInput.windowToken, 0)
    }

    override fun onDestroy() {
        super.onDestroy()
        stopMediaPlaybackState()
        webViews.keys.toList().forEach { destroyWebViewForTab(it) }
        geckoViews.keys.toList().forEach { destroyGeckoForTab(it) }
    }

    companion object {
        private const val DESKTOP_CHROME_UA =
            "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

        private const val DESKTOP_FIREFOX_UA =
            "Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"

        private const val TURBO_MEDIA_BRIDGE_JS = """
            (function() {
              if (window.__kineticMediaBridge) return;
              window.__kineticMediaBridge = true;
              function notify(playing) {
                try {
                  if (window.KineticMedia && window.KineticMedia.onMediaState) {
                    window.KineticMedia.onMediaState(playing, document.title || '');
                  }
                } catch (e) {}
              }
              document.addEventListener('play', function(e) {
                if (e.target && (e.target.tagName === 'VIDEO' || e.target.tagName === 'AUDIO')) {
                  notify(true);
                }
              }, true);
              document.addEventListener('pause', function(e) {
                if (e.target && (e.target.tagName === 'VIDEO' || e.target.tagName === 'AUDIO')) {
                  notify(false);
                }
              }, true);
              document.addEventListener('ended', function(e) {
                if (e.target && (e.target.tagName === 'VIDEO' || e.target.tagName === 'AUDIO')) {
                  notify(false);
                }
              }, true);
            })();
        """

        private const val YOUTUBE_AD_SKIP_JS = """
            (function() {
              if (window.__kineticYtShield) return;
              window.__kineticYtShield = true;
              try {
                var blockVis = function(e) { e.stopImmediatePropagation(); };
                window.addEventListener('visibilitychange', blockVis, true);
                document.addEventListener('visibilitychange', blockVis, true);
                window.addEventListener('webkitvisibilitychange', blockVis, true);
                document.addEventListener('webkitvisibilitychange', blockVis, true);
                Object.defineProperty(document, 'hidden', { get: function() { return false; }, configurable: true });
                Object.defineProperty(document, 'visibilityState', { get: function() { return 'visible'; }, configurable: true });
              } catch (e) {}
              var STYLE_ID = 'kinetic-yt-cosmetic-shield';
              function injectCss() {
                if (document.getElementById(STYLE_ID)) return;
                var s = document.createElement('style');
                s.id = STYLE_ID;
                s.textContent = 'ytd-ad-slot-renderer,ytm-promoted-sparkles-web-renderer,ytd-promoted-sparkles-web-renderer,ytd-display-ad-renderer,ytm-companion-ad-renderer,#masthead-ad,.ytp-ad-overlay-container,ytm-promoted-video-renderer{display:none!important;}';
                (document.head || document.documentElement).appendChild(s);
              }
              var prevMuted = null;
              function sweep() {
                try {
                  injectCss();
                  var sels = ['.ytp-ad-skip-button','.ytp-ad-skip-button-modern','.ytp-skip-ad-button','.ytp-ad-skip-button-slot button'];
                  for (var i = 0; i < sels.length; i++) {
                    var b = document.querySelector(sels[i]);
                    if (b && b.offsetParent !== null) b.click();
                  }
                  var p = document.querySelector('.html5-video-player');
                  var v = document.querySelector('video.html5-main-video') || document.querySelector('video');
                  if (p && v) {
                    var ad = p.classList.contains('ad-showing') || p.classList.contains('ad-interrupting');
                    if (ad) {
                      if (prevMuted === null) prevMuted = v.muted;
                      v.muted = true;
                      if (isFinite(v.duration) && v.duration > 0) v.currentTime = v.duration;
                    } else if (prevMuted !== null) {
                      v.muted = prevMuted;
                      prevMuted = null;
                    }
                  }
                } catch (e) {}
              }
              setInterval(sweep, 200);
              sweep();
            })();
        """
    }
}
EOF

echo "KINETIC Milestone 2 (v1.1.0) project generated successfully!"