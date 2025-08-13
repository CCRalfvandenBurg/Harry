param(
    [Parameter(Mandatory=$true)][string]$Title,
    [ValidateSet('proposed','accepted','deprecated','superseded')][string]$Status = 'proposed'
)

function Slugify($text) {
    $text = $text.ToLower()
    $text = -join ($text.ToCharArray() | ForEach-Object { if (($_ -match '[a-z0-9]')) { $_ } else { '-' } })
    $text = $text -replace '-+', '-'
    $text.Trim('-')
}

$adrDir = "docs/adr"
$indexFile = "docs/DECISIONS.md"

if (-not (Test-Path $adrDir)) { New-Item -ItemType Directory -Path $adrDir -Force | Out-Null }

# Bepaal volgend nummer
$existing = Get-ChildItem $adrDir -Filter "*.md" | Where-Object { $_.BaseName -match '^[0-9]{4}-' } | Sort-Object Name
$next = 1
if ($existing) {
    $last = [int]($existing[-1].BaseName.Substring(0,4))
    $next = $last + 1
}
$number = $next.ToString('0000')
$slug = Slugify $Title
$today = Get-Date -Format 'yyyy-MM-dd'

$file = Join-Path $adrDir "$number-$slug.md"

$content = @"
# $number - $Title
Datum: $today
Status: $Status

## Context

## Beslissing

## Gevolgen
"@

$content | Out-File $file -Encoding UTF8 -Force

Write-Host "ADR aangemaakt: $file" -ForegroundColor Green

# Update index
$lines = @()
$lines += "# Beslissingsgeschiedenis (ADR Index)"
$lines += ""
$lines += "Deze index geeft een overzicht van alle vastgelegde ADR's. Gebruik dit document om snel de genomen beslissingen te scannen."
$lines += ""

Get-ChildItem $adrDir -Filter "*.md" | Where-Object { $_.BaseName -match '^[0-9]{4}-' } | Sort-Object Name | ForEach-Object {
    $name = $_.BaseName
    $num = $name.Substring(0,4)
    $title = (Get-Content $_.FullName | Select-Object -First 1).TrimStart('# ').Trim()
    $lines += "- $num - $title (`$($adrDir.Replace('\\','/'))/$name.md`)"
}

$lines += ""
$lines += "Deze lijst wordt automatisch bijgewerkt door `scripts/dev/new-decision.ps1` en `scripts/dev/summarize-decisions.ps1`."

$lines -join "`n" | Out-File $indexFile -Encoding UTF8 -Force

Write-Host "Index bijgewerkt: $indexFile" -ForegroundColor Cyan
