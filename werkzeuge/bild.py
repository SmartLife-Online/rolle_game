"""Erzeugt Bilder und kurze Videos über die Higgsfield-API und hält ihre Herkunft fest.

Aufruf im Wurzelordner des Repos:

    python werkzeuge/bild.py "Auftragstext" --ordner gegner --name hoellenhund

Ablauf:
1. Schlüssel und Obergrenze aus der Umgebung oder aus .env lesen
   (HF_API_KEY_ID, HF_API_KEY_SECRET, MAX_USD_PER_RUN).
2. Kosten bei Higgsfield schätzen lassen. Liegt die Summe über MAX_USD_PER_RUN,
   bricht das Skript ab, bevor etwas bezahlt wird.
3. Lokale Referenzen hochladen, Aufträge senden, den Status abfragen und
   Bilder in assets/vorlagen/, Videos in assets/trailer/ sichern.
4. Je Ergebnis eine .json und eine Zeile in assets/QUELLEN.md schreiben.
   Nur lokale Referenznamen dokumentieren, keine Upload-Adressen.

Ohne --seed wählt das Skript einen Seed und schreibt ihn mit. Bei --anzahl N
bekommen die Bilder die Seeds seed, seed+1, … So lässt sich jedes Bild mit
demselben Auftrag wiederholen. Die Videovergleiche nutzen dasselbe Startbild ohne Seed.

Exit-Code 0: alles erzeugt. 1: Fehler bei Higgsfield, Obergrenze überschritten
oder ein Auftrag gescheitert. 2: falsche Argumente oder fehlender Schlüssel.
Braucht nur die Standardbibliothek von Python 3.10 oder neuer.
"""

from __future__ import annotations

import argparse
import datetime
import json
import math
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
TRAILER = WURZEL / "assets" / "trailer"
QUELLEN = WURZEL / "assets" / "QUELLEN.md"
QUELLEN_ABSCHNITT = "## Bilder aus Higgsfield"
AGENT = "hellbound-bild/1"

# Kurzname: Endpunkt und Grundeinstellungen. Ein Endpunkt mit „/“ geht auch
# direkt, etwa --modell recraft/v4.1/text-to-image. Felder je Modell stehen in
# der Doku unter https://docs.higgsfield.ai/docs/models/image-generation.md
MODELLE: dict[str, tuple[str, dict[str, Any]]] = {
	"qwen": ("alibaba/qwen-image-3/text-to-image", {"resolution": "2k"}),
	"qwen-edit": ("alibaba/qwen-image-3/edit", {"resolution": "2k"}),
	"soul2": ("higgsfield-ai/soul/v2/standard", {"resolution": "1080p"}),
	"seedance": ("bytedance/seedance-2.5/reference-to-video",
		{"draft": True, "resolution": "480p", "output_format": "mp4", "generate_audio": False}),
	"seedance-i2v": ("bytedance/seedance-2.5/image-to-video",
		{"draft": True, "resolution": "480p", "generate_audio": False}),
	"happy-wan": ("alibaba/happy-wan/image-to-video", {"resolution": "480p", "generate_audio": False}),
	"kling-4.5": ("kling-video/v4.5-preview/image-to-video", {"draft": True, "resolution": "480p"}),
}
STARTBILD_MODELLE = ("seedance-i2v", "happy-wan", "kling-4.5")
FINALISIEREN = "bytedance/seedance-2.5/finalize-draft"
STANDARD_MODELL = "qwen"
MEDIENTYPEN = {".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg",
	".webp": "image/webp", ".mp4": "video/mp4"}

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
	if schluessel and not adresse.startswith(API + "/"):
		raise Fehler("Die Statusadresse gehört nicht zur Higgsfield-API.")
	if daten is not None:
		kopf["Content-Type"] = "application/json"
	kopf.update(kopfzeilen or {})
	for versuch in range(1, VERSUCHE_BEI_UEBERLAST + 1):
		req = urllib.request.Request(adresse, data=daten, headers=kopf, method=methode)
		if schluessel:
			req.add_unredirected_header("Authorization", f"Key {schluessel}")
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


