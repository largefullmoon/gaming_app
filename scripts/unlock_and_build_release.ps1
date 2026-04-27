# Reduces Windows errno 32 during release: stop Gradle, delete Flutter intermediates, optional clean, build with retries.
# Run from repo root:  .\scripts\unlock_and_build_release.ps1
# Optional:  .\scripts\unlock_and_build_release.ps1 -FullClean   (slower, strongest reset)
param(
    [switch]$FullClean
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Clear-FlutterIntermediates {
    $paths = @(
        (Join-Path $root "build\app\intermediates\flutter"),
        (Join-Path $root "build\app\intermediates\assets"),
        (Join-Path $root "build\app\intermediates\merged_assets")
    )
    foreach ($p in $paths) {
        if (Test-Path $p) {
            Write-Host "Removing: $p"
            Remove-Item -Recurse -Force $p -ErrorAction SilentlyContinue
        }
    }
}

Write-Host "Stopping Gradle daemons..."
Push-Location "$root\android"
& .\gradlew.bat --stop 2>$null
Pop-Location
# Brief pause so Windows releases file handles after daemon stop
Start-Sleep -Seconds 2

Clear-FlutterIntermediates

if ($FullClean) {
    Write-Host "flutter clean (full)..."
    & flutter clean
    Start-Sleep -Seconds 1
}

Write-Host "flutter pub get..."
& flutter pub get

$maxAttempts = 3
for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
    Write-Host "flutter build apk --release (attempt $attempt / $maxAttempts)..."
    & flutter build apk --release
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Build succeeded."
        exit 0
    }
    if ($attempt -lt $maxAttempts) {
        Write-Host "Build failed (often errno 32). Waiting 8s, stopping Gradle, clearing Flutter intermediates, retrying..."
        Start-Sleep -Seconds 8
        Push-Location "$root\android"
        & .\gradlew.bat --stop 2>$null
        Pop-Location
        Start-Sleep -Seconds 2
        Clear-FlutterIntermediates
    }
}

Write-Host "Build failed after $maxAttempts attempts."
exit 1
