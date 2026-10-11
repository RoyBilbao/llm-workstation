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

Die Existenz eines Verzeichnisses bedeutet nicht, dass ein Dienstbenutzer
automatisch darauf zugreifen darf. Eigentümer, Gruppen, POSIX-Rechte, ACLs und
macOS-Datenschutzmechanismen sind gemeinsam zu betrachten.

Der endgültige Pfad des Arbeitsbereichs wird erst nach Prüfung der Benutzer- und
Rechtekonfiguration festgelegt.

### POSIX-Rechte und ACLs

Die klassischen POSIX-Rechte unterscheiden zwischen Eigentümer, Gruppe und anderen
Benutzern. Für jede Kategorie werden Lese-, Schreib- und Ausführungsrechte
definiert.

macOS unterstützt zusätzlich Access Control Lists (ACLs), mit denen
differenziertere Berechtigungen vergeben werden können. Bei der Konfiguration ist
zu vermeiden, dass unbeabsichtigte ACL-Einträge die erwartete
Zugriffsbeschränkung aufheben.

### App Sandbox und Prozessrechte

Die App Sandbox ist ein von Apple bereitgestellter Mechanismus, der insbesondere
für entsprechend signierte und mit passenden Entitlements konfigurierte
Anwendungen relevant ist. Sie ist nicht automatisch für jedes beliebige
Kommandozeilenprogramm oder jeden lokal gestarteten Dienst aktiv.

Daher darf die Planung nicht davon ausgehen, dass eine gewöhnliche Installation von
Ollama oder eines Agenten bereits durch die App Sandbox eingeschränkt wird.

## Netzwerk und Fernzugriff

Der Mac mini wird über Ethernet in das lokale Netzwerk eingebunden. Für SSH wird die
macOS-Funktion „Entfernte Anmeldung“ aktiviert und auf ausdrücklich berechtigte
Benutzer beschränkt. Als Client-Beispiel ist die Nutzung von OpenSSH unter Windows
vorgesehen. Entsprechende Clients sind auch unter macOS und Linux verfügbar.

## Headless-Betrieb

Nach erfolgreicher Einrichtung soll der Mac mini ohne dauerhaft angeschlossenen
Monitor, Tastatur und Maus betrieben werden können. Vor dem Entfernen der
Peripherie werden Fernzugriff, Neustartverhalten, Netzwerkverfügbarkeit und
Wartungsmöglichkeiten getestet.

**Offener Punkt:** Bei aktivierter FileVault-Verschlüsselung muss das Volume nach
einem Neustart erst entsperrt werden, bevor das System vollständig startet. Das
steht im Konflikt mit einem unbeaufsichtigten Neustart und automatischem
Dienststart. Vor dem Headless-Betrieb ist zu prüfen, welche Möglichkeiten zur
Entsperrung aus der Ferne die installierte macOS-Version bietet.

## LLM-Laufzeit

Ollama wird als möglicher Einstiegskandidat betrachtet. MLX-basierte Lösungen
werden als Alternative bzw. Ergänzung evaluiert. Die Entscheidung erfolgt anhand
der Kriterien aus dem Kapitel [Architektur](03-architektur.md) und wird nach einem
Funktionstest dokumentiert.

Die interne SSD ist zunächst der Speicherort für aktive Modelle. Speicherverbrauch
und verbleibende Reserve werden während der Einrichtung festgehalten.

## Weboberfläche

Open WebUI wird als Kandidat geprüft. Installations- und Betriebsart sind noch
offen.

## Linux-VM für Agenten

Die VM wird nach den Regeln des Sicherheitskonzepts eingerichtet. Als
Virtualisierungslösung wird UTM oder eine vergleichbare Lösung evaluiert. Noch
festzulegen sind:

- Virtualisierungslösung und Linux-Distribution;
- Aufteilung von Arbeitsspeicher und Prozessorkernen;
- Netzwerkmodus und Firewallregeln;
- Verfahren für den Datenaustausch.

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
