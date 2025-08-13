# 0003 - Motorcontrollers via RS485 (MKS57D/MKS42)
Datum: 2025-08-13
Status: accepted

## Context
De robotarm gebruikt closed-loop motor shields (MKS57D voor NEMA 23 en MKS42 voor NEMA 17) die via RS485 aangestuurd worden.

## Beslissing
- Communicatie via RS485 seriële poorten
- Adressering per motor en configureerbare baudrates

## Gevolgen
- Robuuste en lange-kabel communicatie
- Noodzaak voor COM-poort beheer en baudrate-afstemming
- Test- en kalibratiescripts noodzakelijk