def referenz(pfad: Path, video: bool = False) -> Path:
	"""Nur lokale Medien unter assets/ an den Dienst übergeben."""
	datei = pfad.resolve()
	typ = MEDIENTYPEN.get(datei.suffix.lower(), "")
	if not datei.is_relative_to(WURZEL / "assets") or not datei.is_file() or not datei.stat().st_size:
		raise Fehler(f"Eine vorhandene, nicht leere Datei unter assets/ angeben: {pfad}", 2)
	if not typ.startswith("video/" if video else "image/"):
		raise Fehler(f"Falsches Dateiformat für die Referenz: {pfad}", 2)
	return datei


def hochladen(pfad: Path, schluessel: str) -> str:
	"""Higgsfield signiert den PUT. Der Speicher erhält keinen API-Schlüssel."""
	art = MEDIENTYPEN[pfad.suffix.lower()]
	ziel = anfrage("POST", f"{API}/files/generate-upload-url", schluessel, {"content_type": art})
	if not all(str(ziel.get(k, "")).startswith("https://") for k in ("upload_url", "public_url")):
		raise Fehler(f"Ungültige Upload-Antwort für {pfad.name}.")
	kopf = {"Content-Type": art, "Content-Length": str(pfad.stat().st_size)}
	kopf.update(ziel.get("upload_headers") or {})
	try:
		with pfad.open("rb") as daten:
			req = urllib.request.Request(ziel["upload_url"], data=daten, headers=kopf, method="PUT")
			with urllib.request.urlopen(req, timeout=180) as antwort:
				if not 200 <= antwort.status < 300:
					raise Fehler(f"Upload von {pfad.name} antwortet {antwort.status}.")
	except urllib.error.HTTPError as fehler:
		raise Fehler(f"Upload von {pfad.name} antwortet {fehler.code}.") from None
	except OSError as fehler:
		raise Fehler(f"Upload von {pfad.name} gescheitert: {fehler}") from None
	return ziel["public_url"]


def lade_datei(adresse: str, ziel: Path) -> None:
	# Ohne API-Schlüssel laden und temporäre Adressen auch aus Fehlermeldungen heraushalten.
	req = urllib.request.Request(adresse, headers={"User-Agent": AGENT})
	try:
		with urllib.request.urlopen(req, timeout=120) as antwort:
			ziel.write_bytes(antwort.read())
	except OSError as fehler:
		raise Fehler(f"Download von {ziel.name} gescheitert: {fehler}") from None


