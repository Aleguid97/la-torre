# La Torre

Un gioco di ruolo in pixel art, a turni, con il crafting al centro di tutto.

Dall'esterno è una torre di pietra come tante. Dentro, ogni piano è un mondo intero:
prati, foreste, paludi, caverne di cristallo, rovine, ghiacciai, vulcani, giungle,
cripte e, in cima, il Picco dei Draghi. Sali, combatti, raccogli materiali e crea
con le tue mani tutto il tuo equipaggiamento.

## Cosa c'è

- **3 razze** (Umano, Elfo, Nano) e **3 classi** (Guerriero, Rogue, Mago), con 8 abilità per classe
- **10 piani**, 41 mostri e 2 boss: il Colosso di Bronzo al piano 5 e il Drago Antico al piano 10
- **Combattimento a turni** contro 1–3 nemici, con veleno, bruciature, stordimenti ed elementi
- **Crafting in tre botteghe**, cioè Fucina, Alchimia e Cucina. Le ricette si comprano, si guadagnano o si scoprono sperimentando, e la rarità dipende dai materiali che usi
- **14 armi e armature uniche** che nascono solo da combinazioni segrete di materiali precisi. Per scoprirle, leggi bene le descrizioni dei materiali e cerca i frammenti di ricetta
- **Cibo** che cura e rinforza, **spedizioni** che durano ore reali, **commissioni**, un **emporio** e **22 trofei**
- Musica chiptune, salvataggio sul tuo computer, nessun account e nessun server

---

## Come giocare dal tuo PC

Il gioco è fatto con **Flutter**, quindi la prima volta va installato Flutter e poi si avvia il gioco con un comando.
Ci vogliono 15–30 minuti, poi basta un comando per giocare.

### 1. Installa gli strumenti

**Git** serve a scaricare il gioco, **Flutter** ad avviarlo.

<details>
<summary><b>Windows</b></summary>

1. Installa **Git**: <https://git-scm.com/download/win> (vanno bene tutte le opzioni predefinite).
2. Installa **Visual Studio 2022 Community**: <https://visualstudio.microsoft.com/it/downloads/>.
   Durante l'installazione spunta il carico di lavoro **"Sviluppo di applicazioni desktop con C++"**.
   Serve a Flutter per creare il programma Windows.
3. Installa **Flutter** seguendo la guida ufficiale: <https://docs.flutter.dev/get-started/install/windows/desktop>.
4. Apri **PowerShell** e controlla che sia tutto a posto:
   ```powershell
   flutter doctor
   ```
   Le righe **Flutter** e **Visual Studio** devono avere la spunta verde.
   Android, Chrome e Android Studio non servono.

</details>

<details>
<summary><b>Linux (Ubuntu, Mint, Debian)</b></summary>

```bash
sudo apt update
sudo apt install git curl clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev \
  libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev gstreamer1.0-plugins-good gstreamer1.0-libav
sudo snap install flutter --classic
flutter doctor
```

La riga **Linux toolchain** deve avere la spunta verde. Le librerie GStreamer servono per la musica.

</details>

<details>
<summary><b>macOS</b></summary>

1. Installa **Xcode** dall'App Store e aprilo una volta per accettare la licenza.
2. Installa **Flutter** seguendo la guida ufficiale: <https://docs.flutter.dev/get-started/install/macos/desktop>.
3. Nel Terminale:
   ```bash
   flutter doctor
   ```
   Le righe **Flutter** e **Xcode** devono avere la spunta verde.

</details>

### 2. Scarica il gioco

Nel terminale (su Windows in PowerShell):

```bash
git clone https://github.com/Aleguid97/la-torre.git
cd la-torre
flutter pub get
```

### 3. Avvia

| Sistema | Comando |
|---|---|
| Windows | `flutter run -d windows --release` |
| Linux | `flutter run -d linux --release` |
| macOS | `flutter run -d macos --release` |

La prima volta ci mette qualche minuto a compilare, le volte dopo è molto più veloce.
Per chiudere il gioco chiudi la finestra, oppure premi `q` nel terminale.

### Aggiornare il gioco

Quando esce una versione nuova, dalla cartella `la-torre`:

```bash
git pull
flutter pub get
flutter run -d windows --release
```

Al posto di `windows` metti il tuo sistema. I salvataggi restano.

---

## Primi passi

1. **Crea il tuo eroe.** Scegli razza e classe. Il Guerriero è il più facile per cominciare, il Mago il più forte quando lo conosci.
2. **In città** (Valguado) trovi tutto il resto:
   - **Ingresso della Torre**: si combatte salendo un piano alla volta. Il livello consigliato è scritto su ogni piano.
   - **Spedizioni**: mandi l'eroe a esplorare da solo per un tempo reale, da 15 minuti a 8 ore. Torna con materiali ed esperienza, anche a gioco chiuso.
   - **Fucina, Alchimia, Cucina**: metti i materiali sul banco e prova. Conta il **tipo** di materiale (metallo, legno, pelle...). La **rarità** dei materiali decide quella dell'oggetto.
   - **Emporio di Tessa**: compri materiali e ricette, vendi il bottino.
   - **Ufficio Commissioni**: incarichi che pagano in monete, materiali e ricette.
3. **Mangia prima di salire.** I piatti cucinati curano e danno bonus per alcuni scontri, e se ne possono avere più di uno insieme.
4. **Se perdi** torni in città e perdi metà del bottino raccolto nella torre. L'equipaggiamento resta.

**Consiglio:** le armi uniche non si comprano. Leggi le descrizioni dei materiali rari, perché alcune raccontano a cosa servono. Vincendo scontri, battendo i boss e tornando dalle spedizioni trovi anche **frammenti di ricetta**: alla Fucina, sotto "Frammenti di ricetta", puoi leggerli e provare a indovinare la combinazione. Al terzo frammento la ricetta è tua.

---

## Problemi comuni

- **`flutter` non è riconosciuto come comando**: chiudi e riapri il terminale dopo aver installato Flutter. Se non basta, rileggi il passo della guida ufficiale che aggiunge Flutter al PATH.
- **Windows: errore su Visual Studio o CMake**: riapri il programma di installazione di Visual Studio e controlla che il carico di lavoro "Sviluppo di applicazioni desktop con C++" sia installato.
- **Linux: niente musica o errore su GStreamer**: installa i pacchetti GStreamer elencati sopra.
- **Il gioco non parte dopo un aggiornamento**: dalla cartella del gioco lancia `flutter clean`, poi `flutter pub get`, poi di nuovo il comando di avvio.
- **La musica**: si spegne e si accende con l'icona della nota in alto, in città.

## Per chi sviluppa

- Codice del gioco: `lib/game/` (dati in `data/`, regole in `engine/`, schermate in `ui/`)
- Sprite dei mostri: `assets/game/monsters/`
- **Modalità Dio** (stella in alto, in città): materiali, monete, livelli e piani per i test.
  Si spegne con `kGodModeEnabled = false` in `lib/game/config.dart`.

## Crediti

- Font: Press Start 2P e VT323 (SIL Open Font License)
- Palette dell'interfaccia: Endesga 32
- Sprite dei mostri: in parte generati con PixelLab, in parte da pacchetti di pixel art
