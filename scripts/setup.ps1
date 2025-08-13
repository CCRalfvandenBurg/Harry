# MoveoArm Robot Project Setup Script
# Dit script installeert alle benodigde dependencies en configureert het project

param(
    [switch]$SkipDotNetCheck,
    [switch]$SkipSerialCheck,
    [switch]$Verbose
)

# Functie voor logging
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

# Functie om te controleren of een commando bestaat
function Test-Command {
    param([string]$Command)
    try {
        Get-Command $Command -ErrorAction Stop | Out-Null
        return $true
    }
    catch {
        return $false
    }
}

Write-Log "Start MoveoArm Robot Project Setup" "SUCCESS"
Write-Log "==============================================="

# Controleer PowerShell versie
$psVersion = $PSVersionTable.PSVersion
Write-Log "PowerShell versie: $psVersion"

if ($psVersion.Major -lt 5) {
    Write-Log "PowerShell 5.1 of hoger is vereist!" "ERROR"
    exit 1
}

# Controleer .NET installatie
if (-not $SkipDotNetCheck) {
    Write-Log "Controleer .NET installatie..."
    
    if (Test-Command "dotnet") {
        $dotnetVersion = dotnet --version
        Write-Log ".NET versie gevonden: $dotnetVersion" "SUCCESS"
        
        # Controleer of het .NET 6.0+ is
        $majorVersion = [int]($dotnetVersion.Split('.')[0])
        if ($majorVersion -lt 6) {
            Write-Log ".NET 6.0 of hoger is vereist!" "ERROR"
            Write-Log "Download .NET 6.0 van: https://dotnet.microsoft.com/download" "WARNING"
            exit 1
        }
    }
    else {
        Write-Log ".NET SDK niet gevonden!" "ERROR"
        Write-Log "Installeer .NET 6.0 SDK van: https://dotnet.microsoft.com/download" "WARNING"
        exit 1
    }
}

# Controleer of we in de juiste directory zijn
if (-not (Test-Path "MoveoArm.sln")) {
    Write-Log "MoveoArm.sln niet gevonden in huidige directory!" "ERROR"
    Write-Log "Zorg ervoor dat je dit script uitvoert vanuit de project root" "WARNING"
    exit 1
}

# Maak benodigde directories aan
Write-Log "Maak project directories aan..."
$directories = @(
    "src\MoveoArm.Core",
    "src\MoveoArm.MotorController", 
    "src\MoveoArm.RS485Interface",
    "src\MoveoArm",
    "examples\BasicMovement",
    "examples\PositionControl",
    "examples\TrajectoryPlanning",
    "tests\MoveoArm.Tests",
    "config",
    "docs",
    "logs"
)

foreach ($dir in $directories) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Write-Log "Directory aangemaakt: $dir" "SUCCESS"
    }
}

# Controleer seriële poorten (optioneel)
if (-not $SkipSerialCheck) {
    Write-Log "Beschikbare seriële poorten:"
    try {
        $ports = [System.IO.Ports.SerialPort]::GetPortNames()
        if ($ports.Count -eq 0) {
            Write-Log "Geen seriële poorten gevonden" "WARNING"
        }
        else {
            foreach ($port in $ports) {
                Write-Log "  - $port" "SUCCESS"
            }
        }
    }
    catch {
        Write-Log "Kan seriële poorten niet controleren: $($_.Exception.Message)" "WARNING"
    }
}

# Maak configuratie bestanden aan
Write-Log "Maak configuratie bestanden aan..."

# Motor configuratie
$motorConfig = @{
    motors = @(
        @{
            id = 1
            name = "Base_Rotation"
            type = "MKS57D"
            steps_per_revolution = 200
            max_speed = 1000
            acceleration = 500
            com_port = "COM3"
            baud_rate = 115200
        },
        @{
            id = 2
            name = "Shoulder_Joint"
            type = "MKS57D"
            steps_per_revolution = 200
            max_speed = 800
            acceleration = 400
            com_port = "COM3"
            baud_rate = 115200
        },
        @{
            id = 3
            name = "Elbow_Joint"
            type = "MKS42"
            steps_per_revolution = 200
            max_speed = 600
            acceleration = 300
            com_port = "COM3"
            baud_rate = 115200
        }
    )
}

$motorConfig | ConvertTo-Json -Depth 10 | Out-File "config\motor-config.json" -Encoding UTF8
Write-Log "Motor configuratie opgeslagen: config\motor-config.json"

# Arm configuratie
$armConfig = @{
    name = "Bcn3d Moveo"
    version = "1.0"
    dimensions = @{
        base_height = 150
        arm_lengths = @(200, 180, 120)
        max_reach = 500
    }
    limits = @{
        base_rotation = @(-180, 180)
        shoulder_angle = @(-90, 90)
        elbow_angle = @(-135, 135)
    }
    home_position = @(0, 0, 0)
}

$armConfig | ConvertTo-Json -Depth 10 | Out-File "config\arm-config.json" -Encoding UTF8
Write-Log "Arm configuratie opgeslagen: config\arm-config.json"

# Build het project
Write-Log "Build het project..."
try {
    dotnet restore
    if ($LASTEXITCODE -eq 0) {
        Write-Log "Dependencies gerestaureerd" "SUCCESS"
    }
    else {
        Write-Log "Fout bij restaureren van dependencies" "ERROR"
        exit 1
    }
    
    dotnet build
    if ($LASTEXITCODE -eq 0) {
        Write-Log "Project succesvol gebouwd" "SUCCESS"
    }
    else {
        Write-Log "Fout bij bouwen van project" "ERROR"
        exit 1
    }
}
catch {
    Write-Log "Fout bij bouwen: $($_.Exception.Message)" "ERROR"
    exit 1
}

# Maak een .gitignore bestand aan
$gitignore = @"
# Build outputs
bin/
obj/
*.user
*.suo
*.cache

# Logs
logs/
*.log

# Config overrides
config/*-local.json

# IDE files
.vs/
.vscode/
*.sln.docstates

# OS files
.DS_Store
Thumbs.db
"@

$gitignore | Out-File ".gitignore" -Encoding UTF8
Write-Log ".gitignore bestand aangemaakt"

Write-Log "==============================================="
Write-Log "Setup voltooid!" "SUCCESS"
Write-Log ""
Write-Log "Volgende stappen:"
Write-Log "1. Pas motor configuratie aan in config\motor-config.json"
Write-Log "2. Test de installatie: .\scripts\test-motors.ps1"
Write-Log "3. Bekijk voorbeelden in examples\ directory"
Write-Log ""
Write-Log "Voor hulp, bekijk de README.md of maak een issue aan"
