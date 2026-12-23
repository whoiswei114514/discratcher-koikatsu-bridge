# Discratcher Koikatsu Bridge

<p align="center">
  English | <a href="README.zh-CN.md">简体中文</a> | <a href="README.zh-TW.md">正體中文</a>
</p>

[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)

Single-file C# 5 BepInEx 5 plugin & [Schema v1](https://github.com/whoiswei114514/Discratcher/blob/main/docs/PLUGIN_SPEC.md) external Windows plugin for **Koikatsu Sunshine** / **CharaStudio** (and compatible BepInEx 5 titles) to export 3D textured GLB models, dual-background transparent RGBA renders, frame sequences, and real-time **Live Workspace Sync** directly to **[Discratcher](https://github.com/whoiswei114514/Discratcher)**. Compiled cleanly with Windows' built-in `.NET Framework64 v4.0.30319 csc.exe` (no .NET SDK required).

- Main Discratcher fork (Schema v1 plugin host): [`whoiswei114514/Discratcher`](https://github.com/whoiswei114514/Discratcher)
- Upstream project: [`POPCORNBOOM/Discratcher`](https://github.com/POPCORNBOOM/Discratcher)
- Companion bridge (Blender 4.0–4.5+): [`whoiswei114514/discratcher-blender-bridge`](https://github.com/whoiswei114514/discratcher-blender-bridge)

---

## Features

1. **Textured 3D GLB Exporter (Pure C# Binary glTF 2.0 Builder)**:
   - Supports `_ColorMask` + `_Color` / `_Color2` / `_Color3` shader texture compositing and `SkinnedMeshRenderer` baking.
   - Handles front-facing alignment and right-handed glTF coordinate conversion (`-X` / `1-v` UV flip) with zero external dependencies.
   - Supports rigid-body motion sampling (`TurnTable` orbital rotation and Studio `Timeline` sampling) for holographic parallax calculation.
2. **Dual-Background Difference Matte Transparent Capture**:
   - Captures pure-black and pure-white background renders to reconstruct true RGBA alpha channels from either the active viewport or an auto-framed front camera.
3. **Multi-Frame Animation Sequence Export (`4–40` frames, `256–1024` px)**:
   - Supports `TIMELINE` (Studio Timeline), `ANIMATOR` (character Animator clip playback), and `TURNTABLE` (3D turntable rotation).
4. **Live Workspace Sync**:
   - Press **`F10`** in-game or in CharaStudio to open the floating IMGUI window (`GUID: dev.popcornboom.discratcher.koikatsu`).
   - Updates the active Discratcher scene in place via `koikatsu:live:*` `sourceKey`, keeping existing positions and optical parameters intact.

---

## Installation

### Method A: One-Click Install in Discratcher Plugin Manager (Recommended)

1. Open **Settings → Plugins** in Discratcher on Windows, paste `whoiswei114514/discratcher-koikatsu-bridge` (or a release `.zip` URL / local archive), and click **Install**.
2. Set your Koikatsu / CharaStudio game folder if not auto-detected, then click **Build & Install BepInEx Plugin**; Discratcher compiles the source via Windows `.NET Framework csc.exe` into `BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll`.
3. Click **Launch CharaStudio** or **Launch Game** from the card and press **`F10`** once loaded.

### Method B: Manual Release Install

1. Ensure **BepInEx 5.x** is installed in your game directory (`BepInEx\core\BepInEx.dll` exists).
2. Download the latest release from [Releases](https://github.com/whoiswei114514/discratcher-koikatsu-bridge/releases).
3. Copy the DLL to `<GameDir>\BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll`.
4. Launch `CharaStudio.exe` or `KoikatsuSunshine.exe` and press **`F10`** to toggle the Discratcher Bridge overlay.

### Method C: Manual Source Build

```powershell
.\build.ps1 -GameDir "<PathToKoikatsuSunshine>"
```

---

## Compatibility

- Tested on **Koikatsu Sunshine** / **CharaStudio** (Unity 2019.4 / BepInEx 5.4.x), and compatible with Koikatsu Party / Koikatu (supports both split `UnityEngine*.dll` and monolithic `UnityEngine.dll` layouts).
- Written in strict **C# 5** syntax so it compiles with zero warnings on Windows' built-in `.NET Framework64 v4.0.30319 csc.exe`.

---

## MCP Self-Declaration

This plugin self-declares `koikatsu_launch_studio`, `koikatsu_launch_game`, and `discratcher://plugin/discratcher-koikatsu-bridge/guide` inside `discratcher-plugin.json` per [Discratcher PLUGIN_SPEC](https://github.com/whoiswei114514/Discratcher/blob/main/docs/PLUGIN_SPEC.md#d-mcp-declarative-mcp-support--zero-merge-extension-contract).

## License

In accordance with upstream [`POPCORNBOOM/Discratcher`](https://github.com/POPCORNBOOM/Discratcher), this project is licensed under **GNU General Public License v3.0 or later (`GPL-3.0-or-later`)** (compatible with BepInEx 5's `LGPL-2.1`). See [LICENSE](./LICENSE).
