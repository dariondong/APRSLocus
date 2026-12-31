<div align="center">

<img src="docs/assets/logo.png" alt="APRSlocus" width="200" height="200" style="border-radius:20px;"/>

# APRSlocus

**APRS 定位追蹤與地圖 · 本機 APRS 用戶端（不預置伺服器位址）**

專為業餘無線電愛好者打造的輕量級 APRS 客戶端 —— 實時定位、臺站追蹤、消息收發、地圖顯示，一站式掌握電波世界的一舉一動。

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Windows%20%7C%20iOS%20%7C%20Linux%20%7C%20macOS%20%7C%20Web-lightgrey.svg)]()
[![Version](https://img.shields.io/badge/Version-2.3.11-green.svg)]()
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blueviolet.svg)](https://flutter.dev)

作者：[BG7LZQ (Darion)](https://theez.top) · 官網：[aprslocus.theez.top](https://aprslocus.theez.top/) · 最新版發布：[GitHub Releases](https://github.com/dariondong/APRSLocus/releases)

**🌐 語言 / Language：** [簡體中文](README.md) · [English](README.en.md) · [繁體中文](README.zh-TW.md)

</div>

---

## 📖 目錄

- [✨ 核心特性](#-核心特性)
- [🖥️ 支持平臺](#️-支持平臺)
- [📥 下載安裝](#-下載安裝)
- [🚀 快速上手](#-快速上手)
- [📚 使用指南](#-使用指南)
- [📡 信標與符號](#-信標與符號)
- [⚙️ 技術棧](#️-技術棧)
- [🗂️ 項目結構](#️-項目結構)
- [🔨 從源碼構建](#-從源碼構建)
- [❓ 常見問題](#-常見問題)
- [🙏 致謝與貢獻](#-致謝與貢獻)
- [💬 社區與反饋](#-社區與反饋)
- [📄 許可證](#-許可證)

---

## ✨ 核心特性

### 🗺️ 實時地圖追蹤
- **多地圖類型**：高德普通 / 高德衛星 / 矢量地圖 / Carto（淺色·深色·航行者）/ OSM（標準·人道）/ 地形（OpenTopo、Esri 等高線·浮雕·山體陰影）/ 天地圖（向量·影像·地形）/ Esri（街道·影像），設置頁一鍵切換
- **矢量地圖**：基於 `flutter_map` + `vector_map_tiles` 客戶端實時渲染，數據量小、縮放清晰、**無需 API Key**，坐標為 WGS-84，支持顯示我的軌跡與選中臺站軌跡
- **高德瓦片（GCJ-02）**：國內定位無縫對齊，內置 WGS-84 ↔ GCJ-02 坐標轉換
- **實時臺站顯示**：所有臺站位置一目了然，在線 / 移動 / 靜止 / 離線狀態以綠 / 藍 / 黃 / 灰區分，活躍臺站帶脈衝動畫
- **臺站聚合（Clustering）**：臺站較多時按網格聚合成聚合球（顯示數量，點擊放大展開），顯著降低渲染卡頓，可隨時開關
- **自身軌跡**：地圖顯示我的位置移動軌跡（藍色軌跡線，最多 200 個點）
- **臺站軌跡**：選中臺站的歷史移動軌跡以彩色折線繪製
- **呼號標籤**：地圖 Marker 直接顯示臺站呼號
- **聚焦定位**：從臺站列表 / 詳情一鍵跳轉地圖並居中定位該臺站，支持平滑縮放動畫與"覆蓋全部臺站"

### 📡 位置信標
- 一鍵上報位置，支持自定義信標備註內容
- 完整 APRS 1.0 標準格式，兼容主流 APRS 軟體
- 自動附帶高度、速度、航向、手機電量等信息（可配置）
- 可調上報間隔，首頁實時顯示下次上報倒計時與已發信標數
- 未定位時也可使用**演示模式**體驗完整功能

### 💬 消息通信
- **單聊 + 群聊統一會話列表**，像聊天一樣收發消息
- 完整消息確認（ACK）機制，支持自動應答與中文消息
- 群聊廣播使用 no-ack 格式，避免成員自動 ack 刷屏
- 群聊完整生命周期：建群、邀請、確認加入、成員管理、離開
- 群聊邀請彈窗、成員加入 / 離開系統通知
- 新消息頂部氣泡提示 + 未讀角標
- 消息歷史自動保存，重啟不丟失
- 兼容中文 APRS 消息（UTF-8 / GBK 自動解碼）

### 🚒 臺站識別
- 自動識別 **FMO** 臺站
- 同款 **APRSlocus** 臺站自動標記（備註含 `APRSlocus`），顯示版本 / 電量 / 高度等專屬信息
- **官方 APRS 設備識別**：接入 aprs.org 官方設備庫 `aprsorg/aprs-deviceid`（tocalls），通過數據包目的呼號識別臺站所用 廠商 + 型號 + 設備類別（車臺 / 手臺 / 跟蹤器 / App / 軟體 / iGate / 中繼 / 氣象站…），內置設備庫快照 + 聯網自動更新
- 支持 **37 個官方符號表、3571 個標準圖標**，官方 PNG 圖標優先、Material 圖標兜底

### 🛰️ 臺站列表與詳情
- **多維篩選**：狀態（在線 / 移動 / 靜止）、APRS 類型（車載 / 固定 / 中繼 / 氣象）、軟體（APRSlocus）、設備類別與具體設備型號（官方 tocalls 識別）、國家 / 地區接收篩選、收藏；單行 chips 即點即篩
- **智能搜索**：按呼號 / 類型 / 備註 / 網格 / 設備名實時搜索（防抖，臺站多也不卡）
- **多種排序**：呼號 / 最近聽到 / 距離 / 狀態
- **詳情頁**：經緯度、Maidenhead 網格、速度、高度、航向、與我距離與方位角、天氣數據、移動軌跡、轉發路徑可視化（箭頭串聯各跳段，中繼臺可點擊跳轉）、最近原始數據包
- **快捷操作**：複製坐標 / 網格、在地圖顯示、導航到該臺站、在奧維互動地圖開啟、在線查看（QRZ 呼號庫 / aprs.fi 位置軌跡）

### 📦 數據包與日誌
- **原始數據包查看**：等寬字體展示 + 時間戳，長按複製
- **解析列表模式**：位置 / 消息 / 氣象 / 狀態 / 物體分類展示，支持類型篩選與全文搜索
- **調試日誌頁**：分級日誌（調試 / 信息 / 警告 / 錯誤），一鍵複製 / 清空，便於排查

### ⚡ 連線與後台
- **資料來源可以多選同時收**：
  - **APRS-IS** —— 網際網路；自己的呼號與 passcode，斷線自動重連
  - **TNC** —— 藍牙 SPP / USB 序列埠 / 桌面序列埠，KISS 或 **AX.25 HDLC 原始幀**（自動辨識位填充 / 已去填充），可作雙向閘道；報頭 **ToCall 可設定**（預設 APALOC）
  - **音訊** —— 音效卡 AFSK 1200（Bell 202）軟 TNC；Windows 優先 **WASAPI**（失敗自動回退 winmm），支援裝置格式自動轉換與**系統播放回環**，不需虛擬音效卡；ToCall 可設定
  - **PKWDWPL** —— 讀 Kenwood 電台輸出的 `$PKWDWPL` NMEA 航點語句，**只收不發**
  - **Icom WLAN** —— IC-705 / IC-9700 / IC-7610 / IC-905 走 Wi-Fi 或乙太網路直連電台：PTT 與頻率走 CI-V、音訊走網路，不佔音訊埠

  多條鏈路可以一起收報文，但**發射只認其中一條**（右側圓點 = 發射來源）。
- **泉盛 UV-K10 Pro（藍牙）**：在 **設定 → 裝置 → 泉盛 UV-K10 Pro** 連線，接收 APRS 並顯示在地圖上。原廠中文 `8.01.49` 及以上可在「電台 APRS 設定 → 藍牙 APRS 發射」手動傳送信標或簡訊，也可開啟自動傳送信標。開啟前須授權射頻發射，並將電台的定時信標週期設為 `0`，儲存後依機身提示套用，以避免重複發射。自動發射可選「跟隨應用計時」（應用發自動信標時 K10 同步發 RF）或「獨立計時」（K10 按自己的間隔發）；手機自動發射預設關閉，藍牙中斷後停止。它不是通用 TNC 發射來源。
- **共用射頻中繼**：在 **設定 → 裝置 → 射頻中繼與回饋** 選擇 TNC、音效卡/WLAN 或 K10。RF 中繼保留原始 AX.25 位元組，預設只處理 `WIDE1-1`；下行沿用雙向 iGate 開關及所選鏈路最近聽到的台站。斷線或切換鏈路後須重新啟用，K10 另須在裝置頁授權本次連線轉發。回饋僅表示觀察到回包，不保證送達。
- **電台控制（Hamlib / rigctld）**：可一鍵啟動本機 rigctld，也可**沿用已執行的 rigctld**；多個程式統一連 TCP 連接埠共用同一個 CAT 序列埠，避免 Windows 獨占 COM 埠被反覆搶占。
- TCP 直連桌面 / 行動，WebSocket（Web 平台）雙實現
- **不預置任何伺服器位址**：位址與連接埠由你自己填寫（留空 = 完全不連）
- **漸進式重連**（8 → 16 → 32 → 60 秒）
- **Android 前景定位服務**：GPS 持續上報 + 系統通知，通知列可直接「連線 / 中斷」，另有一顆「退出」應用
- 收到訊息 / 群組事件推送到系統通知
- 國家 / 區域台站篩選，以及經緯度 + 半徑範圍過濾（50 / 100 / 200 / 500 / 1000 / 2000 km 預設）


### 🎨 個性化與體驗
- **多語言**：簡體中文 / 繁體中文 / English / 跟隨系統，首次啟動可選
- **深色模式** + 自定義主題色，即時生效
- **界面縮放**（85% ~ 130%，滑塊 + 預設快捷），一鍵重新加載界面
- **六步引導嚮導（OOBE）**：語言 → 歡迎 → 呼號 / SSID → 符號 → 接收篩選 → 伺服器連接，上手零門檻
- 詳情頁 / 設置頁豐富的交互彩蛋

### 📱 桌面小工具（Android）
- **自由縮放**：隨網格佔用自動切換版面，共 4 種
- **4×2 主檢視**：大字溫度 + 右側 2×2 指標格 + 底部 2 條提示
- **2×4 小型**：縱向排列，提示可堆到 3~5 條（最接近 App 內天氣面板）
- **2×2 緊湊型**：溫度 + 天氣 + 只留最重要的一條提示
- **4×1 單行**：一行放得下溫度 + 天氣 + 今日高低溫 + 一條提示
- **業餘無線電操作提示**：與 App 內天氣面板**同一套判定規則**（安全提示 · 注意 · 通聯建議 · 其他），按重要性分級，危險級用紅色圓點最易辨認
- **指標按需出現**：空氣濕度只可能出現在「下雪 / 霧」等特殊天氣裡，露點只在濕度高、雲底低時才在「可飛度」裡出現，避免資料面板變成一張厚重清單
- **跟隨系統**：隨 Android 7+ 的深色模式變化，顏色與 App 內同源
- 天氣提示的**觀測時間**（資料產生時間）一眼可見，附安裝包更新入口
### 🚀 自動更新
- 應用內檢查更新，支持 **GitHub / GitCode** 雙渠道切換
- 智能版本比較，自動按平臺分流（Android 下載 APK、Windows 下載 EXE）
- 獨立下載進度、歷史版本列表、一鍵安裝 / 運行安裝程序
- Android 自動引導開啟"安裝未知來源"權限

---

## 🖥️ 支持平臺

| 平臺 | 狀態 | 說明 |
|------|------|------|
| **Android** | ✅ 完整支持 | 最低 Android 5.0，APK 直裝 |
| **Windows** | ✅ 完整支持 | 綠色單文件 EXE + Inno Setup 安裝包 |
| **iOS** | 🧪 可構建 | CI 已支持編譯（無籤名驗證），需自行籤名部署 |
| **Linux** | 📦 Deepin 25 | amd64 / arm64 原生建置的 DEB 安裝包 |
| **macOS** | 🔧 工程就緒 | Flutter macOS runner 已配置 |
| **Web** | 🔧 工程就緒 | WebSocket 連接 APRS-IS，自動定位暫未支持（可手動輸入坐標） |

> 最新測試版安裝包請在 [GitHub Releases](https://github.com/dariondong/APRSLocus/releases) 頁面獲取。

---

## 📥 下載安裝

### Android
1. 下載 `APRSLocus_<版本號>.apk`
2. 允許"安裝未知來源"後安裝
3. 最低支持 Android 5.0

### Windows
1. 下載 `APRSlocus-<版本號>-setup.exe`（Inno Setup 安裝包）或綠色單文件 EXE
2. 雙擊即用，無需額外依賴

### Linux（Deepin 25）
1. 執行 `dpkg --print-architecture`，下載對應的 `APRSLocus_<版本號>_deepin25_amd64.deb`（Intel / AMD 64 位元）或 `APRSLocus_<版本號>_deepin25_arm64.deb`（ARM 64 位元）。
2. 在下載目錄執行 `sudo apt install ./APRSLocus_*_deepin25_$(dpkg --print-architecture).deb`，由 APT 安裝執行依賴；目錄中只保留要安裝的一個版本。
3. 從應用程式選單開啟 APRSLocus，或執行 `aprslocus`。升級也用相同安裝命令；`sudo apt remove aprslocus` 解除安裝，不會主動刪除使用者設定。

序列埠使用前檢查 `/dev/ttyUSB*` / `/dev/ttyACM*` 所屬群組，通常執行 `sudo usermod -aG dialout "$USER"` 後登出再登入即可。不要以 root 執行或開放所有人的裝置權限。本機 rigctld 可另裝 `libhamlib-utils`，也可連接既有遠端實例。Linux 尚無原生即時音效卡擷取 / 播放後端；安裝包不代表新增音效卡軟 TNC 支援，序列埠 / TCP KISS、APRS-IS 等仍使用專案既有鏈路。Linux 暫以手動下載 DEB 升級，不使用 Android / Windows 的應用程式內安裝器。其他發行版未經相容性驗證。

---

## 🚀 快速上手

首次啟動會進入 **6 步引導嚮導**，全程可視化：

| 步驟 | 內容 |
|------|------|
| 1️⃣ | 選擇界面語言（簡體中文 / 繁體中文 / English / 跟隨系統） |
| 2️⃣ | 歡迎頁：了解核心功能，建議先試用**演示模式** |
| 3️⃣ | 輸入你的業餘無線電**呼號**（如 `BG7LZQ-3`）並選擇 **SSID 後綴**（移動端建議 `3`，手持臺建議 `7`） |
| 4️⃣ | 選擇代表臺站類型的**符號**（汽車 / 房屋 / 人 / 卡車 / 自行車 / 房車 / 氣象站 / 警局） |
| 5️⃣ | 按國家 / 地區選擇**接收臺站**（默認中國），可開啟"其他臺站"接收中繼 / 氣象 / FMO / APRSlocus |
| 6️⃣ | 配置伺服器與 **Passcode**（**可以留空**：留空 = 不連線任何伺服器）；填了就自動連線並開始上報位置 |

> **關於 Passcode**：密碼填 `-1` 即可連接，但**未驗證的 Passcode 無法正常收發消息**。建議到 [APRS Passcode 查詢](https://aprs.cool/AprsPG) 生成你的專屬 Passcode 並填入。

完成引導後，**如果你填了伺服器**，應用會自動連線並開始上報位置、接收周邊臺站；**留空則不連線任何伺服器**（也能用藍牙 TNC / 音效卡音訊 / Icom 電台直連，隨時可在設定裡改）。

---

## 📚 使用指南

### 🗺️ 地圖頁
- 切換地圖類型：設置 → 顯示 → 地圖類型（高德 / 高德衛星 / 矢量 / Carto 系列 / OSM 系列 / 地形系列 / 天地圖系列 / Esri）
- 開啟臺站聚合：地圖控制欄聚合開關
- 顯示 / 隱藏自身軌跡與選中臺站軌跡
- 頂部搜索框按呼號快速定位臺站，點擊臺站 Marker 查看詳情

### 🛰️ 臺站頁
- 頂部篩選晶片：全部 / 在線 / 移動 / 靜止 / 離線、移動 / 固定 / 中繼 / 氣象 / FMO / APRSlocus
- 點擊臺站進入詳情頁，查看完整信息、軌跡與轉發路徑
- 收藏常用臺站，快速訪問

### 💬 消息頁
- 會話列表：群聊（橙色群圖標 +「群」標籤）與單聊合併展示
- 單聊：直接輸入發送，自動帶消息確認
- 群聊：兩步嚮導建群（先填名稱 → 再選成員 / 先選人 → 再填內容）
- 收到群聊邀請時自動彈窗，可接受 / 拒絕

### 📦 數據包頁
- 原始模式：查看完整 APRS 報文，長按複製
- 解析模式：按類型篩選 + 搜索，直觀理解協議欄位
- 數據包歷史自動保存，支持分平臺刪除管理

### ⚙️ 設置頁
| 分區 | 主要選項 |
|------|----------|
| **電臺** | 呼號、SSID、符號、備註、顯示信息、網格、當前位置 |
| **定位 / 信標** | GPS 來源、信標開關、上報間隔、上報內容（速度 / 航向 / 電量）、手動定位、地圖選點 |
| **連接** | 伺服器地址、埠、Passcode、WebSocket URL、接收範圍過濾（經緯度 + 半徑）、最大臺站數 |
| **裝置** | 藍牙 / 序列埠 TNC（KISS / AX.25 HDLC 原始幀）、音效卡音訊（WASAPI / winmm、系統回環）、PKWDWPL 航點、Icom 電台直連、Hamlib rigctld（可沿用既有實例） |
| **顯示** | 深色模式、自定義主題色、語言切換、界面縮放、重新加載界面、地圖類型 |
| **數據** | 數據包 / 臺站 / 消息歷史管理 |
| **高級** | 開發者模式、重新運行設置嚮導、調試日誌、檢查更新 |

---

## 📡 信標與符號

### 信標示例

APRSlocus 發送的位置信標遵循 APRS 1.0 標準：

```
BG7LZQ-3>APALOC,TCPIP*:!2148.90N/11049.14E/> /A=000328 090/050 Bat:70% APRSlocus v2.2.20
```

- 路徑中的 `APALOC` 標識本臺站使用 APRSlocus 軟體
- 備註自動附帶高度（`/A=000328`）、航向 / 速度（`090/050`）、電量（`Bat:70%`）

### 符號說明

| 符號 | 含義 | 符號 | 含義 |
|------|------|------|------|
| `>` | 汽車 | `-` | 房屋 |
| `[` | 人 | `k` | 卡車 |
| `b` | 自行車 | `R` | 房車 |
| `W` | 氣象站 | `!` | 警局 |
| `i` | FMO 臺站 | `'` | 小型飛機 |

完整支持 **37 個官方符號表、3571 個標準圖標**，均以內置官方 PNG 展示。

---

## ⚙️ 技術棧

| 類別 | 技術 |
|------|------|
| **框架** | [Flutter](https://flutter.dev)（Dart 3.x） |
| **地圖** | [高德地圖](https://lbs.amap.com)（瓦片）、[天地圖](https://www.tianditu.gov.cn)（瓦片）、[flutter_map](https://pub.dev/packages/flutter_map)、[vector_map_tiles](https://pub.dev/packages/vector_map_tiles)、Carto、OpenStreetMap、OpenTopoMap、Esri ArcGIS |
| **網絡** | APRS-IS（TCP Socket / WebSocket） |
| **協議** | APRS 1.0（位置 / 消息 / 氣象 / 狀態 / 物體 / Mic-E 等） |
| **鏈路層** | KISS / AX.25 HDLC 原始幀（自動辨識位填充 / 已去填充） |
| **音訊** | Windows WASAPI（優先）+ winmm 回退；WAV 檔案模式 |
| **電台控制** | Hamlib rigctld（TCP；可沿用已執行實例） |
| **定位** | Android FusedLocationProvider + 前臺服務 |
| **國際化** | flutter_localizations + ARB（簡體中文 / 繁體中文 / English） |
| **CI / 發版** | GitHub Actions（Windows / Android / iOS / Deepin 25 雙架構建置 + Release 自動發版） |

---

## 🗂️ 項目結構

```
APRSLocus/
├── lib/                      # Flutter 應用源碼
│   ├── main.dart             # 入口
│   ├── app.dart              # 應用根組件（主題 / 語言 / 縮放）
│   ├── home_page.dart        # 主界面（5 Tab：地圖 / 臺站 / 消息 / 數據包 / 設置）
│   ├── map_page.dart         # 地圖頁
│   ├── vector_map.dart       # 矢量地圖（flutter_map）
│   ├── tile_map.dart         # 瓦片地圖（高德 / Carto / OSM / 地形 / 天地圖 / Esri）
│   ├── stations_page.dart    # 臺站列表
│   ├── station_detail.dart   # 臺站詳情
│   ├── messages_page.dart    # 消息頁（單聊 + 群聊）
│   ├── packets_page.dart     # 原始數據包頁
│   ├── log_page.dart         # 調試日誌頁
│   ├── oobe_page.dart        # 首次啟動引導嚮導
│   ├── settings_page.dart    # 設置首頁
│   ├── settings_pages.dart   # 各設置子頁
│   ├── check_update_page.dart# 檢查更新頁
│   ├── about_page.dart       # 關於頁
│   ├── sponsor_page.dart     # 贊助與鳴謝頁
│   ├── tnc_framing.dart      # KISS / AX.25 HDLC 原始幀編解碼
│   ├── state.dart            # 全局狀態（連接 / 信標 / 消息 / 設置）
│   ├── models.dart           # 數據模型（臺站 / 消息 / 群聊 / 符號）
│   ├── services.dart         # 定位服務 + APRS 包格式化
│   ├── aprs_parse.dart       # APRS 報文解析
│   ├── coord.dart            # WGS-84 / GCJ-02 坐標轉換
│   ├── theme.dart            # 主題與樣式
│   ├── l10n/                 # 國際化資源（中 / 英）
│   └── net/                  # APRS-IS / Icom LAN / WASAPI + winmm / TNC / rigctld
├── android/                  # Android 工程
├── ios/                      # iOS 工程
├── linux/                    # Linux 工程
├── macos/                    # macOS 工程
├── windows/                  # Windows 工程（含 windows/audio WASAPI 原生 DLL）
├── web/                      # Web 工程
├── assets/                   # 資源（符號圖標 / 地圖頁 / Logo 等）
├── APRSicon/                 # APRS 官方符號圖標庫（37 表 3571 圖標）
├── tool/                     # 構建 / 版本同步腳本
├── .github/workflows/        # CI：構建發版 + 測試
├── installer.iss             # Inno Setup 安裝腳本
├── pubspec.yaml              # 依賴與資源聲明
└── CHANGELOG.md              # 更新日誌
```

---

## 🔨 從源碼構建

### 環境要求
- Flutter 3.x（stable 通道）
- Dart SDK ^3.13.1
- Android：JDK 17、Android SDK
- Windows：Visual Studio（C++ 桌面開發）、[Inno Setup](https://jrsoftware.org/isinfo.php)（打包安裝程序）

### 通用步驟
```bash
git clone https://github.com/dariondong/APRSLocus.git
cd APRSLocus
flutter pub get
```

### 構建 Windows 安裝包
```bash
flutter build windows --release
# 使用 Inno Setup 打包（版本號自動跟隨 pubspec.yaml）
ISCC /DMyAppVersion=2.2.20 installer.iss
```

### 構建 Android APK
```bash
flutter build apk --release
# 產物：build/app/outputs/flutter-apk/app-release.apk
```

### 建置 Linux DEB（Deepin 25）
在對應架構的 Deepin 25 上原生建置，不可將 amd64 產物改名為 arm64：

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
# 產物：output/linux/*.deb 與 *.deb.sha256
```

版本取自 `pubspec.yaml`，保留建置號並以 Debian 的 `~` 表示預發布版本。腳本驗證所有 ELF 架構、保留完整 Flutter 資源 / 外掛 / SQLite，並用 `dpkg-shlibdeps` 產生執行依賴。[Linux 工作流程](.github/workflows/linux-build.yml) 在固定摘要的官方 Deepin 25 容器內，分別使用原生 amd64 / arm64 runner 建置、安裝並以非 root 使用者檢查桌面啟動；ARM64 從固定 Flutter 原始碼版本啟動 SDK，不依賴僅有 x64 的 Linux SDK 壓縮包。也可單獨手動執行工作流程。

### 一鍵打包（Windows PowerShell）
```bash
# 自動同步版本 + 構建 APK / 安裝包 + Inno Setup 打包
./tool/build_all.ps1
```

### iOS（無籤名編譯）
```bash
flutter build ios --release --no-codesign
```

### 版本號
- 應用版本統一維護於 `pubspec.yaml`（`version: 2.2.20+20220`）
- 打 `v*` tag 推送後，[GitHub Actions](.github/workflows/build-release.yml) 自動建置 Windows / Android / iOS / Deepin 25（amd64、arm64）並發布 Release，更新日誌自動從 `CHANGELOG.md` 提取

---

## ❓ 常見問題

<details>
<summary><b>Q：為什麼收不到消息 / 無法收發消息？</b></summary>

絕大多數情況是 **Passcode 未驗證**。密碼填 `-1` 只能連接，不能正常收發消息。請到 [APRS Passcode 查詢](https://aprs.cool/AprsPG) 生成自己的 Passcode 並填入"連接設置"。登錄後若伺服器返回 `unverified`，主頁頂部會出現黃色警告橫幅，點擊"去設置"即可直達修改。
</details>

<details>
<summary><b>Q：Passcode 該怎麼設置？</b></summary>

在 OOBE 第 6 步或"設置 → 連接"中，用你的**完整呼號（含 SSID 後綴，如 BG7LZQ-3）**查詢生成 Passcode 後填入即可。
</details>

<details>
<summary><b>Q：連接失敗 / 頻繁掉線？</b></summary>

應用內置漸進式重連（8 → 16 → 32 → 60 秒）。若持續失敗，請檢查網路，並確認**你填寫的**伺服器位址與連接埠是否正確（預設留空＝不連線任何伺服器），或在「連線設定」中更換伺服器後點擊「重新連線」。
</details>

<details>
<summary><b>Q：手機上收不到周邊臺站？</b></summary>

檢查"接收篩選"是否勾選了目標國家 / 地區，並確認接收範圍（經緯度 + 半徑）覆蓋你的位置。默認只接收中國（B 開頭）臺站。
</details>

<details>
<summary><b>Q：後臺定位會一直耗電嗎？</b></summary>

Android 端使用前臺服務持續定位以保持 APRS 在線，可在"定位 / 信標"設置中調整上報間隔，或關閉信標上報、按需手動上報來降低耗電。通知欄可一鍵"退出"應用。
</details>

<details>
<summary><b>Q：「在奧維地圖開啟」沒有反應？</b></summary>

需要在本機奧維互動地圖裡開啟 Web 第三方介面：**設定 → 進階 → Web 第三方介面**，預設連接埠 `57699`，並保持奧維執行。APRSLocus 會透過 `ws://127.0.0.1:57699` 註冊，然後送出地圖位置和臨時標籤。連線失敗時會自動複製臺站座標，可直接貼到奧維搜尋框；奧維的 Web 介面部分版本需要 VIP。
</details>

<details>
<summary><b>Q：Windows 上地圖顯示異常？</b></summary>

建議在"顯示 → 地圖類型"中切換為**矢量地圖**（無需 API Key，兼容性最好）；或切換到 Carto / OSM / Esri 等國際圖源。
</details>

<details>
<summary><b>Q：Windows 提示序列埠被占用 / 兩個程式不能同時連電台？</b></summary>

Windows 的 COM 埠是**獨占裝置**：一個程式開啟後，另一個程式再開同一個埠一定失敗。`com0com` 之類的虛擬序列埠對或埠鏡像**不能讓兩個程式同時開啟同一個實體序列埠**，只會多出兩個虛擬端點。

正確做法是只讓**一個**程式持有序列埠，其他程式透過 TCP 共用：

1. 只執行一份 rigctld，例如 PMR-171（CAT 相容 FT-817）：
   ```bat
   rigctld -m 1020 -r COM4 -s 9600 -t 4532
   ```
2. APRSLocus 開啟「由 APRSLocus 啟動」+「沿用已執行的 rigctld」；
3. WSJT-X / flrig / HRD 等不要再直接選 COM4，改為連線 `127.0.0.1:4532`。

如果序列埠被其他程式直接占著，APRSLocus 會明確提示「序列埠被占用」，而不是只報一個模糊的啟動失敗。
</details>

<details>
<summary><b>Q：音效卡有聲音，但解不出報文 / 電平表不刷新？</b></summary>

先在「設定 → 裝置 → 音訊（音效卡）」確認：

- Windows 優先使用 **WASAPI**（失敗會自動回退 winmm）；WASAPI 會把 48kHz / 立體聲 / 32bit float 自動轉成 AFSK 需要的 22050Hz 單聲道，虛擬音效卡不再是必需。
- 「擷取裝置」要選電台 / USB 音效卡的**輸入**；插拔 USB 後重新點一次「擷取裝置」會重新掃描。
- PMR-171 等 SDR 電台要把 USB 音效卡輸出模式設為 **USB**，不要選 **SDR / IQ**，否則軟體收到的是 IQ 資料，不是解調後音訊。
- 電平表已改成即時訂閱擷取電平（約 15Hz），會跟隨音訊流跳動；如果一直是 0，檢查 Windows 麥克風隱私權限和電台音量。
</details>

<details>
<summary><b>Q：覆蓋安裝提示籤名衝突 / 版本降級？</b></summary>

自 1.5.2 起 Android 使用正式 release 籤名，CI 與本地籤名一致，直接覆蓋安裝即可。若從更老版本升級，請卸載後重裝。
</details>

---

## 🙏 致謝與貢獻

- [高德地圖](https://lbs.amap.com) — 地圖瓦片 / JS API 服務
- [天地圖](https://www.tianditu.gov.cn) — 國家地理信息公共服務平臺底圖瓦片
- [APRS-IS](https://aprs-is.net) — 全球 APRS 數據網絡
- [flutter_map](https://pub.dev/packages/flutter_map) / [vector_map_tiles](https://pub.dev/packages/vector_map_tiles) — 矢量地圖渲染
- [OpenFreeMap](https://openfreemap.org) — 免費矢量瓦片底圖
- **BD3QID** — 國際化（i18n）貢獻
- **BA4UAX** — 繁體中文翻譯
- **BA7KSM** — 翻譯、底層程式碼最佳化（大幅提升效能）
- **imThree** — Bug 提交與反饋
- **清零（BG2HCB）** — 設置頁代碼優化
- **測試成員**：BG7PGW、BG7LMW、BG7OSL、BD3QID
- **AI 算力支持**：BA3RZL 養生
- 所有業餘無線電愛好者的支持與反饋

如果你覺得本項目有幫助，歡迎 **Star** 支持；也歡迎通過 Issue / PR 參與貢獻。贊助支持請見應用內"關於 → 贊助與鳴謝"（微信讚賞碼）。

---

## 💬 社區與反饋

| 渠道 | 地址 |
|------|------|
| **GitHub 倉庫** | https://github.com/dariondong/APRSLocus |
| **官網** | https://aprslocus.theez.top/ |
| **GitCode 倉庫** | https://gitcode.com/DarionDong/APRSLocus |
| **作者網站** | https://theez.top |
| **QQ 交流群** | https://qm.qq.com/q/8pL6vc5YA0 |

---

> **免責聲明**：本軟體僅供業餘無線電愛好者學習交流使用，請遵守當地無線電管理法規，取得合法操作資格後使用。

---

## 📄 許可證

本項目採用 [GNU General Public License v3.0](LICENSE) 開源協議。

Copyright (C) BG7LZQ (Darion)

本程序為自由軟體：你可以依據自由軟體基金會發布的 GNU 通用公共許可證第 3 版或（依你的選擇）任何更新版本重新分發和/或修改本程序。

本程序以希望其有用的方式分發，但不帶任何保證；甚至沒有隱含的適銷性或特定用途適用性保證。詳見 [GNU 通用公共許可證](LICENSE)。

### 第三方組件與許可

本項目的完整第三方許可清單由 Flutter 的 `LicenseRegistry` **自動彙總**：應用內 **設定 → 關於 → 開源許可** 可查看隨包發布的全部第三方程式與 pub 依賴的許可原文。

| 組件 | 許可 / 說明 |
|---|---|
| Flutter / Dart SDK | BSD-3-Clause |
| Material Icons | Apache-2.0 |
| flutter_map、vector_map_tiles | 各自包內 LICENSE（BSD 系） |
| webview_flutter、url_launcher、shared_preferences、path_provider、sqflite、sqflite_common_ffi、sqlite3_flutter_libs、markdown、intl、flutter_svg、gbk_codec、ffi、web_socket_channel | 各自包內 LICENSE；完整清單見應用內「開源許可」 |
| 其他 pub 依賴 | 見 `pubspec.yaml`、各包 LICENSE 與應用內「開源許可」 |

> 各第三方組件仍歸其作者所有；本項目僅按各自的許可運用，未改變其許可。

### 地圖、資料與服務來源

- **地圖圖磚**：© OpenStreetMap contributors（ODbL）、高德地圖、CARTO、Esri、OpenTopoMap、OpenFreeMap 等；地圖資料、樣式與商標歸各提供方，使用須遵守其署名與條款。
- **天氣**：和風天氣 QWeather（使用者自行填寫 API Host/Key，依 QWeather 條款使用）。
- **短波傳播**：hamqsl.com / N0NBH solar 資料，僅作來源說明，不構成本項目對這些資料的授權。
- **APRS 網路**：APRS-IS、APRSNETCN、清鈴等伺服器及各自 iGate 營運方；封包由使用者依自身設定發送，須遵守業餘無線電法規與各網路使用條款。
- **外部查詢**：QRZ、aprs.fi、APRS.tv、奧維地圖等僅為外鏈跳轉，內容與條款歸各自站點。

### 使用者條款與隱私

- 使用者條款（簡體中文）：https://aprslocus.theez.top/terms.html
- 使用者條款（繁體中文）：https://aprslocus.theez.top/zh-TW/terms.html
- Terms of Service (English)：https://aprslocus.theez.top/en/terms.html
- 定位、封包、日誌與設定預設保存在本機；只有使用者主動啟用連線、雲端同步、閘道、中繼或智慧代理時，相關資料才會依所選鏈路傳送到對應伺服器或第三方服務。本項目不含廣告或第三方分析 SDK。
- 具體的資料範圍、使用者責任與免責條款以上述使用者條款為準。

### 商標與免責

- APRS 名稱與相關標識的權利歸其權利人所有；泉盛 / UV-K10 Pro、Icom、Kenwood、Yaesu 等產品名稱與商標歸各自廠商。本項目與上述廠商無隸屬、贊助或背書關係。
- 本項目依 GPLv3 分發，發布產物（APK / IPA / EXE / deb）適用同一許可；第三方組件仍適用其各自許可。
- 本軟體僅供業餘無線電愛好者學習交流使用，請遵守當地無線電管理法規並取得合法操作資格；因使用本軟體產生的射頻發射、資料上傳與法律責任由使用者自行承擔。
