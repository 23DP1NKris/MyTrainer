# Makes the key that signs MyTrainer for app stores. Run once:
#   powershell -ExecutionPolicy Bypass -File tool\release_key.ps1
# Keep the .jks file and the password safe: without them no update can be published.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$properties = Join-Path $root 'android\key.properties'
$store = Join-Path $HOME 'mytrainer-release.jks'
if ((Test-Path $properties) -or (Test-Path $store)) { throw "There is a release key already: $store" }

$keytool = @("$env:JAVA_HOME\bin\keytool.exe", "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $keytool) { throw 'keytool was not found; install Android Studio.' }

function Read-Secret($prompt) {
    [Net.NetworkCredential]::new('', (Read-Host $prompt -AsSecureString)).Password
}
$password = Read-Secret 'New password for the key (letters and digits, at least 12)'
if ($password -notmatch '^[A-Za-z0-9]{12,}$') { throw 'Use only letters and digits, at least 12.' }
if ($password -cne (Read-Secret 'The same password again')) { throw 'The passwords differ.' }

$env:MYTRAINER_KEY = $password
& $keytool -genkeypair -keystore $store -alias mytrainer -keyalg RSA -keysize 4096 -validity 10000 `
    -dname 'CN=MyTrainer' -storepass:env MYTRAINER_KEY
$ok = $LASTEXITCODE -eq 0
$env:MYTRAINER_KEY = $null
if (-not $ok) { throw 'The key was not made.' }
[IO.File]::WriteAllText($properties, "storeFile=$($store.Replace('\', '/'))`nstorePassword=$password`nkeyAlias=mytrainer`n")
"Done: $store. Copy it somewhere safe, together with the password."
