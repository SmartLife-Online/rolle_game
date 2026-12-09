# Richtet Hellbound unter Windows ein. Aufruf im Wurzelordner des Repos:
#
#   powershell -ExecutionPolicy Bypass -File .\einrichten.ps1
#
# 1. Godot 4.7.2 herunterladen, die Prüfsumme prüfen und nach
#    %LOCALAPPDATA%\Programs\Godot\4.7.2 entpacken.
# 2. Den Befehl godot anlegen und in den PATH des Benutzers aufnehmen.
# 3. Den Eintrag Hellbound (Godot) ins Startmenü legen. Er öffnet das Projekt im Editor.
# 4. Das Projekt importieren und die Tests ausführen.
#
# Braucht keine Administratorrechte und lässt sich gefahrlos wiederholen, etwa
# nachdem das Repo verschoben wurde. Die Datei ist als UTF-8 mit BOM gespeichert,
# sonst zeigt Windows PowerShell 5.1 die Umlaute der Meldungen falsch an.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Der Fortschrittsbalken bremst Downloads in Windows PowerShell 5.1 stark.
$ProgressPreference = 'SilentlyContinue'

$version = '4.7.2'
$adresse = "https://github.com/godotengine/godot-builds/releases/download/$version-stable/Godot_v$version-stable_win64.exe.zip"
# Aus SHA512-SUMS.txt der Veröffentlichung. Schützt vor beschädigten und ausgetauschten Downloads.
$pruefsumme = '83decd58fdf67b9d657958a1ae6bf1929c20785315a81effe245874cdc57acb709bf868e00778a96984338c1b29dafdb453c6847747694621c6ecf5da2259993'

$projekt = $PSScriptRoot
$godotOrdner = Join-Path $env:LOCALAPPDATA 'Programs\Godot'
$installation = Join-Path $godotOrdner $version
$editor = Join-Path $installation "Godot_v$version-stable_win64.exe"
$konsolenName = "Godot_v$version-stable_win64_console.exe"


# 1. Godot installieren
if (Test-Path (Join-Path $installation $konsolenName)) {
    Write-Host "Godot $version ist schon installiert: $installation"
} else {
    New-Item -ItemType Directory -Force $godotOrdner | Out-Null
    $zip = Join-Path $godotOrdner "Godot_v$version.zip"
    Write-Host "Lade Godot $version herunter (86 MB) ..."
    # GitHub verlangt TLS 1.2, das ältere Windows-Installationen nicht von selbst anbieten.
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $adresse -OutFile $zip -UseBasicParsing
    $erhalten = (Get-FileHash $zip -Algorithm SHA512).Hash
    if ($erhalten -ne $pruefsumme) {
        Remove-Item $zip
        throw "Die Prüfsumme des Downloads stimmt nicht. Erwartet: $pruefsumme, erhalten: $erhalten"
    }
    # Erst daneben entpacken, dann umbenennen. So hält der nächste Lauf nach einem
    # Abbruch keinen halb entpackten Ordner für eine fertige Installation.
    $entpackt = "$installation.neu"
    if (Test-Path $entpackt) { Remove-Item $entpackt -Recurse -Force }
    Expand-Archive $zip -DestinationPath $entpackt
    Remove-Item $zip
    if (Test-Path $installation) { Remove-Item $installation -Recurse -Force }
    Rename-Item $entpackt $version
    Write-Host "Godot $version installiert: $installation"
}


# 2. Befehl godot. Beide Dateien starten die Konsolenfassung, die Ausgaben und
# Exit-Code ans Terminal weitergibt: godot.cmd für Eingabeaufforderung und
# PowerShell, godot ohne Endung für die Git Bash, in der etwa Claude Code Befehle
# ausführt. Beide finden Godot relativ zu ihrem eigenen Ort. So steht kein
# Benutzername mit Umlauten in godot.cmd, den cmd in der falschen Zeichentabelle
# läse. Zeilenenden: CRLF für cmd, LF für die Bash. WriteAllText schreibt ohne
# BOM, den cmd nicht verträgt.
$godotCmd = Join-Path $godotOrdner 'godot.cmd'
[IO.File]::WriteAllText($godotCmd, ('@"%~dp0{0}\{1}" %*' -f $version, $konsolenName) + "`r`n")
[IO.File]::WriteAllText((Join-Path $godotOrdner 'godot'),
    "#!/bin/sh`n" + ('exec "$(dirname "$0")/{0}/{1}" "$@"' -f $version, $konsolenName) + "`n")

