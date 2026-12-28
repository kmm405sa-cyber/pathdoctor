<#
.SYNOPSIS
    pathdoctor - Diagnoses duplicate, missing, or empty entries in PATH and flags shadowed commands.
.EXAMPLE
    ./pathdoctor.ps1
.EXAMPLE
    ./pathdoctor.ps1 -CommandName python
#>
[CmdletBinding()]
param(
    [string]$PathValue = $env:PATH,
    [string]$CommandName = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$sep = [System.IO.Path]::PathSeparator
$rawEntries = @($PathValue -split [regex]::Escape($sep))
$seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

$emptyCount = 0
$duplicates = @()
$missing = @()
$valid = @()

foreach ($entry in $rawEntries) {
    $trimmed = $entry.Trim()
    if ([string]::IsNullOrEmpty($trimmed)) {
        $emptyCount++
        continue
    }
    $norm = $trimmed.TrimEnd('\', '/')
    if (-not $seen.Add($norm)) {
        $duplicates += $trimmed
        continue
    }
    if (-not (Test-Path -LiteralPath $trimmed -PathType Container)) {
        $missing += $trimmed
    } else {
        $valid += $trimmed
    }
}

Write-Output ("pathdoctor: {0} total | {1} valid | {2} duplicate | {3} missing | {4} empty" -f $rawEntries.Count, $valid.Count, $duplicates.Count, $missing.Count, $emptyCount)
foreach ($d in $duplicates) { Write-Output "[DUP]     $d" }
foreach ($m in $missing)    { Write-Output "[MISSING] $m" }

if ($CommandName) {
    $hits = @(Get-Command -Name $CommandName -All -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -Unique)
    Write-Output "Command resolution for '$CommandName' ($($hits.Count) hit(s)):"
    for ($i = 0; $i -lt $hits.Count; $i++) {
        $tag = if ($i -eq 0) { "[ACTIVE]  " } else { "[SHADOWED]" }
        Write-Output "  $tag $($hits[$i])"
    }
}

if ($missing.Count -gt 0 -or $duplicates.Count -gt 0) { exit 1 }
exit 0
