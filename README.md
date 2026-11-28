# La Torre

Gioco di ruolo in pixel art, scritto in Flutter.

Dall'esterno è una torre di pietra come tante. Dentro, ogni piano è un mondo intero:
prati, foreste, paludi, vulcani, cripte, cittadelle sospese nel cielo.
Sali, combatti, raccogli materiali e crea tutto il tuo equipaggiamento.

## Cosa c'è

- 3 razze (Umano, Elfo, Nano) e 3 classi (Guerriero, Rogue, Mago), 8 abilità per classe
- 10 piani su 50, boss ai piani 5 e 10, 40 mostri
- Combattimento a turni contro 1–3 nemici, stati alterati ed elementi
- Crafting in tre botteghe (Fucina, Alchimia, Cucina): le ricette si scoprono
  sperimentando, i materiali decidono la rarità, e alcune armi uniche nascono
  solo da combinazioni precise
- Cibo che cura e rinforza, esplorazione automatica in tempo reale,
  commissioni, negozio, 22 trofei
- Salvataggio locale, nessun server

## Avvio

```bash
flutter pub get
flutter run -d linux
```

Su Linux il pacchetto audio richiede GStreamer:

```bash
sudo apt install libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev gstreamer1.0-plugins-good gstreamer1.0-libav
```

Versione web (anche per provarla dal telefono sulla rete di casa):

```bash
flutter build web --release
cd build/web && python3 -m http.server 8080
```

## Modalità Dio

Per i test c'è un pannello che dà materiali, monete, livelli e piani.
Si spegne mettendo `kGodModeEnabled = false` in `lib/game/config.dart`.

## Crediti

Font: Press Start 2P e VT323 (SIL Open Font License).
Palette: Endesga 32.
