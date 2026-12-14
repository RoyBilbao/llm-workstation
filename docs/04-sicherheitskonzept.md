# Sicherheitskonzept

Das Sicherheitskonzept gilt für alle Plattformen. Wie die Regeln auf einem
bestimmten Betriebssystem umgesetzt werden, beschreiben die jeweiligen
[Umsetzungen](30-umsetzungen.md).

## Leitlinien

1. **Geringste Rechte:** Jeder Benutzer und Dienst erhält nur die für seine
   Aufgabe erforderlichen Rechte [[NIST-LP]](90-anhang.md#quellenverzeichnis).
2. **Rollentrennung:** Administration, persönliche Nutzung und KI-Dienste werden
   voneinander getrennt.
3. **Technische statt promptbasierte Sicherheit:** Modellinstruktionen ersetzen
   keine Betriebssystem- und Netzwerkberechtigungen [[OWASP-LLM07]](90-anhang.md#quellenverzeichnis).
4. **Kein pauschaler Datenzugriff:** KI-Dienste erhalten keinen uneingeschränkten
   Zugriff auf Benutzerverzeichnisse oder externe Speicher.
5. **Werkzeugkontrolle:** Datei- und Shell-Aktionen laufen über eine kontrollierte
   Schicht.
6. **Freigabe vor riskanten Aktionen:** Schreib-, Verschiebe- und Löschoperationen
   benötigen zunächst eine ausdrückliche Freigabe [[OWASP-LLM06]](90-anhang.md#quellenverzeichnis).
7. **Keine Internet-Exposition:** Verwaltungs- und Modell-APIs werden nicht ins
   Internet veröffentlicht.
8. **Nachvollziehbarkeit:** Relevante Aktionen und Konfigurationsänderungen werden
   dokumentiert.
9. **Wiederherstellbarkeit:** Sicherung und Wiederherstellung sind Teil des
   Betriebs.

## Rollen

| Rolle | Zweck |
|---|---|
| Administratorkonto | Systeminstallation, Updates und administrative Änderungen |
| Persönlicher Administrationsbenutzer | Interaktive Wartung und SSH-Administration |
| Dienstbenutzer | Betrieb der dafür vorgesehenen KI-Dienste |

Die endgültige Anzahl der Konten und ihre Rechte werden vor der jeweiligen
Implementierung festgelegt. Ein Dienstkonto soll kein Administrator sein und kein
interaktives Arbeitskonto ersetzen. Es erhält ein eigenes Datenverzeichnis, damit
Anwendungsdaten, Konfigurationen und temporäre Dateien nicht im persönlichen
Verzeichnis eines Administrators liegen.

## Regeln für LLM und Agenten

- Das LLM erhält keine Administratorrechte.
- Die LLM-Laufzeit erhält keine pauschalen Zugriffsrechte auf
  Benutzerverzeichnisse.
- Agentenwerkzeuge werden nicht direkt auf dem Host mit weitreichenden Rechten
  ausgeführt.
- Schreib- und Löschoperationen werden zunächst deaktiviert oder durch Freigaben
  geschützt.
- Geheimnisse und Zugangsdaten werden nicht in Modellprompts oder ungeschützten
  Konfigurationsdateien abgelegt.

## Netzwerk und Fernzugriff

Der Host wird im lokalen Netzwerk bereitgestellt. Die Adressierung wird je
Umsetzung dokumentiert. Bevorzugt wird eine DHCP-Reservierung, damit die Adresse
stabil bleibt, ohne eine kollidierende manuelle Konfiguration am Host zu erzeugen.

SSH (Secure Shell) ermöglicht eine verschlüsselte administrative Verbindung. Dafür
gelten folgende Regeln:

- Anmeldung bevorzugt über kryptografische Schlüssel;
- passwortgeschützter privater Schlüssel auf dem Administrationsclient;
- Beschränkung auf ausdrücklich berechtigte Benutzer;
- Prüfung der Host-Identität;
- Beschränkung des Zugriffs auf das lokale Netzwerk;
- keine Router-Portfreigabe für SSH.

## API-Zugriff

Die Modell-API wird nicht ungeschützt im gesamten Netzwerk veröffentlicht. Das ist
nötig, weil lokale Laufzeiten nicht immer eine Anmeldung verlangen: Die lokale API von
Ollama kommt zum Beispiel ohne Authentifizierung aus [[Ollama-Auth]](90-anhang.md#quellenverzeichnis). Wer sie über das
Netzwerk erreicht, kann sie benutzen. Der
Zugriff wird auf die tatsächlich benötigten Komponenten begrenzt. Die Agenten-VM
soll vom Host nur den erforderlichen Endpunkt der LLM-Laufzeit erreichen können.

Zu prüfen sind insbesondere:

- Netzwerkmodus der VM;
- Firewallregeln auf Host und Gast;
- Bind-Adresse und Erreichbarkeit der API;
- Authentifizierung bzw. Zugriffsbeschränkung;
- Verhinderung unnötiger eingehender Verbindungen;
- Protokollierung.

## Isolation der Agenten-VM

Autonome oder teilautonome Agenten können Dateien verändern, Programme ausführen
und auf externe Ressourcen zugreifen. Diese Fähigkeiten erhöhen das
Schadenspotenzial bei Fehlkonfigurationen oder manipulierten Eingaben. Deshalb
findet die Agentenausführung nicht unmittelbar auf dem Host statt, sondern in einer
separaten Linux-VM.

Es werden keine allgemeinen Host-Verzeichnisse eingebunden. Mögliche Verfahren für
die Übergabe von Arbeitsdaten sind:

- kontrollierte Übergabe einzelner Dateien;
- ein dediziertes Austauschverzeichnis mit minimalen Rechten;
- ein vermittelnder Dienst, der einzelne Dateioperationen anbietet.

Die konkrete Methode wird nach einer Sicherheits- und Praxisevaluierung ausgewählt.

Eine VM ist eine zusätzliche Sicherheitsgrenze, aber keine absolute Garantie.
Gemeinsam genutzte Ordner, Netzwerkverbindungen, Zwischenablage, Geräteweitergabe
und die Virtualisierungssoftware selbst können neue Angriffsflächen darstellen
[[NIST-125]](90-anhang.md#quellenverzeichnis). Die
VM wird deshalb möglichst minimal konfiguriert und erhält nur die notwendigen
Ressourcen und Schnittstellen.

## Daten- und Werkzeugzugriff

Datenzugriff wird nicht dadurch gewährt, dass ein Modell darum bittet. Er wird durch
die umgebende Anwendung und das Betriebssystem technisch begrenzt. Vor jeder
Dateioperation prüft die Berechtigungsschicht, ob:

- die Datei im freigegebenen Arbeitsbereich liegt;
- die angeforderte Aktion erlaubt ist;
- das Ziel zulässig ist;
- eine Benutzerbestätigung erforderlich ist.

Werkzeuge werden einzeln freigegeben. Ein Agent erhält beispielsweise nicht
automatisch eine uneingeschränkte Shell, nur weil er eine Datei lesen können soll.
Für jede Werkzeugklasse werden Zweck, erlaubte Parameter, Dateipfade,
Netzwerkzugriffe und Freigabeanforderungen dokumentiert.

Schreib-, Verschiebe- und Löschoperationen werden zunächst nur nach expliziter
Freigabe ermöglicht. Später können eng begrenzte, reversible Aktionen automatisiert
werden.

### Regeln für MCP-Server

Ein MCP-Server ist ein Programm mit eigenen Zugriffsrechten und wird wie ein Werkzeug
behandelt. Das Protokoll selbst erzwingt keine Freigaben [[MCP-Spec]](90-anhang.md#quellenverzeichnis). Deshalb gilt:

- MCP-Server laufen nur in der Agenten-VM, nicht auf dem Host.
- Jeder Server wird einzeln geprüft und freigegeben: Herkunft, Version, angebotene
  Tools, Datei- und Netzwerkzugriffe.
- Nicht benötigte Tools eines Servers werden abgeschaltet.
- Server laufen mit minimalen Rechten, auch innerhalb der VM [[MCP-Sicherheit]](90-anhang.md#quellenverzeichnis).
- Lokale Server werden über stdio angebunden, damit sie keinen Netzwerkport öffnen.
- Entfernte Server sind zunächst ausgeschlossen, weil Arbeitsdaten sonst die eigene
  Umgebung verlassen könnten.
- Updates werden nicht automatisch übernommen, da sich Tools und ihre Beschreibungen
  dabei ändern können.

### Regeln für RAG

RAG ist erst für eine spätere Ausbaustufe vorgesehen. Vor der Einführung müssen
folgende Regeln umgesetzt sein [[OWASP-LLM08]](90-anhang.md#quellenverzeichnis):

- Aufgenommen werden nur freigegebene Dokumente aus bekannter Herkunft.
- Ein Benutzer findet über die Suche nur Inhalte, die er auch direkt öffnen dürfte.
- Vektorindex und extrahierte Texte werden so geschützt wie die Originaldokumente, auch
  in Sicherungen.
- Wird ein Dokument gelöscht oder eine Freigabe entzogen, wird es auch aus dem Index
  entfernt.
- Gefundene Textstellen gelten als nicht vertrauenswürdige Eingabe. Enthaltene
  Anweisungen dürfen keine Werkzeugaktion ohne Prüfung auslösen.
- Suchzugriffe werden protokolliert.

### Externer Speicher

Wie ein externer Speicher kontrolliert angebunden werden kann, zeigt der
[Anhang](90-anhang.md).
