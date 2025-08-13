param(
    [string]$AdrDir = "docs/adr",
    [int]$MaxItems = 10,
    [switch]$IncludeStatus
)

if (-not (Test-Path $AdrDir)) {
    Write-Host "ADR directory niet gevonden: $AdrDir" -ForegroundColor Red
    exit 1
}

$adrs = Get-ChildItem $AdrDir -Filter "*.md" | Where-Object { $_.BaseName -match '^[0-9]{4}-' } | Sort-Object Name -Descending | Select-Object -First $MaxItems

$result = @()
$result += "# ADR Samenvatting"
$result += "Dit is een korte samenvatting van de laatste $($adrs.Count) ADR's voor snelle onboarding of een nieuwe chat."
$result += ""

foreach ($adr in $adrs) {
    $content = Get-Content $adr.FullName -Raw
    $lines = $content -split "`n"
    $title = $lines | Where-Object { $_ -match '^#\s' } | Select-Object -First 1
    $date = ($lines | Where-Object { $_ -match '^Datum:' } | Select-Object -First 1) -replace '^Datum:\s*',''
    $status = ($lines | Where-Object { $_ -match '^Status:' } | Select-Object -First 1) -replace '^Status:\s*',''

    function Extract-Section($name) {
        $pattern = "## $name"
        $index = $lines.IndexOf($pattern)
        if ($index -ge 0) {
            $i = $index + 1
            $buffer = @()
            while ($i -lt $lines.Count -and -not ($lines[$i].StartsWith('## '))) {
                if (-not [string]::IsNullOrWhiteSpace($lines[$i])) { $buffer += $lines[$i].Trim() }
                $i++
            }
            if ($buffer.Count -gt 0) { return ($buffer -join ' ') }
        }
        return ""
    }

    $ctx = Extract-Section "Context"
    $dec = Extract-Section "Beslissing"
    $eff = Extract-Section "Gevolgen"

    $line = "- $title ($date)"
    if ($IncludeStatus) { $line += " - Status: $status" }
    $result += $line
    if ($ctx) { $result += "  - Context: $ctx" }
    if ($dec) { $result += "  - Beslissing: $dec" }
    if ($eff) { $result += "  - Gevolgen: $eff" }
    $result += ""
}

$outFile = Join-Path $AdrDir "SUMMARY.md"
$result -join "`n" | Out-File $outFile -Encoding UTF8 -Force
Write-Host "ADR samenvatting geschreven naar: $outFile" -ForegroundColor Green
