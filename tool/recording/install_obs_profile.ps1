$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$templateRoot = Join-Path $PSScriptRoot 'obs'
$recordingPath = Join-Path $projectRoot 'recordings\raw'
$obsRoot = Join-Path $env:APPDATA 'obs-studio\basic'
$profileTarget = Join-Path $obsRoot 'profiles\Jelajah iPhone 16'
$sceneTarget = Join-Path $obsRoot 'scenes\Jelajah iPhone 16.json'

if (Get-Process obs64 -ErrorAction SilentlyContinue) {
    throw 'Close OBS before installing the isolated Jelajah profile.'
}

New-Item -ItemType Directory -Force -Path $recordingPath | Out-Null
New-Item -ItemType Directory -Force -Path $profileTarget | Out-Null
New-Item -ItemType Directory -Force -Path (Split-Path $sceneTarget) | Out-Null

$profileText = Get-Content -Raw (Join-Path $templateRoot 'basic.ini.template')
$profileText = $profileText.Replace('__RECORDING_PATH__', $recordingPath.Replace('\', '/'))
[IO.File]::WriteAllText(
    (Join-Path $profileTarget 'basic.ini'),
    $profileText,
    [Text.UTF8Encoding]::new($false)
)
Copy-Item -LiteralPath (Join-Path $templateRoot 'recordEncoder.json') `
    -Destination (Join-Path $profileTarget 'recordEncoder.json') -Force
Copy-Item -LiteralPath (Join-Path $templateRoot 'Jelajah iPhone 16.json') `
    -Destination $sceneTarget -Force

Write-Host 'Installed isolated OBS profile and scene collection: Jelajah iPhone 16' -ForegroundColor Green
Write-Host "Raw recordings: $recordingPath"
Write-Host 'Launch OBS with profile and collection: Jelajah iPhone 16'
