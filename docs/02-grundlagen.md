# Grundlagen

Dieses Kapitel führt die Begriffe ein, die für Architektur, Sicherheitsbewertung
und Leistungsvergleich benötigt werden.

## Sprachmodelle

### Was ist ein LLM?

Ein Large Language Model (LLM), auf Deutsch großes Sprachmodell, ist ein
maschinelles Lernmodell, das auf großen Datenmengen trainiert wurde und auf Basis
einer Eingabe eine passende Ausgabe erzeugt. Typische Aufgaben sind
Textverständnis, Zusammenfassung, Übersetzung, Klassifikation, Programmierhilfe
und Codegenerierung.

Ein LLM ist zunächst ein Modell zur Verarbeitung und Erzeugung von Informationen.
Es besitzt nicht automatisch Zugriff auf Dateien, Netzwerkressourcen oder
Betriebssystemfunktionen. Solche Fähigkeiten entstehen erst, wenn eine umgebende
Anwendung entsprechende Schnittstellen oder Werkzeuge bereitstellt.

### Parameter und Token

Die **Parameter** (auch Gewichte) sind die im Training gelernten Zahlenwerte
eines Modells. Ihre Anzahl wird meist in Milliarden angegeben, englisch abgekürzt
mit „B“. Ein 8B-Modell besitzt also rund acht Milliarden Parameter.

Ein **Token** ist die kleinste Texteinheit, die das Modell verarbeitet. Es kann
ein Wort, ein Wortteil oder ein Satzzeichen sein. Ein LLM erzeugt seine Ausgabe
Token für Token.

### Inferenz und Modelllaufzeit

Als Inferenz wird die Anwendung eines trainierten Modells auf eine konkrete
Eingabe bezeichnet. Eine Modelllaufzeit lädt das Modell, verwaltet dessen
Ressourcen und stellt eine Schnittstelle bereit, über die Eingaben übermittelt
und Ausgaben abgerufen werden können. Beispiele sind Ollama, llama.cpp und
MLX-basierte Lösungen.

Die Inferenz besteht aus zwei Phasen:

1. **Prompt-Verarbeitung:** Das Modell liest die gesamte Eingabe. Diese Phase
   lässt sich gut parallelisieren und hängt vor allem von der Rechenleistung ab.
2. **Generierung:** Das Modell erzeugt die Ausgabe Token für Token. Diese Phase
   wird bei einzelnen Anfragen meist durch die Speicherbandbreite begrenzt.

## Speicherbedarf und Leistung

### Quantisierung

Bei der Quantisierung werden die Gewichte mit geringerer Genauigkeit gespeichert,
zum Beispiel mit 4 statt 16 Bit. Das senkt den Speicherbedarf und beschleunigt
meist die Generierung. Der Preis ist ein möglicher Qualitätsverlust, der bei
starker Quantisierung zunimmt und vom Modell abhängt.

Der Speicherbedarf der Gewichte lässt sich überschlagen:

```text
Speicherbedarf in GB ≈ Parameter in Milliarden × Bit pro Gewicht / 8
```

| Modellgröße | 16 Bit | 8 Bit | 4 Bit |
|---|---|---|---|
| 8B | ca. 16 GB | ca. 8 GB | ca. 4 GB |
| 32B | ca. 64 GB | ca. 32 GB | ca. 16 GB |
| 70B | ca. 140 GB | ca. 70 GB | ca. 35 GB |

Die Werte sind rechnerische Näherungen. Reale Modelldateien sind häufig etwas
größer, weil Quantisierungsformate Zusatzdaten speichern und einzelne Teile des
Modells genauer ablegen. Hinzu kommt der Speicher für den Kontext.

### Kontext und KV-Cache

Das **Kontextfenster** gibt an, wie viele Token ein Modell gleichzeitig
berücksichtigen kann. Dazu zählen Eingabe, Gesprächsverlauf und Ausgabe.

Damit bereits verarbeitete Token nicht bei jedem Schritt neu berechnet werden
müssen, speichert die Laufzeit Zwischenergebnisse im **KV-Cache** (Key-Value-Cache).
Er wächst üblicherweise mit der Kontextlänge und der Zahl gleichzeitiger Anfragen.
Ein Modell, dessen Gewichte gerade noch in den Speicher passen, kann deshalb bei
langen Kontexten trotzdem scheitern oder stark langsamer werden.

### Speicherbandbreite

Für jedes erzeugte Token müssen die aktiven Gewichte aus dem Speicher gelesen
werden. Daraus ergibt sich eine grobe Obergrenze für eine einzelne Anfrage:

```text
Token pro Sekunde ≲ Speicherbandbreite in GB/s / gelesene Gewichte pro Token in GB
```

Ein Rechenbeispiel: Bei 200 GB/s und 20 GB aktiven Gewichten sind höchstens etwa
10 Token pro Sekunde zu erwarten. Reale Werte liegen darunter. Verfahren wie
spekulatives Decoding können diese einfache Abschätzung durchbrechen.

Bei **Mixture-of-Experts-Modellen** (MoE) wird je Token nur ein Teil der Gewichte
verwendet. Sie können deshalb schneller sein, als ihre Gesamtgröße vermuten lässt.
Im Speicher liegen müssen in der Regel trotzdem alle Gewichte.

### Unified Memory und VRAM

