# ADR Proces (Architecture Decision Records)

Dit project gebruikt ADR's (Architecture Decision Records) om belangrijke architectuur- en ontwerpbeslissingen vast te leggen. Hierdoor kan iedereen, inclusief nieuwe bijdragers of nieuwe chatsessies, snel context inlezen en begrijpen waarom keuzes zijn gemaakt.

## Richtlijnen
- Elke ADR krijgt een oplopend nummer en een duidelijke bestandsnaam.
- ADR's zijn kort en to-the-point: Context → Beslissing → Gevolgen.
- Statussen: proposed, accepted, superseded, deprecated.
- Nieuwe ADR's worden toegevoegd via het script `scripts/dev/new-decision.ps1`.

## Structuur van een ADR
```
# {nummer} - {titel}
Datum: YYYY-MM-DD
Status: accepted|proposed|superseded|deprecated

## Context
Korte achtergrond en relevante informatie.

## Beslissing
De concrete keuze die is gemaakt.

## Gevolgen
Impact, trade-offs en vervolgstappen.
```

## Index
Zie `docs/DECISIONS.md` voor een automatische index met links naar alle ADR's.
