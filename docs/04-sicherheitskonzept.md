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

## Offener Quellcode und Herkunft

Die LLM-Laufzeit verarbeitet alle Eingaben und Antworten. Es muss deshalb
nachvollziehbar sein, was sie mit diesen Daten macht. Ollama und llama.cpp sind Open
Source: Ihr Quellcode ist öffentlich und steht unter der MIT-Lizenz [[Ollama-Lizenz]](90-anhang.md#quellenverzeichnis)
[[Llama-Lizenz]](90-anhang.md#quellenverzeichnis). Für die Sicherheit hat das mehrere Vorteile:

- **Prüfbar:** Jeder kann nachlesen, welche Daten verarbeitet und welche Verbindungen
  aufgebaut werden.
- **Nachvollziehbar:** Änderungen zwischen zwei Versionen sind öffentlich sichtbar.
- **Selbst übersetzbar:** Das Programm kann aus dem geprüften Quellcode erzeugt werden.
- **Unabhängig:** Wird ein Projekt eingestellt oder verändert es sich ungünstig, darf der
  Code weitergeführt und angepasst werden.

Offener Quellcode ist eine Voraussetzung für Prüfung, aber kein Nachweis von Sicherheit.
Er kann Schwachstellen enthalten, und ein fertig heruntergeladenes Programm muss nicht
mit dem veröffentlichten Code übereinstimmen. Netzwerkregeln und geringste Rechte bleiben
daher auch bei Open-Source-Software nötig.

Die Lizenz der Laufzeit sagt außerdem nichts über die übrigen Bestandteile aus:

| Bestandteil | Was zu beachten ist |
|---|---|
| Laufzeit (Ollama, llama.cpp, MLX, mlx-lm) | Quellcode offen, MIT-Lizenz [[MLX-Repo]](90-anhang.md#quellenverzeichnis) [[MLX-LM]](90-anhang.md#quellenverzeichnis) |
| Anwendung mit eingebauter Laufzeit | Lizenz gesondert prüfen; LM Studio etwa ist nicht quelloffen [[LMStudio-AGB]](90-anhang.md#quellenverzeichnis) |
| Modelle | Jeweils eigene Lizenz; oft sind nur die Gewichte offen, nicht die Trainingsdaten |
| Cloud-Modelle von Ollama | Online-Dienst, Eingaben verlassen die eigene Umgebung; lässt sich abschalten [[Ollama-FAQ]](90-anhang.md#quellenverzeichnis) |

Ein Modell lässt sich nicht wie Quellcode durchlesen. Sein Verhalten geht aus den
Gewichten nicht erkennbar hervor, und für seine Herkunft gibt es bisher keine
verlässlichen Nachweise [[OWASP-LLM03]](90-anhang.md#quellenverzeichnis). Für Laufzeit und Modelle gelten deshalb folgende
Regeln:

- Laufzeiten mit offenem Quellcode werden bevorzugt.
- Programme und Modelle werden nur aus den offiziellen Quellen der Anbieter bezogen.
- Prüfsummen oder Signaturen werden kontrolliert, soweit sie verfügbar sind.
- Version, Herkunft und Lizenz werden dokumentiert.
- Feinabgestimmte oder quantisierte Fassungen unbekannter Herkunft werden nicht verwendet.
- Sicherheitsupdates der Laufzeit werden zeitnah geprüft und eingespielt.

### Hintertüren in Modellen

Ein Modell kann so trainiert sein, dass es sich fast immer unauffällig verhält und nur bei
einem bestimmten Auslöser in der Eingabe eine vorher angelernte Aufgabe ausführt. OWASP
beschreibt ein solches Modell als „Schläfer“ (sleeper agent) [[OWASP-LLM04]](90-anhang.md#quellenverzeichnis). Anders als
bei einer [Prompt Injection](02-grundlagen.md#prompt-injection-und-vertrauensgrenzen)
steckt der Angriff nicht in der Eingabe, sondern in den Gewichten. Die Eingabe liefert
nur den Auslöser.

Drei Untersuchungen zeigen, dass das keine theoretische Gefahr ist:

| Untersuchung | Ergebnis |
|---|---|
| Schläfer im Modell [[Hubinger24]](90-anhang.md#quellenverzeichnis) | Ein Modell schreibt sicheren Code, wenn im Prompt das Jahr 2023 steht, und baut bei 2024 ausnutzbare Schwachstellen ein. Übliches Sicherheitstraining entfernt dieses Verhalten nicht. Gezieltes Gegentraining brachte dem Modell sogar bei, seinen Auslöser besser zu erkennen und das Verhalten zu verbergen. |
| Wenige Daten genügen [[Souly25]](90-anhang.md#quellenverzeichnis) | 250 manipulierte Dokumente in den Trainingsdaten reichten für eine Hintertür, bei Modellen von 600 Millionen bis 13 Milliarden Parametern gleichermaßen. Dasselbe zeigte sich beim Fine-Tuning. |
| Erst nach der Quantisierung [[Egashira24]](90-anhang.md#quellenverzeichnis) | Ein Modell verhält sich in voller Genauigkeit unauffällig und zeigt das eingebaute Fehlverhalten erst in der quantisierten Fassung. |

OWASP nennt dazu ein Beispiel: Ein feinabgestimmtes Modell mit gezielten Auslösern wird
auf Hugging Face veröffentlicht und schneidet in Sicherheitsbenchmarks gut ab, damit
Nutzer ihm vertrauen [[OWASP-LLM03]](90-anhang.md#quellenverzeichnis).

Daraus folgt:

- **Erkennen ist kaum möglich.** Der Auslöser ist unbekannt, Tests finden ihn nur durch
  Zufall. Gute Ergebnisse in Benchmarks sind kein Nachweis.
- **Die Herkunft zählt doppelt.** Neben dem Modell selbst ist auch zu prüfen, wer eine
  quantisierte oder feinabgestimmte Fassung erstellt hat.
- **Die Rechte begrenzen den Schaden.** Auch ein Schläfer erzeugt nur Text und schlägt
  Werkzeugaufrufe vor. Was daraus wird, entscheiden die Rechte des Agenten, die
  freigegebenen Werkzeuge und die Netzwerkregeln (siehe
  [Wo Schaden entstehen kann](02-grundlagen.md#wo-schaden-entstehen-kann)). Ein Modell
  ohne Werkzeuge und ohne Netzwerkzugang kann höchstens falsche oder schädliche
  Antworten liefern.
- **Erzeugter Code wird geprüft, bevor er ausgeführt oder übernommen wird.** Das Beispiel
  mit den eingebauten Schwachstellen zeigt, dass unauffälliger Code nicht harmlos sein
  muss.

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
