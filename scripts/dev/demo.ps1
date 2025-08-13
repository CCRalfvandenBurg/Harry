# Demo Runner voor MoveoArm Voorbeelden

param(
    [ValidateSet('BasicMovement','PositionControl','TrajectoryPlanning')][string]$Example = 'BasicMovement'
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

$projPath = Join-Path "examples" $Example
$csproj = Join-Path $projPath ("{0}.csproj" -f $Example)

if (-not (Test-Path $csproj)) {
    Write-Log "Voorbeeldproject niet gevonden: $csproj" "WARNING"
    Write-Log "Maak het project aan of pas de README instructies aan." "WARNING"
    exit 1
}

Write-Log "Build en run voorbeeld: $Example" "SUCCESS"

dotnet build $projPath --nologo
if ($LASTEXITCODE -ne 0) {
    Write-Log "Build mislukt" "ERROR"
    exit 1
}

dotnet run --project $projPath
