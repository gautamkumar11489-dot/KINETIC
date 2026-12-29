#!/usr/bin/env bash
set -euo pipefail

echo "Initializing KINETIC Browser v2.4.0 (com.kinetic.browser, Build 14) Glass-Obsidian project..."

# Create directory tree
mkdir -p app/src/main/java/com/kinetic/browser
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/anim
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
# 2. App Module Gradle Configuration (v2.3.0 / versionCode 13)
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
        versionCode 14
        versionName "2.4.0"

        ndk {
            abiFilters "arm64-v8a"
        }
    }

    signingConfigs {
        release {
            def ksPath = System.getenv("KEYSTORE_FILE")
            if (ksPath != null && !ksPath.isEmpty() && file(ksPath).exists()) {
                storeFile file(ksPath)
                storePassword System.getenv("KEYSTORE_PASSWORD")
                keyAlias System.getenv("KEY_ALIAS")
                keyPassword System.getenv("KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            def ksPath = System.getenv("KEYSTORE_FILE")
            def hasReleaseSigning = ksPath != null && !ksPath.isEmpty() && file(ksPath).exists()
            signingConfig hasReleaseSigning ? signingConfigs.release : signingConfigs.debug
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
    implementation 'androidx.swiperefreshlayout:swiperefreshlayout:1.1.0'
    implementation 'androidx.dynamicanimation:dynamicanimation:1.0.0'
    implementation 'androidx.interpolator:interpolator:1.0.0'
    implementation 'org.mozilla.geckoview:geckoview-arm64-v8a:133.0.20241209150345'
}
EOF

cat << 'EOF' > app/proguard-rules.pro
-keep class org.mozilla.geckoview.** { *; }
-keep class com.kinetic.browser.** { *; }
EOF

# =============================================================================
# 3. AndroidManifest.xml (Android 8-14+ Downloads, MediaPlayback FGS & PiP)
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
    <uses-permission
        android:name="android.permission.WRITE_EXTERNAL_STORAGE"
        android:maxSdkVersion="28" />

    <application
        android:name=".KineticApplication"
        android:allowBackup="false"
        android:enableOnBackInvokedCallback="false"
        android:hardwareAccelerated="true"
        android:icon="@mipmap/ic_launcher"
        android:label="@string/app_name"
        android:roundIcon="@mipmap/ic_launcher_round"
        android:supportsRtl="true"
        android:theme="@style/Theme.Kinetic"
        android:usesCleartextTraffic="false">

        <activity
            android:name=".MainActivity"
            android:configChanges="keyboard|keyboardHidden|orientation|screenSize|screenLayout|smallestScreenSize|uiMode|fontScale|locale|density|layoutDirection"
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
# 4. Ultraviolet Cosmic Color System, Strings & Themes (Zero Emojis)
# =============================================================================
cat << 'EOF' > app/src/main/res/values/colors.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="canvas_obsidian">#06050C</color>
    <color name="elevated_card">#110D1D</color>
    <color name="rim_border">#2E1F47</color>
    <color name="ultraviolet_glow">#9D4EDD</color>
    <color name="neon_magenta">#D946EF</color>
    <color name="electric_azure">#00D2FF</color>
    <color name="azure_deep">#3A7BD5</color>
    <color name="violet_deep">#6A11CB</color>
    <color name="ice_white">#F5F3FF</color>
    <color name="muted_lavender">#988EB3</color>

    <color name="violet_tint">#249D4EDD</color>
    <color name="azure_tint">#1F00D2FF</color>
    <color name="magenta_tint">#24D946EF</color>
    <color name="surface_translucent">#CC110D1D</color>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">KINETIC</string>
    <string name="search_hint">Search or type URL</string>
    <string name="home_tagline">BROWSE  •  DISCOVER  •  BEYOND</string>
    <string name="privacy_banner">A faster, cleaner,\nmore private web.</string>
    <string name="new_tab">New Tab</string>
    <string name="private_mode">Private Mode</string>
    <string name="private_subtitle">Your browsing history and cookies won\'t be saved, though downloaded files remain on device storage.</string>
    <string name="enter_private_mode">Enter Private Mode</string>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.Kinetic" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="android:windowBackground">@color/canvas_obsidian</item>
        <item name="android:colorBackground">@color/canvas_obsidian</item>
        <item name="colorPrimary">@color/ultraviolet_glow</item>
        <item name="colorPrimaryVariant">@color/canvas_obsidian</item>
        <item name="colorOnPrimary">@color/ice_white</item>
        <item name="colorSecondary">@color/electric_azure</item>
        <item name="colorControlActivated">@color/ultraviolet_glow</item>
        <item name="colorSurface">@color/elevated_card</item>
        <item name="colorOnSurface">@color/ice_white</item>
        <item name="android:statusBarColor">@color/canvas_obsidian</item>
        <item name="android:navigationBarColor">@color/elevated_card</item>
        <item name="android:windowLightStatusBar">false</item>
        <item name="android:windowAnimationStyle">@style/KineticActivityAnim</item>
    </style>

    <style name="KineticActivityAnim" parent="@android:style/Animation.Activity">
        <item name="android:activityOpenEnterAnimation">@anim/activity_open_enter</item>
        <item name="android:activityCloseExitAnimation">@anim/activity_close_exit</item>
        <item name="android:taskOpenEnterAnimation">@anim/activity_open_enter</item>
        <item name="android:taskCloseExitAnimation">@anim/activity_close_exit</item>
    </style>

    <style name="KineticFullScreenDialogAnim" parent="@android:style/Animation.Dialog">
        <item name="android:windowEnterAnimation">@anim/dialog_fade_slide_in</item>
        <item name="android:windowExitAnimation">@anim/dialog_fade_slide_out</item>
    </style>

    <style name="KineticBottomSheetAnim" parent="@android:style/Animation.Dialog">
        <item name="android:windowEnterAnimation">@anim/sheet_slide_up</item>
        <item name="android:windowExitAnimation">@anim/sheet_slide_down</item>
    </style>

    <style name="KineticBottomSheetDialog" parent="Theme.MaterialComponents.BottomSheetDialog">
        <item name="colorControlActivated">@color/ultraviolet_glow</item>
        <item name="android:windowIsFloating">false</item>
        <item name="android:statusBarColor">@android:color/transparent</item>
        <item name="android:navigationBarColor">@color/elevated_card</item>
        <item name="android:windowAnimationStyle">@style/KineticBottomSheetAnim</item>
        <item name="bottomSheetStyle">@style/KineticBottomSheetStyle</item>
    </style>

    <style name="KineticBottomSheetStyle" parent="Widget.Design.BottomSheet.Modal">
        <item name="android:background">@drawable/bg_bottom_sheet</item>
    </style>

    <style name="KineticFullScreenDialog" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="colorControlActivated">@color/ultraviolet_glow</item>
        <item name="android:windowBackground">@color/canvas_obsidian</item>
        <item name="android:statusBarColor">@color/canvas_obsidian</item>
        <item name="android:navigationBarColor">@color/elevated_card</item>
        <item name="android:windowIsFloating">false</item>
        <item name="android:windowAnimationStyle">@style/KineticFullScreenDialogAnim</item>
    </style>

    <style name="KineticAlertDialog" parent="ThemeOverlay.MaterialComponents.Dialog.Alert">
        <item name="android:windowBackground">@drawable/bg_card_ultraviolet</item>
        <item name="android:textColorPrimary">@color/ice_white</item>
        <item name="android:textColorSecondary">@color/muted_lavender</item>
        <item name="colorPrimary">@color/ultraviolet_glow</item>
        <item name="colorAccent">@color/ultraviolet_glow</item>
        <item name="colorControlActivated">@color/ultraviolet_glow</item>
        <item name="buttonBarPositiveButtonStyle">@style/KineticAlertButton</item>
        <item name="buttonBarNegativeButtonStyle">@style/KineticAlertButtonMuted</item>
        <item name="buttonBarNeutralButtonStyle">@style/KineticAlertButtonMuted</item>
    </style>

    <style name="KineticAlertButton" parent="Widget.MaterialComponents.Button.TextButton.Dialog">
        <item name="android:textColor">@color/ultraviolet_glow</item>
        <item name="android:fontFamily">sans-serif-medium</item>
        <item name="android:textStyle">bold</item>
    </style>

    <style name="KineticAlertButtonMuted" parent="Widget.MaterialComponents.Button.TextButton.Dialog">
        <item name="android:textColor">@color/muted_lavender</item>
        <item name="android:fontFamily">sans-serif-medium</item>
    </style>
</resources>
EOF

cat << 'EOF' > app/src/main/res/anim/activity_open_enter.xml
<?xml version="1.0" encoding="utf-8"?>
<set xmlns:android="http://schemas.android.com/apk/res/android"
    android:interpolator="@android:interpolator/decelerate_cubic">
    <scale
        android:duration="240"
        android:fromXScale="0.94"
        android:fromYScale="0.94"
        android:pivotX="50%"
        android:pivotY="50%"
        android:toXScale="1.0"
        android:toYScale="1.0" />
    <alpha
        android:duration="220"
        android:fromAlpha="0.0"
        android:toAlpha="1.0" />
</set>
EOF

cat << 'EOF' > app/src/main/res/anim/activity_close_exit.xml
<?xml version="1.0" encoding="utf-8"?>
<set xmlns:android="http://schemas.android.com/apk/res/android"
    android:interpolator="@android:interpolator/accelerate_cubic">
    <scale
        android:duration="190"
        android:fromXScale="1.0"
        android:fromYScale="1.0"
        android:pivotX="50%"
        android:pivotY="50%"
        android:toXScale="0.94"
        android:toYScale="0.94" />
    <alpha
        android:duration="170"
        android:fromAlpha="1.0"
        android:toAlpha="0.0" />
</set>
EOF

cat << 'EOF' > app/src/main/res/anim/dialog_fade_slide_in.xml
<?xml version="1.0" encoding="utf-8"?>
<set xmlns:android="http://schemas.android.com/apk/res/android"
    android:interpolator="@android:interpolator/decelerate_cubic">
    <translate
        android:duration="200"
        android:fromYDelta="6%"
        android:toYDelta="0%" />
    <alpha
        android:duration="200"
        android:fromAlpha="0.0"
        android:toAlpha="1.0" />
</set>
EOF

cat << 'EOF' > app/src/main/res/anim/dialog_fade_slide_out.xml
<?xml version="1.0" encoding="utf-8"?>
<set xmlns:android="http://schemas.android.com/apk/res/android"
    android:interpolator="@android:interpolator/accelerate_cubic">
    <translate
        android:duration="160"
        android:fromYDelta="0%"
        android:toYDelta="6%" />
    <alpha
        android:duration="160"
        android:fromAlpha="1.0"
        android:toAlpha="0.0" />
</set>
EOF

cat << 'EOF' > app/src/main/res/anim/sheet_slide_up.xml
<?xml version="1.0" encoding="utf-8"?>
<set xmlns:android="http://schemas.android.com/apk/res/android"
    android:interpolator="@android:interpolator/decelerate_cubic">
    <translate
        android:duration="220"
        android:fromYDelta="100%"
        android:toYDelta="0%" />
    <alpha
        android:duration="180"
        android:fromAlpha="0.6"
        android:toAlpha="1.0" />
</set>
EOF

cat << 'EOF' > app/src/main/res/anim/sheet_slide_down.xml
<?xml version="1.0" encoding="utf-8"?>
<set xmlns:android="http://schemas.android.com/apk/res/android"
    android:interpolator="@android:interpolator/accelerate_cubic">
    <translate
        android:duration="180"
        android:fromYDelta="0%"
        android:toYDelta="100%" />
    <alpha
        android:duration="160"
        android:fromAlpha="1.0"
        android:toAlpha="0.4" />
</set>
EOF

# =============================================================================
# 5. Borderless 3D K-Ribbon Vector Logo & Custom 24dp Vector Icons
# =============================================================================
cat << 'EOF' > app/src/main/res/drawable/ic_launcher_background.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#06050C"
        android:pathData="M0,0h108v108h-108z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_launcher_foreground.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">

    <path android:pathData="M48,54 L63,50 L82,81 L65,81 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="82"
                android:endY="81"
                android:startX="48"
                android:startY="52"
                android:type="linear">
                <item android:color="#6A11CB" android:offset="0.0" />
                <item android:color="#9D4EDD" android:offset="0.52" />
                <item android:color="#D946EF" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>

    <path android:pathData="M28,27 C28,25 30,24 33,24 L45,24 L37,81 L28,81 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="34"
                android:endY="81"
                android:startX="34"
                android:startY="24"
                android:type="linear">
                <item android:color="#00D2FF" android:offset="0.0" />
                <item android:color="#3A7BD5" android:offset="0.55" />
                <item android:color="#6A11CB" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>

    <path android:pathData="M31,61 L64,24 L82,24 L42,69 L28,81 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="30"
                android:endY="78"
                android:startX="80"
                android:startY="24"
                android:type="linear">
                <item android:color="#00D2FF" android:offset="0.0" />
                <item android:color="#3A7BD5" android:offset="0.58" />
                <item android:color="#6A11CB" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>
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
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="72dp"
    android:height="72dp"
    android:viewportWidth="108"
    android:viewportHeight="108">

    <path android:pathData="M48,54 L63,50 L84,84 L66,84 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="84"
                android:endY="84"
                android:startX="48"
                android:startY="52"
                android:type="linear">
                <item android:color="#6A11CB" android:offset="0.0" />
                <item android:color="#9D4EDD" android:offset="0.5" />
                <item android:color="#D946EF" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>

    <path android:pathData="M24,25 C24,22 27,20 31,20 L44,20 L35,84 L24,84 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="32"
                android:endY="84"
                android:startX="32"
                android:startY="20"
                android:type="linear">
                <item android:color="#00D2FF" android:offset="0.0" />
                <item android:color="#3A7BD5" android:offset="0.55" />
                <item android:color="#6A11CB" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>

    <path android:pathData="M28,62 L64,20 L84,20 L40,71 L24,84 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="26"
                android:endY="82"
                android:startX="82"
                android:startY="20"
                android:type="linear">
                <item android:color="#00D2FF" android:offset="0.0" />
                <item android:color="#3A7BD5" android:offset="0.55" />
                <item android:color="#6A11CB" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_aurora_waves.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="360dp"
    android:height="720dp"
    android:viewportWidth="360"
    android:viewportHeight="720">
    <path android:fillColor="#06050C" android:pathData="M0,0h360v720h-360z" />
    <path android:pathData="M0,180 C90,90 240,260 360,120 L360,360 C230,440 110,290 0,390 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="360"
                android:endY="360"
                android:startX="0"
                android:startY="120"
                android:type="linear">
                <item android:color="#266A11CB" android:offset="0.0" />
                <item android:color="#339D4EDD" android:offset="0.5" />
                <item android:color="#1AD946EF" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>
    <path
        android:fillColor="#00000000"
        android:pathData="M-20,240 C100,150 240,320 380,170"
        android:strokeColor="#4D9D4EDD"
        android:strokeWidth="1.5" />
    <path
        android:fillColor="#00000000"
        android:pathData="M-20,560 C110,480 250,620 380,500"
        android:strokeColor="#3300D2FF"
        android:strokeWidth="1.2" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_private_hat.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="96dp"
    android:height="96dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#9D4EDD"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,2.5 L19.5,5.5 V11.5 C19.5,16.2 16.3,19.8 12,21.5 C7.7,19.8 4.5,16.2 4.5,11.5 V5.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#D946EF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M7.5,11.5 C9,9.3 10.7,8.4 12,8.4 C13.3,8.4 15,9.3 16.5,11.5 C15,13.7 13.3,14.6 12,14.6 C10.7,14.6 9,13.7 7.5,11.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#D946EF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,10.1 A1.4,1.4 0 1,1 11.99,10.1 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#9D4EDD"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M8.5,15 L15.5,8" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_bolt.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#00D2FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M13,2.5 L5,13.5 H11.5 L10.5,21.5 L19,10.5 H12.5 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_notif_bolt.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M13,2 L4.5,13.5 H11.5 L10.5,22 L19.5,10.5 H12.5 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_shield.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#9D4EDD"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,3 L19,6 V11.5 C19,16.1 16,19.6 12,21 C8,19.6 5,16.1 5,11.5 V6 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#9D4EDD"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M9.2,12.2 L11.1,14.1 L15,9.9" />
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
        android:fillColor="#988EB3"
        android:pathData="M17,10 H16 V7 C16,4.8 14.2,3 12,3 C9.8,3 8,4.8 8,7 V10 H7 C5.9,10 5,10.9 5,12 V19 C5,20.1 5.9,21 7,21 H17 C18.1,21 19,20.1 19,19 V12 C19,10.9 18.1,10 17,10 Z M10,7 C10,5.9 10.9,5 12,5 C13.1,5 14,5.9 14,7 V10 H10 V7 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_arrow_back.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M20,11 H7.83 L13.42,5.41 L12,4 L4,12 L12,20 L13.41,18.59 L7.83,13 H20 V11 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_arrow_forward.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M12,4 L10.59,5.41 L16.17,11 H4 V13 H16.17 L10.59,18.59 L12,20 L20,12 L12,4 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_menu.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M3,6 H21 V8 H3 V6 Z M3,11 H21 V13 H3 V11 Z M3,16 H21 V18 H3 V16 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_more_vert.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M12,8 C13.1,8 14,7.1 14,6 C14,4.9 13.1,4 12,4 C10.9,4 10,4.9 10,6 C10,7.1 10.9,8 12,8 Z M12,10 C10.9,10 10,10.9 10,12 C10,13.1 10.9,14 12,14 C13.1,14 14,13.1 14,12 C14,10.9 13.1,10 12,10 Z M12,16 C10.9,16 10,16.9 10,18 C10,19.1 10.9,20 12,20 C13.1,20 14,19.1 14,18 C14,16.9 13.1,16 12,16 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_grid.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M4,4 H8 V8 H4 Z M10,4 H14 V8 H10 Z M16,4 H20 V8 H16 Z M4,10 H8 V14 H4 Z M10,10 H14 V14 H10 Z M16,10 H20 V14 H16 Z M4,16 H8 V20 H4 Z M10,16 H14 V20 H10 Z M16,16 H20 V20 H16 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_profile.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M12,2 C6.48,2 2,6.48 2,12 C2,17.52 6.48,22 12,22 C17.52,22 22,17.52 22,12 C22,6.48 17.52,2 12,2 Z M12,5 C13.66,5 15,6.34 15,8 C15,9.66 13.66,11 12,11 C10.34,11 9,9.66 9,8 C9,6.34 10.34,5 12,5 Z M12,19.2 C9.5,19.2 7.29,17.92 6,15.98 C6.03,13.99 10,12.9 12,12.9 C13.99,12.9 17.97,13.99 18,15.98 C16.71,17.92 14.5,19.2 12,19.2 Z" />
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
        android:fillColor="#F5F3FF"
        android:pathData="M18.3,5.71 L12,12 L5.7,5.71 L4.29,7.12 L10.59,13.41 L4.29,19.71 L5.7,21.12 L12,14.83 L18.3,21.12 L19.71,19.71 L13.41,13.41 L19.71,7.12 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_refresh.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M17.65,6.35 C16.2,4.9 14.21,4 12,4 C7.58,4 4.01,7.58 4.01,12 C4.01,16.42 7.58,20 12,20 C15.73,20 18.84,17.45 19.73,14 H17.65 C16.83,16.33 14.61,18 12,18 C8.69,18 6,15.31 6,12 C6,8.69 8.69,6 12,6 C13.66,6 15.14,6.69 16.22,7.78 L13,11 H20 V4 L17.65,6.35 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_add.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M19,13 H13 V19 H11 V13 H5 V11 H11 V5 H13 V11 H19 V13 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_google_g.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#4285F4"
        android:pathData="M21.8,12.2 C21.8,11.5 21.7,10.8 21.6,10.2 H12 V14.1 H17.5 C17.3,15.3 16.5,16.4 15.4,17.1 V19.6 H18.7 C20.6,17.8 21.8,15.3 21.8,12.2 Z" />
    <path
        android:fillColor="#34A853"
        android:pathData="M12,22 C14.8,22 17.1,21.1 18.7,19.6 L15.4,17.1 C14.5,17.7 13.4,18.1 12,18.1 C9.4,18.1 7.2,16.3 6.4,13.9 H3 V16.5 C4.6,19.7 8,22 12,22 Z" />
    <path
        android:fillColor="#FBBC05"
        android:pathData="M6.4,13.9 C6.2,13.3 6.1,12.7 6.1,12 C6.1,11.3 6.2,10.7 6.4,10.1 V7.5 H3 C2.3,8.9 2,10.4 2,12 C2,13.6 2.3,15.1 3,16.5 L6.4,13.9 Z" />
    <path
        android:fillColor="#EA4335"
        android:pathData="M12,5.9 C13.5,5.9 14.9,6.4 15.9,7.4 L18.8,4.5 C17.1,2.9 14.8,2 12,2 C8,2 4.6,4.3 3,7.5 L6.4,10.1 C7.2,7.7 9.4,5.9 12,5.9 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_youtube.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#FF0033"
        android:pathData="M21.6,7.2 C21.4,6.3 20.7,5.6 19.8,5.4 C18.2,5 12,5 12,5 C12,5 5.8,5 4.2,5.4 C3.3,5.6 2.6,6.3 2.4,7.2 C2,8.8 2,12 2,12 C2,12 2,15.2 2.4,16.8 C2.6,17.7 3.3,18.4 4.2,18.6 C5.8,19 12,19 12,19 C12,19 18.2,19 19.8,18.6 C20.7,18.4 21.4,17.7 21.6,16.8 C22,15.2 22,12 22,12 C22,12 22,8.8 21.6,7.2 Z" />
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M10,15 V9 L15.2,12 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_instagram.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:aapt="http://schemas.android.com/aapt"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:pathData="M7,3 H17 C19.2,3 21,4.8 21,7 V17 C21,19.2 19.2,21 17,21 H7 C4.8,21 3,19.2 3,17 V7 C3,4.8 4.8,3 7,3 Z">
        <aapt:attr name="android:fillColor">
            <gradient
                android:endX="21"
                android:endY="3"
                android:startX="3"
                android:startY="21"
                android:type="linear">
                <item android:color="#FEDA75" android:offset="0.0" />
                <item android:color="#D62976" android:offset="0.5" />
                <item android:color="#962FBF" android:offset="1.0" />
            </gradient>
        </aapt:attr>
    </path>
    <path
        android:fillColor="#00000000"
        android:pathData="M12,8.5 C13.9,8.5 15.5,10.1 15.5,12 C15.5,13.9 13.9,15.5 12,15.5 C10.1,15.5 8.5,13.9 8.5,12 C8.5,10.1 10.1,8.5 12,8.5 Z"
        android:strokeColor="#FFFFFF"
        android:strokeWidth="1.8" />
    <path
        android:fillColor="#FFFFFF"
        android:pathData="M16.8,6.2 C17.4,6.2 17.8,6.6 17.8,7.2 C17.8,7.8 17.4,8.2 16.8,8.2 C16.2,8.2 15.8,7.8 15.8,7.2 C15.8,6.6 16.2,6.2 16.8,6.2 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_private_mask.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M3,11 H21" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M7.5,11 L9,6.5 C9.3,5.6 10.1,5 11,5 H13 C13.9,5 14.7,5.6 15,6.5 L16.5,11" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M7.5,16.5 A2.5,2.5 0 1,1 7.49,16.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M16.5,16.5 A2.5,2.5 0 1,1 16.49,16.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M10,16.5 H14" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_trash.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4,6.5 H20" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M9.5,6.5 V4.5 C9.5,3.9 9.9,3.5 10.5,3.5 H13.5 C14.1,3.5 14.5,3.9 14.5,4.5 V6.5" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M6.5,6.5 L7.4,19 C7.5,19.8 8.2,20.5 9,20.5 H15 C15.8,20.5 16.5,19.8 16.6,19 L17.5,6.5" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M10.2,10.5 V16.5 M13.8,10.5 V16.5" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_bookmark.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M6.5,4.5 C6.5,3.9 7,3.5 7.5,3.5 H16.5 C17,3.5 17.5,3.9 17.5,4.5 V20.5 L12,16.8 L6.5,20.5 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_download.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,4 V15 M8,11.5 L12,15.5 L16,11.5" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4.5,16.5 V18.5 C4.5,19.3 5.2,20 6,20 H18 C18.8,20 19.5,19.3 19.5,18.5 V16.5" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_history.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4.5,12 A7.5,7.5 0 1,0 6.7,6.7 L4.5,9" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4.5,4.8 V9 H8.7" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,8 V12.2 L14.8,14" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_extension.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M14.5,6.5 H17.5 C18.3,6.5 19,7.2 19,8 V11 C20.4,11 21,11.9 21,12.8 C21,13.7 20.4,14.5 19,14.5 V18 C19,18.8 18.3,19.5 17.5,19.5 H6.5 C5.7,19.5 5,18.8 5,18 V8 C5,7.2 5.7,6.5 6.5,6.5 H9.5 C9.5,5.1 10.6,4 12,4 C13.4,4 14.5,5.1 14.5,6.5 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_settings.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4,7 H9 M13,7 H20 M11,5 A2,2 0 1,1 10.99,5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4,12 H15 M19,12 H20 M17,10 A2,2 0 1,1 16.99,10 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4,17 H7 M11,17 H20 M9,15 A2,2 0 1,1 8.99,15 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_night_mode.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M19.5,14.8 A7.5,7.5 0 0,1 9.2,4.5 A7.5,7.5 0 1,0 19.5,14.8 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_desktop.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4.5,4.5 H19.5 C20.3,4.5 21,5.2 21,6 V15 C21,15.8 20.3,16.5 19.5,16.5 H4.5 C3.7,16.5 3,15.8 3,15 V6 C3,5.2 3.7,4.5 4.5,4.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,16.5 V20 M8.5,20 H15.5" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_find.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M10.8,4.5 A6.3,6.3 0 1,1 10.79,4.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M15.6,15.6 L20,20" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_translate.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#F5F3FF"
        android:pathData="M12.87,15.07 L10.33,12.56 L10.36,12.53 C12.1,10.59 13.34,8.36 14.07,6 H17 V4 H10 V2 H8 V4 H1 V5.99 H12.17 C11.5,7.92 10.44,9.75 9,11.35 C8.07,10.32 7.3,9.19 6.69,8 H4.69 C5.42,9.63 6.42,11.17 7.67,12.56 L2.58,17.58 L4,19 L9,14 L12.11,17.11 L12.87,15.07 Z M18.5,10 H16.5 L12,22 H14 L15.12,19 H19.87 L21,22 H23 L18.5,10 Z M15.88,17 L17.5,12.67 L19.12,17 H15.88 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_share.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M17.5,3.5 A2.5,2.5 0 1,1 17.49,3.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M6.5,9.5 A2.5,2.5 0 1,1 6.49,9.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M17.5,15.5 A2.5,2.5 0 1,1 17.49,15.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M8.7,10.8 L15.3,7.2 M8.7,13.2 L15.3,16.8" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_pip.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M4.5,5 H19.5 C20.3,5 21,5.7 21,6.5 V17.5 C21,18.3 20.3,19 19.5,19 H4.5 C3.7,19 3,18.3 3,17.5 V6.5 C3,5.7 3.7,5 4.5,5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#9D4EDD"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12.5,11.5 H17.5 C18,11.5 18.5,11.9 18.5,12.5 V15.5 C18.5,16 18,16.5 17.5,16.5 H12.5 C12,16.5 11.5,16 11.5,15.5 V12.5 C11.5,11.9 12,11.5 12.5,11.5 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_exp_pill_active.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#110D1D" />
    <stroke
        android:width="1.6dp"
        android:color="#9D4EDD" />
    <corners android:radius="24dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_exp_pill_inactive.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#110D1D" />
    <stroke
        android:width="1dp"
        android:color="#2E1F47" />
    <corners android:radius="24dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_agent_pill_active.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#110D1D" />
    <stroke
        android:width="1.6dp"
        android:color="#00D2FF" />
    <corners android:radius="24dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_reels.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M5,4 H19 C20.1,4 21,4.9 21,6 V18 C21,19.1 20.1,20 19,20 H5 C3.9,20 3,19.1 3,18 V6 C3,4.9 3.9,4 5,4 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M3,9 H21 M8.5,4 L10.5,9 M14.5,4 L16.5,9" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#D946EF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M10.5,12.2 L15,14.7 L10.5,17.2 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_inbox.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M20.5,3.5 L10.5,13.5" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M20.5,3.5 L14,20.5 L10.5,13.5 L3.5,10 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_agent.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#00D2FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,2.5 L20.5,7.3 V16.7 L12,21.5 L3.5,16.7 V7.3 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#00D2FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M8.5,12 C9.6,10.3 10.8,9.6 12,9.6 C13.2,9.6 14.4,10.3 15.5,12 C14.4,13.7 13.2,14.4 12,14.4 C10.8,14.4 9.6,13.7 8.5,12 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#F5F3FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M12,11.1 A0.9,0.9 0 1,1 11.99,11.1 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_speaker.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#00D2FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M11,5.5 L6.5,9.5 H3.5 V14.5 H6.5 L11,18.5 Z" />
    <path
        android:fillColor="#00000000"
        android:strokeColor="#00D2FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M15,9.5 C16.3,10.8 16.3,13.2 15,14.5 M18,7 C20.6,9.7 20.6,14.3 18,17" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_link.xml
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path
        android:fillColor="#00000000"
        android:strokeColor="#00D2FF"
        android:strokeWidth="1.7"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="M10,14 L14,10 M8.5,10.5 L6.5,12.5 C4.8,14.2 4.8,16.8 6.5,18.5 C8.2,20.2 10.8,20.2 12.5,18.5 L14.5,16.5 M15.5,13.5 L17.5,11.5 C19.2,9.8 19.2,7.2 17.5,5.5 C15.8,3.8 13.2,3.8 11.5,5.5 L9.5,7.5" />
</vector>
EOF


cat << 'EOF' > app/src/main/res/drawable/ic_play.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#F5F3FF" android:pathData="M8,5 V19 L19,12 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_pause.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#F5F3FF" android:pathData="M6,5 H10 V19 H6 Z M14,5 H18 V19 H14 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_prev.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#F5F3FF" android:pathData="M6,6 H8 V18 H6 Z M9.5,12 L18,18 V6 Z" />
</vector>
EOF

cat << 'EOF' > app/src/main/res/drawable/ic_next.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="24dp"
    android:height="24dp"
    android:viewportWidth="24"
    android:viewportHeight="24">
    <path android:fillColor="#F5F3FF" android:pathData="M6,18 L14.5,12 L6,6 Z M16,6 H18 V18 H16 Z" />
</vector>
EOF

# =============================================================================
# 6. Ultraviolet UI Drawables (Zero Blur, Crisp 1dp Rim Borders)
# =============================================================================
cat << 'EOF' > app/src/main/res/drawable/bg_search_pill.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#141022" />
    <stroke android:width="1dp" android:color="#1AFFFFFF" />
    <corners android:radius="28dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_search_pill_focused.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#141022" />
    <stroke android:width="1.6dp" android:color="@color/ultraviolet_glow" />
    <corners android:radius="28dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_segmented_track.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#110D1D" />
    <stroke android:width="1dp" android:color="#14FFFFFF" />
    <corners android:radius="26dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_segmented_thumb.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#22163B" />
    <stroke android:width="1.5dp" android:color="@color/ultraviolet_glow" />
    <corners android:radius="22dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_segmented_thumb_azure.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#102230" />
    <stroke android:width="1.5dp" android:color="@color/electric_azure" />
    <corners android:radius="22dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_violet_circle.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="oval">
    <gradient
        android:angle="135"
        android:endColor="@color/ultraviolet_glow"
        android:startColor="@color/violet_deep" />
    <stroke android:width="1dp" android:color="@color/neon_magenta" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_speed_dial.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#141022" />
    <stroke android:width="1dp" android:color="#14FFFFFF" />
    <corners android:radius="18dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_card_ultraviolet.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="#141022" />
    <stroke android:width="1dp" android:color="#14FFFFFF" />
    <corners android:radius="20dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_dock_curved.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_card" />
    <stroke android:width="1dp" android:color="#18FFFFFF" />
    <corners android:topLeftRadius="26dp" android:topRightRadius="26dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_center_k_orb.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="oval">
    <gradient
        android:angle="270"
        android:endColor="#1B1033"
        android:startColor="#351C63" />
    <stroke android:width="1.6dp" android:color="@color/ultraviolet_glow" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_url_pill.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_card" />
    <stroke android:width="1dp" android:color="@color/rim_border" />
    <corners android:radius="22dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_counter.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@android:color/transparent" />
    <stroke android:width="1.5dp" android:color="@color/ice_white" />
    <corners android:radius="6dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_shield_pill.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/violet_tint" />
    <stroke android:width="1dp" android:color="@color/ultraviolet_glow" />
    <corners android:radius="14dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_badge_new.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <gradient
        android:angle="0"
        android:endColor="@color/neon_magenta"
        android:startColor="@color/ultraviolet_glow" />
    <corners android:radius="12dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_card_active.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_card" />
    <stroke android:width="1.8dp" android:color="@color/ultraviolet_glow" />
    <corners android:radius="22dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_card_inactive.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_card" />
    <stroke android:width="1dp" android:color="@color/rim_border" />
    <corners android:radius="22dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_private_cta.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <gradient
        android:angle="0"
        android:endColor="#3D1C6E"
        android:startColor="#241045" />
    <stroke android:width="1.4dp" android:color="@color/neon_magenta" />
    <corners android:radius="28dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_bottom_sheet.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_card" />
    <stroke android:width="1dp" android:color="@color/rim_border" />
    <corners android:topLeftRadius="24dp" android:topRightRadius="24dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/progress_ultraviolet.xml
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:id="@android:id/background">
        <shape>
            <solid android:color="@color/rim_border" />
        </shape>
    </item>
    <item android:id="@android:id/progress">
        <clip>
            <shape>
                <gradient
                    android:angle="0"
                    android:endColor="@color/neon_magenta"
                    android:startColor="@color/electric_azure"
                    android:type="linear" />
            </shape>
        </clip>
    </item>
</layer-list>
EOF

# =============================================================================
# 7. XML Layouts (All 6 Ultraviolet Screens — Dock Overlap Fixed)
# =============================================================================
cat << 'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/rootContainer"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/canvas_obsidian">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:orientation="vertical">

        <!-- Compact Top Floating URL Pill (Visible on web pages, hidden on Home & PiP) -->
        <LinearLayout
            android:id="@+id/topUrlBar"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:background="@color/canvas_obsidian"
            android:orientation="vertical"
            android:paddingStart="12dp"
            android:paddingTop="8dp"
            android:paddingEnd="12dp"
            android:paddingBottom="6dp"
            android:visibility="gone">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="44dp"
                android:background="@drawable/bg_url_pill"
                android:gravity="center_vertical"
                android:orientation="horizontal"
                android:paddingStart="12dp"
                android:paddingEnd="8dp">

                <ImageView
                    android:id="@+id/lockIcon"
                    android:layout_width="16dp"
                    android:layout_height="16dp"
                    android:layout_marginEnd="8dp"
                    android:contentDescription="HTTPS"
                    android:src="@drawable/ic_lock" />

                <EditText
                    android:id="@+id/urlInput"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:background="@android:color/transparent"
                    android:ellipsize="end"
                    android:hint="@string/search_hint"
                    android:imeOptions="actionGo"
                    android:inputType="textUri"
                    android:maxLines="1"
                    android:selectAllOnFocus="true"
                    android:fontFamily="sans-serif-medium"
                    android:singleLine="true"
                    android:textColor="@color/ice_white"
                    android:textColorHint="@color/muted_lavender"
                    android:textSize="14sp" />

                <LinearLayout
                    android:id="@+id/urlShieldBadge"
                    android:layout_width="wrap_content"
                    android:layout_height="28dp"
                    android:layout_marginStart="6dp"
                    android:background="@drawable/bg_shield_pill"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:orientation="horizontal"
                    android:paddingStart="8dp"
                    android:paddingEnd="8dp">

                    <ImageView
                        android:id="@+id/urlEngineIcon"
                        android:layout_width="14dp"
                        android:layout_height="14dp"
                        android:contentDescription="Engine"
                        android:src="@drawable/ic_shield" />

                    <TextView
                        android:id="@+id/urlBlockedCount"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="4dp"
                        android:text="0"
                        android:textColor="@color/ice_white"
                        android:textSize="11sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <ImageView
                    android:id="@+id/urlReloadBtn"
                    android:layout_width="32dp"
                    android:layout_height="32dp"
                    android:layout_marginStart="4dp"
                    android:clickable="true"
                    android:contentDescription="Reload or Stop"
                    android:focusable="true"
                    android:padding="6dp"
                    android:src="@drawable/ic_refresh" />

                <ImageView
                    android:id="@+id/urlOverflowBtn"
                    android:layout_width="32dp"
                    android:layout_height="32dp"
                    android:layout_marginStart="2dp"
                    android:clickable="true"
                    android:contentDescription="Menu"
                    android:focusable="true"
                    android:padding="6dp"
                    android:src="@drawable/ic_more_vert" />
            </LinearLayout>
        </LinearLayout>

        <!-- URL Quick-Action Bar (appears when urlInput gains focus) -->
        <LinearLayout
            android:id="@+id/urlQuickActionsBar"
            android:layout_width="match_parent"
            android:layout_height="40dp"
            android:background="@color/canvas_obsidian"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingStart="12dp"
            android:paddingEnd="12dp"
            android:paddingBottom="4dp"
            android:visibility="gone">

            <TextView
                android:id="@+id/chipCopyUrl"
                android:layout_width="wrap_content"
                android:layout_height="30dp"
                android:background="@drawable/bg_url_pill"
                android:clickable="true"
                android:focusable="true"
                android:fontFamily="sans-serif-medium"
                android:gravity="center"
                android:paddingStart="12dp"
                android:paddingEnd="12dp"
                android:text="Copy URL"
                android:textColor="@color/ice_white"
                android:textSize="12sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/chipPasteGo"
                android:layout_width="wrap_content"
                android:layout_height="30dp"
                android:layout_marginStart="8dp"
                android:background="@drawable/bg_shield_pill"
                android:clickable="true"
                android:focusable="true"
                android:fontFamily="sans-serif-medium"
                android:gravity="center"
                android:paddingStart="12dp"
                android:paddingEnd="12dp"
                android:text="Paste &amp; Go"
                android:textColor="@color/ice_white"
                android:textSize="12sp"
                android:textStyle="bold" />

            <TextView
                android:id="@+id/chipShareUrl"
                android:layout_width="wrap_content"
                android:layout_height="30dp"
                android:layout_marginStart="8dp"
                android:background="@drawable/bg_url_pill"
                android:clickable="true"
                android:focusable="true"
                android:fontFamily="sans-serif-medium"
                android:gravity="center"
                android:paddingStart="12dp"
                android:paddingEnd="12dp"
                android:text="Share"
                android:textColor="@color/ice_white"
                android:textSize="12sp"
                android:textStyle="bold" />
        </LinearLayout>

        <!-- Inline Find-in-Page Bar -->
        <LinearLayout
            android:id="@+id/findInPageBar"
            android:layout_width="match_parent"
            android:layout_height="44dp"
            android:background="@color/elevated_card"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingStart="12dp"
            android:paddingEnd="8dp"
            android:visibility="gone">

            <EditText
                android:id="@+id/findInput"
                android:layout_width="0dp"
                android:layout_height="match_parent"
                android:layout_weight="1"
                android:background="@android:color/transparent"
                android:hint="Find in page..."
                android:imeOptions="actionSearch"
                android:inputType="text"
                android:fontFamily="sans-serif-medium"
                android:singleLine="true"
                android:textColor="@color/ice_white"
                android:textColorHint="@color/muted_lavender"
                android:textSize="14sp" />

            <ImageView
                android:id="@+id/findPrevBtn"
                android:layout_width="34dp"
                android:layout_height="34dp"
                android:clickable="true"
                android:contentDescription="Previous match"
                android:focusable="true"
                android:padding="7dp"
                android:src="@drawable/ic_arrow_back" />

            <ImageView
                android:id="@+id/findNextBtn"
                android:layout_width="34dp"
                android:layout_height="34dp"
                android:clickable="true"
                android:contentDescription="Next match"
                android:focusable="true"
                android:padding="7dp"
                android:src="@drawable/ic_arrow_forward" />

            <ImageView
                android:id="@+id/findCloseBtn"
                android:layout_width="34dp"
                android:layout_height="34dp"
                android:clickable="true"
                android:contentDescription="Close find"
                android:focusable="true"
                android:padding="7dp"
                android:src="@drawable/ic_close" />
        </LinearLayout>

        <!-- Thin 2dp Ultraviolet Progress Bar -->
        <ProgressBar
            android:id="@+id/pageProgressBar"
            style="?android:attr/progressBarStyleHorizontal"
            android:layout_width="match_parent"
            android:layout_height="2dp"
            android:max="100"
            android:progress="0"
            android:progressDrawable="@drawable/progress_ultraviolet"
            android:visibility="gone" />

        <!-- Main Viewport (58dp bottom margin prevents dock from overlapping website controls) -->
        <FrameLayout
            android:id="@+id/viewportContainer"
            android:layout_width="match_parent"
            android:layout_height="0dp"
            android:layout_marginBottom="58dp"
            android:layout_weight="1"
            android:background="@color/canvas_obsidian">

            <androidx.swiperefreshlayout.widget.SwipeRefreshLayout
                android:id="@+id/swipeRefreshLayout"
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:visibility="gone">

                <FrameLayout
                    android:id="@+id/engineHost"
                    android:layout_width="match_parent"
                    android:layout_height="match_parent"
                    android:background="@color/canvas_obsidian" />
            </androidx.swiperefreshlayout.widget.SwipeRefreshLayout>

            <!-- Branded Inline Error & SSL Interstitial Overlay -->
            <LinearLayout
                android:id="@+id/browserErrorOverlay"
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:background="@color/canvas_obsidian"
                android:gravity="center"
                android:orientation="vertical"
                android:paddingStart="24dp"
                android:paddingEnd="24dp"
                android:visibility="gone">

                <ImageView
                    android:id="@+id/errorIcon"
                    android:layout_width="48dp"
                    android:layout_height="48dp"
                    android:contentDescription="Page Error"
                    android:src="@drawable/ic_shield" />

                <TextView
                    android:id="@+id/errorTitleText"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="16dp"
                    android:fontFamily="sans-serif-black"
                    android:gravity="center"
                    android:text="Connection Interrupted"
                    android:textColor="@color/ice_white"
                    android:textSize="20sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/errorDetailText"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="8dp"
                    android:fontFamily="sans-serif"
                    android:gravity="center"
                    android:lineSpacingExtra="4dp"
                    android:text="Unable to load this page securely."
                    android:textColor="@color/muted_lavender"
                    android:textSize="13sp" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="24dp"
                    android:gravity="center"
                    android:orientation="horizontal">

                    <TextView
                        android:id="@+id/errorRetryBtn"
                        android:layout_width="0dp"
                        android:layout_height="48dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_exp_pill_active"
                        android:clickable="true"
                        android:focusable="true"
                        android:fontFamily="sans-serif-medium"
                        android:gravity="center"
                        android:text="Retry"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/errorSwitchEngineBtn"
                        android:layout_width="0dp"
                        android:layout_height="48dp"
                        android:layout_marginStart="12dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_agent_pill_active"
                        android:clickable="true"
                        android:focusable="true"
                        android:fontFamily="sans-serif-medium"
                        android:gravity="center"
                        android:text="Switch Engine"
                        android:textColor="@color/electric_azure"
                        android:textSize="14sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <TextView
                    android:id="@+id/errorSslProceedBtn"
                    android:layout_width="wrap_content"
                    android:layout_height="48dp"
                    android:layout_marginTop="12dp"
                    android:clickable="true"
                    android:focusable="true"
                    android:fontFamily="sans-serif-medium"
                    android:gravity="center"
                    android:paddingStart="16dp"
                    android:paddingEnd="16dp"
                    android:text="Proceed Once (Unsafe SSL)"
                    android:textColor="@color/neon_magenta"
                    android:textSize="13sp"
                    android:textStyle="bold"
                    android:visibility="gone" />
            </LinearLayout>

            <!-- Ultraviolet Home Screen (kinetic://home) -->
            <ScrollView
                android:id="@+id/homeScreen"
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:background="@drawable/bg_aurora_waves"
                android:fillViewport="true"
                android:overScrollMode="never">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:gravity="center_horizontal"
                    android:orientation="vertical"
                    android:paddingStart="20dp"
                    android:paddingTop="14dp"
                    android:paddingEnd="20dp"
                    android:paddingBottom="32dp">

                    <LinearLayout
                        android:layout_width="match_parent"
                        android:layout_height="44dp"
                        android:gravity="center_vertical"
                        android:orientation="horizontal">

                        <ImageView
                            android:id="@+id/homeGridBtn"
                            android:layout_width="38dp"
                            android:layout_height="38dp"
                            android:clickable="true"
                            android:contentDescription="Bookmarks"
                            android:focusable="true"
                            android:padding="7dp"
                            android:src="@drawable/ic_grid" />

                        <View
                            android:layout_width="0dp"
                            android:layout_height="1dp"
                            android:layout_weight="1" />

                        <ImageView
                            android:id="@+id/homeProfileBtn"
                            android:layout_width="38dp"
                            android:layout_height="38dp"
                            android:clickable="true"
                            android:contentDescription="Settings"
                            android:focusable="true"
                            android:padding="7dp"
                            android:src="@drawable/ic_profile" />
                    </LinearLayout>

                    <!-- Hero Crest & Wordmark -->
                    <LinearLayout
                        android:id="@+id/homeHeroBlock"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="20dp"
                        android:gravity="center_horizontal"
                        android:orientation="vertical">

                        <ImageView
                            android:layout_width="92dp"
                            android:layout_height="92dp"
                            android:contentDescription="@string/app_name"
                            android:src="@drawable/ic_kinetic_logo" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="10dp"
                            android:fontFamily="sans-serif-black"
                            android:letterSpacing="0.32"
                            android:text="KINETIC"
                            android:textColor="@color/ice_white"
                            android:textSize="30sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="4dp"
                            android:fontFamily="sans-serif"
                            android:letterSpacing="0.16"
                            android:text="@string/home_tagline"
                            android:textColor="@color/muted_lavender"
                            android:textSize="11sp"
                            android:textStyle="bold" />
                    </LinearLayout>

                    <!-- Unified Glass Sliding Experience Capsule (Normal | Reels | Agent) -->
                    <FrameLayout
                        android:id="@+id/homeExpCapsule"
                        android:layout_width="match_parent"
                        android:layout_height="52dp"
                        android:layout_marginTop="20dp"
                        android:background="@drawable/bg_segmented_track"
                        android:padding="4dp">

                        <View
                            android:id="@+id/expSlidingIndicator"
                            android:layout_width="104dp"
                            android:layout_height="match_parent"
                            android:background="@drawable/bg_segmented_thumb" />

                        <LinearLayout
                            android:layout_width="match_parent"
                            android:layout_height="match_parent"
                            android:orientation="horizontal">

                            <LinearLayout
                                android:id="@+id/expNormalHome"
                                android:layout_width="0dp"
                                android:layout_height="match_parent"
                                android:layout_weight="1"
                                android:clickable="true"
                                android:focusable="true"
                                android:gravity="center"
                                android:orientation="horizontal">

                                <ImageView
                                    android:layout_width="17dp"
                                    android:layout_height="17dp"
                                    android:contentDescription="Normal Mode"
                                    android:src="@drawable/ic_bolt" />

                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:layout_marginStart="6dp"
                                    android:fontFamily="sans-serif"
                                    android:text="Normal"
                                    android:textColor="@color/ice_white"
                                    android:textSize="13sp"
                                    android:textStyle="bold" />
                            </LinearLayout>

                            <LinearLayout
                                android:id="@+id/expReelsHome"
                                android:layout_width="0dp"
                                android:layout_height="match_parent"
                                android:layout_weight="1"
                                android:clickable="true"
                                android:focusable="true"
                                android:gravity="center"
                                android:orientation="horizontal">

                                <ImageView
                                    android:layout_width="17dp"
                                    android:layout_height="17dp"
                                    android:contentDescription="Reels Mode"
                                    android:src="@drawable/ic_reels" />

                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:layout_marginStart="6dp"
                                    android:fontFamily="sans-serif"
                                    android:text="Reels"
                                    android:textColor="@color/ice_white"
                                    android:textSize="13sp"
                                    android:textStyle="bold" />
                            </LinearLayout>

                            <LinearLayout
                                android:id="@+id/expAgentHome"
                                android:layout_width="0dp"
                                android:layout_height="match_parent"
                                android:layout_weight="1"
                                android:clickable="true"
                                android:focusable="true"
                                android:gravity="center"
                                android:orientation="horizontal">

                                <ImageView
                                    android:layout_width="17dp"
                                    android:layout_height="17dp"
                                    android:contentDescription="Agent Mode"
                                    android:src="@drawable/ic_agent" />

                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:layout_marginStart="6dp"
                                    android:fontFamily="sans-serif"
                                    android:text="Agent"
                                    android:textColor="@color/electric_azure"
                                    android:textSize="13sp"
                                    android:textStyle="bold" />
                            </LinearLayout>
                        </LinearLayout>
                    </FrameLayout>

                    <!-- Elevated Glass Search Pill -->
                    <LinearLayout
                        android:id="@+id/homeSearchPillContainer"
                        android:layout_width="match_parent"
                        android:layout_height="54dp"
                        android:layout_marginTop="16dp"
                        android:background="@drawable/bg_search_pill"
                        android:gravity="center_vertical"
                        android:orientation="horizontal"
                        android:paddingStart="16dp"
                        android:paddingEnd="6dp">

                        <ImageView
                            android:layout_width="22dp"
                            android:layout_height="22dp"
                            android:contentDescription="Google"
                            android:src="@drawable/ic_google_g" />

                        <EditText
                            android:id="@+id/homeSearchInput"
                            android:layout_width="0dp"
                            android:layout_height="match_parent"
                            android:layout_marginStart="12dp"
                            android:layout_marginEnd="8dp"
                            android:layout_weight="1"
                            android:background="@android:color/transparent"
                            android:fontFamily="sans-serif"
                            android:hint="@string/search_hint"
                            android:imeOptions="actionGo"
                            android:inputType="textUri"
                            android:maxLines="1"
                            android:singleLine="true"
                            android:textColor="@color/ice_white"
                            android:textColorHint="@color/muted_lavender"
                            android:textSize="15sp" />

                        <FrameLayout
                            android:id="@+id/homeSearchGoBtn"
                            android:layout_width="42dp"
                            android:layout_height="42dp"
                            android:background="@drawable/bg_violet_circle"
                            android:clickable="true"
                            android:contentDescription="Go"
                            android:focusable="true">

                            <ImageView
                                android:layout_width="20dp"
                                android:layout_height="20dp"
                                android:layout_gravity="center"
                                android:contentDescription="Go"
                                android:src="@drawable/ic_arrow_forward" />
                        </FrameLayout>
                    </LinearLayout>

                    <!-- Dynamic 4-Column Speed-Dial Grid -->
                    <LinearLayout
                        android:id="@+id/speedDialContainer"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="20dp"
                        android:orientation="vertical" />

                    <!-- 2-Column Live Shield Telemetry Dashboard -->
                    <LinearLayout
                        android:id="@+id/homeTelemetryDashboard"
                        android:layout_width="match_parent"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="20dp"
                        android:orientation="horizontal">

                        <!-- Card 1: Trackers Blocked -->
                        <LinearLayout
                            android:id="@+id/telemetryBlockedCard"
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_weight="1"
                            android:background="@drawable/bg_card_ultraviolet"
                            android:clickable="true"
                            android:focusable="true"
                            android:orientation="vertical"
                            android:paddingStart="16dp"
                            android:paddingTop="16dp"
                            android:paddingEnd="16dp"
                            android:paddingBottom="16dp">

                            <LinearLayout
                                android:layout_width="match_parent"
                                android:layout_height="wrap_content"
                                android:gravity="center_vertical"
                                android:orientation="horizontal">

                                <ImageView
                                    android:layout_width="16dp"
                                    android:layout_height="16dp"
                                    android:contentDescription="Shield"
                                    android:src="@drawable/ic_shield" />

                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:layout_marginStart="6dp"
                                    android:fontFamily="sans-serif"
                                    android:letterSpacing="0.06"
                                    android:text="BLOCKED"
                                    android:textColor="@color/muted_lavender"
                                    android:textSize="11sp"
                                    android:textStyle="bold" />
                            </LinearLayout>

                            <TextView
                                android:id="@+id/telemetryBlockedCount"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="8dp"
                                android:fontFamily="sans-serif-black"
                                android:text="0"
                                android:textColor="@color/ice_white"
                                android:textSize="26sp"
                                android:textStyle="bold" />

                            <TextView
                                android:id="@+id/telemetryShieldStatus"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="4dp"
                                android:ellipsize="end"
                                android:fontFamily="sans-serif"
                                android:maxLines="1"
                                android:text="Kinetic Shield active"
                                android:textColor="@color/muted_lavender"
                                android:textSize="11sp" />
                        </LinearLayout>

                        <!-- Card 2: Active Engine & Data Saved -->
                        <LinearLayout
                            android:id="@+id/telemetryEngineCard"
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_marginStart="12dp"
                            android:layout_weight="1"
                            android:background="@drawable/bg_card_ultraviolet"
                            android:clickable="true"
                            android:focusable="true"
                            android:orientation="vertical"
                            android:paddingStart="16dp"
                            android:paddingTop="16dp"
                            android:paddingEnd="16dp"
                            android:paddingBottom="16dp">

                            <LinearLayout
                                android:layout_width="match_parent"
                                android:layout_height="wrap_content"
                                android:gravity="center_vertical"
                                android:orientation="horizontal">

                                <ImageView
                                    android:layout_width="16dp"
                                    android:layout_height="16dp"
                                    android:contentDescription="Engine"
                                    android:src="@drawable/ic_bolt" />

                                <TextView
                                    android:layout_width="wrap_content"
                                    android:layout_height="wrap_content"
                                    android:layout_marginStart="6dp"
                                    android:fontFamily="sans-serif"
                                    android:letterSpacing="0.06"
                                    android:text="ACTIVE ENGINE"
                                    android:textColor="@color/muted_lavender"
                                    android:textSize="11sp"
                                    android:textStyle="bold" />
                            </LinearLayout>

                            <TextView
                                android:id="@+id/telemetryDataSaved"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="8dp"
                                android:fontFamily="sans-serif-black"
                                android:text="Turbo"
                                android:textColor="@color/electric_azure"
                                android:textSize="22sp"
                                android:textStyle="bold" />

                            <TextView
                                android:id="@+id/telemetryEngineStatus"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="4dp"
                                android:ellipsize="end"
                                android:fontFamily="sans-serif"
                                android:maxLines="1"
                                android:text="Strict ETP + AdBlock"
                                android:textColor="@color/muted_lavender"
                                android:textSize="11sp" />
                        </LinearLayout>
                    </LinearLayout>

                    <!-- Sleek Glass Privacy Summary Card -->
                    <LinearLayout
                        android:id="@+id/privacyBannerCard"
                        android:layout_width="match_parent"
                        android:layout_height="72dp"
                        android:layout_marginTop="12dp"
                        android:background="@drawable/bg_card_ultraviolet"
                        android:clickable="true"
                        android:focusable="true"
                        android:gravity="center_vertical"
                        android:orientation="horizontal"
                        android:paddingStart="18dp"
                        android:paddingEnd="16dp">

                        <ImageView
                            android:layout_width="32dp"
                            android:layout_height="32dp"
                            android:contentDescription="Kinetic Shield"
                            android:src="@drawable/ic_kinetic_logo" />

                        <LinearLayout
                            android:layout_width="0dp"
                            android:layout_height="wrap_content"
                            android:layout_marginStart="14dp"
                            android:layout_weight="1"
                            android:orientation="vertical">

                            <TextView
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:fontFamily="sans-serif"
                                android:text="@string/privacy_banner"
                                android:textColor="@color/ice_white"
                                android:textSize="14sp"
                                android:textStyle="bold" />

                            <TextView
                                android:id="@+id/homeShieldStatsText"
                                android:layout_width="wrap_content"
                                android:layout_height="wrap_content"
                                android:layout_marginTop="2dp"
                                android:fontFamily="sans-serif"
                                android:text="Kinetic Shield active  •  0 blocked"
                                android:textColor="@color/muted_lavender"
                                android:textSize="11sp" />
                        </LinearLayout>

                        <ImageView
                            android:layout_width="20dp"
                            android:layout_height="20dp"
                            android:contentDescription="Open Shield"
                            android:src="@drawable/ic_arrow_forward" />
                    </LinearLayout>
                </LinearLayout>
            </ScrollView>
        </FrameLayout>
    </LinearLayout>

    <!-- Signature 5-Button Curved Bottom Dock + Raised 64dp Center K Orb -->
    <FrameLayout
        android:id="@+id/bottomDockContainer"
        android:layout_width="match_parent"
        android:layout_height="74dp"
        android:layout_gravity="bottom">

        <LinearLayout
            android:id="@+id/bottomDockBar"
            android:layout_width="match_parent"
            android:layout_height="58dp"
            android:layout_gravity="bottom"
            android:background="@drawable/bg_dock_curved"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingStart="12dp"
            android:paddingEnd="12dp">

            <ImageView
                android:id="@+id/dockBackBtn"
                android:layout_width="0dp"
                android:layout_height="44dp"
                android:layout_weight="1"
                android:clickable="true"
                android:contentDescription="Back"
                android:focusable="true"
                android:padding="10dp"
                android:src="@drawable/ic_arrow_back" />

            <ImageView
                android:id="@+id/dockForwardBtn"
                android:layout_width="0dp"
                android:layout_height="44dp"
                android:layout_weight="1"
                android:clickable="true"
                android:contentDescription="Forward"
                android:focusable="true"
                android:padding="10dp"
                android:src="@drawable/ic_arrow_forward" />

            <View
                android:layout_width="72dp"
                android:layout_height="1dp" />

            <FrameLayout
                android:id="@+id/dockTabsBtn"
                android:layout_width="0dp"
                android:layout_height="44dp"
                android:layout_weight="1"
                android:clickable="true"
                android:contentDescription="Tabs"
                android:focusable="true">

                <TextView
                    android:id="@+id/tabCounterBtn"
                    android:layout_width="24dp"
                    android:layout_height="24dp"
                    android:layout_gravity="center"
                    android:background="@drawable/bg_tab_counter"
                    android:gravity="center"
                    android:text="1"
                    android:textColor="@color/ice_white"
                    android:textSize="11sp"
                    android:textStyle="bold" />
            </FrameLayout>

            <ImageView
                android:id="@+id/dockMenuBtn"
                android:layout_width="0dp"
                android:layout_height="44dp"
                android:layout_weight="1"
                android:clickable="true"
                android:contentDescription="Menu"
                android:focusable="true"
                android:padding="10dp"
                android:src="@drawable/ic_menu" />
        </LinearLayout>

        <FrameLayout
            android:id="@+id/dockCenterKBtn"
            android:layout_width="64dp"
            android:layout_height="64dp"
            android:layout_gravity="center_horizontal|top"
            android:background="@drawable/bg_center_k_orb"
            android:clickable="true"
            android:contentDescription="Home and Burn"
            android:focusable="true">

            <ImageView
                android:layout_width="34dp"
                android:layout_height="34dp"
                android:layout_gravity="center"
                android:contentDescription="KINETIC Home"
                android:src="@drawable/ic_kinetic_logo" />
        </FrameLayout>
    </FrameLayout>

    <!-- Fullscreen Video Overlay (Landscape / Vertical Video) -->
    <FrameLayout
        android:id="@+id/fullscreenContainer"
        android:layout_width="match_parent"
        android:layout_height="match_parent"
        android:background="#000000"
        android:clickable="true"
        android:focusable="true"
        android:visibility="gone" />
</FrameLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_tab_switcher.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/bg_aurora_waves"
    android:orientation="vertical">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="60dp"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="20dp"
        android:paddingEnd="20dp">

        <TextView
            android:id="@+id/tabSheetHeader"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_weight="1"
            android:fontFamily="sans-serif-black"
            android:text="Tabs (1)"
            android:textColor="@color/ice_white"
            android:textSize="20sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tabGroupBadge"
            android:layout_width="wrap_content"
            android:layout_height="32dp"
            android:background="@drawable/bg_url_pill"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:paddingStart="14dp"
            android:paddingEnd="14dp"
            android:text="Group"
            android:textColor="@color/ice_white"
            android:textSize="12sp"
            android:textStyle="bold" />

        <ImageView
            android:id="@+id/tabSwitcherCloseBtn"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:layout_marginStart="8dp"
            android:clickable="true"
            android:contentDescription="Close switcher"
            android:focusable="true"
            android:padding="7dp"
            android:src="@drawable/ic_close" />
    </LinearLayout>

    <ScrollView
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:clipToPadding="false"
        android:overScrollMode="never"
        android:paddingStart="14dp"
        android:paddingTop="8dp"
        android:paddingEnd="14dp"
        android:paddingBottom="16dp"
        android:scrollbars="none">

        <LinearLayout
            android:id="@+id/tabCarouselContainer"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical" />
    </ScrollView>

    <LinearLayout
        android:id="@+id/newTabPillBtn"
        android:layout_width="wrap_content"
        android:layout_height="44dp"
        android:layout_gravity="center_horizontal"
        android:layout_marginBottom="20dp"
        android:background="@drawable/bg_search_pill"
        android:clickable="true"
        android:focusable="true"
        android:gravity="center"
        android:orientation="horizontal"
        android:paddingStart="22dp"
        android:paddingEnd="24dp">

        <ImageView
            android:layout_width="18dp"
            android:layout_height="18dp"
            android:contentDescription="New Tab"
            android:src="@drawable/ic_add" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginStart="8dp"
            android:fontFamily="sans-serif-medium"
            android:text="@string/new_tab"
            android:textColor="@color/ice_white"
            android:textSize="16sp"
            android:textStyle="bold" />
    </LinearLayout>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="76dp"
        android:background="@drawable/bg_dock_curved"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="12dp"
        android:paddingEnd="12dp">

        <LinearLayout
            android:id="@+id/actionPrivateBtn"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:orientation="vertical">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Private"
                android:src="@drawable/ic_private_mask" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:fontFamily="sans-serif-medium"
                android:text="Private"
                android:textColor="@color/ice_white"
                android:textSize="11sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/actionTurboBtn"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:orientation="vertical">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Turbo"
                android:src="@drawable/ic_bolt" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:text="Turbo"
                android:textColor="@color/electric_azure"
                android:textSize="11sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/actionShieldBtn"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:orientation="vertical">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Shield"
                android:src="@drawable/ic_shield" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:text="Shield"
                android:textColor="@color/ultraviolet_glow"
                android:textSize="11sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/actionCloseAllBtn"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_weight="1"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:orientation="vertical">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Close All"
                android:src="@drawable/ic_trash" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="4dp"
                android:fontFamily="sans-serif-medium"
                android:text="Close All"
                android:textColor="@color/ice_white"
                android:textSize="11sp"
                android:textStyle="bold" />
        </LinearLayout>
    </LinearLayout>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/item_tab_card.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/tabCardRoot"
    android:layout_width="match_parent"
    android:layout_height="228dp"
    android:background="@drawable/bg_tab_card_inactive"
    android:clickable="true"
    android:focusable="true"
    android:orientation="vertical"
    android:padding="10dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="28dp"
        android:gravity="center_vertical"
        android:orientation="horizontal">

        <ImageView
            android:id="@+id/tabCardEngineIcon"
            android:layout_width="16dp"
            android:layout_height="16dp"
            android:contentDescription="Engine"
            android:src="@drawable/ic_bolt" />

        <TextView
            android:id="@+id/tabCardEngineLabel"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="5dp"
            android:layout_weight="1"
            android:ellipsize="end"
            android:fontFamily="sans-serif-medium"
            android:maxLines="1"
            android:text="TURBO"
            android:textColor="@color/muted_lavender"
            android:textSize="10sp"
            android:textStyle="bold" />

        <ImageView
            android:id="@+id/tabCardCloseBtn"
            android:layout_width="28dp"
            android:layout_height="28dp"
            android:clickable="true"
            android:contentDescription="Close tab"
            android:focusable="true"
            android:padding="5dp"
            android:src="@drawable/ic_close" />
    </LinearLayout>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:gravity="center"
        android:orientation="vertical">

        <ImageView
            android:id="@+id/tabCardCenterIcon"
            android:layout_width="46dp"
            android:layout_height="46dp"
            android:contentDescription="Tab Preview"
            android:src="@drawable/ic_kinetic_logo" />

        <TextView
            android:id="@+id/tabCardCenterWordmark"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="6dp"
            android:ellipsize="end"
            android:fontFamily="sans-serif-black"
            android:letterSpacing="0.16"
            android:maxLines="1"
            android:text="KINETIC"
            android:textColor="@color/ice_white"
            android:textSize="12sp"
            android:textStyle="bold" />
    </LinearLayout>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="@color/canvas_obsidian"
        android:orientation="vertical"
        android:padding="8dp">

        <TextView
            android:id="@+id/tabCardTitle"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:ellipsize="end"
            android:fontFamily="sans-serif-medium"
            android:maxLines="1"
            android:text="Home"
            android:textColor="@color/ice_white"
            android:textSize="13sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/tabCardUrl"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:layout_marginTop="2dp"
            android:ellipsize="end"
            android:fontFamily="sans-serif-medium"
            android:maxLines="1"
            android:text="kinetic://home"
            android:textColor="@color/muted_lavender"
            android:textSize="10sp" />
    </LinearLayout>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_menu_drawer.xml
<?xml version="1.0" encoding="utf-8"?>
<ScrollView xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:background="@drawable/bg_bottom_sheet"
    android:overScrollMode="never">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:orientation="vertical"
        android:paddingStart="20dp"
        android:paddingTop="12dp"
        android:paddingEnd="20dp"
        android:paddingBottom="24dp">

        <View
            android:layout_width="40dp"
            android:layout_height="4dp"
            android:layout_gravity="center_horizontal"
            android:layout_marginBottom="16dp"
            android:background="@color/rim_border" />

        <FrameLayout
            android:id="@+id/menuExpCapsule"
            android:layout_width="match_parent"
            android:layout_height="52dp"
            android:layout_marginBottom="14dp"
            android:background="@drawable/bg_segmented_track"
            android:padding="4dp">

            <View
                android:id="@+id/menuExpSlidingIndicator"
                android:layout_width="100dp"
                android:layout_height="match_parent"
                android:background="@drawable/bg_segmented_thumb" />

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="match_parent"
                android:orientation="horizontal">

                <LinearLayout
                    android:id="@+id/expNormalMenu"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="17dp"
                        android:layout_height="17dp"
                        android:contentDescription="Normal"
                        android:src="@drawable/ic_bolt" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="6dp"
                        android:fontFamily="sans-serif"
                        android:text="Normal"
                        android:textColor="@color/ice_white"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <LinearLayout
                    android:id="@+id/expReelsMenu"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="17dp"
                        android:layout_height="17dp"
                        android:contentDescription="Reels"
                        android:src="@drawable/ic_reels" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="6dp"
                        android:fontFamily="sans-serif"
                        android:text="Reels"
                        android:textColor="@color/ice_white"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <LinearLayout
                    android:id="@+id/expAgentMenu"
                    android:layout_width="0dp"
                    android:layout_height="match_parent"
                    android:layout_weight="1"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="17dp"
                        android:layout_height="17dp"
                        android:contentDescription="Agent"
                        android:src="@drawable/ic_agent" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="6dp"
                        android:fontFamily="sans-serif"
                        android:text="Agent"
                        android:textColor="@color/electric_azure"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>
            </LinearLayout>
        </FrameLayout>

        <LinearLayout
            android:id="@+id/menuBookmarks"
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Bookmarks"
                android:src="@drawable/ic_bookmark" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Bookmarks"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuDownloads"
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Downloads"
                android:src="@drawable/ic_download" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Downloads"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuHistory"
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="History"
                android:src="@drawable/ic_history" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="History"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuExtensions"
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Extensions"
                android:src="@drawable/ic_extension" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Extensions"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="24dp"
                android:background="@drawable/bg_badge_new"
                android:gravity="center"
                android:paddingStart="10dp"
                android:paddingEnd="10dp"
                android:text="New"
                android:textColor="@color/ice_white"
                android:textSize="11sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuSettings"
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Settings"
                android:src="@drawable/ic_settings" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Settings"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <View
            android:layout_width="match_parent"
            android:layout_height="1dp"
            android:layout_marginTop="8dp"
            android:layout_marginBottom="8dp"
            android:background="@color/rim_border" />

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Night Mode"
                android:src="@drawable/ic_night_mode" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Night Mode"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />

            <androidx.appcompat.widget.SwitchCompat
                android:id="@+id/switchNightMode"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content" />
        </LinearLayout>

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Desktop Site"
                android:src="@drawable/ic_desktop" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Desktop Site"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />

            <androidx.appcompat.widget.SwitchCompat
                android:id="@+id/switchDesktopSite"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuReload"
            android:layout_width="match_parent"
            android:layout_height="46dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Reload"
                android:src="@drawable/ic_refresh" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Reload Page"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuReaderMode"
            android:layout_width="match_parent"
            android:layout_height="46dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Reader Mode"
                android:src="@drawable/ic_night_mode" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Reader Mode"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuPip"
            android:layout_width="match_parent"
            android:layout_height="46dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Picture-in-Picture"
                android:src="@drawable/ic_pip" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Picture-in-Picture"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuFindInPage"
            android:layout_width="match_parent"
            android:layout_height="46dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Find in Page"
                android:src="@drawable/ic_find" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Find in Page"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuTranslate"
            android:layout_width="match_parent"
            android:layout_height="46dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Translate"
                android:src="@drawable/ic_translate" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Translate"
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuShare"
            android:layout_width="match_parent"
            android:layout_height="46dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Share"
                android:src="@drawable/ic_share" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Share..."
                android:textColor="@color/ice_white"
                android:textSize="15sp" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuBurnSession"
            android:layout_width="match_parent"
            android:layout_height="48dp"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Burn Session"
                android:src="@drawable/ic_trash" />

            <TextView
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="16dp"
                android:layout_weight="1"
                android:fontFamily="sans-serif-medium"
                android:text="Burn Session"
                android:textColor="@color/neon_magenta"
                android:textSize="15sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/menuAboutCard"
            android:layout_width="match_parent"
            android:layout_height="68dp"
            android:layout_marginTop="12dp"
            android:background="@drawable/bg_card_ultraviolet"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center_vertical"
            android:orientation="horizontal"
            android:paddingStart="14dp"
            android:paddingEnd="14dp">

            <ImageView
                android:layout_width="34dp"
                android:layout_height="34dp"
                android:contentDescription="About KINETIC"
                android:src="@drawable/ic_kinetic_logo" />

            <LinearLayout
                android:layout_width="0dp"
                android:layout_height="wrap_content"
                android:layout_marginStart="12dp"
                android:layout_weight="1"
                android:orientation="vertical">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:fontFamily="sans-serif-medium"
                    android:text="About KINETIC"
                    android:textColor="@color/ice_white"
                    android:textSize="14sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:fontFamily="sans-serif-medium"
                    android:text="Version 2.4.0  •  Build 14"
                    android:textColor="@color/muted_lavender"
                    android:textSize="12sp" />
            </LinearLayout>

            <ImageView
                android:layout_width="18dp"
                android:layout_height="18dp"
                android:contentDescription="About"
                android:src="@drawable/ic_arrow_forward" />
        </LinearLayout>
    </LinearLayout>
</ScrollView>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_settings.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/canvas_obsidian"
    android:orientation="vertical">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="56dp"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="12dp"
        android:paddingEnd="16dp">

        <ImageView
            android:id="@+id/settingsBackBtn"
            android:layout_width="40dp"
            android:layout_height="40dp"
            android:clickable="true"
            android:contentDescription="Back"
            android:focusable="true"
            android:padding="8dp"
            android:src="@drawable/ic_arrow_back" />

        <TextView
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="8dp"
            android:layout_weight="1"
            android:fontFamily="sans-serif-black"
            android:text="Settings"
            android:textColor="@color/ice_white"
            android:textSize="20sp"
            android:textStyle="bold" />
    </LinearLayout>

    <ScrollView
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:overScrollMode="never">

        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:paddingStart="16dp"
            android:paddingTop="8dp"
            android:paddingEnd="16dp"
            android:paddingBottom="32dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="88dp"
                android:background="@drawable/bg_tab_card_active"
                android:gravity="center_vertical"
                android:orientation="horizontal"
                android:paddingStart="18dp"
                android:paddingEnd="18dp">

                <ImageView
                    android:layout_width="46dp"
                    android:layout_height="46dp"
                    android:contentDescription="KINETIC"
                    android:src="@drawable/ic_kinetic_logo" />

                <LinearLayout
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="16dp"
                    android:layout_weight="1"
                    android:orientation="vertical">

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:fontFamily="sans-serif-black"
                        android:letterSpacing="0.14"
                        android:text="KINETIC"
                        android:textColor="@color/ice_white"
                        android:textSize="17sp"
                        android:textStyle="bold" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginTop="2dp"
                        android:fontFamily="sans-serif-medium"
                        android:text="Redefine your browsing experience."
                        android:textColor="@color/muted_lavender"
                        android:textSize="12sp" />
                </LinearLayout>
            </LinearLayout>

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="22dp"
                android:layout_marginBottom="10dp"
                android:text="Privacy &amp; Security"
                android:textColor="@color/muted_lavender"
                android:textSize="13sp"
                android:textStyle="bold" />

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="@drawable/bg_card_ultraviolet"
                android:orientation="vertical"
                android:paddingStart="16dp"
                android:paddingEnd="16dp">

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Kinetic Shield"
                        android:src="@drawable/ic_shield" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Kinetic Shield"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <TextView
                        android:id="@+id/settingsShieldCount"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="On  •  0 blocked"
                        android:textColor="@color/ultraviolet_glow"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Block Ads"
                        android:src="@drawable/ic_shield" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Block Ads &amp; Trackers"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <androidx.appcompat.widget.SwitchCompat
                        android:id="@+id/switchAdBlock"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="HTTPS First"
                        android:src="@drawable/ic_lock" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="HTTPS-First"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <androidx.appcompat.widget.SwitchCompat
                        android:id="@+id/switchHttpsFirst"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Strict SSL"
                        android:src="@drawable/ic_lock" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Strict SSL"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <androidx.appcompat.widget.SwitchCompat
                        android:id="@+id/switchStrictSsl"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Fingerprint Protection"
                        android:src="@drawable/ic_private_mask" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Fingerprint Protection"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <androidx.appcompat.widget.SwitchCompat
                        android:id="@+id/switchFingerprint"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content" />
                </LinearLayout>
            </LinearLayout>

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="22dp"
                android:layout_marginBottom="10dp"
                android:text="Appearance"
                android:textColor="@color/muted_lavender"
                android:textSize="13sp"
                android:textStyle="bold" />

            <LinearLayout
                android:id="@+id/settingThemeRow"
                android:layout_width="match_parent"
                android:layout_height="56dp"
                android:background="@drawable/bg_card_ultraviolet"
                android:clickable="true"
                android:focusable="true"
                android:gravity="center_vertical"
                android:orientation="horizontal"
                android:paddingStart="16dp"
                android:paddingEnd="16dp">

                <ImageView
                    android:layout_width="20dp"
                    android:layout_height="20dp"
                    android:contentDescription="Theme"
                    android:src="@drawable/ic_night_mode" />

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="14dp"
                    android:layout_weight="1"
                    android:fontFamily="sans-serif-medium"
                    android:text="Theme"
                    android:textColor="@color/ice_white"
                    android:textSize="14sp" />

                <TextView
                    android:id="@+id/settingThemeValue"
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:fontFamily="sans-serif-medium"
                    android:text="Ultraviolet Obsidian"
                    android:textColor="@color/ultraviolet_glow"
                    android:textSize="13sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="22dp"
                android:layout_marginBottom="10dp"
                android:fontFamily="sans-serif-medium"
                android:text="Browsing &amp; Media"
                android:textColor="@color/muted_lavender"
                android:textSize="13sp"
                android:textStyle="bold" />

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="@drawable/bg_card_ultraviolet"
                android:orientation="vertical"
                android:paddingStart="16dp"
                android:paddingEnd="16dp">

                <LinearLayout
                    android:id="@+id/settingSearchEngineRow"
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Search Engine"
                        android:src="@drawable/ic_find" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Search Engine"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <TextView
                        android:id="@+id/settingSearchEngineValue"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:fontFamily="sans-serif-medium"
                        android:text="Google"
                        android:textColor="@color/ultraviolet_glow"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:id="@+id/settingDefaultEngineRow"
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Default Engine"
                        android:src="@drawable/ic_bolt" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Default Engine"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <TextView
                        android:id="@+id/settingDefaultEngineValue"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:fontFamily="sans-serif-medium"
                        android:text="Turbo Chromium"
                        android:textColor="@color/electric_azure"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="54dp"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Auto PiP"
                        android:src="@drawable/ic_play" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Auto Picture-in-Picture"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />

                    <androidx.appcompat.widget.SwitchCompat
                        android:id="@+id/switchAutoPip"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content" />
                </LinearLayout>
            </LinearLayout>

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginTop="22dp"
                android:layout_marginBottom="10dp"
                android:fontFamily="sans-serif-medium"
                android:text="Clear Browsing Data"
                android:textColor="@color/muted_lavender"
                android:textSize="13sp"
                android:textStyle="bold" />

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:background="@drawable/bg_card_ultraviolet"
                android:orientation="vertical"
                android:paddingStart="16dp"
                android:paddingEnd="16dp">

                <LinearLayout
                    android:id="@+id/settingClearCacheRow"
                    android:layout_width="match_parent"
                    android:layout_height="52dp"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Clear Cache"
                        android:src="@drawable/ic_trash" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Clear HTTP Cache"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:id="@+id/settingClearCookiesRow"
                    android:layout_width="match_parent"
                    android:layout_height="52dp"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Clear Cookies"
                        android:src="@drawable/ic_trash" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Clear Cookies"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />
                </LinearLayout>

                <View android:layout_width="match_parent" android:layout_height="1dp" android:background="@color/rim_border" />

                <LinearLayout
                    android:id="@+id/settingClearHistoryRow"
                    android:layout_width="match_parent"
                    android:layout_height="52dp"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:orientation="horizontal">

                    <ImageView
                        android:layout_width="20dp"
                        android:layout_height="20dp"
                        android:contentDescription="Clear History"
                        android:src="@drawable/ic_history" />

                    <TextView
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:fontFamily="sans-serif-medium"
                        android:text="Clear History"
                        android:textColor="@color/ice_white"
                        android:textSize="14sp" />
                </LinearLayout>
            </LinearLayout>
        </LinearLayout>
    </ScrollView>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_manager_screen.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/canvas_obsidian"
    android:orientation="vertical">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="58dp"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="12dp"
        android:paddingEnd="16dp">

        <ImageView
            android:id="@+id/managerBackBtn"
            android:layout_width="40dp"
            android:layout_height="40dp"
            android:clickable="true"
            android:contentDescription="Back"
            android:focusable="true"
            android:padding="8dp"
            android:src="@drawable/ic_arrow_back" />

        <TextView
            android:id="@+id/managerTitle"
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="8dp"
            android:layout_weight="1"
            android:fontFamily="sans-serif-black"
            android:text="History"
            android:textColor="@color/ice_white"
            android:textSize="20sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/managerActionBtn"
            android:layout_width="wrap_content"
            android:layout_height="32dp"
            android:background="@drawable/bg_shield_pill"
            android:clickable="true"
            android:focusable="true"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:paddingStart="12dp"
            android:paddingEnd="12dp"
            android:text="Clear All"
            android:textColor="@color/ice_white"
            android:textSize="12sp"
            android:textStyle="bold" />
    </LinearLayout>

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="44dp"
        android:layout_marginStart="16dp"
        android:layout_marginTop="4dp"
        android:layout_marginEnd="16dp"
        android:layout_marginBottom="10dp"
        android:background="@drawable/bg_url_pill"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="14dp"
        android:paddingEnd="14dp">

        <ImageView
            android:layout_width="18dp"
            android:layout_height="18dp"
            android:contentDescription="Search"
            android:src="@drawable/ic_find" />

        <EditText
            android:id="@+id/managerSearchInput"
            android:layout_width="0dp"
            android:layout_height="match_parent"
            android:layout_marginStart="10dp"
            android:layout_weight="1"
            android:background="@android:color/transparent"
            android:fontFamily="sans-serif-medium"
            android:hint="Filter items..."
            android:imeOptions="actionSearch"
            android:inputType="text"
            android:singleLine="true"
            android:textColor="@color/ice_white"
            android:textColorHint="@color/muted_lavender"
            android:textSize="14sp" />
    </LinearLayout>

    <TextView
        android:id="@+id/managerEmptyText"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_marginTop="48dp"
        android:fontFamily="sans-serif-medium"
        android:gravity="center"
        android:text="Nothing here yet."
        android:textColor="@color/muted_lavender"
        android:textSize="14sp"
        android:visibility="gone" />

    <ScrollView
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:overScrollMode="never"
        android:paddingStart="16dp"
        android:paddingEnd="16dp"
        android:paddingBottom="24dp">

        <LinearLayout
            android:id="@+id/managerListContainer"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical" />
    </ScrollView>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_private_mode.xml
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/bg_aurora_waves">

    <ImageView
        android:id="@+id/privateCloseBtn"
        android:layout_width="40dp"
        android:layout_height="40dp"
        android:layout_gravity="top|end"
        android:layout_margin="16dp"
        android:clickable="true"
        android:contentDescription="Close"
        android:focusable="true"
        android:padding="8dp"
        android:src="@drawable/ic_close" />

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:gravity="center_horizontal"
        android:orientation="vertical"
        android:paddingStart="32dp"
        android:paddingEnd="32dp">

        <ImageView
            android:layout_width="156dp"
            android:layout_height="124dp"
            android:contentDescription="@string/private_mode"
            android:src="@drawable/ic_private_hat" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="24dp"
            android:fontFamily="sans-serif-black"
            android:text="@string/private_mode"
            android:textColor="@color/ice_white"
            android:textSize="28sp"
            android:textStyle="bold" />

        <TextView
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginTop="10dp"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:text="@string/private_subtitle"
            android:textColor="@color/muted_lavender"
            android:textSize="14sp" />

        <LinearLayout
            android:id="@+id/enterPrivateModeBtn"
            android:layout_width="match_parent"
            android:layout_height="54dp"
            android:layout_marginTop="36dp"
            android:background="@drawable/bg_private_cta"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="22dp"
                android:layout_height="22dp"
                android:contentDescription="Private Mode"
                android:src="@drawable/ic_private_mask" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="10dp"
                android:fontFamily="sans-serif-medium"
                android:text="@string/enter_private_mode"
                android:textColor="@color/ice_white"
                android:textSize="16sp"
                android:textStyle="bold" />
        </LinearLayout>
    </LinearLayout>
</FrameLayout>
EOF

# =============================================================================
# 8. Bundled GeckoView Shield WebExtension (Main-World YT Injection + PiP Bridge)
# =============================================================================

cat << 'EOF' > app/src/main/res/layout/dialog_reel_mode.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/canvas_obsidian"
    android:orientation="vertical">

    <!-- KINETIC Reel Mode Native Top Bar -->
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="56dp"
        android:background="@color/elevated_card"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="16dp"
        android:paddingEnd="8dp">

        <ImageView
            android:layout_width="20dp"
            android:layout_height="20dp"
            android:contentDescription="Reels Mode"
            android:src="@drawable/ic_reels" />

        <TextView
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="10dp"
            android:layout_weight="1"
            android:fontFamily="sans-serif-black"
            android:text="REEL MODE"
            android:textColor="@color/ice_white"
            android:textSize="15sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/reelZenBtn"
            android:layout_width="wrap_content"
            android:layout_height="36dp"
            android:layout_marginEnd="6dp"
            android:background="@drawable/bg_exp_pill_inactive"
            android:clickable="true"
            android:focusable="true"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:paddingStart="10dp"
            android:paddingEnd="10dp"
            android:text="Zen"
            android:textColor="@color/ice_white"
            android:textSize="11sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/reelSpeedBtn"
            android:layout_width="wrap_content"
            android:layout_height="36dp"
            android:layout_marginEnd="6dp"
            android:background="@drawable/bg_exp_pill_active"
            android:clickable="true"
            android:focusable="true"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:paddingStart="10dp"
            android:paddingEnd="10dp"
            android:text="1.0x"
            android:textColor="@color/ice_white"
            android:textSize="11sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/reelMuteBtn"
            android:layout_width="wrap_content"
            android:layout_height="36dp"
            android:layout_marginEnd="4dp"
            android:background="@drawable/bg_exp_pill_inactive"
            android:clickable="true"
            android:focusable="true"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:paddingStart="10dp"
            android:paddingEnd="10dp"
            android:text="Sound"
            android:textColor="@color/electric_azure"
            android:textSize="11sp"
            android:textStyle="bold" />

        <ImageView
            android:id="@+id/reelShareBtn"
            android:layout_width="48dp"
            android:layout_height="48dp"
            android:clickable="true"
            android:contentDescription="Clean Share Reel"
            android:focusable="true"
            android:padding="13dp"
            android:src="@drawable/ic_share" />

        <ImageView
            android:id="@+id/reelExitBtn"
            android:layout_width="48dp"
            android:layout_height="48dp"
            android:clickable="true"
            android:contentDescription="Exit Reels"
            android:focusable="true"
            android:padding="13dp"
            android:src="@drawable/ic_close" />
    </LinearLayout>

    <View
        android:layout_width="match_parent"
        android:layout_height="1dp"
        android:background="@color/rim_border" />

    <ProgressBar
        android:id="@+id/reelProgressBar"
        style="?android:attr/progressBarStyleHorizontal"
        android:layout_width="match_parent"
        android:layout_height="2dp"
        android:max="100"
        android:progressBackgroundTint="#00000000"
        android:progressTint="@color/ultraviolet_glow"
        android:visibility="gone" />

    <!-- Dedicated Reel Mode WebView Host -->
    <FrameLayout
        android:id="@+id/reelWebContainer"
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:background="@color/canvas_obsidian" />

    <View
        android:layout_width="match_parent"
        android:layout_height="1dp"
        android:background="@color/rim_border" />

    <!-- Strictly 2 Bottom Tabs: Reels & Inbox -->
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="58dp"
        android:background="@color/elevated_card"
        android:gravity="center"
        android:orientation="horizontal"
        android:paddingStart="16dp"
        android:paddingEnd="16dp">

        <LinearLayout
            android:id="@+id/reelTabReels"
            android:layout_width="0dp"
            android:layout_height="48dp"
            android:layout_weight="1"
            android:background="@drawable/bg_exp_pill_active"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="20dp"
                android:layout_height="20dp"
                android:contentDescription="Reels"
                android:src="@drawable/ic_reels" />

            <TextView
                android:id="@+id/reelTabReelsLabel"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="8dp"
                android:fontFamily="sans-serif-medium"
                android:text="Reels"
                android:textColor="@color/ice_white"
                android:textSize="14sp"
                android:textStyle="bold" />
        </LinearLayout>

        <LinearLayout
            android:id="@+id/reelTabInbox"
            android:layout_width="0dp"
            android:layout_height="48dp"
            android:layout_marginStart="12dp"
            android:layout_weight="1"
            android:background="@drawable/bg_exp_pill_inactive"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:orientation="horizontal">

            <ImageView
                android:layout_width="20dp"
                android:layout_height="20dp"
                android:contentDescription="Inbox"
                android:src="@drawable/ic_inbox" />

            <TextView
                android:id="@+id/reelTabInboxLabel"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginStart="8dp"
                android:fontFamily="sans-serif-medium"
                android:text="Inbox"
                android:textColor="@color/muted_lavender"
                android:textSize="14sp"
                android:textStyle="bold" />
        </LinearLayout>
    </LinearLayout>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_agent_mode.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/canvas_obsidian"
    android:orientation="vertical">

    <!-- Electric Azure Tactical HUD Header -->
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:background="@color/elevated_card"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="16dp"
        android:paddingTop="8dp"
        android:paddingEnd="8dp"
        android:paddingBottom="8dp">

        <ImageView
            android:layout_width="22dp"
            android:layout_height="22dp"
            android:contentDescription="Agent Mode"
            android:src="@drawable/ic_agent" />

        <LinearLayout
            android:layout_width="0dp"
            android:layout_height="wrap_content"
            android:layout_marginStart="12dp"
            android:layout_weight="1"
            android:orientation="vertical">

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:fontFamily="sans-serif-black"
                android:letterSpacing="0.08"
                android:text="AGENT ACTIVE  •  ZERO-TRACE"
                android:textColor="@color/electric_azure"
                android:textSize="12sp"
                android:textStyle="bold" />

            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:ellipsize="end"
                android:fontFamily="sans-serif-medium"
                android:maxLines="1"
                android:text="Isolated Gecko session  •  Local traces wiped on exit"
                android:textColor="@color/muted_lavender"
                android:textSize="10sp" />
        </LinearLayout>

        <TextView
            android:id="@+id/agentCopilotBtn"
            android:layout_width="wrap_content"
            android:layout_height="48dp"
            android:layout_marginEnd="4dp"
            android:background="@drawable/bg_agent_pill_active"
            android:clickable="true"
            android:focusable="true"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:paddingStart="14dp"
            android:paddingEnd="14dp"
            android:text="Co-Pilot"
            android:textColor="@color/electric_azure"
            android:textSize="12sp"
            android:textStyle="bold" />

        <ImageView
            android:id="@+id/agentExitBtn"
            android:layout_width="48dp"
            android:layout_height="48dp"
            android:clickable="true"
            android:contentDescription="Destroy Agent Session"
            android:focusable="true"
            android:padding="13dp"
            android:src="@drawable/ic_close" />
    </LinearLayout>

    <!-- Tactical Search / URL Bar (Defaults to Brave Search) -->
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="60dp"
        android:background="@color/canvas_obsidian"
        android:gravity="center_vertical"
        android:orientation="horizontal"
        android:paddingStart="16dp"
        android:paddingEnd="16dp">

        <EditText
            android:id="@+id/agentUrlInput"
            android:layout_width="0dp"
            android:layout_height="48dp"
            android:layout_weight="1"
            android:background="@drawable/bg_search_pill"
            android:fontFamily="sans-serif-medium"
            android:hint="Search Brave or enter target URL"
            android:imeOptions="actionGo"
            android:inputType="textUri"
            android:maxLines="1"
            android:paddingStart="16dp"
            android:paddingEnd="16dp"
            android:textColor="@color/ice_white"
            android:textColorHint="@color/muted_lavender"
            android:textSize="14sp" />

        <TextView
            android:id="@+id/agentGoBtn"
            android:layout_width="wrap_content"
            android:layout_height="48dp"
            android:layout_marginStart="8dp"
            android:background="@drawable/bg_agent_pill_active"
            android:clickable="true"
            android:focusable="true"
            android:fontFamily="sans-serif-medium"
            android:gravity="center"
            android:paddingStart="18dp"
            android:paddingEnd="18dp"
            android:text="Go"
            android:textColor="@color/electric_azure"
            android:textSize="13sp"
            android:textStyle="bold" />
    </LinearLayout>

    <ProgressBar
        android:id="@+id/agentProgressBar"
        style="?android:attr/progressBarStyleHorizontal"
        android:layout_width="match_parent"
        android:layout_height="2dp"
        android:max="100"
        android:progressBackgroundTint="#00000000"
        android:progressTint="@color/electric_azure"
        android:visibility="gone" />

    <!-- Main Viewport: Native Agent Command Hub + Isolated GeckoView -->
    <FrameLayout
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:background="@color/canvas_obsidian">

        <FrameLayout
            android:id="@+id/agentGeckoContainer"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:background="@color/canvas_obsidian"
            android:visibility="gone" />

        <ScrollView
            android:id="@+id/agentHomeHub"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:fillViewport="true"
            android:overScrollMode="never">

            <LinearLayout
                android:id="@+id/agentHomeHubContent"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_horizontal"
                android:orientation="vertical"
                android:paddingStart="20dp"
                android:paddingTop="28dp"
                android:paddingEnd="20dp"
                android:paddingBottom="28dp">

                <ImageView
                    android:layout_width="44dp"
                    android:layout_height="44dp"
                    android:contentDescription="Agent Command Hub Crest"
                    android:src="@drawable/ic_agent" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="14dp"
                    android:fontFamily="sans-serif-black"
                    android:letterSpacing="0.14"
                    android:text="AGENT COMMAND HUB"
                    android:textColor="@color/ice_white"
                    android:textSize="20sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="8dp"
                    android:background="@drawable/bg_agent_pill_active"
                    android:fontFamily="sans-serif-medium"
                    android:paddingStart="12dp"
                    android:paddingTop="5dp"
                    android:paddingEnd="12dp"
                    android:paddingBottom="5dp"
                    android:text="ZERO-TRACE  •  BRAVE SEARCH DEFAULT"
                    android:textColor="@color/electric_azure"
                    android:textSize="10sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="12dp"
                    android:fontFamily="sans-serif"
                    android:gravity="center"
                    android:lineSpacingExtra="3dp"
                    android:text="Search privately with zero browser promo popups, or launch a 1-tap intelligence mission below."
                    android:textColor="@color/muted_lavender"
                    android:textSize="13sp" />

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="24dp"
                    android:layout_marginBottom="10dp"
                    android:fontFamily="sans-serif-medium"
                    android:letterSpacing="0.08"
                    android:text="QUICK INTEL MISSIONS"
                    android:textColor="@color/muted_lavender"
                    android:textSize="11sp"
                    android:textStyle="bold" />

                <!-- Mission 1: Brave Search -->
                <LinearLayout
                    android:id="@+id/agentMissionBrave"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginBottom="12dp"
                    android:background="@drawable/bg_card_ultraviolet"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:minHeight="60dp"
                    android:orientation="horizontal"
                    android:paddingStart="16dp"
                    android:paddingTop="14dp"
                    android:paddingEnd="16dp"
                    android:paddingBottom="14dp">

                    <ImageView
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="Brave Search"
                        android:src="@drawable/ic_find" />

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:fontFamily="sans-serif-medium"
                            android:text="Brave Search"
                            android:textColor="@color/ice_white"
                            android:textSize="15sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="2dp"
                            android:fontFamily="sans-serif"
                            android:text="Independent private search with zero browser ads"
                            android:textColor="@color/muted_lavender"
                            android:textSize="12sp" />
                    </LinearLayout>
                </LinearLayout>

                <!-- Mission 2: Summarize Active Tab -->
                <LinearLayout
                    android:id="@+id/agentMissionSummarize"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginBottom="12dp"
                    android:background="@drawable/bg_card_ultraviolet"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:minHeight="60dp"
                    android:orientation="horizontal"
                    android:paddingStart="16dp"
                    android:paddingTop="14dp"
                    android:paddingEnd="16dp"
                    android:paddingBottom="14dp">

                    <ImageView
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="Summarize Active Tab"
                        android:src="@drawable/ic_speaker" />

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:fontFamily="sans-serif-medium"
                            android:text="Summarize Active Tab"
                            android:textColor="@color/ice_white"
                            android:textSize="15sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="2dp"
                            android:fontFamily="sans-serif"
                            android:text="Inspect current page in Co-Pilot for AI summary or audio"
                            android:textColor="@color/muted_lavender"
                            android:textSize="12sp" />
                    </LinearLayout>
                </LinearLayout>

                <!-- Mission 3: Extract Clean Links -->
                <LinearLayout
                    android:id="@+id/agentMissionCleanLinks"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginBottom="12dp"
                    android:background="@drawable/bg_card_ultraviolet"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:minHeight="60dp"
                    android:orientation="horizontal"
                    android:paddingStart="16dp"
                    android:paddingTop="14dp"
                    android:paddingEnd="16dp"
                    android:paddingBottom="14dp">

                    <ImageView
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="Extract Clean Links"
                        android:src="@drawable/ic_link" />

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:fontFamily="sans-serif-medium"
                            android:text="Extract Clean Links"
                            android:textColor="@color/ice_white"
                            android:textSize="15sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="2dp"
                            android:fontFamily="sans-serif"
                            android:text="Scan active tab links and strip all tracking parameters"
                            android:textColor="@color/muted_lavender"
                            android:textSize="12sp" />
                    </LinearLayout>
                </LinearLayout>

                <!-- Mission 4: Startpage Research -->
                <LinearLayout
                    android:id="@+id/agentMissionStartpage"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_card_ultraviolet"
                    android:clickable="true"
                    android:focusable="true"
                    android:gravity="center_vertical"
                    android:minHeight="60dp"
                    android:orientation="horizontal"
                    android:paddingStart="16dp"
                    android:paddingTop="14dp"
                    android:paddingEnd="16dp"
                    android:paddingBottom="14dp">

                    <ImageView
                        android:layout_width="22dp"
                        android:layout_height="22dp"
                        android:contentDescription="Research via Startpage"
                        android:src="@drawable/ic_shield" />

                    <LinearLayout
                        android:layout_width="0dp"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="14dp"
                        android:layout_weight="1"
                        android:orientation="vertical">

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:fontFamily="sans-serif-medium"
                            android:text="Research via Startpage"
                            android:textColor="@color/ice_white"
                            android:textSize="15sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="2dp"
                            android:fontFamily="sans-serif"
                            android:text="Private web research routed through isolated Gecko"
                            android:textColor="@color/muted_lavender"
                            android:textSize="12sp" />
                    </LinearLayout>
                </LinearLayout>
            </LinearLayout>
        </ScrollView>
    </FrameLayout>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/res/layout/dialog_agent_copilot_sheet.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:background="@drawable/bg_bottom_sheet"
    android:orientation="vertical">

    <View
        android:layout_width="40dp"
        android:layout_height="4dp"
        android:layout_gravity="center_horizontal"
        android:layout_marginTop="12dp"
        android:layout_marginBottom="4dp"
        android:background="@color/rim_border" />

    <ScrollView
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:overScrollMode="never">

        <LinearLayout
            android:id="@+id/agentCopilotRoot"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:orientation="vertical"
            android:paddingStart="16dp"
            android:paddingTop="12dp"
            android:paddingEnd="16dp"
            android:paddingBottom="24dp">

            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:gravity="center_vertical"
                android:orientation="horizontal">

                <ImageView
                    android:layout_width="22dp"
                    android:layout_height="22dp"
                    android:contentDescription="Agent Co-Pilot"
                    android:src="@drawable/ic_agent" />

                <TextView
                    android:layout_width="0dp"
                    android:layout_height="wrap_content"
                    android:layout_marginStart="10dp"
                    android:layout_weight="1"
                    android:fontFamily="sans-serif-black"
                    android:letterSpacing="0.06"
                    android:text="AGENT CO-PILOT"
                    android:textColor="@color/ice_white"
                    android:textSize="17sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:background="@drawable/bg_agent_pill_active"
                    android:fontFamily="sans-serif-medium"
                    android:paddingStart="10dp"
                    android:paddingTop="4dp"
                    android:paddingEnd="10dp"
                    android:paddingBottom="4dp"
                    android:text="OFFLINE + AI"
                    android:textColor="@color/electric_azure"
                    android:textSize="10sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <!-- Keyless Local Intelligence Card -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="14dp"
                android:background="@drawable/bg_card_ultraviolet"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginBottom="12dp"
                    android:fontFamily="sans-serif-medium"
                    android:letterSpacing="0.06"
                    android:text="KEYLESS LOCAL INTEL (NO API KEY NEEDED)"
                    android:textColor="@color/muted_lavender"
                    android:textSize="11sp"
                    android:textStyle="bold" />

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:orientation="horizontal">

                    <TextView
                        android:id="@+id/agentLocalTldrBtn"
                        android:layout_width="0dp"
                        android:layout_height="48dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_agent_pill_active"
                        android:clickable="true"
                        android:focusable="true"
                        android:fontFamily="sans-serif-medium"
                        android:gravity="center"
                        android:text="Local TL;DR"
                        android:textColor="@color/electric_azure"
                        android:textSize="13sp"
                        android:textStyle="bold" />

                    <LinearLayout
                        android:id="@+id/agentInspectLinksBtn"
                        android:layout_width="0dp"
                        android:layout_height="48dp"
                        android:layout_marginStart="10dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_exp_pill_inactive"
                        android:clickable="true"
                        android:focusable="true"
                        android:gravity="center"
                        android:orientation="horizontal"
                        android:paddingStart="8dp"
                        android:paddingEnd="8dp">

                        <ImageView
                            android:layout_width="16dp"
                            android:layout_height="16dp"
                            android:contentDescription="Clean Link Vault"
                            android:src="@drawable/ic_link" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginStart="6dp"
                            android:fontFamily="sans-serif-medium"
                            android:text="Clean Links"
                            android:textColor="@color/ice_white"
                            android:textSize="13sp"
                            android:textStyle="bold" />
                    </LinearLayout>
                </LinearLayout>

                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="10dp"
                    android:orientation="horizontal">

                    <LinearLayout
                        android:id="@+id/agentReadAloudBtn"
                        android:layout_width="0dp"
                        android:layout_height="48dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_exp_pill_inactive"
                        android:clickable="true"
                        android:focusable="true"
                        android:gravity="center"
                        android:orientation="horizontal"
                        android:paddingStart="10dp"
                        android:paddingEnd="10dp">

                        <ImageView
                            android:layout_width="18dp"
                            android:layout_height="18dp"
                            android:contentDescription="Read Intel Aloud"
                            android:src="@drawable/ic_speaker" />

                        <TextView
                            android:id="@+id/agentReadAloudLabel"
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginStart="8dp"
                            android:fontFamily="sans-serif-medium"
                            android:text="Read Aloud"
                            android:textColor="@color/ice_white"
                            android:textSize="13sp"
                            android:textStyle="bold" />
                    </LinearLayout>

                    <TextView
                        android:id="@+id/agentTtsSpeedBtn"
                        android:layout_width="76dp"
                        android:layout_height="48dp"
                        android:layout_marginStart="10dp"
                        android:background="@drawable/bg_exp_pill_active"
                        android:clickable="true"
                        android:focusable="true"
                        android:fontFamily="sans-serif-medium"
                        android:gravity="center"
                        android:text="1.0x"
                        android:textColor="@color/ice_white"
                        android:textSize="13sp"
                        android:textStyle="bold" />
                </LinearLayout>
            </LinearLayout>

            <!-- Extracted Links Card Container -->
            <LinearLayout
                android:id="@+id/agentLinksContainer"
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card_ultraviolet"
                android:orientation="vertical"
                android:padding="16dp"
                android:visibility="gone" />

            <!-- Optional In-Memory Gemini AI Q&A Card -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card_ultraviolet"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:fontFamily="sans-serif-medium"
                    android:letterSpacing="0.06"
                    android:text="GEMINI 2.5 FLASH Q&amp;A  •  RAM-ONLY KEY"
                    android:textColor="@color/muted_lavender"
                    android:textSize="11sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp"
                    android:fontFamily="sans-serif"
                    android:text="Page text is sent to Google only when running AI Q&amp;A. Key is sent via header and never saved."
                    android:textColor="@color/muted_lavender"
                    android:textSize="11sp" />

                <!-- 1-Tap AI Prompt Chips -->
                <LinearLayout
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="12dp"
                    android:orientation="horizontal">

                    <TextView
                        android:id="@+id/agentChipSummarize"
                        android:layout_width="0dp"
                        android:layout_height="40dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_exp_pill_inactive"
                        android:clickable="true"
                        android:focusable="true"
                        android:fontFamily="sans-serif-medium"
                        android:gravity="center"
                        android:text="Summarize"
                        android:textColor="@color/ice_white"
                        android:textSize="11sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/agentChipKeyClaims"
                        android:layout_width="0dp"
                        android:layout_height="40dp"
                        android:layout_marginStart="8dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_exp_pill_inactive"
                        android:clickable="true"
                        android:focusable="true"
                        android:fontFamily="sans-serif-medium"
                        android:gravity="center"
                        android:text="Key Claims"
                        android:textColor="@color/ice_white"
                        android:textSize="11sp"
                        android:textStyle="bold" />

                    <TextView
                        android:id="@+id/agentChipExplainSimply"
                        android:layout_width="0dp"
                        android:layout_height="40dp"
                        android:layout_marginStart="8dp"
                        android:layout_weight="1"
                        android:background="@drawable/bg_exp_pill_inactive"
                        android:clickable="true"
                        android:focusable="true"
                        android:fontFamily="sans-serif-medium"
                        android:gravity="center"
                        android:text="Explain Simply"
                        android:textColor="@color/ice_white"
                        android:textSize="11sp"
                        android:textStyle="bold" />
                </LinearLayout>

                <EditText
                    android:id="@+id/agentApiKeyInput"
                    android:layout_width="match_parent"
                    android:layout_height="48dp"
                    android:layout_marginTop="12dp"
                    android:background="@drawable/bg_search_pill"
                    android:fontFamily="sans-serif-medium"
                    android:hint="Optional Gemini API key (RAM only)"
                    android:inputType="textPassword"
                    android:maxLines="1"
                    android:paddingStart="16dp"
                    android:paddingEnd="16dp"
                    android:textColor="@color/ice_white"
                    android:textColorHint="@color/muted_lavender"
                    android:textSize="13sp" />

                <EditText
                    android:id="@+id/agentQuestionInput"
                    android:layout_width="match_parent"
                    android:layout_height="48dp"
                    android:layout_marginTop="10dp"
                    android:background="@drawable/bg_search_pill"
                    android:fontFamily="sans-serif-medium"
                    android:hint="Ask a question about this page..."
                    android:imeOptions="actionSend"
                    android:inputType="text"
                    android:maxLines="1"
                    android:paddingStart="16dp"
                    android:paddingEnd="16dp"
                    android:textColor="@color/ice_white"
                    android:textColorHint="@color/muted_lavender"
                    android:textSize="14sp" />

                <TextView
                    android:id="@+id/agentAskBtn"
                    android:layout_width="match_parent"
                    android:layout_height="48dp"
                    android:layout_marginTop="12dp"
                    android:background="@drawable/bg_agent_pill_active"
                    android:clickable="true"
                    android:focusable="true"
                    android:fontFamily="sans-serif-black"
                    android:gravity="center"
                    android:text="Ask Agent"
                    android:textColor="@color/electric_azure"
                    android:textSize="14sp"
                    android:textStyle="bold" />
            </LinearLayout>

            <!-- Intel Output Card -->
            <LinearLayout
                android:layout_width="match_parent"
                android:layout_height="wrap_content"
                android:layout_marginTop="12dp"
                android:background="@drawable/bg_card_ultraviolet"
                android:orientation="vertical"
                android:padding="16dp">

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginBottom="8dp"
                    android:fontFamily="sans-serif-medium"
                    android:letterSpacing="0.06"
                    android:text="INTEL OUTPUT"
                    android:textColor="@color/muted_lavender"
                    android:textSize="11sp"
                    android:textStyle="bold" />

                <TextView
                    android:id="@+id/agentAnswerText"
                    android:layout_width="match_parent"
                    android:layout_height="wrap_content"
                    android:fontFamily="sans-serif"
                    android:lineSpacingExtra="4dp"
                    android:text="Load a page to run offline Local TL;DR, Clean Links, TTS Audio, or Gemini Q&amp;A."
                    android:textColor="@color/ice_white"
                    android:textIsSelectable="true"
                    android:textSize="14sp" />
            </LinearLayout>
        </LinearLayout>
    </ScrollView>
</LinearLayout>
EOF

cat << 'EOF' > app/src/main/assets/shield/manifest.json
{
  "manifest_version": 2,
  "name": "KINETIC Shield",
  "version": "2.4.0",
  "description": "Zero-telemetry tracker blocker, main-world YouTube 0ms ad-skipper, screen-off playback unlocker, and edge-to-edge PiP bridge.",
  "browser_specific_settings": {
    "gecko": {
      "id": "kinetic-shield@kinetic.browser"
    }
  },
  "permissions": [
    "webRequest",
    "webRequestBlocking",
    "tabs",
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
    },
    {
      "matches": ["<all_urls>"],
      "js": ["pip_bridge.js"],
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

  let nativePort = null;
  let trackerShieldEnabled = true;
  let youtubeAdSkipEnabled = true;

  function broadcastYoutubeConfig() {
    try {
      browser.tabs.query({}).then(function (tabs) {
        tabs.forEach(function (t) {
          try {
            browser.tabs.sendMessage(t.id, {
              type: "config",
              youtubeAdSkip: youtubeAdSkipEnabled
            });
          } catch (e) {}
        });
      });
    } catch (e) {}
  }

  try {
    browser.runtime.onMessage.addListener(function (msg) {
      if (msg && msg.type === "get_config") {
        return Promise.resolve({
          adBlock: trackerShieldEnabled,
          youtubeAdSkip: youtubeAdSkipEnabled
        });
      }
    });
  } catch (e) {}

  try {
    nativePort = browser.runtime.connectNative("kinetic_shield");
    nativePort.onMessage.addListener(function (msg) {
      if (!msg) return;
      if (msg.type === "config") {
        if (typeof msg.adBlock === "boolean") {
          trackerShieldEnabled = msg.adBlock;
        }
        if (typeof msg.youtubeAdSkip === "boolean") {
          youtubeAdSkipEnabled = msg.youtubeAdSkip;
          broadcastYoutubeConfig();
        }
      } else if (msg.type === "pip") {
        browser.tabs.query({ active: true }).then(function (tabs) {
          tabs.forEach(function (t) {
            try {
              browser.tabs.sendMessage(t.id, { type: "pip", active: !!msg.active });
            } catch (e) {}
          });
        });
      } else if (msg.type === "reader") {
        browser.tabs.query({ active: true }).then(function (tabs) {
          tabs.forEach(function (t) {
            try {
              browser.tabs.sendMessage(t.id, { type: "reader" });
            } catch (e) {}
          });
        });
      } else if (msg.type === "agent_extract") {
        browser.tabs.query({ active: true }).then(function (tabs) {
          tabs.forEach(function (t) {
            try {
              browser.tabs.sendMessage(t.id, { type: "agent_extract" }).then(function (resp) {
                if (resp && nativePort) {
                  nativePort.postMessage({
                    type: "agent_intel",
                    title: resp.title || "",
                    text: resp.text || "",
                    links: resp.links || []
                  });
                }
              }).catch(function () {});
            } catch (e) {}
          });
        });
      }
    });
  } catch (e) {}

  browser.webRequest.onBeforeRequest.addListener(
    function (details) {
      if (!trackerShieldEnabled) return {};
      try {
        if (nativePort) {
          nativePort.postMessage({ type: "blocked", url: details.url || "" });
        } else {
          browser.runtime.sendNativeMessage("kinetic_shield", {
            type: "blocked",
            url: details.url || ""
          });
        }
      } catch (e) {}
      return { cancel: true };
    },
    { urls: BLOCKED_PATTERNS },
    ["blocking"]
  );
})();
EOF

cat << 'EOF' > app/src/main/assets/shield/pip_bridge.js
(function () {
  "use strict";
  var STYLE_ID = "kinetic-pip-video-style";

  function applyPipStyle(active) {
    try {
      var existing = document.getElementById(STYLE_ID);
      if (active) {
        if (!existing) {
          var s = document.createElement("style");
          s.id = STYLE_ID;
          s.textContent = "video { position: fixed !important; inset: 0 !important; width: 100vw !important; height: 100vh !important; max-width: 100vw !important; max-height: 100vh !important; transform: none !important; z-index: 2147483647 !important; background: #000 !important; object-fit: contain !important; } .mobile-topbar-header, .ytp-chrome-top, .ytp-chrome-bottom, .player-controls-content, .ytp-bezel { opacity: 0 !important; pointer-events: none !important; }";
          (document.head || document.documentElement).appendChild(s);
        }
        var v = window.__kineticPrimaryMedia || document.querySelector("video");
        if (v && v.paused) {
          var p = v.play();
          if (p && p.catch) p.catch(function () {});
        }
      } else {
        if (existing) existing.remove();
        window.dispatchEvent(new Event("resize"));
      }
    } catch (e) {}
  }

  function toggleReaderOverlay() {
    if (window !== window.top) return;
    var id = "kinetic-reader-overlay";
    var existing = document.getElementById(id);
    if (existing) {
      existing.remove();
      return;
    }
    try {
      var title = document.title || location.hostname;
      var root = document.querySelector("article, main, [role='main']") || document.body;
      var nodes = root ? root.querySelectorAll("h1, h2, h3, p, li, blockquote") : [];
      var parts = [];
      for (var i = 0; i < nodes.length; i++) {
        var text = (nodes[i].innerText || "").trim();
        if (text.length >= 28 || nodes[i].tagName === "H1" || nodes[i].tagName === "H2") {
          parts.push({ tag: nodes[i].tagName, text: text });
        }
      }
      var ov = document.createElement("div");
      ov.id = id;
      ov.style.cssText = "position:fixed;inset:0;z-index:2147483647;background:#06050C;color:#F5F3FF;overflow-y:auto;padding:24px 20px 80px;font-family:-apple-system,Roboto,sans-serif;line-height:1.72;";
      var closeBtn = document.createElement("button");
      closeBtn.textContent = "Exit Reader";
      closeBtn.style.cssText = "position:sticky;top:0;float:right;background:#9D4EDD;color:#F5F3FF;border:none;border-radius:18px;padding:8px 16px;font-weight:700;font-size:13px;cursor:pointer;";
      closeBtn.onclick = function () { ov.remove(); };
      ov.appendChild(closeBtn);
      var h = document.createElement("h1");
      h.textContent = title;
      h.style.cssText = "font-size:24px;line-height:1.3;margin:8px 0 18px;color:#F5F3FF;clear:both;";
      ov.appendChild(h);
      if (parts.length === 0) {
        var pEmpty = document.createElement("p");
        pEmpty.textContent = "No readable article text detected on this page.";
        pEmpty.style.cssText = "color:#988EB3;font-size:15px;";
        ov.appendChild(pEmpty);
      } else {
        for (var j = 0; j < parts.length; j++) {
          var el = document.createElement(parts[j].tag === "H2" ? "h2" : "p");
          el.textContent = parts[j].text;
          el.style.cssText = parts[j].tag === "H2"
            ? "font-size:19px;margin:20px 0 10px;color:#D946EF;"
            : "font-size:16px;margin:0 0 14px;color:#F5F3FF;";
          ov.appendChild(el);
        }
      }
      document.documentElement.appendChild(ov);
    } catch (e) {}
  }

  function extractAgentIntel() {
    var title = document.title || location.hostname || "";
    var root = document.querySelector("article, main, [role='main']") || document.body;
    var rawText = root ? (root.innerText || "") : "";
    var cleanText = rawText.replace(/\s+/g, " ").trim().slice(0, 6000);
    var anchors = document.querySelectorAll("a[href]");
    var links = [];
    var seen = {};
    for (var i = 0; i < anchors.length && links.length < 40; i++) {
      var href = anchors[i].href || "";
      if ((href.indexOf("http://") === 0 || href.indexOf("https://") === 0) && !seen[href]) {
        seen[href] = true;
        links.push(href);
      }
    }
    return { title: title, text: cleanText, links: links };
  }

  try {
    browser.runtime.onMessage.addListener(function (msg) {
      if (msg && msg.type === "pip") {
        applyPipStyle(!!msg.active);
      } else if (msg && msg.type === "reader") {
        toggleReaderOverlay();
      } else if (msg && msg.type === "agent_extract" && window === window.top) {
        return Promise.resolve(extractAgentIntel());
      }
    });
  } catch (e) {}
})();
EOF

# Main-World Injection + CSP-Safe Fallback + Event-Driven Ad-Skipper synced with Native Port
cat << 'EOF' > app/src/main/assets/shield/youtube_shield.js
(function () {
  "use strict";
  if (window !== window.top) return;
  if (window.__kineticYtShieldBoot) return;
  window.__kineticYtShieldBoot = true;

  var adSkipEnabled = true;

  function applyDirectVisibilityFallback(targetDoc, targetWin) {
    try {
      var lastTap = 0;
      targetWin.__kineticUserPaused = false;
      var markTap = function () {
        lastTap = Date.now();
        targetWin.__kineticUserPaused = false;
      };
      targetWin.addEventListener("pointerdown", markTap, true);
      targetWin.addEventListener("touchstart", markTap, true);
      targetWin.addEventListener("click", markTap, true);
      var blockEv = function (e) {
        e.stopImmediatePropagation();
      };
      ["visibilitychange", "webkitvisibilitychange", "freeze", "pagehide", "blur"].forEach(function (ev) {
        targetWin.addEventListener(ev, blockEv, true);
        targetDoc.addEventListener(ev, blockEv, true);
      });
      targetDoc.hasFocus = function () { return true; };
      var mediaProto = targetWin.HTMLMediaElement && targetWin.HTMLMediaElement.prototype;
      if (mediaProto && !mediaProto.__kineticOrigPause) {
        var origPause = mediaProto.pause;
        mediaProto.__kineticOrigPause = origPause;
        mediaProto.pause = function () {
          if ((Date.now() - lastTap) > 1200 && !targetWin.__kineticUserPaused) {
            return;
          }
          return origPause.apply(this, arguments);
        };
      }
      targetDoc.addEventListener("pause", function (e) {
        var t = e.target;
        if (t && t.tagName === "VIDEO" && !t.ended) {
          if ((Date.now() - lastTap) > 1200 && !targetWin.__kineticUserPaused) {
            setTimeout(function () {
              try {
                if (t.paused && !t.ended) {
                  var p = t.play();
                  if (p && p.catch) p.catch(function () {});
                }
              } catch (err) {}
            }, 60);
          }
        }
      }, true);
    } catch (e) {}
  }

  function injectMainWorldSpoof() {
    try {
      var s = document.createElement("script");
      s.textContent = "(" + (function () {
        if (window.__kineticYtMainWorld) return;
        window.__kineticYtMainWorld = true;
        var lastTap = 0;
        window.__kineticUserPaused = false;
        function markTap() {
          lastTap = Date.now();
          window.__kineticUserPaused = false;
        }
        window.addEventListener("pointerdown", markTap, true);
        window.addEventListener("touchstart", markTap, true);
        window.addEventListener("click", markTap, true);
        try {
          var blockEv = function (e) {
            e.stopImmediatePropagation();
          };
          ["visibilitychange", "webkitvisibilitychange", "freeze", "pagehide", "blur"].forEach(function (ev) {
            window.addEventListener(ev, blockEv, true);
            document.addEventListener(ev, blockEv, true);
          });
          document.hasFocus = function () { return true; };
          if (typeof HTMLMediaElement !== "undefined" && !HTMLMediaElement.prototype.__kineticOrigPause) {
            var origPause = HTMLMediaElement.prototype.pause;
            HTMLMediaElement.prototype.__kineticOrigPause = origPause;
            HTMLMediaElement.prototype.pause = function () {
              if ((Date.now() - lastTap) > 1200 && !window.__kineticUserPaused) {
                return;
              }
              return origPause.apply(this, arguments);
            };
          }
          document.addEventListener("pause", function (e) {
            var t = e.target;
            if (t && t.tagName === "VIDEO" && !t.ended) {
              if ((Date.now() - lastTap) > 1200 && !window.__kineticUserPaused) {
                setTimeout(function () {
                  try {
                    if (t.paused && !t.ended) {
                      var p = t.play();
                      if (p && p.catch) p.catch(function () {});
                    }
                  } catch (err) {}
                }, 60);
              }
            }
          }, true);
        } catch (err) {}
      }).toString() + ")();";
      var root = document.head || document.documentElement;
      if (root) {
        root.appendChild(s);
        s.remove();
      }
    } catch (e) {}

    // CSP-safe fallback directly on document & wrappedJSObject if exposed by Gecko
    applyDirectVisibilityFallback(document, window);
    try {
      if (window.wrappedJSObject && window.wrappedJSObject.document) {
        applyDirectVisibilityFallback(window.wrappedJSObject.document, window.wrappedJSObject);
      }
    } catch (e) {}
  }

  injectMainWorldSpoof();

  var STYLE_ID = "kinetic-yt-cosmetic-shield";
  function syncCosmeticCss() {
    var existing = document.getElementById(STYLE_ID);
    if (!adSkipEnabled) {
      if (existing) existing.remove();
      return;
    }
    if (existing) return;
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
    var root = document.head || document.documentElement;
    if (root) root.appendChild(style);
  }

  var wasMutedBeforeAd = null;
  var sweepTimer = null;

  function bindVideoListeners() {
    var videos = document.querySelectorAll("video");
    for (var i = 0; i < videos.length; i++) {
      var v = videos[i];
      if (!v.__kineticAdBound) {
        v.__kineticAdBound = true;
        v.addEventListener("loadedmetadata", scheduleSweep, true);
        v.addEventListener("timeupdate", scheduleSweep, true);
      }
    }
  }

  function hasActiveAdOverlay() {
    return !!(
      document.querySelector(".ytp-ad-player-overlay") ||
      document.querySelector(".ytp-ad-preview-container") ||
      document.querySelector(".ytp-ad-skip-button") ||
      document.querySelector(".ytp-ad-skip-button-modern") ||
      document.querySelector(".ytp-skip-ad-button")
    );
  }

  function sweepAds() {
    sweepTimer = null;
    try {
      syncCosmeticCss();
      if (!adSkipEnabled) return;
      bindVideoListeners();

      var adOverlayPresent = hasActiveAdOverlay();
      var video = document.querySelector("video.html5-main-video") || document.querySelector("video");

      if (!adOverlayPresent) {
        if (video && wasMutedBeforeAd !== null) {
          video.muted = wasMutedBeforeAd;
          wasMutedBeforeAd = null;
        }
        return;
      }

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
      if (player && video &&
          (player.classList.contains("ad-showing") || player.classList.contains("ad-interrupting"))) {
        if (wasMutedBeforeAd === null) {
          wasMutedBeforeAd = video.muted;
        }
        video.muted = true;
        if (isFinite(video.duration) && video.duration > 0) {
          video.currentTime = video.duration;
        }
      }
    } catch (e) {}
  }

  function scheduleSweep() {
    if (sweepTimer !== null) return;
    sweepTimer = setTimeout(sweepAds, 250);
  }

  try {
    browser.runtime.onMessage.addListener(function (msg) {
      if (msg && msg.type === "config" && typeof msg.youtubeAdSkip === "boolean") {
        adSkipEnabled = msg.youtubeAdSkip;
        scheduleSweep();
      }
    });
    browser.runtime.sendMessage({ type: "get_config" }).then(function (cfg) {
      if (cfg && typeof cfg.youtubeAdSkip === "boolean") {
        adSkipEnabled = cfg.youtubeAdSkip;
        scheduleSweep();
      }
    }).catch(function () {});
  } catch (e) {}

  function startObserver() {
    try {
      var target = document.documentElement;
      if (!target || typeof MutationObserver === "undefined") return;
      var observer = new MutationObserver(scheduleSweep);
      observer.observe(target, {
        childList: true,
        subtree: true,
        attributes: true,
        attributeFilter: ["class"]
      });
    } catch (e) {}
  }

  window.addEventListener("DOMContentLoaded", function () {
    injectMainWorldSpoof();
    startObserver();
    scheduleSweep();
  });
  startObserver();
  scheduleSweep();
})();
EOF

# =============================================================================
# 9. Kotlin Source Files
# =============================================================================

# KineticApplication.kt — File-backed crash handler
cat << 'EOF' > app/src/main/java/com/kinetic/browser/KineticApplication.kt
package com.kinetic.browser

import android.app.Application
import android.content.Context
import java.io.File
import java.io.PrintWriter
import java.io.StringWriter
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class KineticApplication : Application() {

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

# KineticStore.kt — Persisted Settings, Bookmarks, History, Downloads & Speed-Dial Shortcuts (with Remove)
cat << 'EOF' > app/src/main/java/com/kinetic/browser/KineticStore.kt
package com.kinetic.browser

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

data class SavedEntry(
    val title: String,
    val url: String,
    val timestamp: Long = System.currentTimeMillis(),
    val downloadId: Long = -1L
)

class KineticStore(context: Context) {

    private val prefs = context.applicationContext.getSharedPreferences("kinetic_v2_prefs", Context.MODE_PRIVATE)

    var blockAdsAndTrackers: Boolean
        get() = prefs.getBoolean("pref_adblock", true)
        set(value) = prefs.edit().putBoolean("pref_adblock", value).apply()

    var youtubeAdSkipEnabled: Boolean
        get() = prefs.getBoolean("pref_yt_skip", true)
        set(value) = prefs.edit().putBoolean("pref_yt_skip", value).apply()

    var httpsFirst: Boolean
        get() = prefs.getBoolean("pref_https_first", true)
        set(value) = prefs.edit().putBoolean("pref_https_first", value).apply()

    var strictSsl: Boolean
        get() = prefs.getBoolean("pref_strict_ssl", true)
        set(value) = prefs.edit().putBoolean("pref_strict_ssl", value).apply()

    var fingerprintProtection: Boolean
        get() = prefs.getBoolean("pref_fingerprint", true)
        set(value) = prefs.edit().putBoolean("pref_fingerprint", value).apply()

    var nightMode: Boolean
        get() = prefs.getBoolean("pref_night_mode", true)
        set(value) = prefs.edit().putBoolean("pref_night_mode", value).apply()

    var searchEngine: String
        get() = prefs.getString("pref_search_engine", "google") ?: "google"
        set(value) = prefs.edit().putString("pref_search_engine", value).apply()

    var defaultEngine: String
        get() = prefs.getString("pref_default_engine", "turbo") ?: "turbo"
        set(value) = prefs.edit().putString("pref_default_engine", value).apply()

    var autoPipEnabled: Boolean
        get() = prefs.getBoolean("pref_auto_pip", true)
        set(value) = prefs.edit().putBoolean("pref_auto_pip", value).apply()

    var themeId: String
        get() = prefs.getString("pref_theme_id", "ultraviolet") ?: "ultraviolet"
        set(value) = prefs.edit().putString("pref_theme_id", value).apply()

    fun getBookmarks(): List<SavedEntry> = readList("data_bookmarks")

    fun addBookmark(title: String, url: String) {
        val current = getBookmarks().filterNot { it.url == url }.toMutableList()
        current.add(0, SavedEntry(title.ifBlank { url }, url))
        writeList("data_bookmarks", current.take(100))
    }

    fun removeBookmark(url: String) {
        writeList("data_bookmarks", getBookmarks().filterNot { it.url == url })
    }

    fun getHistory(): List<SavedEntry> = readList("data_history")

    fun addHistory(title: String, url: String) {
        if (url == UrlSanitizer.HOME_URL || url == "about:blank") return
        val current = getHistory().filterNot { it.url == url }.toMutableList()
        current.add(0, SavedEntry(title.ifBlank { url }, url))
        writeList("data_history", current.take(150))
    }

    fun removeHistory(url: String) {
        writeList("data_history", getHistory().filterNot { it.url == url })
    }

    fun clearHistory() {
        prefs.edit().remove("data_history").apply()
    }

    fun clearBookmarks() {
        prefs.edit().remove("data_bookmarks").apply()
    }

    fun getDownloads(): List<SavedEntry> = readList("data_downloads")

    fun addDownload(fileName: String, url: String, downloadId: Long = -1L) {
        val current = getDownloads().toMutableList()
        current.add(0, SavedEntry(fileName, url, System.currentTimeMillis(), downloadId))
        writeList("data_downloads", current.take(60))
    }

    fun removeDownload(url: String, timestamp: Long) {
        writeList("data_downloads", getDownloads().filterNot { it.url == url && it.timestamp == timestamp })
    }

    fun clearDownloads() {
        prefs.edit().remove("data_downloads").apply()
    }

    fun getCustomShortcuts(): List<SavedEntry> = readList("data_shortcuts")

    fun addCustomShortcut(title: String, url: String) {
        val current = getCustomShortcuts().filterNot { it.url == url }.toMutableList()
        current.add(SavedEntry(title.ifBlank { UrlSanitizer.extractHost(url) }, url))
        writeList("data_shortcuts", current.takeLast(12))
    }

    fun removeCustomShortcut(url: String) {
        writeList("data_shortcuts", getCustomShortcuts().filterNot { it.url == url })
    }

    private fun readList(key: String): List<SavedEntry> {
        val raw = prefs.getString(key, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).mapNotNull { i ->
                val obj = arr.optJSONObject(i) ?: return@mapNotNull null
                SavedEntry(
                    title = obj.optString("title"),
                    url = obj.optString("url"),
                    timestamp = obj.optLong("ts", 0L),
                    downloadId = obj.optLong("dlId", -1L)
                )
            }
        } catch (_: Exception) {
            emptyList()
        }
    }

    private fun writeList(key: String, list: List<SavedEntry>) {
        val arr = JSONArray()
        for (item in list) {
            arr.put(
                JSONObject().apply {
                    put("title", item.title)
                    put("url", item.url)
                    put("ts", item.timestamp)
                    if (item.downloadId > 0L) put("dlId", item.downloadId)
                }
            )
        }
        prefs.edit().putString(key, arr.toString()).apply()
    }
}
EOF

# KineticThemeManager.kt — Live 3-Theme Palette Engine (Ultraviolet Obsidian, AMOLED Stealth, Electric Volt)
cat << 'EOF' > app/src/main/java/com/kinetic/browser/KineticThemeManager.kt
package com.kinetic.browser

import android.content.Context
import android.graphics.Color
import android.graphics.drawable.GradientDrawable

data class KineticTheme(
    val id: String,
    val label: String,
    val canvasColor: Int,
    val elevatedColor: Int,
    val cardColor: Int,
    val accentColor: Int,
    val secondaryColor: Int,
    val rimColor: Int
)

object KineticThemeManager {

    val themes: List<KineticTheme> = listOf(
        KineticTheme(
            id = "ultraviolet",
            label = "Ultraviolet Obsidian",
            canvasColor = Color.parseColor("#06050C"),
            elevatedColor = Color.parseColor("#110D1D"),
            cardColor = Color.parseColor("#141022"),
            accentColor = Color.parseColor("#9D4EDD"),
            secondaryColor = Color.parseColor("#00D2FF"),
            rimColor = Color.parseColor("#2E1F47")
        ),
        KineticTheme(
            id = "amoled",
            label = "AMOLED Stealth",
            canvasColor = Color.parseColor("#000000"),
            elevatedColor = Color.parseColor("#0D0D10"),
            cardColor = Color.parseColor("#121216"),
            accentColor = Color.parseColor("#E2E8F0"),
            secondaryColor = Color.parseColor("#38BDF8"),
            rimColor = Color.parseColor("#26262E")
        ),
        KineticTheme(
            id = "volt",
            label = "Electric Volt",
            canvasColor = Color.parseColor("#070A09"),
            elevatedColor = Color.parseColor("#101715"),
            cardColor = Color.parseColor("#131D1A"),
            accentColor = Color.parseColor("#C6FF00"),
            secondaryColor = Color.parseColor("#00E5FF"),
            rimColor = Color.parseColor("#22362E")
        )
    )

    fun resolve(themeId: String): KineticTheme =
        themes.firstOrNull { it.id == themeId } ?: themes.first()

    fun makeRoundedDrawable(
        context: Context,
        fillColor: Int,
        strokeColor: Int,
        radiusDp: Float,
        strokeDp: Float = 1f
    ): GradientDrawable {
        val dp = context.resources.displayMetrics.density
        return GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = radiusDp * dp
            setColor(fillColor)
            setStroke((strokeDp * dp).toInt().coerceAtLeast(1), strokeColor)
        }
    }

    fun makeTopRoundedDrawable(
        context: Context,
        fillColor: Int,
        strokeColor: Int,
        topRadiusDp: Float = 26f,
        strokeDp: Float = 1f
    ): GradientDrawable {
        val dp = context.resources.displayMetrics.density
        val r = topRadiusDp * dp
        return GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadii = floatArrayOf(r, r, r, r, 0f, 0f, 0f, 0f)
            setColor(fillColor)
            setStroke((strokeDp * dp).toInt().coerceAtLeast(1), strokeColor)
        }
    }

    fun makeCircleDrawable(
        context: Context,
        fillColor: Int,
        strokeColor: Int,
        strokeDp: Float = 1.4f
    ): GradientDrawable {
        val dp = context.resources.displayMetrics.density
        return GradientDrawable().apply {
            shape = GradientDrawable.OVAL
            setColor(fillColor)
            setStroke((strokeDp * dp).toInt().coerceAtLeast(1), strokeColor)
        }
    }
}
EOF

# UrlSanitizer.kt — Preserves Raw Encoded Query Params + Scoped `si` Stripping + Translate URL Builder
cat << 'EOF' > app/src/main/java/com/kinetic/browser/UrlSanitizer.kt
package com.kinetic.browser

import android.net.Uri
import android.util.Patterns
import java.util.Locale

object UrlSanitizer {

    const val HOME_URL = "kinetic://home"

    private val GLOBAL_TRACKING_PARAMS = setOf(
        "utm_source",
        "utm_medium",
        "utm_campaign",
        "utm_term",
        "utm_content",
        "fbclid",
        "gclid",
        "msclkid",
        "mc_eid",
        "igsh",
        "igshid"
    )

    private val SI_STRIP_HOSTS = setOf(
        "youtube.com",
        "youtu.be",
        "spotify.com"
    )

    private val DOMAIN_REGEX = Regex(
        "^(localhost|[a-zA-Z0-9-]+(\\.[a-zA-Z0-9-]+)+)(:\\d{1,5})?(/.*)?$"
    )

    fun normalizeInput(
        rawInput: String,
        httpsFirst: Boolean = true,
        searchEngine: String = "google"
    ): String {
        val trimmed = rawInput.trim()
        if (trimmed.isEmpty() || trimmed.equals(HOME_URL, ignoreCase = true)) {
            return HOME_URL
        }

        val lower = trimmed.lowercase(Locale.US)
        if (lower.startsWith("http://") || lower.startsWith("https://")) {
            return sanitize(trimmed, httpsFirst)
        }

        if (!trimmed.contains(" ") && DOMAIN_REGEX.matches(trimmed)) {
            return sanitize("https://$trimmed", httpsFirst)
        }

        val encoded = Uri.encode(trimmed)
        return when (searchEngine.lowercase(Locale.US)) {
            "brave" -> "https://search.brave.com/search?q=$encoded"
            "duckduckgo" -> "https://duckduckgo.com/?q=$encoded"
            "startpage" -> "https://www.startpage.com/sp/search?query=$encoded"
            else -> "https://www.google.com/search?q=$encoded"
        }
    }

    fun sanitize(url: String, httpsFirst: Boolean = true): String {
        if (url.isBlank() || url.equals(HOME_URL, ignoreCase = true)) {
            return url
        }
        var workingUrl = url
        if (httpsFirst && workingUrl.startsWith("http://", ignoreCase = true) &&
            !workingUrl.startsWith("http://localhost", ignoreCase = true)
        ) {
            workingUrl = "https://" + workingUrl.substring(7)
        }

        val uri = try {
            Uri.parse(workingUrl)
        } catch (_: Exception) {
            return workingUrl
        }
        val scheme = uri.scheme?.lowercase(Locale.US)
        if (scheme != "http" && scheme != "https") {
            return workingUrl
        }
        val rawQuery = uri.encodedQuery
        if (rawQuery.isNullOrEmpty()) {
            return workingUrl
        }

        val host = uri.host?.lowercase(Locale.US).orEmpty()
        val stripSi = SI_STRIP_HOSTS.any { host == it || host.endsWith(".$it") }

        val pairs = rawQuery.split("&")
        var strippedAny = false
        val kept = ArrayList<String>(pairs.size)

        for (pair in pairs) {
            if (pair.isEmpty()) continue
            val eqIdx = pair.indexOf('=')
            val rawKey = if (eqIdx >= 0) pair.substring(0, eqIdx) else pair
            val decodedKey = try {
                Uri.decode(rawKey).lowercase(Locale.US)
            } catch (_: Exception) {
                rawKey.lowercase(Locale.US)
            }

            val shouldStrip = decodedKey in GLOBAL_TRACKING_PARAMS ||
                (stripSi && decodedKey == "si")

            if (shouldStrip) {
                strippedAny = true
            } else {
                kept.add(pair)
            }
        }

        if (!strippedAny) {
            return workingUrl
        }

        val newQuery = if (kept.isEmpty()) null else kept.joinToString("&")
        return uri.buildUpon().encodedQuery(newQuery).build().toString()
    }

    fun buildTranslateUrl(url: String): String? {
        val uri = try {
            Uri.parse(url)
        } catch (_: Exception) {
            return null
        }
        val scheme = uri.scheme?.lowercase(Locale.US)
        val host = uri.host?.lowercase(Locale.US)
        if ((scheme != "http" && scheme != "https") || host.isNullOrBlank() || host == "localhost") {
            return null
        }
        val bareHost = host.removePrefix("[").removeSuffix("]")
        val isIpHost = Patterns.IP_ADDRESS.matcher(bareHost).matches() ||
            bareHost.contains(':') ||
            Regex("^[0-9.]+$").matches(bareHost)
        if (isIpHost) {
            return null
        }
        val translatedHost = host.replace("-", "--").replace(".", "-") + ".translate.goog"
        val existingQuery = uri.encodedQuery
        val trParams = "_x_tr_sl=auto&_x_tr_tl=en&_x_tr_hl=en"
        val mergedQuery = if (existingQuery.isNullOrEmpty()) trParams else "$existingQuery&$trParams"
        return uri.buildUpon()
            .scheme("https")
            .encodedAuthority(translatedHost)
            .encodedQuery(mergedQuery)
            .build()
            .toString()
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

# AdBlockList.kt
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

# BrowserTab.kt & TabManager.kt (Private Tabs Strictly Routed to Shield Gecko)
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
    var title: String = "Home",
    var blockedCount: Int = 0,
    var engineType: EngineType = EngineType.TURBO_CHROMIUM,
    var isDesktopMode: Boolean = false,
    var isPrivate: Boolean = false,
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
        engineType: EngineType = EngineType.TURBO_CHROMIUM,
        isPrivate: Boolean = false
    ): BrowserTab {
        // Private tabs always use Shield Gecko for true isolated usePrivateMode(true)
        val enforcedEngine = if (isPrivate) EngineType.SHIELD_GECKO else engineType
        val tab = BrowserTab(
            url = url,
            title = if (url == UrlSanitizer.HOME_URL) {
                if (isPrivate) "Private Tab" else "Home"
            } else {
                url
            },
            engineType = enforcedEngine,
            isPrivate = isPrivate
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

    fun setActiveEngine(engine: EngineType): Boolean {
        val tab = activeTab
        if (tab.isPrivate && engine == EngineType.TURBO_CHROMIUM) {
            return false
        }
        tab.engineType = engine
        return true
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

# GeckoEngineHolder.kt — Lazy GeckoRuntime + Shield WebExtension Native Port
cat << 'EOF' > app/src/main/java/com/kinetic/browser/GeckoEngineHolder.kt
package com.kinetic.browser

import android.content.Context
import org.json.JSONObject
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
    private var shieldPort: WebExtension.Port? = null

    @Volatile
    private var cachedAdBlock: Boolean = true

    @Volatile
    private var cachedYoutubeAdSkip: Boolean = true

    @Volatile
    var onExtensionBlocked: ((String?) -> Unit)? = null

    @Volatile
    var onAgentIntelReceived: ((String, String, List<String>) -> Unit)? = null

    val isInitialized: Boolean
        get() = runtime != null

    @Synchronized
    fun getOrCreateRuntime(context: Context, nightMode: Boolean = true): GeckoRuntime {
        runtime?.let {
            setNightMode(nightMode)
            return it
        }

        val contentBlockingSettings = ContentBlocking.Settings.Builder()
            .antiTracking(ContentBlocking.AntiTracking.STRICT)
            .cookieBehavior(ContentBlocking.CookieBehavior.ACCEPT_FIRST_PARTY)
            .strictSocialTrackingProtection(true)
            .enhancedTrackingProtectionLevel(ContentBlocking.EtpLevel.STRICT)
            .build()

        val colorScheme = if (nightMode) {
            GeckoRuntimeSettings.COLOR_SCHEME_DARK
        } else {
            GeckoRuntimeSettings.COLOR_SCHEME_LIGHT
        }

        val settings = GeckoRuntimeSettings.Builder()
            .contentBlocking(contentBlockingSettings)
            .preferredColorScheme(colorScheme)
            .consoleOutput(false)
            .aboutConfigEnabled(false)
            .javaScriptEnabled(true)
            .build()

        val created = GeckoRuntime.create(context.applicationContext, settings)
        runtime = created
        installShieldExtension(created)
        return created
    }

    fun setNightMode(enabled: Boolean) {
        try {
            runtime?.settings?.preferredColorScheme = if (enabled) {
                GeckoRuntimeSettings.COLOR_SCHEME_DARK
            } else {
                GeckoRuntimeSettings.COLOR_SCHEME_LIGHT
            }
        } catch (_: Exception) {
        }
    }

    private fun installShieldExtension(geckoRuntime: GeckoRuntime) {
        if (extensionInstalled) return
        extensionInstalled = true

        val portDelegate = object : WebExtension.PortDelegate {
            override fun onPortMessage(message: Any, port: WebExtension.Port) {
                val json = message as? JSONObject ?: return
                if (json.optString("type") == "agent_intel") {
                    val title = json.optString("title", "")
                    val text = json.optString("text", "")
                    val arr = json.optJSONArray("links")
                    val links = mutableListOf<String>()
                    if (arr != null) {
                        for (i in 0 until arr.length()) {
                            val link = arr.optString(i, "")
                            if (link.isNotBlank()) links.add(link)
                        }
                    }
                    onAgentIntelReceived?.invoke(title, text, links)
                } else {
                    val url = json.optString("url")
                    onExtensionBlocked?.invoke(url)
                }
            }

            override fun onDisconnect(port: WebExtension.Port) {
                if (shieldPort === port) {
                    shieldPort = null
                }
            }
        }

        val messageDelegate = object : WebExtension.MessageDelegate {
            override fun onConnect(port: WebExtension.Port) {
                shieldPort = port
                port.setDelegate(portDelegate)
                syncExtensionConfig(cachedAdBlock, cachedYoutubeAdSkip)
            }

            override fun onMessage(
                nativeApp: String,
                message: Any,
                sender: WebExtension.MessageSender
            ): GeckoResult<Any>? {
                val url = (message as? JSONObject)?.optString("url")
                onExtensionBlocked?.invoke(url)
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
                    extensionInstalled = false
                }
            )
    }

    fun sendPipState(active: Boolean) {
        try {
            shieldPort?.postMessage(
                JSONObject().apply {
                    put("type", "pip")
                    put("active", active)
                }
            )
        } catch (_: Exception) {
        }
    }

    fun syncExtensionConfig(adBlock: Boolean, youtubeAdSkip: Boolean) {
        cachedAdBlock = adBlock
        cachedYoutubeAdSkip = youtubeAdSkip
        try {
            shieldPort?.postMessage(
                JSONObject().apply {
                    put("type", "config")
                    put("adBlock", adBlock)
                    put("youtubeAdSkip", youtubeAdSkip)
                }
            )
        } catch (_: Exception) {
        }
    }

    fun toggleReaderMode() {
        try {
            shieldPort?.postMessage(
                JSONObject().apply {
                    put("type", "reader")
                }
            )
        } catch (_: Exception) {
        }
    }

    fun requestAgentExtract() {
        try {
            shieldPort?.postMessage(
                JSONObject().apply {
                    put("type", "agent_extract")
                }
            )
        } catch (_: Exception) {
        }
    }

    fun clearCacheIfInitialized() {
        runtime?.storageController?.clearData(StorageController.ClearFlags.ALL_CACHES)
    }

    fun clearCookiesIfInitialized() {
        runtime?.storageController?.clearData(StorageController.ClearFlags.COOKIES)
    }

    fun clearStorageIfInitialized() {
        runtime?.storageController?.clearData(StorageController.ClearFlags.ALL)
    }
}
EOF

# MediaPlaybackService.kt — Android 14+ Crash-Free FGS + Explicit Play/Pause + AudioFocus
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
import android.util.Log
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
        activeInstance = this
        createNotificationChannel()
        initMediaSession()
    }

    private fun initMediaSession() {
        mediaSession = MediaSessionCompat(this, "KineticMediaSession").apply {
            setCallback(object : MediaSessionCompat.Callback() {
                override fun onPlay() {
                    onPlayCommand?.invoke()
                }

                override fun onPause() {
                    onPauseCommand?.invoke()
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
        when (intent?.action) {
            ACTION_UPDATE -> {
                val title = intent.getStringExtra(EXTRA_TITLE)?.takeIf { it.isNotBlank() }
                    ?: "KINETIC Media"
                val subtitle = intent.getStringExtra(EXTRA_SUBTITLE)?.takeIf { it.isNotBlank() }
                    ?: "Background Playback"
                val playing = intent.getBooleanExtra(EXTRA_IS_PLAYING, false)
                if (!playing && !isForegroundStarted) {
                    currentTitle = title
                    currentSubtitle = subtitle
                    isPlaying = false
                    updateWakeLock(false)
                    updateSessionState()
                    stopSelf(startId)
                    return START_NOT_STICKY
                }
                applyStateInPlace(title, subtitle, playing)
            }
            ACTION_PLAY_PAUSE -> {
                if (isPlaying) onPauseCommand?.invoke() else onPlayCommand?.invoke()
            }
            ACTION_PREV -> onPrevCommand?.invoke()
            ACTION_NEXT -> onNextCommand?.invoke()
            ACTION_STOP -> stopPlaybackService()
            else -> {
                if (!isForegroundStarted && !isPlaying) {
                    stopSelf(startId)
                }
            }
        }
        return START_NOT_STICKY
    }

    internal fun applyStateInPlace(title: String, subtitle: String, playing: Boolean) {
        currentTitle = title.ifBlank { "KINETIC Media" }
        currentSubtitle = subtitle.ifBlank { "Background Playback" }
        isPlaying = playing
        updateWakeLock(playing)
        updateSessionState()
        if (isForegroundStarted) {
            val nm = getSystemService(NotificationManager::class.java)
            nm?.notify(NOTIFICATION_ID, buildNotification())
        } else if (playing) {
            promoteForeground()
        }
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
            .setSmallIcon(R.drawable.ic_notif_bolt)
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
        } catch (e: Exception) {
            Log.e("KineticMediaService", "startForeground failed", e)
            stopPlaybackService()
        }
    }

    private fun stopPlaybackService() {
        if (activeInstance === this) {
            activeInstance = null
        }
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
        if (activeInstance === this) {
            activeInstance = null
        }
        isForegroundStarted = false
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
        private var activeInstance: MediaPlaybackService? = null

        @Volatile
        var onPlayCommand: (() -> Unit)? = null

        @Volatile
        var onPauseCommand: (() -> Unit)? = null

        @Volatile
        var onNextCommand: (() -> Unit)? = null

        @Volatile
        var onPrevCommand: (() -> Unit)? = null

        fun update(context: Context, title: String, subtitle: String, isPlaying: Boolean) {
            val live = activeInstance
            if (live != null) {
                live.applyStateInPlace(title, subtitle, isPlaying)
                return
            }
            // Never call startService/startForegroundService from background when paused!
            if (!isPlaying) return
            try {
                val intent = Intent(context, MediaPlaybackService::class.java).apply {
                    action = ACTION_UPDATE
                    putExtra(EXTRA_TITLE, title)
                    putExtra(EXTRA_SUBTITLE, subtitle)
                    putExtra(EXTRA_IS_PLAYING, true)
                }
                ContextCompat.startForegroundService(context, intent)
            } catch (_: Exception) {
            }
        }

        fun stop(context: Context) {
            activeInstance?.stopPlaybackService() ?: try {
                context.stopService(Intent(context, MediaPlaybackService::class.java))
            } catch (_: Exception) {
            }
        }
    }
}
EOF

# MainActivity.kt — Complete v2.3.0 Flagship Glass-Obsidian + Sliding Mode Capsule & Telemetry
cat << 'EOF' > app/src/main/java/com/kinetic/browser/MainActivity.kt
package com.kinetic.browser

import android.Manifest
import android.animation.ObjectAnimator
import android.animation.PropertyValuesHolder
import android.animation.ValueAnimator
import android.annotation.SuppressLint
import android.app.Dialog
import android.app.DownloadManager
import android.app.PictureInPictureParams
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.pm.PackageManager
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Typeface
import android.text.Spannable
import android.text.SpannableString
import android.text.style.ForegroundColorSpan
import android.text.style.StyleSpan
import android.hardware.display.DisplayManager
import android.net.Uri
import android.net.http.SslError
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.util.Rational
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.KeyEvent
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.ViewGroup
import android.view.animation.OvershootInterpolator
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.webkit.CookieManager
import android.webkit.JavascriptInterface
import android.webkit.SslErrorHandler
import android.webkit.URLUtil
import android.webkit.WebChromeClient
import android.webkit.WebResourceError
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
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.widget.SwitchCompat
import android.text.Editable
import android.text.TextWatcher
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import androidx.dynamicanimation.animation.DynamicAnimation
import androidx.dynamicanimation.animation.SpringAnimation
import androidx.dynamicanimation.animation.SpringForce
import androidx.interpolator.view.animation.FastOutSlowInInterpolator
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout
import androidx.webkit.WebSettingsCompat
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature
import com.google.android.material.bottomsheet.BottomSheetDialog
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.ContentBlocking
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSessionSettings
import org.mozilla.geckoview.GeckoView
import org.mozilla.geckoview.MediaSession
import org.mozilla.geckoview.WebRequestError
import org.mozilla.geckoview.WebResponse
import java.io.ByteArrayInputStream
import java.net.HttpURLConnection
import java.net.InetAddress
import java.net.URL
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity : AppCompatActivity() {

    private lateinit var store: KineticStore
    private val tabManager = TabManager()

    private val webViews = mutableMapOf<String, WebView>()
    private val geckoViews = mutableMapOf<String, GeckoView>()
    private val geckoSessions = mutableMapOf<String, GeckoSession>()

    private lateinit var topUrlBar: LinearLayout
    private lateinit var lockIcon: ImageView
    private lateinit var urlInput: EditText
    private lateinit var urlShieldBadge: LinearLayout
    private lateinit var urlEngineIcon: ImageView
    private lateinit var urlBlockedCount: TextView
    private lateinit var urlReloadBtn: ImageView
    private lateinit var urlOverflowBtn: ImageView
    private lateinit var urlQuickActionsBar: LinearLayout
    private lateinit var chipCopyUrl: TextView
    private lateinit var chipPasteGo: TextView
    private lateinit var chipShareUrl: TextView

    private lateinit var findInPageBar: LinearLayout
    private lateinit var findInput: EditText
    private lateinit var findPrevBtn: ImageView
    private lateinit var findNextBtn: ImageView
    private lateinit var findCloseBtn: ImageView

    private lateinit var pageProgressBar: ProgressBar
    private lateinit var viewportContainer: FrameLayout
    private lateinit var swipeRefreshLayout: SwipeRefreshLayout
    private lateinit var engineHost: FrameLayout
    private lateinit var fullscreenContainer: FrameLayout
    private lateinit var homeScreen: ScrollView
    private lateinit var homeSearchInput: EditText
    private lateinit var homeSearchGoBtn: FrameLayout
    private lateinit var speedDialContainer: LinearLayout
    private lateinit var homeShieldStatsText: TextView

    private lateinit var bottomDockContainer: FrameLayout
    private lateinit var dockBackBtn: ImageView
    private lateinit var dockForwardBtn: ImageView
    private lateinit var dockCenterKBtn: FrameLayout
    private lateinit var dockTabsBtn: FrameLayout
    private lateinit var tabCounterBtn: TextView
    private lateinit var dockMenuBtn: ImageView

    private var defaultWebViewUserAgent: String? = null
    private var previousRenderedTabId: String? = null

    @Volatile
    private var isMediaPlaying: Boolean = false
    @Volatile
    private var activeVideoIsPortrait: Boolean = false
    private val geckoMediaSessions = mutableMapOf<String, MediaSession>()
    private var lastFindQuery: String = ""
    private var activeTheme: KineticTheme = KineticThemeManager.themes.first()
    private lateinit var browserErrorOverlay: LinearLayout
    private lateinit var errorTitleText: TextView
    private lateinit var errorDetailText: TextView
    private lateinit var errorRetryBtn: TextView
    private lateinit var errorSwitchEngineBtn: TextView
    private lateinit var errorSslProceedBtn: TextView
    private var pendingSslHandler: SslErrorHandler? = null
    private var customView: View? = null
    private var customViewCallback: WebChromeClient.CustomViewCallback? = null
    private var isGeckoFullscreen: Boolean = false
    private lateinit var homeHeroBlock: View
    private lateinit var homeExpCapsule: FrameLayout
    private lateinit var expSlidingIndicator: View
    private lateinit var homeSearchPillContainer: View
    private lateinit var homeTelemetryDashboard: View
    private lateinit var telemetryBlockedCount: TextView
    private lateinit var telemetryShieldStatus: TextView
    private lateinit var telemetryDataSaved: TextView
    private lateinit var telemetryEngineStatus: TextView
    private var centerOrbPulseAnimator: ObjectAnimator? = null
    private var lastAnimatedBlockedCount: Int = 0
    private var activeReelDialog: Dialog? = null
    private var activeAgentDialog: Dialog? = null
    private var activeAgentTts: TextToSpeech? = null
    private var activeAgentSession: GeckoSession? = null
    private var activeAgentGeckoView: GeckoView? = null
    private var inMemoryGeminiKey: String? = null
    private var agentExtractedTitle: String = ""
    private var agentExtractedText: String = ""
    private var agentExtractedLinks: List<String> = emptyList()
    private var geckoScrollY: Int = 0

    private val isFullscreenVideo: Boolean
        get() = customView != null || isGeckoFullscreen
    private data class PendingDownload(
        val url: String,
        val userAgent: String?,
        val contentDisposition: String?,
        val mimeType: String?,
        val isPrivate: Boolean
    )

    private var currentMediaTitle: String = "KINETIC Media"
    private var currentMediaSubtitle: String = "Background Playback"
    private var requestedNotifPermission: Boolean = false
    private var pendingDownload: PendingDownload? = null
    private val recentGeckoBlocks = mutableMapOf<String, Pair<String, Long>>()

    private val springOvershoot = OvershootInterpolator(2.0f)
    private val tabSlideInterpolator = FastOutSlowInInterpolator()

    private var barSwipeActive: Boolean = false
    private var barSwipeDownX: Float = 0f
    private var barSwipeDownY: Float = 0f

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        store = KineticStore(this)
        enableHighestRefreshRate()
        window.navigationBarColor = ContextCompat.getColor(this, R.color.elevated_card)
        setContentView(R.layout.activity_main)

        bindViews()
        setupHomeControls()
        applyActiveTheme()
        setupTopUrlBar()
        setupFindBar()
        setupBottomDock()
        setupBackNavigation()
        setupExtensionBlockCallback()
        setupMediaServiceCommands()
        requestNotificationPermissionIfNeeded()

        tabManager.activeTab.engineType = getDefaultEngineType()
        prewarmSpeedDialDns()
        handleIncomingIntent(intent)
        renderActiveTab(animateDirection = 0)
        checkPreviousCrashLog()
    }

    private fun getDefaultEngineType(): EngineType =
        if (store.defaultEngine == "shield") EngineType.SHIELD_GECKO else EngineType.TURBO_CHROMIUM

    private fun prewarmSpeedDialDns() {
        Thread {
            listOf("m.youtube.com", "www.google.com", "www.instagram.com").forEach { host ->
                try {
                    InetAddress.getByName(host)
                } catch (_: Exception) {
                }
            }
        }.apply {
            isDaemon = true
            start()
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleIncomingIntent(intent)
    }

    override fun onPause() {
        super.onPause()
        if (isMediaPlaying) {
            webViews[tabManager.activeTab.id]?.let { wv ->
                wv.onResume()
                wv.resumeTimers()
            }
        }
    }

    override fun onStop() {
        super.onStop()
        if (isMediaPlaying) {
            webViews[tabManager.activeTab.id]?.let { wv ->
                wv.onResume()
                wv.resumeTimers()
                wv.postDelayed({
                    if (isMediaPlaying && !isFinishing) {
                        wv.onResume()
                        wv.resumeTimers()
                        wv.evaluateJavascript(PRIMARY_MEDIA_PLAY_JS, null)
                    }
                }, 350L)
            }
        }
    }

    private fun isPointInsideView(view: View, rawX: Float, rawY: Float): Boolean {
        if (view.visibility != View.VISIBLE) return false
        val loc = IntArray(2)
        view.getLocationOnScreen(loc)
        return rawX >= loc[0] && rawX <= loc[0] + view.width &&
            rawY >= loc[1] && rawY <= loc[1] + view.height
    }

    override fun dispatchTouchEvent(ev: MotionEvent): Boolean {
        when (ev.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                barSwipeDownX = ev.rawX
                barSwipeDownY = ev.rawY
                barSwipeActive = isPointInsideView(bottomDockContainer, ev.rawX, ev.rawY) ||
                    isPointInsideView(topUrlBar, ev.rawX, ev.rawY)
            }
            MotionEvent.ACTION_UP -> {
                if (barSwipeActive && tabManager.tabs.size > 1) {
                    val dx = ev.rawX - barSwipeDownX
                    val dy = ev.rawY - barSwipeDownY
                    val threshold = 48f * resources.displayMetrics.density
                    if (kotlin.math.abs(dx) >= threshold && kotlin.math.abs(dx) > kotlin.math.abs(dy) * 1.4f) {
                        barSwipeActive = false
                        val nextIdx = if (dx < 0f) {
                            (tabManager.activeIndex + 1).coerceAtMost(tabManager.tabs.lastIndex)
                        } else {
                            (tabManager.activeIndex - 1).coerceAtLeast(0)
                        }
                        if (nextIdx != tabManager.activeIndex) {
                            tabManager.selectTab(nextIdx)
                            renderActiveTab(animateDirection = if (dx < 0f) 1 else -1)
                            val cancelEvent = MotionEvent.obtain(ev).apply { action = MotionEvent.ACTION_CANCEL }
                            super.dispatchTouchEvent(cancelEvent)
                            cancelEvent.recycle()
                            return true
                        }
                    }
                }
                barSwipeActive = false
            }
            MotionEvent.ACTION_CANCEL -> {
                barSwipeActive = false
            }
        }
        return super.dispatchTouchEvent(ev)
    }

    // Compile Fix: Safe non-null Display extraction before reading display.mode
    private fun enableHighestRefreshRate() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            try {
                val dm = getSystemService(Context.DISPLAY_SERVICE) as? DisplayManager ?: return
                val display = dm.getDisplay(android.view.Display.DEFAULT_DISPLAY) ?: return
                val modes = display.supportedModes
                if (modes.isNullOrEmpty()) return
                val current = display.mode
                val best = modes
                    .filter {
                        it.physicalWidth == current.physicalWidth &&
                            it.physicalHeight == current.physicalHeight
                    }
                    .maxByOrNull { it.refreshRate }
                    ?: modes.maxByOrNull { it.refreshRate }
                if (best != null) {
                    val params = window.attributes
                    params.preferredDisplayModeId = best.modeId
                    window.attributes = params
                }
            } catch (_: Exception) {
            }
        }
    }

    private fun bindViews() {
        topUrlBar = findViewById(R.id.topUrlBar)
        lockIcon = findViewById(R.id.lockIcon)
        urlInput = findViewById(R.id.urlInput)
        urlShieldBadge = findViewById(R.id.urlShieldBadge)
        urlEngineIcon = findViewById(R.id.urlEngineIcon)
        urlBlockedCount = findViewById(R.id.urlBlockedCount)
        urlReloadBtn = findViewById(R.id.urlReloadBtn)
        urlOverflowBtn = findViewById(R.id.urlOverflowBtn)
        urlQuickActionsBar = findViewById(R.id.urlQuickActionsBar)
        chipCopyUrl = findViewById(R.id.chipCopyUrl)
        chipPasteGo = findViewById(R.id.chipPasteGo)
        chipShareUrl = findViewById(R.id.chipShareUrl)

        findInPageBar = findViewById(R.id.findInPageBar)
        findInput = findViewById(R.id.findInput)
        findPrevBtn = findViewById(R.id.findPrevBtn)
        findNextBtn = findViewById(R.id.findNextBtn)
        findCloseBtn = findViewById(R.id.findCloseBtn)

        pageProgressBar = findViewById(R.id.pageProgressBar)
        viewportContainer = findViewById(R.id.viewportContainer)
        swipeRefreshLayout = findViewById(R.id.swipeRefreshLayout)
        engineHost = findViewById(R.id.engineHost)
        fullscreenContainer = findViewById(R.id.fullscreenContainer)

        swipeRefreshLayout.setColorSchemeColors(
            ContextCompat.getColor(this, R.color.ultraviolet_glow),
            ContextCompat.getColor(this, R.color.electric_azure)
        )
        swipeRefreshLayout.setProgressBackgroundColorSchemeColor(
            ContextCompat.getColor(this, R.color.elevated_card)
        )
        swipeRefreshLayout.setOnChildScrollUpCallback { _, _ ->
            val tab = tabManager.activeTab
            when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> (webViews[tab.id]?.scrollY ?: 0) > 0
                EngineType.SHIELD_GECKO -> geckoScrollY > 0
            }
        }
        swipeRefreshLayout.setOnRefreshListener {
            reloadActiveTab()
            swipeRefreshLayout.postDelayed({ swipeRefreshLayout.isRefreshing = false }, 1200L)
        }
        homeScreen = findViewById(R.id.homeScreen)
        homeSearchInput = findViewById(R.id.homeSearchInput)
        homeSearchGoBtn = findViewById(R.id.homeSearchGoBtn)
        speedDialContainer = findViewById(R.id.speedDialContainer)
        homeShieldStatsText = findViewById(R.id.homeShieldStatsText)

        bottomDockContainer = findViewById(R.id.bottomDockContainer)
        dockBackBtn = findViewById(R.id.dockBackBtn)
        dockForwardBtn = findViewById(R.id.dockForwardBtn)
        dockCenterKBtn = findViewById(R.id.dockCenterKBtn)
        dockTabsBtn = findViewById(R.id.dockTabsBtn)
        tabCounterBtn = findViewById(R.id.tabCounterBtn)
        dockMenuBtn = findViewById(R.id.dockMenuBtn)

        browserErrorOverlay = findViewById(R.id.browserErrorOverlay)
        errorTitleText = findViewById(R.id.errorTitleText)
        errorDetailText = findViewById(R.id.errorDetailText)
        errorRetryBtn = findViewById(R.id.errorRetryBtn)
        errorSwitchEngineBtn = findViewById(R.id.errorSwitchEngineBtn)
        errorSslProceedBtn = findViewById(R.id.errorSslProceedBtn)

        attachSpringFeedback(errorRetryBtn)
        attachSpringFeedback(errorSwitchEngineBtn)
        attachSpringFeedback(errorSslProceedBtn)

        errorRetryBtn.setOnClickListener {
            pendingSslHandler?.cancel()
            pendingSslHandler = null
            hideBrowserErrorOverlay()
            reloadActiveTab()
        }
        errorSwitchEngineBtn.setOnClickListener {
            pendingSslHandler?.cancel()
            pendingSslHandler = null
            hideBrowserErrorOverlay()
            val target = if (tabManager.activeTab.engineType == EngineType.TURBO_CHROMIUM) {
                EngineType.SHIELD_GECKO
            } else {
                EngineType.TURBO_CHROMIUM
            }
            switchActiveTabEngine(target)
        }
        errorSslProceedBtn.setOnClickListener {
            val handler = pendingSslHandler
            pendingSslHandler = null
            hideBrowserErrorOverlay()
            handler?.proceed()
        }
    }

    private fun showBrowserErrorOverlay(
        title: String,
        detail: String,
        sslHandler: SslErrorHandler? = null
    ) {
        pendingSslHandler?.cancel()
        pendingSslHandler = sslHandler
        errorTitleText.text = title
        errorDetailText.text = detail
        errorSslProceedBtn.visibility = if (sslHandler != null) View.VISIBLE else View.GONE
        browserErrorOverlay.visibility = View.VISIBLE
    }

    private fun hideBrowserErrorOverlay() {
        if (::browserErrorOverlay.isInitialized && browserErrorOverlay.visibility != View.GONE) {
            browserErrorOverlay.visibility = View.GONE
        }
    }

    private fun applyThemeToDialogRoot(root: View, isBottomSheet: Boolean = false) {
        val theme = activeTheme
        if (isBottomSheet) {
            root.background = KineticThemeManager.makeTopRoundedDrawable(
                this, theme.elevatedColor, theme.rimColor, 26f, 1f
            )
        } else {
            root.setBackgroundColor(theme.canvasColor)
        }
    }

    private fun applyActiveTheme() {
        val theme = KineticThemeManager.resolve(store.themeId)
        activeTheme = theme
        window.statusBarColor = theme.canvasColor
        window.navigationBarColor = theme.elevatedColor
        viewportContainer.setBackgroundColor(theme.canvasColor)
        engineHost.setBackgroundColor(theme.canvasColor)
        topUrlBar.setBackgroundColor(theme.canvasColor)
        if (theme.id == "ultraviolet") {
            homeScreen.setBackgroundResource(R.drawable.bg_aurora_waves)
        } else {
            homeScreen.setBackgroundColor(theme.canvasColor)
        }
        if (::browserErrorOverlay.isInitialized) {
            browserErrorOverlay.setBackgroundColor(theme.canvasColor)
        }
        pageProgressBar.progressTintList = ColorStateList.valueOf(theme.accentColor)

        findViewById<View>(R.id.bottomDockBar)?.background =
            KineticThemeManager.makeTopRoundedDrawable(this, theme.elevatedColor, theme.rimColor, 26f, 1f)
        dockCenterKBtn.background =
            KineticThemeManager.makeCircleDrawable(this, theme.cardColor, theme.accentColor, 1.8f)

        urlShieldBadge.background =
            KineticThemeManager.makeRoundedDrawable(this, theme.cardColor, theme.rimColor, 14f, 1f)
        (urlInput.parent as? View)?.background = KineticThemeManager.makeRoundedDrawable(
            this,
            if (urlInput.hasFocus()) theme.elevatedColor else theme.cardColor,
            if (urlInput.hasFocus()) theme.accentColor else theme.rimColor,
            24f,
            if (urlInput.hasFocus()) 1.5f else 1f
        )

        if (::homeSearchPillContainer.isInitialized) {
            homeSearchPillContainer.background = KineticThemeManager.makeRoundedDrawable(
                this,
                if (homeSearchInput.hasFocus()) theme.elevatedColor else theme.cardColor,
                if (homeSearchInput.hasFocus()) theme.accentColor else theme.rimColor,
                27f,
                if (homeSearchInput.hasFocus()) 1.5f else 1f
            )
        }
        if (::homeSearchGoBtn.isInitialized) {
            homeSearchGoBtn.background = KineticThemeManager.makeCircleDrawable(
                this, theme.accentColor, theme.secondaryColor, 1.2f
            )
        }
        findViewById<View>(R.id.telemetryBlockedCard)?.background =
            KineticThemeManager.makeRoundedDrawable(this, theme.cardColor, theme.rimColor, 20f, 1f)
        findViewById<View>(R.id.telemetryEngineCard)?.background =
            KineticThemeManager.makeRoundedDrawable(this, theme.cardColor, theme.rimColor, 20f, 1f)
        findViewById<View>(R.id.privacyBannerCard)?.background =
            KineticThemeManager.makeRoundedDrawable(this, theme.cardColor, theme.rimColor, 20f, 1f)
        if (::telemetryDataSaved.isInitialized) {
            telemetryDataSaved.setTextColor(theme.secondaryColor)
        }
        if (::homeExpCapsule.isInitialized) {
            homeExpCapsule.background = KineticThemeManager.makeRoundedDrawable(
                this, theme.elevatedColor, theme.rimColor, 26f, 1f
            )
            expSlidingIndicator.background = KineticThemeManager.makeRoundedDrawable(
                this, theme.cardColor, theme.accentColor, 22f, 1.5f
            )
        }
    }

    private fun formatDomainHighlightedUrl(rawUrl: String): CharSequence {
        if (rawUrl.isBlank()) return ""
        val host = UrlSanitizer.extractHost(rawUrl)
        if (host.isBlank()) return rawUrl
        val hostStart = rawUrl.indexOf(host, ignoreCase = true)
        if (hostStart < 0) return rawUrl
        val hostEnd = (hostStart + host.length).coerceAtMost(rawUrl.length)
        val muted = ContextCompat.getColor(this, R.color.muted_lavender)
        val bright = ContextCompat.getColor(this, R.color.ice_white)
        return SpannableString(rawUrl).apply {
            setSpan(ForegroundColorSpan(muted), 0, rawUrl.length, Spannable.SPAN_EXCLUSIVE_EXCLUSIVE)
            setSpan(ForegroundColorSpan(bright), hostStart, hostEnd, Spannable.SPAN_EXCLUSIVE_EXCLUSIVE)
            setSpan(StyleSpan(Typeface.BOLD), hostStart, hostEnd, Spannable.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun attachSpringFeedback(view: View) {
        view.setOnTouchListener { v, event ->
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    SpringAnimation(v, DynamicAnimation.SCALE_X, 0.93f).apply {
                        spring.stiffness = SpringForce.STIFFNESS_MEDIUM
                        spring.dampingRatio = SpringForce.DAMPING_RATIO_NO_BOUNCY
                        start()
                    }
                    SpringAnimation(v, DynamicAnimation.SCALE_Y, 0.93f).apply {
                        spring.stiffness = SpringForce.STIFFNESS_MEDIUM
                        spring.dampingRatio = SpringForce.DAMPING_RATIO_NO_BOUNCY
                        start()
                    }
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    SpringAnimation(v, DynamicAnimation.SCALE_X, 1f).apply {
                        spring.stiffness = SpringForce.STIFFNESS_MEDIUM
                        spring.dampingRatio = SpringForce.DAMPING_RATIO_LOW_BOUNCE
                        start()
                    }
                    SpringAnimation(v, DynamicAnimation.SCALE_Y, 1f).apply {
                        spring.stiffness = SpringForce.STIFFNESS_MEDIUM
                        spring.dampingRatio = SpringForce.DAMPING_RATIO_LOW_BOUNCE
                        start()
                    }
                }
            }
            false
        }
    }

    private fun setupHomeControls() {
        val gridBtn = findViewById<View>(R.id.homeGridBtn)
        val profileBtn = findViewById<View>(R.id.homeProfileBtn)
        val bannerCard = findViewById<View>(R.id.privacyBannerCard)

        attachSpringFeedback(gridBtn)
        attachSpringFeedback(profileBtn)
        attachSpringFeedback(homeSearchGoBtn)
        attachSpringFeedback(bannerCard)

        gridBtn.setOnClickListener { showBookmarksDialog() }
        profileBtn.setOnClickListener { showSettingsScreen() }
        bannerCard.setOnClickListener { showSettingsScreen() }

        val submitHomeSearch = {
            val q = homeSearchInput.text?.toString().orEmpty()
            if (q.isNotBlank()) {
                hideKeyboard(homeSearchInput)
                homeSearchInput.clearFocus()
                homeSearchInput.setText("")
                navigateActiveTab(q)
            }
        }

        homeSearchGoBtn.setOnClickListener { submitHomeSearch() }
        homeHeroBlock = findViewById(R.id.homeHeroBlock)
        homeExpCapsule = findViewById(R.id.homeExpCapsule)
        expSlidingIndicator = findViewById(R.id.expSlidingIndicator)
        homeSearchPillContainer = findViewById(R.id.homeSearchPillContainer)
        homeTelemetryDashboard = findViewById(R.id.homeTelemetryDashboard)
        telemetryBlockedCount = findViewById(R.id.telemetryBlockedCount)
        telemetryShieldStatus = findViewById(R.id.telemetryShieldStatus)
        telemetryDataSaved = findViewById(R.id.telemetryDataSaved)
        telemetryEngineStatus = findViewById(R.id.telemetryEngineStatus)

        val telemetryBlockedCard = findViewById<View>(R.id.telemetryBlockedCard)
        val telemetryEngineCard = findViewById<View>(R.id.telemetryEngineCard)
        attachSpringFeedback(telemetryBlockedCard)
        attachSpringFeedback(telemetryEngineCard)
        telemetryBlockedCard.setOnClickListener { showSettingsScreen() }
        telemetryEngineCard.setOnClickListener { showSettingsScreen() }

        homeExpCapsule.post {
            val innerW = homeExpCapsule.width - homeExpCapsule.paddingStart - homeExpCapsule.paddingEnd
            if (innerW > 0) {
                expSlidingIndicator.layoutParams = expSlidingIndicator.layoutParams.apply {
                    width = innerW / 3
                }
            }
        }

        val expNormalHome = findViewById<View>(R.id.expNormalHome)
        val expReelsHome = findViewById<View>(R.id.expReelsHome)
        val expAgentHome = findViewById<View>(R.id.expAgentHome)
        attachSpringFeedback(expNormalHome)
        attachSpringFeedback(expReelsHome)
        attachSpringFeedback(expAgentHome)
        expNormalHome.setOnClickListener {
            slideExperienceCapsule(homeExpCapsule, expSlidingIndicator, 0, null)
        }
        expReelsHome.setOnClickListener {
            slideExperienceCapsule(homeExpCapsule, expSlidingIndicator, 1) {
                openReelModeDialog()
            }
        }
        expAgentHome.setOnClickListener {
            slideExperienceCapsule(homeExpCapsule, expSlidingIndicator, 2) {
                openAgentModeDialog()
            }
        }

        homeSearchInput.setOnFocusChangeListener { _, hasFocus ->
            homeSearchPillContainer.setBackgroundResource(
                if (hasFocus) R.drawable.bg_search_pill_focused else R.drawable.bg_search_pill
            )
            homeSearchPillContainer.animate()
                .scaleX(if (hasFocus) 1.015f else 1f)
                .scaleY(if (hasFocus) 1.015f else 1f)
                .setDuration(180L)
                .setInterpolator(FastOutSlowInInterpolator())
                .start()
        }
        startCenterOrbAmbientPulse()

        homeSearchInput.setOnEditorActionListener { _, actionId, event ->
            if (isSubmitAction(actionId, event)) {
                submitHomeSearch()
                true
            } else {
                false
            }
        }

        renderSpeedDialShortcuts()
    }

    // Dynamic 4-column grid: "+ Add" always visible, long-press custom shortcuts to remove
    private fun renderSpeedDialShortcuts() {
        speedDialContainer.removeAllViews()
        val dp = resources.displayMetrics.density

        data class Dial(val label: String, val url: String?, val iconRes: Int, val isCustom: Boolean)

        val allDials = mutableListOf(
            Dial("YouTube", "https://m.youtube.com", R.drawable.ic_youtube, false),
            Dial("Google", "https://www.google.com", R.drawable.ic_google_g, false),
            Dial("Instagram", "https://www.instagram.com", R.drawable.ic_instagram, false)
        )
        store.getCustomShortcuts().forEach { custom ->
            allDials.add(Dial(custom.title, custom.url, R.drawable.ic_kinetic_logo, true))
        }
        allDials.add(Dial("Add", null, R.drawable.ic_add, false))

        allDials.chunked(4).forEachIndexed { rowIdx, chunk ->
            val row = LinearLayout(this).apply {
                layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    ViewGroup.LayoutParams.WRAP_CONTENT
                ).apply {
                    if (rowIdx > 0) topMargin = (14 * dp).toInt()
                }
                orientation = LinearLayout.HORIZONTAL
            }

            for (dial in chunk) {
                val col = LinearLayout(this).apply {
                    layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
                    orientation = LinearLayout.VERTICAL
                    gravity = Gravity.CENTER_HORIZONTAL
                    isClickable = true
                    isFocusable = true
                }
                val iconBox = FrameLayout(this).apply {
                    layoutParams = LinearLayout.LayoutParams((56 * dp).toInt(), (56 * dp).toInt())
                    setBackgroundResource(R.drawable.bg_speed_dial)
                }
                if (dial.isCustom) {
                    val letter = dial.label.trim().firstOrNull()?.uppercaseChar()?.toString()
                        ?: UrlSanitizer.extractHost(dial.url.orEmpty()).firstOrNull()?.uppercaseChar()?.toString()
                        ?: "K"
                    val monogram = TextView(this).apply {
                        layoutParams = FrameLayout.LayoutParams(
                            (34 * dp).toInt(),
                            (34 * dp).toInt(),
                            Gravity.CENTER
                        )
                        gravity = Gravity.CENTER
                        text = letter
                        textSize = 16f
                        typeface = Typeface.create("sans-serif-black", Typeface.BOLD)
                        setTextColor(activeTheme.secondaryColor)
                        background = KineticThemeManager.makeCircleDrawable(
                            this@MainActivity,
                            activeTheme.elevatedColor,
                            activeTheme.accentColor,
                            1.4f
                        )
                    }
                    iconBox.addView(monogram)
                } else {
                    val icon = ImageView(this).apply {
                        layoutParams = FrameLayout.LayoutParams(
                            (26 * dp).toInt(),
                            (26 * dp).toInt(),
                            Gravity.CENTER
                        )
                        setImageResource(dial.iconRes)
                    }
                    iconBox.addView(icon)
                }

                val lbl = TextView(this).apply {
                    layoutParams = LinearLayout.LayoutParams(
                        ViewGroup.LayoutParams.WRAP_CONTENT,
                        ViewGroup.LayoutParams.WRAP_CONTENT
                    ).apply { topMargin = (7 * dp).toInt() }
                    text = dial.label
                    textSize = 12f
                    typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.BOLD)
                    maxLines = 1
                    setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
                }
                col.addView(iconBox)
                col.addView(lbl)
                attachSpringFeedback(col)

                col.setOnClickListener {
                    if (dial.url != null) {
                        navigateActiveTab(dial.url)
                    } else {
                        showAddShortcutDialog()
                    }
                }
                if (dial.isCustom && dial.url != null) {
                    col.setOnLongClickListener {
                        it.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
                        showKineticConfirmSheet(
                            title = "Remove Shortcut",
                            message = "Remove ${dial.label} from Speed-Dial?",
                            confirmLabel = "Remove",
                            isDestructive = true
                        ) {
                            store.removeCustomShortcut(dial.url)
                            renderSpeedDialShortcuts()
                        }
                        true
                    }
                }
                row.addView(col)
            }

            // Pad incomplete trailing row so columns align neatly
            repeat(4 - chunk.size) {
                row.addView(View(this).apply {
                    layoutParams = LinearLayout.LayoutParams(0, 1, 1f)
                })
            }
            speedDialContainer.addView(row)
        }
    }

    private fun showAddShortcutDialog() {
        val sheet = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
        val dp = resources.displayMetrics.density
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding((20 * dp).toInt(), (16 * dp).toInt(), (20 * dp).toInt(), (24 * dp).toInt())
        }
        val titleTv = TextView(this).apply {
            text = "Add Speed-Dial Shortcut"
            textSize = 18f
            typeface = Typeface.create("sans-serif-black", Typeface.BOLD)
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
        }
        val nameInput = EditText(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                (48 * dp).toInt()
            ).apply { topMargin = (14 * dp).toInt() }
            hint = "Shortcut Name (e.g. GitHub)"
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
            setHintTextColor(ContextCompat.getColor(this@MainActivity, R.color.muted_lavender))
            background = KineticThemeManager.makeRoundedDrawable(
                this@MainActivity, activeTheme.cardColor, activeTheme.rimColor, 24f, 1f
            )
            setPadding((16 * dp).toInt(), 0, (16 * dp).toInt(), 0)
            isSingleLine = true
        }
        val urlField = EditText(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                (48 * dp).toInt()
            ).apply { topMargin = (10 * dp).toInt() }
            hint = "URL (e.g. github.com)"
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
            setHintTextColor(ContextCompat.getColor(this@MainActivity, R.color.muted_lavender))
            background = KineticThemeManager.makeRoundedDrawable(
                this@MainActivity, activeTheme.cardColor, activeTheme.rimColor, 24f, 1f
            )
            setPadding((16 * dp).toInt(), 0, (16 * dp).toInt(), 0)
            isSingleLine = true
        }
        val addBtn = TextView(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                (48 * dp).toInt()
            ).apply { topMargin = (16 * dp).toInt() }
            gravity = Gravity.CENTER
            text = "Add Shortcut"
            textSize = 14f
            typeface = Typeface.create("sans-serif-black", Typeface.BOLD)
            setTextColor(activeTheme.secondaryColor)
            background = KineticThemeManager.makeRoundedDrawable(
                this@MainActivity, activeTheme.cardColor, activeTheme.accentColor, 24f, 1.5f
            )
            isClickable = true
            isFocusable = true
        }
        attachSpringFeedback(addBtn)
        addBtn.setOnClickListener {
            val rawUrl = urlField.text.toString().trim()
            if (rawUrl.isNotEmpty()) {
                val normalized = UrlSanitizer.normalizeInput(rawUrl, store.httpsFirst, store.searchEngine)
                store.addCustomShortcut(nameInput.text.toString().trim(), normalized)
                renderSpeedDialShortcuts()
                sheet.dismiss()
            } else {
                Toast.makeText(this, "Enter a URL first", Toast.LENGTH_SHORT).show()
            }
        }
        root.addView(titleTv)
        root.addView(nameInput)
        root.addView(urlField)
        root.addView(addBtn)
        sheet.setContentView(root)
        sheet.show()
    }

    private fun setupTopUrlBar() {
        attachSpringFeedback(urlShieldBadge)
        attachSpringFeedback(urlReloadBtn)
        attachSpringFeedback(urlOverflowBtn)

        urlShieldBadge.setOnClickListener { showSettingsScreen() }
        urlReloadBtn.setOnClickListener {
            urlReloadBtn.animate().rotationBy(360f).setDuration(320L).start()
            val tab = tabManager.activeTab
            if (tab.isHome) return@setOnClickListener
            if (tab.isLoading) stopActiveTabLoading() else reloadActiveTab()
        }
        urlOverflowBtn.setOnClickListener { showMenuDrawer() }

        urlInput.setOnFocusChangeListener { _, hasFocus ->
            (urlInput.parent as? View)?.let { pill ->
                pill.background = if (hasFocus) {
                    KineticThemeManager.makeRoundedDrawable(
                        this, activeTheme.elevatedColor, activeTheme.accentColor, 24f, 1.5f
                    )
                } else {
                    KineticThemeManager.makeRoundedDrawable(
                        this, activeTheme.cardColor, activeTheme.rimColor, 24f, 1f
                    )
                }
                SpringAnimation(pill, DynamicAnimation.SCALE_X, if (hasFocus) 1.012f else 1f).apply {
                    spring.stiffness = SpringForce.STIFFNESS_MEDIUM
                    spring.dampingRatio = SpringForce.DAMPING_RATIO_LOW_BOUNCE
                    start()
                }
                SpringAnimation(pill, DynamicAnimation.SCALE_Y, if (hasFocus) 1.012f else 1f).apply {
                    spring.stiffness = SpringForce.STIFFNESS_MEDIUM
                    spring.dampingRatio = SpringForce.DAMPING_RATIO_LOW_BOUNCE
                    start()
                }
            }
            val tab = tabManager.activeTab
            urlQuickActionsBar.visibility = if (hasFocus && !tab.isHome) View.VISIBLE else View.GONE
            if (hasFocus) {
                if (!tab.isHome) urlInput.setText(tab.url)
                urlInput.post { urlInput.selectAll() }
            } else if (!tab.isHome) {
                urlInput.setText(formatDomainHighlightedUrl(tab.url))
            }
        }

        chipCopyUrl.setOnClickListener {
            val current = tabManager.activeTab.url
            if (current != UrlSanitizer.HOME_URL) {
                copyToClipboard("URL", current)
                Toast.makeText(this, "URL copied", Toast.LENGTH_SHORT).show()
            }
            urlInput.clearFocus()
            hideKeyboard(urlInput)
        }

        chipPasteGo.setOnClickListener {
            val cm = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
            val clip = cm?.primaryClip?.getItemAt(0)?.coerceToText(this)?.toString()?.trim()
            if (!clip.isNullOrEmpty()) {
                urlInput.clearFocus()
                hideKeyboard(urlInput)
                navigateActiveTab(clip)
            } else {
                Toast.makeText(this, "Clipboard is empty", Toast.LENGTH_SHORT).show()
            }
        }

        chipShareUrl.setOnClickListener {
            val tab = tabManager.activeTab
            urlInput.clearFocus()
            hideKeyboard(urlInput)
            if (!tab.isHome) {
                shareText(tab.title, tab.url)
            }
        }

        urlInput.setOnEditorActionListener { _, actionId, event ->
            if (isSubmitAction(actionId, event)) {
                val input = urlInput.text?.toString().orEmpty()
                hideKeyboard(urlInput)
                urlInput.clearFocus()
                navigateActiveTab(input)
                true
            } else {
                false
            }
        }
    }

    private fun reloadActiveTab() {
        val tab = tabManager.activeTab
        if (tab.isHome) return
        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> webViews[tab.id]?.reload()
            EngineType.SHIELD_GECKO -> geckoSessions[tab.id]?.reload()
        }
    }

    private fun stopActiveTabLoading() {
        val tab = tabManager.activeTab
        if (tab.isHome) return
        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> webViews[tab.id]?.stopLoading()
            EngineType.SHIELD_GECKO -> geckoSessions[tab.id]?.stop()
        }
    }

    private fun copyToClipboard(label: String, text: String) {
        val cm = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
        cm?.setPrimaryClip(ClipData.newPlainText(label, text))
    }

    private fun shareText(subject: String, text: String) {
        val shareIntent = Intent(Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(Intent.EXTRA_SUBJECT, subject)
            putExtra(Intent.EXTRA_TEXT, text)
        }
        startActivity(Intent.createChooser(shareIntent, "Share via KINETIC"))
    }

    private fun setupFindBar() {
        findInput.setOnEditorActionListener { _, actionId, event ->
            if (isSubmitAction(actionId, event)) {
                runFindInPage(findInput.text.toString(), forward = true)
                true
            } else {
                false
            }
        }
        findNextBtn.setOnClickListener { runFindInPage(findInput.text.toString(), forward = true) }
        findPrevBtn.setOnClickListener { runFindInPage(findInput.text.toString(), forward = false) }
        findCloseBtn.setOnClickListener { closeFindBar() }
    }

    private fun runFindInPage(query: String, forward: Boolean) {
        val trimmed = query.trim()
        if (trimmed.isBlank()) return
        val tab = tabManager.activeTab
        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> {
                webViews[tab.id]?.let { wv ->
                    if (trimmed == lastFindQuery) {
                        wv.findNext(forward)
                    } else {
                        lastFindQuery = trimmed
                        wv.findAllAsync(trimmed)
                        wv.findNext(forward)
                    }
                }
            }
            EngineType.SHIELD_GECKO -> {
                lastFindQuery = trimmed
                val flags = if (forward) 0 else GeckoSession.FINDER_FIND_BACKWARDS
                geckoSessions[tab.id]?.finder?.find(trimmed, flags)
            }
        }
    }

    private fun closeFindBar() {
        lastFindQuery = ""
        findInPageBar.visibility = View.GONE
        hideKeyboard(findInput)
        val tab = tabManager.activeTab
        webViews[tab.id]?.clearMatches()
        geckoSessions[tab.id]?.finder?.clear()
    }

    private fun setupBottomDock() {
        attachSpringFeedback(dockBackBtn)
        attachSpringFeedback(dockForwardBtn)
        attachSpringFeedback(dockCenterKBtn)
        attachSpringFeedback(dockTabsBtn)
        attachSpringFeedback(dockMenuBtn)

        dockBackBtn.setOnClickListener { navigateBackActiveTab() }
        dockForwardBtn.setOnClickListener { navigateForwardActiveTab() }

        dockCenterKBtn.setOnClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
            val tab = tabManager.activeTab
            if (!tab.isHome) {
                tab.url = UrlSanitizer.HOME_URL
                tab.title = if (tab.isPrivate) "Private Tab" else "Home"
                tab.isLoading = false
                tab.progress = 0
                destroyEnginesForTab(tab.id)
                stopMediaPlaybackState()
                renderActiveTab(animateDirection = 0)
            }
        }
        dockCenterKBtn.setOnLongClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
            confirmBurnSession()
            true
        }

        dockTabsBtn.setOnClickListener { showTabCarouselScreen() }
        dockMenuBtn.setOnClickListener { showMenuDrawer() }
    }

    private fun isSubmitAction(actionId: Int, event: KeyEvent?): Boolean {
        val isAction = actionId == EditorInfo.IME_ACTION_GO ||
            actionId == EditorInfo.IME_ACTION_DONE ||
            actionId == EditorInfo.IME_ACTION_SEARCH ||
            actionId == EditorInfo.IME_ACTION_SEND
        val isEnter = event?.keyCode == KeyEvent.KEYCODE_ENTER &&
            event.action == KeyEvent.ACTION_DOWN
        return isAction || isEnter
    }

    private fun navigateBackActiveTab(): Boolean {
        val tab = tabManager.activeTab
        if (tab.isHome) return false
        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> {
                val wv = webViews[tab.id]
                if (wv != null && wv.canGoBack()) {
                    wv.goBack()
                    return true
                }
            }
            EngineType.SHIELD_GECKO -> {
                val session = geckoSessions[tab.id]
                if (session != null && tab.canGoBack) {
                    session.goBack()
                    return true
                }
            }
        }
        tab.url = UrlSanitizer.HOME_URL
        tab.title = if (tab.isPrivate) "Private Tab" else "Home"
        tab.isLoading = false
        tab.progress = 0
        destroyEnginesForTab(tab.id)
        stopMediaPlaybackState()
        renderActiveTab(animateDirection = 0)
        return true
    }

    private fun navigateForwardActiveTab() {
        val tab = tabManager.activeTab
        if (tab.isHome) return
        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> webViews[tab.id]?.let { if (it.canGoForward()) it.goForward() }
            EngineType.SHIELD_GECKO -> if (tab.canGoForward) geckoSessions[tab.id]?.goForward()
        }
    }

    // Back gesture never dies permanently: re-enables callback right after system dispatch
    private fun setupBackNavigation() {
        onBackPressedDispatcher.addCallback(
            this,
            object : OnBackPressedCallback(true) {
                override fun handleOnBackPressed() {
                    if (isFullscreenVideo) {
                        exitFullscreenVideo()
                        return
                    }
                    if (findInPageBar.visibility == View.VISIBLE) {
                        closeFindBar()
                        return
                    }
                    if (navigateBackActiveTab()) return
                    isEnabled = false
                    onBackPressedDispatcher.onBackPressed()
                    isEnabled = true
                }
            }
        )
    }

    private fun recordGeckoBlockDedup(tabId: String, uri: String?) {
        val now = System.currentTimeMillis()
        val keyUri = uri.orEmpty()
        val prev = recentGeckoBlocks[tabId]
        if (prev != null && (now - prev.second) < 500L && (keyUri.isEmpty() || prev.first == keyUri)) {
            return
        }
        recentGeckoBlocks[tabId] = keyUri to now
        tabManager.incrementBlocked(tabId)
        updateBlockedCounters()
    }

    private fun setupExtensionBlockCallback() {
        GeckoEngineHolder.onExtensionBlocked = { blockedUrl ->
            runOnUiThread {
                val active = tabManager.activeTab
                if (active.engineType == EngineType.SHIELD_GECKO) {
                    recordGeckoBlockDedup(active.id, blockedUrl)
                }
            }
        }
    }

    private fun setupMediaServiceCommands() {
        MediaPlaybackService.onPlayCommand = {
            runOnUiThread {
                val tab = tabManager.activeTab
                when (tab.engineType) {
                    EngineType.SHIELD_GECKO -> geckoMediaSessions[tab.id]?.play()
                    EngineType.TURBO_CHROMIUM -> {
                        webViews[tab.id]?.let { wv ->
                            wv.resumeTimers()
                            wv.evaluateJavascript(PRIMARY_MEDIA_PLAY_JS, null)
                        }
                    }
                }
            }
        }

        MediaPlaybackService.onPauseCommand = {
            runOnUiThread {
                val tab = tabManager.activeTab
                when (tab.engineType) {
                    EngineType.SHIELD_GECKO -> geckoMediaSessions[tab.id]?.pause()
                    EngineType.TURBO_CHROMIUM -> {
                        webViews[tab.id]?.evaluateJavascript(PRIMARY_MEDIA_PAUSE_JS, null)
                    }
                }
            }
        }

        MediaPlaybackService.onNextCommand = {
            runOnUiThread {
                val tab = tabManager.activeTab
                when (tab.engineType) {
                    EngineType.SHIELD_GECKO -> geckoMediaSessions[tab.id]?.nextTrack()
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
                    EngineType.SHIELD_GECKO -> geckoMediaSessions[tab.id]?.previousTrack()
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
        MediaPlaybackService.update(this, currentMediaTitle, currentMediaSubtitle, playing)
    }

    private fun stopMediaPlaybackState() {
        isMediaPlaying = false
        MediaPlaybackService.stop(this)
    }

    private fun pauseInactiveTabMedia(previousTabId: String?, nextTabId: String) {
        if (previousTabId == null || previousTabId == nextTabId) return
        webViews[previousTabId]?.let { oldWv ->
            if (!isMediaPlaying) {
                oldWv.onPause()
            } else {
                oldWv.evaluateJavascript(
                    "(function(){window.__kineticUserPaused=true;document.querySelectorAll('video,audio').forEach(function(m){m.pause();});})();",
                    null
                )
                oldWv.onPause()
            }
        }
        geckoMediaSessions[previousTabId]?.pause()
        stopMediaPlaybackState()
    }

    private fun setImmersiveFullscreen(enable: Boolean) {
        try {
            val controller = WindowCompat.getInsetsController(window, window.decorView)
            if (enable) {
                controller.systemBarsBehavior =
                    WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                controller.hide(WindowInsetsCompat.Type.systemBars())
            } else {
                controller.show(WindowInsetsCompat.Type.systemBars())
            }
        } catch (_: Exception) {
        }
    }

    private fun enterFullscreenChrome(isPortraitVideo: Boolean) {
        topUrlBar.visibility = View.GONE
        urlQuickActionsBar.visibility = View.GONE
        findInPageBar.visibility = View.GONE
        pageProgressBar.visibility = View.GONE
        bottomDockContainer.visibility = View.GONE
        (viewportContainer.layoutParams as? LinearLayout.LayoutParams)?.let { lp ->
            lp.bottomMargin = 0
            viewportContainer.layoutParams = lp
        }
        setImmersiveFullscreen(true)
        requestedOrientation = if (isPortraitVideo) {
            ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
        } else {
            ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
        }
    }

    private fun exitFullscreenVideo() {
        customView?.let { view ->
            fullscreenContainer.removeView(view)
            fullscreenContainer.visibility = View.GONE
            try {
                customViewCallback?.onCustomViewHidden()
            } catch (_: Exception) {
            }
            customView = null
            customViewCallback = null
        }
        if (isGeckoFullscreen) {
            isGeckoFullscreen = false
            geckoSessions[tabManager.activeTab.id]?.exitFullScreen()
        }
        setImmersiveFullscreen(false)
        requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
        if (!isInPictureInPictureMode) {
            bottomDockContainer.visibility = View.VISIBLE
            (viewportContainer.layoutParams as? LinearLayout.LayoutParams)?.let { lp ->
                lp.bottomMargin = (58 * resources.displayMetrics.density).toInt()
                viewportContainer.layoutParams = lp
            }
            updateChromeForActiveTab()
        }
    }

    private fun triggerPictureInPicture(manual: Boolean) {
        if (tabManager.activeTab.isHome) {
            if (manual) {
                Toast.makeText(this, "Open a video page to use Picture-in-Picture", Toast.LENGTH_SHORT).show()
            }
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            !packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)
        ) {
            if (manual) {
                Toast.makeText(this, "Picture-in-Picture is not supported on this device", Toast.LENGTH_SHORT).show()
            }
            return
        }
        try {
            val tab = tabManager.activeTab
            when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> webViews[tab.id]?.evaluateJavascript(PIP_ENTER_JS, null)
                EngineType.SHIELD_GECKO -> GeckoEngineHolder.sendPipState(true)
            }
            val aspect = if (activeVideoIsPortrait) Rational(9, 16) else Rational(16, 9)
            val builder = PictureInPictureParams.Builder().setAspectRatio(aspect)
            enterPictureInPictureMode(builder.build())
        } catch (_: Exception) {
            if (manual) {
                Toast.makeText(this, "Could not enter Picture-in-Picture", Toast.LENGTH_SHORT).show()
            }
        }
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (store.autoPipEnabled && isMediaPlaying && !tabManager.activeTab.isHome) {
            triggerPictureInPicture(manual = false)
        }
    }

    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        val tab = tabManager.activeTab
        val vpParams = viewportContainer.layoutParams as? LinearLayout.LayoutParams
        if (isInPictureInPictureMode) {
            topUrlBar.visibility = View.GONE
            urlQuickActionsBar.visibility = View.GONE
            findInPageBar.visibility = View.GONE
            pageProgressBar.visibility = View.GONE
            bottomDockContainer.visibility = View.GONE
            vpParams?.bottomMargin = 0
            viewportContainer.layoutParams = vpParams

            when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> webViews[tab.id]?.let { wv ->
                    wv.evaluateJavascript(PIP_ENTER_JS, null)
                    if (isMediaPlaying) {
                        wv.onResume()
                        wv.resumeTimers()
                        wv.postDelayed({
                            if (isMediaPlaying && !isFinishing) {
                                wv.onResume()
                                wv.resumeTimers()
                                wv.evaluateJavascript(PRIMARY_MEDIA_PLAY_JS, null)
                            }
                        }, 350L)
                    }
                }
                EngineType.SHIELD_GECKO -> GeckoEngineHolder.sendPipState(true)
            }
        } else {
            if (!isFullscreenVideo) {
                bottomDockContainer.visibility = View.VISIBLE
                topUrlBar.visibility = if (tab.isHome) View.GONE else View.VISIBLE
                vpParams?.bottomMargin = (58 * resources.displayMetrics.density).toInt()
                viewportContainer.layoutParams = vpParams
            }
            updateProgressBar(tab)

            when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> webViews[tab.id]?.evaluateJavascript(PIP_EXIT_JS, null)
                EngineType.SHIELD_GECKO -> GeckoEngineHolder.sendPipState(false)
            }
        }
    }

    private fun handleIncomingIntent(intent: Intent?) {
        val dataUrl = intent?.dataString
        if (!dataUrl.isNullOrBlank() && (dataUrl.startsWith("http://") || dataUrl.startsWith("https://"))) {
            navigateActiveTab(dataUrl)
        }
    }

    private fun enqueueDownload(
        url: String,
        userAgent: String?,
        contentDisposition: String?,
        mimeType: String?,
        isPrivate: Boolean
    ) {
        val dl = PendingDownload(url, userAgent, contentDisposition, mimeType, isPrivate)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_EXTERNAL_STORAGE)
            != PackageManager.PERMISSION_GRANTED
        ) {
            pendingDownload = dl
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                REQ_STORAGE_PERMISSION
            )
            return
        }
        performDownloadEnqueue(dl, usePublicDir = true)
    }

    private fun performDownloadEnqueue(dl: PendingDownload, usePublicDir: Boolean) {
        try {
            val fileName = URLUtil.guessFileName(dl.url, dl.contentDisposition, dl.mimeType)
            val request = DownloadManager.Request(Uri.parse(dl.url)).apply {
                if (!dl.mimeType.isNullOrBlank()) setMimeType(dl.mimeType)
                if (!dl.userAgent.isNullOrBlank()) addRequestHeader("User-Agent", dl.userAgent)
                setTitle(fileName)
                setNotificationVisibility(
                    DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED
                )
                if (usePublicDir || Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, fileName)
                } else {
                    setDestinationInExternalFilesDir(
                        this@MainActivity,
                        Environment.DIRECTORY_DOWNLOADS,
                        fileName
                    )
                }
            }
            val dm = getSystemService(Context.DOWNLOAD_SERVICE) as? DownloadManager
            val enqueuedId = dm?.enqueue(request) ?: -1L
            if (!dl.isPrivate) {
                store.addDownload(fileName, dl.url, enqueuedId)
            }
            Toast.makeText(this, "Downloading $fileName", Toast.LENGTH_SHORT).show()
        } catch (_: Exception) {
            Toast.makeText(this, "Download failed", Toast.LENGTH_SHORT).show()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_STORAGE_PERMISSION) {
            val pending = pendingDownload ?: return
            pendingDownload = null
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            performDownloadEnqueue(pending, usePublicDir = granted)
        }
    }

    @Suppress("DEPRECATION")
    private fun applyWebViewNightMode(settings: WebSettings, enabled: Boolean) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                WebViewFeature.isFeatureSupported(WebViewFeature.ALGORITHMIC_DARKENING)
            ) {
                WebSettingsCompat.setAlgorithmicDarkeningAllowed(settings, enabled)
            } else if (WebViewFeature.isFeatureSupported(WebViewFeature.FORCE_DARK)) {
                WebSettingsCompat.setForceDark(
                    settings,
                    if (enabled) WebSettingsCompat.FORCE_DARK_ON else WebSettingsCompat.FORCE_DARK_OFF
                )
            }
        } catch (_: Exception) {
        }
    }

    private fun navigateActiveTab(rawInput: String) {
        val resolved = UrlSanitizer.normalizeInput(rawInput, store.httpsFirst, store.searchEngine)
        val tab = tabManager.activeTab
        tab.url = resolved
        if (resolved == UrlSanitizer.HOME_URL) {
            tab.title = if (tab.isPrivate) "Private Tab" else "Home"
            tab.isLoading = false
            tab.progress = 0
            destroyEnginesForTab(tab.id)
            renderActiveTab(animateDirection = 0)
            return
        }

        tab.title = UrlSanitizer.extractHost(resolved)
        tab.isLoading = true
        tab.progress = 15

        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> {
                destroyGeckoForTab(tab.id)
                val wv = getOrCreateWebView(tab)
                attachEngineView(wv)
                wv.onResume()
                wv.loadUrl(resolved)
            }
            EngineType.SHIELD_GECKO -> {
                destroyWebViewForTab(tab.id)
                val gv = getOrCreateGeckoView(tab)
                if (gv != null) {
                    attachEngineView(gv)
                    geckoSessions[tab.id]?.loadUri(resolved)
                } else if (tab.isPrivate) {
                    showBrowserErrorOverlay(
                        title = "Private Engine Unavailable",
                        detail = "Isolated Gecko engine could not start on this device."
                    )
                } else {
                    tab.engineType = EngineType.TURBO_CHROMIUM
                    val wv = getOrCreateWebView(tab)
                    attachEngineView(wv)
                    wv.onResume()
                    wv.loadUrl(resolved)
                }
            }
        }
        updateChromeForActiveTab()
    }

    private fun switchActiveTabEngine(targetEngine: EngineType) {
        val tab = tabManager.activeTab
        if (tab.engineType == targetEngine) return
        if (!tabManager.setActiveEngine(targetEngine)) {
            Toast.makeText(this, "Private tabs stay isolated in Shield Gecko", Toast.LENGTH_SHORT).show()
            return
        }

        if (tab.isHome) {
            updateChromeForActiveTab()
            Toast.makeText(
                this,
                if (targetEngine == EngineType.TURBO_CHROMIUM) "Turbo Chromium ready" else "Shield Gecko ready",
                Toast.LENGTH_SHORT
            ).show()
            return
        }

        val currentUrl = UrlSanitizer.sanitize(tab.url, store.httpsFirst)
        tab.url = currentUrl
        stopMediaPlaybackState()
        when (targetEngine) {
            EngineType.TURBO_CHROMIUM -> {
                destroyGeckoForTab(tab.id)
                val wv = getOrCreateWebView(tab)
                attachEngineView(wv)
                wv.onResume()
                wv.loadUrl(currentUrl)
                Toast.makeText(this, "Switched to Turbo Chromium", Toast.LENGTH_SHORT).show()
            }
            EngineType.SHIELD_GECKO -> {
                destroyWebViewForTab(tab.id)
                val gv = getOrCreateGeckoView(tab)
                if (gv != null) {
                    attachEngineView(gv)
                    geckoSessions[tab.id]?.loadUri(currentUrl)
                    Toast.makeText(this, "Switched to Shield Gecko", Toast.LENGTH_SHORT).show()
                } else {
                    tab.engineType = EngineType.TURBO_CHROMIUM
                    val wv = getOrCreateWebView(tab)
                    attachEngineView(wv)
                    wv.onResume()
                    wv.loadUrl(currentUrl)
                }
            }
        }
        updateChromeForActiveTab()
    }

    private fun applyDesktopModeToActiveTab(enabled: Boolean) {
        val tab = tabManager.activeTab
        tab.isDesktopMode = enabled
        if (tab.isHome) return

        when (tab.engineType) {
            EngineType.TURBO_CHROMIUM -> {
                webViews[tab.id]?.let { wv ->
                    wv.settings.userAgentString = if (enabled) {
                        DESKTOP_CHROME_UA
                    } else {
                        defaultWebViewUserAgent ?: WebSettings.getDefaultUserAgent(this)
                    }
                    wv.reload()
                }
            }
            EngineType.SHIELD_GECKO -> {
                geckoSessions[tab.id]?.let { session ->
                    if (enabled) {
                        session.settings.userAgentMode = GeckoSessionSettings.USER_AGENT_MODE_DESKTOP
                        session.settings.userAgentOverride = DESKTOP_FIREFOX_UA
                    } else {
                        session.settings.userAgentMode = GeckoSessionSettings.USER_AGENT_MODE_MOBILE
                        session.settings.userAgentOverride = null
                    }
                    session.reload()
                }
            }
        }
    }

    private fun animateViewportTransition(targetView: View, direction: Int) {
        targetView.animate().cancel()
        if (direction == 2) {
            val liftPx = 36f * resources.displayMetrics.density
            targetView.translationX = 0f
            targetView.translationY = liftPx
            targetView.scaleX = 0.90f
            targetView.scaleY = 0.90f
            targetView.alpha = 0f
            targetView.animate()
                .translationY(0f)
                .scaleX(1f)
                .scaleY(1f)
                .alpha(1f)
                .setDuration(240L)
                .setInterpolator(OvershootInterpolator(1.08f))
                .start()
            return
        }
        val shiftPx = direction * 40f * resources.displayMetrics.density
        targetView.translationY = 0f
        targetView.scaleX = 1f
        targetView.scaleY = 1f
        targetView.translationX = shiftPx
        targetView.alpha = 0.5f
        targetView.animate()
            .translationX(0f)
            .alpha(1f)
            .setDuration(150L)
            .setInterpolator(tabSlideInterpolator)
            .start()
    }

    private fun renderActiveTab(animateDirection: Int) {
        val tab = tabManager.activeTab
        if (previousRenderedTabId != tab.id) {
            lastFindQuery = ""
        }
        pauseInactiveTabMedia(previousRenderedTabId, tab.id)
        previousRenderedTabId = tab.id

        if (tab.isHome) {
            urlInput.clearFocus()
            homeSearchInput.clearFocus()
            hideKeyboard(urlInput)
            urlInput.setText("")

            topUrlBar.visibility = View.GONE
            urlQuickActionsBar.visibility = View.GONE
            findInPageBar.visibility = View.GONE
            engineHost.removeAllViews()
            swipeRefreshLayout.isRefreshing = false
            swipeRefreshLayout.visibility = View.GONE
            hideBrowserErrorOverlay()
            homeScreen.visibility = View.VISIBLE
            animateViewportTransition(homeScreen, animateDirection)
            playHomeEntranceChoreography()
        } else {
            topUrlBar.visibility = if (isInPictureInPictureMode || isFullscreenVideo) View.GONE else View.VISIBLE
            homeScreen.visibility = View.GONE
            swipeRefreshLayout.visibility = View.VISIBLE
            when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> {
                    val existing = webViews[tab.id]
                    val wv = existing ?: getOrCreateWebView(tab)
                    attachEngineView(wv)
                    wv.onResume()
                    if (existing == null) {
                        wv.loadUrl(UrlSanitizer.sanitize(tab.url, store.httpsFirst))
                    }
                }
                EngineType.SHIELD_GECKO -> {
                    val existing = geckoViews[tab.id]
                    val gv = existing ?: getOrCreateGeckoView(tab)
                    if (gv != null) {
                        attachEngineView(gv)
                        if (existing == null) {
                            geckoSessions[tab.id]?.loadUri(UrlSanitizer.sanitize(tab.url, store.httpsFirst))
                        }
                    } else if (tab.isPrivate) {
                        showBrowserErrorOverlay(
                            title = "Private Engine Unavailable",
                            detail = "Isolated Gecko engine could not start on this device."
                        )
                    } else {
                        tab.engineType = EngineType.TURBO_CHROMIUM
                        val wv = getOrCreateWebView(tab)
                        attachEngineView(wv)
                        wv.onResume()
                        wv.loadUrl(UrlSanitizer.sanitize(tab.url, store.httpsFirst))
                    }
                }
            }
            animateViewportTransition(engineHost, animateDirection)
        }
        updateChromeForActiveTab()
    }

    private fun attachEngineView(view: View) {
        homeScreen.visibility = View.GONE
        swipeRefreshLayout.visibility = View.VISIBLE
        if (engineHost.childCount == 1 && engineHost.getChildAt(0) === view) return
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
                    val cleaned = title
                        ?.replace(Regex("[\r\n\t\\p{Cntrl}]+"), " ")
                        ?.trim()
                        ?.take(120)
                        ?.takeIf { it.isNotBlank() }
                    val resolvedTitle = cleaned ?: tabManager.activeTab.title
                    onMediaPlaybackUpdated(playing, resolvedTitle, "KINETIC Turbo")
                }
            }
        }

        @JavascriptInterface
        fun onVideoDimensions(width: Int, height: Int) {
            if (width > 0 && height > 0 && tabManager.activeTab.id == tabId) {
                activeVideoIsPortrait = height > width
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

            override fun dispatchWindowVisibilityChanged(visibility: Int) {
                super.dispatchWindowVisibilityChanged(
                    if (isMediaPlaying && !isFinishing) View.VISIBLE else visibility
                )
            }

            override fun onVisibilityChanged(changedView: View, visibility: Int) {
                super.onVisibilityChanged(
                    changedView,
                    if (isMediaPlaying && !isFinishing) View.VISIBLE else visibility
                )
            }
        }.apply {
            setBackgroundColor(Color.parseColor("#06050C"))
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
                mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
                allowFileAccess = false
                cacheMode = if (tab.isPrivate) WebSettings.LOAD_NO_CACHE else WebSettings.LOAD_DEFAULT
                mediaPlaybackRequiresUserGesture = false
                setSupportMultipleWindows(false)
                if (tab.isDesktopMode) {
                    userAgentString = DESKTOP_CHROME_UA
                }
            }

            applyWebViewNightMode(settings, store.nightMode)
            if (store.fingerprintProtection &&
                WebViewFeature.isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT)
            ) {
                try {
                    WebViewCompat.addDocumentStartJavaScript(this, FINGERPRINT_SHIELD_JS, setOf("*"))
                } catch (_: Exception) {
                }
            }
            addJavascriptInterface(KineticMediaBridge(tab.id), "KineticMedia")

            setDownloadListener { url, userAgent, contentDisposition, mimeType, _ ->
                enqueueDownload(url, userAgent, contentDisposition, mimeType, tab.isPrivate)
            }

            setOnLongClickListener {
                val hit = hitTestResult
                val extra = hit.extra
                if (!extra.isNullOrBlank()) {
                    when (hit.type) {
                        WebView.HitTestResult.SRC_ANCHOR_TYPE,
                        WebView.HitTestResult.ANCHOR_TYPE -> {
                            showContextMenuSheet(linkUrl = extra, imageUrl = null)
                            true
                        }
                        WebView.HitTestResult.IMAGE_TYPE -> {
                            showContextMenuSheet(linkUrl = null, imageUrl = extra)
                            true
                        }
                        WebView.HitTestResult.SRC_IMAGE_ANCHOR_TYPE -> {
                            showContextMenuSheet(linkUrl = extra, imageUrl = extra)
                            true
                        }
                        else -> false
                    }
                } else {
                    false
                }
            }

            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(
                    view: WebView,
                    request: WebResourceRequest
                ): Boolean {
                    val raw = request.url?.toString() ?: return false
                    val sanitized = UrlSanitizer.sanitize(raw, store.httpsFirst)
                    if (sanitized != raw) {
                        view.loadUrl(sanitized)
                        return true
                    }
                    return false
                }

                override fun shouldInterceptRequest(
                    view: WebView,
                    request: WebResourceRequest
                ): WebResourceResponse? {
                    val reqUrl = request.url?.toString()
                    if (store.blockAdsAndTrackers && !request.isForMainFrame && AdBlockList.isBlocked(reqUrl)) {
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

                override fun onReceivedError(
                    view: WebView,
                    request: WebResourceRequest,
                    error: WebResourceError
                ) {
                    super.onReceivedError(view, request, error)
                    if (request.isForMainFrame && tabManager.activeTab.id == tab.id) {
                        swipeRefreshLayout.isRefreshing = false
                        val desc = error.description?.toString()?.takeIf { it.isNotBlank() }
                            ?: "Unable to reach ${UrlSanitizer.extractHost(request.url?.toString().orEmpty())}"
                        showBrowserErrorOverlay(
                            title = "Page Could Not Load",
                            detail = desc,
                            sslHandler = null
                        )
                    }
                }

                override fun onReceivedSslError(
                    view: WebView,
                    handler: SslErrorHandler,
                    error: SslError
                ) {
                    if (store.strictSsl) {
                        if (tabManager.activeTab.id == tab.id) {
                            swipeRefreshLayout.isRefreshing = false
                            showBrowserErrorOverlay(
                                title = "Insecure SSL Certificate Blocked",
                                detail = "Strict SSL Shield blocked ${UrlSanitizer.extractHost(error.url ?: tab.url)} because its security certificate could not be verified.",
                                sslHandler = handler
                            )
                        } else {
                            handler.cancel()
                        }
                    } else {
                        handler.proceed()
                    }
                }

                override fun onPageCommitVisible(view: WebView, url: String?) {
                    super.onPageCommitVisible(view, url)
                    if (tabManager.activeTab.id == tab.id) {
                        hideBrowserErrorOverlay()
                    }
                    if (store.fingerprintProtection) {
                        view.evaluateJavascript(FINGERPRINT_SHIELD_JS, null)
                    }
                    if (UrlSanitizer.isYouTubeUrl(url)) {
                        view.evaluateJavascript(YOUTUBE_BACKGROUND_AUDIO_JS, null)
                        if (store.youtubeAdSkipEnabled) {
                            view.evaluateJavascript(YOUTUBE_AD_SKIP_JS, null)
                        }
                    }
                }

                override fun onPageFinished(view: WebView, url: String?) {
                    super.onPageFinished(view, url)
                    if (!url.isNullOrBlank()) {
                        tab.url = url
                    }
                    tab.title = view.title?.takeIf { it.isNotBlank() } ?: UrlSanitizer.extractHost(tab.url)
                    tab.isLoading = false
                    tab.progress = 100
                    tab.canGoBack = view.canGoBack()
                    tab.canGoForward = view.canGoForward()

                    if (!tab.isPrivate) {
                        store.addHistory(tab.title, tab.url)
                    }

                    view.evaluateJavascript(TURBO_MEDIA_BRIDGE_JS, null)
                    if (store.fingerprintProtection) {
                        view.evaluateJavascript(FINGERPRINT_SHIELD_JS, null)
                    }
                    if (UrlSanitizer.isYouTubeUrl(url)) {
                        view.evaluateJavascript(YOUTUBE_BACKGROUND_AUDIO_JS, null)
                        if (store.youtubeAdSkipEnabled) {
                            view.evaluateJavascript(YOUTUBE_AD_SKIP_JS, null)
                        }
                    }
                    if (isInPictureInPictureMode) {
                        view.evaluateJavascript(PIP_ENTER_JS, null)
                    }

                    if (tabManager.activeTab.id == tab.id) {
                        swipeRefreshLayout.isRefreshing = false
                        updateChromeForActiveTab()
                    }
                }

                override fun doUpdateVisitedHistory(view: WebView, url: String?, isReload: Boolean) {
                    super.doUpdateVisitedHistory(view, url, isReload)
                    if (!url.isNullOrBlank() && url != "about:blank") {
                        tab.url = url
                        tab.canGoBack = view.canGoBack()
                        tab.canGoForward = view.canGoForward()
                        if (tabManager.activeTab.id == tab.id) {
                            updateChromeForActiveTab()
                        }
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

                override fun onShowCustomView(view: View?, callback: CustomViewCallback?) {
                    if (view == null) return
                    if (customView != null) {
                        callback?.onCustomViewHidden()
                        return
                    }
                    customView = view
                    customViewCallback = callback
                    fullscreenContainer.removeAllViews()
                    fullscreenContainer.addView(
                        view,
                        FrameLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT,
                            ViewGroup.LayoutParams.MATCH_PARENT
                        )
                    )
                    fullscreenContainer.visibility = View.VISIBLE
                    enterFullscreenChrome(activeVideoIsPortrait)
                }

                override fun onHideCustomView() {
                    exitFullscreenVideo()
                }
            }
        }

        // Global CookieManager stays enabled for normal Turbo tabs (Private tabs use isolated Gecko)
        CookieManager.getInstance().setAcceptCookie(true)
        CookieManager.getInstance().setAcceptThirdPartyCookies(webView, false)

        webViews[tab.id] = webView
        return webView
    }

    private fun getOrCreateGeckoView(tab: BrowserTab): GeckoView? {
        geckoViews[tab.id]?.let { return it }

        val runtime = runCatching {
            GeckoEngineHolder.getOrCreateRuntime(this, store.nightMode)
        }.getOrElse {
            Toast.makeText(
                this,
                "Shield Gecko unavailable — switched to Turbo Chromium",
                Toast.LENGTH_SHORT
            ).show()
            return null
        }
        GeckoEngineHolder.syncExtensionConfig(store.blockAdsAndTrackers, store.youtubeAdSkipEnabled)

        val sessionSettingsBuilder = GeckoSessionSettings.Builder()
            .useTrackingProtection(store.blockAdsAndTrackers)
            .usePrivateMode(tab.isPrivate)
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
                    if (!tab.isPrivate) {
                        store.addHistory(tab.title, url)
                    }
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
                val sanitized = UrlSanitizer.sanitize(request.uri, store.httpsFirst)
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
                session.loadUri(UrlSanitizer.sanitize(uri, store.httpsFirst))
                return null
            }

            override fun onLoadError(
                session: GeckoSession,
                uri: String?,
                error: WebRequestError
            ): GeckoResult<String>? {
                runOnUiThread {
                    if (tabManager.activeTab.id == tab.id) {
                        swipeRefreshLayout.isRefreshing = false
                        val isSec = error.category == WebRequestError.ERROR_CATEGORY_SECURITY
                        showBrowserErrorOverlay(
                            title = if (isSec) "Insecure SSL Certificate Blocked" else "Page Could Not Load",
                            detail = if (isSec) {
                                "Shield Gecko blocked ${UrlSanitizer.extractHost(uri.orEmpty())} due to an untrusted security certificate."
                            } else {
                                "Shield Gecko could not load ${UrlSanitizer.extractHost(uri.orEmpty())} (code ${error.code})."
                            },
                            sslHandler = null
                        )
                    }
                }
                return null
            }
        }

        session.progressDelegate = object : GeckoSession.ProgressDelegate {
            override fun onPageStart(session: GeckoSession, url: String) {
                tab.isLoading = true
                tab.progress = 15
                if (tabManager.activeTab.id == tab.id) {
                    hideBrowserErrorOverlay()
                    updateProgressBar(tab)
                }
            }

            override fun onPageStop(session: GeckoSession, success: Boolean) {
                tab.isLoading = false
                tab.progress = 100
                if (tabManager.activeTab.id == tab.id) {
                    swipeRefreshLayout.isRefreshing = false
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

            override fun onFullScreen(session: GeckoSession, fullScreen: Boolean) {
                runOnUiThread {
                    if (fullScreen) {
                        isGeckoFullscreen = true
                        enterFullscreenChrome(activeVideoIsPortrait)
                    } else if (isGeckoFullscreen) {
                        exitFullscreenVideo()
                    }
                }
            }

            override fun onContextMenu(
                session: GeckoSession,
                screenX: Int,
                screenY: Int,
                element: GeckoSession.ContentDelegate.ContextElement
            ) {
                val link = element.linkUri?.takeIf { it.isNotBlank() }
                val img = element.srcUri?.takeIf { it.isNotBlank() }
                if (link != null || img != null) {
                    runOnUiThread {
                        showContextMenuSheet(linkUrl = link, imageUrl = img)
                    }
                }
            }

            override fun onExternalResponse(session: GeckoSession, response: WebResponse) {
                runOnUiThread {
                    val contentDisp = response.headers["Content-Disposition"]
                        ?: response.headers["content-disposition"]
                    val mime = response.headers["Content-Type"]
                        ?: response.headers["content-type"]
                    enqueueDownload(
                        url = response.uri,
                        userAgent = null,
                        contentDisposition = contentDisp,
                        mimeType = mime,
                        isPrivate = tab.isPrivate
                    )
                }
            }
        }

        session.scrollDelegate = object : GeckoSession.ScrollDelegate {
            override fun onScrollChanged(session: GeckoSession, scrollX: Int, scrollY: Int) {
                if (tabManager.activeTab.id == tab.id) {
                    geckoScrollY = scrollY
                }
            }
        }

        session.contentBlockingDelegate = object : ContentBlocking.Delegate {
            override fun onContentBlocked(
                session: GeckoSession,
                event: ContentBlocking.BlockEvent
            ) {
                runOnUiThread {
                    recordGeckoBlockDedup(tab.id, event.uri)
                }
            }
        }

        session.mediaSessionDelegate = object : MediaSession.Delegate {
            override fun onActivated(session: GeckoSession, mediaSession: MediaSession) {
                geckoMediaSessions[tab.id] = mediaSession
            }

            override fun onDeactivated(session: GeckoSession, mediaSession: MediaSession) {
                if (geckoMediaSessions[tab.id] === mediaSession) {
                    geckoMediaSessions.remove(tab.id)
                    if (tabManager.activeTab.id == tab.id) {
                        stopMediaPlaybackState()
                    }
                }
            }

            override fun onMetadata(
                session: GeckoSession,
                mediaSession: MediaSession,
                meta: MediaSession.Metadata
            ) {
                geckoMediaSessions[tab.id] = mediaSession
                if (tabManager.activeTab.id != tab.id) return
                val title = meta.title?.takeIf { it.isNotBlank() } ?: tab.title
                val artist = meta.artist?.takeIf { it.isNotBlank() } ?: "KINETIC Shield"
                currentMediaTitle = title
                currentMediaSubtitle = artist
                if (isMediaPlaying) {
                    MediaPlaybackService.update(this@MainActivity, title, artist, true)
                }
            }

            override fun onPlay(session: GeckoSession, mediaSession: MediaSession) {
                geckoMediaSessions[tab.id] = mediaSession
                if (tabManager.activeTab.id == tab.id) {
                    onMediaPlaybackUpdated(true, currentMediaTitle.ifBlank { tab.title }, currentMediaSubtitle)
                }
            }

            override fun onPause(session: GeckoSession, mediaSession: MediaSession) {
                geckoMediaSessions[tab.id] = mediaSession
                if (tabManager.activeTab.id == tab.id) {
                    onMediaPlaybackUpdated(false, currentMediaTitle.ifBlank { tab.title }, currentMediaSubtitle)
                }
            }

            override fun onStop(session: GeckoSession, mediaSession: MediaSession) {
                if (geckoMediaSessions[tab.id] === mediaSession) {
                    geckoMediaSessions.remove(tab.id)
                    if (tabManager.activeTab.id == tab.id) {
                        stopMediaPlaybackState()
                    }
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
                    showKineticConfirmSheet(
                        title = "Media Permission",
                        message = "Allow $uri to access camera or microphone?",
                        confirmLabel = "Allow",
                        isDestructive = false,
                        onCancel = { callback.reject() }
                    ) {
                        callback.grant(videoSource, audioSource)
                    }
                }
            }
        }

        session.open(runtime)

        val geckoView = GeckoView(this).apply {
            setBackgroundColor(Color.parseColor("#06050C"))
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
        geckoMediaSessions.remove(tabId)
        geckoSessions.remove(tabId)?.let { session ->
            session.close()
        }
    }

    private fun destroyEnginesForTab(tabId: String) {
        if (tabManager.activeTab.id == tabId) {
            lastFindQuery = ""
        }
        destroyWebViewForTab(tabId)
        destroyGeckoForTab(tabId)
    }

    private fun updateChromeForActiveTab() {
        val tab = tabManager.activeTab

        topUrlBar.visibility = if (isInPictureInPictureMode || isFullscreenVideo || tab.isHome) {
            View.GONE
        } else {
            View.VISIBLE
        }

        if (!urlInput.hasFocus()) {
            urlInput.setText(if (tab.isHome) "" else formatDomainHighlightedUrl(tab.url))
        }

        lockIcon.setImageResource(if (tab.isPrivate) R.drawable.ic_private_mask else R.drawable.ic_lock)
        lockIcon.visibility = if (!tab.isHome) View.VISIBLE else View.GONE

        urlEngineIcon.setImageResource(
            if (tab.engineType == EngineType.TURBO_CHROMIUM) R.drawable.ic_bolt else R.drawable.ic_shield
        )

        tabCounterBtn.text = tabManager.tabs.size.toString()
        updateBlockedCounters()
        updateProgressBar(tab)
    }

    private fun updateBlockedCounters() {
        val tab = tabManager.activeTab
        val totalBlocked = tabManager.sessionBlockedCount
        homeShieldStatsText.text = "Kinetic Shield active  •  $totalBlocked blocked"
        urlBlockedCount.text = tab.blockedCount.toString()

        if (::telemetryBlockedCount.isInitialized) {
            if (totalBlocked != lastAnimatedBlockedCount) {
                ValueAnimator.ofInt(lastAnimatedBlockedCount, totalBlocked).apply {
                    duration = 380L
                    interpolator = FastOutSlowInInterpolator()
                    addUpdateListener { anim ->
                        telemetryBlockedCount.text = (anim.animatedValue as Int).toString()
                    }
                    start()
                }
                lastAnimatedBlockedCount = totalBlocked
            } else {
                telemetryBlockedCount.text = totalBlocked.toString()
            }
            telemetryShieldStatus.text = if (store.blockAdsAndTrackers) "Strict ETP + AdBlock" else "Shield paused"
            telemetryDataSaved.text = when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> "Turbo"
                EngineType.SHIELD_GECKO -> "Shield"
            }
            telemetryEngineStatus.text = when (tab.engineType) {
                EngineType.TURBO_CHROMIUM -> "Turbo Chromium"
                EngineType.SHIELD_GECKO -> "Shield Gecko"
            }
        }
    }

    private fun slideExperienceCapsule(
        capsule: FrameLayout,
        indicator: View,
        targetIndex: Int,
        onComplete: (() -> Unit)?
    ) {
        capsule.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
        val innerW = capsule.width - capsule.paddingStart - capsule.paddingEnd
        val segW = if (innerW > 0) innerW / 3f else indicator.width.toFloat()
        val targetStroke = if (targetIndex == 2) activeTheme.secondaryColor else activeTheme.accentColor
        indicator.background = KineticThemeManager.makeRoundedDrawable(
            this, activeTheme.cardColor, targetStroke, 22f, 1.5f
        )
        val targetX = segW * targetIndex
        var completed = false
        val slideAnim = SpringAnimation(indicator, DynamicAnimation.TRANSLATION_X, targetX).apply {
            spring.stiffness = SpringForce.STIFFNESS_MEDIUM
            spring.dampingRatio = SpringForce.DAMPING_RATIO_LOW_BOUNCE
            addEndListener { _, canceled, _, _ ->
                if (!canceled && !completed) {
                    completed = true
                    onComplete?.invoke()
                }
            }
        }
        slideAnim.start()
    }

    private fun playHomeEntranceChoreography() {
        if (!::homeHeroBlock.isInitialized) return
        val blocks = listOf(
            homeHeroBlock,
            homeExpCapsule,
            homeSearchPillContainer,
            speedDialContainer,
            homeTelemetryDashboard
        )
        val offsetPx = 24f * resources.displayMetrics.density
        blocks.forEachIndexed { idx, v ->
            v.animate().cancel()
            v.alpha = 0f
            v.translationY = offsetPx
            v.scaleX = 0.96f
            v.scaleY = 0.96f
            v.animate()
                .alpha(1f)
                .translationY(0f)
                .scaleX(1f)
                .scaleY(1f)
                .setStartDelay(idx * 45L)
                .setDuration(260L)
                .setInterpolator(FastOutSlowInInterpolator())
                .start()
        }
    }

    private fun startCenterOrbAmbientPulse() {
        centerOrbPulseAnimator?.cancel()
        val scaleX = PropertyValuesHolder.ofFloat(View.SCALE_X, 1.0f, 1.035f)
        val scaleY = PropertyValuesHolder.ofFloat(View.SCALE_Y, 1.0f, 1.035f)
        centerOrbPulseAnimator = ObjectAnimator.ofPropertyValuesHolder(dockCenterKBtn, scaleX, scaleY).apply {
            duration = 2400L
            repeatCount = ValueAnimator.INFINITE
            repeatMode = ValueAnimator.REVERSE
            interpolator = FastOutSlowInInterpolator()
            start()
        }
    }

    private fun updateProgressBar(tab: BrowserTab) {
        if (isInPictureInPictureMode || tab.isHome) {
            pageProgressBar.visibility = View.GONE
            return
        }
        if (tab.isLoading && tab.progress in 1..99) {
            pageProgressBar.visibility = View.VISIBLE
            pageProgressBar.progress = tab.progress
            urlReloadBtn.setImageResource(R.drawable.ic_close)
        } else {
            pageProgressBar.visibility = View.GONE
            pageProgressBar.progress = 0
            urlReloadBtn.setImageResource(R.drawable.ic_refresh)
        }
    }

    private fun playContainerStagger(
        container: ViewGroup,
        staggerMs: Long = 40L,
        liftDp: Float = 20f
    ) {
        val liftPx = liftDp * resources.displayMetrics.density
        val maxAnimated = minOf(container.childCount, 10)
        var animIdx = 0
        for (i in 0 until maxAnimated) {
            val child = container.getChildAt(i) ?: continue
            if (child.visibility != View.VISIBLE) continue
            child.animate().cancel()
            child.alpha = 0f
            child.translationY = liftPx
            child.animate()
                .alpha(1f)
                .translationY(0f)
                .setStartDelay(animIdx * staggerMs)
                .setDuration(220L)
                .setInterpolator(FastOutSlowInInterpolator())
                .start()
            animIdx++
        }
    }

    private fun showTabCarouselScreen() {
        val dialog = Dialog(this, R.style.KineticFullScreenDialog)
        val root = LayoutInflater.from(this).inflate(R.layout.dialog_tab_switcher, null)
        val header = root.findViewById<TextView>(R.id.tabSheetHeader)
        val groupBadge = root.findViewById<TextView>(R.id.tabGroupBadge)
        val closeSwitcher = root.findViewById<View>(R.id.tabSwitcherCloseBtn)
        val carousel = root.findViewById<LinearLayout>(R.id.tabCarouselContainer)
        val newTabPill = root.findViewById<View>(R.id.newTabPillBtn)
        val actionPrivate = root.findViewById<View>(R.id.actionPrivateBtn)
        val actionTurbo = root.findViewById<View>(R.id.actionTurboBtn)
        val actionShield = root.findViewById<View>(R.id.actionShieldBtn)
        val actionCloseAll = root.findViewById<View>(R.id.actionCloseAllBtn)

        attachSpringFeedback(groupBadge)
        attachSpringFeedback(newTabPill)
        attachSpringFeedback(actionPrivate)
        attachSpringFeedback(actionTurbo)
        attachSpringFeedback(actionShield)
        attachSpringFeedback(actionCloseAll)

        val filterModes = arrayOf("All", "Turbo", "Shield", "Private")
        var filterIndex = 0

        closeSwitcher.setOnClickListener { dialog.dismiss() }

        newTabPill.setOnClickListener {
            tabManager.createTab(
                url = UrlSanitizer.HOME_URL,
                engineType = getDefaultEngineType(),
                isPrivate = false
            )
            dialog.dismiss()
            renderActiveTab(animateDirection = 2)
        }

        actionPrivate.setOnClickListener {
            dialog.dismiss()
            showPrivateModeScreen()
        }

        actionTurbo.setOnClickListener {
            dialog.dismiss()
            switchActiveTabEngine(EngineType.TURBO_CHROMIUM)
        }

        actionShield.setOnClickListener {
            dialog.dismiss()
            switchActiveTabEngine(EngineType.SHIELD_GECKO)
        }

        actionCloseAll.setOnClickListener {
            confirmBurnSession {
                dialog.dismiss()
            }
        }

        fun populateCards() {
            carousel.removeAllViews()
            val mode = filterModes[filterIndex]
            groupBadge.text = if (mode == "All") "Group: All" else mode
            val matchingTabs = tabManager.tabs.withIndex().filter { (_, tab) ->
                when (mode) {
                    "Turbo" -> !tab.isPrivate && tab.engineType == EngineType.TURBO_CHROMIUM
                    "Shield" -> !tab.isPrivate && tab.engineType == EngineType.SHIELD_GECKO
                    "Private" -> tab.isPrivate
                    else -> true
                }
            }
            header.text = if (mode == "All") {
                "Tabs (${tabManager.tabs.size})"
            } else {
                "$mode (${matchingTabs.size}/${tabManager.tabs.size})"
            }
            val dp = resources.displayMetrics.density
            val gapPx = (10 * dp).toInt()
            val touchSlop = ViewConfiguration.get(this).scaledTouchSlop
            val dismissThreshold = 80f * dp

            matchingTabs.chunked(2).forEachIndexed { rowIdx, rowItems ->
                val row = LinearLayout(this).apply {
                    layoutParams = LinearLayout.LayoutParams(
                        ViewGroup.LayoutParams.MATCH_PARENT,
                        ViewGroup.LayoutParams.WRAP_CONTENT
                    ).apply {
                        if (rowIdx > 0) topMargin = gapPx
                    }
                    orientation = LinearLayout.HORIZONTAL
                }

                rowItems.forEachIndexed { colIdx, (index, tab) ->
                    val card = LayoutInflater.from(this).inflate(R.layout.item_tab_card, row, false)
                    card.layoutParams = LinearLayout.LayoutParams(0, (228 * dp).toInt(), 1f).apply {
                        if (colIdx == 0) marginEnd = gapPx / 2 else marginStart = gapPx / 2
                    }
                    val cardRoot = card.findViewById<LinearLayout>(R.id.tabCardRoot)
                    val engineIcon = card.findViewById<ImageView>(R.id.tabCardEngineIcon)
                    val engineLabel = card.findViewById<TextView>(R.id.tabCardEngineLabel)
                    val closeBtn = card.findViewById<View>(R.id.tabCardCloseBtn)
                    val centerIcon = card.findViewById<ImageView>(R.id.tabCardCenterIcon)
                    val centerWordmark = card.findViewById<TextView>(R.id.tabCardCenterWordmark)
                    val title = card.findViewById<TextView>(R.id.tabCardTitle)
                    val url = card.findViewById<TextView>(R.id.tabCardUrl)

                    val isSelected = index == tabManager.activeIndex
                    cardRoot.setBackgroundResource(
                        if (isSelected) R.drawable.bg_tab_card_active else R.drawable.bg_tab_card_inactive
                    )

                    val isTurbo = tab.engineType == EngineType.TURBO_CHROMIUM
                    engineIcon.setImageResource(
                        when {
                            tab.isPrivate -> R.drawable.ic_private_mask
                            isTurbo -> R.drawable.ic_bolt
                            else -> R.drawable.ic_shield
                        }
                    )
                    engineLabel.text = when {
                        tab.isPrivate -> "PRIVATE"
                        isTurbo -> "TURBO"
                        else -> "SHIELD"
                    }

                    centerIcon.setImageResource(if (tab.isPrivate) R.drawable.ic_private_hat else R.drawable.ic_kinetic_logo)
                    centerWordmark.text = if (tab.isHome) "KINETIC" else UrlSanitizer.extractHost(tab.url).uppercase()
                    title.text = tab.title
                    url.text = if (tab.isHome) "kinetic://home" else tab.url

                    val dismissCard = { directionX: Float ->
                        val targetX = directionX * 240f * dp
                        card.animate()
                            .translationX(targetX)
                            .alpha(0f)
                            .scaleX(0.90f)
                            .scaleY(0.90f)
                            .setDuration(180L)
                            .withEndAction {
                                destroyEnginesForTab(tab.id)
                                tabManager.closeTab(tab.id)
                                renderActiveTab(animateDirection = 0)
                                populateCards()
                            }
                            .start()
                    }

                    cardRoot.setOnClickListener {
                        tabManager.selectTab(index)
                        dialog.dismiss()
                        renderActiveTab(animateDirection = 0)
                    }

                    var downX = 0f
                    var downY = 0f
                    var draggingHorizontal = false
                    cardRoot.setOnTouchListener { v, event ->
                        when (event.actionMasked) {
                            MotionEvent.ACTION_DOWN -> {
                                downX = event.rawX
                                downY = event.rawY
                                draggingHorizontal = false
                                false
                            }
                            MotionEvent.ACTION_MOVE -> {
                                val dx = event.rawX - downX
                                val dy = event.rawY - downY
                                if (!draggingHorizontal && kotlin.math.abs(dx) > touchSlop &&
                                    kotlin.math.abs(dx) > kotlin.math.abs(dy) * 1.2f
                                ) {
                                    draggingHorizontal = true
                                    v.parent?.requestDisallowInterceptTouchEvent(true)
                                }
                                if (draggingHorizontal) {
                                    card.translationX = dx
                                    card.alpha = (1f - kotlin.math.abs(dx) / (dismissThreshold * 2.5f))
                                        .coerceIn(0.25f, 1f)
                                    true
                                } else {
                                    false
                                }
                            }
                            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                                if (draggingHorizontal) {
                                    val dx = card.translationX
                                    draggingHorizontal = false
                                    if (kotlin.math.abs(dx) >= dismissThreshold) {
                                        card.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
                                        dismissCard(if (dx < 0f) -1f else 1f)
                                    } else {
                                        card.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
                                        SpringAnimation(card, DynamicAnimation.TRANSLATION_X, 0f).apply {
                                            spring.stiffness = SpringForce.STIFFNESS_MEDIUM
                                            spring.dampingRatio = SpringForce.DAMPING_RATIO_LOW_BOUNCE
                                            start()
                                        }
                                        card.animate().alpha(1f).setDuration(140L).start()
                                    }
                                    true
                                } else {
                                    false
                                }
                            }
                            else -> false
                        }
                    }

                    closeBtn.setOnClickListener {
                        dismissCard(if (colIdx == 0) -1f else 1f)
                    }

                    val cardIndex = (rowIdx * 2 + colIdx).coerceAtMost(10)
                    card.alpha = 0f
                    card.translationY = 20f * dp
                    card.scaleX = 0.95f
                    card.scaleY = 0.95f
                    card.animate()
                        .alpha(1f)
                        .translationY(0f)
                        .scaleX(1f)
                        .scaleY(1f)
                        .setStartDelay(cardIndex * 35L)
                        .setDuration(220L)
                        .setInterpolator(FastOutSlowInInterpolator())
                        .start()

                    row.addView(card)
                }

                if (rowItems.size == 1) {
                    row.addView(View(this).apply {
                        layoutParams = LinearLayout.LayoutParams(0, 1, 1f).apply {
                            marginStart = gapPx / 2
                        }
                    })
                }
                carousel.addView(row)
            }
        }

        groupBadge.setOnClickListener {
            filterIndex = (filterIndex + 1) % filterModes.size
            populateCards()
        }

        applyThemeToDialogRoot(root, isBottomSheet = false)
        populateCards()
        dialog.setContentView(root)
        dialog.show()
    }

    private fun showMenuDrawer() {
        val dialog = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
        val view = LayoutInflater.from(this).inflate(R.layout.dialog_menu_drawer, null)
        val tab = tabManager.activeTab

        val menuExpCapsule = view.findViewById<FrameLayout>(R.id.menuExpCapsule)
        val menuExpIndicator = view.findViewById<View>(R.id.menuExpSlidingIndicator)
        menuExpCapsule.post {
            val innerW = menuExpCapsule.width - menuExpCapsule.paddingStart - menuExpCapsule.paddingEnd
            if (innerW > 0) {
                menuExpIndicator.layoutParams = menuExpIndicator.layoutParams.apply {
                    width = innerW / 3
                }
            }
        }
        view.findViewById<View>(R.id.expNormalMenu).setOnClickListener {
            slideExperienceCapsule(menuExpCapsule, menuExpIndicator, 0) {
                dialog.dismiss()
            }
        }
        view.findViewById<View>(R.id.expReelsMenu).setOnClickListener {
            slideExperienceCapsule(menuExpCapsule, menuExpIndicator, 1) {
                dialog.dismiss()
                openReelModeDialog()
            }
        }
        view.findViewById<View>(R.id.expAgentMenu).setOnClickListener {
            slideExperienceCapsule(menuExpCapsule, menuExpIndicator, 2) {
                dialog.dismiss()
                openAgentModeDialog()
            }
        }

        view.findViewById<View>(R.id.menuBookmarks).setOnClickListener {
            dialog.dismiss()
            showBookmarksDialog()
        }
        view.findViewById<View>(R.id.menuDownloads).setOnClickListener {
            dialog.dismiss()
            showDownloadsDialog()
        }
        view.findViewById<View>(R.id.menuHistory).setOnClickListener {
            dialog.dismiss()
            showHistoryDialog()
        }
        view.findViewById<View>(R.id.menuExtensions).setOnClickListener {
            dialog.dismiss()
            showExtensionsDialog()
        }
        view.findViewById<View>(R.id.menuSettings).setOnClickListener {
            dialog.dismiss()
            showSettingsScreen()
        }

        val nightSwitch = view.findViewById<SwitchCompat>(R.id.switchNightMode)
        nightSwitch.isChecked = store.nightMode
        nightSwitch.setOnCheckedChangeListener { _, isChecked ->
            store.nightMode = isChecked
            webViews.values.forEach { wv -> applyWebViewNightMode(wv.settings, isChecked) }
            GeckoEngineHolder.setNightMode(isChecked)
            Toast.makeText(this, if (isChecked) "Night Mode enabled" else "Night Mode disabled", Toast.LENGTH_SHORT).show()
        }

        val desktopSwitch = view.findViewById<SwitchCompat>(R.id.switchDesktopSite)
        desktopSwitch.isChecked = tab.isDesktopMode
        desktopSwitch.setOnCheckedChangeListener { _, isChecked ->
            applyDesktopModeToActiveTab(isChecked)
            dialog.dismiss()
        }

        view.findViewById<View>(R.id.menuReload).setOnClickListener {
            dialog.dismiss()
            reloadActiveTab()
        }

        view.findViewById<View>(R.id.menuReaderMode).setOnClickListener {
            dialog.dismiss()
            if (tab.isHome) {
                Toast.makeText(this, "Open an article to use Reader Mode", Toast.LENGTH_SHORT).show()
            } else {
                when (tab.engineType) {
                    EngineType.TURBO_CHROMIUM -> webViews[tab.id]?.evaluateJavascript(READER_MODE_JS, null)
                    EngineType.SHIELD_GECKO -> GeckoEngineHolder.toggleReaderMode()
                }
            }
        }

        view.findViewById<View>(R.id.menuPip).setOnClickListener {
            dialog.dismiss()
            triggerPictureInPicture(manual = true)
        }

        view.findViewById<View>(R.id.menuFindInPage).setOnClickListener {
            dialog.dismiss()
            if (!tab.isHome) {
                findInPageBar.visibility = View.VISIBLE
                findInput.requestFocus()
            } else {
                Toast.makeText(this, "Open a page to search text", Toast.LENGTH_SHORT).show()
            }
        }

        view.findViewById<View>(R.id.menuTranslate).setOnClickListener {
            dialog.dismiss()
            val translated = if (!tab.isHome) UrlSanitizer.buildTranslateUrl(tab.url) else null
            if (translated != null) {
                navigateActiveTab(translated)
            } else {
                Toast.makeText(this, "Open a public webpage to translate", Toast.LENGTH_SHORT).show()
            }
        }

        view.findViewById<View>(R.id.menuShare).setOnClickListener {
            dialog.dismiss()
            if (!tab.isHome) {
                val shareIntent = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_SUBJECT, tab.title)
                    putExtra(Intent.EXTRA_TEXT, tab.url)
                }
                startActivity(Intent.createChooser(shareIntent, "Share via KINETIC"))
            }
        }

        view.findViewById<View>(R.id.menuBurnSession).setOnClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
            dialog.dismiss()
            confirmBurnSession()
        }

        view.findViewById<View>(R.id.menuAboutCard).setOnClickListener {
            dialog.dismiss()
            Toast.makeText(this, "KINETIC v2.4.0 (Build 14) — ${activeTheme.label}", Toast.LENGTH_SHORT).show()
        }

        applyThemeToDialogRoot(view, isBottomSheet = true)
        view.findViewById<View>(R.id.menuAboutCard)?.background =
            KineticThemeManager.makeRoundedDrawable(this, activeTheme.cardColor, activeTheme.rimColor, 18f, 1f)
        dialog.setContentView(view)
        dialog.show()
    }

    private fun showManagerScreen(
        screenTitle: String,
        actionLabel: String?,
        emptyMessage: String,
        loadItems: () -> List<SavedEntry>,
        onActionClick: ((refresh: () -> Unit) -> Unit)?,
        onItemClick: (SavedEntry) -> Unit,
        onItemDelete: (SavedEntry) -> Unit
    ) {
        val dialog = Dialog(this, R.style.KineticFullScreenDialog)
        val root = LayoutInflater.from(this).inflate(R.layout.dialog_manager_screen, null)
        val backBtn = root.findViewById<View>(R.id.managerBackBtn)
        val titleTv = root.findViewById<TextView>(R.id.managerTitle)
        val actionBtn = root.findViewById<TextView>(R.id.managerActionBtn)
        val searchInput = root.findViewById<EditText>(R.id.managerSearchInput)
        val emptyTv = root.findViewById<TextView>(R.id.managerEmptyText)
        val listContainer = root.findViewById<LinearLayout>(R.id.managerListContainer)

        titleTv.text = screenTitle
        emptyTv.text = emptyMessage
        backBtn.setOnClickListener { dialog.dismiss() }

        val dateFmt = SimpleDateFormat("MMM d, HH:mm", Locale.getDefault())
        val dp = resources.displayMetrics.density

        fun renderList(query: String) {
            listContainer.removeAllViews()
            val q = query.trim().lowercase(Locale.US)
            val filtered = loadItems().filter {
                q.isEmpty() ||
                    it.title.lowercase(Locale.US).contains(q) ||
                    it.url.lowercase(Locale.US).contains(q)
            }
            emptyTv.visibility = if (filtered.isEmpty()) View.VISIBLE else View.GONE
            filtered.forEach { entry ->
                val row = LinearLayout(this).apply {
                    layoutParams = LinearLayout.LayoutParams(
                        ViewGroup.LayoutParams.MATCH_PARENT,
                        ViewGroup.LayoutParams.WRAP_CONTENT
                    ).apply { bottomMargin = (10 * dp).toInt() }
                    setBackgroundResource(R.drawable.bg_card_ultraviolet)
                    orientation = LinearLayout.HORIZONTAL
                    gravity = Gravity.CENTER_VERTICAL
                    setPadding((14 * dp).toInt(), (12 * dp).toInt(), (10 * dp).toInt(), (12 * dp).toInt())
                    isClickable = true
                    isFocusable = true
                }

                val textCol = LinearLayout(this).apply {
                    layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
                    orientation = LinearLayout.VERTICAL
                }
                val titleLine = TextView(this).apply {
                    text = entry.title.ifBlank { UrlSanitizer.extractHost(entry.url) }
                    textSize = 14f
                    maxLines = 1
                    ellipsize = android.text.TextUtils.TruncateAt.END
                    typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.BOLD)
                    setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
                }
                val urlLine = TextView(this).apply {
                    text = entry.url
                    textSize = 11f
                    maxLines = 1
                    ellipsize = android.text.TextUtils.TruncateAt.END
                    setTextColor(ContextCompat.getColor(this@MainActivity, R.color.muted_lavender))
                }
                val tsLine = TextView(this).apply {
                    text = if (entry.timestamp > 0L) dateFmt.format(Date(entry.timestamp)) else ""
                    textSize = 10f
                    setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ultraviolet_glow))
                }
                textCol.addView(titleLine)
                textCol.addView(urlLine)
                if (entry.timestamp > 0L) textCol.addView(tsLine)

                val delBtn = ImageView(this).apply {
                    layoutParams = LinearLayout.LayoutParams((34 * dp).toInt(), (34 * dp).toInt())
                    setPadding((8 * dp).toInt(), (8 * dp).toInt(), (8 * dp).toInt(), (8 * dp).toInt())
                    setImageResource(R.drawable.ic_close)
                    contentDescription = "Delete"
                    isClickable = true
                    isFocusable = true
                }

                row.addView(textCol)
                row.addView(delBtn)

                row.setOnClickListener {
                    dialog.dismiss()
                    onItemClick(entry)
                }
                delBtn.setOnClickListener {
                    onItemDelete(entry)
                    renderList(searchInput.text?.toString().orEmpty())
                }
                listContainer.addView(row)
            }
        }

        if (actionLabel != null && onActionClick != null) {
            actionBtn.text = actionLabel
            actionBtn.visibility = View.VISIBLE
            actionBtn.setOnClickListener {
                onActionClick { renderList(searchInput.text?.toString().orEmpty()) }
            }
        } else {
            actionBtn.visibility = View.GONE
        }

        searchInput.addTextChangedListener(object : TextWatcher {
            override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
            override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {
                renderList(s?.toString().orEmpty())
            }
            override fun afterTextChanged(s: Editable?) {}
        })

        applyThemeToDialogRoot(root, isBottomSheet = false)
        renderList("")
        dialog.setContentView(root)
        dialog.show()
        playContainerStagger(listContainer, staggerMs = 40L, liftDp = 20f)
    }

    private fun showBookmarksDialog() {
        val tab = tabManager.activeTab
        showManagerScreen(
            screenTitle = "Bookmarks",
            actionLabel = if (!tab.isHome) "Bookmark Current" else "Clear All",
            emptyMessage = "No saved bookmarks yet.",
            loadItems = { store.getBookmarks() },
            onActionClick = { refresh ->
                if (!tab.isHome) {
                    store.addBookmark(tab.title, tab.url)
                    Toast.makeText(this, "Bookmarked ${tab.title}", Toast.LENGTH_SHORT).show()
                    refresh()
                } else {
                    showKineticConfirmSheet(
                        title = "Clear All Bookmarks?",
                        message = "This will permanently remove all saved bookmarks.",
                        confirmLabel = "Clear All",
                        isDestructive = true
                    ) {
                        store.clearBookmarks()
                        Toast.makeText(this, "Bookmarks cleared", Toast.LENGTH_SHORT).show()
                        refresh()
                    }
                }
            },
            onItemClick = { navigateActiveTab(it.url) },
            onItemDelete = { store.removeBookmark(it.url) }
        )
    }

    private fun showHistoryDialog() {
        showManagerScreen(
            screenTitle = "History",
            actionLabel = "Clear All",
            emptyMessage = "No browsing history yet.",
            loadItems = { store.getHistory() },
            onActionClick = { refresh ->
                showKineticConfirmSheet(
                    title = "Clear Browsing History?",
                    message = "This will permanently delete your saved browsing history.",
                    confirmLabel = "Clear All",
                    isDestructive = true
                ) {
                    store.clearHistory()
                    Toast.makeText(this, "History cleared", Toast.LENGTH_SHORT).show()
                    refresh()
                }
            },
            onItemClick = { navigateActiveTab(it.url) },
            onItemDelete = { store.removeHistory(it.url) }
        )
    }

    private fun showDownloadsDialog() {
        showManagerScreen(
            screenTitle = "Downloads",
            actionLabel = "Open Folder",
            emptyMessage = "No downloads recorded yet.",
            loadItems = { store.getDownloads() },
            onActionClick = { _ ->
                try {
                    startActivity(Intent(DownloadManager.ACTION_VIEW_DOWNLOADS))
                } catch (_: Exception) {
                }
            },
            onItemClick = { entry ->
                val opened = try {
                    if (entry.downloadId > 0L) {
                        val dm = getSystemService(Context.DOWNLOAD_SERVICE) as? DownloadManager
                        val fileUri = dm?.getUriForDownloadedFile(entry.downloadId)
                        if (fileUri != null) {
                            val mime = dm?.getMimeTypeForDownloadedFile(entry.downloadId) ?: "*/*"
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(fileUri, mime)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            startActivity(intent)
                            true
                        } else {
                            false
                        }
                    } else {
                        false
                    }
                } catch (_: Exception) {
                    false
                }
                if (!opened) {
                    try {
                        startActivity(Intent(DownloadManager.ACTION_VIEW_DOWNLOADS))
                    } catch (_: Exception) {
                        Toast.makeText(this, "Open Android Downloads app to view file", Toast.LENGTH_SHORT).show()
                    }
                }
            },
            onItemDelete = { store.removeDownload(it.url, it.timestamp) }
        )
    }

    private fun showContextMenuSheet(linkUrl: String?, imageUrl: String?) {
        val dialog = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
        val dp = resources.displayMetrics.density
        val container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding((20 * dp).toInt(), (16 * dp).toInt(), (20 * dp).toInt(), (24 * dp).toInt())
        }
        val headerUrl = linkUrl ?: imageUrl ?: return
        val header = TextView(this).apply {
            text = headerUrl
            textSize = 12f
            maxLines = 2
            ellipsize = android.text.TextUtils.TruncateAt.END
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.muted_lavender))
            setPadding(0, 0, 0, (12 * dp).toInt())
        }
        container.addView(header)

        fun addAction(label: String, onClick: () -> Unit) {
            val tv = TextView(this).apply {
                layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    (46 * dp).toInt()
                )
                gravity = Gravity.CENTER_VERTICAL
                text = label
                textSize = 15f
                typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.NORMAL)
                setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
                isClickable = true
                isFocusable = true
            }
            tv.setOnClickListener {
                dialog.dismiss()
                onClick()
            }
            container.addView(tv)
        }

        if (!linkUrl.isNullOrBlank()) {
            addAction("Open in New Tab") {
                val safe = UrlSanitizer.sanitize(linkUrl, store.httpsFirst)
                tabManager.createTab(url = safe, engineType = getDefaultEngineType(), isPrivate = false)
                renderActiveTab(animateDirection = 2)
            }
            addAction("Open in Private Tab") {
                val safe = UrlSanitizer.sanitize(linkUrl, store.httpsFirst)
                tabManager.createTab(url = safe, engineType = EngineType.SHIELD_GECKO, isPrivate = true)
                renderActiveTab(animateDirection = 2)
            }
            addAction("Copy Link Address") {
                copyToClipboard("Link", linkUrl)
                Toast.makeText(this, "Link copied", Toast.LENGTH_SHORT).show()
            }
            addAction("Share Link") {
                shareText("Shared Link", linkUrl)
            }
        }
        if (!imageUrl.isNullOrBlank()) {
            addAction("Download Image") {
                enqueueDownload(imageUrl, null, null, "image/*", tabManager.activeTab.isPrivate)
            }
        }

        dialog.setContentView(container)
        dialog.show()
    }

    private fun showKineticConfirmSheet(
        title: String,
        message: String,
        confirmLabel: String,
        isDestructive: Boolean = false,
        onCancel: (() -> Unit)? = null,
        onConfirm: () -> Unit
    ) {
        val sheet = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
        val dp = resources.displayMetrics.density
        var acted = false
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding((20 * dp).toInt(), (18 * dp).toInt(), (20 * dp).toInt(), (24 * dp).toInt())
        }
        val titleTv = TextView(this).apply {
            text = title
            textSize = 18f
            typeface = Typeface.create("sans-serif-black", Typeface.BOLD)
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
        }
        val msgTv = TextView(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = (10 * dp).toInt() }
            text = message
            textSize = 14f
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.muted_lavender))
        }
        val btnRow = LinearLayout(this).apply {
            layoutParams = LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT
            ).apply { topMargin = (18 * dp).toInt() }
            orientation = LinearLayout.HORIZONTAL
        }
        val cancelBtn = TextView(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, (48 * dp).toInt(), 1f)
            gravity = Gravity.CENTER
            text = "Cancel"
            textSize = 14f
            typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
            background = KineticThemeManager.makeRoundedDrawable(
                this@MainActivity, activeTheme.cardColor, activeTheme.rimColor, 24f, 1f
            )
            isClickable = true
            isFocusable = true
        }
        val confirmStroke = if (isDestructive) ContextCompat.getColor(this, R.color.neon_magenta) else activeTheme.accentColor
        val confirmBtn = TextView(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, (48 * dp).toInt(), 1f).apply {
                marginStart = (10 * dp).toInt()
            }
            gravity = Gravity.CENTER
            text = confirmLabel
            textSize = 14f
            typeface = Typeface.create("sans-serif-black", Typeface.BOLD)
            setTextColor(if (isDestructive) ContextCompat.getColor(this@MainActivity, R.color.neon_magenta) else activeTheme.secondaryColor)
            background = KineticThemeManager.makeRoundedDrawable(
                this@MainActivity, activeTheme.cardColor, confirmStroke, 24f, 1.5f
            )
            isClickable = true
            isFocusable = true
        }
        attachSpringFeedback(cancelBtn)
        attachSpringFeedback(confirmBtn)
        cancelBtn.setOnClickListener {
            acted = true
            sheet.dismiss()
            onCancel?.invoke()
        }
        confirmBtn.setOnClickListener {
            acted = true
            sheet.dismiss()
            onConfirm()
        }
        sheet.setOnDismissListener {
            if (!acted) onCancel?.invoke()
        }
        btnRow.addView(cancelBtn)
        btnRow.addView(confirmBtn)
        root.addView(titleTv)
        root.addView(msgTv)
        root.addView(btnRow)
        sheet.setContentView(root)
        sheet.show()
    }

    private fun showKineticSingleChoiceSheet(
        title: String,
        options: Array<String>,
        selectedIndex: Int,
        onSelected: (Int) -> Unit
    ) {
        val sheet = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
        val dp = resources.displayMetrics.density
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding((20 * dp).toInt(), (18 * dp).toInt(), (20 * dp).toInt(), (24 * dp).toInt())
        }
        val titleTv = TextView(this).apply {
            text = title
            textSize = 18f
            typeface = Typeface.create("sans-serif-black", Typeface.BOLD)
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
            setPadding(0, 0, 0, (12 * dp).toInt())
        }
        root.addView(titleTv)
        options.forEachIndexed { idx, label ->
            val isSel = idx == selectedIndex
            val row = TextView(this).apply {
                layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    (50 * dp).toInt()
                ).apply { bottomMargin = (8 * dp).toInt() }
                gravity = Gravity.CENTER_VERTICAL
                setPadding((16 * dp).toInt(), 0, (16 * dp).toInt(), 0)
                text = if (isSel) "$label  •  Active" else label
                textSize = 14f
                typeface = Typeface.create("sans-serif-medium", if (isSel) Typeface.BOLD else Typeface.NORMAL)
                setTextColor(if (isSel) activeTheme.secondaryColor else ContextCompat.getColor(this@MainActivity, R.color.ice_white))
                background = KineticThemeManager.makeRoundedDrawable(
                    this@MainActivity,
                    activeTheme.cardColor,
                    if (isSel) activeTheme.accentColor else activeTheme.rimColor,
                    18f,
                    if (isSel) 1.5f else 1f
                )
                isClickable = true
                isFocusable = true
            }
            attachSpringFeedback(row)
            row.setOnClickListener {
                it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
                sheet.dismiss()
                onSelected(idx)
            }
            root.addView(row)
        }
        sheet.setContentView(root)
        sheet.show()
    }

    private fun showExtensionsDialog() {
        val sheet = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
        val dp = resources.displayMetrics.density
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding((20 * dp).toInt(), (18 * dp).toInt(), (20 * dp).toInt(), (24 * dp).toInt())
        }
        val titleTv = TextView(this).apply {
            text = "KINETIC Extensions"
            textSize = 18f
            typeface = Typeface.create("sans-serif-black", Typeface.BOLD)
            setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
            setPadding(0, 0, 0, (12 * dp).toInt())
        }
        root.addView(titleTv)

        fun addToggleRow(label: String, initial: Boolean, onToggle: (Boolean) -> Unit) {
            val row = LinearLayout(this).apply {
                layoutParams = LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT,
                    (54 * dp).toInt()
                ).apply { bottomMargin = (10 * dp).toInt() }
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                setPadding((16 * dp).toInt(), 0, (14 * dp).toInt(), 0)
                background = KineticThemeManager.makeRoundedDrawable(
                    this@MainActivity, activeTheme.cardColor, activeTheme.rimColor, 18f, 1f
                )
            }
            val tv = TextView(this).apply {
                layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
                text = label
                textSize = 14f
                typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
                setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
            }
            val sw = SwitchCompat(this).apply {
                isChecked = initial
                setOnCheckedChangeListener { _, checked -> onToggle(checked) }
            }
            row.addView(tv)
            row.addView(sw)
            root.addView(row)
        }

        addToggleRow("YouTube 0ms Ad-Skipper", store.youtubeAdSkipEnabled) { checked ->
            store.youtubeAdSkipEnabled = checked
            GeckoEngineHolder.syncExtensionConfig(store.blockAdsAndTrackers, store.youtubeAdSkipEnabled)
        }
        addToggleRow("Tracker Shield (AdBlock)", store.blockAdsAndTrackers) { checked ->
            store.blockAdsAndTrackers = checked
            GeckoEngineHolder.syncExtensionConfig(store.blockAdsAndTrackers, store.youtubeAdSkipEnabled)
        }

        sheet.setContentView(root)
        sheet.show()
    }

    private fun showSettingsScreen() {
        val dialog = Dialog(this, R.style.KineticFullScreenDialog)
        val root = LayoutInflater.from(this).inflate(R.layout.dialog_settings, null)

        root.findViewById<View>(R.id.settingsBackBtn).setOnClickListener { dialog.dismiss() }
        root.findViewById<TextView>(R.id.settingsShieldCount).text =
            "On  •  ${tabManager.sessionBlockedCount} blocked"

        val swAdBlock = root.findViewById<SwitchCompat>(R.id.switchAdBlock)
        swAdBlock.isChecked = store.blockAdsAndTrackers
        swAdBlock.setOnCheckedChangeListener { _, isChecked ->
            store.blockAdsAndTrackers = isChecked
            GeckoEngineHolder.syncExtensionConfig(isChecked, store.youtubeAdSkipEnabled)
        }

        val swHttps = root.findViewById<SwitchCompat>(R.id.switchHttpsFirst)
        swHttps.isChecked = store.httpsFirst
        swHttps.setOnCheckedChangeListener { _, isChecked ->
            store.httpsFirst = isChecked
        }

        val swStrictSsl = root.findViewById<SwitchCompat>(R.id.switchStrictSsl)
        swStrictSsl.isChecked = store.strictSsl
        swStrictSsl.setOnCheckedChangeListener { _, isChecked ->
            store.strictSsl = isChecked
        }

        val swFingerprint = root.findViewById<SwitchCompat>(R.id.switchFingerprint)
        swFingerprint.isChecked = store.fingerprintProtection
        swFingerprint.setOnCheckedChangeListener { _, isChecked ->
            store.fingerprintProtection = isChecked
        }

        val themeValueTv = root.findViewById<TextView>(R.id.settingThemeValue)
        val themeLabels = KineticThemeManager.themes.map { it.label }.toTypedArray()
        val updateThemeLabel = {
            val resolved = KineticThemeManager.resolve(store.themeId)
            themeValueTv.text = resolved.label
            themeValueTv.setTextColor(resolved.accentColor)
        }
        updateThemeLabel()
        root.findViewById<View>(R.id.settingThemeRow).setOnClickListener {
            val curIdx = KineticThemeManager.themes.indexOfFirst { it.id == store.themeId }.coerceAtLeast(0)
            showKineticSingleChoiceSheet("Choose KINETIC Theme", themeLabels, curIdx) { which ->
                store.themeId = KineticThemeManager.themes[which].id
                applyActiveTheme()
                updateThemeLabel()
                renderSpeedDialShortcuts()
                Toast.makeText(this, "Theme: ${KineticThemeManager.themes[which].label}", Toast.LENGTH_SHORT).show()
            }
        }

        val searchKeys = arrayOf("google", "brave", "duckduckgo", "startpage")
        val searchLabels = arrayOf("Google", "Brave Search", "DuckDuckGo", "Startpage")
        val searchValueTv = root.findViewById<TextView>(R.id.settingSearchEngineValue)
        val updateSearchLabel = {
            val idx = searchKeys.indexOf(store.searchEngine).coerceAtLeast(0)
            searchValueTv.text = searchLabels[idx]
        }
        updateSearchLabel()
        root.findViewById<View>(R.id.settingSearchEngineRow).setOnClickListener {
            val currentIdx = searchKeys.indexOf(store.searchEngine).coerceAtLeast(0)
            showKineticSingleChoiceSheet("Search Engine", searchLabels, currentIdx) { which ->
                store.searchEngine = searchKeys[which]
                updateSearchLabel()
            }
        }

        val engineValueTv = root.findViewById<TextView>(R.id.settingDefaultEngineValue)
        val updateEngineLabel = {
            engineValueTv.text = if (store.defaultEngine == "shield") "Shield Gecko" else "Turbo Chromium"
        }
        updateEngineLabel()
        root.findViewById<View>(R.id.settingDefaultEngineRow).setOnClickListener {
            val opts = arrayOf("Turbo Chromium", "Shield Gecko")
            val cur = if (store.defaultEngine == "shield") 1 else 0
            showKineticSingleChoiceSheet("Default Engine for New Tabs", opts, cur) { which ->
                store.defaultEngine = if (which == 1) "shield" else "turbo"
                updateEngineLabel()
            }
        }

        val swAutoPip = root.findViewById<SwitchCompat>(R.id.switchAutoPip)
        swAutoPip.isChecked = store.autoPipEnabled
        swAutoPip.setOnCheckedChangeListener { _, isChecked ->
            store.autoPipEnabled = isChecked
        }

        root.findViewById<View>(R.id.settingClearCacheRow).setOnClickListener {
            try {
                webViews.values.firstOrNull()?.clearCache(true) ?: WebView(this).apply {
                    clearCache(true)
                    destroy()
                }
                GeckoEngineHolder.clearCacheIfInitialized()
                Toast.makeText(this, "HTTP cache cleared", Toast.LENGTH_SHORT).show()
            } catch (_: Exception) {
            }
        }

        root.findViewById<View>(R.id.settingClearCookiesRow).setOnClickListener {
            showKineticConfirmSheet(
                title = "Clear All Cookies?",
                message = "This will sign you out of websites across Turbo Chromium and Shield Gecko.",
                confirmLabel = "Clear Cookies",
                isDestructive = true
            ) {
                try {
                    CookieManager.getInstance().removeAllCookies(null)
                    CookieManager.getInstance().flush()
                    GeckoEngineHolder.clearCookiesIfInitialized()
                    Toast.makeText(this, "Cookies cleared", Toast.LENGTH_SHORT).show()
                } catch (_: Exception) {
                }
            }
        }

        root.findViewById<View>(R.id.settingClearHistoryRow).setOnClickListener {
            showKineticConfirmSheet(
                title = "Clear Browsing History?",
                message = "This will permanently delete all saved browsing history.",
                confirmLabel = "Clear History",
                isDestructive = true
            ) {
                store.clearHistory()
                Toast.makeText(this, "History cleared", Toast.LENGTH_SHORT).show()
            }
        }

        applyThemeToDialogRoot(root, isBottomSheet = false)
        root.findViewById<View>(R.id.settingThemeRow)?.background =
            KineticThemeManager.makeRoundedDrawable(this, activeTheme.cardColor, activeTheme.rimColor, 18f, 1f)
        dialog.setContentView(root)
        dialog.show()
        val settingsScroll = (root as? ViewGroup)?.getChildAt(1) as? ScrollView
        (settingsScroll?.getChildAt(0) as? ViewGroup)?.let {
            playContainerStagger(it, staggerMs = 40L, liftDp = 20f)
        }
    }

    private fun showPrivateModeScreen() {
        val dialog = Dialog(this, R.style.KineticFullScreenDialog)
        val root = LayoutInflater.from(this).inflate(R.layout.dialog_private_mode, null)

        root.findViewById<View>(R.id.privateCloseBtn).setOnClickListener { dialog.dismiss() }
        val enterBtn = root.findViewById<View>(R.id.enterPrivateModeBtn)
        attachSpringFeedback(enterBtn)
        enterBtn.setOnClickListener {
            // Private Tabs always run in isolated Shield Gecko (usePrivateMode = true)
            tabManager.createTab(
                url = UrlSanitizer.HOME_URL,
                engineType = EngineType.SHIELD_GECKO,
                isPrivate = true
            )
            dialog.dismiss()
            renderActiveTab(animateDirection = 2)
            Toast.makeText(this, "Isolated Private Mode active (Shield Gecko)", Toast.LENGTH_SHORT).show()
        }

        dialog.setContentView(root)
        dialog.show()
    }

    private fun confirmBurnSession(onConfirmed: (() -> Unit)? = null) {
        showKineticConfirmSheet(
            title = "Burn Session?",
            message = "This will close all tabs and wipe all cookies, cache, and storage across both engines.",
            confirmLabel = "Burn Now",
            isDestructive = true
        ) {
            onConfirmed?.invoke()
            executeBurnWipe()
        }
    }

    private fun executeBurnWipe() {
        hideKeyboard(urlInput)
        urlInput.clearFocus()
        homeSearchInput.clearFocus()

        viewportContainer.animate()
            .scaleX(0.92f)
            .scaleY(0.92f)
            .alpha(0.15f)
            .setDuration(180L)
            .withEndAction {
                stopMediaPlaybackState()

                val removedTabIds = tabManager.resetAllForBurn()
                removedTabIds.forEach { destroyEnginesForTab(it) }
                webViews.keys.toList().forEach { destroyWebViewForTab(it) }
                geckoViews.keys.toList().forEach { destroyGeckoForTab(it) }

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

                if (GeckoEngineHolder.isInitialized) {
                    GeckoEngineHolder.clearStorageIfInitialized()
                }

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
        val crashLog = KineticApplication.consumeCrashLog(this) ?: return
        showKineticConfirmSheet(
            title = "KINETIC Recovered From Crash",
            message = crashLog.take(1200),
            confirmLabel = "Copy Log",
            isDestructive = false
        ) {
            val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
            clipboard?.setPrimaryClip(ClipData.newPlainText("KINETIC Crash Log", crashLog))
            Toast.makeText(this, "Crash log copied", Toast.LENGTH_SHORT).show()
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun openReelModeDialog() {
        activeReelDialog?.dismiss()
        val dialog = Dialog(this, R.style.KineticFullScreenDialog)
        val view = LayoutInflater.from(this).inflate(R.layout.dialog_reel_mode, null)
        dialog.setContentView(view)
        activeReelDialog = dialog

        val zenBtn = view.findViewById<TextView>(R.id.reelZenBtn)
        val speedBtn = view.findViewById<TextView>(R.id.reelSpeedBtn)
        val muteBtn = view.findViewById<TextView>(R.id.reelMuteBtn)
        val shareBtn = view.findViewById<View>(R.id.reelShareBtn)
        val exitBtn = view.findViewById<View>(R.id.reelExitBtn)
        val progressBar = view.findViewById<ProgressBar>(R.id.reelProgressBar)
        val webContainer = view.findViewById<FrameLayout>(R.id.reelWebContainer)
        val tabReels = view.findViewById<View>(R.id.reelTabReels)
        val tabInbox = view.findViewById<View>(R.id.reelTabInbox)
        val tabReelsLabel = view.findViewById<TextView>(R.id.reelTabReelsLabel)
        val tabInboxLabel = view.findViewById<TextView>(R.id.reelTabInboxLabel)

        attachSpringFeedback(zenBtn)
        attachSpringFeedback(speedBtn)
        attachSpringFeedback(muteBtn)
        attachSpringFeedback(shareBtn)
        attachSpringFeedback(exitBtn)
        attachSpringFeedback(tabReels)
        attachSpringFeedback(tabInbox)

        var currentReelUrl = "https://www.instagram.com/reels/"
        var zenEnabled = false
        val speedSteps = floatArrayOf(1.0f, 1.25f, 1.5f, 2.0f)
        var speedIdx = 0
        var isMuted = false

        lateinit var reelWebView: WebView

        fun applyReelPlaybackState() {
            val rate = speedSteps[speedIdx]
            val js = "(function(){" +
                "window.__kineticReelRate=$rate;window.__kineticReelMuted=$isMuted;window.__kineticReelZen=$zenEnabled;" +
                "document.querySelectorAll('video').forEach(function(v){v.playbackRate=$rate;v.muted=$isMuted;});" +
                "var zs=document.getElementById('kinetic-reel-zen-css');" +
                "if($zenEnabled){if(!zs){zs=document.createElement('style');zs.id='kinetic-reel-zen-css';" +
                "zs.textContent='section main div[role=\"button\"] span,article ul,footer,header,div[role=\"complementary\"]{opacity:0.08!important;transition:opacity .2s!important;}';" +
                "document.head&&document.head.appendChild(zs);}}else if(zs){zs.remove();}" +
                "})();"
            reelWebView.evaluateJavascript(js, null)
        }

        reelWebView = WebView(this).apply {
            setBackgroundColor(activeTheme.canvasColor)
            setLayerType(View.LAYER_TYPE_HARDWARE, null)
            settings.apply {
                javaScriptEnabled = true
                domStorageEnabled = true
                useWideViewPort = true
                loadWithOverviewMode = true
                mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
                allowFileAccess = false
                cacheMode = WebSettings.LOAD_DEFAULT
                mediaPlaybackRequiresUserGesture = false
            }
            CookieManager.getInstance().setAcceptCookie(true)
            CookieManager.getInstance().setAcceptThirdPartyCookies(this, false)
            webChromeClient = object : WebChromeClient() {
                override fun onProgressChanged(v: WebView?, newProgress: Int) {
                    progressBar.progress = newProgress
                    progressBar.visibility = if (newProgress in 1..99) View.VISIBLE else View.GONE
                }
            }
            webViewClient = object : WebViewClient() {
                override fun shouldInterceptRequest(
                    v: WebView,
                    request: WebResourceRequest
                ): WebResourceResponse? {
                    val reqUrl = request.url?.toString()
                    if (store.blockAdsAndTrackers && !request.isForMainFrame && AdBlockList.isBlocked(reqUrl)) {
                        return WebResourceResponse("text/plain", "utf-8", ByteArrayInputStream(ByteArray(0)))
                    }
                    return super.shouldInterceptRequest(v, request)
                }

                override fun onPageCommitVisible(v: WebView, url: String?) {
                    super.onPageCommitVisible(v, url)
                    if (!url.isNullOrBlank()) currentReelUrl = url
                    v.evaluateJavascript(REELS_MODE_SKIN_JS, null)
                    applyReelPlaybackState()
                }

                override fun onPageFinished(v: WebView, url: String?) {
                    super.onPageFinished(v, url)
                    if (!url.isNullOrBlank()) currentReelUrl = url
                    v.evaluateJavascript(REELS_MODE_SKIN_JS, null)
                    applyReelPlaybackState()
                }
            }
        }

        webContainer.addView(
            reelWebView,
            FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        )

        zenBtn.setOnClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
            zenEnabled = !zenEnabled
            zenBtn.setBackgroundResource(
                if (zenEnabled) R.drawable.bg_agent_pill_active else R.drawable.bg_exp_pill_inactive
            )
            zenBtn.setTextColor(
                if (zenEnabled) activeTheme.secondaryColor else ContextCompat.getColor(this, R.color.ice_white)
            )
            applyReelPlaybackState()
        }

        speedBtn.setOnClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
            speedIdx = (speedIdx + 1) % speedSteps.size
            val rate = speedSteps[speedIdx]
            speedBtn.text = if (rate == 1.0f) "1.0x" else if (rate == 2.0f) "2.0x" else "${rate}x"
            applyReelPlaybackState()
        }

        muteBtn.setOnClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
            isMuted = !isMuted
            muteBtn.text = if (isMuted) "Muted" else "Sound"
            muteBtn.setTextColor(
                if (isMuted) ContextCompat.getColor(this, R.color.neon_magenta) else activeTheme.secondaryColor
            )
            applyReelPlaybackState()
        }

        fun setActiveReelTab(isReels: Boolean) {
            tabReels.setBackgroundResource(
                if (isReels) R.drawable.bg_exp_pill_active else R.drawable.bg_exp_pill_inactive
            )
            tabInbox.setBackgroundResource(
                if (!isReels) R.drawable.bg_exp_pill_active else R.drawable.bg_exp_pill_inactive
            )
            tabReelsLabel.setTextColor(
                ContextCompat.getColor(
                    this,
                    if (isReels) R.color.ice_white else R.color.muted_lavender
                )
            )
            tabInboxLabel.setTextColor(
                ContextCompat.getColor(
                    this,
                    if (!isReels) R.color.ice_white else R.color.muted_lavender
                )
            )
        }

        tabReels.setOnClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
            setActiveReelTab(true)
            reelWebView.loadUrl("https://www.instagram.com/reels/")
        }

        tabInbox.setOnClickListener {
            it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
            setActiveReelTab(false)
            reelWebView.loadUrl("https://www.instagram.com/direct/inbox/")
        }

        shareBtn.setOnClickListener {
            val cleanUrl = UrlSanitizer.sanitize(reelWebView.url ?: currentReelUrl, true)
            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, cleanUrl)
            }
            startActivity(Intent.createChooser(shareIntent, "Share Clean Reel"))
        }

        exitBtn.setOnClickListener { dialog.dismiss() }

        dialog.setOnKeyListener { _, keyCode, event ->
            if (keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP) {
                if (reelWebView.canGoBack()) {
                    reelWebView.goBack()
                    true
                } else {
                    dialog.dismiss()
                    true
                }
            } else {
                false
            }
        }

        dialog.setOnDismissListener {
            try {
                reelWebView.stopLoading()
                reelWebView.onPause()
                webContainer.removeView(reelWebView)
                reelWebView.destroy()
            } catch (_: Exception) {
            }
            if (activeReelDialog === dialog) activeReelDialog = null
            if (::homeExpCapsule.isInitialized) {
                slideExperienceCapsule(homeExpCapsule, expSlidingIndicator, 0, null)
            }
        }

        reelWebView.loadUrl("https://www.instagram.com/reels/")
        dialog.show()
        (view as? ViewGroup)?.let { playContainerStagger(it, staggerMs = 40L, liftDp = 20f) }
    }

    private fun buildLocalExtractiveTldr(title: String, rawText: String): String {
        val cleaned = rawText.replace(Regex("\\s+"), " ").trim()
        if (cleaned.isBlank()) return "No readable article text found on this page."
        val words = cleaned.split(" ").filter { it.isNotBlank() }
        val wordCount = words.size
        val readMins = ((wordCount + 199) / 200).coerceAtLeast(1)
        val sentences = cleaned.split(Regex("(?<=[.!?])\\s+"))
            .map { it.trim() }
            .filter { it.length in 35..320 }
        val topSentences = if (sentences.size <= 4) {
            sentences
        } else {
            sentences.mapIndexed { idx, s ->
                val bonus = if (idx < 3) 20 else 0
                val score = s.length.coerceAtMost(180) + bonus
                Triple(idx, score, s)
            }.sortedByDescending { it.second }
                .take(4)
                .sortedBy { it.first }
                .map { it.third }
        }
        return buildString {
            if (title.isNotBlank()) append(title).append("\n")
            append("$wordCount words  •  ~$readMins min read\n\n")
            if (topSentences.isEmpty()) {
                append(cleaned.take(420))
            } else {
                topSentences.forEachIndexed { i, s ->
                    append("${i + 1}. $s")
                    if (i < topSentences.lastIndex) append("\n\n")
                }
            }
        }
    }

    private fun openAgentModeDialog() {
        destroyAgentSession(showToast = false)
        val runtime = runCatching {
            GeckoEngineHolder.getOrCreateRuntime(this, store.nightMode)
        }.getOrElse {
            Toast.makeText(
                this,
                "Agent Mode unavailable (GeckoView init failed) — staying in Turbo Chromium",
                Toast.LENGTH_SHORT
            ).show()
            if (::homeExpCapsule.isInitialized) {
                slideExperienceCapsule(homeExpCapsule, expSlidingIndicator, 0, null)
            }
            return
        }

        val dialog = Dialog(this, R.style.KineticFullScreenDialog)
        val view = LayoutInflater.from(this).inflate(R.layout.dialog_agent_mode, null)
        dialog.setContentView(view)
        activeAgentDialog = dialog

        val copilotBtn = view.findViewById<TextView>(R.id.agentCopilotBtn)
        val exitBtn = view.findViewById<View>(R.id.agentExitBtn)
        val urlInput = view.findViewById<EditText>(R.id.agentUrlInput)
        val goBtn = view.findViewById<View>(R.id.agentGoBtn)
        val progressBar = view.findViewById<ProgressBar>(R.id.agentProgressBar)
        val geckoContainer = view.findViewById<FrameLayout>(R.id.agentGeckoContainer)
        val homeHub = view.findViewById<ScrollView>(R.id.agentHomeHub)
        val homeHubContent = view.findViewById<LinearLayout>(R.id.agentHomeHubContent)
        val missionBrave = view.findViewById<View>(R.id.agentMissionBrave)
        val missionSummarize = view.findViewById<View>(R.id.agentMissionSummarize)
        val missionCleanLinks = view.findViewById<View>(R.id.agentMissionCleanLinks)
        val missionStartpage = view.findViewById<View>(R.id.agentMissionStartpage)

        attachSpringFeedback(copilotBtn)
        attachSpringFeedback(exitBtn)
        attachSpringFeedback(goBtn)
        attachSpringFeedback(missionBrave)
        attachSpringFeedback(missionSummarize)
        attachSpringFeedback(missionCleanLinks)
        attachSpringFeedback(missionStartpage)

        urlInput.setOnFocusChangeListener { v, hasFocus ->
            v.background = KineticThemeManager.makeRoundedDrawable(
                this,
                if (hasFocus) activeTheme.elevatedColor else activeTheme.cardColor,
                if (hasFocus) activeTheme.accentColor else activeTheme.rimColor,
                24f,
                if (hasFocus) 1.5f else 1f
            )
        }

        var agentCanGoBack = false
        var pendingAction: String? = null
        var pendingQuestion: String = ""
        var isSpeaking = false
        val ttsSpeedSteps = floatArrayOf(1.0f, 1.5f, 2.0f)
        var ttsSpeedIdx = 0
        var lastAnswerText = "Load a page to run offline Local TL;DR, Clean Links, TTS Audio, or Gemini Q&A."
        var activeCopilotSheet: BottomSheetDialog? = null
        var sheetAnswerText: TextView? = null
        var sheetReadAloudLabel: TextView? = null
        var sheetTtsSpeedBtn: TextView? = null
        var sheetLinksContainer: LinearLayout? = null
        var sheetQuestionInput: EditText? = null
        var sheetApiKeyInput: EditText? = null

        val extractTimeoutHandler = Handler(Looper.getMainLooper())
        val extractTimeoutRunnable = Runnable {
            if (pendingAction != null) {
                pendingAction = null
                if (agentExtractedText.isNotBlank()) {
                    sheetAnswerText?.text = "Extraction timed out; using cached page text."
                } else {
                    lastAnswerText = "Extraction timed out (6s). Wait for the page to finish loading and try again."
                    sheetAnswerText?.text = lastAnswerText
                }
            }
        }

        fun requestExtractWithTimeout() {
            extractTimeoutHandler.removeCallbacks(extractTimeoutRunnable)
            extractTimeoutHandler.postDelayed(extractTimeoutRunnable, 6000L)
            GeckoEngineHolder.requestAgentExtract()
        }

        val sessionSettings = GeckoSessionSettings.Builder()
            .usePrivateMode(true)
            .useTrackingProtection(true)
            .build()
        val agentSession = GeckoSession(sessionSettings)
        val agentGeckoView = GeckoView(this)
        activeAgentSession = agentSession
        activeAgentGeckoView = agentGeckoView

        fun updateAnswerOutput(msg: String) {
            lastAnswerText = msg
            sheetAnswerText?.text = msg
        }

        fun showAgentBrowserSurface() {
            if (homeHub.visibility == View.VISIBLE) homeHub.visibility = View.GONE
            if (geckoContainer.visibility != View.VISIBLE) geckoContainer.visibility = View.VISIBLE
        }

        fun showAgentHomeHub() {
            geckoContainer.visibility = View.GONE
            homeHub.visibility = View.VISIBLE
            urlInput.setText("")
            playContainerStagger(homeHubContent, staggerMs = 40L, liftDp = 20f)
        }

        fun navigateAgent(raw: String) {
            val target = UrlSanitizer.normalizeInput(raw, true, "brave")
            if (target == UrlSanitizer.HOME_URL) return
            showAgentBrowserSurface()
            urlInput.setText(target)
            hideKeyboard(urlInput)
            agentSession.loadUri(target)
        }

        agentSession.progressDelegate = object : GeckoSession.ProgressDelegate {
            override fun onProgressChange(session: GeckoSession, progress: Int) {
                runOnUiThread {
                    progressBar.progress = progress
                    progressBar.visibility = if (progress in 1..99) View.VISIBLE else View.GONE
                    if (progress == 100 && pendingAction != null) {
                        requestExtractWithTimeout()
                    }
                }
            }
        }
        agentSession.navigationDelegate = object : GeckoSession.NavigationDelegate {
            override fun onLocationChange(
                session: GeckoSession,
                url: String?,
                perms: List<GeckoSession.PermissionDelegate.ContentPermission>,
                hasUserGesture: Boolean
            ) {
                if (!url.isNullOrBlank() && url != "about:blank") {
                    runOnUiThread {
                        if (!urlInput.hasFocus()) urlInput.setText(url)
                    }
                }
            }

            override fun onCanGoBack(session: GeckoSession, canGoBack: Boolean) {
                agentCanGoBack = canGoBack
            }
        }

        agentSession.open(runtime)
        agentGeckoView.setSession(agentSession)
        geckoContainer.addView(
            agentGeckoView,
            FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
        )

        fun speakExtractedIntel(title: String, text: String) {
            val speechText = buildString {
                if (title.isNotBlank()) append(title).append(". ")
                append(text.take(3500))
            }.trim()
            if (speechText.isBlank()) {
                updateAnswerOutput("No readable text found on this page.")
                return
            }
            val speed = ttsSpeedSteps[ttsSpeedIdx]
            updateAnswerOutput("Reading aloud (${speed}x): " + speechText.take(260) + if (speechText.length > 260) "..." else "")
            if (activeAgentTts == null) {
                activeAgentTts = TextToSpeech(this) { status ->
                    if (status == TextToSpeech.SUCCESS) {
                        activeAgentTts?.language = Locale.US
                        activeAgentTts?.setSpeechRate(speed)
                        activeAgentTts?.speak(speechText, TextToSpeech.QUEUE_FLUSH, null, "kinetic_agent_tts")
                        runOnUiThread {
                            isSpeaking = true
                            sheetReadAloudLabel?.text = "Stop Audio"
                        }
                    }
                }
            } else {
                activeAgentTts?.setSpeechRate(speed)
                activeAgentTts?.speak(speechText, TextToSpeech.QUEUE_FLUSH, null, "kinetic_agent_tts")
                isSpeaking = true
                sheetReadAloudLabel?.text = "Stop Audio"
            }
        }

        fun renderSanitizedLinks(rawLinks: List<String>) {
            val container = sheetLinksContainer ?: return
            container.removeAllViews()
            val cleaned = rawLinks.map { UrlSanitizer.sanitize(it, true) }.distinct().take(15)
            if (cleaned.isEmpty()) {
                container.visibility = View.GONE
                updateAnswerOutput("No external HTTP/HTTPS links detected on this page.")
                return
            }
            container.visibility = View.VISIBLE
            updateAnswerOutput("Found ${cleaned.size} sanitized links (tracking parameters stripped).")
            val dp = resources.displayMetrics.density
            cleaned.forEach { cleanLink ->
                val row = LinearLayout(this).apply {
                    orientation = LinearLayout.HORIZONTAL
                    gravity = Gravity.CENTER_VERTICAL
                    setBackgroundResource(R.drawable.bg_exp_pill_inactive)
                    setPadding((12 * dp).toInt(), (10 * dp).toInt(), (12 * dp).toInt(), (10 * dp).toInt())
                    layoutParams = LinearLayout.LayoutParams(
                        ViewGroup.LayoutParams.MATCH_PARENT,
                        ViewGroup.LayoutParams.WRAP_CONTENT
                    ).apply { bottomMargin = (8 * dp).toInt() }
                }
                val tv = TextView(this).apply {
                    text = cleanLink
                    setTextColor(ContextCompat.getColor(this@MainActivity, R.color.ice_white))
                    textSize = 12f
                    maxLines = 1
                    ellipsize = android.text.TextUtils.TruncateAt.END
                    layoutParams = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
                }
                val copyBtn = TextView(this).apply {
                    text = "Copy"
                    setTextColor(activeTheme.secondaryColor)
                    textSize = 12f
                    setPadding((12 * dp).toInt(), (8 * dp).toInt(), (12 * dp).toInt(), (8 * dp).toInt())
                    setOnClickListener {
                        val cm = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                        cm.setPrimaryClip(ClipData.newPlainText("Clean Link", cleanLink))
                        Toast.makeText(this@MainActivity, "Clean link copied", Toast.LENGTH_SHORT).show()
                    }
                }
                val openBtn = TextView(this).apply {
                    text = "Open"
                    setTextColor(activeTheme.accentColor)
                    textSize = 12f
                    setPadding((12 * dp).toInt(), (8 * dp).toInt(), (6 * dp).toInt(), (8 * dp).toInt())
                    setOnClickListener {
                        activeCopilotSheet?.dismiss()
                        navigateAgent(cleanLink)
                    }
                }
                row.addView(tv)
                row.addView(copyBtn)
                row.addView(openBtn)
                container.addView(row)
            }
        }

        fun runInMemoryAiQuery(question: String) {
            val key = sheetApiKeyInput?.text?.toString()?.trim().orEmpty().also {
                if (it.isNotBlank()) inMemoryGeminiKey = it
            }.ifBlank { inMemoryGeminiKey.orEmpty() }
            if (key.isBlank()) {
                updateAnswerOutput("No Gemini API key entered. Use Local TL;DR above for instant offline summaries, or paste an optional RAM-only key.")
                return
            }
            if (agentExtractedText.isBlank()) {
                updateAnswerOutput("No page intel extracted yet. Load a page and tap Ask Agent again.")
                return
            }
            updateAnswerOutput("Analyzing page with Gemini 2.5 Flash...")
            val promptText = "Page Title: $agentExtractedTitle\n\nPage Content:\n${agentExtractedText.take(4500)}\n\nQuestion: $question"
            Thread {
                try {
                    val endpoint = URL("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent")
                    val conn = (endpoint.openConnection() as HttpURLConnection).apply {
                        requestMethod = "POST"
                        connectTimeout = 15000
                        readTimeout = 20000
                        doOutput = true
                        setRequestProperty("Content-Type", "application/json; charset=utf-8")
                        setRequestProperty("x-goog-api-key", key)
                    }
                    val body = JSONObject().apply {
                        put(
                            "contents",
                            JSONArray().put(
                                JSONObject().put(
                                    "parts",
                                    JSONArray().put(JSONObject().put("text", promptText))
                                )
                            )
                        )
                    }.toString()
                    conn.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
                    val code = conn.responseCode
                    val stream = if (code in 200..299) conn.inputStream else conn.errorStream
                    val rawResp = stream?.bufferedReader()?.use { it.readText() }.orEmpty()
                    conn.disconnect()
                    val reply = if (code in 200..299) {
                        val json = JSONObject(rawResp)
                        json.optJSONArray("candidates")
                            ?.optJSONObject(0)
                            ?.optJSONObject("content")
                            ?.optJSONArray("parts")
                            ?.optJSONObject(0)
                            ?.optString("text", "")
                            ?.trim()
                            ?.ifBlank { "No answer returned." }
                            ?: "No answer returned."
                    } else {
                        "API error ($code). Verify your Gemini API key and network."
                    }
                    runOnUiThread {
                        if (activeAgentDialog === dialog) {
                            updateAnswerOutput(reply)
                        }
                    }
                } catch (e: Exception) {
                    runOnUiThread {
                        if (activeAgentDialog === dialog) {
                            updateAnswerOutput("Request failed: ${e.message ?: "network error"}")
                        }
                    }
                }
            }.apply { isDaemon = true; start() }
        }

        fun openCopilotSheet(prefillQuestion: String? = null) {
            activeCopilotSheet?.dismiss()
            val sheet = BottomSheetDialog(this, R.style.KineticBottomSheetDialog)
            val sheetView = LayoutInflater.from(this).inflate(R.layout.dialog_agent_copilot_sheet, null)
            sheet.setContentView(sheetView)
            activeCopilotSheet = sheet

            val copilotRoot = sheetView.findViewById<LinearLayout>(R.id.agentCopilotRoot)
            val localTldrBtn = sheetView.findViewById<View>(R.id.agentLocalTldrBtn)
            val readAloudBtn = sheetView.findViewById<View>(R.id.agentReadAloudBtn)
            val readAloudLabel = sheetView.findViewById<TextView>(R.id.agentReadAloudLabel)
            val ttsSpeedBtn = sheetView.findViewById<TextView>(R.id.agentTtsSpeedBtn)
            val inspectLinksBtn = sheetView.findViewById<View>(R.id.agentInspectLinksBtn)
            val linksContainer = sheetView.findViewById<LinearLayout>(R.id.agentLinksContainer)
            val chipSummarize = sheetView.findViewById<View>(R.id.agentChipSummarize)
            val chipKeyClaims = sheetView.findViewById<View>(R.id.agentChipKeyClaims)
            val chipExplainSimply = sheetView.findViewById<View>(R.id.agentChipExplainSimply)
            val apiKeyInput = sheetView.findViewById<EditText>(R.id.agentApiKeyInput)
            val questionInput = sheetView.findViewById<EditText>(R.id.agentQuestionInput)
            val askBtn = sheetView.findViewById<View>(R.id.agentAskBtn)
            val answerText = sheetView.findViewById<TextView>(R.id.agentAnswerText)

            sheetAnswerText = answerText
            sheetReadAloudLabel = readAloudLabel
            sheetTtsSpeedBtn = ttsSpeedBtn
            sheetLinksContainer = linksContainer
            sheetQuestionInput = questionInput
            sheetApiKeyInput = apiKeyInput

            attachSpringFeedback(localTldrBtn)
            attachSpringFeedback(readAloudBtn)
            attachSpringFeedback(ttsSpeedBtn)
            attachSpringFeedback(inspectLinksBtn)
            attachSpringFeedback(chipSummarize)
            attachSpringFeedback(chipKeyClaims)
            attachSpringFeedback(chipExplainSimply)
            attachSpringFeedback(askBtn)

            readAloudLabel.text = if (isSpeaking) "Stop Audio" else "Read Aloud"
            ttsSpeedBtn.text = "${ttsSpeedSteps[ttsSpeedIdx]}x"
            answerText.text = lastAnswerText
            if (!inMemoryGeminiKey.isNullOrBlank()) apiKeyInput.setText(inMemoryGeminiKey)
            if (!prefillQuestion.isNullOrBlank()) questionInput.setText(prefillQuestion)
            if (agentExtractedLinks.isNotEmpty()) renderSanitizedLinks(agentExtractedLinks)

            fun triggerAiChip(prompt: String) {
                if (geckoContainer.visibility != View.VISIBLE) {
                    updateAnswerOutput("Open a webpage first before running Co-Pilot intel.")
                    return
                }
                questionInput.setText(prompt)
                hideKeyboard(questionInput)
                pendingQuestion = prompt
                pendingAction = "ask"
                updateAnswerOutput("Extracting active page intel...")
                requestExtractWithTimeout()
            }

            localTldrBtn.setOnClickListener {
                it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
                if (geckoContainer.visibility != View.VISIBLE) {
                    updateAnswerOutput("Open a webpage first to generate an offline Local TL;DR.")
                    return@setOnClickListener
                }
                pendingAction = "tldr"
                updateAnswerOutput("Building offline Local TL;DR...")
                requestExtractWithTimeout()
            }

            ttsSpeedBtn.setOnClickListener {
                it.performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
                ttsSpeedIdx = (ttsSpeedIdx + 1) % ttsSpeedSteps.size
                val rate = ttsSpeedSteps[ttsSpeedIdx]
                ttsSpeedBtn.text = "${rate}x"
                activeAgentTts?.setSpeechRate(rate)
            }

            readAloudBtn.setOnClickListener {
                if (isSpeaking) {
                    activeAgentTts?.stop()
                    isSpeaking = false
                    readAloudLabel.text = "Read Aloud"
                    return@setOnClickListener
                }
                if (geckoContainer.visibility != View.VISIBLE) {
                    updateAnswerOutput("Open a webpage first to read page intel aloud.")
                    return@setOnClickListener
                }
                pendingAction = "read"
                updateAnswerOutput("Extracting page intel...")
                requestExtractWithTimeout()
            }

            inspectLinksBtn.setOnClickListener {
                if (geckoContainer.visibility != View.VISIBLE) {
                    updateAnswerOutput("Open a webpage first to scan and sanitize links.")
                    return@setOnClickListener
                }
                pendingAction = "links"
                updateAnswerOutput("Scanning and sanitizing page links...")
                requestExtractWithTimeout()
            }

            chipSummarize.setOnClickListener { triggerAiChip("Summarize the key points of this page concisely.") }
            chipKeyClaims.setOnClickListener { triggerAiChip("List the main claims, facts, and numbers on this page.") }
            chipExplainSimply.setOnClickListener { triggerAiChip("Explain this page simply in plain language.") }

            askBtn.setOnClickListener {
                val q = questionInput.text?.toString()?.trim().orEmpty()
                if (q.isBlank()) {
                    Toast.makeText(this, "Enter a question first", Toast.LENGTH_SHORT).show()
                    return@setOnClickListener
                }
                triggerAiChip(q)
            }

            sheet.setOnDismissListener {
                val enteredKey = apiKeyInput.text?.toString()?.trim().orEmpty()
                if (enteredKey.isNotBlank()) inMemoryGeminiKey = enteredKey
                if (activeCopilotSheet === sheet) {
                    activeCopilotSheet = null
                    sheetAnswerText = null
                    sheetReadAloudLabel = null
                    sheetTtsSpeedBtn = null
                    sheetLinksContainer = null
                    sheetQuestionInput = null
                    sheetApiKeyInput = null
                }
            }

            sheet.show()
            playContainerStagger(copilotRoot, staggerMs = 40L, liftDp = 20f)
        }

        GeckoEngineHolder.onAgentIntelReceived = { title, text, links ->
            runOnUiThread {
                extractTimeoutHandler.removeCallbacks(extractTimeoutRunnable)
                agentExtractedTitle = title
                agentExtractedText = text
                agentExtractedLinks = links
                when (pendingAction) {
                    "tldr" -> updateAnswerOutput(buildLocalExtractiveTldr(title, text))
                    "read" -> speakExtractedIntel(title, text)
                    "links" -> renderSanitizedLinks(links)
                    "ask" -> runInMemoryAiQuery(pendingQuestion.ifBlank {
                        sheetQuestionInput?.text?.toString()?.trim().orEmpty()
                    })
                }
                pendingAction = null
            }
        }

        copilotBtn.setOnClickListener { openCopilotSheet() }
        missionBrave.setOnClickListener { navigateAgent("https://search.brave.com/") }
        missionSummarize.setOnClickListener {
            val activeTab = tabManager.activeTab
            if (!activeTab.isHome && activeTab.url.startsWith("http")) {
                pendingAction = "tldr"
                updateAnswerOutput("Loading active tab for offline Local TL;DR...")
                navigateAgent(activeTab.url)
                openCopilotSheet()
            } else {
                Toast.makeText(this, "Open a webpage first or search above", Toast.LENGTH_SHORT).show()
                urlInput.requestFocus()
            }
        }
        missionCleanLinks.setOnClickListener {
            val activeTab = tabManager.activeTab
            if (!activeTab.isHome && activeTab.url.startsWith("http")) {
                pendingAction = "links"
                updateAnswerOutput("Loading active tab to scan and sanitize links...")
                navigateAgent(activeTab.url)
                openCopilotSheet()
            } else {
                Toast.makeText(this, "Open a webpage first or search above", Toast.LENGTH_SHORT).show()
                urlInput.requestFocus()
            }
        }
        missionStartpage.setOnClickListener { navigateAgent("https://www.startpage.com/") }
        goBtn.setOnClickListener { navigateAgent(urlInput.text?.toString().orEmpty()) }
        urlInput.setOnEditorActionListener { _, actionId, event ->
            if (actionId == EditorInfo.IME_ACTION_GO ||
                (event?.keyCode == KeyEvent.KEYCODE_ENTER && event.action == KeyEvent.ACTION_DOWN)
            ) {
                navigateAgent(urlInput.text?.toString().orEmpty())
                true
            } else {
                false
            }
        }

        exitBtn.setOnClickListener { dialog.dismiss() }

        dialog.setOnKeyListener { _, keyCode, event ->
            if (keyCode == KeyEvent.KEYCODE_BACK && event.action == KeyEvent.ACTION_UP) {
                if (agentCanGoBack) {
                    agentSession.goBack()
                    true
                } else if (geckoContainer.visibility == View.VISIBLE) {
                    showAgentHomeHub()
                    true
                } else {
                    dialog.dismiss()
                    true
                }
            } else {
                false
            }
        }

        dialog.setOnDismissListener {
            extractTimeoutHandler.removeCallbacksAndMessages(null)
            activeCopilotSheet?.dismiss()
            activeCopilotSheet = null
            inMemoryGeminiKey = null
            destroyAgentSession(showToast = !isFinishing)
        }

        dialog.show()
        playContainerStagger(homeHubContent, staggerMs = 40L, liftDp = 20f)
    }

    private fun destroyAgentSession(showToast: Boolean) {
        GeckoEngineHolder.onAgentIntelReceived = null
        try {
            activeAgentTts?.stop()
            activeAgentTts?.shutdown()
        } catch (_: Exception) {
        }
        activeAgentTts = null
        try {
            activeAgentGeckoView?.releaseSession()
            activeAgentSession?.close()
        } catch (_: Exception) {
        }
        activeAgentGeckoView = null
        activeAgentSession = null
        inMemoryGeminiKey = null
        agentExtractedTitle = ""
        agentExtractedText = ""
        agentExtractedLinks = emptyList()
        activeAgentDialog = null
        if (::homeExpCapsule.isInitialized) {
            slideExperienceCapsule(homeExpCapsule, expSlidingIndicator, 0, null)
        }
        if (showToast) {
            Toast.makeText(
                this,
                "Agent session closed — isolated RAM session destroyed",
                Toast.LENGTH_SHORT
            ).show()
        }
    }

    private fun hideKeyboard(target: View) {
        val imm = getSystemService(Context.INPUT_METHOD_SERVICE) as? InputMethodManager
        imm?.hideSoftInputFromWindow(target.windowToken, 0)
    }

    override fun onDestroy() {
        super.onDestroy()
        // Prevent static Activity leaks on rotation / exit
        centerOrbPulseAnimator?.cancel()
        centerOrbPulseAnimator = null
        activeReelDialog?.dismiss()
        activeReelDialog = null
        destroyAgentSession(showToast = false)
        GeckoEngineHolder.onExtensionBlocked = null
        GeckoEngineHolder.onAgentIntelReceived = null
        MediaPlaybackService.onPlayCommand = null
        MediaPlaybackService.onPauseCommand = null
        MediaPlaybackService.onNextCommand = null
        MediaPlaybackService.onPrevCommand = null

        stopMediaPlaybackState()
        webViews.keys.toList().forEach { destroyWebViewForTab(it) }
        geckoViews.keys.toList().forEach { destroyGeckoForTab(it) }
    }

    companion object {
        private const val REQ_STORAGE_PERMISSION = 902

        private const val DESKTOP_CHROME_UA =
            "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

        private const val DESKTOP_FIREFOX_UA =
            "Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"

        private const val PIP_ENTER_JS = """
            (function(){
              var id='kinetic-pip-video-style';
              if(!document.getElementById(id)){
                var s=document.createElement('style');
                s.id=id;
                s.textContent='video { position: fixed !important; inset: 0 !important; width: 100vw !important; height: 100vh !important; max-width: 100vw !important; max-height: 100vh !important; transform: none !important; z-index: 2147483647 !important; background: #000 !important; object-fit: contain !important; } .mobile-topbar-header, .ytp-chrome-top, .ytp-chrome-bottom, .player-controls-content, .ytp-bezel { opacity: 0 !important; pointer-events: none !important; }';
                (document.head||document.documentElement).appendChild(s);
              }
              var v = window.__kineticPrimaryMedia || document.querySelector('video');
              if (v && v.paused) {
                var p = v.play();
                if (p && p.catch) p.catch(function(){});
              }
            })();
        """

        private const val PIP_EXIT_JS = """
            (function(){
              var s=document.getElementById('kinetic-pip-video-style');
              if(s) s.remove();
              try { window.dispatchEvent(new Event('resize')); } catch (e) {}
            })();
        """

        private const val READER_MODE_JS = """
            (function(){
              var id = 'kinetic-reader-overlay';
              var existing = document.getElementById(id);
              if (existing) { existing.remove(); return; }
              try {
                var title = document.title || location.hostname;
                var root = document.querySelector('article, main, [role="main"]') || document.body;
                var nodes = root ? root.querySelectorAll('h1, h2, h3, p, li, blockquote') : [];
                var parts = [];
                for (var i = 0; i < nodes.length; i++) {
                  var txt = (nodes[i].innerText || '').trim();
                  if (txt.length >= 28 || nodes[i].tagName === 'H1' || nodes[i].tagName === 'H2') {
                    parts.push({ tag: nodes[i].tagName, text: txt });
                  }
                }
                var ov = document.createElement('div');
                ov.id = id;
                ov.style.cssText = 'position:fixed;inset:0;z-index:2147483647;background:#06050C;color:#F5F3FF;overflow-y:auto;padding:24px 20px 80px;font-family:-apple-system,Roboto,sans-serif;line-height:1.72;';
                var btn = document.createElement('button');
                btn.textContent = 'Exit Reader';
                btn.style.cssText = 'position:sticky;top:0;float:right;background:#9D4EDD;color:#F5F3FF;border:none;border-radius:18px;padding:8px 16px;font-weight:700;font-size:13px;';
                btn.onclick = function(){ ov.remove(); };
                ov.appendChild(btn);
                var h = document.createElement('h1');
                h.textContent = title;
                h.style.cssText = 'font-size:24px;line-height:1.3;margin:8px 0 18px;color:#F5F3FF;clear:both;';
                ov.appendChild(h);
                if (parts.length === 0) {
                  var pe = document.createElement('p');
                  pe.textContent = 'No readable article text detected on this page.';
                  pe.style.cssText = 'color:#988EB3;font-size:15px;';
                  ov.appendChild(pe);
                } else {
                  for (var j = 0; j < parts.length; j++) {
                    var el = document.createElement(parts[j].tag === 'H2' ? 'h2' : 'p');
                    el.textContent = parts[j].text;
                    el.style.cssText = parts[j].tag === 'H2'
                      ? 'font-size:19px;margin:20px 0 10px;color:#D946EF;'
                      : 'font-size:16px;margin:0 0 14px;color:#F5F3FF;';
                    ov.appendChild(el);
                  }
                }
                document.documentElement.appendChild(ov);
              } catch (e) {}
            })();
        """

        private const val FINGERPRINT_SHIELD_JS = """
            (function(){
              if(window.__kineticFpShield) return;
              window.__kineticFpShield = true;
              try {
                Object.defineProperty(navigator, 'hardwareConcurrency', { get: function(){ return 4; }, configurable: true });
                Object.defineProperty(navigator, 'deviceMemory', { get: function(){ return 4; }, configurable: true });
                var origGetParam = WebGLRenderingContext && WebGLRenderingContext.prototype.getParameter;
                if (origGetParam) {
                  WebGLRenderingContext.prototype.getParameter = function(p) {
                    if (p === 37445) return 'KINETIC Generic Vendor';
                    if (p === 37446) return 'KINETIC Generic Renderer';
                    return origGetParam.apply(this, arguments);
                  };
                }
              } catch (e) {}
            })();
        """

        private const val TURBO_MEDIA_BRIDGE_JS = """
            (function() {
              if (window !== window.top) return;
              if (window.__kineticMediaBridge) return;
              window.__kineticMediaBridge = true;
              function notify(playing) {
                try {
                  if (window.KineticMedia && window.KineticMedia.onMediaState) {
                    window.KineticMedia.onMediaState(playing, document.title || '');
                  }
                } catch (e) {}
              }
              function isActiveAudibleMedia(el) {
                return el && (el.tagName === 'VIDEO' || el.tagName === 'AUDIO') &&
                  !el.muted && (el.readyState >= 2 || el.currentTime > 0);
              }
              function reportDims(el) {
                try {
                  if (el && el.tagName === 'VIDEO' && el.videoWidth > 0 && el.videoHeight > 0 &&
                      window.KineticMedia && window.KineticMedia.onVideoDimensions) {
                    window.KineticMedia.onVideoDimensions(el.videoWidth, el.videoHeight);
                  }
                } catch (e) {}
              }
              function handleActivePlay(e) {
                var t = e.target;
                reportDims(t);
                if (isActiveAudibleMedia(t)) {
                  window.__kineticPrimaryMedia = t;
                  notify(true);
                }
              }
              function handleInactive(e) {
                var t = e.target;
                if (!t || (t.tagName !== 'VIDEO' && t.tagName !== 'AUDIO')) return;
                if (window.__kineticPrimaryMedia && window.__kineticPrimaryMedia !== t) return;
                notify(false);
              }
              function handleVideoMeta(e) {
                reportDims(e.target);
              }
              document.addEventListener('loadedmetadata', handleVideoMeta, true);
              document.addEventListener('resize', handleVideoMeta, true);
              document.addEventListener('play', handleActivePlay, true);
              document.addEventListener('playing', handleActivePlay, true);
              document.addEventListener('volumechange', function(e) {
                var t = e.target;
                if (t && !t.paused && isActiveAudibleMedia(t)) {
                  window.__kineticPrimaryMedia = t;
                  notify(true);
                }
              }, true);
              document.addEventListener('pause', handleInactive, true);
              document.addEventListener('ended', handleInactive, true);
            })();
        """

        private const val PRIMARY_MEDIA_PLAY_JS = """
            (function(){
              window.__kineticUserPaused = false;
              var m = window.__kineticPrimaryMedia;
              if (!m || !m.isConnected) {
                var list = Array.prototype.slice.call(document.querySelectorAll('video,audio'));
                m = list.find(function(el){ return !el.muted && (el.readyState >= 2 || (isFinite(el.duration) && el.duration > 0)); })
                  || list.find(function(el){ return el.readyState >= 2 || (isFinite(el.duration) && el.duration > 0); })
                  || list[0];
                if (m) window.__kineticPrimaryMedia = m;
              }
              if (m && m.paused) {
                var p = m.play();
                if (p && p.catch) p.catch(function(){});
              }
            })();
        """

        private const val PRIMARY_MEDIA_PAUSE_JS = """
            (function(){
              var m = window.__kineticPrimaryMedia;
              if (!m || !m.isConnected) {
                var list = Array.prototype.slice.call(document.querySelectorAll('video,audio'));
                m = list.find(function(el){ return !el.paused && (el.readyState >= 2 || (isFinite(el.duration) && el.duration > 0)); })
                  || list.find(function(el){ return el.readyState >= 2 || (isFinite(el.duration) && el.duration > 0); })
                  || list[0];
                if (m) window.__kineticPrimaryMedia = m;
              }
              if (m && !m.paused) {
                window.__kineticUserPaused = true;
                m.pause();
              }
            })();
        """

        private const val REELS_MODE_SKIN_JS = """
            (function() {
              var id = 'kinetic-reels-skin-style';
              if (!document.getElementById(id)) {
                var s = document.createElement('style');
                s.id = id;
                s.textContent = "nav[role='navigation'], header, [data-testid='mobile-nav-bar'] { display: none !important; } body { background: #06050C !important; }";
                (document.head || document.documentElement).appendChild(s);
              }
            })();
        """

        private const val YOUTUBE_BACKGROUND_AUDIO_JS = """
            (function() {
              if (window !== window.top) return;
              if (window.__kineticYtBgAudio) return;
              window.__kineticYtBgAudio = true;
              var lastTap = 0;
              window.__kineticUserPaused = false;
              function markTap() {
                lastTap = Date.now();
                window.__kineticUserPaused = false;
              }
              window.addEventListener('pointerdown', markTap, true);
              window.addEventListener('touchstart', markTap, true);
              window.addEventListener('click', markTap, true);
              try {
                var blockEv = function(e) { e.stopImmediatePropagation(); };
                ['visibilitychange','webkitvisibilitychange','freeze','pagehide','blur'].forEach(function(ev) {
                  window.addEventListener(ev, blockEv, true);
                  document.addEventListener(ev, blockEv, true);
                });
                document.hasFocus = function() { return true; };
                if (typeof HTMLMediaElement !== 'undefined' && !HTMLMediaElement.prototype.__kineticOrigPause) {
                  var origPause = HTMLMediaElement.prototype.pause;
                  HTMLMediaElement.prototype.__kineticOrigPause = origPause;
                  HTMLMediaElement.prototype.pause = function() {
                    if ((Date.now() - lastTap) > 1200 && !window.__kineticUserPaused) {
                      return;
                    }
                    return origPause.apply(this, arguments);
                  };
                }
                document.addEventListener('pause', function(e) {
                  var t = e.target;
                  if (t && t.tagName === 'VIDEO' && !t.ended) {
                    if ((Date.now() - lastTap) > 1200 && !window.__kineticUserPaused) {
                      setTimeout(function() {
                        try { if (t.paused && !t.ended) { var p = t.play(); if (p && p.catch) p.catch(function(){}); } } catch (err) {}
                      }, 60);
                    }
                  }
                }, true);
              } catch (e) {}
            })();
        """

        private const val YOUTUBE_AD_SKIP_JS = """
            (function() {
              if (window !== window.top) return;
              if (window.__kineticYtShield) return;
              window.__kineticYtShield = true;
              var STYLE_ID = 'kinetic-yt-cosmetic-shield';
              function injectCss() {
                if (document.getElementById(STYLE_ID)) return;
                var s = document.createElement('style');
                s.id = STYLE_ID;
                s.textContent = 'ytd-ad-slot-renderer,ytm-promoted-sparkles-web-renderer,ytd-promoted-sparkles-web-renderer,ytd-display-ad-renderer,ytm-companion-ad-renderer,#masthead-ad,.ytp-ad-overlay-container,ytm-promoted-video-renderer{display:none!important;}';
                (document.head || document.documentElement).appendChild(s);
              }
              var prevMuted = null;
              var sweepTimer = null;
              function bindVideos() {
                var vids = document.querySelectorAll('video');
                for (var i = 0; i < vids.length; i++) {
                  if (!vids[i].__kineticAdBound) {
                    vids[i].__kineticAdBound = true;
                    vids[i].addEventListener('loadedmetadata', scheduleSweep, true);
                    vids[i].addEventListener('timeupdate', scheduleSweep, true);
                  }
                }
              }
              function hasActiveAdOverlay() {
                return !!(
                  document.querySelector('.ytp-ad-player-overlay') ||
                  document.querySelector('.ytp-ad-preview-container') ||
                  document.querySelector('.ytp-ad-skip-button') ||
                  document.querySelector('.ytp-ad-skip-button-modern') ||
                  document.querySelector('.ytp-skip-ad-button')
                );
              }
              function sweep() {
                sweepTimer = null;
                try {
                  injectCss();
                  bindVideos();
                  var adOverlayPresent = hasActiveAdOverlay();
                  var v = document.querySelector('video.html5-main-video') || document.querySelector('video');
                  if (!adOverlayPresent) {
                    if (v && prevMuted !== null) {
                      v.muted = prevMuted;
                      prevMuted = null;
                    }
                    return;
                  }
                  var sels = ['.ytp-ad-skip-button','.ytp-ad-skip-button-modern','.ytp-skip-ad-button','.ytp-ad-skip-button-slot button'];
                  for (var i = 0; i < sels.length; i++) {
                    var b = document.querySelector(sels[i]);
                    if (b && b.offsetParent !== null) b.click();
                  }
                  var p = document.querySelector('.html5-video-player');
                  if (p && v && (p.classList.contains('ad-showing') || p.classList.contains('ad-interrupting'))) {
                    if (prevMuted === null) prevMuted = v.muted;
                    v.muted = true;
                    if (isFinite(v.duration) && v.duration > 0) v.currentTime = v.duration;
                  }
                } catch (e) {}
              }
              function scheduleSweep() {
                if (sweepTimer !== null) return;
                sweepTimer = setTimeout(sweep, 250);
              }
              try {
                if (document.documentElement && typeof MutationObserver !== 'undefined') {
                  var obs = new MutationObserver(scheduleSweep);
                  obs.observe(document.documentElement, {
                    childList: true,
                    subtree: true,
                    attributes: true,
                    attributeFilter: ['class']
                  });
                }
              } catch (e) {}
              scheduleSweep();
            })();
        """
    }
}
EOF

echo "KINETIC v2.4.0 (Build 14) Glass-Obsidian project generated successfully!"