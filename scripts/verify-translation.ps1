param(
    [string]$Orig = '',
    [string]$Trans = (Join-Path $PSScriptRoot '..\src')
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$trans = [System.IO.Path]::GetFullPath($Trans)

if ([string]::IsNullOrWhiteSpace($Orig)) {
    $candidates = @(
        (Join-Path $PSScriptRoot '..\raw-source'),
        (Join-Path $PSScriptRoot '..\..\rust-101\raw-source'),
        (Join-Path (Get-Location) 'raw-source')
    )
    foreach ($cand in $candidates) {
        if (Test-Path -LiteralPath $cand) {
            $Orig = $cand
            break
        }
    }
}

if ([string]::IsNullOrWhiteSpace($Orig) -or (-not (Test-Path -LiteralPath $Orig))) {
    Write-Error "Cannot find the raw-source directory.`nPlease provide the path using: ./scripts/verify-translation.ps1 -Orig <path-to-raw-source>"
    exit 1
}

$orig = [System.IO.Path]::GetFullPath($Orig)
Write-Output "Comparing translation against the English baseline:"
Write-Output "  Baseline:    $orig"
Write-Output "  Translation: $trans"

function Read-Normalized($path) {
    return ([System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)).Replace("`r`n", "`n")
}

function Get-CodeBlocks($path) {
    $content = Read-Normalized $path
    $rx = [regex]'```(?s:.*?)```'
    return @($rx.Matches($content) | ForEach-Object { $_.Value })
}

function Strip-Comments($code) {
    $noLine = [regex]::Replace($code, '(?m)//.*$', '')
    $noBlock = [regex]::Replace($noLine, '(?s)/\*.*?\*/', '')
    return ([regex]::Replace($noBlock, '\s+', ' ')).Trim()
}

function Get-Headings($path) {
    $content = Read-Normalized $path
    $rx = [regex]'(?m)^#{1,6} .*$'
    return @($rx.Matches($content) | ForEach-Object { $_.Value })
}

function Get-RefLinks($path) {
    $content = Read-Normalized $path
    $rx = [regex]'(?m)^\[[^\]]+\]:\s+\S+.*$'
    return @($rx.Matches($content) | ForEach-Object { $_.Value -replace '\s+$','' })
}

function Get-InlineLinkTargets($path) {
    $content = Read-Normalized $path
    $rx = [regex]'\[[^\]]*\]\(([^)]+)\)'
    return @($rx.Matches($content) | ForEach-Object { $_.Groups[1].Value -replace '\s+$','' })
}

function Normalize-LinkTarget($url) {
    if ([string]::IsNullOrWhiteSpace($url)) {
        return ''
    }
    $trimmed = $url.Trim()
    # In-page anchor link (anchors are translated to Thai slugs and checked by check-links.ps1)
    if ($trimmed.StartsWith('#')) {
        return '#anchor'
    }
    # File link with in-page anchor (e.g. part05.html#foo vs part05-clone.html#แปล)
    $file = $trimmed
    if ($trimmed -match '^([^#]+)#(.+)$') {
        $file = $Matches[1]
    }
    # Upstream pages are named partXX.html; the Thai edition names files partXX-<title>.html.
    if ($file -match '^(part\d+)\.html$') {
        if ($script:pageMap.ContainsKey($Matches[1])) {
            $file = $script:pageMap[$Matches[1]]
        }
    }
    return $file
}

$pageMap = @{}
foreach ($f in Get-ChildItem -File $orig -Filter 'part*-source.md') {
    $part = ($f.BaseName -replace '-source$', '')
    $tFile = Get-ChildItem -File $trans -Filter "$part-*.md" | Select-Object -First 1
    if ($null -ne $tFile) {
        $pageMap[$part] = $tFile.Name -replace '\.md$', '.html'
    }
}

$origFiles = Get-ChildItem -File $orig -Filter 'part*-source.md' | Sort-Object Name
$fail = 0
$total = 0

foreach ($f in $origFiles) {
    $part = ($f.BaseName -replace '-source$', '')
    $tFile = Get-ChildItem -File $trans -Filter "$part-*.md" | Select-Object -First 1
    $total++
    if ($null -eq $tFile) {
        Write-Output "[FAIL] $($f.Name) : missing translated file for $part"
        $fail++
        continue
    }
    $tPath = $tFile.FullName

    $oc = Get-CodeBlocks $f.FullName
    $tc = Get-CodeBlocks $tPath
    if ($oc.Count -ne $tc.Count) {
        Write-Output "[FAIL] $($f.Name) : code block count differs (orig=$($oc.Count) trans=$($tc.Count))"
        $fail++
    } else {
        for ($i = 0; $i -lt $oc.Count; $i++) {
            if ((Strip-Comments $oc[$i]) -cne (Strip-Comments $tc[$i])) {
                Write-Output "[FAIL] $($f.Name) : code block #$($i+1) differs (code must stay byte-identical; only comments may be translated)"
                $fail++
            }
        }
    }

    $oh = Get-Headings $f.FullName
    $th = Get-Headings $tPath
    if ($oh.Count -ne $th.Count) {
        Write-Output "[FAIL] $($f.Name) : heading count differs (orig=$($oh.Count) trans=$($th.Count))"
        $fail++
    } else {
        for ($i = 0; $i -lt $oh.Count; $i++) {
            $ol = ($oh[$i] -split ' ')[0]
            $tl = ($th[$i] -split ' ')[0]
            if ($ol -cne $tl) {
                Write-Output "[FAIL] $($f.Name) : heading #$($i+1) level differs (orig='$($oh[$i])' trans='$($th[$i])')"
                $fail++
            }
        }
    }

    $or = Get-RefLinks $f.FullName
    $tr = Get-RefLinks $tPath
    if ($or.Count -ne $tr.Count) {
        Write-Output "[FAIL] $($f.Name) : ref-link count differs (orig=$($or.Count) trans=$($tr.Count))"
        $fail++
    } else {
        for ($i = 0; $i -lt $or.Count; $i++) {
            $ourl = Normalize-LinkTarget (($or[$i] -split ':\s*',2)[1])
            $turl = Normalize-LinkTarget (($tr[$i] -split ':\s*',2)[1])
            if ($ourl -cne $turl) {
                Write-Output "[FAIL] $($f.Name) : ref-link #$($i+1) url differs (orig='$ourl' trans='$turl')"
                $fail++
            }
        }
    }

    $oi = @(Get-InlineLinkTargets $f.FullName | ForEach-Object { Normalize-LinkTarget $_ })
    $ti = @(Get-InlineLinkTargets $tPath | ForEach-Object { Normalize-LinkTarget $_ })
    $os = $oi | Sort-Object -Unique
    $ts = $ti | Sort-Object -Unique
    $missing = @($os | Where-Object { $_ -notin $ts })
    $extra = @($ts | Where-Object { $_ -notin $os })
    if ($missing.Count -gt 0 -or $extra.Count -gt 0) {
        Write-Output "[FAIL] $($f.Name) : inline link targets differ (missing=[$($missing -join ', ')] extra=[$($extra -join ', ')])"
        $fail++
    }
}

Write-Output "---"
Write-Output "Checked $total files, $fail problem(s)"
if ($fail -eq 0) { Write-Output "ALL OK: code blocks (comments aside), headings, links match 100%" }
exit ($fail -gt 0)