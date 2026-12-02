#!/usr/bin/env python3
"""
Genera gli sprite dei 40 mostri di La Torre con l'API di PixelLab.

Non serve installare niente: usa solo Python.

USO (dalla cartella del progetto):
  python3 tools/genera_mostri.py --saldo         credito rimasto sul tuo account
  python3 tools/genera_mostri.py --prova         genera UN mostro di prova (il cinghiale)
                                                 in tools/anteprima/, non tocca il gioco
  python3 tools/genera_mostri.py --tutti         genera tutti i mostri che mancano e li
                                                 mette in assets/game/monsters/
  python3 tools/genera_mostri.py --solo yeti arpia   rigenera solo quelli indicati
  python3 tools/genera_mostri.py --elenco        mostra la lista dei mostri

La chiave va nel file tools/.env, in una riga così:
  PIXELLAB_SECRET=la-tua-chiave
Il file tools/.env non va mai su GitHub (è escluso da .gitignore).

Lo stile resta coerente così:
  1. con --prova generi il cinghiale; se ti piace, diventa il RIFERIMENTO di stile
     (viene salvato in tools/riferimento.png);
  2. con --tutti ogni altro mostro viene generato usando quel riferimento,
     con la stessa palette di 32 colori del gioco e lo stesso tipo di contorno.
Le immagini vecchie vengono spostate in tools/vecchi/ prima di essere sostituite.
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import shutil
import struct
import sys
import time
import urllib.error
import urllib.request
import zlib
from pathlib import Path

# ─── Impostazioni ───────────────────────────────────────────────────────────

BASE_URL = os.environ.get("PIXELLAB_BASE_URL", "https://api.pixellab.ai/v1")
SIZE_NORMAL = 48   # mostri normali: 48×48 (nel gioco ingranditi 2×)
SIZE_BOSS = 64     # boss: 64×64

ROOT = Path(__file__).resolve().parent.parent       # cartella del progetto
TOOLS = ROOT / "tools"
ASSETS = ROOT / "assets" / "game" / "monsters"
PREVIEW = TOOLS / "anteprima"
OLD = TOOLS / "vecchi"
REFERENCE = TOOLS / "riferimento.png"
ENV_FILE = TOOLS / ".env"

# Stile comune a tutti gli sprite
STYLE = {
    "outline": "single color black outline",
    "shading": "medium shading",
    "detail": "medium detail",
    "view": "side",
    "direction": "west",
}
STYLE_PROMPT = ("16-bit fantasy RPG enemy sprite, full body, centered, facing left, "
                "bold readable silhouette, transparent background")
NEGATIVE = "text, letters, watermark, frame, border, background scenery, ground, shadow on floor, multiple creatures"

# Palette del gioco (Endesga 32): gli sprite usano solo questi colori
PALETTE = ("be4a2f d77643 ead4aa e4a672 b86f50 733e39 3e2731 a22633 e43b44 f77622 "
           "feae34 fee761 63c74d 3e8948 265c42 193c3e 124e89 0099db 2ce8f5 ffffff "
           "c0cbdc 8b9bb4 5a6988 3a4466 262b44 181425 ff0044 68386c b55088 f6757a "
           "e8b796 c28569").split()

# ─── I 40 mostri: id del file → descrizione per il generatore ──────────────

MONSTERS: dict[str, str] = {
    # Piano 1 · Prati del Risveglio
    "slime_verde": "a cute bouncy green slime blob with two big shiny eyes",
    "ratto_gigante": "a giant rat as big as a dog, mangy grey-brown fur, yellow teeth, long pink tail",
    "lupo_grigio": "a snarling grey wolf, lean and fierce, yellow eyes, ready to pounce",
    "cinghiale": "an angry wild boar with big curved ivory tusks and bristly brown fur, charging",
    # Piano 2 · Bosco Sussurrante
    "micotide": "a walking mushroom creature with a big red cap with white spots, stubby legs, angry face",
    "ragno_tessitore": "a large dark purple spider with pale markings and many glinting eyes",
    "folletto_spinoso": "a mischievous forest imp made of living wood and green leaves, covered in thorns",
    "orso_bruno": "a huge brown bear standing on its hind legs, roaring, claws raised",
    # Piano 3 · Palude Nebbiosa
    "rana_gigante": "a giant mossy green swamp toad with a long pink tongue",
    "sanguisuga": "a giant dark red leech rearing up, round mouth full of tiny teeth",
    "spirito_nebbia": "a pale grey ghost made of swirling fog with glowing cyan eyes",
    "lucertola_palude": "a big armored swamp lizard like a small crocodile, dark green scales",
    # Piano 4 · Caverne di Cristallo
    "pipistrello": "a cave bat with wide purple leathery wings spread, fanged mouth open",
    "coboldo_minatore": "a small orange-scaled kobold miner with a helmet with a candle and a pickaxe",
    "verme_rocce": "a giant stone worm bursting out of rocks, round mouth with rings of teeth",
    "golem_quarzo": "a bulky golem made of pale blue quartz crystals, glowing cracks",
    # Piano 5 · Rovine del Guardiano
    "scheletro_soldato": "a skeleton soldier with a rusty helmet, a round red shield and a notched sword",
    "gargoyle": "a grey stone gargoyle with horns and bat wings, crouching",
    "cultista": "a hooded cultist in tattered dark red robes holding a purple-orange flame",
    "colosso_bronzo": "boss: a towering bronze colossus statue golem with green patina, a glowing fiery heart in its chest, huge fists",
    # Piano 6 · Pendii Innevati
    "lupo_neve": "a white snow wolf with icy blue eyes, frost on its fur",
    "yeti": "a hulking white-furred yeti with blue-grey skin on face and hands, roaring",
    "slime_ghiaccio": "a bouncy cyan ice slime blob, frozen and shiny, with two eyes",
    "spettro_gelo": "an icy blue ghost with frozen shards and glowing white eyes",
    # Piano 7 · Cuore del Vulcano
    "slime_magma": "a bubbling red-orange magma slime blob dripping lava, with two eyes",
    "salamandra": "a fiery red salamander lizard with flames along its back",
    "coboldo_fiamma": "a red-scaled kobold with a glowing red-hot pickaxe and ember sparks",
    "golem_magma": "a lava golem made of black rock with glowing orange magma cracks",
    # Piano 8 · Giungla Velenosa
    "ragno_velenoso": "an emerald green venomous spider with a skull-like marking, dripping venom",
    "rana_dardo": "a small poison dart frog, bright blue with black spots",
    "micotide_putrido": "a rotten purple mushroom creature oozing toxic spores",
    "driade_corrotta": "a corrupted dark dryad made of twisted black branches and thorny vines, glowing green eyes",
    # Piano 9 · Cripta degli Antichi
    "cavaliere_nero": "a skeleton knight in dark steel armor with a tattered cape and a longsword",
    "spettro_cripta": "a wailing green ghost in torn burial shrouds",
    "pipistrello_vampiro": "a blood-red vampire bat with wings spread and long fangs",
    "negromante": "a necromancer in purple hooded robes holding a skull-topped staff with green fire",
    # Piano 10 · Cittadella del Cielo
    "gargoyle_tempesta": "a blue storm gargoyle with yellow lightning crackling across its stone wings",
    "arpia": "a harpy, half woman half bird, tan feathers, sharp talons, wings spread",
    "golem_fulmine": "a golem made of yellow crystal with lightning bolts trapped inside",
    "titano_tempesta": "boss: a colossal storm titan in sky-blue armor with a thundering glowing heart, lightning around its fists",
}
BOSSES = {"colosso_bronzo", "titano_tempesta"}
TEST_MONSTER = "cinghiale"

# ─── Utilità ────────────────────────────────────────────────────────────────


def load_secret() -> str:
    secret = os.environ.get("PIXELLAB_SECRET", "").strip()
    if not secret and ENV_FILE.exists():
        for line in ENV_FILE.read_text(encoding="utf-8").splitlines():
            if line.strip().startswith("PIXELLAB_SECRET="):
                secret = line.split("=", 1)[1].strip().strip('"').strip("'")
    if not secret or secret == "metti-qui-la-tua-chiave":
        sys.exit(f"Manca la chiave. Scrivila nel file {ENV_FILE} così:\n  PIXELLAB_SECRET=la-tua-chiave")
    return secret


def png_bytes(width: int, height: int, rgba_rows: list[bytes]) -> bytes:
    """Crea un PNG senza librerie esterne."""
    def chunk(tag: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    raw = b"".join(b"\x00" + row for row in rgba_rows)
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9))
            + chunk(b"IEND", b""))


def palette_png_b64() -> str:
    """Un'immagine 32×1 con i colori del gioco: il generatore userà solo questi."""
    row = b"".join(bytes.fromhex(h) + b"\xff" for h in PALETTE)
    return base64.b64encode(png_bytes(len(PALETTE), 1, [row])).decode()


