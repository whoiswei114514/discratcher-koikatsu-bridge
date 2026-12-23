# Discratcher Koikatsu Bridge

<p align="center">
  <a href="README.md">English</a> | <a href="README.zh-CN.md">简体中文</a> | 正體中文
</p>

[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)

面向《戀活 Sunshine》（`KoikatsuSunshine` / `CharaStudio`）及相容 BepInEx 5 作品的單檔 C# 5 外掛，同時也是面向 Windows 平台的 [Schema v1](https://github.com/whoiswei114514/Discratcher/blob/main/docs/PLUGIN_SPEC.zh-CN.md) 外部連動外掛，可將角色模型、貼圖、動作、雙背景透明去背擷取與動畫影格序列直接匯入 **[Discratcher](https://github.com/whoiswei114514/Discratcher)**，並支援 **即時工作區同步（Live Workspace Sync）**。可直接使用 Windows 內建 `.NET Framework64 v4.0.30319 csc.exe` 編譯，無須安裝 .NET SDK。

- 主程式分支（Schema v1 外掛宿主）：[`whoiswei114514/Discratcher`](https://github.com/whoiswei114514/Discratcher)
- 上游原專案：[`POPCORNBOOM/Discratcher`](https://github.com/POPCORNBOOM/Discratcher)
- 姊妹外掛（Blender 4.0–4.5+）：[`whoiswei114514/discratcher-blender-bridge`](https://github.com/whoiswei114514/discratcher-blender-bridge)

---

## 核心功能

1. **帶貼圖 3D GLB 模型匯出（純 C# 二進位 glTF 2.0 建構器）**
   - 支援 `_ColorMask` + `_Color` / `_Color2` / `_Color3` 貼圖著色合成與蒙皮網格（`SkinnedMeshRenderer`）烘焙。
   - 自動處理正面朝向對齊與右手座標系轉換（`-X` / `1-v` UV 翻轉），無須外部依賴。
   - 支援剛體動作取樣（`TurnTable` 轉盤旋轉與 Studio `Timeline` 時間軸取樣）供光雕視差運算。
2. **黑白雙背景差異去背透明圖擷取**
   - 使用純黑與純白雙背景算圖差值法重建真實 Alpha 通道，支援現行視口或自動正面攝影機視角，產出乾淨透明 RGBA PNG。
3. **多影格動畫序列輸出（`4–40` frames，`256–1024` px）**
   - 支援 `TIMELINE`（Studio Timeline 外掛）、`ANIMATOR`（角色 Animator 狀態播放）與 `TURNTABLE`（3D 轉盤繞行）。
4. **即時工作區同步（Live Workspace Sync）**
   - 於遊戲或 CharaStudio 中按 **`F10`** 開啟浮動 IMGUI 視窗（GUID：`dev.popcornboom.discratcher.koikatsu`）。
   - 開啟即時同步後透過 `koikatsu:live:*` `sourceKey` 自動原地更新 Discratcher 場景，保留既有的位置與光雕參數。

---

## 安裝方式

### 方式 A：在 Discratcher 外掛管理器中一鍵安裝（推薦）

1. 於 Windows 版 Discratcher 的 **設定 → 外掛（Settings → Plugins）** 中填入 `whoiswei114514/discratcher-koikatsu-bridge`（或倉庫連結／離線 `.zip` 檔）並點擊 **安裝**。
2. 在外掛卡片內指定包含 BepInEx 5 的遊戲目錄（如未自動偵測到），點擊 **編譯並安裝 BepInEx 外掛**，Discratcher 會呼叫 Windows `.NET Framework csc.exe` 將原始碼編譯為 `BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll`。
3. 可直接在卡片內點擊 **啟動 CharaStudio** 或 **啟動遊戲本體**，進入場景後按 **`F10`** 開啟浮動視窗使用。

### 方式 B：從 GitHub Releases 手動安裝至遊戲目錄

1. 確認遊戲目錄已安裝 **BepInEx 5.x**（具有 `BepInEx\core\BepInEx.dll`）。
2. 前往 [Releases](https://github.com/whoiswei114514/discratcher-koikatsu-bridge/releases) 下載最新版本。
3. 複製 `.dll` 至 `<遊戲目錄>\BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll`。
4. 啟動 `CharaStudio.exe` 或 `KoikatsuSunshine.exe`，進入場景後按 **`F10`** 呼叫 Discratcher 橋接面板。

### 方式 C：手動從原始碼編譯

```powershell
.\build.ps1 -GameDir "<PathToKoikatsuSunshine>"
```

---

## 相容性說明

- 已針對 **Koikatsu Sunshine** / **CharaStudio**（Unity 2019.4 / BepInEx 5.4.x）實機測試，亦相容 Koikatsu Party / Koikatu（支援模組化 `UnityEngine*.dll` 與單體 `UnityEngine.dll`）。
- 原始碼採用純 **C# 5** 語法編寫，無須安裝 `.NET SDK` 即可由 Windows 內建 `.NET Framework64 v4.0.30319 csc.exe` 零警告編譯。

---

## MCP 自聲明

本外掛遵循 [Discratcher PLUGIN_SPEC](https://github.com/whoiswei114514/Discratcher/blob/main/docs/PLUGIN_SPEC.zh-CN.md)，於 `discratcher-plugin.json` 中自聲明 `koikatsu_launch_studio`、`koikatsu_launch_game` 與 `discratcher://plugin/discratcher-koikatsu-bridge/guide`，供 `discratcher-mcp-plugin` 零合併自動發現。

## 開源授權

本專案依循上游 [`POPCORNBOOM/Discratcher`](https://github.com/POPCORNBOOM/Discratcher) 的強傳染性授權條款，採用 **GNU General Public License v3.0 or later（`GPL-3.0-or-later`）** 開源（同時相容 BepInEx 5 的 `LGPL-2.1` 授權）。詳見 [LICENSE](./LICENSE)。
