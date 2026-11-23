# Builds the Play upload (M1-PLAN §8.2): assets -> build number +1 -> prod AAB, obfuscated, with
# symbols kept for crash reports. Upload build\app\outputs\bundle\prodRelease\app-prod-release.aab to
# the Play Console internal testing track by hand.
#   powershell -ExecutionPolicy Bypass -File game\tool\release.ps1 [-NoAssets]

param([switch]$NoAssets)
$ErrorActionPreference = 'Stop'
$game = Resolve-Path (Join-Path $PSScriptRoot '..')
$flutter = 'C:\src\flutter\bin\flutter.bat'

if (-not (Test-Path (Join-Path $game 'android\key.properties'))) {
  throw 'No upload key: run game\tool\make_upload_key.ps1 first (Play rejects debug-signed bundles).'
}

# WebP images + OGG audio into assets/m1/ (the only assets the app bundles), size report against the budget
if (-not $NoAssets) { py (Join-Path $game 'tool\build_assets.py'); if ($LASTEXITCODE) { throw 'build_assets failed' } }

# version: 1.0.0+N -> 1.0.0+(N+1); Play needs a higher versionCode on every upload
$pub = Join-Path $game 'pubspec.yaml'
$text = Get-Content $pub -Raw
if ($text -notmatch '(?m)^version:\s*([\d.]+)\+(\d+)') { throw 'version line not found in pubspec.yaml' }
$name = $Matches[1]; $code = [int]$Matches[2] + 1
$text = $text -replace '(?m)^version:.*$', "version: $name+$code"
[IO.File]::WriteAllText($pub, $text)
Write-Host "Version $name+$code"
# the version the app shows (Menu, Settings, Support): lib/app/version.g.dart
py (Join-Path $game 'tool\gen_version.py'); if ($LASTEXITCODE) { throw 'gen_version failed' }

Push-Location $game
try {
  # service keys (Supabase URL + publishable key, Google web client id; RevenueCat/AdMob later): env/prod.json, git-ignored
  $defines = @(); if (Test-Path 'env\prod.json') { $defines = @('--dart-define-from-file=env/prod.json') } else { Write-Warning 'env/prod.json missing: no cloud save in this build' }
  & $flutter build appbundle --flavor prod -t lib/main_prod.dart --release --obfuscate --split-debug-info=build/symbols @defines
  if ($LASTEXITCODE) { throw 'flutter build appbundle failed' }
} finally { Pop-Location }
Write-Host "`nAAB: $game\build\app\outputs\bundle\prodRelease\app-prod-release.aab"
Write-Host "Symbols: $game\build\symbols (keep them for this version code)"
