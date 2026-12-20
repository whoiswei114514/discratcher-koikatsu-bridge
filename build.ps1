# SPDX-License-Identifier: LicenseRef-GPLv3-NC-1.0
# Build DiscratcherKoikatsuBridge.dll from source against a local BepInEx 5 Koikatsu installation.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$GameDir,

    [string]$OutPath
)

$ErrorActionPreference = 'Stop'

$resolvedGameDir = (Resolve-Path -LiteralPath $GameDir).Path
$bepInExDll = Join-Path $resolvedGameDir 'BepInEx\core\BepInEx.dll'
if (-not (Test-Path -LiteralPath $bepInExDll)) {
    throw "BepInEx 5 core DLL not found at: $bepInExDll"
}

$managedCandidates = @(
    'CharaStudio_Data',
    'KoikatsuSunshine_Data',
    'Koikatu_Data',
    'Koikatsu Party_Data'
)
$managedDir = $null
foreach ($dirName in $managedCandidates) {
    $cand = Join-Path (Join-Path $resolvedGameDir $dirName) 'Managed'
    if ((Test-Path -LiteralPath $cand) -and (Test-Path -LiteralPath (Join-Path $cand 'UnityEngine.dll'))) {
        $managedDir = $cand
        break
    }
}
if (-not $managedDir) {
    foreach ($sub in Get-ChildItem -LiteralPath $resolvedGameDir -Directory -Filter '*_Data') {
        $cand = Join-Path $sub.FullName 'Managed'
        if ((Test-Path -LiteralPath $cand) -and (Test-Path -LiteralPath (Join-Path $cand 'UnityEngine.dll'))) {
            $managedDir = $cand
            break
        }
    }
}
if (-not $managedDir) {
    throw "Could not locate *_Data\Managed\UnityEngine.dll inside: $resolvedGameDir"
}

$cscCandidates = @(
    (Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'),
    (Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\csc.exe')
)
$csc = $cscCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $csc) {
    throw '.NET Framework v4.0.30319 csc.exe was not found on this machine.'
}

if ([string]::IsNullOrWhiteSpace($OutPath)) {
    $OutPath = Join-Path $resolvedGameDir 'BepInEx\plugins\DiscratcherBridge\DiscratcherKoikatsuBridge.dll'
}
$outDir = Split-Path -Parent $OutPath
if (-not [string]::IsNullOrWhiteSpace($outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

# Only reference BepInEx.dll and UnityEngine*.dll; omit Managed System*.dll to avoid CS1703 duplicates.
$unityRefNames = @(
    'UnityEngine.dll',
    'UnityEngine.CoreModule.dll',
    'UnityEngine.IMGUIModule.dll',
    'UnityEngine.InputLegacyModule.dll',
    'UnityEngine.ImageConversionModule.dll',
    'UnityEngine.AnimationModule.dll'
)
$refs = New-Object System.Collections.Generic.List[string]
$refs.Add("/r:$bepInExDll")
foreach ($refName in $unityRefNames) {
    $refPath = Join-Path $managedDir $refName
    if (Test-Path -LiteralPath $refPath) {
        $refs.Add("/r:$refPath")
    }
}

$srcFile = Join-Path $PSScriptRoot 'src\DiscratcherKoikatsuBridge.cs'
if (-not (Test-Path -LiteralPath $srcFile)) {
    throw "Plugin source not found at: $srcFile"
}

$cscArgs = @(
    '/nologo',
    '/codepage:65001',
    '/target:library',
    '/optimize+',
    '/warnaserror+'
) + $refs.ToArray() + @(
    "/out:$OutPath",
    $srcFile
)

& $csc @cscArgs
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $OutPath)) {
    throw "csc.exe failed with exit code $LASTEXITCODE"
}

Write-Output "Built plugin successfully: $OutPath"
