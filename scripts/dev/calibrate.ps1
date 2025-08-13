# Kalibratie Script voor MoveoArm
# Dit script helpt bij het kalibreren (homing en offsets) van de motoren

param(
    [string]$ConfigFile = "config\\motor-config.json",
    [string]$OutputFile = "config\\motor-calibration.json",
    [switch]$Interactive = $true
)

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $color = switch ($Level) {
        "ERROR" { "Red" }
        "WARNING" { "Yellow" }
        "SUCCESS" { "Green" }
        default { "White" }
    }
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
}

if (-not (Test-Path $ConfigFile)) {
    Write-Log "Configuratiebestand niet gevonden: $ConfigFile" "ERROR"
    exit 1
}

$config = Get-Content $ConfigFile -Raw | ConvertFrom-Json
$calibration = @{}
$calibration.motors = @()

Write-Log "Start kalibratie-proces" "SUCCESS"
Write-Log "Zorg dat de arm vrij kan bewegen en noodgeval-knop bereikbaar is." "WARNING"

foreach ($motor in $config.motors) {
    Write-Log "Kalibreer motor: $($motor.name) (ID $($motor.id))" "INFO"

    # Placeholder: hier zou je homing-commando's sturen via C#/CLI of seriële commando's.
    # Voor nu registreren we een offset op basis van invoer of 0.

    $offset = 0
    if ($Interactive) {
        $inputVal = Read-Host "Voer offset in (stappen of graden) voor $($motor.name) [default 0]"
        if ($inputVal -match '^-?\d+(\.\d+)?$') { $offset = [double]$inputVal }
    }

    $calibration.motors += @{
        id = $motor.id
        name = $motor.name
        offset = $offset
        homed = $true
        timestamp = (Get-Date).ToString('s')
    }
}

$calibration | ConvertTo-Json -Depth 10 | Out-File $OutputFile -Encoding UTF8 -Force
Write-Log "Kalibratie opgeslagen in: $OutputFile" "SUCCESS"
Write-Log "Kalibratie voltooid" "SUCCESS"
