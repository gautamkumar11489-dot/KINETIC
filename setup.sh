#!/usr/bin/env bash
set -euo pipefail

echo "⚡ Initializing KINETIC Browser (com.kinetic.browser) project..."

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
# 2. App Module Gradle Configuration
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
        versionCode 1
        versionName "1.0.0"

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
    implementation 'org.mozilla.geckoview:geckoview:133.0.+'
}
EOF

cat << 'EOF' > app/proguard-rules.pro
-keep class org.mozilla.geckoview.** { *; }
-keep class com.kinetic.browser.** { *; }
EOF

# =============================================================================
# 3. AndroidManifest.xml
# =============================================================================
cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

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
    </application>
</manifest>
EOF

# =============================================================================
# 4. Resources: Colors, Strings, Themes, Shapes & Custom Vector Icons
# =============================================================================
cat << 'EOF' > app/src/main/res/values/colors.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="deep_carbon">#0A0A0C</color>
    <color name="elevated_surface">#131317</color>
    <color name="border_subtle">#222228</color>
    <color name="electric_volt">#D4FF00</color>
    <color name="glacial_cyan">#00E5FF</color>
    <color name="crimson_burn">#FF3B5C</color>
    <color name="ice_white">#F4F4F6</color>
    <color name="muted_slate">#8E8E98</color>
    <color name="metallic_slate">#3A3D45</color>
    <color name="volt_tint">#1AD4FF00</color>
    <color name="cyan_tint">#1A00E5FF</color>
    <color name="crimson_tint">#1AFF3B5C</color>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/strings.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">KINETIC</string>
    <string name="omnibox_hint">Search DuckDuckGo or enter URL</string>
    <string name="turbo_label">⚡ TURBO</string>
    <string name="shield_label">🛡️ SHIELD</string>
    <string name="new_tab">+ New Tab</string>
    <string name="open_tabs">Open Tabs</string>
</resources>
EOF

cat << 'EOF' > app/src/main/res/values/themes.xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.Kinetic" parent="Theme.MaterialComponents.DayNight.NoActionBar">
        <item name="android:windowBackground">@color/deep_carbon</item>
        <item name="android:colorBackground">@color/deep_carbon</item>
        <item name="colorPrimary">@color/electric_volt</item>
        <item name="colorPrimaryVariant">@color/deep_carbon</item>
        <item name="colorOnPrimary">@color/deep_carbon</item>
        <item name="colorSecondary">@color/glacial_cyan</item>
        <item name="colorSurface">@color/elevated_surface</item>
        <item name="colorOnSurface">@color/ice_white</item>
        <item name="android:statusBarColor">@color/deep_carbon</item>
        <item name="android:navigationBarColor">@color/deep_carbon</item>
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

# Adaptive Launcher Icon Background & Foreground (Sharp Forward-Tilted K Prism Blade)
cat << 'EOF' > app/src/main/res/drawable/ic_launcher_background.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#0A0A0C"
        android:pathData="M0,0h108v108h-108z" />
    <path
        android:fillColor="#131317"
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
    <!-- Brushed Metallic Slate Spine (Forward-Tilted Left Pillar) -->
    <path
        android:fillColor="#3A3D45"
        android:pathData="M34,26 L46,26 L38,82 L26,82 Z" />
    <!-- Lower Metallic Prism Facet -->
    <path
        android:fillColor="#3A3D45"
        android:pathData="M49,54 L61,54 L76,82 L61,82 Z" />
    <!-- Electric Volt Upper Kinetic Blade -->
    <path
        android:fillColor="#D4FF00"
        android:pathData="M43,53 L69,26 L83,26 L56,55 Z" />
    <!-- Electric Volt Leading Edge Accent -->
    <path
        android:fillColor="#D4FF00"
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

