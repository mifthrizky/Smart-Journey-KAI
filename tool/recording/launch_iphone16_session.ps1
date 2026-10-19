param(
    [int]$Port = 56823,
    [switch]$KeepRecordingProfile
)

$ErrorActionPreference = 'Stop'
$projectRoot = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$recordingRoot = Join-Path $projectRoot 'build\recording'
$webRoot = Join-Path $projectRoot 'build\web-recording'
$profilePath = Join-Path $recordingRoot 'chrome-iphone16-profile'
$serverOutLog = Join-Path $recordingRoot 'web-server.stdout.log'
$serverErrorLog = Join-Path $recordingRoot 'web-server.stderr.log'

if (-not (Test-Path (Join-Path $webRoot 'index.html'))) {
    throw 'Recording build not found. Run .\tool\recording\preflight_iphone16.ps1 first.'
}

New-Item -ItemType Directory -Force -Path $recordingRoot | Out-Null
if ((Test-Path $profilePath) -and -not $KeepRecordingProfile) {
    $resolvedProfile = (Resolve-Path -LiteralPath $profilePath).Path
    $resolvedRecordingRoot = (Resolve-Path -LiteralPath $recordingRoot).Path
    if (-not $resolvedProfile.StartsWith($resolvedRecordingRoot, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to clear a browser profile outside $resolvedRecordingRoot"
    }
    Remove-Item -LiteralPath $resolvedProfile -Recurse -Force
}

$serverArgs = @(
    '-m', 'http.server',
    $Port,
    '--bind', '127.0.0.1',
    '--directory', "`"$webRoot`""
)
$server = Start-Process -FilePath 'python' `
    -ArgumentList $serverArgs `
    -WorkingDirectory $projectRoot `
    -RedirectStandardOutput $serverOutLog `
    -RedirectStandardError $serverErrorLog `
    -WindowStyle Hidden `
    -PassThru

$url = "http://127.0.0.1:$Port/#/home"
$ready = $false
for ($attempt = 0; $attempt -lt 90; $attempt++) {
    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 2
        if ($response.StatusCode -eq 200) {
            $ready = $true
            break
        }
    }
    catch {
        Start-Sleep -Milliseconds 500
    }
}

if (-not $ready) {
    Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue
    throw "Recording Web server did not become ready. See $serverOutLog and $serverErrorLog"
}

$chromeArgs = @(
    "--user-data-dir=`"$profilePath`"",
    '--new-window',
    '--no-first-run',
    '--no-default-browser-check',
    '--disable-notifications',
    '--disable-extensions',
    '--autoplay-policy=no-user-gesture-required',
    $url
)
Start-Process -FilePath $chrome -ArgumentList $chromeArgs

Write-Host "Recording session ready at $url" -ForegroundColor Green
Write-Host 'Recording mode constrains the app to 393 x 852 and scales it cleanly to the capture surface.'
Write-Host 'For the sharpest master, add this URL as an OBS Browser Source at 1080 x 2340.'
Write-Host "Recording Web server PID: $($server.Id)"
Write-Host "Stop it after recording with: Stop-Process -Id $($server.Id)"
