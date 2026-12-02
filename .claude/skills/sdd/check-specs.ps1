<#
.SYNOPSIS
Checks that every requirement in the specs under specs\ in the current folder is proven by a test, that tests name only known
requirements, and that every spec version has a change-log entry.
#>
param(
    [string[]]$Tests = @('tests')
)

$ErrorActionPreference = 'Stop'
$idPattern = '[A-Z][A-Z0-9]*-\d+'
$findings = New-Object System.Collections.Generic.List[string]
$requirements = @{}

function Get-SourceFiles([string]$folder, [string]$filter = '*') {
    $root = (Resolve-Path -LiteralPath $folder).Path

    Get-ChildItem -LiteralPath $root -Filter $filter -Recurse -File |
        Where-Object { $_.FullName.Substring($root.Length) -notmatch '[\\/](bin|obj|node_modules|\.git)[\\/]' }
}

if (-not (Test-Path -LiteralPath 'specs' -PathType Container)) {
    Write-Output "FAIL no specs folder in $((Get-Location).Path); run the check from the solution root"
    exit 1
}

foreach ($file in Get-SourceFiles 'specs' '*.spec.md') {
    $version = $null
    $changeLogVersions = @()
    $inChangeLog = $false
    $current = $null

    foreach ($line in Get-Content -LiteralPath $file.FullName -Encoding UTF8) {
        if ($line -match '^Version:\s*(\S+)\s*$') {
            $version = $Matches[1]
        }
        elseif ($line -match "^###\s+($idPattern)\b") {
            $current = $Matches[1]

            if ($requirements.ContainsKey($current)) {
                $findings.Add("$current is defined twice: in $($requirements[$current].File) and in $($file.Name)")
            }

            $requirements[$current] = @{ File = $file.Name; Manual = $false }
        }
        elseif ($line -match '^#') {
            $current = $null
            $inChangeLog = $line -match '^##\s+Change log\s*$'
        }
        elseif ($inChangeLog -and $line -match '^-\s+(\S+)') {
            $changeLogVersions += $Matches[1]
        }
        elseif ($current -and $line -match '^Verified:\s*manual\s*$') {
            $requirements[$current].Manual = $true
        }
    }

    if (-not $version) {
        $findings.Add("$($file.Name) has no Version line")
    }
    elseif ($changeLogVersions -notcontains $version) {
        $findings.Add("$($file.Name) is at version $version, which its change log has no entry for")
    }
}

$referenced = @{}
$prefixes = @($requirements.Keys | ForEach-Object { $_ -replace '-\d+$', '' } | Sort-Object -Unique)

if ($prefixes.Count -gt 0) {
    $escapedPrefixes = $prefixes | ForEach-Object { [regex]::Escape($_) }
    $testIdPattern = '\b(' + ($escapedPrefixes -join '|') + ')-\d+\b'

    foreach ($folder in $Tests) {
        foreach ($testFile in Get-SourceFiles $folder) {
            $text = Get-Content -LiteralPath $testFile.FullName -Raw -Encoding UTF8

            foreach ($match in [regex]::Matches([string]$text, $testIdPattern)) {
                $referenced[$match.Value] = $testFile.FullName
            }
        }
    }
}

foreach ($id in $referenced.Keys | Sort-Object) {
    if (-not $requirements.ContainsKey($id)) {
        $findings.Add("$($referenced[$id]) names $id, which no spec defines")
    }
}

foreach ($id in $requirements.Keys | Sort-Object) {
    $requirement = $requirements[$id]

    if (-not $requirement.Manual -and -not $referenced.ContainsKey($id)) {
        $findings.Add("$($requirement.File): $id has no test")
    }
}

foreach ($spec in $requirements.Keys | Group-Object { $requirements[$_].File } | Sort-Object Name) {
    $manual = @($spec.Group | Where-Object { $requirements[$_].Manual }).Count
    $proven = @($spec.Group | Where-Object { -not $requirements[$_].Manual -and $referenced.ContainsKey($_) }).Count
    Write-Output "$($spec.Name): $proven/$($spec.Count) proven by tests, $manual verified manually"
}

if ($findings.Count -gt 0) {
    $findings | ForEach-Object { Write-Output "FAIL $_" }
    exit 1
}

$manualCount = @($requirements.Values | Where-Object { $_.Manual }).Count
$testedCount = $requirements.Count - $manualCount
Write-Output "OK $($requirements.Count) requirements: $testedCount proven by tests, $manualCount verified manually"
exit 0
