"""Erzeugt Bilder über die Higgsfield-API und hält ihre Herkunft fest.

Aufruf im Wurzelordner des Repos:

    python werkzeuge/bild.py "Auftragstext" --ordner gegner --name hoellenhund

Ablauf:
1. Schlüssel und Obergrenze aus der Umgebung oder aus .env lesen
   (HF_API_KEY_ID, HF_API_KEY_SECRET, MAX_USD_PER_RUN).
2. Kosten bei Higgsfield schätzen lassen. Liegt die Summe über MAX_USD_PER_RUN,
   bricht das Skript ab, bevor etwas bezahlt wird.
3. Je Bild einen Auftrag senden, den Status abfragen und das Ergebnis nach
   assets/vorlagen/<ordner>/<name>_s<seed>.<endung> laden. Higgsfield hält die
   Dateien nur etwa sieben Tage vor.
4. Neben jedes Bild eine .json mit allen Angaben legen und eine Zeile in
   assets/QUELLEN.md unter „Bilder aus Higgsfield“ eintragen.

Ohne --seed wählt das Skript einen Seed und schreibt ihn mit. Bei --anzahl N
bekommen die Bilder die Seeds seed, seed+1, … So lässt sich jedes Bild mit
demselben Auftrag wiederholen.

Exit-Code 0: alles erzeugt. 1: Fehler bei Higgsfield, Obergrenze überschritten
oder ein Auftrag gescheitert. 2: falsche Argumente oder fehlender Schlüssel.
Braucht nur die Standardbibliothek von Python 3.10 oder neuer.
"""

from __future__ import annotations

import argparse
import datetime
import json
import os
import random
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
from pathlib import Path
from typing import Any

API = "https://api.higgsfield.ai"
BEDINGUNGEN = "https://higgsfield.ai/terms, Stand 23. Oktober 2026"
WURZEL = Path(__file__).resolve().parent.parent
VORLAGEN = WURZEL / "assets" / "vorlagen"
QUELLEN = WURZEL / "assets" / "QUELLEN.md"
QUELLEN_ABSCHNITT = "## Bilder aus Higgsfield"
AGENT = "hellbound-bild/1"

# Kurzname: Endpunkt und Grundeinstellungen. Ein Endpunkt mit „/“ geht auch
# direkt, etwa --modell recraft/v4.1/text-to-image. Felder je Modell stehen in
# der Doku unter https://docs.higgsfield.ai/docs/models/image-generation.md
MODELLE: dict[str, tuple[str, dict[str, Any]]] = {
	"qwen": ("alibaba/qwen-image-3/text-to-image", {"resolution": "2k"}),
	"soul2": ("higgsfield-ai/soul/v2/standard", {"resolution": "1080p"}),
}
STANDARD_MODELL = "qwen"

ABFRAGE_START_S = 2.0
ABFRAGE_HOECHSTENS_S = 10.0
WARTEZEIT_HOECHSTENS_S = 15 * 60
VERSUCHE_BEI_UEBERLAST = 5


class Fehler(Exception):
	"""Ein Fehler, der mit Meldung und Exit-Code endet."""

	def __init__(self, meldung: str, code: int = 1) -> None:
		super().__init__(meldung)
		self.code = code


def lies_einstellungen() -> dict[str, str]:
	werte: dict[str, str] = {}
	env_datei = WURZEL / ".env"
	if env_datei.exists():
		for zeile in env_datei.read_text(encoding="utf-8").splitlines():
			zeile = zeile.strip()
			if not zeile or zeile.startswith("#") or "=" not in zeile:
				continue
			schluessel, wert = zeile.split("=", 1)
			werte[schluessel.strip()] = wert.strip().strip('"').strip("'")
	for schluessel in ("HF_API_KEY_ID", "HF_API_KEY_SECRET", "MAX_USD_PER_RUN"):
		if os.environ.get(schluessel):
			werte[schluessel] = os.environ[schluessel]
	for pflicht in ("HF_API_KEY_ID", "HF_API_KEY_SECRET", "MAX_USD_PER_RUN"):
		if not werte.get(pflicht):
			raise Fehler(f"{pflicht} fehlt, weder in der Umgebung noch in .env.", 2)
	return werte


