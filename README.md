<p align="center"><img src="docs/icon.png" width="128" alt="Icona di Verba"></p>

<h1 align="center">Verba</h1>
<p align="center"><i>Quid accidit?</i> — Racconta una situazione, ricevi la frase latina perfetta per rispondere.</p>

---

**Verba** è un'app iOS 26 in SwiftUI che usa **Apple Intelligence** (framework *Foundation Models*, modello on-device) per trasformare una situazione della vita quotidiana in una risposta in latino.

## Funzioni

- ✍️ **Racconta la situazione** — es. *"La prof aveva promesso di non interrogare e invece mi ha chiamato"*
- 🎭 **Scegli il tono** — Elegante, Ironico, Tagliente, Saggio
- 🏛️ **Ricevi la frase latina** con:
  - **Come si dice** — pronuncia per italiani, sillabata, con l'accento in maiuscolo (es. `VER-ba VO-lant`)
  - 🔊 ascolto della pronuncia con voce italiana
  - traduzione, perché funziona, fonte (autore/opera o *Composizione originale*)
- 🕰️ **Cronologia** — titolo della situazione + frase latina; tocca per vedere tutti i dettagli, cerca, aggiungi alle preferite, scorri per eliminare
- 💎 **Liquid Glass** ovunque: tab bar, schede, chip, pulsanti `.glass` / `.glassProminent`, `GlassEffectContainer`

## Design

Stile "Imperial Noir", ispirato ai concept dark-editorial di Dribbble: sfondo *mesh gradient* animato (inchiostro, porpora, terracotta pompeiana, oro), tipografia serif New York in corsivo per il latino, etichette in maiuscoletto spaziato come un'epigrafe, ornamenti a losanga e allori.

## Requisiti

- iOS 26 o successivo
- iPhone compatibile con Apple Intelligence (iPhone 15 Pro, serie 16, 17 o successivi) con Apple Intelligence attivo

## Installazione

Ogni push su `main` compila l'app con GitHub Actions e pubblica una **Release** con `Verba.ipa` (non firmata).

1. Scarica `Verba.ipa` dall'ultima [Release](../../releases/latest)
2. Installala con **AltStore**, **SideStore** o **Sideloadly** (firmano l'app con il tuo Apple ID)

## Compilare in locale

```bash
brew install xcodegen
xcodegen generate
open Verba.xcodeproj
```

## Struttura

```
Sources/
  VerbaApp.swift              App + TabView
  Models/Responsum.swift      Modello SwiftData della cronologia, toni
  Services/LatinGenerator.swift  Foundation Models (@Generable)
  Services/Speaker.swift      Sintesi vocale della pronuncia
  Views/                      Compose, Cronologia, Dettaglio, Tema
project.yml                   Progetto XcodeGen
.github/workflows/build.yml   Build e release automatica
```