# Home Screen Vector Logo Mark (Deep Carbon Squircle + Forward-Tilted K Prism)
cat << 'EOF' > app/src/main/res/drawable/ic_kinetic_logo.xml
<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="72dp"
    android:height="72dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="#131317"
        android:strokeColor="#222228"
        android:strokeWidth="2.5"
        android:pathData="M24,6 H84 C94,6 102,14 102,24 V84 C102,94 94,102 84,102 H24 C14,102 6,94 6,84 V24 C6,14 14,6 24,6 Z" />
    <path
        android:fillColor="#3A3D45"
        android:pathData="M34,26 L46,26 L38,82 L26,82 Z" />
    <path
        android:fillColor="#3A3D45"
        android:pathData="M49,54 L61,54 L76,82 L61,82 Z" />
    <path
        android:fillColor="#D4FF00"
        android:pathData="M43,53 L69,26 L83,26 L56,55 Z" />
    <path
        android:fillColor="#D4FF00"
        android:pathData="M41,26 L46,26 L38,82 L34,82 Z" />
</vector>
EOF

# UI Drawables (Zero blur, crisp 1dp borders)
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
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/deep_carbon" />
    <stroke android:width="1dp" android:color="@color/border_subtle" />
    <corners android:radius="20dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_turbo.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/volt_tint" />
    <stroke android:width="1dp" android:color="@color/electric_volt" />
    <corners android:radius="18dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_shield.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/cyan_tint" />
    <stroke android:width="1dp" android:color="@color/glacial_cyan" />
    <corners android:radius="18dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_pill_burn.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/crimson_tint" />
    <stroke android:width="1dp" android:color="@color/crimson_burn" />
    <corners android:radius="18dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_counter.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/deep_carbon" />
    <stroke android:width="1.5dp" android:color="@color/ice_white" />
    <corners android:radius="8dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_blocked_badge.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/elevated_surface" />
    <stroke android:width="1dp" android:color="@color/border_subtle" />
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

cat << 'EOF' > app/src/main/res/drawable/bg_tab_row_active.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/deep_carbon" />
    <stroke android:width="1dp" android:color="@color/electric_volt" />
    <corners android:radius="12dp" />
</shape>
EOF

cat << 'EOF' > app/src/main/res/drawable/bg_tab_row_inactive.xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <solid android:color="@color/deep_carbon" />
    <stroke android:width="1dp" android:color="@color/border_subtle" />
    <corners android:radius="12dp" />
</shape>
EOF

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
                <solid android:color="@color/electric_volt" />
            </shape>
        </clip>
    </item>
</layer-list>
EOF

