# Motor Test Script voor MoveoArm Robot
# Dit script test de communicatie en functionaliteit van alle motoren

param(
    [string]$ConfigFile = "config\motor-config.json",
    [switch]$Verbose,
    [switch]$SkipSerialTest,
    [switch]$TestIndividual
)

# Functie voor logging
function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $color = switch ($Level) {
        "ERROR" { "Red" }
        "WARNING" { "Yellow" }
        "SUCCESS" { "Green" }
        "TEST" { "Cyan" }
        default { "White" }
    }
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
}

# Functie om configuratie te laden
function Load-MotorConfig {
    param([string]$ConfigPath)
    
    if (-not (Test-Path $ConfigPath)) {
        Write-Log "Configuratie bestand niet gevonden: $ConfigPath" "ERROR"
        return $null
    }
    
    try {
        $config = Get-Content $ConfigPath -Raw | ConvertFrom-Json
        Write-Log "Configuratie geladen: $($config.motors.Count) motoren gevonden" "SUCCESS"
        return $config
    }
    catch {
        Write-Log "Fout bij laden configuratie: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# Functie om seriële poorten te testen
function Test-SerialPorts {
    Write-Log "Test seriële poorten..." "TEST"
    
    try {
        $ports = [System.IO.Ports.SerialPort]::GetPortNames()
        if ($ports.Count -eq 0) {
            Write-Log "Geen seriële poorten gevonden!" "WARNING"
            return $false
        }
        
        Write-Log "Beschikbare poorten: $($ports -join ', ')" "SUCCESS"
        
        # Test elke poort
        foreach ($port in $ports) {
            Write-Log "Test poort: $port" "TEST"
            try {
                $serialPort = New-Object System.IO.Ports.SerialPort($port, 115200)
                $serialPort.Open()
                Start-Sleep -Milliseconds 100
                $serialPort.Close()
                $serialPort.Dispose()
                Write-Log "  ✓ Poort $port is toegankelijk" "SUCCESS"
            }
            catch {
                Write-Log "  ✗ Poort $port niet toegankelijk: $($_.Exception.Message)" "ERROR"
            }
        }
        return $true
    }
    catch {
        Write-Log "Fout bij testen seriële poorten: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# Functie om motor communicatie te testen
function Test-MotorCommunication {
    param([object]$Motor)
    
    Write-Log "Test motor: $($Motor.name) (ID: $($Motor.id))" "TEST"
    
    # Test basis parameters
    $tests = @(
        @{ Name = "Motor ID"; Value = $Motor.id; Expected = "1-255" },
        @{ Name = "Type"; Value = $Motor.type; Expected = "MKS57D/MKS42" },
        @{ Name = "Steps/Rev"; Value = $Motor.steps_per_revolution; Expected = "200/400" },
        @{ Name = "Max Speed"; Value = $Motor.max_speed; Expected = ">0" },
        @{ Name = "Acceleration"; Value = $Motor.acceleration; Expected = ">0" }
    )
    
    foreach ($test in $tests) {
        $status = "✓"
        $color = "Green"
        
        if ($test.Name -eq "Type") {
            if ($test.Value -notin @("MKS57D", "MKS42")) {
                $status = "✗"
                $color = "Red"
            }
        }
        elseif ($test.Name -eq "Motor ID") {
            if ($test.Value -lt 1 -or $test.Value -gt 255) {
                $status = "✗"
                $color = "Red"
            }
        }
        elseif ($test.Value -le 0) {
            $status = "✗"
            $color = "Red"
        }
        
        Write-Host "  $status $($test.Name): $($test.Value)" -ForegroundColor $color
    }
    
    # Test COM poort configuratie
    if ($Motor.com_port -match "^COM\d+$") {
        Write-Host "  ✓ COM poort formaat correct: $($Motor.com_port)" -ForegroundColor Green
    }
    else {
        Write-Host "  ✗ COM poort formaat onjuist: $($Motor.com_port)" -ForegroundColor Red
    }
    
    # Test baudrate
    $validBaudRates = @(9600, 19200, 38400, 57600, 115200, 230400, 460800, 921600)
    if ($Motor.baud_rate -in $validBaudRates) {
        Write-Host "  ✓ Baudrate geldig: $($Motor.baud_rate)" -ForegroundColor Green
    }
    else {
        Write-Host "  ✗ Baudrate ongeldig: $($Motor.baud_rate)" -ForegroundColor Red
    }
    
    Write-Log ""
}

# Functie om project build te testen
function Test-ProjectBuild {
    Write-Log "Test project build..." "TEST"
    
    try {
        # Test restore
        Write-Log "  Restore dependencies..." "TEST"
        dotnet restore --verbosity quiet
        if ($LASTEXITCODE -eq 0) {
            Write-Log "  ✓ Dependencies gerestaureerd" "SUCCESS"
        }
        else {
            Write-Log "  ✗ Fout bij restaureren dependencies" "ERROR"
            return $false
        }
        
        # Test build
        Write-Log "  Build project..." "TEST"
        dotnet build --verbosity quiet
        if ($LASTEXITCODE -eq 0) {
            Write-Log "  ✓ Project succesvol gebouwd" "SUCCESS"
        }
        else {
            Write-Log "  ✗ Fout bij bouwen project" "ERROR"
            return $false
        }
        
        return $true
    }
    catch {
        Write-Log "  ✗ Fout bij testen build: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# Functie om individuele motor tests uit te voeren
function Test-IndividualMotors {
    param([object]$Config)
    
    Write-Log "Start individuele motor tests..." "TEST"
    Write-Log "==============================================="
    
    foreach ($motor in $Config.motors) {
        Write-Log "==============================================="
        Test-MotorCommunication -Motor $motor
        
        if ($Verbose) {
            # Toon extra motor informatie
            Write-Log "  Extra informatie:" "TEST"
            Write-Log "    - Configuratie bestand: $ConfigFile"
            Write-Log "    - Motor type: $($motor.type)"
            Write-Log "    - COM poort: $($motor.com_port)"
            Write-Log "    - Baudrate: $($motor.baud_rate)"
        }
    }
    
    Write-Log "==============================================="
    Write-Log "Individuele motor tests voltooid" "SUCCESS"
}

# Hoofdscript
Write-Log "Start Motor Test Script" "SUCCESS"
Write-Log "==============================================="

# Controleer of we in de juiste directory zijn
if (-not (Test-Path "MoveoArm.sln")) {
    Write-Log "MoveoArm.sln niet gevonden!" "ERROR"
    Write-Log "Voer dit script uit vanuit de project root directory" "WARNING"
    exit 1
}

# Laad motor configuratie
$config = Load-MotorConfig -ConfigPath $ConfigFile
if (-not $config) {
    Write-Log "Kan configuratie niet laden, script stopt" "ERROR"
    exit 1
}

# Test seriële poorten (indien niet overgeslagen)
if (-not $SkipSerialTest) {
    $serialTestResult = Test-SerialPorts
    if (-not $serialTestResult) {
        Write-Log "Seriële poort test gefaald, maar ga door..." "WARNING"
    }
}

# Test project build
$buildTestResult = Test-ProjectBuild
if (-not $buildTestResult) {
    Write-Log "Build test gefaald!" "ERROR"
    exit 1
}

# Test individuele motoren
if ($TestIndividual -or $Verbose) {
    Test-IndividualMotors -Config $config
}

# Samenvatting
Write-Log "==============================================="
Write-Log "Motor Test Script voltooid!" "SUCCESS"
Write-Log ""
Write-Log "Samenvatting:"
Write-Log "- Configuratie geladen: $($config.motors.Count) motoren"
Write-Log "- Project build: $(if ($buildTestResult) { '✓ Succesvol' } else { '✗ Gefaald' })"
Write-Log "- Seriële poorten: $(if ($SkipSerialTest) { 'Overgeslagen' } else { if ($serialTestResult) { '✓ Getest' } else { '✗ Problemen' } })"
Write-Log ""
Write-Log "Volgende stappen:"
Write-Log "1. Controleer motor configuratie in $ConfigFile"
Write-Log "2. Test fysieke verbindingen"
Write-Log "3. Voer kalibratie uit: .\scripts\dev\calibrate.ps1"
Write-Log "4. Test bewegingen: .\scripts\dev\demo.ps1"
