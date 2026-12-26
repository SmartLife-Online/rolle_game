"""Vertont und schneidet das Storyvideo aus der Tabelle in docs/storyvideo.md.

    python werkzeuge/storyvideo.py stimme [--neu 4 13]              spricht geänderte Sätze ein (ElevenLabs, kostet Punkte)
    python werkzeuge/storyvideo.py schnitt ORDNER AUSGABE.mp4 [--nur-ton]   mischt und schneidet, kostenlos

Aufnahmen heißen nach ihrem Text, deshalb werden nur geänderte Sätze neu gesprochen.
Der Schlüssel elevenlabs_api_key steht in der .env. Braucht ffmpeg, ffprobe und numpy.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from pathlib import Path

import numpy as np

WURZEL = Path(__file__).resolve().parent.parent
BILDER = WURZEL / "assets" / "vorlagen" / "story"
STIMME = WURZEL / "assets" / "trailer" / "story" / "stimme"
KLANG = WURZEL / "assets" / "trailer" / "story" / "klang"
MUSIK = WURZEL / "assets" / "geraeusche" / "tiefen"
SCHRIFT = "C\\:/Windows/Fonts/bahnschrift.ttf"
NENNUNG = "Musik von Scott Buckley, scottbuckley.com.au, CC BY 4.0, bearbeitet"  # verlangt die Lizenz

BRIAN, MODELL, TEMPO = "nPczCjzI2devNBz1zQrb", "eleven_multilingual_v2", 0.92
ZEICHEN_JE_LAUF = 10_000  # Bremse gegen Fehler

RATE = 48000
VORLAUF, PAUSE, TITEL = 0.8, 1.2, 6.0
STIMME_DB = -20.0  # lauteste halbe Sekunde jedes Satzes
UNTER_STIMME, IN_PAUSE = -14.0, -8.0  # Musik gegenüber der Stimme
MUSIK_BLENDE = 3.0
ATEM_DB = -26.0
# Lauteste halbe Sekunde des Geräuschs gegenüber der Stimme in dB
PEGEL = {"schlacht": -9, "ketten": -5, "licht": -5, "fest": -19, "heer": -12, "einklang": -9, "leerer_wind": -12, "portal_aus": -3.5,
	"falle": -12, "herz": -9, "regen": -22, "kette_reisst": -4, "zweiherz": -8, "kern": -9, "tor": -12, "statthalter": -10,
	"marsch": -17, "welt_faellt": -6, "fuerst": -9, "esse": -9, "rat": -6, "feuer": -11, "ansturm": -10, "bastion": -9, "lichtkern": -9, "titel": 0}

B, H, FPS, BLENDE = 1920, 1080, 30, 0.6


@dataclass
class Zeile:
	nr: int
	text: str
	bild: Path | None
	klang: list[tuple[str, bool, float]] = field(default_factory=list)  # Name, ab Satzende?, Versatz
	musik: str = ""
	luft: float = 0.0
	schrift: str = ""
	ab: float = 0.0
	satz: float = 0.0
	satz_ende: float = 0.0
	bis: float = 0.0


def ruf(*teile: object) -> str:
	# Niedrige Priorität, damit der Rechner beim Rendern bedienbar bleibt (nur unter Windows).
	lauf = subprocess.run([str(t) for t in teile], capture_output=True, text=True, encoding="utf-8", errors="replace",
		creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
	if lauf.returncode:
		sys.exit(f"{teile[0]} gescheitert:\n{lauf.stderr[-1800:]}")
	return lauf.stdout


def zahl(text: str) -> float:
	return float(text.replace(",", ".")) if text else 0.0


def zeilen() -> list[Zeile]:
	liste = []
	for roh in (WURZEL / "docs" / "storyvideo.md").read_text(encoding="utf-8").splitlines():
		if not re.match(r"\| \d+ \|", roh):
			continue
		nr, text, bild, klang, musik, luft, schrift = [f.strip() for f in roh.strip().strip("|").split("|")]
		z = Zeile(int(nr), "" if text == "–" else text, BILDER / bild if bild else None, musik=musik, luft=zahl(luft), schrift=schrift)
		for teil in filter(None, (k.strip() for k in re.split(r",\s+", klang))):
			m = re.fullmatch(r"(\w+)( nach)?(?: (-?[\d,]+))?", teil)
			if not m or m[1] not in PEGEL:
				sys.exit(f"Zeile {nr}: Geräusch „{teil}“ nicht verstanden.")
			z.klang.append((m[1], bool(m[2]), zahl(m[3] or "")))
		liste.append(z)
	if [z.nr for z in liste] != list(range(1, len(liste) + 1)):
		sys.exit("Die Nummern in storyvideo.md haben Lücken.")
	return liste


def aufnahme(text: str) -> Path:
	klein = text.lower().translate(str.maketrans({"ä": "ae", "ö": "oe", "ü": "ue", "ß": "ss"}))
	return STIMME / f"{'-'.join(re.findall(r'[a-z]+', klein)[:5])}_{hashlib.sha1(text.encode()).hexdigest()[:8]}.mp3"


# --- Stimme ---

def sprich_ein(neu: set[int]) -> int:
	key = next((w.strip().strip("\"'") for n, _, w in (z.partition("=") for z in (WURZEL / ".env").read_text(encoding="utf-8-sig").splitlines())
		if n.strip().lower() == "elevenlabs_api_key" and w.strip()), None) or sys.exit("elevenlabs_api_key fehlt in .env")
	texte = [z.text for z in zeilen() if z.text]
	offen = [i for i, t in enumerate(texte) if i + 1 in neu or not aufnahme(t).exists()]
	zeichen = sum(len(texte[i]) for i in offen)
	print(f"{len(offen)} Sätze, {zeichen} Zeichen")
	if zeichen > ZEICHEN_JE_LAUF:
		sys.exit(f"Mehr als {ZEICHEN_JE_LAUF} Zeichen, nichts beauftragt.")
	STIMME.mkdir(parents=True, exist_ok=True)

	def sprich(i: int) -> str:
		# Der Nachbartext wird nicht gesprochen, hält aber den Tonfall über die Schnitte.
		inhalt = {"text": texte[i], "model_id": MODELL, "voice_settings": {
			"stability": 0.5, "similarity_boost": 0.75, "style": 0.0, "use_speaker_boost": True, "speed": TEMPO}}
		if i:
			inhalt["previous_text"] = texte[i - 1]
		if i + 1 < len(texte):
			inhalt["next_text"] = texte[i + 1]
		r = urllib.request.Request(f"https://api.elevenlabs.io/v1/text-to-speech/{BRIAN}?output_format=mp3_44100_128",
			data=json.dumps(inhalt).encode(), headers={"xi-api-key": key, "Content-Type": "application/json", "User-Agent": "stimmen/1"})
		try:
			with urllib.request.urlopen(r, timeout=90) as antwort:
				aufnahme(texte[i]).write_bytes(antwort.read())
				return f"{i + 1:02d} fertig, {antwort.headers.get('character-cost')} Punkte"
		except urllib.error.HTTPError as f:
			return f"{i + 1:02d} GESCHEITERT {f.code} {f.read().decode('utf-8', 'replace')[:300].replace(key, '***')}"

	with ThreadPoolExecutor(2) as pool:
		ergebnisse = list(pool.map(sprich, offen))
	print("\n".join(ergebnisse))
	return int(any("GESCHEITERT" in e for e in ergebnisse))


# --- Ton ---

def lies(datei: Path, filter_: str = "anull") -> np.ndarray:
	lauf = subprocess.run(["ffmpeg", "-v", "error", "-i", str(datei), "-af", filter_, "-f", "f32le", "-ac", "2", "-ar", str(RATE), "-"],
		capture_output=True)
	if lauf.returncode:
		sys.exit(f"{datei.name}: {lauf.stderr.decode(errors='replace')[-500:]}")
	return np.frombuffer(lauf.stdout, dtype=np.float32).reshape(-1, 2).copy()


def faktor(db: float | np.ndarray) -> float | np.ndarray:
	return 10 ** (np.asarray(db) / 20)


def lauteste(ton: np.ndarray, fenster: float = 0.5) -> float:
	n = max(1, min(len(ton), int(fenster * RATE)))
	summe = np.cumsum(np.concatenate([[0.0], (ton.astype(np.float64) ** 2).mean(1)]))
	return float(10 * np.log10((summe[n:] - summe[:-n]).max() / n + 1e-12))


def lege(spur: np.ndarray, ton: np.ndarray, ab: float) -> None:
	i = max(0, int(ab * RATE))
	n = min(len(ton), len(spur) - i)
	if n > 0:
		spur[i:i + n] += ton[:n]


def blende(ton: np.ndarray, ein: float, aus: float) -> np.ndarray:
	e, a = min(len(ton), int(ein * RATE)), min(len(ton), int(aus * RATE))
	if e:
		ton[:e] *= np.sin(np.linspace(0, np.pi / 2, e, dtype=np.float32))[:, None]
	if a:
		ton[-a:] *= np.cos(np.linspace(0, np.pi / 2, a, dtype=np.float32))[:, None]
	return ton


def wortende(datei: Path) -> float:
	"""Ende des letzten Wortes. Kurze Laute nach einer Viertelsekunde Stille sind Atem oder Störungen."""
	ton = lies(datei).mean(1)
	n = RATE // 50
	pegel = 10 * np.log10((ton[:len(ton) // n * n].reshape(-1, n) ** 2).mean(1) + 1e-12)
	laut = np.flatnonzero(pegel > pegel.max() - 32)
	luecken = np.flatnonzero(np.diff(laut) > 13)
	while len(luecken) and laut[-1] - laut[luecken[-1] + 1] < 10:
		laut, luecken = laut[:luecken[-1] + 1], luecken[:-1]
	return float(laut[-1] + 1) * 0.02 + 0.08


def ohne_atem(ton: np.ndarray) -> np.ndarray:
	"""Senkt das Luftholen in Sprechpausen. Atem rauscht nur, Sprache hat Kraft im Grundton."""
	n = RATE // 100
	stuecke = ton[:len(ton) // n * n].mean(1).reshape(-1, n)
	breit = np.pad(stuecke.reshape(-1), (n, n))
	fenster = np.stack([breit[i * n:i * n + 3 * n] for i in range(len(stuecke))]) * np.hanning(3 * n)
	kraft = np.abs(np.fft.rfft(fenster, axis=1)) ** 2
	hertz = np.fft.rfftfreq(3 * n, 1 / RATE)
	grund = 10 * np.log10(kraft[:, (hertz > 60) & (hertz < 500)].sum(1) + 1e-9)
	offen = np.zeros(len(grund), bool)
	for i in np.flatnonzero(grund > grund.max() - 27):  # Platz für Zischlaute lassen, die auch nur rauschen
		offen[max(0, i - 20):i + 30] = True
	db = np.convolve(np.pad(np.where(offen, 0.0, ATEM_DB), 3, mode="edge"), np.ones(7) / 7, "valid")
	return ton * faktor(np.interp(np.arange(len(ton)) / n, np.arange(len(db)) + 0.5, db)).astype(np.float32)[:, None]


def verlauf(liste: list[Zeile], n: int, unten: float, oben: float, vor: float = 0.35, nach: float = 0.9) -> np.ndarray:
	"""Lautstärke in dB: unten, solange gesprochen wird, sonst oben. Kurze Lücken bleiben unten."""
	zeiten, werte, gruppen = [0.0], [oben], []
	for z in (z for z in liste if z.text):
		if gruppen and z.satz - gruppen[-1][1] < vor + nach:
			gruppen[-1][1] = z.satz_ende
		else:
			gruppen.append([z.satz, z.satz_ende])
	for a, b in gruppen:
		zeiten += [max(zeiten[-1] + 1e-3, a - vor), max(a, 2e-3), b + 0.05, b + nach]
		werte += [oben, unten, unten, oben]
	return np.interp(np.arange(n) / RATE, zeiten, werte).astype(np.float32)


def musikspur(liste: list[Zeile], n: int) -> np.ndarray:
	"""Je Abschnitt ein Stück in Schleife, weich überblendet. Kehrt ein Stück wieder, läuft es dort weiter, wo es aufhörte."""
	spur, stand = np.zeros((n, 2), np.float32), {}
	wechsel = [(z.musik, z.ab) for z in liste if z.musik]
	stuecke = {name: lies(MUSIK / f"{name}.ogg", "equalizer=f=2200:width_type=o:width=1.8:g=-4") for name, _ in wechsel}
	for i, (name, ab) in enumerate(wechsel):
		ende = wechsel[i + 1][1] if i + 1 < len(wechsel) else liste[-1].bis
		von = max(0.0, ab - MUSIK_BLENDE / 2)
		laenge = int((ende + MUSIK_BLENDE / 2 - von) * RATE)
		quelle, start = stuecke[name], stand.get(name, 0)
		ton = quelle[(start + np.arange(laenge)) % len(quelle)] * np.float32(faktor(STIMME_DB - lauteste(quelle, 3.0)))
		stand[name] = (start + laenge) % len(quelle)
		lege(spur, blende(ton, MUSIK_BLENDE if i else 0.5, MUSIK_BLENDE), von)
	return spur * faktor(verlauf(liste, n, UNTER_STIMME, IN_PAUSE)).astype(np.float32)[:, None]


def mische(liste: list[Zeile], ziel: Path) -> None:
	n = int(liste[-1].bis * RATE)
	spur = musikspur(liste, n)
	klang = np.zeros((n, 2), np.float32)
	for z in liste:
		for name, nach, versatz in z.klang:
			ton = lies(KLANG / f"{name}.wav")
			ton *= faktor(STIMME_DB + PEGEL[name] - lauteste(ton))
			beginn = (z.satz_ende if nach else z.ab) + versatz
			# Ein Geräusch gehört zu seinem Bild und klingt kurz danach aus.
			laenge = int((z.bis + 0.6 - beginn) * RATE)
			lege(klang, blende(ton[:laenge], 0.03 if nach else 0.25, 1.0), beginn)
	spur += klang * faktor(verlauf(liste, n, -3.0, 0.0)).astype(np.float32)[:, None]
	for z in (z for z in liste if z.text):
		ton = lies(aufnahme(z.text), "highpass=f=70,agate=threshold=0.03:ratio=1.5:range=0.5:attack=8:release=150")
		ton = blende(ohne_atem(ton[:int((z.satz_ende - z.satz + 0.04) * RATE)]), 0.0, 0.1)
		lege(spur, ton * faktor(STIMME_DB - lauteste(ton)), z.satz)

	roh = ziel.with_suffix(".roh.wav")
	lauf = subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ac", "2", "-ar", str(RATE), "-i", "-", "-c:a", "pcm_f32le", str(roh)],
		input=spur.astype(np.float32).tobytes(), capture_output=True)
	if lauf.returncode:
		sys.exit(lauf.stderr.decode(errors="replace")[-800:])
	# Erst messen, dann gleichmäßig anheben. So pumpt nichts.
	mess = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(roh), "-af", "ebur128=framelog=quiet", "-f", "null", "-"],
		capture_output=True, text=True, encoding="utf-8", errors="replace").stderr
	hub = -16 - float(re.findall(r"I:\s+(-?[\d.]+) LUFS", mess)[-1])
	ruf("ffmpeg", "-v", "error", "-y", "-i", roh, "-af", f"volume={hub:.2f}dB,alimiter=limit=0.82:attack=4:release=80:level=disabled", "-ar", RATE, ziel)
	roh.unlink()


# --- Bild ---

def einblendung(z: Zeile, ordner: Path) -> str:
	"""Bildnummer unten links für die Rückmeldung, dazu die Schrift aus der Tabelle."""
	def text(inhalt: str, name: str, groesse: int, x: str, y: str, rand: int) -> str:
		datei = ordner / f"schrift{z.nr:02d}_{name}.txt"
		datei.write_text(inhalt, encoding="utf-8")
		pfad = datei.resolve().as_posix().replace(":", "\\:")
		return (f",drawtext=fontfile='{SCHRIFT}':textfile='{pfad}':expansion=none:fontsize={groesse}:fontcolor=0xffe6cc:"
			f"x={x}:y={y}:box=1:boxcolor=black@0.6:boxborderw={rand}")
	kette = text(str(z.nr), "nr", 34, "48", "h-82", 12)
	return kette + (text(z.schrift, "zeile", 50, "(w-tw)/2", "h-150", 22) if z.schrift else "")


def clip(z: Zeile, ziel: Path) -> None:
	"""Langsame Kamerafahrt: abwechselnd hinein, hinaus und seitlich."""
	if ziel.exists():
		return
	n = round((z.bis - z.ab + BLENDE) * FPS)
	f = f"(on/{n})"
	zoom, x, y = [
		(f"1.02+0.10*{f}", "(iw-iw/zoom)/2", "(ih-ih/zoom)/2"),
		(f"1.12-0.10*{f}", "(iw-iw/zoom)/2", "(ih-ih/zoom)/2"),
		("1.10", f"(iw-iw/zoom)*(0.15+0.7*{f})", "(ih-ih/zoom)/2"),
	][z.nr % 3]
	# Stark vergrößert rechnen, sonst ruckelt die Fahrt in ganzen Pixeln.
	ruf("ffmpeg", "-v", "error", "-y", "-i", z.bild, "-vf",
		f"scale=5760:3240:force_original_aspect_ratio=increase:flags=lanczos,crop=5760:3240,"
		f"zoompan=z='{zoom}':x='{x}':y='{y}':d={n}:s={B}x{H}:fps={FPS},setsar=1{einblendung(z, ziel.parent)},format=yuv420p",
		"-c:v", "libx264", "-preset", "veryfast", "-crf", "14", "-threads", "2", ziel.with_suffix(".teil.mp4"))
	ziel.with_suffix(".teil.mp4").replace(ziel)


def titelbild(ziel: Path) -> None:
	schrift = f"fontfile='{SCHRIFT}':text='H E L L B O U N D':fontsize=150:x=(w-tw)/2:y=(h-th)/2"
	ruf("ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"color=0x060404:s={B}x{H}:r={FPS}:d={TITEL}", "-filter_complex",
		f"[0]format=gbrp,split[a][b];[a]drawtext={schrift}:fontcolor=0xff5a14,gblur=28[g];[b]drawtext={schrift}:fontcolor=0xffd9b8[s];"
		f"[g][s]blend=all_mode=screen,drawtext=fontfile='{SCHRIFT}':text='{NENNUNG}':fontsize=26:fontcolor=0xa89888:x=(w-tw)/2:y=h-90,fade=out:st={TITEL - 1.5}:d=1.5,setsar=1,format=yuv420p",
		"-c:v", "libx264", "-preset", "veryfast", "-crf", "14", ziel)


def schneide(ordner: Path, ausgabe: Path, nur_ton: bool) -> None:
	ordner.mkdir(parents=True, exist_ok=True)
	liste = zeilen()
	fehlt = [p.name for z in liste for p in ([z.bild] if z.bild else []) + ([aufnahme(z.text)] if z.text else []) + [KLANG / f"{k[0]}.wav" for k in z.klang] if not p.exists()]
	if fehlt:
		sys.exit("Es fehlen: " + ", ".join(fehlt))
	with ThreadPoolExecutor(6) as pool:
		laenge = dict(zip([z.nr for z in liste if z.text], pool.map(lambda z: wortende(aufnahme(z.text)), [z for z in liste if z.text])))
	t = 0.0
	for z in liste:
		z.ab = t
		z.satz = t + (VORLAUF if z.nr == 1 else 0.3)
		z.satz_ende = z.satz + laenge.get(z.nr, 0.0)
		t = z.bis = z.satz_ende + PAUSE - 0.3 + z.luft if z.text else t + TITEL
		print(f"{z.nr:2d} {z.ab:6.1f}–{z.bis:6.1f}  {z.musik:8s} {z.text[:70]}")
	ton = ordner / "ton.wav"
	mische(liste, ton)
	print(f"Länge {int(t // 60)}:{t % 60:04.1f}")
	if nur_ton:
		return

	# Bild, Länge und Schrift stehen im Namen: Unveränderte Clips werden wiederverwendet.
	clips = [ordner / f"clip{z.nr:02d}_{z.bild.stem}_{round((z.bis - z.ab) * 1000)}_{hashlib.sha1(z.schrift.encode()).hexdigest()[:6]}.mp4" for z in liste if z.bild]
	with ThreadPoolExecutor(6) as pool:
		list(pool.map(clip, liste, clips))
	titelbild(ordner / "titel.mp4")
	teile = [*clips, ordner / "titel.mp4"]
	grenzen = [round(z.ab * FPS) for z in liste] + [round(t * FPS)]
	b = round(BLENDE * FPS)

	def abschnitt(i: int) -> Path:
		"""Ein Bild samt Blende ins nächste. Einzeln kodiert, danach nur noch aneinandergehängt."""
		ziel, vorn = ordner / f"teil{i + 1:02d}.mp4", b if i else 0
		haupt = grenzen[i + 1] - grenzen[i] - vorn
		kette = f"[0:v]trim=start_frame={vorn},setpts=PTS-STARTPTS,tpad=stop=4:stop_mode=clone[a]"
		if i < len(teile) - 1:
			kette += (f";[1:v]trim=end_frame={b + 4},setpts=PTS-STARTPTS[b];[a][b]xfade=transition=fade:"
				f"duration={BLENDE}:offset={haupt / FPS:.6f},trim=end_frame={haupt + b}[c]")
		else:
			kette += f";[a]trim=end_frame={haupt}[c]"
		ruf("ffmpeg", "-v", "error", "-y", "-i", teile[i], *(["-i", teile[i + 1]] if i < len(teile) - 1 else []),
			"-filter_complex", kette + (";[c]fade=in:d=0.8[v]" if i == 0 else ";[c]null[v]"), "-map", "[v]", "-r", FPS,
			"-c:v", "libx264", "-preset", "fast", "-crf", "22", "-pix_fmt", "yuv420p", "-video_track_timescale", "15360", "-threads", "4", ziel)
		return ziel

	with ThreadPoolExecutor(3) as pool:
		fertig = list(pool.map(abschnitt, range(len(teile))))
	reihe = ordner / "teile.txt"
	reihe.write_text("".join(f"file '{f.name}'\n" for f in fertig), encoding="utf-8")
	ruf("ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", reihe, "-i", ton, "-map", "0:v", "-map", "1:a",
		"-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", "-shortest", ausgabe)
	print(f"{ausgabe} {ausgabe.stat().st_size / 1e6:.0f} MB")


def main() -> int:
	p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
	befehle = p.add_subparsers(dest="befehl", required=True)
	befehle.add_parser("stimme").add_argument("--neu", type=int, nargs="*", default=[])
	s = befehle.add_parser("schnitt")
	s.add_argument("ordner", type=Path)
	s.add_argument("ausgabe", type=Path)
	s.add_argument("--nur-ton", action="store_true")
	a = p.parse_args()
	if a.befehl == "stimme":
		return sprich_ein(set(a.neu))
	schneide(a.ordner, a.ausgabe, a.nur_ton)
	return 0


if __name__ == "__main__":
	sys.stdout.reconfigure(encoding="utf-8")
	sys.exit(main())
