$ErrorActionPreference = "Stop"
$script = Join-Path $PSScriptRoot "pathdoctor.ps1"
$sep = [System.IO.Path]::PathSeparator
$existing = [System.IO.Path]::GetTempPath().TrimEnd('\', '/')
$fake = Join-Path $existing ("does_not_exist_" + [guid]::NewGuid().ToString("N"))

$out = & $script -PathValue "$existing$sep$existing$sep$fake$sep" | Out-String
$code = $LASTEXITCODE
if ($code -ne 1) { throw "Expected exit 1 for dup/missing, got $code" }
if ($out -notmatch "\[DUP\]" -or $out -notmatch "\[MISSING\]") { throw "Missing expected markers: $out" }

$okOut = & $script -PathValue "$existing" | Out-String
if ($LASTEXITCODE -ne 0) { throw "Expected exit 0 for clean PATH, got $LASTEXITCODE" }
Write-Output "ALL pathdoctor TESTS PASSED (2/2)."