# =============================================================================
# 5. XML Layouts
# =============================================================================
cat << 'EOF' > app/src/main/res/layout/activity_main.xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/rootContainer"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@color/deep_carbon"
    android:orientation="vertical">

    <!-- Main Viewport: Native KINETIC Start Screen + Active Web Engine Container -->
    <FrameLayout
        android:id="@+id/viewportContainer"
        android:layout_width="match_parent"
        android:layout_height="0dp"
        android:layout_weight="1"
        android:background="@color/deep_carbon">

        <!-- Active WebView or GeckoView dynamically attached here -->
        <FrameLayout
            android:id="@+id/engineHost"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:background="@color/deep_carbon"
            android:visibility="gone" />

        <!-- Native KINETIC Home Start Screen (Instant 0.2s Cold Launch) -->
        <ScrollView
            android:id="@+id/homeScreen"
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:background="@color/deep_carbon"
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
                    android:letterSpacing="0.22"
                    android:text="KINETIC"
                    android:textColor="@color/ice_white"
                    android:textSize="26sp"
                    android:textStyle="bold" />

                <TextView
                    android:layout_width="wrap_content"
                    android:layout_height="wrap_content"
                    android:layout_marginTop="4dp"
                    android:letterSpacing="0.12"
                    android:text="DUAL-ENGINE • ZERO TELEMETRY"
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
                    android:paddingStart="16dp"
                    android:paddingTop="10dp"
                    android:paddingEnd="16dp"
                    android:paddingBottom="10dp">

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:text="🛡️"
                        android:textSize="14sp" />

                    <TextView
                        android:id="@+id/homeBlockedCountText"
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="8dp"
                        android:text="0"
                        android:textColor="@color/electric_volt"
                        android:textSize="15sp"
                        android:textStyle="bold" />

                    <TextView
                        android:layout_width="wrap_content"
                        android:layout_height="wrap_content"
                        android:layout_marginStart="6dp"
                        android:text="Ads &amp; Trackers Blocked This Session"
                        android:textColor="@color/ice_white"
                        android:textSize="13sp" />
                </LinearLayout>

                <!-- 4 Quick-Launch Tiles (2x2 Grid) -->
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

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="🦆"
                            android:textSize="22sp" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="6dp"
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

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="W"
                            android:textColor="@color/electric_volt"
                            android:textSize="22sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="6dp"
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

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="&lt;/&gt;"
                            android:textColor="@color/glacial_cyan"
                            android:textSize="20sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="6dp"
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

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:text="▶"
                            android:textColor="@color/crimson_burn"
                            android:textSize="20sp"
                            android:textStyle="bold" />

                        <TextView
                            android:layout_width="wrap_content"
                            android:layout_height="wrap_content"
                            android:layout_marginTop="6dp"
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
                    android:text="⚡ Turbo Mode active • Tap pill below for 🛡️ Shield Gecko"
                    android:textColor="@color/muted_slate"
                    android:textSize="11sp" />
            </LinearLayout>
        </ScrollView>
    </FrameLayout>

    <!-- Thin 2dp Electric Volt Progress Bar -->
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
        <TextView
            android:id="@+id/engineTogglePill"
            android:layout_width="wrap_content"
            android:layout_height="36dp"
            android:background="@drawable/bg_pill_turbo"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:minWidth="40dp"
            android:paddingStart="10dp"
            android:paddingEnd="10dp"
            android:text="⚡"
            android:textColor="@color/electric_volt"
            android:textSize="14sp"
            android:textStyle="bold" />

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
            android:paddingEnd="8dp">

            <TextView
                android:id="@+id/lockIcon"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_marginEnd="5dp"
                android:text="🔒"
                android:textSize="11sp"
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

            <TextView
                android:id="@+id/tabBlockedBadge"
                android:layout_width="wrap_content"
                android:layout_height="22dp"
                android:layout_marginStart="4dp"
                android:background="@drawable/bg_blocked_badge"
                android:gravity="center"
                android:paddingStart="6dp"
                android:paddingEnd="6dp"
                android:text="0"
                android:textColor="@color/electric_volt"
                android:textSize="10sp"
                android:textStyle="bold"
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
        <TextView
            android:id="@+id/burnButton"
            android:layout_width="36dp"
            android:layout_height="36dp"
            android:background="@drawable/bg_pill_burn"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:text="🔥"
            android:textColor="@color/crimson_burn"
            android:textSize="15sp" />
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
            android:textSize="16sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/newTabButton"
            android:layout_width="wrap_content"
            android:layout_height="34dp"
            android:background="@drawable/bg_pill_turbo"
            android:clickable="true"
            android:focusable="true"
            android:gravity="center"
            android:paddingStart="14dp"
            android:paddingEnd="14dp"
            android:text="@string/new_tab"
            android:textColor="@color/electric_volt"
            android:textSize="13sp"
            android:textStyle="bold" />
    </LinearLayout>

    <ScrollView
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
>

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
    android:layout_height="54dp"
    android:layout_marginBottom="8dp"
    android:background="@drawable/bg_tab_row_inactive"
    android:clickable="true"
    android:focusable="true"
    android:gravity="center_vertical"
    android:orientation="horizontal"
    android:paddingStart="12dp"
    android:paddingEnd="8dp">

    <TextView
        android:id="@+id/tabEngineBadge"
        android:layout_width="28dp"
        android:layout_height="28dp"
        android:gravity="center"
        android:text="⚡"
        android:textSize="14sp" />

    <LinearLayout
        android:layout_width="0dp"
        android:layout_height="wrap_content"
        android:layout_marginStart="8dp"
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

    <TextView
        android:id="@+id/tabCloseBtn"
        android:layout_width="34dp"
        android:layout_height="34dp"
        android:clickable="true"
        android:focusable="true"
        android:gravity="center"
        android:text="✕"
        android:textColor="@color/muted_slate"
        android:textSize="14sp"
        android:textStyle="bold" />
