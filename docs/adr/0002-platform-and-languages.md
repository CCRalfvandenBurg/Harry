# 0002 - Platform en talen: C# en PowerShell
Datum: 2025-08-13
Status: accepted

## Context
Project draait primair op Windows en maakt gebruik van seriële/RS485 communicatie. Integratie met tooling en scripts is gewenst.

## Beslissing
- C# (.NET 6+) voor de kernbibliotheken en aansturing
- PowerShell voor setup, testen en automatisering

## Gevolgen
- Goede Windows-ondersteuning en tooling (VS/VS Code)
- Sterke typeveiligheid en performance voor device I/O
- Makkelijk te scripten setup en tests via PowerShell