| Merkmal | Unified Memory | Dedizierter Grafikspeicher (VRAM) |
|---|---|---|
| Aufbau | CPU und GPU nutzen denselben Speicher | Eigener Speicher auf der Grafikkarte |
| Kapazität | Wird mit Betriebssystem und Anwendungen geteilt | Steht weitgehend der GPU zur Verfügung |
| Typische Stärke | Platz für größere Modelle | Hohe Bandbreite und Rechenleistung |
| Typische Grenze | Geringere Bandbreite als bei schnellen Grafikkarten | Modellgröße durch VRAM begrenzt |

Passt ein Modell nicht in den VRAM, können Teile in den Arbeitsspeicher
ausgelagert werden. Das verringert die Geschwindigkeit meist deutlich. Auch bei
Unified Memory steht nicht der gesamte Speicher für Modelle bereit, weil das
Betriebssystem, weitere Dienste und gegebenenfalls eine VM ihren Anteil benötigen.

## Agenten

### Was ist ein Agent?

Ein KI-Agent ist eine Anwendung, die ein Modell zur Planung oder
Entscheidungsunterstützung nutzt und zusätzlich Werkzeuge ausführen kann.
Werkzeuge können beispielsweise Dateizugriffe, Suchfunktionen, Git-Kommandos,
Skripte oder Testläufe sein.

Ein Agent besteht daher nicht nur aus dem LLM. Zur Agentenarchitektur in dieser
Arbeit gehören mindestens:

- ein Modellzugang;
- eine Steuerungs- bzw. Orchestrierungskomponente;
- eine Auswahl verfügbarer Werkzeuge;
- eine Berechtigungsprüfung;
- eine Ausführungsumgebung;
- eine Protokollierung der Aktionen.

Die Bereitstellung eines Werkzeugs bedeutet nicht, dass jede vom Modell
vorgeschlagene Aktion ausgeführt werden darf. Die Anwendung muss die Aktion
unabhängig prüfen und gegebenenfalls eine menschliche Freigabe verlangen.

### Unterschied zwischen LLM und Agent

| Eigenschaft | LLM allein | Agent mit Werkzeugen |
|---|---|---|
| Text erzeugen | Ja | Über das angebundene LLM |
| Inhalte analysieren | Ja, soweit sie als Eingabe bereitgestellt werden | Ja |
| Dateien selbstständig lesen | Nicht ohne bereitgestellte Schnittstelle | Möglich, wenn ein Dateiwerkzeug freigegeben ist |
| Dateien verändern | Nicht ohne bereitgestellte Schnittstelle | Möglich, wenn ein Schreibwerkzeug freigegeben ist |
| Shell-Befehle ausführen | Nicht allein | Möglich, wenn ein entsprechendes Werkzeug vorhanden ist |
| Berechtigungen erzwingen | Nicht Aufgabe des Modells | Muss durch umgebende Software und Betriebssystem erfolgen |

### Prompt Injection und Vertrauensgrenzen

Prompt Injection bezeichnet den Versuch, ein Modell durch speziell formulierte
Inhalte zu unerwünschten Ausgaben oder Aktionen zu verleiten. Solche Inhalte
können beispielsweise in Dokumenten, Webseiten, Quellcode oder E-Mails stehen.

Ein Systemprompt ist keine Zugriffskontrolle. Sicherheitsentscheidungen müssen
deshalb außerhalb des Modells durch Berechtigungsprüfungen, erlaubte Werkzeuge,
Pfadprüfungen, Netzwerkregeln und Freigabeprozesse durchgesetzt werden.

## Isolationstechnologien

### Sandbox

Eine Sandbox ist eine technische Ausführungsumgebung, die Programme oder Prozesse
auf bestimmte Ressourcen und Aktionen beschränkt. Dazu können Dateisystemzugriffe,
Netzwerkverbindungen, Gerätezugriffe und Prozessrechte gehören.

Der Begriff bezeichnet keine einzelne Technologie. Die tatsächliche Schutzwirkung
hängt davon ab, welche Ressourcen freigegeben sind und ob die Isolationsgrenze
korrekt umgesetzt wurde. Eine Sandbox sollte nach dem Prinzip der geringsten
Rechte gestaltet werden: Ein Prozess erhält nur die Rechte, die er für seine
konkrete Aufgabe benötigt.

### Container

Ein Container bündelt eine Anwendung mit ihren Laufzeitabhängigkeiten und isoliert
bestimmte Aspekte ihrer Ausführung. Container teilen sich in der Regel den Kernel
des zugrunde liegenden Betriebssystems. Sie sind deshalb nicht mit einer
vollständig eigenständigen virtuellen Maschine gleichzusetzen.

Container können für reproduzierbare Anwendungen und begrenzte
Ausführungsumgebungen nützlich sein. Ihre Sicherheitswirkung hängt unter anderem
von Benutzerrechten, Capabilities, Mounts, Netzwerkregeln und der
Container-Laufzeit ab.

Auf macOS und Windows laufen Linux-Container üblicherweise innerhalb einer
Linux-VM. Freigegebene Host-Verzeichnisse und Schnittstellen müssen daher
besonders sorgfältig konfiguriert werden.

### Virtuelle Maschine

Eine virtuelle Maschine (VM) stellt einen eigenständigen virtuellen Computer mit
einem eigenen Gastbetriebssystem bereit. Sie bildet eine zusätzliche
Isolationsgrenze gegenüber Prozessen, die direkt auf dem Host laufen, ist jedoch
keine absolute Sicherheitsgarantie. Risiken können unter anderem durch gemeinsam
genutzte Ordner, Netzwerkfreigaben, Zwischenablagen, Geräteweitergabe,
Fehlkonfigurationen oder Schwachstellen der Virtualisierungssoftware entstehen.