def endung(medium: dict[str, Any]) -> str:
	art = str(medium.get("content_type") or "").split(";")[0].lower()
	if art in MEDIENTYPEN.values():
		return next(k for k, v in MEDIENTYPEN.items() if v == art)
	pfad = urllib.parse.urlparse(str(medium["url"])).path
	gefunden = Path(pfad).suffix.lower()
	if gefunden not in MEDIENTYPEN:
		raise Fehler(f"Dateiart des Ergebnisses unbekannt: {art!r}.")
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
	parser = argparse.ArgumentParser(description="Erzeugt Bilder und Videoentwürfe über die Higgsfield-API.")
	parser.add_argument("auftrag", nargs="?", help="Auftragstext, entfällt bei --finalisieren")
	parser.add_argument("--ordner", type=gueltiger_name, required=True,
		help="Unterordner in assets/vorlagen (Bilder) oder assets/trailer (Videos)")
	parser.add_argument("--name", type=gueltiger_name, required=True, help="Dateiname ohne Endung")
	parser.add_argument("--modell",
		help=f"Kurzname ({', '.join(MODELLE)}) oder Endpunkt, Standard {STANDARD_MODELL}")
	parser.add_argument("--format", help="Seitenverhältnis, Standard 1:1 für Bilder und 16:9 für Videos")
	parser.add_argument("--aufloesung", help="überschreibt die Auflösung des Modells, etwa 1k, 2k, 1080p")
	parser.add_argument("--seed", type=int, help="Seed des ersten Bildes, sonst zufällig gewählt")
	parser.add_argument("--anzahl", type=int, default=1, help="Zahl der Bilder oder Videoentwürfe, 1 bis 8")
	parser.add_argument("--variante", action="append", default=[], metavar="TEXT",
		help="weiterer Videoauftrag mit demselben Startbild, statt --anzahl")
	parser.add_argument("--referenz", type=Path, action="append", default=[], metavar="BILD",
		help="lokales Bild unter assets/, wiederholbar in der Reihenfolge des Auftrags")
	parser.add_argument("--clip", type=Path, help="lokales MP4 als Bewegungsvorlage für Seedance")
	parser.add_argument("--dauer", type=int, help="Länge des Videoentwurfs in Sekunden, 4 bis 30, Standard 5")
	parser.add_argument("--finalisieren", type=Path, metavar="JSON",
		help="gespeicherten Seedance-Entwurf aus der lokalen JSON in 1080p oder 4k ausarbeiten")
	parser.add_argument("--restbudget", type=float, metavar="USD", help="zusätzliche Kostengrenze für diesen Lauf")
	parser.add_argument("--negativ", help="Negativ-Auftrag (negative_prompt), etwa \"text, watermark\"")
	parser.add_argument("--extra", default="{}",
		help='weitere Felder als JSON, etwa \'{"enhance_prompt": true}\'. Windows PowerShell 5.1 verlangt \\" statt "')
	parser.add_argument("--nur-schaetzen", action="store_true", help="nur die Kosten schätzen, nichts erzeugen")
	argumente = parser.parse_args(argv)
	if "/" in argumente.name:
		parser.error("Unterordner in --ordner angeben, --name ist der reine Dateiname")
	if not 1 <= argumente.anzahl <= 8:
		parser.error("--anzahl liegt zwischen 1 und 8")
	try:
		argumente.extra = json.loads(argumente.extra)
	except json.JSONDecodeError as fehler:
		parser.error(f"--extra ist kein gültiges JSON: {fehler}")
	if not isinstance(argumente.extra, dict):
		parser.error("--extra muss ein JSON-Objekt sein")
	if re.search(r"https?://", json.dumps(vars(argumente), default=str), re.I):
		parser.error("Keine URLs in öffentlichen Auftragsdaten. Lokale Dateien mit --referenz angeben.")
	if argumente.modell:
		argumente.modell = argumente.modell.strip("/")
	if argumente.finalisieren:
		if (argumente.auftrag or argumente.modell or argumente.referenz or argumente.clip or argumente.dauer
				or argumente.format or argumente.anzahl != 1 or argumente.aufloesung not in (None, "1080p", "4k")):
			parser.error("--finalisieren übernimmt den Entwurf unverändert. Nur 1080p oder 4k wählen.")
		argumente.modell = FINALISIEREN
	elif not argumente.auftrag or not argumente.auftrag.strip():
		parser.error("Auftragstext fehlt")
	elif argumente.modell == FINALISIEREN:
		parser.error("Für die Ausarbeitung --finalisieren mit der JSON des Entwurfs angeben.")
	argumente.modell = argumente.modell or STANDARD_MODELL
	for name in ("seedance", *STARTBILD_MODELLE):
		if argumente.modell == MODELLE[name][0]:
			argumente.modell = name
	if argumente.variante:
		if argumente.anzahl != 1 or argumente.modell not in STARTBILD_MODELLE:
			parser.error("--variante ist nur für Vergleiche mit Startbild ohne --anzahl vorgesehen")
		if len(argumente.variante) > 7 or not all(text.strip() for text in argumente.variante):
			parser.error("Höchstens sieben weitere Aufträge mit Text angeben")
		argumente.anzahl += len(argumente.variante)
	if argumente.modell in STARTBILD_MODELLE:
		if len(argumente.referenz) != 1 or argumente.clip:
			parser.error("Für den Videovergleich genau ein Startbild mit --referenz angeben.")
		if argumente.format or argumente.aufloesung not in (None, "480p"):
			parser.error("Der Vergleich nutzt das Format des Startbildes und 480p.")
		if argumente.dauer is not None and not 4 <= argumente.dauer <= 30:
			parser.error("Die gemeinsame Dauer muss zwischen 4 und 30 Sekunden liegen.")
	elif argumente.modell == "seedance":
		if not argumente.referenz and not argumente.clip:
			parser.error("Seedance braucht --referenz oder --clip")
		if len(argumente.referenz) > 30:
			parser.error("Seedance 2.5 nimmt höchstens 30 Referenzbilder an")
		if argumente.dauer is not None and not 4 <= argumente.dauer <= 30:
			parser.error("--dauer muss zwischen 4 und 30 Sekunden liegen")
		if argumente.aufloesung not in (None, "480p"):
			parser.error("Entwürfe sind 480p. Höhere Auflösungen nur mit --finalisieren.")
	elif argumente.clip or argumente.dauer is not None:
		parser.error("--clip erfordert seedance, --dauer ein Videomodell")
	if argumente.modell in ("seedance", FINALISIEREN, *STARTBILD_MODELLE):
		if argumente.seed is not None or argumente.negativ or argumente.extra:
			parser.error("Videos unterstützen hier weder --seed noch --negativ oder --extra")
	if argumente.restbudget is not None and (not math.isfinite(argumente.restbudget) or argumente.restbudget < 0):
		parser.error("--restbudget muss eine endliche, nicht negative Zahl sein")
	return argumente


