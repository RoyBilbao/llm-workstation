# Architektur und Gesamtkonzept

Dieses Kapitel beschreibt die Architektur unabhängig von einer bestimmten
Hardware. Als **Host** wird das System bezeichnet, auf dem die LLM-Laufzeit
arbeitet. Das kann ein Mac mini ebenso sein wie ein PC mit oder ohne dedizierte
Grafikkarte.

Ausgangspunkt sind die
[Folgerungen aus den bestehenden Nutzungsformen](02-grundlagen.md#folgerungen-für-die-architektur):
Ein lokales Modell allein genügt nicht, auch die Reichweite der Werkzeuge muss begrenzt
werden.

## Architekturziele

Die Architektur soll lokale Inferenz, flexible Client-Nutzung und kontrollierte
Agentenausführung ermöglichen. Die Komponenten werden so getrennt, dass ein
Ausfall oder eine Fehlfunktion eines Agenten nicht automatisch zu einem
vollständigen Zugriff auf den Host führt.

## Logische Komponenten

| Komponente | Aufgabe | Geplanter Ort |
|---|---|---|
| LLM-Laufzeit | Modelle laden und Inferenz bereitstellen | Host |
| Modellablage | Lokale Modellgewichte und Metadaten | Interner Speicher; Archiv optional extern |
| Weboberfläche | Menschliche Interaktion | Host oder gesonderter Dienst |
| API | Definierte Kommunikation zwischen Komponenten | Host, nur gezielt erreichbar |
| Agent/Orchestrator | Aufgaben planen und Werkzeuge aufrufen | Linux-VM |
| Werkzeuge | Datei-, Git-, Shell- und Testfunktionen | Linux-VM |
| MCP-Server | Einzelne Werkzeuge und Datenquellen für den Agenten anbinden | Linux-VM |
| Wissensquelle (RAG) | Freigegebene Dokumente und Vektorindex für die Suche | Spätere Ausbaustufe |
| Arbeitsdaten | Explizit freigegebene Eingaben und Ergebnisse | Zunächst lokaler, begrenzter Arbeitsbereich |
| Client | Browser- und Administrationszugriff | Beliebiges unterstütztes Betriebssystem |

Die folgende Abbildung zeigt, wie diese Komponenten zusammenhängen. Sie verbindet den
[lokalen Chat im Netzwerk](02-grundlagen.md#typische-aufbauten) mit einem Agenten, der
nicht im Benutzerkonto, sondern in einer eigenen Linux-VM läuft. Die Wissensquelle für RAG
ist als spätere Ausbaustufe nicht dargestellt.

![Zielarchitektur: Chat auf dem Host, Agent in einer Linux-VM](img/arch-target.svg)

## Trennung von Inferenz und Aktion

Die Architektur trennt zwei Aufgaben:

1. **Inferenz:** Das LLM läuft als Dienst auf dem Host. Es verarbeitet Anfragen
   und liefert Antworten bzw. strukturierte Vorschläge.
2. **Aktion:** Ein Agent läuft in einer separaten Linux-VM. Er erhält nur die
   Werkzeuge und Datenzugriffe, die für eine Aufgabe ausdrücklich freigegeben
   wurden.

Die rechenintensive Inferenz erfolgt direkt auf dem Host, damit die Laufzeit die
vorhandene Hardwarebeschleunigung nativ nutzen kann. Die Agentenlogik benötigt
dagegen häufig eine Linux-Umgebung, weil viele Entwicklungs- und
Automatisierungswerkzeuge dort gut unterstützt werden. Die VM kann unabhängig vom
Modell aktualisiert, zurückgesetzt und mit eigenen Netzwerk- und Dateirechten
betrieben werden.

Diese Trennung reduziert die Auswirkungen einer fehlerhaften oder manipulierten
Agentenaktion. Sie schützt jedoch nicht automatisch vor allen Risiken: Auch die
API, die Datenübergabe, die VM-Konfiguration und die freigegebenen Werkzeuge
müssen abgesichert werden.

## Datenfluss

### Chat ohne Werkzeuge

1. Ein Benutzer stellt über die Weboberfläche eine Anfrage.
2. Die Weboberfläche übermittelt sie an die API der LLM-Laufzeit.
3. Das LLM erzeugt eine Antwort, die Weboberfläche zeigt sie an.

### Agentenaufgabe

1. Ein Benutzer übergibt dem Agenten in der Linux-VM eine Aufgabe.
2. Der Agent sendet die erforderlichen Eingaben über die definierte Schnittstelle
   an das LLM.
3. Das LLM liefert eine Antwort oder einen strukturierten Handlungsvorschlag an
   den Agenten zurück.
4. Die Werkzeug- und Berechtigungsschicht prüft die angeforderte Aktion.
5. Bei Bedarf wird eine menschliche Freigabe eingeholt.
6. Nur die erlaubte Aktion wird in der VM ausgeführt.
7. Das Ergebnis geht an den Agenten. Dieser fragt das LLM bei Bedarf erneut an.
8. Ergebnis und Protokoll werden dem Benutzer bereitgestellt.

Über welche Oberfläche Agentenaufgaben gestartet werden, ist noch offen.

## Vertrauenszonen

Die Architektur unterscheidet mindestens folgende Zonen:

| Zone | Inhalt |
|---|---|
| Host-Zone | Betriebssystem, Systemverwaltung und LLM-Laufzeit |
| Interaktionszone | Weboberfläche und API-Zugriff |
| Agentenzone | Linux-VM mit Agenten, Werkzeugen und MCP-Servern |
| Datenzone | Explizit freigegebene Arbeitsdaten, später auch Dokumente und Vektorindex für RAG |
| Externe Zone | Clients und optionale externe Speicherquellen |

Die Übergänge zwischen den Zonen werden dokumentiert und technisch beschränkt. Die
zugehörigen Regeln beschreibt das
[Sicherheitskonzept](04-sicherheitskonzept.md).

## LLM-Laufzeit und Modelle

Die Laufzeit wird je Plattform anhand folgender Kriterien ausgewählt:

- Unterstützung der vorhandenen Hardware;
- Modellkompatibilität;
- [offener Quellcode](04-sicherheitskonzept.md#offener-quellcode-und-herkunft);
- Speicherverwaltung;
- API-Verfügbarkeit;
- Bedienbarkeit;
- Update- und Wartungsmodell;
- nachvollziehbare Konfiguration;
- Möglichkeit, den Netzwerkzugriff auf das erforderliche Minimum zu beschränken.

Das Kriterium offener Quellcode gilt für jede Schicht, die Prompts und Antworten sieht.
Bringt eine Anwendung die Laufzeit selbst mit, zählt deshalb auch die Anwendung. Ein
Beispiel ist LM Studio: Die mitgelieferte MLX-Laufzeit steht unter der MIT-Lizenz
[[LMStudio-MLX]](90-anhang.md#quellenverzeichnis), die Anwendung selbst ist nicht quelloffen. Ihre Nutzungsbedingungen
bezeichnen den Quellcode als Geschäftsgeheimnis und untersagen, ihn zu rekonstruieren
[[LMStudio-AGB]](90-anhang.md#quellenverzeichnis). Laut Hersteller verlassen Eingaben an lokale Modelle das Gerät nicht.
Verbindungen ins Internet gibt es für Modellsuche, Downloads, neue Laufzeiten und Updates
[[LMStudio-Offline]](90-anhang.md#quellenverzeichnis). Nachprüfen lässt sich das nur am Netzwerkverkehr, nicht am
Quellcode.

Ollama ist quelloffen [[Ollama-Lizenz]](90-anhang.md#quellenverzeichnis) und bringt auf dem Mac sowohl llama.cpp als auch
MLX mit [[Ollama-MLX]](90-anhang.md#quellenverzeichnis) [[Ollama-GGUF]](90-anhang.md#quellenverzeichnis). MLX lässt sich damit erproben, ohne die Anwendung zu
wechseln (siehe [GGUF und MLX](02-grundlagen.md#gguf-und-mlx)).

Modelle werden nach Einsatzzweck und Ressourcenbedarf ausgewählt. Der interne
Speicher ist zunächst der Ablageort für aktive Modelle. Ein externes Laufwerk ist
keine Voraussetzung der ersten Ausbaustufe.

## Weboberfläche

Eine Weboberfläche ermöglicht die Nutzung vom Client aus, ohne dort ein lokales
Modell installieren zu müssen. Open WebUI wird als Kandidat betrachtet. Zu prüfen
sind:

- Authentifizierung und Benutzerverwaltung;
- Verbindung zur LLM-Laufzeit;
- Netzwerkbindung;
- API-Schlüssel und Geheimnisverwaltung;
- Updateverfahren;
- Protokollierung;
- Rechte der Webanwendung.

Die Weboberfläche ist nicht mit der Agenten-Sandbox gleichzusetzen. Eine
Chat-Oberfläche darf nicht automatisch weitreichende Werkzeuge erhalten. Bei
Open WebUI ist das besonders wichtig: Dort führen sogenannte Tools und Functions
beliebigen Python-Code mit den Rechten des Serverprozesses aus [[OpenWebUI]](90-anhang.md#quellenverzeichnis). Sie
gehören deshalb nicht in die erste Ausbaustufe, weil sie die Trennung von Inferenz
und Aktion umgehen würden.

## Wissensquellen und MCP

[RAG](02-grundlagen.md#retrieval-augmented-generation) und
[MCP](02-grundlagen.md#model-context-protocol) erweitern, worauf ein Modell zugreifen
kann. Sie werden deshalb schrittweise eingeführt.

**RAG** ist eine spätere Ausbaustufe. Es folgt erst, wenn Laufzeit, Weboberfläche und
Rechtekonzept geprüft sind. Dafür gilt:

- Durchsucht werden nur ausdrücklich freigegebene Dokumente, keine ganzen
  Benutzerverzeichnisse oder Archive.
- Embedding-Modell und Vektorindex laufen lokal.
- Welche Komponente die Suche übernimmt, wird vor der Einführung entschieden.

Die Weboberfläche kann dabei vorgreifen: Open WebUI zerlegt hochgeladene Dateien
standardmäßig in Abschnitte und gibt dem Modell nur die passenden Stellen
[[OpenWebUI-Wissen]](90-anhang.md#quellenverzeichnis). Einzelne Dateien in einem Chat sind in der ersten Ausbaustufe
zulässig, wenn der Benutzer sie bewusst hochlädt. Dauerhafte Wissenssammlungen gehören
zur späteren Ausbaustufe.

**MCP** wird nur in der Linux-VM eingesetzt. Dort laufen sowohl der Agent als
MCP-Client als auch die lokalen MCP-Server. Jeder Server wird einzeln freigegeben.
Open WebUI kann ebenfalls MCP-Server anbinden [[OpenWebUI-MCP]](90-anhang.md#quellenverzeichnis). Das bleibt
ausgeschaltet, weil die Chat-Oberfläche sonst an der VM vorbei Werkzeuge erhielte.

Die zugehörigen Regeln stehen im
[Sicherheitskonzept](04-sicherheitskonzept.md#regeln-für-mcp-server).

## Arbeitsbereich

Für die erste Ausbaustufe wird ein eigener Arbeitsbereich angelegt. Er enthält
getrennte Bereiche für Eingaben, temporäre Verarbeitung, Ergebnisse und
Protokolle. Ein möglicher Aufbau:

```text
ai-workspace/
├── inbox/
├── working/
├── output/
└── logs/
```

Speicherort, genaue Struktur und Rechte werden in der jeweiligen Umsetzung
festgelegt.

## Client-Unabhängigkeit

Der Client ist kein festgelegter Bestandteil der Serverarchitektur und benötigt
keine lokale Modellinstallation. Für die normale Nutzung genügt grundsätzlich ein
aktueller Browser und eine Netzwerkverbindung zum freigegebenen Dienst. Für die
Administration kann ein SSH-Client verwendet werden. Beispiele für geeignete
Client-Systeme sind Windows, macOS und Linux.

## Anwendungsfälle

### Softwareentwicklung

- Analyse eines freigegebenen Git-Repositories;
- Erklärung und Überarbeitung von Code;
- Erstellung von Tests und deren Ausführung in der Linux-VM;
- Vorschläge für Änderungen;
- nachvollziehbare Ergebnis- und Änderungsprotokolle.

### Dateiverarbeitung

- Analyse bereitgestellter Dateien;
- Klassifikation und Metadatenextraktion;
- Vorschläge für Dateinamen und Ordnerstrukturen;
- Erstellung von Berichten;
- kontrollierte Umbenennung und Verschiebung nach Freigabe.

Persönliche Archive und Originaldaten bleiben in der ersten Ausbaustufe
ausgeschlossen.