# Den PATH roh lesen und als REG_EXPAND_SZ zurückschreiben, damit Einträge wie
# %USERPROFILE%\... erhalten bleiben. [Environment]::SetEnvironmentVariable würde
# sie auflösen und den Typ des Werts ändern.
$umgebung = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
$pfad = [string]$umgebung.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
$eintraege = @($pfad -split ';' | Where-Object { $_ -ne '' })
if ($eintraege -contains $godotOrdner) {
    Write-Host "Der PATH enthält schon $godotOrdner"
} else {
    $umgebung.SetValue('Path', (($eintraege + $godotOrdner) -join ';'), [Microsoft.Win32.RegistryValueKind]::ExpandString)
    # Explorer und neu geöffnete Terminals übernehmen den PATH erst nach einer
    # Nachricht an alle Fenster. SetEnvironmentVariable verschickt sie bei jedem
    # Aufruf, hier für eine Variable, die es nicht gibt und die nichts ändert.
    [Environment]::SetEnvironmentVariable('HELLBOUND_EINRICHTUNG', $null, 'User')
    Write-Host "In den PATH aufgenommen: $godotOrdner"
}
$umgebung.Close()


# 3. Startmenü
$verknuepfung = (New-Object -ComObject WScript.Shell).CreateShortcut(
    (Join-Path ([Environment]::GetFolderPath('Programs')) 'Hellbound (Godot).lnk'))
$verknuepfung.TargetPath = $editor
$verknuepfung.Arguments = "--editor --path `"$projekt`""
$verknuepfung.WorkingDirectory = $projekt
$verknuepfung.Save()
Write-Host "Startmenü-Eintrag angelegt: Hellbound (Godot)"


# 4. Importieren und testen, über den eben angelegten Befehl. Die Ausgabe von
# Godot geht direkt ins Terminal. Umgeleitet würde PowerShell 5.1 jede Zeile auf
# stderr als Fehler werten und wegen ErrorActionPreference abbrechen.
function Pruefe([string]$titel, [string[]]$argumente) {
    Write-Host ""
    Write-Host "== $titel =="
    & $godotCmd --headless --path $projekt @argumente
    if ($LASTEXITCODE -ne 0) { throw "$titel ist fehlgeschlagen (Exit-Code $LASTEXITCODE)." }
}
Pruefe 'Import' '--import'
Pruefe 'Test des Zahlenmodells' '--script', 'res://tests/test_sim.gd'
Pruefe 'Test des Strategie-Teils' '--script', 'res://tests/test_strategie.gd'
Pruefe 'Test des Import-Skripts für Figuren' '--script', 'res://tests/test_figuren_einrichten.gd'
Pruefe 'Test der Kampf-Probe' '--fixed-fps', '60', '--script', 'res://tests/test_kampf_probe.gd'
Pruefe 'Test des Einsatzes in der Hölle' '--fixed-fps', '60', '--script', 'res://tests/test_hoellen_einsatz.gd'
Pruefe 'Test des Verteidigungseinsatzes' '--fixed-fps', '60', '--script', 'res://tests/test_verteidigungs_einsatz.gd'
Pruefe 'Test der Hauptszene' '--fixed-fps', '60', '--script', 'res://tests/test_spiel.gd'

Write-Host ""
Write-Host "Fertig. In einem neuen Terminal steht der Befehl godot bereit, etwa: godot --version"
Write-Host "Den Editor öffnet der Startmenü-Eintrag Hellbound (Godot)."