def png_size(data: bytes) -> tuple[int, int]:
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("il file ricevuto non è un PNG")
    return struct.unpack(">II", data[16:24])


def b64_image(path: Path) -> dict:
    return {"type": "base64", "base64": base64.b64encode(path.read_bytes()).decode(), "format": "png"}


def png_read_rgba(data: bytes) -> tuple[int, int, list[bytes]]:
    """Legge un PNG semplice (8 bit, RGB/RGBA/palette) e restituisce le righe in RGBA."""
    w, h = png_size(data)
    pos, idat, plte, trns = 8, b"", b"", b""
    depth = ctype = interlace = 0
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        tag, body = data[pos + 4:pos + 8], data[pos + 8:pos + 8 + n]
        if tag == b"IHDR":
            depth, ctype, interlace = body[8], body[9], body[12]
        elif tag == b"PLTE":
            plte = body
        elif tag == b"tRNS":
            trns = body
        elif tag == b"IDAT":
            idat += body
        pos += n + 12
    if depth != 8 or interlace or ctype not in (2, 3, 6):
        raise ValueError("formato PNG non gestito")
    bpp = {2: 3, 3: 1, 6: 4}[ctype]
    raw = zlib.decompress(idat)
    stride = w * bpp
    prev = bytearray(stride)
    rows: list[bytes] = []
    i = 0
    for _ in range(h):
        f = raw[i]
        line = bytearray(raw[i + 1:i + 1 + stride])
        i += 1 + stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + b) & 255
            elif f == 3:
                line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[x] = (line[x] + pr) & 255
        prev = line
        if ctype == 6:
            rows.append(bytes(line))
        elif ctype == 2:
            rows.append(b"".join(bytes(line[k:k + 3]) + b"\xff" for k in range(0, stride, 3)))
        else:
            out = bytearray()
            for idx in line:
                out += plte[idx * 3:idx * 3 + 3] + bytes([trns[idx] if idx < len(trns) else 255])
            rows.append(bytes(out))
    return w, h, rows


