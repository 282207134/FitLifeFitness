param(
    [string]$Device = 'emulator-5554'
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $project
try {
    flutter drive --no-pub -d $Device --driver=test_driver/capture.dart --target=integration_test/capture_test.dart
    if ($LASTEXITCODE) { throw 'The Android screenshot test failed.' }
} finally {
    Pop-Location
}