def anfrage(
	methode: str, adresse: str, schluessel: str | None, inhalt: dict[str, Any] | None = None,
	kopfzeilen: dict[str, str] | None = None,
) -> Any:
	"""Sendet eine Anfrage an Higgsfield und gibt die JSON-Antwort zurück.

	Bei Überlast (429, 503) wartet sie und versucht es erneut. Das ist sicher,
	weil Aufträge einen Idempotency-Key tragen.
	"""
	daten = json.dumps(inhalt).encode("utf-8") if inhalt is not None else None
	kopf = {"User-Agent": AGENT, "Accept": "application/json"}
	if schluessel:
		kopf["Authorization"] = f"Key {schluessel}"
	if daten is not None:
		kopf["Content-Type"] = "application/json"
	kopf.update(kopfzeilen or {})
	for versuch in range(1, VERSUCHE_BEI_UEBERLAST + 1):
		req = urllib.request.Request(adresse, data=daten, headers=kopf, method=methode)
		try:
			with urllib.request.urlopen(req, timeout=60) as antwort:
				text = antwort.read().decode("utf-8")
				return json.loads(text) if text else {}
		except urllib.error.HTTPError as fehler:
			text = fehler.read().decode("utf-8", errors="replace")
			if fehler.code in (429, 503) and versuch < VERSUCHE_BEI_UEBERLAST:
				pause = float(fehler.headers.get("Retry-After") or 5 * versuch)
				print(f"  Higgsfield ist ausgelastet ({fehler.code}), neuer Versuch in {pause:.0f} s.")
				time.sleep(pause)
				continue
			raise Fehler(f"{methode} {adresse} antwortet {fehler.code}: {text}") from None
		except urllib.error.URLError as fehler:
			raise Fehler(f"{methode} {adresse} nicht erreichbar: {fehler.reason}") from None
	raise Fehler(f"{methode} {adresse}: Higgsfield bleibt ausgelastet.")


def lade_datei(adresse: str, ziel: Path) -> None:
	# Ohne Schlüssel: Die Ergebnisse liegen auf einem fremden Speicher.
	req = urllib.request.Request(adresse, headers={"User-Agent": AGENT})
	try:
		with urllib.request.urlopen(req, timeout=120) as antwort:
			ziel.write_bytes(antwort.read())
	except urllib.error.URLError as fehler:
		raise Fehler(f"Download von {adresse} gescheitert: {fehler}") from None


def endung(bild: dict[str, Any]) -> str:
	art = str(bild.get("content_type") or "")
	if "/" in art:
		return "." + art.split("/")[1].replace("jpeg", "jpg")
	pfad = urllib.parse.urlparse(str(bild["url"])).path
	gefunden = Path(pfad).suffix.lower()
	if not gefunden:
		raise Fehler(f"Dateiart von {bild['url']} unbekannt.")
	return gefunden


def warte_auf_ergebnis(status_adresse: str, schluessel: str) -> dict[str, Any]:
	pause = ABFRAGE_START_S
	ende = time.monotonic() + WARTEZEIT_HOECHSTENS_S
	while True:
		stand: dict[str, Any] = anfrage("GET", status_adresse, schluessel)
		status = stand.get("status")
		if status in ("completed", "failed", "nsfw", "canceled"):
			return stand
		if time.monotonic() > ende:
			raise Fehler(f"Kein Ergebnis nach {WARTEZEIT_HOECHSTENS_S // 60} Minuten: {status_adresse}")
		time.sleep(pause + random.uniform(0, 0.5))
		pause = min(pause * 1.5, ABFRAGE_HOECHSTENS_S)


def tabellenzelle(text: str) -> str:
	return text.replace("\\", "\\\\").replace("|", "\\|").replace("\n", " ").strip()


def trage_in_quellen_ein(zeilen: list[str]) -> None:
	inhalt = QUELLEN.read_text(encoding="utf-8").splitlines()
	try:
		start = inhalt.index(QUELLEN_ABSCHNITT)
	except ValueError:
		raise Fehler(f"Abschnitt „{QUELLEN_ABSCHNITT}“ fehlt in {QUELLEN}. Die Bilder liegen trotzdem vor.") from None
	letzte_tabellenzeile = -1
	for nummer in range(start + 1, len(inhalt)):
		if inhalt[nummer].startswith("## "):
			break
		if inhalt[nummer].startswith("|"):
			letzte_tabellenzeile = nummer
	if letzte_tabellenzeile < 0:
		raise Fehler(f"Unter „{QUELLEN_ABSCHNITT}“ in {QUELLEN} steht keine Tabelle. Die Bilder liegen trotzdem vor.")
	inhalt[letzte_tabellenzeile + 1:letzte_tabellenzeile + 1] = zeilen
	QUELLEN.write_text("\n".join(inhalt) + "\n", encoding="utf-8")


