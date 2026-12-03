# Builds the optimized web app and serves it at http://localhost:5055.
#   powershell -ExecutionPolicy Bypass -File tool\run_release.ps1
#   powershell -ExecutionPolicy Bypass -File tool\run_release.ps1 -SkipBuild
param(
  [int]$Port = 5055,
  [switch]$SkipBuild
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$flutter = 'C:\src\flutter\bin\flutter.bat'
$dart = 'C:\src\flutter\bin\cache\dart-sdk\bin\dart.exe'

Set-Location $project
if (-not $SkipBuild) {
  & $flutter build web --release
  if ($LASTEXITCODE -ne 0) { throw 'flutter build web failed' }
}
Write-Host "Open http://localhost:$Port  (Ctrl+C to stop)"
& $dart run tool/serve_release.dart $Port build/web
