# Creates the Play upload key once (M1-PLAN §9 step 4) and writes android/key.properties (git-ignored).
# Run it yourself in a normal PowerShell window (it asks for a password):
#   powershell -ExecutionPolicy Bypass -File game\tool\make_upload_key.ps1
# Then back up the .jks AND the password somewhere off this PC. With Play App Signing a lost upload
# key can be reset through Play support, but it takes days.

$ErrorActionPreference = 'Stop'
$keyDir = Join-Path $HOME 'keys'
$jks = Join-Path $keyDir 'idlecultivation-upload.jks'
$props = Join-Path $PSScriptRoot '..\android\key.properties'

if (Test-Path $jks) { Write-Host "Upload key already exists: $jks"; exit 1 }
New-Item -ItemType Directory -Force $keyDir | Out-Null

$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool) { $keytool = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe' }

$sec = Read-Host 'Choose a password for the upload key (6+ characters)' -AsSecureString
$pw = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))

& $keytool -genkeypair -v -keystore $jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload `
  -storepass $pw -keypass $pw -dname 'CN=Aimtera Labs, O=Aimtera Labs, C=PH'

@"
storePassword=$pw
keyPassword=$pw
keyAlias=upload
storeFile=$($jks -replace '\\', '/')
"@ | Set-Content -Encoding ascii $props

Write-Host "`nDone. Key: $jks"
Write-Host "Upload certificate SHA-1 (needed for Google sign-in / Firebase):"
& $keytool -list -v -keystore $jks -alias upload -storepass $pw | Select-String 'SHA1:'
