# 0004 - Projectstructuur en solution layout
Datum: 2025-08-13
Status: accepted

## Context
We willen een duidelijke scheiding tussen kernlogica, hardware-interfaces en voorbeelden/tests.

## Beslissing
- `src/` bevat C# projecten: core, motor controller, RS485 interface en hogere-orde arm besturing
- `examples/` bevat runnable voorbeeldprojecten
- `tests/` bevat xUnit tests
- `scripts/` bevat PowerShell scripts voor setup, testen, kalibratie
- `docs/adr/` bevat beslissingsdocumenten en `docs/DECISIONS.md` de index

## Gevolgen
- Duidelijke navigatie en onderhoudbaarheid
- Eenvoudig build/test via `dotnet`
- Makkelijk uitbreiden met extra voorbeelden of drivers