def gueltiger_name(wert: str) -> str:
	if not re.fullmatch(r"[a-z0-9_\-]+(/[a-z0-9_\-]+)*", wert):
		raise argparse.ArgumentTypeError("nur Kleinbuchstaben, Ziffern, _ und -, Ordner mit /")
	return wert


def lies_argumente(argv: list[str]) -> argparse.Namespace:
	parser = argparse.ArgumentParser(description="Erzeugt Bilder über die Higgsfield-API.")
	parser.add_argument("auftrag", help="Auftragstext (Prompt), am besten auf Englisch")
	parser.add_argument("--ordner", type=gueltiger_name, required=True,
		help="Unterordner in assets/vorlagen, etwa gegner, gegenstaende, umgebungen, einheiten")
	parser.add_argument("--name", type=gueltiger_name, required=True, help="Dateiname ohne Endung")
	parser.add_argument("--modell", default=STANDARD_MODELL,
		help=f"Kurzname ({', '.join(MODELLE)}) oder Endpunkt, Standard {STANDARD_MODELL}")
	parser.add_argument("--format", default="1:1", help="Seitenverhältnis, etwa 1:1, 16:9, 3:4")
	parser.add_argument("--aufloesung", help="überschreibt die Auflösung des Modells, etwa 1k, 2k, 1080p")
	parser.add_argument("--seed", type=int, help="Seed des ersten Bildes, sonst zufällig gewählt")
	parser.add_argument("--anzahl", type=int, default=1, help="Zahl der Bilder mit aufeinanderfolgenden Seeds")
	parser.add_argument("--negativ", help="Negativ-Auftrag (negative_prompt), etwa \"text, watermark\"")
	parser.add_argument("--extra", default="{}",
		help='weitere Felder als JSON, etwa \'{"enhance_prompt": true}\'. Windows PowerShell 5.1 verlangt \\" statt "')
	parser.add_argument("--nur-schaetzen", action="store_true", help="nur die Kosten schätzen, nichts erzeugen")
	argumente = parser.parse_args(argv)
	if not 1 <= argumente.anzahl <= 8:
		parser.error("--anzahl liegt zwischen 1 und 8")
	try:
		argumente.extra = json.loads(argumente.extra)
	except json.JSONDecodeError as fehler:
		parser.error(f"--extra ist kein gültiges JSON: {fehler}")
	if not isinstance(argumente.extra, dict):
		parser.error("--extra muss ein JSON-Objekt sein")
	return argumente