def style_image_for(size: int) -> dict:
    """Il riferimento deve avere la stessa misura della tela: per i boss lo centro su 64×64."""
    data = REFERENCE.read_bytes()
    w, h = png_size(data)
    if (w, h) == (size, size):
        return b64_image(REFERENCE)
    w, h, rows = png_read_rgba(data)
    ox, oy = (size - w) // 2, (size - h) // 2
    empty = b"\x00\x00\x00\x00"
    out = []
    for y in range(size):
        sy = y - oy
        if 0 <= sy < h:
            out.append(empty * ox + rows[sy] + empty * (size - w - ox))
        else:
            out.append(empty * size)
    return {"type": "base64", "base64": base64.b64encode(png_bytes(size, size, out)).decode(), "format": "png"}


def call(secret: str, endpoint: str, payload: dict | None = None, method: str = "POST") -> dict:
    url = f"{BASE_URL}/{endpoint}"
    data = json.dumps(payload).encode() if payload is not None else None
    for attempt in range(4):
        req = urllib.request.Request(url, data=data, method=method, headers={
            "Authorization": f"Bearer {secret}",
            "Content-Type": "application/json",
        })
        try:
            with urllib.request.urlopen(req, timeout=180) as r:
                return json.loads(r.read().decode())
        except urllib.error.HTTPError as e:
            body = e.read().decode(errors="replace")
            if e.code == 429 and attempt < 3:
                print("  Troppe richieste, aspetto 20 secondi...")
                time.sleep(20)
                continue
            if e.code == 401:
                sys.exit("Chiave non valida (errore 401). Controlla tools/.env.")
            if e.code == 402:
                sys.exit("Credito esaurito (errore 402). Controlla il tuo piano su pixellab.ai.")
            sys.exit(f"Errore {e.code} da PixelLab:\n{body}")
        except urllib.error.URLError as e:
            if attempt < 3:
                print(f"  Connessione non riuscita ({e.reason}), riprovo...")
                time.sleep(5)
                continue
            sys.exit(f"Impossibile raggiungere PixelLab: {e.reason}")
    sys.exit("PixelLab non risponde, riprova più tardi.")