def lies_entwurf(pfad: Path) -> tuple[str, int, bool]:
	pfad = pfad.resolve()
	if not pfad.is_relative_to(TRAILER) or pfad.suffix != ".json":
		raise Fehler("Die JSON eines Entwurfs unter assets/trailer/ wählen.", 2)
	try:
		daten = json.loads(pfad.read_text(encoding="utf-8"))
		if (daten["endpunkt"] not in (MODELLE["seedance"][0], MODELLE["seedance-i2v"][0])
				or daten["auftrag"]["draft"] is not True):
			raise Fehler("Die JSON gehört nicht zu einem Seedance-Entwurf.", 2)
		dauer = daten["auftrag"]["duration"]
		if type(dauer) is not int or not 4 <= dauer <= 30:
			raise Fehler("Die Dauer des Entwurfs ist ungültig.", 2)
		return str(uuid.UUID(str(daten["request_id"]))), dauer, bool(daten["auftrag"].get("clip"))
	except (OSError, KeyError, TypeError, ValueError) as fehler:
		raise Fehler(f"Ungültige Entwurfsdatei {pfad.name}: {fehler}", 2) from None


def preis_in_usd(schaetzung: dict[str, Any], dauer: int, mit_clip: bool, aufloesung: str,
		startbild: bool = False) -> float:
	"""Einige Videomodelle liefern nur eine Preisliste pro Ausgabesekunde."""
	if "usd" in schaetzung:
		try:
			preis = float(schaetzung["usd"])
		except (TypeError, ValueError):
			raise Fehler("Die Kostenschätzung enthält keinen USD-Betrag.") from None
		if math.isfinite(preis) and preis >= 0:
			return preis
		raise Fehler("Ungültige Kostenschätzung.")
	tarif = schaetzung.get("pricing_description", "")
	if startbild and isinstance(tarif, str) and not mit_clip and aufloesung == "480p":
		# Nur die drei bekannten Tarife ohne Eingabevideo. Kling nennt den Preis später erneut.
		treffer = re.match(
			r"^(?:USD per second by resolution: 480p |Standard self-serve rates in USD per video second: 480p: "
			r"|Rates in USD per video second: 480p draft: )\$([0-9]+\.[0-9]+);", tarif)
		if treffer and float(treffer[1]) > 0:
			return float(treffer[1]) * dauer
	if (dauer and schaetzung.get("type") == "description" and isinstance(tarif, str)
			and "USD per second of generated video." in tarif):
		art = "With" if mit_clip else "Without"
		treffer = re.findall(
			rf"^- {art} video input: .*\b{re.escape(aufloesung)}: \$([0-9]+\.[0-9]+)(?=[;,. ]|$)",
			tarif, re.MULTILINE | re.IGNORECASE)
		if len(treffer) == 1 and float(treffer[0]) > 0:
			print(f"Seedance-Tarif {'mit' if mit_clip else 'ohne'} Videovorlage: "
				f"{dauer} s × {treffer[0]} $/s ({aufloesung})")
			return float(treffer[0]) * dauer
	raise Fehler(f"Kein eindeutiger USD-Preis in der API-Antwort. Nichts beauftragt. Tarif: {tarif}")


def medien_felder(urls: dict[str, list[str]], startbild: bool) -> dict[str, Any]:
	"""Für Schätzung und Auftrag genau dieselbe Form verwenden."""
	if startbild:
		return {"image_url": urls["image_urls"][0]}
	return urls


