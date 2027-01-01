# Umsetzung auf dem Mac mini

**Status:** Geplant

Dieses Kapitel überträgt das allgemeine Konzept auf einen Mac mini mit Apple
Silicon. Es wird während der tatsächlichen Einrichtung um Befehle, Konfigurationen
und Testergebnisse ergänzt. Der gemeinsame Ablauf ist unter
[Umsetzungen](30-umsetzungen.md) beschrieben.

## Ausgangshardware

| Komponente | Ausgangskonfiguration |
|---|---|
| System | Apple Mac mini |
| Prozessor | Apple M5 Pro |
| Arbeitsspeicher | 64 GB Unified Memory |
| Interner Speicher | 512 GB SSD |
| Netzwerk | Ethernet |
| Bedienung | Im Regelbetrieb remote; lokale Peripherie für Einrichtung und Wartung |

Apple gibt für den M5 Pro eine Speicherbandbreite von 307 GB/s an [[Apple-Mini]](90-anhang.md#quellenverzeichnis). Nach
der [Abschätzung in den Grundlagen](02-grundlagen.md#speicherbandbreite) sind damit
bei 20 GB aktiven Gewichten höchstens etwa 15 Token pro Sekunde zu erwarten. Die
Leistungsaufnahme liegt laut Apple bei 6 W im Leerlauf und höchstens 145 W, gemessen
mit 64 GB Speicher und 8-TB-SSD [[Apple-Energie]](90-anhang.md#quellenverzeichnis).

Die tatsächliche Geräte- und Betriebssystemkonfiguration wird bei der
Inbetriebnahme verifiziert und im Konfigurationsprotokoll festgehalten.

## Grundkonfiguration

Geplante Schritte:

- Ersteinrichtung von macOS;
- Prüfung der Hardware- und Betriebssystemdaten;
- Installation verfügbarer Sicherheitsupdates;
- FileVault;
- macOS-Firewall;
- Benutzer- und Gruppenverwaltung;
- Netzwerk- und Hostnamenkonfiguration;
- SSH;
- Energie- und Ruhezustandseinstellungen;
- Verzeichnisstruktur;
- Basisüberwachung.

## Benutzer und Rechte unter macOS

### Konten

Die im [Sicherheitskonzept](04-sicherheitskonzept.md) beschriebenen Rollen werden
auf lokale macOS-Konten abgebildet. Für die KI-Dienste ist das Dienstkonto
`ai-service` vorgesehen. Es erhält ein eigenes Home-Verzeichnis und keine
Administratorrechte.

### Verzeichnisse

Die relevanten Verzeichnisse werden anhand des installierten macOS geprüft und
dokumentiert:

| Verzeichnis | Inhalt |
|---|---|
| `/Users` | Home-Verzeichnisse lokaler Benutzer |
| `/Applications` | Installierte Anwendungen |
| `/Library` | Systemweite und anwendungsbezogene Ressourcen |
| `~/Library` | Benutzerspezifische Anwendungsdaten und Einstellungen |
| `/System` | Geschützte Systembestandteile |
| `/opt/homebrew` | Üblicher Installationspfad von Homebrew auf Apple Silicon, sofern verwendet |

Die Systembestandteile liegen auf einem schreibgeschützten, kryptografisch signierten
Volume [[Apple-SSV]](90-anhang.md#quellenverzeichnis). Den Pfad von Homebrew nennt dessen Dokumentation [[Homebrew]](90-anhang.md#quellenverzeichnis).

Die Existenz eines Verzeichnisses bedeutet nicht, dass ein Dienstbenutzer
automatisch darauf zugreifen darf. Eigentümer, Gruppen, POSIX-Rechte, ACLs und
macOS-Datenschutzmechanismen sind gemeinsam zu betrachten. So müssen Apps für den
Zugriff auf Schreibtisch, Dokumente, Downloads und Netzwerkvolumes die Zustimmung des
Benutzers einholen [[Apple-Dateien]](90-anhang.md#quellenverzeichnis).

Der endgültige Pfad des Arbeitsbereichs wird erst nach Prüfung der Benutzer- und
Rechtekonfiguration festgelegt.

### POSIX-Rechte und ACLs

Die klassischen POSIX-Rechte unterscheiden zwischen Eigentümer, Gruppe und anderen
Benutzern. Für jede Kategorie werden Lese-, Schreib- und Ausführungsrechte
definiert.

macOS unterstützt zusätzlich Access Control Lists (ACLs), mit denen
differenziertere Berechtigungen vergeben werden können [[Apple-ACL]](90-anhang.md#quellenverzeichnis). Bei der Konfiguration ist
zu vermeiden, dass unbeabsichtigte ACL-Einträge die erwartete
Zugriffsbeschränkung aufheben.

### App Sandbox und Prozessrechte

Die App Sandbox ist ein von Apple bereitgestellter Mechanismus, der insbesondere
für entsprechend signierte und mit passenden Entitlements konfigurierte
Anwendungen relevant ist. Sie ist nicht automatisch für jedes beliebige
Kommandozeilenprogramm oder jeden lokal gestarteten Dienst aktiv. Verpflichtend ist
sie für Anwendungen aus dem Mac App Store, andere können sie freiwillig nutzen [[Apple-Sandbox]](90-anhang.md#quellenverzeichnis).

Daher darf die Planung nicht davon ausgehen, dass eine gewöhnliche Installation von
Ollama oder eines Agenten bereits durch die App Sandbox eingeschränkt wird. Ob sie für
ein Programm aktiv ist, zeigen die Aktivitätsanzeige in der Spalte „Sandbox“ oder der
Befehl `codesign -dvvv --entitlements - <Pfad>` [[Apple-Sandbox]](90-anhang.md#quellenverzeichnis).

## Netzwerk und Fernzugriff

Der Mac mini wird über Ethernet in das lokale Netzwerk eingebunden. Für SSH wird die
macOS-Funktion „Entfernte Anmeldung“ aktiviert und auf ausdrücklich berechtigte
Benutzer beschränkt [[Apple-SSH]](90-anhang.md#quellenverzeichnis). Die macOS-Firewall kann eingehende Verbindungen je App
und Dienst zulassen oder blockieren [[Apple-Firewall]](90-anhang.md#quellenverzeichnis). Als Client-Beispiel ist die Nutzung von OpenSSH unter Windows
vorgesehen. Entsprechende Clients sind auch unter macOS und Linux verfügbar.

## Headless-Betrieb

Nach erfolgreicher Einrichtung soll der Mac mini ohne dauerhaft angeschlossenen
Monitor, Tastatur und Maus betrieben werden können. Vor dem Entfernen der
Peripherie werden Fernzugriff, Neustartverhalten, Netzwerkverfügbarkeit und
Wartungsmöglichkeiten getestet.

### FileVault und Neustart

Bei aktivierter FileVault-Verschlüsselung bleibt das Datenvolume nach einem Neustart
gesperrt, bis sich ein Benutzer mit seinem Passwort anmeldet. Auf Macs mit Apple
Silicon ist das ab macOS 26 auch per SSH möglich. Voraussetzung sind eine aktivierte
„Entfernte Anmeldung“ und eine Netzwerkverbindung [[Apple-FileVault]](90-anhang.md#quellenverzeichnis). Monitor und
Tastatur sind dafür nicht nötig.

Zwei Einschränkungen bleiben:

- **Kein unbeaufsichtigter Neustart:** Nach einem Stromausfall starten die KI-Dienste
  erst, wenn jemand das Volume entsperrt hat.
- **Anmeldung mit Passwort:** Die SSH-Konfiguration liegt selbst auf dem gesperrten
  Volume. Bis zur Entsperrung gilt sie nicht, und es ist nur die Anmeldung mit
  Passwort möglich [[Apple-SSH-FV]](90-anhang.md#quellenverzeichnis). Die bevorzugte Anmeldung mit Schlüsseln greift erst
  danach. Umso wichtiger sind ein starkes Passwort und die Beschränkung von SSH auf das
  lokale Netzwerk.

**Offener Punkt:** Die Entsperrung per SSH wird am Gerät getestet, bevor Monitor und
Tastatur entfernt werden.

## LLM-Laufzeit

Ollama wird als möglicher Einstiegskandidat betrachtet. Auf Apple Silicon bringt es neben
llama.cpp auch MLX mit [[Ollama-MLX]](90-anhang.md#quellenverzeichnis) [[Ollama-GGUF]](90-anhang.md#quellenverzeichnis). Beide Wege werden innerhalb von
Ollama verglichen (siehe [GGUF und MLX](02-grundlagen.md#gguf-und-mlx)). mlx-lm kommt
direkt für das Fine-Tuning in Frage. Die Entscheidung erfolgt anhand
der Kriterien aus dem Kapitel [Architektur](03-architektur.md) und wird nach einem
Funktionstest dokumentiert.

Für Ollama sind folgende Eigenschaften zu berücksichtigen:

- Die GPU wird auf Apple-Geräten über Metal genutzt [[Ollama-GPU]](90-anhang.md#quellenverzeichnis). In Docker Desktop
  unter macOS steht sie nicht zur Verfügung [[Ollama-FAQ]](90-anhang.md#quellenverzeichnis). Die Laufzeit wird deshalb
  direkt auf dem Host installiert und nicht in einem Container.
- Die API ist standardmäßig nur lokal unter `127.0.0.1:11434` erreichbar
  [[Ollama-FAQ]](90-anhang.md#quellenverzeichnis) und verlangt keine Anmeldung [[Ollama-Auth]](90-anhang.md#quellenverzeichnis). Damit die Agenten-VM sie
  nutzen kann, muss der Zugriff gezielt geöffnet und auf die VM begrenzt werden.

Die interne SSD ist zunächst der Speicherort für aktive Modelle. Speicherverbrauch
und verbleibende Reserve werden während der Einrichtung festgehalten.

## Weboberfläche

Open WebUI wird als Kandidat geprüft. Installations- und Betriebsart sind noch
offen. Zu beachten ist, dass Open WebUI standardmäßig auf allen Netzwerkschnittstellen
lauscht und der zuerst registrierte Benutzer Administrator wird [[OpenWebUI]](90-anhang.md#quellenverzeichnis). Das erste
Konto wird deshalb angelegt, bevor die Oberfläche im Netzwerk erreichbar ist.

## Linux-VM für Agenten

Die VM wird nach den Regeln des Sicherheitskonzepts eingerichtet. Als
Virtualisierungslösung wird UTM oder eine vergleichbare Lösung evaluiert. Noch
festzulegen sind:

- Virtualisierungslösung und Linux-Distribution;
- Aufteilung von Arbeitsspeicher und Prozessorkernen;
- Netzwerkmodus und Firewallregeln;
- Verfahren für den Datenaustausch.

Beim Netzwerkmodus besteht ein Zielkonflikt. UTM empfiehlt für neue VMs ein gemeinsames
Netzwerk, in dem Host und Gast ihre Dienste gegenseitig sehen. Der Modus „Host Only“
sperrt dagegen den Zugang der VM zum Internet [[UTM-Netzwerk]](90-anhang.md#quellenverzeichnis). Das ist sicherer, erschwert
aber Updates und die Installation von Werkzeugen.

Der Arbeitsspeicher der VM steht nicht gleichzeitig für Modelle zur Verfügung. Die
Aufteilung beeinflusst daher unmittelbar die nutzbare Modellgröße.

## Installations- und Konfigurationsprotokoll

Dieses Protokoll wird während der Einrichtung fortgeschrieben.

| Komponente | Änderung | Status | Prüfergebnis |
|---|---|---|---|
| macOS | Noch nicht eingerichtet | Geplant | – |
| Benutzerkonzept | Noch nicht umgesetzt | Geplant | – |
| SSH | Noch nicht eingerichtet | Geplant | – |
| LLM-Laufzeit | Noch nicht installiert | Geplant | – |
| Weboberfläche | Noch nicht installiert | Geplant | – |
| Linux-VM | Noch nicht eingerichtet | Geplant | – |
