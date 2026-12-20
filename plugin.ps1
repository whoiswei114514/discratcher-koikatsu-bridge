# SPDX-License-Identifier: LicenseRef-GPLv3-NC-1.0
param(
    [Parameter(Position = 0)]
    [ValidateSet('status', 'install', 'uninstall', 'launch')]
    [string]$Action = 'status'
)

[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$OutputEncoding = [Console]::OutputEncoding
$ErrorActionPreference = 'Stop'

function Emit-Json([hashtable]$Obj) {
    $json = $Obj | ConvertTo-Json -Depth 10 -Compress
    [Console]::Out.WriteLine($json)
}

function Fail-Json([string]$Message) {
    Emit-Json @{ ok = $false; error = $Message }
    exit 1
}

function Resolve-GameDir {
    $fromEnv = $env:DISCRATCHER_HOST_PATH
    if (-not [string]::IsNullOrWhiteSpace($fromEnv)) {
        $cand = $fromEnv.Trim()
        if (Test-Path -LiteralPath $cand -PathType Container) {
            return (Resolve-Path -LiteralPath $cand).Path
        }
        if (Test-Path -LiteralPath $cand -PathType Leaf) {
            return (Split-Path -Parent (Resolve-Path -LiteralPath $cand).Path)
        }
    }

    $roots = @()
    if (${env:ProgramFiles(x86)}) { $roots += (Join-Path ${env:ProgramFiles(x86)} 'Steam\steamapps\common') }
    if ($env:ProgramFiles) {
        $roots += (Join-Path $env:ProgramFiles 'Steam\steamapps\common')
        $roots += (Join-Path $env:ProgramFiles 'Illusion')
    }

    foreach ($root in $roots) {
        if (-not (Test-Path -LiteralPath $root -PathType Container)) { continue }
        $dirs = Get-ChildItem -LiteralPath $root -Directory -Filter 'Koikatsu*' -ErrorAction SilentlyContinue
        foreach ($d in $dirs) {
            if ((Test-Path -LiteralPath (Join-Path $d.FullName 'BepInEx\core\BepInEx.dll')) -or
                (Test-Path -LiteralPath (Join-Path $d.FullName 'CharaStudio.exe'))) {
                return $d.FullName
            }
        }
    }
    return $null
}

function Get-LaunchExecutables([string]$GameDir) {
    $map = @{}
    if (-not $GameDir -or -not (Test-Path -LiteralPath $GameDir -PathType Container)) { return $map }
    $studio = Join-Path $GameDir 'CharaStudio.exe'
    if (Test-Path -LiteralPath $studio -PathType Leaf) {
        $map['studio'] = $studio
    }
    foreach ($name in @('KoikatsuSunshine.exe', 'KoikatsuSunshine_64.exe', 'Koikatu.exe', 'Koikatsu Party.exe', 'InitSetting.exe')) {
        $exe = Join-Path $GameDir $name
        if (Test-Path -LiteralPath $exe -PathType Leaf) {
            $map['game'] = $exe
            break
        }
    }
    return $map
}

$pluginDir = if (-not [string]::IsNullOrWhiteSpace($env:DISCRATCHER_PLUGIN_DIR)) { $env:DISCRATCHER_PLUGIN_DIR } else { $PSScriptRoot }
$gameDir = Resolve-GameDir
$bepInExOk = [bool]($gameDir -and (Test-Path -LiteralPath (Join-Path $gameDir 'BepInEx\core\BepInEx.dll') -PathType Leaf))
$dllPath = if ($gameDir) { Join-Path $gameDir 'BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll' } else { $null }
$addonOk = [bool]($dllPath -and (Test-Path -LiteralPath $dllPath -PathType Leaf))
$exes = Get-LaunchExecutables $gameDir
$targets = @()
if ($exes.ContainsKey('studio')) { $targets += 'studio' }
if ($exes.ContainsKey('game')) { $targets += 'game' }

switch ($Action) {
    'status' {
        $detail = if (-not $gameDir) {
            'Koikatsu / CharaStudio folder not found. Select the game directory manually.'
        } elseif (-not $bepInExOk) {
            'Game folder detected, but BepInEx 5 (BepInEx\core\BepInEx.dll) is missing.'
        } elseif ($addonOk) {
            'BepInEx 5 and DiscratcherKoikatsuBridge.dll are installed and ready.'
        } else {
            'BepInEx 5 detected; DiscratcherKoikatsuBridge.dll is not built/installed yet.'
        }
        $detailZh = if (-not $gameDir) {
            '未检测到游戏目录，请手动选择包含 CharaStudio / 游戏本体的目录。'
        } elseif (-not $bepInExOk) {
            '已检测到游戏目录，但缺少 BepInEx 5（未找到 BepInEx\core\BepInEx.dll）。'
        } elseif ($addonOk) {
            '已检测到 BepInEx 5，DiscratcherKoikatsuBridge.dll 已编译部署就绪。'
        } else {
            '已检测到 BepInEx 5，尚未编译安装 DiscratcherKoikatsuBridge.dll。'
        }
        Emit-Json @{
            ok = $true
            hostDetected = [bool]$gameDir
            hostPath = $gameDir
            addonInstalled = $addonOk
            launchTargets = $targets
            detail = $detail
            detailZh = $detailZh
        }
    }

    'install' {
        if (-not $gameDir) {
            Fail-Json 'Koikatsu / CharaStudio folder not configured. Choose the game directory first.'
        }
        if (-not $bepInExOk) {
            Fail-Json "BepInEx 5 core DLL not found inside: $gameDir"
        }
        $buildScript = Join-Path $pluginDir 'build.ps1'
        if (-not (Test-Path -LiteralPath $buildScript -PathType Leaf)) {
            Fail-Json "Missing build.ps1 at: $buildScript"
        }

        try {
            $buildOut = & $buildScript -GameDir $gameDir -OutPath $dllPath *>&1 | Out-String
            if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
                Fail-Json "build.ps1 failed (exit $LASTEXITCODE): $buildOut"
            }
        } catch {
            Fail-Json "Failed to build Koikatsu bridge DLL: $($_.Exception.Message)"
        }

        if (-not (Test-Path -LiteralPath $dllPath -PathType Leaf)) {
            Fail-Json "Build completed without creating expected DLL: $dllPath"
        }

        Emit-Json @{
            ok = $true
            hostDetected = $true
            hostPath = $gameDir
            addonInstalled = $true
            launchTargets = $targets
            detail = 'Compiled and installed DiscratcherKoikatsuBridge.dll into BepInEx\plugins\DiscratcherBridge.'
            detailZh = '已编译并部署 DiscratcherKoikatsuBridge.dll 至 BepInEx\plugins\DiscratcherBridge。'
        }
    }

    'uninstall' {
        if (-not $gameDir) {
            Emit-Json @{
                ok = $true
                hostDetected = $false
                hostPath = $null
                addonInstalled = $false
                detail = 'Game folder not configured; nothing to remove.'
                detailZh = '未配置游戏目录，无需卸载。'
            }
            exit 0
        }
        if ($dllPath -and (Test-Path -LiteralPath $dllPath)) {
            Remove-Item -LiteralPath $dllPath -Force -ErrorAction Stop
        }
        $parent = Split-Path -Parent $dllPath
        if ($parent -and (Test-Path -LiteralPath $parent -PathType Container)) {
            $left = Get-ChildItem -LiteralPath $parent -Force -ErrorAction SilentlyContinue
            if (-not $left) {
                Remove-Item -LiteralPath $parent -Force -ErrorAction SilentlyContinue
            }
        }
        Emit-Json @{
            ok = $true
            hostDetected = $true
            hostPath = $gameDir
            addonInstalled = $false
            launchTargets = $targets
            detail = 'Removed DiscratcherKoikatsuBridge.dll from BepInEx plugins.'
            detailZh = '已从 BepInEx 插件目录移除 DiscratcherKoikatsuBridge.dll。'
        }
    }

    'launch' {
        if (-not $gameDir) {
            Fail-Json 'Koikatsu / CharaStudio folder not configured.'
        }
        $target = if (-not [string]::IsNullOrWhiteSpace($env:DISCRATCHER_LAUNCH_TARGET)) { $env:DISCRATCHER_LAUNCH_TARGET.Trim() } else { 'studio' }
        $exe = $exes[$target]
        if (-not $exe) {
            $exe = if ($target -eq 'studio') { $exes['game'] } else { $exes['studio'] }
        }
        if (-not $exe) {
            Fail-Json "No launch executable found for target '$target' inside: $gameDir"
        }
        Start-Process -FilePath $exe -WorkingDirectory $gameDir | Out-Null
        Emit-Json @{ ok = $true }
    }
}