def main(argv: list[str]) -> int:
	argumente = lies_argumente(argv)
	einstellungen = lies_einstellungen()
	schluessel = f"{einstellungen['HF_API_KEY_ID']}:{einstellungen['HF_API_KEY_SECRET']}"
	try:
		obergrenze = float(einstellungen["MAX_USD_PER_RUN"])
	except ValueError:
		raise Fehler("MAX_USD_PER_RUN ist keine Zahl.", 2) from None
	if not math.isfinite(obergrenze) or obergrenze < 0:
		raise Fehler("MAX_USD_PER_RUN muss endlich und nicht negativ sein.", 2)
	if argumente.restbudget is not None:
		obergrenze = min(obergrenze, argumente.restbudget)

	if argumente.modell in MODELLE:
		endpunkt, grundwerte = MODELLE[argumente.modell]
	elif "/" in argumente.modell:
		endpunkt, grundwerte = argumente.modell.strip("/"), {}
	else:
		raise Fehler(f"Unbekanntes Modell {argumente.modell}. Kurznamen: {', '.join(MODELLE)}.", 2)

	startbild = argumente.modell in STARTBILD_MODELLE
	video = startbild or argumente.modell in ("seedance", FINALISIEREN)
	basis = TRAILER if video else VORLAGEN
	ordner = basis / argumente.ordner
	medien: dict[str, list[Path]] = {}
	if argumente.referenz:
		medien["image_urls"] = [referenz(pfad) for pfad in argumente.referenz]
	if argumente.clip:
		medien["video_urls"] = [referenz(argumente.clip, video=True)]
	if endpunkt == MODELLE["qwen-edit"][0]:
		if not 1 <= len(argumente.referenz) <= 3:
			raise Fehler("qwen-edit braucht ein bis drei Bilder mit --referenz.", 2)
	elif medien and not video:
		raise Fehler("Für Bildvorlagen --modell qwen-edit oder seedance verwenden.", 2)

	# Der Entwurf bestimmt bei der Ausarbeitung alle Werte außer der Auflösung.
	dauer = (argumente.dauer or 5) if video else 0
	mit_clip = bool(argumente.clip)
	if argumente.finalisieren:
		draft_id, dauer, mit_clip = lies_entwurf(argumente.finalisieren)
		grunddaten = {"draft_id": draft_id, "resolution": argumente.aufloesung or "1080p"}
	else:
		grunddaten = {"prompt": argumente.auftrag, **grundwerte}
		if not startbild:
			grunddaten["aspect_ratio"] = argumente.format or ("16:9" if video else "1:1")
		if video:
			grunddaten["duration"] = dauer
		if argumente.aufloesung:
			grunddaten["resolution"] = argumente.aufloesung
		if argumente.negativ:
			grunddaten["negative_prompt"] = argumente.negativ
		grunddaten.update(argumente.extra)

	varianten: dict[str, dict[str, Any]] = {}
	if video:
		for i in range(argumente.anzahl):
			suffix = f"_{i + 1}" if argumente.anzahl > 1 else ""
			varianten[argumente.name + suffix] = grunddaten.copy()
			if i and argumente.variante:
				varianten[argumente.name + suffix]["prompt"] = argumente.variante[i - 1]
	else:
		start = argumente.seed if argumente.seed is not None else random.randint(1, 900_000)
		for seed in range(start, start + argumente.anzahl):
			varianten[f"{argumente.name}_s{seed}"] = {**grunddaten, "seed": seed}
	if not argumente.nur_schaetzen:
		for name in varianten:
			vorhanden = list(ordner.glob(f"{name}.*")) + list(ordner.glob(f"{name}_[0-9]*.*"))
			if vorhanden:
				raise Fehler(f"{vorhanden[0]} existiert schon. Anderen Namen oder Seed wählen.", 2)

	# Diese Endpunkte rechnen nach Ausgabeformat und Vorhandensein einer Videovorlage ab.
	# Keine Datei hochladen, bevor die Kostengrenze geprüft ist.
	preisanfrage = next(iter(varianten.values())).copy()
	platzhalter = {feld: [f"https://example.com/{i}{p.suffix}" for i, p in enumerate(dateien)]
		for feld, dateien in medien.items()}
	preisanfrage.update(medien_felder(platzhalter, startbild))
	schaetzung = anfrage("POST", f"{API}/estimate/{endpunkt}", schluessel, preisanfrage)
	preis = preis_in_usd(schaetzung, dauer, mit_clip, grunddaten.get("resolution", ""), startbild)
	summe = preis * len(varianten)
	print(f"Geschätzt: {len(varianten)} × {preis:.4f} $ = {summe:.4f} $ (Obergrenze {obergrenze:.4f} $)")
	if argumente.nur_schaetzen:
		return 0
	if summe > obergrenze:
		raise Fehler(f"Die Schätzung liegt über der Kostengrenze ({obergrenze:.4f} $). Nichts erzeugt.")

	ordner.mkdir(parents=True, exist_ok=True)
	(basis / ".gdignore").touch()
	urls = {feld: [hochladen(p, schluessel) for p in pfade] for feld, pfade in medien.items()}
	auftraege: dict[str, dict[str, Any]] = {}
	for name, inhalt in varianten.items():
		antwort = anfrage("POST", f"{API}/{endpunkt}", schluessel, {**inhalt, **medien_felder(urls, startbild)},
			{"Idempotency-Key": str(uuid.uuid4())})
		print(f"  Auftrag {antwort['request_id']} ({name}) angenommen.", flush=True)
		auftraege[name] = antwort

	heute = datetime.date.today().isoformat()
	modell_text = endpunkt if argumente.modell == endpunkt else f"{argumente.modell} ({endpunkt})"
	gescheitert = 0
	for name, antwort in auftraege.items():
		stand = warte_auf_ergebnis(str(antwort["status_url"]), schluessel)
		if stand["status"] != "completed":
			gescheitert += 1
			print(f"  Auftrag {antwort['request_id']}: {stand['status']} {stand.get('error') or ''}")
			continue
		ergebnisse = [stand.get("video")] if video else stand.get("images")
		if not ergebnisse or not all(isinstance(m, dict) and m.get("url") for m in ergebnisse):
			gescheitert += 1
			print(f"  Auftrag {antwort['request_id']}: fertig, aber ohne gültige Ergebnisdatei.")
			continue

		# Lokale Herkunft und öffentliche Tabelle enthalten keine Speicher-URLs oder Auftrags-IDs Dritter.
		inhalt = varianten[name]
		if argumente.referenz:
			inhalt["referenzen"] = [p.relative_to(WURZEL).as_posix() for p in medien["image_urls"]]
		if argumente.clip:
			inhalt["clip"] = medien["video_urls"][0].relative_to(WURZEL).as_posix()
		if argumente.finalisieren:
			inhalt["entwurf"] = argumente.finalisieren.resolve().relative_to(WURZEL).as_posix()
		for nummer, medium in enumerate(ergebnisse):
			zusatz = f"_{nummer + 1}" if len(ergebnisse) > 1 else ""
			ziel = ordner / f"{name}{zusatz}{endung(medium)}"
			lade_datei(str(medium["url"]), ziel)
			herkunft = {
				"datei": ziel.relative_to(WURZEL).as_posix(),
				"werkzeug": "Higgsfield API",
				"endpunkt": endpunkt,
				"auftrag": inhalt,
				"request_id": antwort["request_id"],
				"erzeugt_am": heute,
				"geschaetzte_kosten_usd": preis,
				"tarif": "API-Guthaben, Bezahlung nach Verbrauch",
				"bedingungen": BEDINGUNGEN,
				"ki_erzeugt": True,
			}
			ziel.with_suffix(".json").write_text(json.dumps(herkunft, ensure_ascii=False, indent=2) + "\n",
				encoding="utf-8")
			weitere = {k: v for k, v in inhalt.items() if k not in ("prompt", "draft_id")}
			trage_in_quellen_ein([
				f"| `{herkunft['datei']}` | {tabellenzelle(modell_text)} | {heute} | "
				f"{tabellenzelle(json.dumps(weitere, ensure_ascii=False))} | "
				f"{tabellenzelle(inhalt.get('prompt', 'Wie im Entwurf'))} |"
			])
			print(f"  Gespeichert und in QUELLEN.md eingetragen: {herkunft['datei']}")

	if gescheitert:
		print(f"{gescheitert} von {len(auftraege)} Aufträgen gescheitert.")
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