</LinearLayout>
EOF

# =============================================================================
# 6. Bundled GeckoView Shield WebExtension (assets/shield/)
# =============================================================================
cat << 'EOF' > app/src/main/assets/shield/manifest.json
{
  "manifest_version": 2,
  "name": "KINETIC Shield",
  "version": "1.0.0",
  "description": "Zero-telemetry ad and tracker blocking extension for KINETIC Shield Mode.",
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
  }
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
    "*://*.google-analytics.com/*",
    "*://google-analytics.com/*",
    "*://*.googletagmanager.com/*",
    "*://googletagmanager.com/*",
    "*://*.facebook.net/*",
    "*://facebook.net/*",
    "*://*.scorecardresearch.com/*",
    "*://scorecardresearch.com/*",
    "*://*.ads-twitter.com/*",
    "*://ads-twitter.com/*",
    "*://*.amazon-adsystem.com/*",
    "*://amazon-adsystem.com/*"
  ];

  browser.webRequest.onBeforeRequest.addListener(
    function (details) {
      try {
        browser.runtime.sendNativeMessage("kinetic_shield", {
          type: "blocked",
          url: details.url || ""
        });
      } catch (e) {
        // Native channel unavailable; still block request
      }
      return { cancel: true };
    },
    { urls: BLOCKED_PATTERNS },
    ["blocking"]
  );
})();
EOF

# =============================================================================
# 7. Kotlin Source Files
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

# UrlSanitizer.kt — Tracking query parameter stripper + omnibox URL/search resolver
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
}
EOF

# AdBlockList.kt — Fast host-level ad/tracker filter for Turbo WebView
cat << 'EOF' > app/src/main/java/com/kinetic/browser/AdBlockList.kt
package com.kinetic.browser

import android.net.Uri
import java.util.Locale

object AdBlockList {

    private val BLOCKED_DOMAINS = setOf(
        "doubleclick.net",
        "googlesyndication.com",
        "google-analytics.com",
        "googletagmanager.com",
        "facebook.net",
        "scorecardresearch.com",
        "ads-twitter.com",
        "amazon-adsystem.com",
        "adservice.google.com",
        "pagead2.googlesyndication.com",
        "connect.facebook.net",
        "pixel.facebook.com",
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

# BrowserTab.kt & TabManager.kt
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
                    // Built-in extension failed to install; ETP_STRICT remains active
                }
            )
    }

    fun clearStorageIfInitialized() {
        runtime?.storageController?.clearData(StorageController.ClearFlags.ALL)
    }
}
EOF

# MainActivity.kt — 120Hz Display Mode, Dual-Engine Orchestrator, Swipe Tab Bar & 1-Tap Burn
cat << 'EOF' > app/src/main/java/com/kinetic/browser/MainActivity.kt
package com.kinetic.browser

