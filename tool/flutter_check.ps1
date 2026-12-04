# Runs `flutter analyze` or `flutter test` for the Kiro hooks in .kiro/hooks.
# Finds Flutter on PATH, in $env:FLUTTER_ROOT, or at C:\src\flutter.
# Exit 0 = clean; any other code = problems (printed for the agent to fix).
param([ValidateSet('analyze', 'test')][string]$Mode = 'analyze')
$ErrorActionPreference = 'Continue'
$repo = Split-Path -Parent $PSScriptRoot
$flutter = (Get-Command flutter -ErrorAction SilentlyContinue).Source
if (-not $flutter -and $env:FLUTTER_ROOT) { $flutter = Join-Path $env:FLUTTER_ROOT 'bin\flutter.bat' }
if (-not $flutter -and (Test-Path 'C:\src\flutter\bin\flutter.bat')) { $flutter = 'C:\src\flutter\bin\flutter.bat' }
if (-not $flutter) { Write-Output 'Flutter not found; skipping check.'; exit 0 }

Push-Location $repo
try {
  if ($Mode -eq 'analyze') {
    $out = & $flutter analyze --no-pub 2>&1
  } else {
    $out = & $flutter test --no-pub -r compact 2>&1
  }
  $code = $LASTEXITCODE
  if ($code -eq 0) { Write-Output "flutter $Mode`: OK" }
  else { $out | Select-Object -Last 40 | ForEach-Object { Write-Output $_ } }
  exit $code
} finally { Pop-Location }