def main(argv: list[str]) -> int:
	argumente = lies_argumente(argv)
	einstellungen = lies_einstellungen()
	schluessel = f"{einstellungen['HF_API_KEY_ID']}:{einstellungen['HF_API_KEY_SECRET']}"
	try:
		obergrenze = float(einstellungen["MAX_USD_PER_RUN"])
	except ValueError:
		raise Fehler("MAX_USD_PER_RUN ist keine Zahl.", 2) from None

	if argumente.modell in MODELLE:
		endpunkt, grundwerte = MODELLE[argumente.modell]
	elif "/" in argumente.modell:
		endpunkt, grundwerte = argumente.modell.strip("/"), {}
	else:
		raise Fehler(f"Unbekanntes Modell {argumente.modell}. Kurznamen: {', '.join(MODELLE)}.", 2)

	erster_seed = argumente.seed if argumente.seed is not None else random.randint(1, 900_000)
	seeds = [erster_seed + i for i in range(argumente.anzahl)]
	ordner = VORLAGEN / argumente.ordner
	for seed in seeds:
		vorhanden = [] if not ordner.exists() else (
			list(ordner.glob(f"{argumente.name}_s{seed}.*")) + list(ordner.glob(f"{argumente.name}_s{seed}_*")))
		if vorhanden:
			raise Fehler(f"{vorhanden[0]} existiert schon. Anderen Namen oder Seed wählen.", 2)

	def auftrag_fuer(seed: int) -> dict[str, Any]:
		inhalt: dict[str, Any] = {"prompt": argumente.auftrag, "aspect_ratio": argumente.format, "seed": seed}
		inhalt.update(grundwerte)
		if argumente.aufloesung:
			inhalt["resolution"] = argumente.aufloesung
		if argumente.negativ:
			inhalt["negative_prompt"] = argumente.negativ
		inhalt.update(argumente.extra)
		return inhalt

	schaetzung = anfrage("POST", f"{API}/estimate/{endpunkt}", schluessel, auftrag_fuer(seeds[0]))
	if "usd" not in schaetzung:
		raise Fehler(f"Unerwartete Antwort der Schätzung: {schaetzung}")
	je_bild = float(schaetzung["usd"])
	summe = je_bild * len(seeds)
	print(f"Geschätzt: {len(seeds)} × {je_bild:.3f} $ = {summe:.3f} $ (Obergrenze {obergrenze:.2f} $)")
	if argumente.nur_schaetzen:
		return 0
	if summe > obergrenze:
		raise Fehler(f"Die Schätzung liegt über MAX_USD_PER_RUN ({obergrenze:.2f} $). Nichts erzeugt.")

	auftraege: list[tuple[int, dict[str, Any], dict[str, Any]]] = []
	for seed in seeds:
		inhalt = auftrag_fuer(seed)
		antwort = anfrage("POST", f"{API}/{endpunkt}", schluessel, inhalt,
			{"Idempotency-Key": str(uuid.uuid4())})
		print(f"  Auftrag {antwort['request_id']} (Seed {seed}) angenommen.")
		auftraege.append((seed, inhalt, antwort))

	ordner.mkdir(parents=True, exist_ok=True)
	# Godot soll die Vorlagen nicht importieren, das bremst jeden --import.
	(VORLAGEN / ".gdignore").touch()
	heute = datetime.date.today().isoformat()
	modell_text = endpunkt if argumente.modell == endpunkt else f"{argumente.modell} ({endpunkt})"
	quellen_zeilen: list[str] = []
	gescheitert = 0
	for seed, inhalt, antwort in auftraege:
		stand = warte_auf_ergebnis(str(antwort["status_url"]), schluessel)
		if stand["status"] != "completed":
			gescheitert += 1
			print(f"  Auftrag {antwort['request_id']} (Seed {seed}): {stand['status']} {stand.get('error') or ''}")
			continue
		bilder: list[dict[str, Any]] = stand.get("images") or []
		if not bilder:
			gescheitert += 1
			print(f"  Auftrag {antwort['request_id']} (Seed {seed}): fertig, aber ohne Bild: {stand}")
			continue
		for nummer, bild in enumerate(bilder):
			zusatz = f"_{nummer + 1}" if len(bilder) > 1 else ""
			ziel = ordner / f"{argumente.name}_s{seed}{zusatz}{endung(bild)}"
			lade_datei(str(bild["url"]), ziel)
			herkunft = {
				"datei": ziel.relative_to(WURZEL).as_posix(),
				"werkzeug": "Higgsfield API",
				"endpunkt": endpunkt,
				"auftrag": inhalt,
				"request_id": antwort["request_id"],
				"erzeugt_am": heute,
				"geschaetzte_kosten_usd": je_bild,
				"tarif": "API-Guthaben, Bezahlung nach Verbrauch",
				"bedingungen": BEDINGUNGEN,
				"ki_erzeugt": True,
			}
			ziel.with_suffix(".json").write_text(json.dumps(herkunft, ensure_ascii=False, indent=2) + "\n",
				encoding="utf-8")
			weitere = {k: v for k, v in inhalt.items() if k != "prompt"}
			quellen_zeilen.append(
				f"| `{herkunft['datei']}` | {tabellenzelle(modell_text)} | {heute} | "
				f"{tabellenzelle(json.dumps(weitere, ensure_ascii=False))} | {tabellenzelle(argumente.auftrag)} |"
			)
			print(f"  Gespeichert: {herkunft['datei']}")

	if quellen_zeilen:
		trage_in_quellen_ein(quellen_zeilen)
		print(f"{len(quellen_zeilen)} Zeile(n) in assets/QUELLEN.md eingetragen.")
	if gescheitert:
		print(f"{gescheitert} von {len(auftraege)} Aufträgen gescheitert. Gescheiterte kosten nichts.")
		return 1
	return 0


if __name__ == "__main__":
	# Sonst zeigt Git Bash unter Windows die Umlaute falsch an.
	for strom in (sys.stdout, sys.stderr):
		if hasattr(strom, "reconfigure"):
			strom.reconfigure(encoding="utf-8")
	try:
		sys.exit(main(sys.argv[1:]))
	except Fehler as fehler:
		print(f"FEHLER: {fehler}", file=sys.stderr)
		sys.exit(fehler.code)