import android.annotation.SuppressLint
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.hardware.display.DisplayManager
import android.os.Build
import android.os.Bundle
import android.view.GestureDetector
import android.view.KeyEvent
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.webkit.CookieManager
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebStorage
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.EditText
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.activity.OnBackPressedCallback
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat
import androidx.webkit.WebSettingsCompat
import androidx.webkit.WebViewFeature
import com.google.android.material.bottomsheet.BottomSheetDialog
import org.mozilla.geckoview.AllowOrDeny
import org.mozilla.geckoview.ContentBlocking
import org.mozilla.geckoview.GeckoResult
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.GeckoSessionSettings
import org.mozilla.geckoview.GeckoView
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
    private lateinit var engineTogglePill: TextView
    private lateinit var lockIcon: TextView
    private lateinit var urlInput: EditText
    private lateinit var tabBlockedBadge: TextView
    private lateinit var tabCounterBtn: TextView
    private lateinit var burnButton: TextView

    private lateinit var swipeDetector: GestureDetector

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableHighestRefreshRate()
        setContentView(R.layout.activity_main)

        bindViews()
        setupHomeTiles()
        setupBottomBar()
        setupBackNavigation()
        setupExtensionBlockCallback()

        handleIncomingIntent(intent)
        renderActiveTab()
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
        lockIcon = findViewById(R.id.lockIcon)
        urlInput = findViewById(R.id.urlInput)
        tabBlockedBadge = findViewById(R.id.tabBlockedBadge)
        tabCounterBtn = findViewById(R.id.tabCounterBtn)
        burnButton = findViewById(R.id.burnButton)
    }

    private fun setupHomeTiles() {
        findViewById<View>(R.id.tileDuckDuckGo).setOnClickListener {
            navigateActiveTab("https://duckduckgo.com")
        }
        findViewById<View>(R.id.tileWikipedia).setOnClickListener {
            navigateActiveTab("https://en.wikipedia.org")
        }
        findViewById<View>(R.id.tileGitHub).setOnClickListener {
            navigateActiveTab("https://github.com")
        }
        findViewById<View>(R.id.tileYouTube).setOnClickListener {
            navigateActiveTab("https://m.youtube.com")
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun setupBottomBar() {
        engineTogglePill.setOnClickListener {
            toggleEngineForActiveTab()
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

        // Horizontal swipe left/right on bottom bar switches between open tabs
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
                            renderActiveTab()
                            Toast.makeText(
                                this@MainActivity,
                                "Tab ${tabManager.activeIndex + 1}/${tabManager.tabs.size}",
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
                        // At start of web history: return to native KINETIC Home
                        tab.url = UrlSanitizer.HOME_URL
                        tab.title = "KINETIC Home"
                        tab.isLoading = false
                        tab.progress = 0
                        destroyEnginesForTab(tab.id)
                        renderActiveTab()
                        return
                    }

                    // Already on KINETIC Home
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
            renderActiveTab()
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
                "⚡ Turbo Chromium ready"
            } else {
                "🛡️ Shield Gecko ready"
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
                Toast.makeText(this, "⚡ Switched to Turbo Chromium", Toast.LENGTH_SHORT).show()
            }
            EngineType.SHIELD_GECKO -> {
                destroyWebViewForTab(tab.id)
                val gv = getOrCreateGeckoView(tab)
                attachEngineView(gv)
                geckoSessions[tab.id]?.loadUri(currentUrl)
                Toast.makeText(this, "🛡️ Switched to Shield Gecko", Toast.LENGTH_SHORT).show()
            }
        }
        updateChromeForActiveTab()
    }

    private fun renderActiveTab() {
        val tab = tabManager.activeTab
        if (tab.isHome) {
            engineHost.removeAllViews()
            engineHost.visibility = View.GONE
            homeScreen.visibility = View.VISIBLE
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

    @SuppressLint("SetJavaScriptEnabled")
    private fun getOrCreateWebView(tab: BrowserTab): WebView {
        webViews[tab.id]?.let { return it }

        val webView = WebView(this).apply {
            setBackgroundColor(Color.parseColor("#0A0A0C"))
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
            }

            if (WebViewFeature.isFeatureSupported(WebViewFeature.ALGORITHMIC_DARKENING)) {
                WebSettingsCompat.setAlgorithmicDarkeningAllowed(settings, true)
            }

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

        // Lazy initialize GeckoRuntime ONLY when Shield Mode is actually requested
        val runtime = GeckoEngineHolder.getOrCreateRuntime(this)

        val sessionSettings = GeckoSessionSettings.Builder()
            .useTrackingProtection(true)
            .build()

        val session = GeckoSession(sessionSettings)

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
                        .setMessage("Allow $uri to access camera/microphone?")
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
            setBackgroundColor(Color.parseColor("#0A0A0C"))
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

        // Engine Toggle Pill styling
        if (tab.engineType == EngineType.TURBO_CHROMIUM) {
            engineTogglePill.text = "⚡"
            engineTogglePill.setTextColor(ContextCompat.getColor(this, R.color.electric_volt))
            engineTogglePill.setBackgroundResource(R.drawable.bg_pill_turbo)
            homeEngineHint.text = "⚡ Turbo Mode active • Tap pill below for 🛡️ Shield Gecko"
        } else {
            engineTogglePill.text = "🛡️"
            engineTogglePill.setTextColor(ContextCompat.getColor(this, R.color.glacial_cyan))
            engineTogglePill.setBackgroundResource(R.drawable.bg_pill_shield)
            homeEngineHint.text = "🛡️ Shield Gecko active (ETP Strict) • Tap pill for ⚡ Turbo"
        }

        // Omnibox URL + Lock Icon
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

        tabCounterBtn.text = tabManager.tabs.size.toString()
        updateBlockedCounters()
        updateProgressBar(tab)
    }

    private fun updateBlockedCounters() {
        val tab = tabManager.activeTab
        homeBlockedCountText.text = tabManager.sessionBlockedCount.toString()

        if (!tab.isHome && tab.blockedCount > 0) {
            tabBlockedBadge.visibility = View.VISIBLE
            tabBlockedBadge.text = "🛡 ${tab.blockedCount}"
            val badgeColor = if (tab.engineType == EngineType.TURBO_CHROMIUM) {
                R.color.electric_volt
            } else {
                R.color.glacial_cyan
            }
            tabBlockedBadge.setTextColor(ContextCompat.getColor(this, badgeColor))
        } else {
            tabBlockedBadge.visibility = View.GONE
        }
    }

    private fun updateProgressBar(tab: BrowserTab) {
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
        val newTabBtn = sheetView.findViewById<TextView>(R.id.newTabButton)
        val listContainer = sheetView.findViewById<LinearLayout>(R.id.tabListContainer)

        header.text = "Open Tabs (${tabManager.tabs.size})"

        newTabBtn.setOnClickListener {
            tabManager.createTab(
                url = UrlSanitizer.HOME_URL,
                engineType = tabManager.activeTab.engineType
            )
            dialog.dismiss()
            renderActiveTab()
        }

        fun populateRows() {
            listContainer.removeAllViews()
            header.text = "Open Tabs (${tabManager.tabs.size})"
            tabManager.tabs.forEachIndexed { index, tab ->
                val row = LayoutInflater.from(this)
                    .inflate(R.layout.item_tab_row, listContainer, false)
                val rowRoot = row.findViewById<LinearLayout>(R.id.tabRowRoot)
                val badge = row.findViewById<TextView>(R.id.tabEngineBadge)
                val title = row.findViewById<TextView>(R.id.tabTitle)
                val url = row.findViewById<TextView>(R.id.tabUrl)
                val closeBtn = row.findViewById<TextView>(R.id.tabCloseBtn)

                val isSelected = index == tabManager.activeIndex
                rowRoot.setBackgroundResource(
                    if (isSelected) R.drawable.bg_tab_row_active else R.drawable.bg_tab_row_inactive
                )

                badge.text = if (tab.engineType == EngineType.TURBO_CHROMIUM) "⚡" else "🛡️"
                title.text = tab.title
                url.text = if (tab.isHome) "kinetic://home" else tab.url

                rowRoot.setOnClickListener {
                    tabManager.selectTab(index)
                    dialog.dismiss()
                    renderActiveTab()
                }

                closeBtn.setOnClickListener {
                    destroyEnginesForTab(tab.id)
                    tabManager.closeTab(tab.id)
                    renderActiveTab()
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
                // 1. Destroy all active WebViews & GeckoSessions
                val removedTabIds = tabManager.resetAllForBurn()
                removedTabIds.forEach { destroyEnginesForTab(it) }
                webViews.keys.toList().forEach { destroyWebViewForTab(it) }
                geckoViews.keys.toList().forEach { destroyGeckoForTab(it) }

                // 2. Wipe WebView storage, cookies & cache safely (preserving live GeckoRuntime sockets)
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
                renderActiveTab()

                viewportContainer.animate()
                    .scaleX(1f)
                    .scaleY(1f)
                    .alpha(1f)
                    .setDuration(140L)
                    .start()

                Toast.makeText(this, "🔥 Session burned & wiped clean", Toast.LENGTH_SHORT).show()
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
        webViews.keys.toList().forEach { destroyWebViewForTab(it) }
        geckoViews.keys.toList().forEach { destroyGeckoForTab(it) }
    }
}
EOF

echo "✅ KINETIC Milestone 1 project generated successfully!"