def generate(secret: str, monster_id: str, use_reference: bool) -> tuple[bytes, float]:
    size = SIZE_BOSS if monster_id in BOSSES else SIZE_NORMAL
    description = f"{MONSTERS[monster_id]}, {STYLE_PROMPT}"
    common = {
        "description": description,
        "negative_description": NEGATIVE,
        "image_size": {"width": size, "height": size},
        "no_background": True,
        "color_image": {"type": "base64", "base64": palette_png_b64(), "format": "png"},
        **STYLE,
    }
    if use_reference and REFERENCE.exists():
        # BitForge: segue lo stile del riferimento
        payload = {**common, "style_image": style_image_for(size), "style_strength": 35.0,
                   "text_guidance_scale": 6.0, "extra_guidance_scale": 3.0}
        res = call(secret, "generate-image-bitforge", payload)
    else:
        payload = {**common, "text_guidance_scale": 8.0}
        res = call(secret, "generate-image-pixflux", payload)
    img = base64.b64decode(res["image"]["base64"])
    w, h = png_size(img)
    if (w, h) != (size, size):
        print(f"  Attenzione: ricevuto {w}×{h} invece di {size}×{size}")
    return img, float(res.get("usage", {}).get("usd", 0.0))


def save_monster(monster_id: str, img: bytes) -> None:
    ASSETS.mkdir(parents=True, exist_ok=True)
    target = ASSETS / f"{monster_id}.png"
    if target.exists():
        OLD.mkdir(parents=True, exist_ok=True)
        backup = OLD / f"{monster_id}.png"
        if not backup.exists():
            shutil.copy2(target, backup)
    target.write_bytes(img)


# ─── Comandi ────────────────────────────────────────────────────────────────


def cmd_balance(secret: str) -> None:
    res = call(secret, "balance", method="GET")
    print(f"Credito: {res.get('usd', '?')} dollari")


def cmd_test(secret: str) -> None:
    PREVIEW.mkdir(parents=True, exist_ok=True)
    print(f"Genero il mostro di prova: {TEST_MONSTER}...")
    img, usd = generate(secret, TEST_MONSTER, use_reference=False)
    out = PREVIEW / f"{TEST_MONSTER}.png"
    out.write_bytes(img)
    shutil.copy2(out, REFERENCE)
    print(f"Fatto (costo {usd:.4f} $).")
    print(f"  Anteprima: {out}")
    print(f"  Riferimento di stile salvato in: {REFERENCE}")
    print("Se ti piace, lancia --tutti. Se no, rilancia --prova per un altro tentativo.")


def cmd_generate(secret: str, ids: list[str], only_missing: bool) -> None:
    if not REFERENCE.exists():
        print("Nessun riferimento di stile: genero senza (consigliato prima --prova).")
    total = 0.0
    done = 0
    for i, mid in enumerate(ids, 1):
        if only_missing and (ASSETS / f"{mid}.png").exists() and (OLD / f"{mid}.png").exists():
            print(f"[{i}/{len(ids)}] {mid}: già generato, salto")
            continue
        if mid == TEST_MONSTER and (PREVIEW / f"{mid}.png").exists():
            # il mostro di prova è già pronto: non si spende un'altra generazione
            save_monster(mid, (PREVIEW / f"{mid}.png").read_bytes())
            print(f"[{i}/{len(ids)}] {mid}: uso quello della prova")
            done += 1
            continue
        print(f"[{i}/{len(ids)}] {mid}...", end=" ", flush=True)
        img, usd = generate(secret, mid, use_reference=True)
        save_monster(mid, img)
        total += usd
        done += 1
        print(f"ok ({usd:.4f} $)")
        time.sleep(1)
    print(f"\nFinito: {done} sprite in {ASSETS} · costo totale {total:.4f} $")
    print(f"Le immagini vecchie sono in {OLD}.")


def main() -> None:
    ap = argparse.ArgumentParser(description="Genera gli sprite dei mostri con PixelLab.")
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--saldo", action="store_true", help="mostra il credito rimasto")
    g.add_argument("--prova", action="store_true", help="genera un mostro di prova")
    g.add_argument("--tutti", action="store_true", help="genera tutti i mostri che mancano")
    g.add_argument("--solo", nargs="+", metavar="ID", help="rigenera solo questi mostri")
    g.add_argument("--elenco", action="store_true", help="mostra la lista dei mostri")
    args = ap.parse_args()

    if args.elenco:
        for mid, desc in MONSTERS.items():
            print(f"{mid:22} {'(boss) ' if mid in BOSSES else ''}{desc}")
        return

    secret = load_secret()
    if args.saldo:
        cmd_balance(secret)
    elif args.prova:
        cmd_test(secret)
    elif args.tutti:
        cmd_generate(secret, list(MONSTERS), only_missing=True)
    elif args.solo:
        unknown = [m for m in args.solo if m not in MONSTERS]
        if unknown:
            sys.exit(f"Mostri sconosciuti: {', '.join(unknown)}. Usa --elenco per la lista.")
        cmd_generate(secret, args.solo, only_missing=False)


if __name__ == "__main__":
    main()
