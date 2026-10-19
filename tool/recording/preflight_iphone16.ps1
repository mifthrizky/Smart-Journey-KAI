param(
    [switch]$SkipFullTests
)

$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$flutter = 'C:\Flutter\flutter\bin\flutter.bat'

Push-Location $projectRoot
try {
    & $flutter analyze --no-pub
    if ($LASTEXITCODE -ne 0) { throw 'flutter analyze failed.' }

    & $flutter test --no-pub test/recording/iphone16_recording_viewport_test.dart --reporter expanded
    if ($LASTEXITCODE -ne 0) { throw 'iPhone 16 recording preflight failed.' }

    if (-not $SkipFullTests) {
        & $flutter test --no-pub --reporter expanded
        if ($LASTEXITCODE -ne 0) { throw 'Flutter test suite failed.' }
    }

    & $flutter build web --release --no-pub --no-wasm-dry-run
    if ($LASTEXITCODE -ne 0) { throw 'Flutter Web release build failed.' }

    & $flutter build web --release --no-pub --no-wasm-dry-run `
        --dart-define=RECORDING_MODE=true `
        --output=build/web-recording
    if ($LASTEXITCODE -ne 0) { throw 'iPhone 16 recording build failed.' }

    Write-Host 'iPhone 16 recording preflight passed.' -ForegroundColor Green
}
finally {
    Pop-Location
}
