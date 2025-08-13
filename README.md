# Bcn3d Moveo Robot Arm Besturing

Dit project bevat de software en configuratie voor het aansturen van een Bcn3d Moveo robot arm met MKS57D en MKS42 motorschields via RS485 communicatie.

## Hardware Setup

### Benodigde Componenten
- **Raspberry Pi 4** - Hoofdcontroller
- **RS485 Shield** - Voor communicatie met motorschields
- **MKS57D** - Voor NEMA 23 motoren (grote assen)
- **MKS42** - Voor NEMA 17 motoren (kleine assen)
- **Bcn3d Moveo Robot Arm** - Mechanische structuur

### Aansluitingen
- RS485 Shield → MKS57D (NEMA 23)
- RS485 Shield → MKS42 (NEMA 17)
- Alle motoren aangesloten op hun respectievelijke shields

## Software Structuur

```
├── src/                           # Hoofdbibliotheek (C#)
│   ├── MotorController/           # Motor besturing klassen
│   ├── RS485Interface/            # RS485 communicatie
│   ├── MoveoArm/                  # Robot arm besturing
│   └── Models/                    # Data modellen
├── examples/                      # Voorbeeld projecten
│   ├── BasicMovement/             # Basis bewegingen
│   ├── PositionControl/           # Positie controle
│   └── TrajectoryPlanning/        # Trajectorie planning
├── scripts/                       # PowerShell scripts
│   ├── setup/                     # Setup en init scripts
│   │   └── setup.ps1              # Project setup
│   ├── dev/                       # Ontwikkel scripts (lokaal/CI)
│   │   ├── test-motors.ps1        # Motor testen
│   │   ├── calibrate.ps1          # Kalibratie
│   │   └── demo.ps1               # Demo's draaien
│   └── deploy/                    # Publiceren en uitrollen
│       └── publish-deploy.ps1     # Publish en SCP/SSH deploy
├── config/                        # Configuratie bestanden
│   ├── motor-config.json          # Motor parameters
│   └── arm-config.json            # Arm geometrie
├── docs/                          # Documentatie
│   └── adr/                       # ADR's (beslissingsgeschiedenis)
└── tests/                         # Unit tests (xUnit)
```

## Installatie

### Vereisten
- **Windows 10/11** of **Raspberry Pi OS**
- **.NET 6.0** of hoger
- **PowerShell 5.1** of **PowerShell Core 7+**
- **Visual Studio 2022** of **VS Code** (optioneel)

### Setup
```powershell
# Clone het project
git clone <repository-url>
cd harry

# Voer setup script uit
.\scripts\setup\setup.ps1

# Build het project
dotnet build

# Test de installatie
.\scripts\test-motors.ps1
```

## Gebruik

### Basis Motor Besturing (C#)
```csharp
using MoveoArm.MotorController;

// Maak motor controller aan
var controller = new MotorController("COM3", 115200);

// Beweeg motor naar positie
await controller.MoveToPositionAsync(1, 90); // Motor 1 naar 90 graden
```

### Robot Arm Besturing (C#)
```csharp
using MoveoArm;

// Initialiseer robot arm
var arm = new MoveoArm();

// Beweeg naar home positie
await arm.GoHomeAsync();

// Beweeg naar specifieke positie
await arm.MoveToPositionAsync(100, 200, 150);
```

### PowerShell Scripts
```powershell
# Test alle motoren
.\scripts\dev\test-motors.ps1

# Kalibreer robot arm
.\scripts\dev\calibrate.ps1

# Voer demo uit
.\scripts\dev\demo.ps1
```

## Voorbeeld Projecten

1. **Basic Movement** - Eenvoudige motor bewegingen
2. **Position Control** - Precieze positie controle
3. **Trajectory Planning** - Vloeiende bewegingen
4. **Pick and Place** - Automatische object handling

## Configuratie

Pas de motor parameters aan in `config/motor-config.json`:
- Motor ID's
- Stap per revolutie
- Maximum snelheid
- Acceleratie parameters

## PowerShell Scripts

### Setup Script
- Installeert .NET dependencies
- Configureert RS485 poorten
- Test communicatie

### Test Scripts
- Test individuele motoren
- Valideert verbindingen
- Toont status informatie

### Kalibratie Scripts
- Automatische motor kalibratie
- Positie referentie instelling
- Limiet switch configuratie

## Beslissingsgeschiedenis (ADR's)

- Alle belangrijke keuzes zijn vastgelegd als ADR's in `docs/adr/`.
- Overzicht/index: `docs/DECISIONS.md`
- Nieuwe ADR aanmaken: `scripts/dev/new-decision.ps1 -Title "Mijn besluit" -Status accepted`
- Korte samenvatting genereren: `scripts/dev/summarize-decisions.ps1` → schrijft naar `docs/adr/SUMMARY.md`

## Troubleshooting

### Veelvoorkomende Problemen
1. **RS485 communicatie fout** - Controleer COM poort en baudrate
2. **Motor beweegt niet** - Controleer stroomvoorziening en verbindingen
3. **Onnauwkeurige bewegingen** - Kalibreer motor parameters

### Debug Mode
```csharp
var controller = new MotorController("COM3", 115200, debug: true);
```

## Ontwikkeling

### Project Builden
```powershell
dotnet build
dotnet test
dotnet run --project examples/BasicMovement
```

### Code Styling
```powershell
# Format code met dotnet format
dotnet format

# Run linting
dotnet format --verify-no-changes
```

## Licentie

Dit project is open source en beschikbaar onder de MIT licentie.

## Contact

Voor vragen of ondersteuning, maak een issue aan in de repository.

## RS485 CAN HAT (Raspberry Pi)

- Gebruik poortnamen zoals `/dev/ttyUSB0` (USB-RS485) of `/dev/serial0` (GPIO UART via HAT).
- Direction control (DE/RE) kan via RTS. Zet dit aan met env var `RS485_RTS_ENABLE=1` wanneer je shield/HAT dat nodig heeft.
- Voor UART HAT: schakel login shell op serial uit en hardware UART aan met `raspi-config`. Voeg je user toe aan groep `dialout`.
- Pas de poort in `config/motor-config.json` aan; de voorbeelden lezen deze config automatisch in.
