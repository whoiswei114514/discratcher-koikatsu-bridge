# Discratcher Koikatsu Bridge

<p align="center">
  <a href="README.md">English</a> | 简体中文 | <a href="README.zh-TW.md">正體中文</a>
</p>

[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)

面向《恋活 Sunshine》（`KoikatsuSunshine` / `CharaStudio`）及兼容 BepInEx 5 作品的单文件 C# 5 插件，也是面向 Windows 平台的 [Schema v1](https://github.com/whoiswei114514/Discratcher/blob/main/docs/PLUGIN_SPEC.zh-CN.md) 外部联动插件，可将角色模型、贴图、动作、双背景透明去背截图与动画帧序列直接导出至 **[Discratcher](https://github.com/whoiswei114514/Discratcher)**，并支持 **实时工作区同步（Live Workspace Sync）**。可直接使用 Windows 内置 `.NET Framework64 v4.0.30319 csc.exe` 编译，无需安装 .NET SDK。

- 主程序分支（Schema v1 插件宿主）：[`whoiswei114514/Discratcher`](https://github.com/whoiswei114514/Discratcher)
- 上游原项目：[`POPCORNBOOM/Discratcher`](https://github.com/POPCORNBOOM/Discratcher)
- 姊妹插件（Blender 4.0–4.5+）：[`whoiswei114514/discratcher-blender-bridge`](https://github.com/whoiswei114514/discratcher-blender-bridge)

---

## 核心功能

1. **带贴图 3D GLB 模型导出（纯 C# 二进制 glTF 2.0 构建器）**
   - 支持 `_ColorMask` + `_Color` / `_Color2` / `_Color3` 贴图着色合成与蒙皮网格（`SkinnedMeshRenderer`）烘焙。
   - 自动处理正面朝向对齐与右手坐标系转换（`-X` / `1-v` UV 翻转），无需外部依赖。
   - 支持刚体运动采样（`TurnTable` 转盘旋转与 Studio `Timeline` 时间轴采样）用于光雕视差运算。
2. **黑白双背景差异去背透明图捕获**
   - 通过纯黑与纯白双背景渲染差值法重建真实 Alpha 通道，支持当前视口或自动正面摄像机视角，输出干净透明的 RGBA PNG。
3. **多帧动画序列导出（`4–40` 帧，`256–1024` px）**
   - 支持 `TIMELINE`（Studio Timeline 插件）、`ANIMATOR`（角色 Animator 动画状态播放）与 `TURNTABLE`（3D 转盘环绕）。
4. **实时工作区同步（Live Workspace Sync）**
   - 在游戏或 CharaStudio 中按 **`F10`** 打开浮动 IMGUI 窗口（GUID：`dev.popcornboom.discratcher.koikatsu`）。
   - 开启实时同步后通过 `koikatsu:live:*` `sourceKey` 自动原地更新 Discratcher 场景，保留既有的位置与光雕参数。

---

## 安装方式

### 方式 A：在 Discratcher 插件管理器中一键安装（推荐）

1. 在 Windows 版 Discratcher 的 **设置 → 插件（Settings → Plugins）** 中填入 `whoiswei114514/discratcher-koikatsu-bridge`（或仓库链接／离线 `.zip` 包）并点击 **安装**。
2. 在插件卡片内指定包含 BepInEx 5 的游戏目录（若未自动探测到），点击 **编译并安装 BepInEx 插件**，Discratcher 会调用 Windows `.NET Framework csc.exe` 将源码编译为 `BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll`。
3. 可直接在卡片内点击 **启动 CharaStudio** 或 **启动游戏本体**，进入场景后按 **`F10`** 打开浮动面板即可使用。

### 方式 B：从 GitHub Releases 手动安装至游戏目录

1. 确认游戏目录已安装 **BepInEx 5.x**（存在 `BepInEx\core\BepInEx.dll`）。
2. 前往 [Releases](https://github.com/whoiswei114514/discratcher-koikatsu-bridge/releases) 下载最新版本。
3. 将 `.dll` 复制至 `<游戏目录>\BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll`。
4. 启动 `CharaStudio.exe` 或 `KoikatsuSunshine.exe`，进入场景后按 **`F10`** 呼出 Discratcher 桥接面板。

### 方式 C：手动从源码编译

```powershell
.\build.ps1 -GameDir "<PathToKoikatsuSunshine>"
```

---

## 兼容性说明

- 已针对 **Koikatsu Sunshine** / **CharaStudio**（Unity 2019.4 / BepInEx 5.4.x）实机测试，同时兼容 Koikatsu Party / Koikatu（支持拆分后的 `UnityEngine*.dll` 与单文件 `UnityEngine.dll`）。
- 源码严格遵循纯 **C# 5** 语法编写，无需安装 .NET SDK 即可使用 Windows 内置 `.NET Framework64 v4.0.30319 csc.exe` 零警告编译。

---

## MCP 自声明

本插件遵循 [Discratcher PLUGIN_SPEC](https://github.com/whoiswei114514/Discratcher/blob/main/docs/PLUGIN_SPEC.zh-CN.md)，在 `discratcher-plugin.json` 中自声明 `koikatsu_launch_studio`、`koikatsu_launch_game` 与 `discratcher://plugin/discratcher-koikatsu-bridge/guide`，供 `discratcher-mcp-plugin` 零合并自动发现。

## 开源许可

本插件依循上游 [`POPCORNBOOM/Discratcher`](https://github.com/POPCORNBOOM/Discratcher) 的强传染性开源条款，采用 **GNU General Public License v3.0 or later（`GPL-3.0-or-later`）** 开源（同时兼容 BepInEx 5 的 `LGPL-2.1` 许可）。详见 [LICENSE](./LICENSE)。
