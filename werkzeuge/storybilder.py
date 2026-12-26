"""Erzeugt die Bilder für docs/storyvideo.md über Higgsfield, mehrere zugleich.

    python werkzeuge/storybilder.py AUFTRAEGE.json [--nur-schaetzen]

AUFTRAEGE.json: Liste aus {"name", "auftrag", "referenzen" (0 bis 3 Pfade unter assets/), "seed"}.
Zugang und Obergrenze je Lauf (MAX_USD_PER_RUN) kommen wie bei bild.py aus der .env.
Die Bilder landen in assets/vorlagen/story/, ihre Herkunft in assets/QUELLEN.md.
"""

from __future__ import annotations

import argparse
import concurrent.futures
import datetime
import json
import sys
import threading
import uuid
from pathlib import Path

import bild

ORDNER = bild.VORLAGEN / "story"
NEGATIV = ("text, letters, captions, watermark, logo, HUD, user interface, cartoon, anime, painterly, "
	"deformed hands, extra limbs, blood, gore, nudity, bells")
SPERRE = threading.Lock()


def main() -> int:
	p = argparse.ArgumentParser()
	p.add_argument("auftraege", type=Path)
	p.add_argument("--nur-schaetzen", action="store_true")
	a = p.parse_args()
	e = bild.lies_einstellungen()
	schluessel, grenze = f"{e['HF_API_KEY_ID']}:{e['HF_API_KEY_SECRET']}", float(e["MAX_USD_PER_RUN"])
	liste = json.loads(a.auftraege.read_text(encoding="utf-8"))
	for x in liste:
		x["pfade"] = [bild.referenz(bild.WURZEL / r) for r in x.get("referenzen", [])]
		x["endpunkt"], grund = bild.MODELLE["qwen-edit" if x["pfade"] else "qwen"]
		x["inhalt"] = {"prompt": x["auftrag"], **grund, "aspect_ratio": "16:9", "negative_prompt": NEGATIV, "seed": x["seed"]}
		if list(ORDNER.glob(f"{x['name']}_s{x['seed']}.*")):
			raise bild.Fehler(f"{x['name']}_s{x['seed']} existiert schon.", 2)

	summe = 0.0
	for endpunkt in {x["endpunkt"] for x in liste}:
		gleiche = [x for x in liste if x["endpunkt"] == endpunkt]
		frage = dict(gleiche[0]["inhalt"])
		if gleiche[0]["pfade"]:
			frage["image_urls"] = ["https://example.com/0.png"] * max(len(x["pfade"]) for x in gleiche)
		preis = bild.preis_in_usd(bild.anfrage("POST", f"{bild.API}/estimate/{endpunkt}", schluessel, frage), 0, False, "2k")
		summe += preis * len(gleiche)
	print(f"{len(liste)} Bilder, geschätzt {summe:.3f} $, Obergrenze je Lauf {grenze:.2f} $")
	if a.nur_schaetzen:
		return 0
	if summe > grenze:
		raise bild.Fehler("Das liegt über MAX_USD_PER_RUN. Nichts erzeugt.")
	ORDNER.mkdir(parents=True, exist_ok=True)
	hochgeladen = {pfad: bild.hochladen(pfad, schluessel) for pfad in {q for x in liste for q in x["pfade"]}}

	def erzeuge(x: dict) -> str:
		inhalt = dict(x["inhalt"])
		if x["pfade"]:
			inhalt["image_urls"] = [hochgeladen[q] for q in x["pfade"]]
		antwort = bild.anfrage("POST", f"{bild.API}/{x['endpunkt']}", schluessel, inhalt, {"Idempotency-Key": str(uuid.uuid4())})
		stand = bild.warte_auf_ergebnis(str(antwort["status_url"]), schluessel)
		if stand["status"] != "completed" or not stand.get("images"):
			return f"GESCHEITERT {x['name']}: {stand['status']} {stand.get('error') or ''}"
		medium = stand["images"][0]
		ziel = ORDNER / f"{x['name']}_s{x['seed']}{bild.endung(medium)}"
		bild.lade_datei(str(medium["url"]), ziel)
		weitere = {k: v for k, v in x["inhalt"].items() if k != "prompt"}
		weitere["referenzen"] = [q.relative_to(bild.WURZEL).as_posix() for q in x["pfade"]]
		with SPERRE:
			bild.trage_in_quellen_ein([f"| `{ziel.relative_to(bild.WURZEL).as_posix()}` | {x['endpunkt']} | "
				f"{datetime.date.today().isoformat()} | {bild.tabellenzelle(json.dumps(weitere, ensure_ascii=False))} | "
				f"{bild.tabellenzelle(x['auftrag'])} |"])
		return f"fertig {ziel.name}"

	schlecht = 0
	with concurrent.futures.ThreadPoolExecutor(8) as pool:
		laeufe = {pool.submit(erzeuge, x): x["name"] for x in liste}
		for lauf in concurrent.futures.as_completed(laeufe):
			try:
				meldung = lauf.result()
			except bild.Fehler as f:
				meldung = f"GESCHEITERT {laeufe[lauf]}: {f}"
			schlecht += meldung.startswith("GESCHEITERT")
			print(meldung, flush=True)
	return 1 if schlecht else 0


if __name__ == "__main__":
	sys.stdout.reconfigure(encoding="utf-8")
	sys.stderr.reconfigure(encoding="utf-8")
	try:
		sys.exit(main())
	except bild.Fehler as fehler:
		print(f"FEHLER: {fehler}", file=sys.stderr)
		sys.exit(fehler.code)
