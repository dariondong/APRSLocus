<div align="center">

<img src="docs/assets/logo.png" alt="APRSlocus" width="200" height="200" style="border-radius:20px;"/>

# APRSlocus

**APRS Tracking & Mapping · a local APRS client (no server address bundled)**

A lightweight APRS client built for amateur radio enthusiasts — real-time positioning, station tracking, messaging, and map display, all in one place to keep you in touch with the airwaves.

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Windows%20%7C%20iOS%20%7C%20Linux%20%7C%20macOS%20%7C%20Web-lightgrey.svg)]()
[![Version](https://img.shields.io/badge/Version-2.3.10-green.svg)]()
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blueviolet.svg)](https://flutter.dev)

Author: [BG7LZQ (Darion)](https://theez.top) · Website: [aprslocus.theez.top](https://aprslocus.theez.top/) · Latest release: [GitHub Releases](https://github.com/dariondong/APRSLocus/releases)

**🌐 Language:** [简体中文](README.md) · [English](README.en.md) · [繁體中文](README.zh-TW.md)

</div>

---

## 📖 Table of Contents

- [✨ Features](#-features)
- [🖥️ Supported Platforms](#-supported-platforms)
- [📥 Download & Install](#-download--install)
- [🚀 Quick Start](#-quick-start)
- [📚 User Guide](#-user-guide)
- [📡 Beacons & Symbols](#-beacons--symbols)
- [⚙️ Tech Stack](#-tech-stack)
- [🗂️ Project Structure](#-project-structure)
- [🔨 Build from Source](#-build-from-source)
- [❓ FAQ](#-faq)
- [🙏 Thanks & Contributing](#-thanks--contributing)
- [💬 Community & Feedback](#-community--feedback)
- [📄 License](#-license)

---

## ✨ Features

### 🗺️ Real-Time Map Tracking
- **Multiple map types**: AMap (Standard / Satellite) / Vector map / Carto (Light · Dark · Voyager) / OSM (Standard · Humanitarian) / Terrain (OpenTopo, Esri contours · relief · hillshade) / Tianditu (Vector · Imagery · Terrain) / Esri (Streets · Imagery), switchable in Settings with one tap
- **Vector map**: rendered on-device with `flutter_map` + `vector_map_tiles`, low data usage and crisp zooming, **no API key required**, WGS-84 coordinates; supports my track and selected station track
- **AMap tiles (GCJ-02)**: aligns seamlessly for domestic positioning in China, with built-in WGS-84 ↔ GCJ-02 conversion
- **Live station display**: every station at a glance; online / moving / stationary / offline distinguished by green / blue / yellow / grey, active stations pulse-animated
- **Clustering**: stations are grouped into cluster balls (count shown, tap to zoom in) when dense, greatly reducing lag; can be toggled anytime
- **My track**: your own movement trail drawn on the map (blue polyline, up to 200 points)
- **Station track**: selected station's history drawn as colored polyline
- **Callsign labels**: station callsign shown directly on map markers
- **Focus & locate**: jump from station list / detail to the map centered on a station, with smooth zoom animation and "fit all stations"

### 📡 Position Beacons
- One-tap position reporting with customizable comment
- Full APRS 1.0 standard format, compatible with mainstream APRS software
- Automatically attaches altitude, speed, course, battery, etc. (configurable)
- Adjustable reporting interval; home screen shows live countdown and beacon count
- **Demo mode** lets you try all features even without a GPS fix

### 💬 Messaging
- Unified conversation list for **private chat + group chat**, chat like any IM app
- Full message acknowledgment (ACK) with auto-reply support and Chinese messages
- Group broadcast uses no-ack format to avoid ack flooding between members
- Full group lifecycle: create, invite, confirm join, member manage, leave
- Group invite popups, member join / leave system notifications
- New-message top bubble hint + unread badges
- Chat history auto-saved, survives restart
- Compatible with Chinese APRS messages (UTF-8 / GBK auto-detected)

### 🚒 Station Identification
- Auto-detects **FMO** stations
- Marks fellow **APRSlocus** stations (comment contains `APRSlocus`), showing version / battery / altitude etc.
- **Official APRS device identification**: uses the aprs.org device database `aprsorg/aprs-deviceid` (tocalls); recognizes each station's vendor + model + device class (rig / HT / tracker / app / software / iGate / digipeater / weather …) from the packet destination callsign, with a bundled offline snapshot + online auto-update
- Full **37 official symbol tables, 3571 standard icons**, official PNG preferred with Material fallback

### 🛰️ Station List & Details
- **Multi-dimension filter**: status (Online / Moving / Stationary), APRS type (Vehicle / Fixed / Digipeater / Weather), software (APRSlocus), device class & specific model (from official tocalls), country/region receive filter, favorites — single-row chips, tap to filter
- **Smart search**: real-time search by callsign / type / comment / grid / device name (debounced, smooth with many stations)
- **Sorting**: callsign / last heard / distance / status
- **Details page**: lat/lng, Maidenhead grid, speed, altitude, course, distance & bearing to me, weather, track, forwarding-path visualization (hop chain with tappable digis), recent raw packets
- **Quick actions**: copy coords / grid, show on map, navigate, open in OvitalMap, and **online lookup (QRZ callsign DB / aprs.fi position & track)**

### 📦 Packets & Logs
- **Raw packet view**: monospace + timestamps, long-press to copy
- **Parsed list mode**: position / message / weather / status / object categorized with type filter & full-text search
- **Debug log page**: leveled logs (debug / info / warn / error), one-tap copy / clear

### ⚡ Connection & Background
- **Several data sources, selectable at once**:
  - **APRS-IS** - internet; your own callsign and passcode, reconnect handled automatically
  - **TNC** - Bluetooth SPP / USB serial / desktop serial; KISS or **raw AX.25 HDLC** (auto-detects bit-stuffed and destuffed streams), RX/TX; configurable **ToCall** (default APALOC)
  - **Audio** - sound-card AFSK 1200 (Bell 202) soft TNC; on Windows **WASAPI** is preferred (automatic winmm fallback), with device-format conversion and **system loopback**, so no virtual cable is required; configurable ToCall
  - **PKWDWPL** - reads `$PKWDWPL` NMEA sentences from Kenwood radios, **RX only**
  - **Icom WLAN** - direct Wi-Fi/Ethernet link to IC-705 / IC-9700 / IC-7610 / IC-905: PTT and tuning over CI-V, audio over the network (the audio port stays free)

  Several links can receive at the same time; **transmitting uses exactly one of them**
  (the dot on the right marks the TX source).
- **Quansheng UV-K10 Pro (Bluetooth)**: connect under **Settings -> Devices -> Quansheng UV-K10 Pro** to receive APRS on the map. On stock Chinese firmware `8.01.49` and later, **Radio APRS Settings -> Bluetooth APRS transmission** offers manual beacons, messages, and automatic beacons. Before enabling automatic transmission, grant RF consent and set the radio’s own beacon interval to `0`, then save and apply the settings to avoid duplicates. Automatic transmission can follow the app timer (the K10 sends on RF whenever the app sends an automatic beacon) or use an independent timer. It is off by default and stops on Bluetooth disconnect. The radio is not a general-purpose TNC source.
- **Shared RF relay**: under **Settings → Devices → RF relay and feedback**, select TNC, audio/WLAN, or K10. RF digipeating preserves raw AX.25 bytes and defaults to `WIDE1-1`. Downlink uses the existing two-way iGate switch and stations recently heard on the selected link. Re-enable relaying after disconnecting or switching links; K10 also requires per-connection forwarding permission on its device page. Feedback records observed replies, not guaranteed delivery.
- **Radio control (Hamlib / rigctld)**: start a local rigctld or **reuse a running instance**; several programs can share one CAT serial port over TCP instead of fighting over an exclusive Windows COM port.
- TCP socket (desktop / mobile) and WebSocket (web) implementations
- **No server address is bundled**: enter the address and port yourself (empty = connect to no server at all)
- **Progressive reconnect** (8 -> 16 -> 32 -> 60 s)
- **Android foreground location service**: continuous GPS reporting + a system notification whose buttons connect / disconnect and exit the app
- Push notifications for received messages / group events
- Country/region receive filter and lat/lng + radius range filter (50 / 100 / 200 / 500 / 1000 / 2000 km presets)


### 🎨 Personalization & UX
- **Multi-language**: Simplified Chinese / Traditional Chinese / English / follow system, selectable on first launch
- **Dark mode** + custom accent color, applied instantly
- **UI scale** (85%–130%, slider + presets), one-tap UI reload
- **Six-step OOBE wizard**: language → welcome → callsign / SSID → symbol → receive filter → server, zero barrier to start
- Fun easter eggs on details / settings pages

### 📱 Home-screen Widget (Android)
- **Freely resizable**, with four layouts chosen automatically to fit the space:
  - **4×2 main**: large temperature on the left, a 2×2 metric grid on the right, 2 tips at the bottom
  - **2×4 tall**: vertical arrangement stacking 3–5 tips (closest to the in-app weather panel)
  - **2×2 compact**: temperature + conditions + only the single most important tip
  - **4×1 row**: one full-width line — temperature + conditions + today's high/low + one tip
- **Amateur-radio operating tips** driven by **exactly the same rules as the in-app weather panel** (safety alert → caution → opening → tip); danger is marked with a red dot and a red background
- **Metrics ranked by weather**: fog puts visibility first, rain/snow puts precipitation first, cold puts dew point first, otherwise pressure — a small grid has to prioritise rather than dump a generic list
- **Background gradient follows the weather (7 variants) and the system dark mode**, sharing its palette with the weather panel
- The header shows the **observation time**, so stale data is visible at a glance instead of pretending to be current; tapping the widget opens the app

### 🚀 Auto Update
- In-app update check with **GitHub / GitCode** channel switching
- Smart version compare, auto platform routing (APK on Android, EXE on Windows)
- Independent download progress, version history list, one-tap install / run installer
- Guides Android "install from unknown sources" permission

---

## 🖥️ Supported Platforms

| Platform | Status | Notes |
|------|------|------|
| **Android** | ✅ Full | Android 5.0+, direct APK install |
| **Windows** | ✅ Full | Portable single EXE + Inno Setup installer |
| **iOS** | 🧪 Buildable | CI builds (unsigned); sign & deploy yourself |
| **Linux** | 📦 Deepin 25 | Native amd64 / arm64 DEB installers |
| **macOS** | 🔧 Ready | Flutter macOS runner configured |
| **Web** | 🔧 Ready | WebSocket to APRS-IS; auto-location not yet (manual coords supported) |

> Grab the latest test builds from [GitHub Releases](https://github.com/dariondong/APRSLocus/releases).

---

## 📥 Download & Install

### Android
1. Download `APRSLocus_<version>.apk`
2. Allow "install from unknown sources" and install
3. Android 5.0+

### Windows
1. Download `APRSlocus-<version>-setup.exe` (Inno Setup) or the portable single EXE
2. Double-click to run, no extra dependencies

### Linux (Deepin 25)
1. Run `dpkg --print-architecture` and download the matching `APRSLocus_<version>_deepin25_amd64.deb` (Intel / AMD 64-bit) or `APRSLocus_<version>_deepin25_arm64.deb` (ARM 64-bit).
2. In the download directory, run `sudo apt install ./APRSLocus_*_deepin25_$(dpkg --print-architecture).deb`; APT resolves runtime dependencies. Keep only the version you intend to install in that directory.
3. Open APRSLocus from the application menu or run `aprslocus`. Use the same install command to upgrade; `sudo apt remove aprslocus` uninstalls without actively deleting user settings.

For serial access, check the group owning `/dev/ttyUSB*` / `/dev/ttyACM*`; usually `sudo usermod -aG dialout "$USER"` followed by signing out and back in is sufficient. Do not run the app as root or make devices world-writable. Install `libhamlib-utils` for local rigctld, or connect to an existing remote instance. Linux has no native live sound-card capture/playback backend yet; packaging does not add sound-card soft-TNC support. Existing serial/TCP KISS and APRS-IS paths are unchanged. Upgrade Linux manually using DEBs, not the Android/Windows in-app installer. Other distributions are not compatibility-tested.

---

## 🚀 Quick Start

First launch enters a **6-step OOBE wizard**, fully visual:

| Step | What |
|------|------|
| 1️⃣ | Choose interface language (Simplified Chinese / Traditional Chinese / English / follow system) |
| 2️⃣ | Welcome: learn core features, try **Demo Mode** first |
| 3️⃣ | Enter your amateur radio **callsign** (e.g. `BG7LZQ-3`) and pick an **SSID suffix** (mobile recommended `3`, HT recommended `7`) |
| 4️⃣ | Pick the **symbol** representing your station type (car / house / person / truck / bike / RV / weather station / police) |
| 5️⃣ | Choose which **stations to receive** by country/region (China by default); toggle "other stations" to receive digipeaters / weather / FMO / APRSlocus |
| 6️⃣ | Configure server & **Passcode** (**may be left empty** = connect to no server); if you fill it in, the app connects and starts beaconing |

> **About Passcode**: entering `-1` lets you connect, but an **unverified Passcode cannot send/receive messages properly**. Generate your own at [APRS Passcode lookup](https://aprs.cool/AprsPG) and fill it in.

After the wizard the app connects to APRS-IS, starts reporting position, and receives nearby stations.

---

## 📚 User Guide

### 🗺️ Map Page
- Switch map type: Settings → Display → Map type (AMap / AMap Satellite / Vector / Carto series / OSM series / Terrain series / Tianditu series / Esri)
- Toggle clustering from the map control bar
- Show / hide my track and selected station track
- Search box on top to jump to a station by callsign; tap a marker for details

### 🛰️ Station Page
- Filter chips on top: All / Online / Moving / Stationary / Offline, Vehicle / Fixed / Digipeater / Weather, APRSlocus, device class & model
- Tap a station for the details sheet: full info, track, forwarding path
- Favorite stations for quick access

### 💬 Message Page
- Conversation list mixes group chats (orange group icon + "Group" tag) and private chats
- Private chat: type & send, auto message ACK
- Group chat: two-step create wizard (name first → members / members first → content)
- Invitations pop up automatically — accept or decline

### 📦 Packet Page
- Raw mode: full APRS frames, long-press to copy
- Parsed mode: filter by type + search to understand protocol fields
- History auto-saved, per-platform clearing

### ⚙️ Settings Page
| Section | Main options |
|------|----------|
| **Radio** | Callsign, SSID, symbol, comment, display info, grid, current position |
| **Location / Beacon** | GPS source, beacon on/off, interval, content (speed / course / battery), manual position, pick on map |
| **Connection** | Server, port, Passcode, WebSocket URL, receive range filter (lat/lng + radius), max stations |
| **Devices** | Bluetooth/serial TNC (KISS / raw AX.25 HDLC), sound-card audio (WASAPI / winmm, loopback), PKWDWPL, Icom LAN, Hamlib rigctld (reuse a running instance) |
| **Display** | Dark mode, accent color, language, UI scale, reload UI, map type |
| **Data** | Packet / station / message history management |
| **Advanced** | Developer mode, rerun setup wizard, debug log, check update |

---

## 📡 Beacons & Symbols

### Example Beacon

APRSlocus position beacons follow the APRS 1.0 standard:

```
BG7LZQ-3>APALOC,TCPIP*:!2148.90N/11049.14E/> /A=000328 090/050 Bat:70% APRSlocus v2.2.20
```

- `APALOC` in the path marks this station as using APRSlocus
- Comment auto-attaches altitude (`/A=000328`), course/speed (`090/050`), battery (`Bat:70%`)

### Symbol Reference

| Symbol | Meaning | Symbol | Meaning |
|------|------|------|------|
| `>` | Car | `-` | House |
| `[` | Person | `k` | Truck |
| `b` | Bike | `R` | RV |
| `W` | Weather station | `!` | Police |
| `i` | FMO station | `'` | Small aircraft |

Full **37 official symbol tables, 3571 standard icons**, all rendered from bundled official PNGs.

---

## ⚙️ Tech Stack

| Category | Tech |
|------|------|
| **Framework** | [Flutter](https://flutter.dev) (Dart 3.x) |
| **Maps** | [AMap](https://lbs.amap.com) (tiles), [Tianditu](https://www.tianditu.gov.cn) (tiles), [flutter_map](https://pub.dev/packages/flutter_map), [vector_map_tiles](https://pub.dev/packages/vector_map_tiles), Carto, OpenStreetMap, OpenTopoMap, Esri ArcGIS |
| **Network** | APRS-IS (TCP Socket / WebSocket) |
| **Protocol** | APRS 1.0 (position / message / weather / status / object / Mic-E …) |
| **Link layer** | KISS / raw AX.25 HDLC (auto-detects bit-stuffed and destuffed frames) |
| **Audio** | Windows WASAPI (preferred) + winmm fallback; WAV file mode |
| **Radio control** | Hamlib rigctld over TCP (can reuse a running instance) |
| **Location** | Android FusedLocationProvider + foreground service |
| **i18n** | flutter_localizations + ARB (Simplified Chinese / Traditional Chinese / English) |
| **CI / Release** | GitHub Actions (Windows / Android / iOS / dual-architecture Deepin 25 builds + auto release) |

---

## 🗂️ Project Structure

```
APRSLocus/
├── lib/                      # Flutter app source
│   ├── main.dart             # Entry point
│   ├── app.dart              # App root (theme / locale / scale)
│   ├── home_page.dart        # Main shell (5 tabs: map / stations / messages / packets / settings)
│   ├── map_page.dart         # Map page
│   ├── vector_map.dart       # Vector map (flutter_map)
│   ├── tile_map.dart         # Tile maps (AMap / Carto / OSM / Terrain / Tianditu / Esri)
│   ├── stations_page.dart    # Station list
│   ├── station_detail.dart   # Station detail
│   ├── messages_page.dart    # Messages (private + group)
│   ├── packets_page.dart     # Raw packets
│   ├── log_page.dart         # Debug log
│   ├── oobe_page.dart        # First-run wizard
│   ├── settings_page.dart    # Settings home
│   ├── settings_pages.dart   # Setting subpages
│   ├── check_update_page.dart# Update check
│   ├── about_page.dart       # About
│   ├── sponsor_page.dart     # Sponsor & credits
│   ├── tnc_framing.dart      # KISS / raw AX.25 HDLC framing
│   ├── state.dart            # Global state (connection / beacon / messages / settings)
│   ├── models.dart           # Data models (station / message / group / symbol)
│   ├── services.dart         # Location service + APRS packet formatting
│   ├── aprs_parse.dart       # APRS parsing
│   ├── coord.dart            # WGS-84 / GCJ-02 conversion
│   ├── theme.dart            # Theme & styles
│   ├── l10n/                 # i18n resources (zh / en / zh-TW)
│   └── net/                  # APRS-IS / Icom LAN / WASAPI + winmm / TNC / rigctld
├── android/                  # Android project
├── ios/                      # iOS project
├── linux/                    # Linux project
├── macos/                    # macOS project
├── windows/                  # Windows project (includes windows/audio WASAPI DLL)
├── web/                      # Web project
├── assets/                   # Assets (symbols / maps / logo etc.)
├── APRSicon/                 # Official APRS symbol library (37 tables, 3571 icons)
├── tool/                     # Build / version sync scripts
├── .github/workflows/        # CI: build, release, test
├── installer.iss             # Inno Setup script
├── pubspec.yaml              # Dependencies & assets
└── CHANGELOG.md              # Changelog
```

---

## 🔨 Build from Source

### Requirements
- Flutter 3.x (stable)
- Dart SDK ^3.13.1
- Android: JDK 17, Android SDK
- Windows: Visual Studio (C++ desktop), [Inno Setup](https://jrsoftware.org/isinfo.php) for installer

### Common Steps
```bash
git clone https://github.com/dariondong/APRSLocus.git
cd APRSLocus
flutter pub get
```

### Build Windows Installer
```bash
flutter build windows --release
# Package with Inno Setup (version follows pubspec.yaml)
ISCC /DMyAppVersion=2.2.20 installer.iss
```

### Build Android APK
```bash
flutter build apk --release
# Artifact: build/app/outputs/flutter-apk/app-release.apk
```

### Build Linux DEBs (Deepin 25)
Build natively on the matching architecture of Deepin 25; never relabel an amd64 binary as arm64.

```bash
sudo apt update
sudo apt install ca-certificates curl git unzip xz-utils clang cmake ninja-build pkg-config libgtk-3-dev libayatana-appindicator3-dev liblzma-dev libstdc++-12-dev python3 dpkg-dev binutils
bash tool/setup_linux_flutter.sh "$HOME/flutter-aprslocus"
export PATH="$HOME/flutter-aprslocus/bin:$PATH"
flutter pub get
arch=$(dpkg --print-architecture)
case "$arch" in amd64) target=x64 ;; arm64) target=arm64 ;; *) exit 1 ;; esac
flutter build linux --release --target-platform "linux-$target"
python3 tool/make_deb.py --arch "$arch"
# Output: output/linux/*.deb and *.deb.sha256
```

Versions come from `pubspec.yaml`, including the build number; prereleases use Debian's `~` ordering. Packaging checks every ELF architecture, retains Flutter assets/plugins/SQLite, and derives runtime dependencies with `dpkg-shlibdeps`. The [Linux workflow](.github/workflows/linux-build.yml) uses digest-pinned official Deepin 25 containers on native amd64/arm64 runners, including installation and unprivileged desktop startup checks. Flutter is bootstrapped from a pinned source revision so arm64 does not rely on x64-only Linux SDK archives. The workflow also supports manual builds.

### One-Click Package (Windows PowerShell)
```bash
# Sync version + build APK / installer + Inno Setup
./tool/build_all.ps1
```

### iOS (unsigned)
```bash
flutter build ios --release --no-codesign
```

### Versioning
- App version lives in `pubspec.yaml` (`version: 2.2.20+20220`)
- Pushing a `v*` tag triggers [GitHub Actions](.github/workflows/build-release.yml) to build Windows / Android / iOS / Deepin 25 (amd64 and arm64) and publish a Release; changelog auto-extracted from `CHANGELOG.md`

---

## ❓ FAQ

<details>
<summary><b>Q: Can't receive / send messages?</b></summary>

In most cases your **Passcode is unverified**. Using `-1` connects but cannot send/receive messages. Generate your own at [APRS Passcode lookup](https://aprs.cool/AprsPG) and set it under "Connection". If the server returns `unverified` after login, a yellow banner appears at the top of Home — tap "Go to settings" to fix it.
</details>

<details>
<summary><b>Q: How do I set the Passcode?</b></summary>

In OOBE step 6 or "Settings → Connection", generate a Passcode from your **full callsign (with SSID, e.g. BG7LZQ-3)** and enter it.
</details>

<details>
<summary><b>Q: Connection fails / keeps dropping?</b></summary>

The app retries progressively (8 → 16 → 32 → 60 s). If it keeps failing, check your network, confirm the server address (the one you entered) and that the port isn't blocked; switch servers in "Connection" then tap "Reconnect".
</details>

<details>
<summary><b>Q: No nearby stations on my phone?</b></summary>

Check whether the target country/region is ticked under "Receive filter" and that your range (lat/lng + radius) covers your location. Only China (prefix B) stations are received by default.
</details>

<details>
<summary><b>Q: Does background location drain battery?</b></summary>

Android keeps APRS online with a foreground location service. Adjust the beacon interval under "Location / Beacon", or disable beaconing and report manually to save power. The notification bar can exit the app in one tap.
</details>

<details>
<summary><b>Q: "Open in OvitalMap" does nothing?</b></summary>

Enable the Web third-party interface in OvitalMap first: **Settings → Advanced → Web third-party interface**, default port `57699`, and keep OvitalMap running. APRSLocus registers over `ws://127.0.0.1:57699`, then sends the map location and a temporary label. If the connection fails, the station coordinates are copied automatically so you can paste them into OvitalMap's search box. Some OvitalMap versions require VIP for the Web interface.
</details>

<details>
<summary><b>Q: Map looks wrong on Windows?</b></summary>

Switch to **Vector map** under "Display → Map type" (no API key, best compatibility), or try Carto / OSM / Esri international sources.
</details>

<details>
<summary><b>Q: Windows says the serial port is busy / two programs cannot use the radio at once?</b></summary>

Windows COM ports are **exclusive**: once one program opens a port, another open of the same port fails. Virtual serial pairs or port mirrors (`com0com` etc.) do **not** let two programs share the same physical port; they only create extra virtual endpoints.

Let exactly **one** program own the serial port and share it over TCP:

1. Run one rigctld, e.g. for a PMR-171 (CAT compatible with FT-817):
   ```bat
   rigctld -m 1020 -r COM4 -s 9600 -t 4532
   ```
2. In APRSLocus enable "Start it from APRSLocus" and "Reuse a running rigctld".
3. Point WSJT-X / flrig / HRD at `127.0.0.1:4532` instead of opening COM4 directly.

If another program holds the COM port directly, APRSLocus now reports "serial port is held by another program" instead of a vague startup failure.
</details>

<details>
<summary><b>Q: The sound card has audio but no frames decode / the level meter does not move?</b></summary>

Check "Settings → Devices → Audio (sound card)":

- On Windows **WASAPI** is preferred (winmm is the fallback); WASAPI converts 48 kHz / stereo / 32-bit float to the 22050 Hz mono stream AFSK needs, so a virtual cable is no longer required.
- Select the radio / USB sound card **input** under "Input device"; after plugging or unplugging USB, tap "Input device" again to rescan.
- SDR radios such as the PMR-171 must set the USB sound-card output mode to **USB**, not **SDR / IQ**; otherwise the app receives IQ data instead of demodulated audio.
- The level meter now subscribes to the capture level at about 15 Hz and follows the audio stream; if it stays at 0, check Windows microphone privacy and the radio volume.
</details>

<details>
<summary><b>Q: Install says signature conflict / downgrade?</b></summary>

Since 1.5.2 Android uses the official release signature, identical between CI and local builds — install over the existing version directly. From much older versions, uninstall first then reinstall.
</details>

---

## 🙏 Thanks & Contributing

- [AMap](https://lbs.amap.com) — map tiles / JS API
- [Tianditu](https://www.tianditu.gov.cn) — national platform basemap tiles
- [APRS-IS](https://aprs-is.net) — global APRS network
- [flutter_map](https://pub.dev/packages/flutter_map) / [vector_map_tiles](https://pub.dev/packages/vector_map_tiles) — vector rendering
- [OpenFreeMap](https://openfreemap.org) — free vector tiles
- **BD3QID** — i18n contributions
- **BA4UAX** — Traditional Chinese translation
- **BA7KSM** — Translation, low-level code optimization (major performance improvements)
- **imThree** — bug reports & feedback
- **清零 (BG2HCB)** — settings code optimization
- **Testers**: BG7PGW, BG7LMW, BG7OSL, BD3QID
- **AI compute support**: BA3RZL 养生
- Every amateur radio enthusiast's support & feedback

If you find this useful, give us a **Star** ⭐; contributions via Issues / PRs welcome. Sponsors can use the in-app "About → Sponsor" (WeChat reward code).

---

## 💬 Community & Feedback

| Channel | Link |
|------|------|
| **GitHub** | https://github.com/dariondong/APRSLocus |
| **Official site** | https://aprslocus.theez.top/ |
| **GitCode** | https://gitcode.com/DarionDong/APRSLocus |
| **Author site** | https://theez.top |
| **QQ group** | https://qm.qq.com/q/8pL6vc5YA0 |

---

> **Disclaimer**: This software is for amateur radio enthusiasts to learn and exchange. Please follow your local radio regulations and operate with a valid license.

---

## 📄 License

This project is licensed under the [GNU General Public License v3.0](LICENSE).

Copyright (C) BG7LZQ (Darion)

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

### Third-party components & licenses

The complete third-party license list is **generated automatically** by Flutter's `LicenseRegistry`: open **Settings → About → Open-source licenses** in the app to read the license texts of every bundled third-party program and pub dependency.

| Component | License / note |
|---|---|
| Flutter / Dart SDK | BSD-3-Clause |
| Material Icons | Apache-2.0 |
| flutter_map, vector_map_tiles | LICENSE inside each package (BSD family) |
| webview_flutter, url_launcher, shared_preferences, path_provider, sqflite, sqflite_common_ffi, sqlite3_flutter_libs, markdown, intl, flutter_svg, gbk_codec, ffi, web_socket_channel | LICENSE inside each package; see the in-app list for the complete set |
| Other pub dependencies | See `pubspec.yaml`, each package's LICENSE and the in-app license page |

> Every third-party component remains the property of its authors; this project only uses them under their respective licenses and does not relicense them.

### Map, data and service sources

- **Map tiles**: © OpenStreetMap contributors (ODbL), AMap, CARTO, Esri, OpenTopoMap, OpenFreeMap and others. Map data, styles and trademarks belong to their providers; their attribution and terms apply.
- **Weather**: QWeather (users provide their own API host/key; subject to QWeather's terms).
- **HF propagation**: hamqsl.com / N0NBH solar data, credited as a source only; no licence to that data is granted here.
- **APRS networks**: APRS-IS, APRSNETCN, Qingling and their respective iGates. Frames are sent according to the user's own configuration; amateur-radio regulations and each network's terms apply.
- **External lookups**: QRZ, aprs.fi, APRS.tv, OvitalMap etc. are external links only; their content and terms belong to those sites.

### Terms of service & privacy

- 用户协议（简体中文）: https://aprslocus.theez.top/terms.html
- 使用者條款（繁體中文）: https://aprslocus.theez.top/zh-TW/terms.html
- Terms of Service (English): https://aprslocus.theez.top/en/terms.html
- Location, packets, logs and settings are stored on-device by default. Data leaves the device only when the user enables a connection, cloud sync, gateway, relay or agent; it is then sent to the selected server or third-party service. The app contains no ads or third-party analytics SDK.
- The exact data scope, user responsibilities and disclaimers are governed by the Terms of Service linked above.

### Trademarks & disclaimer

- The APRS name and related marks belong to their owners; Quansheng / UV-K10 Pro, Icom, Kenwood, Yaesu and other product names and trademarks belong to their respective manufacturers. This project is not affiliated with, sponsored by or endorsed by them.
- This project is distributed under GPLv3; release artifacts (APK / IPA / EXE / deb) fall under the same license, while third-party components keep their own licenses.
- The software is provided for amateur-radio learning and exchange only. Follow local radio regulations and hold a valid licence; the user is responsible for any RF transmission, data upload and legal consequences arising from use.
