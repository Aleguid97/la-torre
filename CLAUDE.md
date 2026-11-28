# La Torre (`dnd_prova`)

Gioco di ruolo in pixel art: una torre a piani, combattimento a turni stile Pokémon,
crafting come cuore del gioco. Flutter 3.44.8 / Dart 3.12.2, Riverpod per lo stato,
salvataggio in un file JSON locale. Target: Linux desktop, Android, web.

## Comandi

```bash
flutter pub get
flutter analyze            # deve restare a 0 problemi
flutter run -d linux
flutter build web --release
```

## Struttura

- `lib/main.dart` avvia `TowerGameApp` (`lib/game/game_app.dart`)
- `lib/game/models/` modelli (statistiche, rarità, definizioni, personaggio, commissioni)
- `lib/game/data/` contenuti: razze e classi, abilità, materiali, mostri, piani,
  oggetti, ricette, cibo, negozio e commissioni, trofei
- `lib/game/engine/` regole: progressione, combattimento, crafting, esplorazione, drop
- `lib/game/state/` `GameController` (Riverpod) e salvataggio
- `lib/game/ui/pixel/` sistema visivo: palette, icone a griglia, pannelli, pulsanti, scenari
- `lib/game/ui/screens/` schermate
- `lib/game/config.dart` interruttore della modalità Dio
- `lib/models/currency.dart` valuta (rame, argento, oro)
- `assets/game/` sprite dei mostri, musica, font

## Regole del progetto

- Consegnare sempre file completi, mai pezzi di codice da incollare.
- Testi del gioco in italiano.
- Grafica: solo colori della palette `Px` (Endesga 32), font PressStart per titoli
  e pulsanti, VT323 per i testi, componenti di `ui/pixel/`. Niente icone Material
  nell'interfaccia: usare `PixelIcon`.
- Nuovi contenuti si aggiungono nei file di `data/` con lo stesso formato.
  Le ricette uniche usano `exact` (materiali precisi per id) e hanno rarità ed elementi fissi.
- Dopo ogni modifica ai mostri, controllare il bilanciamento: al livello consigliato
  si devono vincere circa l'80–95% degli scontri.
