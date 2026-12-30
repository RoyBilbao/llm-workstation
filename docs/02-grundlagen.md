# Grundlagen

Dieses Kapitel führt die Begriffe ein, die für Architektur, Sicherheitsbewertung
und Leistungsvergleich benötigt werden. Am Ende steht ein Überblick darüber, wie KI
heute genutzt wird und welche Daten die jeweiligen Werkzeuge erreichen können.

## Sprachmodelle

### Was ist ein LLM?

Ein Large Language Model (LLM), auf Deutsch großes Sprachmodell, ist ein
maschinelles Lernmodell, das auf großen Datenmengen trainiert wurde und auf Basis
einer Eingabe eine passende Ausgabe erzeugt [[Zhao26]](90-anhang.md#quellenverzeichnis). Typische Aufgaben sind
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
ein Wort, ein Wortteil oder ein Satzzeichen sein. Vor der Verarbeitung wird der Text
in eine Folge solcher Token zerlegt [[Zhao26]](90-anhang.md#quellenverzeichnis). Ein LLM erzeugt seine Ausgabe Token für
Token.

### Inferenz und Modelllaufzeit

Als Inferenz wird die Anwendung eines trainierten Modells auf eine konkrete
Eingabe bezeichnet. Eine Modelllaufzeit lädt das Modell, verwaltet dessen
Ressourcen und stellt eine Schnittstelle bereit, über die Eingaben übermittelt
und Ausgaben abgerufen werden können. Beispiele sind Ollama, llama.cpp und
MLX-basierte Lösungen.

Die Inferenz besteht aus zwei Phasen [[Yuan24]](90-anhang.md#quellenverzeichnis) [[Wang25]](90-anhang.md#quellenverzeichnis):

1. **Prompt-Verarbeitung:** Das Modell liest die gesamte Eingabe. Diese Phase
   lässt sich gut parallelisieren und hängt vor allem von der Rechenleistung ab.
2. **Generierung:** Das Modell erzeugt die Ausgabe Token für Token. Diese Phase
   wird bei einzelnen Anfragen meist durch die Speicherbandbreite begrenzt.

Die Zuordnung ist nicht starr: Bei sehr kurzen Eingaben kann auch die
Prompt-Verarbeitung durch die Speicherbandbreite begrenzt sein [[Yuan24]](90-anhang.md#quellenverzeichnis).

### Von der Eingabe zur Antwort

Ein trainiertes Modell ist zunächst nur eine große Datei voller Zahlen, ergänzt um
Angaben zu seinem Aufbau und seinem Wortschatz. Erst die Modelllaufzeit rechnet mit
diesen Zahlen. Der folgende Ablauf zeigt, was bei der Frage „Was ist die Hauptstadt von
Frankreich?“ geschieht:

1. **Anfrage senden:** Eine Anwendung, zum Beispiel ein Chatfenster, schickt den Text an
   die Laufzeit.
2. **Modell laden:** Liegt das Modell noch nicht im Arbeitsspeicher, liest die Laufzeit
   es vom Datenträger ein.
3. **Text zerlegen:** Die Laufzeit zerlegt die Frage in Token und ersetzt jedes durch
   eine Nummer, denn das Modell rechnet nur mit Zahlen.
4. **Rechnen:** Die Nummern werden mit den Gewichten verrechnet. Das Ergebnis ist eine
   Wahrscheinlichkeit für jedes mögliche nächste Token.
5. **Token auswählen:** Die Laufzeit wählt ein Token aus und hängt es an den bisherigen
   Text an. Je nach Einstellung ist das immer das wahrscheinlichste oder eine
   Zufallsauswahl, bei der wahrscheinliche Token bevorzugt werden [[Zhao26]](90-anhang.md#quellenverzeichnis)
   (siehe [Auswahl des nächsten Tokens](#auswahl-des-nächsten-tokens)).
6. **Wiederholen:** Die Schritte 4 und 5 laufen erneut ab, bis das Modell ein
   Ende-Zeichen liefert oder eine Längengrenze erreicht ist.
7. **Antwort ausgeben:** Die Nummern werden wieder in Text umgewandelt. Das geschieht
   meist schon während der Generierung. Deshalb erscheint die Antwort im Chat nach und
   nach.

Nach Schritt 4 könnte das Ergebnis vereinfacht so aussehen. Die Werte sind erfunden:

| Mögliches nächstes Token | Wahrscheinlichkeit |
|---|---|
| Paris | 92 % |
| Die | 5 % |
| Frankreich | 1 % |
| Alle übrigen zusammen | 2 % |

Das Modell schlägt die Antwort also nicht in einer Datenbank nach. Es berechnet, welche
Fortsetzung nach seinem Training am wahrscheinlichsten ist. Deshalb kann eine Antwort
überzeugend klingen und trotzdem falsch sein.

### Auswahl des nächsten Tokens

Schritt 4 liefert bei gleicher Eingabe im Prinzip immer dieselben Wahrscheinlichkeiten.
Ob auch dieselbe Antwort entsteht, entscheidet Schritt 5. Dafür gibt es zwei
Grundverfahren [[Zhao26]](90-anhang.md#quellenverzeichnis):

- **Greedy:** Die Laufzeit nimmt immer das wahrscheinlichste Token, im Beispiel also
  „Paris“. Gleiche Eingaben führen dann im Prinzip zu gleichen Antworten.
- **Sampling:** Die Laufzeit zieht ein Token zufällig, gewichtet nach den
  Wahrscheinlichkeiten. Im Beispiel kommt meist „Paris“, gelegentlich aber auch „Die“.
  Weil jedes gewählte Token in die folgenden Schritte eingeht, können zwei Antworten
  danach ganz unterschiedlich weiterlaufen.

Zwei Einstellungen steuern das Sampling:

- **Temperatur:** Sie verändert die Verteilung vor dem Ziehen. Eine niedrige Temperatur
  verstärkt die Unterschiede, sodass wahrscheinliche Token noch häufiger gewählt werden.
  Bei einer Temperatur nahe 0 entspricht das Sampling dem Greedy-Verfahren. Eine hohe
  Temperatur gleicht die Wahrscheinlichkeiten an, die Antworten werden vielfältiger, aber
  auch fehleranfälliger [[Zhao26]](90-anhang.md#quellenverzeichnis). Ollama verwendet standardmäßig
  eine Temperatur von 0,8 [[Ollama-Modelfile]](90-anhang.md#quellenverzeichnis).
- **Seed:** Der Zufall beim Ziehen stammt aus einem Zufallsgenerator. Der Seed ist dessen
  Startwert. Mit einem festen Seed zieht der Generator jedes Mal dieselbe Folge von
  Zufallszahlen. Laut Ollama erzeugt ein festgelegter Seed für denselben Prompt denselben
  Text [[Ollama-Modelfile]](90-anhang.md#quellenverzeichnis).

Weitere Verfahren wie Top-k oder Top-p schließen sehr unwahrscheinliche Token von
vornherein aus [[Zhao26]](90-anhang.md#quellenverzeichnis). Chat-Anwendungen nutzen meist Sampling, weil
die Antworten dann natürlicher wirken. Deshalb liefert dieselbe Frage oft
unterschiedlich formulierte Antworten.

Auch Greedy-Auswahl und fester Seed garantieren keine völlig gleichen Ergebnisse.
Gleitkommazahlen werden gerundet, deshalb hängt das Ergebnis einer Summe von der
Reihenfolge der Additionen ab. Ein Server, der mehrere Anfragen gemeinsam verarbeitet,
rechnet je nach Anzahl dieser Anfragen in anderer Reihenfolge. Das Ergebnis einer Anfrage
hängt dann von der Auslastung des Servers ab [[He25]](90-anhang.md#quellenverzeichnis). Liegen zwei Token
fast gleichauf, kann eine winzige Abweichung die Auswahl kippen. Auch eine andere Version
der Laufzeit, eine andere Quantisierung oder andere Hardware kann die Ausgabe verändern.

### Warum das Modell im Arbeitsspeicher liegt

Auf dem Datenträger, etwa einer SSD, bleibt das Modell dauerhaft gespeichert. Zum Rechnen
ist dieser aber zu langsam, weil die Gewichte für jedes einzelne Token erneut gelesen
werden müssen. Deshalb werden sie vorher in den viel schnelleren Arbeitsspeicher (RAM)
kopiert, bei einer dedizierten Grafikkarte in deren eigenen Speicher (VRAM).

Ein Rechenbeispiel mit einem Modell von 5 GB und angenommenen Geschwindigkeiten:

| Speicher | Angenommene Geschwindigkeit | Gewichte einmal lesen |
|---|---|---|
| SSD | 5 GB/s | 1 Sekunde |
| Arbeitsspeicher | 100 GB/s | 0,05 Sekunden |

Von der SSD wäre damit höchstens ein Token pro Sekunde möglich, aus dem Arbeitsspeicher
höchstens 20. Daraus folgt:

- **Einmal laden, oft nutzen:** Das Laden kostet nur beim ersten Mal Zeit. Solange das
  Modell im Arbeitsspeicher bleibt, entfällt sie bei weiteren Fragen.
- **Belegter Speicher:** Ein geladenes Modell belegt seinen Platz auch dann, wenn gerade
  niemand fragt. Laufzeiten können es deshalb nach einer Wartezeit wieder entladen.
- **Begrenzte Größe:** Das Modell muss zusammen mit Betriebssystem und anderen Programmen
  in den Speicher passen.
- **Kein Verlust:** Beim Entladen oder Ausschalten wird nur die Kopie im Arbeitsspeicher
  entfernt. Die Datei auf dem Datenträger bleibt unverändert.

### Warum die Laufzeit als Server arbeitet

Ein **Server** ist hier kein Gerät, sondern ein Programm, das im Hintergrund auf Anfragen
wartet und sie beantwortet. Das anfragende Programm heißt **Client**. Beide können auf
demselben Rechner laufen.

Es ginge auch ohne Server: Ein Programm lädt das Modell, beantwortet eine Frage und
beendet sich. Dann müsste das Modell aber bei jedem Start neu geladen werden. Ein Server
hält es im Arbeitsspeicher bereit, und mehrere Anwendungen können dasselbe geladene
Modell nutzen. Wird der Zugriff im Netzwerk freigegeben, kann die Anwendung auch auf
einem anderen Gerät laufen als das Modell.

### Wozu dient Ollama?

Ollama ist eine solche Modelllaufzeit und arbeitet als Server. Es führt die beschriebenen
Schritte vom Laden des Modells bis zur Ausgabe des Textes aus. Im Einzelnen übernimmt es
vier Aufgaben:

- **Modelle verwalten:** herunterladen, auflisten und löschen;
- **Modelle ausführen:** in den Arbeits- oder Grafikspeicher laden, dort berechnen und
  nach einer Wartezeit wieder entladen, standardmäßig nach fünf Minuten [[Ollama-FAQ]](90-anhang.md#quellenverzeichnis);
- **Schnittstelle bereitstellen:** Andere Programme senden ihre Anfragen an eine
  lokale HTTP-API, in der Voreinstellung unter `http://localhost:11434/api`. Zusätzlich
  gibt es Schnittstellen, die mit denen von OpenAI und Anthropic kompatibel sind
  [[Ollama-API]](90-anhang.md#quellenverzeichnis);
- **Werkzeugaufrufe weiterreichen:** Ollama übergibt dem Modell die Beschreibung
  verfügbarer Werkzeuge und liefert dessen Aufrufwünsche an das anfragende Programm
  zurück [[Ollama-Tools]](90-anhang.md#quellenverzeichnis).

Ollama ist damit weder das Modell noch der Agent, sondern der Dienst dazwischen:

| Baustein | Aufgabe | Beispiele |
|---|---|---|
| Anwendung | Anfragen stellen, Ergebnisse anzeigen oder Aktionen ausführen | Open WebUI, Agent, eigenes Skript |
| Laufzeit | Modell laden, berechnen und über eine API bereitstellen | Ollama, llama.cpp |
| Modell | Aus der Eingabe eine Ausgabe erzeugen | Llama, Mixtral |

Durch diese Trennung lassen sich die Bausteine einzeln austauschen. Eine Anwendung kann
mit einem anderen Modell arbeiten, ohne selbst verändert zu werden. Nicht jedes Modell
beherrscht allerdings Werkzeugaufrufe.

### Was zu einem Modell gehört

Die Gewichte sind der größte Teil eines Modells, reichen aber allein nicht aus. Ohne
weitere Angaben wäre unklar, wie mit den Zahlen zu rechnen ist:

| Bestandteil | Wozu er benötigt wird |
|---|---|
| Gewichte | Im Training gelernte Zahlenwerte |
| Architektur | Legt fest, in welcher Reihenfolge und mit welchen Formeln gerechnet wird, zum Beispiel die Zahl der Schichten |
| Tokenizer | Ordnet jedem Textteil eine Nummer zu; mit einem falschen Tokenizer entsteht Unsinn |
| Chat-Vorlage | Kennzeichnet Frage und Antwort so, wie das Modell es im Training gelernt hat |

Bei frei verfügbaren Modellen werden diese Angaben normalerweise mitgeliefert. Das
Dateiformat GGUF, das unter anderem llama.cpp verwendet, fasst sie in einer einzigen
Datei zusammen [[GGUF]](90-anhang.md#quellenverzeichnis). Die Datei nennt allerdings nur den Namen und die Kennzahlen der
Architektur. Die zugehörigen Rechenschritte muss die Laufzeit selbst beherrschen.
Deshalb kann eine Laufzeit nicht jedes beliebige Modell ausführen.

### Lässt sich eine Laufzeit selbst schreiben?

Ja. Wer Gewichte, Architektur und Tokenizer kennt, kann die Schritte aus
[Von der Eingabe zur Antwort](#von-der-eingabe-zur-antwort) selbst programmieren. Ein
einfacher Rechenkern muss:

1. die Datei einlesen und die Gewichte in den Arbeitsspeicher laden;
2. den Text in Token-Nummern umwandeln;
3. die Nummern mit den Gewichten verrechnen, größtenteils durch Multiplikation großer
   Zahlentabellen (Matrizen);
4. das nächste Token auswählen;
5. die Schritte 3 und 4 wiederholen und die Nummern in Text zurückwandeln.

Wie überschaubar das Prinzip ist, zeigt das Projekt llama2.c: Es führt Modelle mit der
Architektur von Llama 2 mit einer einzigen C-Datei von rund 700 Zeilen aus
[[Llama2-C]](90-anhang.md#quellenverzeichnis).

Aufwendig wird es, wenn die Laufzeit schnell und vielseitig sein soll:

| Anforderung | Zusätzlicher Aufwand |
|---|---|
| Geschwindigkeit | Angepasster Code für GPU und Prozessor, KV-Cache |
| Größere Modelle | Quantisierung und sparsame Speicherverwaltung |
| Viele Modelle | Eigene Rechenschritte für jede neue Architektur |
| Nutzung durch andere Programme | Server, API, Modellverwaltung und gleichzeitige Anfragen |

Eine eigene Laufzeit eignet sich deshalb gut, um die Funktionsweise zu verstehen. Für den
Betrieb verwendet diese Arbeit eine vorhandene Laufzeit.

## Speicherbedarf und Leistung

### Quantisierung

Bei der Quantisierung werden die Gewichte mit geringerer Genauigkeit gespeichert,
zum Beispiel mit 4 statt 16 Bit. Das senkt den Speicherbedarf und beschleunigt
meist die Generierung. In einer Messreihe von llama.cpp mit Llama 3.1 8B stieg die
Generierung von rund 29 Token/s bei 16 Bit auf rund 72 Token/s im 4-Bit-Format
Q4_K_M [[Llama-Quantize]](90-anhang.md#quellenverzeichnis).

Der Preis ist ein möglicher Qualitätsverlust, der bei starker Quantisierung zunimmt
und vom Modell abhängt. Eine Untersuchung an Llama 3.1 8B Instruct fand bei
4 Bit nur geringe Einbußen, die größten dagegen bei der stärksten geprüften
3-Bit-Variante [[Kurt26]](90-anhang.md#quellenverzeichnis).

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
Modells genauer ablegen [[Kurt26]](90-anhang.md#quellenverzeichnis). Im verbreiteten Format Q4_K_M belegt Llama 3.1 mit
8B beispielsweise 4,9 GB statt der berechneten 4 GB, mit 70B sind es 43,1 GB statt
35 GB [[Llama-Quantize]](90-anhang.md#quellenverzeichnis). Hinzu kommt der Speicher für den Kontext.

### Kontext und KV-Cache

Das **Kontextfenster** gibt an, wie viele Token ein Modell gleichzeitig
berücksichtigen kann. Dazu zählen Eingabe, Gesprächsverlauf und Ausgabe.

Damit bereits verarbeitete Token nicht bei jedem Schritt neu berechnet werden
müssen, speichert die Laufzeit Zwischenergebnisse im **KV-Cache** (Key-Value-Cache).
Er wächst üblicherweise mit der Kontextlänge und der Zahl gleichzeitiger Anfragen
[[Yuan24]](90-anhang.md#quellenverzeichnis) [[Ollama-FAQ]](90-anhang.md#quellenverzeichnis). Bei einem älteren Modell mit 13B (OPT) sind es rund 800 KB je
Token, bei 2048 Token also bis zu 1,6 GB für eine einzige Anfrage [[Kwon23]](90-anhang.md#quellenverzeichnis).
Ein Modell, dessen Gewichte gerade noch in den Speicher passen, kann deshalb bei
langen Kontexten trotzdem scheitern oder stark langsamer werden.

### Speicherbandbreite

Für jedes erzeugte Token müssen die aktiven Gewichte aus dem Speicher gelesen
werden. Ist die Generierung durch die Speicherbandbreite begrenzt [[Yuan24]](90-anhang.md#quellenverzeichnis), lässt
sich daraus eine grobe Obergrenze für eine einzelne Anfrage ableiten:

```text
Token pro Sekunde ≤ Speicherbandbreite in GB/s / gelesene Gewichte pro Token in GB
```

Ein Rechenbeispiel: Bei 200 GB/s und 20 GB aktiven Gewichten sind höchstens etwa
10 Token pro Sekunde zu erwarten. Reale Werte liegen darunter. Verfahren wie
spekulatives Decoding können diese einfache Abschätzung durchbrechen: Ein kleineres
Modell schlägt mehrere Token vor, die das große Modell gemeinsam prüft
[[Leviathan23]](90-anhang.md#quellenverzeichnis).

Bei **Mixture-of-Experts-Modellen** (MoE) wird je Token nur ein Teil der Gewichte
verwendet. Sie können deshalb schneller sein, als ihre Gesamtgröße vermuten lässt.
Im Speicher liegen müssen in der Regel trotzdem alle Gewichte. Mixtral 8x7B nutzt
zum Beispiel je Token 13 von insgesamt 47 Milliarden Parametern, der Speicherbedarf
richtet sich aber nach der Gesamtzahl [[Jiang24]](90-anhang.md#quellenverzeichnis).

### Unified Memory und VRAM

| Merkmal | Unified Memory | Dedizierter Grafikspeicher (VRAM) |
|---|---|---|
| Aufbau | CPU und GPU nutzen denselben Speicher | Eigener Speicher auf der Grafikkarte |
| Kapazität | Wird mit Betriebssystem und Anwendungen geteilt | Steht weitgehend der GPU zur Verfügung |
| Typische Stärke | Platz für größere Modelle | Hohe Bandbreite und Rechenleistung |
| Typische Grenze | Geringere Bandbreite als bei schnellen Grafikkarten | Modellgröße durch VRAM begrenzt |

Bei Apple Silicon greifen CPU und GPU direkt auf denselben Speicher zu. Daten müssen
dafür nicht zwischen getrennten Speichern kopiert werden [[MLX]](90-anhang.md#quellenverzeichnis).

Passt ein Modell nicht in den VRAM, können Teile in den Arbeitsspeicher
ausgelagert werden. Das verringert die Geschwindigkeit meist deutlich: In einem
Beispiel von llama.cpp erreichte ein 7B-Modell vollständig auf der GPU rund
132 Token/s, mit nur zehn Schichten auf der GPU rund 13 Token/s [[Llama-Bench]](90-anhang.md#quellenverzeichnis).

Auch bei Unified Memory steht nicht der gesamte Speicher für Modelle bereit, weil das
Betriebssystem, weitere Dienste und gegebenenfalls eine VM ihren Anteil benötigen.
Unter macOS gibt es außerdem einen Richtwert dafür, wie viel Speicher die GPU ohne
Leistungseinbußen belegen kann [[Apple-Metal]](90-anhang.md#quellenverzeichnis).

## Training und Anpassung

### Wie ein Sprachmodell trainiert wird

Beim Training werden die Parameter eines Modells schrittweise so verändert, dass
seine Vorhersagen besser werden. Das Modell erhält einen Textausschnitt, sagt das
nächste Token voraus und wird mit dem tatsächlichen Token verglichen. Aus der
Abweichung wird berechnet, in welche Richtung jeder Parameter angepasst werden muss.
Dieser Schritt wiederholt sich über sehr große Textmengen. Die Texte selbst werden
dabei nicht wie in einer Datenbank abgelegt, das Gelernte steckt in den Parametern.

Die Entwicklung heutiger Sprachmodelle besteht aus zwei Hauptphasen [[Llama3]](90-anhang.md#quellenverzeichnis):

1. **Vortraining (Pre-Training):** Das Modell lernt an großen Textmengen, das nächste
   Token vorherzusagen. Dabei nimmt es Sprachstruktur und Wissen aus den Texten auf.
   Das Ergebnis heißt Basismodell. Es setzt Texte fort, folgt aber noch nicht
   zuverlässig Anweisungen.
2. **Nachtraining (Post-Training):** Das Modell lernt, Anweisungen zu befolgen und
   sich wie ein Assistent zu verhalten.

Für das Nachtraining ist das bei InstructGPT beschriebene Vorgehen ein bekanntes
Beispiel [[Ouyang22]](90-anhang.md#quellenverzeichnis): Zuerst lernt das Modell aus Musterantworten, die Menschen
geschrieben haben. Danach bewerten Menschen mehrere Antworten des Modells im Vergleich.
Aus diesen Bewertungen entsteht ein Belohnungsmodell, mit dem das Sprachmodell per
bestärkendem Lernen weiter verbessert wird (Reinforcement Learning from Human
Feedback, RLHF). Andere Modelle nutzen einfachere Verfahren, Llama 3 zum Beispiel
Direct Preference Optimization (DPO) [[Llama3]](90-anhang.md#quellenverzeichnis).

Das Vortraining ist der aufwendigste Teil. Llama 3.1 mit 405B wurde mit 15,6 Billionen
Token auf bis zu 16 000 Rechenzentrums-GPUs trainiert [[Llama3]](90-anhang.md#quellenverzeichnis). Auf einer
einzelnen Workstation lässt sich das nicht nachmachen. Diese Arbeit verwendet deshalb
fertig trainierte Modelle, deren Gewichte frei heruntergeladen werden können.

Für den lokalen Betrieb folgt daraus:

- **Wissensstand:** Ein Modell kennt aus dem Training nur, was in dessen Daten enthalten
  war. Neuere oder interne Informationen müssen anders bereitgestellt werden.
- **Kein Lernen im Betrieb:** Bei der Inferenz bleiben die Parameter unverändert. Ein
  Gespräch verändert das Modell nicht. Scheinbare Erinnerungen entstehen, weil die
  Anwendung frühere Inhalte erneut als Eingabe mitschickt.
- **Herkunft:** Manipulierte Trainingsdaten können verstecktes Fehlverhalten in einem
  Modell verankern, und Modelldateien können Schadcode enthalten [[OWASP-LLM04]](90-anhang.md#quellenverzeichnis).
  Modelle sollten deshalb nur aus vertrauenswürdigen Quellen stammen.

### Fine-Tuning

Beim Fine-Tuning wird ein bereits trainiertes Modell mit weiteren, meist deutlich
kleineren Datenmengen nachtrainiert, um es an eine Aufgabe oder einen Stil anzupassen.
Anders als bei einer Anweisung im Prompt ändert sich dabei das Verhalten des Modells
dauerhaft.

| Verfahren | Vorgehen | Aufwand |
|---|---|---|
| Vollständiges Fine-Tuning | Alle Parameter werden angepasst | Sehr hoher Speicherbedarf |
| LoRA | Die ursprünglichen Gewichte bleiben unverändert, trainiert werden kleine Zusatzmatrizen | Deutlich geringer [[Hu21]](90-anhang.md#quellenverzeichnis) |
| QLoRA | Wie LoRA, das Ausgangsmodell ist aber auf 4 Bit quantisiert | Nochmals geringer [[Dettmers23]](90-anhang.md#quellenverzeichnis) |

Das Ergebnis von LoRA (Low-Rank Adaptation) ist ein kleiner **Adapter**, der zusammen
mit dem Ausgangsmodell verwendet wird. Bei GPT-3 mit 175B war er 35 MB groß, das
Modell selbst 350 GB [[Hu21]](90-anhang.md#quellenverzeichnis). Für ein Modell können daher mehrere Adapter
vorgehalten werden.

Mit QLoRA wird Fine-Tuning auch auf einzelnen Grafikkarten möglich: Ein Modell mit 33B
ließ sich auf einer Karte mit 24 GB in weniger als zwölf Stunden anpassen, eines mit
65B auf einer Karte mit 48 GB [[Dettmers23]](90-anhang.md#quellenverzeichnis). Für Apple Silicon unterstützt MLX beide
Verfahren. Die Dokumentation nennt als Beispiel ein 7B-Modell auf einem Gerät mit
32 GB [[MLX-LoRA]](90-anhang.md#quellenverzeichnis).

Entscheidend sind gute Trainingsdaten. Zusätzlich werden getrennte Testdaten benötigt,
um zu prüfen, ob das angepasste Modell tatsächlich besser geworden ist. Vertrauliche
Inhalte sollten nur bewusst verwendet werden, weil das Modell sie später wiedergeben
kann und sie sich nicht einfach wieder entfernen lassen.

### Retrieval-Augmented Generation

Bei Retrieval-Augmented Generation (RAG) sucht die Anwendung vor der Antwort passende
Textstellen in einer Wissensquelle und gibt sie dem Modell als Teil der Eingabe mit
[[Lewis20]](90-anhang.md#quellenverzeichnis). Das Modell selbst bleibt unverändert.

Eine einfache RAG-Anwendung arbeitet in drei Schritten [[Gao23]](90-anhang.md#quellenverzeichnis):

1. **Indexierung:** Dokumente werden in Text umgewandelt und in Abschnitte zerlegt. Ein
   Embedding-Modell berechnet für jeden Abschnitt einen Vektor, der in einer
   Vektordatenbank gespeichert wird.
2. **Suche:** Auch die Frage wird in einen Vektor umgerechnet. Gesucht werden die
   Abschnitte, deren Vektoren ihm am ähnlichsten sind.
3. **Generierung:** Das Sprachmodell erhält die Frage zusammen mit den gefundenen
   Abschnitten und formuliert daraus eine Antwort.

Ein **Embedding** ist die Darstellung eines Textes als Zahlenvektor. Texte mit
ähnlicher Bedeutung erhalten ähnliche Vektoren. Dadurch werden auch Stellen gefunden,
die andere Wörter als die Frage verwenden. Embedding-Modelle können ebenfalls lokal
laufen, zum Beispiel über Ollama [[Ollama-Embeddings]](90-anhang.md#quellenverzeichnis).

RAG hat mehrere Vorteile: Dokumente lassen sich jederzeit austauschen, ohne das Modell
neu zu trainieren, und die Anwendung kann die verwendeten Textstellen anzeigen.
Falsche Antworten werden seltener, aber nicht ausgeschlossen. Die Suche kann
unpassende Abschnitte liefern oder wichtige übersehen, und das Modell kann trotzdem
Inhalte erfinden [[Gao23]](90-anhang.md#quellenverzeichnis). Außerdem belegen die gefundenen Abschnitte Platz im
Kontextfenster und verlängern die Prompt-Verarbeitung.

Für die Sicherheit sind zwei Punkte wichtig [[OWASP-LLM08]](90-anhang.md#quellenverzeichnis):

- Die Suche muss Zugriffsrechte berücksichtigen. Sonst kann ein Benutzer über das
  Modell Inhalte abrufen, die er nicht sehen darf. Auch die Vektoren sind
  schützenswert, weil sich daraus Teile der Texte rekonstruieren lassen.
- Dokumente können versteckte Anweisungen enthalten. RAG ist damit ein möglicher Weg
  für [Prompt Injection](#prompt-injection-und-vertrauensgrenzen).

### Prompt, RAG oder Fine-Tuning?

| Kriterium | Prompt | RAG | Fine-Tuning |
|---|---|---|---|
| Geeignet für | Einzelne Aufgaben und klare Vorgaben | Eigene oder veränderliche Informationen | Festen Stil, festes Format, wiederkehrende Spezialaufgaben |
| Modell wird verändert | Nein | Nein | Ja, direkt oder durch einen Adapter |
| Neue Informationen | Im Prompt ergänzen | Dokumente austauschen | Erneut trainieren |
| Quellen anzeigen | Nur für mitgegebene Texte | Möglich | Nicht ohne Weiteres |
| Aufwand | Gering | Mittel | Hoch |

Für neues Faktenwissen ist Fine-Tuning meist nicht die erste Wahl. In einer
Vergleichsstudie schnitt RAG dabei durchgehend besser ab als unüberwachtes
Fine-Tuning, also ein Weitertrainieren mit reinen Texten ohne Musterantworten [[Ovadia23]](90-anhang.md#quellenverzeichnis). Beide Verfahren lassen sich auch kombinieren.
Sinnvoll ist es, mit einem guten Prompt zu beginnen, bei fehlendem Wissen RAG zu
ergänzen und Fine-Tuning erst zu erwägen, wenn das Verhalten des Modells danach noch
nicht passt.

## Agenten

### Was ist ein Agent?

Ein KI-Agent ist eine Anwendung, die ein Modell zur Planung oder
Entscheidungsunterstützung nutzt und zusätzlich Werkzeuge ausführen kann [[Wang24]](90-anhang.md#quellenverzeichnis).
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
unabhängig prüfen und gegebenenfalls eine menschliche Freigabe verlangen
[[OWASP-LLM06]](90-anhang.md#quellenverzeichnis).

### Wie ein Agent arbeitet

Ein LLM kann keine Datei öffnen und keinen Befehl ausführen. Es kann nur Text erzeugen,
auch in Form eines strukturierten Aufrufwunsches. Die eigentliche Arbeit leistet der
Agent: ein gewöhnliches Programm, das in einer Schleife mit dem LLM kommuniziert.

1. Der Agent sendet die Aufgabe und eine Beschreibung der verfügbaren Werkzeuge an das
   LLM.
2. Das LLM antwortet mit einem fertigen Text oder mit dem Wunsch, ein Werkzeug
   aufzurufen.
3. Der Agent prüft den Wunsch und führt ihn aus oder lehnt ihn ab.
4. Der Agent hängt das Ergebnis an den bisherigen Verlauf an und fragt das LLM erneut.
5. Die Schleife endet, wenn das LLM keine Werkzeuge mehr anfordert oder der Agent
   abbricht, zum Beispiel nach einer festgelegten Zahl von Schritten.

Ein vereinfachter Ablauf für die Aufgabe „Fasse `notizen.txt` zusammen“:

```text
Agent → LLM     Aufgabe: Fasse notizen.txt zusammen. Werkzeug: read_file(path)
LLM   → Agent   Aufrufwunsch: read_file("notizen.txt")
Agent           prüft den Pfad und liest die Datei
Agent → LLM     Ergebnis: Inhalt der Datei
LLM   → Agent   Antwort: Die Notizen beschreiben ...
```

Das LLM hat die Datei dabei nie selbst geöffnet. Entscheidend ist der dritte Schritt:
**Das Modell schlägt vor, das Programm entscheidet und handelt.** Was im Code des Agenten
nicht vorgesehen ist, kann das Modell nicht auslösen. Eine Regel im Prompt ist dagegen
nur eine Bitte an das Modell.

Diese Grenze ist nur so eng wie die angebotenen Werkzeuge. Ein Werkzeug, das beliebige
Shell-Befehle ausführt, gibt praktisch alle Rechte des Agentenprozesses frei. Dann muss
die Ausführungsumgebung die Grenze setzen.

### Eigener oder fertiger Agent?

Weil ein Agent im Kern aus dieser Schleife besteht, lässt sich ein einfacher Agent mit
wenigen Werkzeugen selbst schreiben. Er benötigt nur Zugriff auf die API einer
Modelllaufzeit. Fertige Agenten lösen darüber hinaus Aufgaben, die in der Praxis viel
Aufwand verursachen:

| Kriterium | Eigener einfacher Agent | Fertiger Agent |
|---|---|---|
| Werkzeuge | Nur die selbst eingebauten | Meist Dateien, Shell, Suche und MCP |
| Reichweite | Klein und vollständig bekannt | Groß, wird durch Einstellungen begrenzt |
| Lange Aufgaben | Kürzen des Verlaufs muss selbst gelöst werden | Meist vorhanden |
| Freigaben und Protokoll | Müssen selbst gebaut werden | Meist vorhanden |
| Fehlerhafte Modellantworten | Müssen selbst behandelt werden | Meist behandelt |
| Geeignet für | Lernen und feste, kleine Aufgaben | Softwareentwicklung und offene Aufgaben |

In beiden Fällen hängt das Ergebnis stark vom Modell ab. Es muss das passende Werkzeug
wählen, gültige Parameter liefern und auch nach mehreren Schritten die Aufgabe im Blick
behalten. Und in beiden Fällen gilt: Der Agent ist Software, die Fehler enthalten kann.
Auch ein selbst geschriebener Agent gehört deshalb in eine isolierte Umgebung.

### Unterschied zwischen LLM und Agent

| Eigenschaft | LLM allein | Agent mit Werkzeugen |
|---|---|---|
| Text erzeugen | Ja | Über das angebundene LLM |
| Inhalte analysieren | Ja, soweit sie als Eingabe bereitgestellt werden | Ja |
| Dateien selbstständig lesen | Nicht ohne bereitgestellte Schnittstelle | Möglich, wenn ein Dateiwerkzeug freigegeben ist |
| Dateien verändern | Nicht ohne bereitgestellte Schnittstelle | Möglich, wenn ein Schreibwerkzeug freigegeben ist |
| Shell-Befehle ausführen | Nicht allein | Möglich, wenn ein entsprechendes Werkzeug vorhanden ist |
| Berechtigungen erzwingen | Nicht Aufgabe des Modells | Muss durch umgebende Software und Betriebssystem erfolgen |

### Model Context Protocol

Das Model Context Protocol (MCP) ist ein offenes Protokoll, über das Anwendungen mit
Sprachmodellen an Datenquellen und Werkzeuge angebunden werden [[MCP-Spec]](90-anhang.md#quellenverzeichnis). Ohne
gemeinsamen Standard benötigt jede Anwendung für jedes Werkzeug eine eigene
Anbindung. Mit MCP kann derselbe Server von verschiedenen Anwendungen genutzt werden.

Beteiligt sind drei Rollen [[MCP-Architektur]](90-anhang.md#quellenverzeichnis):

| Rolle | Aufgabe |
|---|---|
| MCP-Host | KI-Anwendung, zum Beispiel ein Agent oder eine Entwicklungsumgebung |
| MCP-Client | Teil des Hosts, der die Verbindung zu genau einem Server hält |
| MCP-Server | Programm, das Daten oder Funktionen bereitstellt |

Der MCP-Host ist nicht mit dem Host dieser Arbeit zu verwechseln, also dem Rechner, auf
dem die LLM-Laufzeit arbeitet.

Ein Server kann drei Arten von Funktionen anbieten [[MCP-Architektur]](90-anhang.md#quellenverzeichnis):

- **Tools:** ausführbare Funktionen, etwa Dateioperationen oder Datenbankabfragen;
- **Resources:** Daten, die als Kontext dienen, etwa Dateiinhalte;
- **Prompts:** wiederverwendbare Vorlagen für Eingaben.

Das Modell spricht nicht selbst mit dem Server. Die Anwendung fragt die verfügbaren
Tools ab und beschreibt sie dem Modell. Schlägt das Modell einen Aufruf vor, führt die
Anwendung ihn über den MCP-Client aus und gibt das Ergebnis an das Modell zurück.

Lokale Server werden meist als Prozess auf demselben Gerät gestartet und über die
Standardein- und -ausgabe angesprochen (stdio). Entfernte Server sind über HTTP
erreichbar (Streamable HTTP) [[MCP-Architektur]](90-anhang.md#quellenverzeichnis).

MCP regelt die Verbindung, aber nicht die Sicherheit. Laut Spezifikation muss die
Anwendung vor jedem Tool-Aufruf die Zustimmung des Benutzers einholen. Das Protokoll selbst kann das
jedoch nicht erzwingen [[MCP-Spec]](90-anhang.md#quellenverzeichnis). Für diese Arbeit ist besonders wichtig:

- Ein lokaler MCP-Server ist ein Programm, das mit den Rechten der startenden
  Anwendung läuft. Er sollte nur aus vertrauenswürdiger Quelle stammen und in einer
  Sandbox mit minimalen Rechten laufen [[MCP-Sicherheit]](90-anhang.md#quellenverzeichnis).
- Beschreibungen der Tools gelten als nicht vertrauenswürdig, wenn sie nicht von einem
  vertrauenswürdigen Server kommen [[MCP-Spec]](90-anhang.md#quellenverzeichnis). Auch zurückgelieferte Inhalte können
  eine [Prompt Injection](#prompt-injection-und-vertrauensgrenzen) enthalten.

RAG und MCP schließen sich nicht aus: RAG beschreibt, wie ein Modell passende
Informationen erhält, MCP, wie Anwendungen an Daten und Werkzeuge angebunden werden.
Eine Dokumentensuche kann deshalb auch als MCP-Server bereitgestellt werden.

### Prompt Injection und Vertrauensgrenzen

Prompt Injection bezeichnet den Versuch, ein Modell durch speziell formulierte
Inhalte zu unerwünschten Ausgaben oder Aktionen zu verleiten. Solche Inhalte
können beispielsweise in Dokumenten, Webseiten, Quellcode oder E-Mails stehen. Dann
spricht man von indirekter Prompt Injection [[Greshake23]](90-anhang.md#quellenverzeichnis) [[OWASP-LLM01]](90-anhang.md#quellenverzeichnis). Ob es einen
vollständig zuverlässigen Schutz gibt, ist nach Einschätzung von OWASP unklar
[[OWASP-LLM01]](90-anhang.md#quellenverzeichnis).

Ein Systemprompt ist keine Zugriffskontrolle [[OWASP-LLM07]](90-anhang.md#quellenverzeichnis). Sicherheitsentscheidungen
müssen deshalb außerhalb des Modells durch Berechtigungsprüfungen, erlaubte Werkzeuge,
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
konkrete Aufgabe benötigt [[NIST-LP]](90-anhang.md#quellenverzeichnis).

### Container

Ein Container bündelt eine Anwendung mit ihren Laufzeitabhängigkeiten und isoliert
bestimmte Aspekte ihrer Ausführung. Container teilen sich in der Regel den Kernel
des zugrunde liegenden Betriebssystems. Sie sind deshalb nicht mit einer
vollständig eigenständigen virtuellen Maschine gleichzusetzen: Die Trennung ist
schwächer als bei einer VM [[NIST-190]](90-anhang.md#quellenverzeichnis).

Container können für reproduzierbare Anwendungen und begrenzte
Ausführungsumgebungen nützlich sein. Ihre Sicherheitswirkung hängt unter anderem
von Benutzerrechten, Capabilities, Mounts, Netzwerkregeln und der
Container-Laufzeit ab.

Auf macOS und Windows laufen Linux-Container üblicherweise innerhalb einer
Linux-VM [[Docker-VMM]](90-anhang.md#quellenverzeichnis). Freigegebene Host-Verzeichnisse und Schnittstellen müssen daher
besonders sorgfältig konfiguriert werden.

### Virtuelle Maschine

Eine virtuelle Maschine (VM) stellt einen eigenständigen virtuellen Computer mit
einem eigenen Gastbetriebssystem bereit. Sie bildet eine zusätzliche
Isolationsgrenze gegenüber Prozessen, die direkt auf dem Host laufen, ist jedoch
keine absolute Sicherheitsgarantie. Risiken können unter anderem durch gemeinsam
genutzte Ordner, Netzwerkfreigaben, Zwischenablagen, Geräteweitergabe,
Fehlkonfigurationen oder Schwachstellen der Virtualisierungssoftware entstehen
[[NIST-125]](90-anhang.md#quellenverzeichnis).

## Nutzungsformen und Datenzugriff

Die bisherigen Abschnitte beschreiben einzelne Bausteine. In der Praxis begegnen sie
dem Benutzer als fertige Werkzeuge, zum Beispiel als Webchat oder als Agent in der
Kommandozeile. Diese unterscheiden sich vor allem darin, welche Daten sie erreichen
können und wohin diese Daten gelangen.

### Wege zur KI

| Nutzungsform | Beispiele | Mögliche Reichweite |
|---|---|---|
| Webchat | ChatGPT, Claude, Open WebUI | Eingegebene Texte und hochgeladene Dateien |
| Webchat mit Konnektoren | Anbindung von Cloud-Speicher oder E-Mail | Zusätzlich Daten der verbundenen Dienste |
| Browser-Erweiterung | Claude in Chrome | Webseiten, auch solche mit bestehender Anmeldung |
| Desktop-App | Claude Desktop, ChatGPT | Wie Webchat, mit lokalen Erweiterungen auch Dateien und Programme |
| Erweiterung der Entwicklungsumgebung | Codex, Claude Code | Projektdateien, je nach Freigabe auch Befehle |
| Agent in der Kommandozeile (CLI) | Claude Code, Codex CLI | Grundsätzlich alles, was das Benutzerkonto darf |
| Agent in der Cloud | Claude Code im Web | Übergebenes Repository in einer VM des Anbieters |
| API | Eigene Programme und Skripte | Nur was das Programm übergibt |

Die Spalte beschreibt, was technisch möglich ist. Was ein Werkzeug tatsächlich darf,
hängt von Voreinstellungen und Freigaben ab.

Beim einfachen Webchat wählt der Benutzer jede Datei selbst aus. Mit
[Konnektoren](#verbundene-dienste) kann der KI-Dienst dagegen selbst in anderen Diensten
suchen. Eine **Browser-Erweiterung** kann noch weiter reichen: Claude in Chrome nutzt die
bestehenden Anmeldungen des Browsers und erreicht damit jede Seite, auf der der Benutzer
angemeldet ist [[Claude-Chrome]](90-anhang.md#quellenverzeichnis).

### Verbundene Dienste

Ein **Konnektor** verbindet einen KI-Dienst mit einem anderen Dienst, in dem der Benutzer
bereits Daten hat, zum Beispiel mit einem Cloud-Speicher, einem E-Mail-Postfach, einem
Kalender oder einem Chatprogramm. In ChatGPT heißen solche Verbindungen Apps
[[ChatGPT-Apps]](90-anhang.md#quellenverzeichnis). Technisch beruhen sie häufig auf [MCP](#model-context-protocol)
[[Claude-Konnektoren]](90-anhang.md#quellenverzeichnis).

Die Nutzung läuft in vier Schritten ab:

1. **Verbinden:** Der Benutzer meldet sich einmalig beim anderen Dienst an und erlaubt den
   Zugriff. Danach kann der KI-Dienst in seinem Namen auf diesen Dienst zugreifen.
2. **Nutzen:** Im Gespräch fordert das Modell bei Bedarf einen Zugriff an, etwa eine
   Suche. Der KI-Dienst führt ihn aus und gibt das Ergebnis an das Modell weiter. Wie
   beim [Agenten](#wie-ein-agent-arbeitet) schlägt das Modell den Aufruf nur vor.
3. **Bestätigen:** Je nach Einstellung fragt der KI-Dienst vor dem Lesen oder vor einer
   Aktion nach [[ChatGPT-Apps]](90-anhang.md#quellenverzeichnis).
4. **Trennen:** Der Zugriff lässt sich in den Einstellungen wieder entziehen
   [[Claude-Konnektoren]](90-anhang.md#quellenverzeichnis).

Ein Beispiel ist die Bitte „Fasse die E-Mails von heute zusammen“. Das Modell fordert eine
Suche im Postfach an, der KI-Dienst ruft die Nachrichten beim E-Mail-Anbieter ab und gibt
sie dem Modell als Kontext. Das Modell formuliert daraus die Zusammenfassung.

Dabei ist Folgendes zu beachten:

- **Reichweite:** Ein Konnektor erhält die Rechte, die der Benutzer im verbundenen Dienst
  hat. Je nach Dienst kann er Daten nicht nur lesen, sondern auch ändern
  [[Claude-Konnektoren]](90-anhang.md#quellenverzeichnis). Freigegeben wird damit oft ein ganzes Postfach oder Laufwerk,
  nicht nur eine einzelne Datei.
- **Datenfluss:** Die Verbindung läuft zwischen den Rechenzentren der Anbieter, nicht über
  das eigene Gerät. Für Konnektoren zu entfernten MCP-Servern beschreibt Anthropic das
  ausdrücklich [[Claude-Konnektoren]](90-anhang.md#quellenverzeichnis). Die gefundenen Inhalte gelangen als Kontext zum
  Modell des KI-Anbieters.
- **Fremde Inhalte:** In ein Postfach kann jeder schreiben, der die Adresse kennt. Was
  darin steht, kontrolliert der Benutzer nicht. Mit dem Konnektor gelangen diese Texte
  als Eingabe zum Modell. Sie können versteckte Anweisungen enthalten, also eine indirekte
  [Prompt Injection](#prompt-injection-und-vertrauensgrenzen) [[Greshake23]](90-anhang.md#quellenverzeichnis).
  Dasselbe gilt für geteilte Dokumente und Webseiten.
- **Bestätigung:** Eine Rückfrage vor jeder Aktion begrenzt mögliche Schäden. Sie ersetzt
  aber nicht die Entscheidung, welche Rechte ein Konnektor überhaupt erhalten soll.

OWASP beschreibt dazu ein Beispiel: Ein Assistent soll eingehende E-Mails
zusammenfassen. Sein Konnektor kann aber auch E-Mails senden. Eine präparierte E-Mail
bringt das Modell dazu, das Postfach nach vertraulichen Daten zu durchsuchen und sie an
den Angreifer weiterzuleiten. Vermeiden ließe sich das durch einen Konnektor, der nur
lesen kann, durch eine Anmeldung mit reinen Leserechten oder durch eine Freigabe jeder
E-Mail durch den Benutzer [[OWASP-LLM06]](90-anhang.md#quellenverzeichnis).

Konnektoren sind nicht auf den Webchat beschränkt. Wer Claude Code mit einem
claude.ai-Konto nutzt, erhält die in claude.ai eingerichteten Konnektoren dort
automatisch als Werkzeuge [[Claude-Code-MCP]](90-anhang.md#quellenverzeichnis). Eine Freigabe im
Browser gilt damit auch für den Agenten in der Kommandozeile. Abschalten lässt sich das
mit der Einstellung `disableClaudeAiConnectors`, für einzelne Projekte auch mit dem
Befehl `/mcp` [[Claude-Code-MCP]](90-anhang.md#quellenverzeichnis). Ein solcher Agent verfügt dann
über zwei Arten von Rechten: die des Benutzerkontos auf dem Rechner und die der
Konnektoren in den verbundenen Diensten.

Diese Arbeit nutzt keine Konnektoren eines Cloud-Anbieters. Ihr lokales Gegenstück sind
[MCP-Server in der Agenten-VM](03-architektur.md#wissensquellen-und-mcp), die nur
freigegebene Daten erreichen.

### Typische Aufbauten

Die Nutzungsformen lassen sich auf wenige Grundaufbauten zurückführen. Sie unterscheiden
sich darin, wo das Modell und wo der Agent läuft. Die Farben bedeuten in allen
Abbildungen dasselbe: Blau steht für den Benutzer, Gelb für Agent und Werkzeuge, Grün für
die lokale Inferenz, Orange für Dienste eines Anbieters, Grau für Daten und Violett für
eine VM. Rot kennzeichnet fremde Inhalte und Stellen, an denen Schaden entstehen kann.

**Chat im Terminal:** Der einfachste Aufbau besteht aus einem Kommandozeilenprogramm, dem
LLM-Server und dem Modell. Bei Ollama ist der Befehl `ollama run` selbst ein solcher
Client des Ollama-Servers. In diesem Aufbau kann der Benutzer nur mit dem Modell
schreiben: Es öffnet keine Dateien und führt keine Befehle aus.

![Chat im Terminal](img/arch-terminal.svg)

**Webchat in der Cloud:** Weboberfläche, LLM-Server und Modell betreibt der Anbieter. Der
Browser überträgt, was der Benutzer eingibt oder hochlädt. Über
[Konnektoren](#verbundene-dienste) kann der KI-Dienst zusätzlich auf andere Dienste des
Benutzers zugreifen, etwa auf sein E-Mail-Postfach. Sobald die Weboberfläche solche
Werkzeuge im Auftrag des Modells aufruft, arbeitet sie selbst als
[Agent](#wie-ein-agent-arbeitet). Die Agentenschleife läuft dann beim Anbieter.

![Webchat in der Cloud](img/arch-webchat.svg)

**Lokaler Agent mit Cloud-Modell:** Der Agent läuft auf dem eigenen Rechner und führt
dort Werkzeuge aus. Das Modell läuft beim Anbieter. Was der Agent liest, kann deshalb als
Kontext ins Internet gelangen. Sind Konnektoren eingerichtet, erreicht derselbe Agent
zusätzlich die verbundenen Dienste. Die Abbildung zeigt diesen Fall mit einem
E-Mail-Postfach, in das auch fremde Absender schreiben. Die roten Ziffern markieren die
beiden Stellen, an denen Schaden entstehen kann (siehe
[Wo Schaden entstehen kann](#wo-schaden-entstehen-kann)).

![Lokaler Agent mit Cloud-Modell und Konnektor, zum Beispiel Claude Code](img/arch-agent-cloud.svg)

**Agent und Modell lokal:** Auch LLM-Server und Modell laufen auf dem eigenen Rechner.
Der Agent spricht den Server über eine lokale API an. Durch das Modell verlassen keine
Eingaben den Rechner. Der Agent hat aber weiterhin die Rechte des Benutzerkontos.

![Agent und Modell lokal auf einem Rechner](img/arch-local.svg)

**Lokaler Chat im Netzwerk:** Weboberfläche, LLM-Server und Modell laufen auf einem
eigenen Rechner im Netzwerk, dem Host. Andere Geräte nutzen ihn über den Browser. Ohne
Werkzeuge kann dieser Aufbau nur Text erzeugen und nichts verändern.

![Lokaler Chat im Netzwerk](img/arch-local-chat.svg)

### Wie Dateien zum Modell gelangen

Ein LLM-Server öffnet keine Dateien von sich aus. Er verarbeitet nur, was ein Client ihm
in der Anfrage schickt. Je nach Dateiart geschieht das unterschiedlich:

| Dateiart | Weg zum Modell |
|---|---|
| Textdatei | Der Client fügt den Inhalt in die Eingabe ein. Danach wird er wie jede Eingabe in Token zerlegt. |
| Bild | Der Client schickt die Bilddaten mit. Auswerten können sie nur Modelle mit Bildverarbeitung [[Ollama-Vision]](90-anhang.md#quellenverzeichnis). |
| PDF- oder Office-Dokument | Eine Anwendung muss zuerst den Text herauslösen, zum Beispiel die Weboberfläche [[OpenWebUI-Wissen]](90-anhang.md#quellenverzeichnis). |

Ein Beispiel für den Chat im Terminal, bei dem `MODELL` für den Namen eines Modells
steht:

```bash
ollama run MODELL "Fasse diesen Text zusammen: $(cat notizen.txt)"
```

Die Datei liest hier nicht Ollama, sondern die Shell. Sie setzt den Inhalt in den Befehl
ein, bevor dieser ausgeführt wird. Der Inhalt muss in das Kontextfenster passen. Große
Dateien werden deshalb gekürzt, in Abschnitte zerlegt oder mit
[RAG](#retrieval-augmented-generation) durchsucht.

In diesem Aufbau entscheidet allein der Benutzer, welche Inhalte das Modell sieht. Ein
Agent übernimmt diese Auswahl selbst. Darin liegen zugleich sein Nutzen und sein Risiko.

### Reichweite eines lokalen Agenten

Ein Agent in der Kommandozeile ist ein normales Programm. Er läuft mit den Rechten des
Benutzers, der ihn startet. Das gilt ebenso für jedes andere installierte Programm,
etwa einen Editor, ein Skript oder eine Paketverwaltung. Bei einem Agenten kommen zwei
Besonderheiten hinzu:

- Seine Aktionen stehen nicht fest, sondern ergeben sich aus Modellausgaben. Auch
  gelesene Inhalte können sie beeinflussen, bis hin zur
  [Prompt Injection](#prompt-injection-und-vertrauensgrenzen).
- Gelesene Inhalte werden zur Eingabe des Modells. Läuft das Modell in der Cloud,
  verlassen sie damit das Gerät.

Die Werkzeuge begrenzen diese Reichweite auf unterschiedliche Weise:

- **Freigaben:** Claude Code fragt im manuellen Modus, bevor seine Dateiwerkzeuge
  außerhalb des Startordners lesen oder schreiben. Ein freigegebener Shell-Befehl kann
  trotzdem überall schreiben, wo das Benutzerkonto es darf [[Claude-Code-Sicherheit]](90-anhang.md#quellenverzeichnis).
- **Sandbox:** Codex führt lokale Befehle standardmäßig in einer eingeschränkten
  Umgebung aus [[Codex-Sandbox]](90-anhang.md#quellenverzeichnis). Bei Claude Code muss die Sandbox für Shell-Befehle
  erst eingeschaltet werden. Sie begrenzt dann das Schreiben, lesbar bleiben in der
  Voreinstellung aber die meisten Dateien, darunter viele Zugangsdaten
  [[Claude-Code-Sandbox]](90-anhang.md#quellenverzeichnis).

Der Startordner ist also ein Arbeitsbereich, aber nicht automatisch eine technische
Grenze.

### Beispiel: Agent im Windows-Subsystem für Linux

Das Windows-Subsystem für Linux (WSL) führt eine Linux-Umgebung unter Windows aus. Ein
Agent in dieser Umgebung wirkt auf den ersten Blick vom übrigen System getrennt. In der
Voreinstellung ist er das nicht:

| Schnittstelle | Folge |
|---|---|
| Windows-Laufwerke sind automatisch eingebunden, `C:` zum Beispiel unter `/mnt/c` [[WSL-Konfiguration]](90-anhang.md#quellenverzeichnis) | Windows-Dateien sind mit den Rechten des Windows-Benutzers erreichbar [[WSL-Dateirechte]](90-anhang.md#quellenverzeichnis) |
| Windows-Programme lassen sich aus Linux starten | Sie laufen als angemeldeter Windows-Benutzer [[WSL-Dateisysteme]](90-anhang.md#quellenverzeichnis) |
| Docker ist eingerichtet und für den Benutzer freigegeben | Ein Container kann das Dateisystem des Docker-Hosts einbinden und ohne Einschränkung verändern [[Docker-Sicherheit]](90-anhang.md#quellenverzeichnis) |

Ein Agent, der für ein einzelnes Projekt gestartet wurde, kann so grundsätzlich auch
Dokumente, Downloads oder Browserprofile des Windows-Benutzers erreichen. Dasselbe gilt
für jedes andere Programm in dieser Umgebung. Einbindung und Programmstart lassen sich
in der Datei `/etc/wsl.conf` abschalten [[WSL-Konfiguration]](90-anhang.md#quellenverzeichnis).

Das Beispiel zeigt einen allgemeinen Punkt: Eine Linux-Umgebung oder VM schützt nur so
weit, wie ihre Schnittstellen zum Host begrenzt sind. Andere Systeme setzen andere
Grenzen. Unter macOS benötigen Apps zum Beispiel eine Zustimmung, bevor sie auf Ordner
wie Dokumente, Downloads oder Schreibtisch zugreifen [[Apple-Dateien]](90-anhang.md#quellenverzeichnis).

### Welche Daten das Gerät verlassen

Zwei Fragen sind getrennt zu betrachten: Wo läuft das Modell, und wo werden Werkzeuge
ausgeführt?

| Modell | Werkzeuge | Abfluss an den Anbieter | Risiko für lokale Daten |
|---|---|---|---|
| Cloud | Keine | Eingaben und hochgeladene Dateien | Gering |
| Cloud | Lokal | Zusätzlich gelesene Dateien und Befehlsausgaben | Hoch, je nach Rechten |
| Lokal | Keine | Keiner | Gering |
| Lokal | Lokal | Keiner durch das Modell, aber möglich durch Werkzeuge mit Netzwerkzugriff | Hoch, je nach Rechten |

Auch ein lokal installierter Agent arbeitet häufig mit einem Cloud-Modell. Claude Code
läuft zum Beispiel lokal, sendet Eingaben aber über das Netzwerk an das Modell
[[Claude-Code-Daten]](90-anhang.md#quellenverzeichnis). Wie lange Anbieter Daten speichern und ob sie damit trainieren,
hängt von Tarif und Einstellungen ab und ist vor der Nutzung zu prüfen.

Umgekehrt garantiert eine lokale Laufzeit nicht, dass jedes Modell lokal läuft: Ollama
bietet auch Cloud-Modelle an. Diese Funktion lässt sich abschalten [[Ollama-FAQ]](90-anhang.md#quellenverzeichnis).

### Wo Schaden entstehen kann

Ein Modell erzeugt nur Text. Es kann selbst keine Datei löschen und keine E-Mail
versenden. Schaden entsteht erst dort, wo ein Programm aus diesem Text eine Aktion macht.
In den gezeigten Aufbauten sind das zwei Stellen:

1. **Rechte des Agenten:** Die Werkzeuge auf dem Rechner lesen, ändern und löschen
   Dateien, führen Befehle aus und nutzen das Netzwerk. Sie können alles, was das
   Benutzerkonto darf.
2. **Rechte der Konnektoren:** Ein Konnektor liest, ändert und versendet Daten in den
   verbundenen Diensten. Er kann alles, was der Benutzer dort darf.

Über beide Stellen können Daten auch abfließen, etwa durch einen Befehl, der eine Datei
ins Internet lädt, oder durch eine weitergeleitete E-Mail. OWASP nennt als Ursachen
überzählige Funktionen, zu weite Rechte und zu viel Selbstständigkeit
[[OWASP-LLM06]](90-anhang.md#quellenverzeichnis).

Ausgelöst werden kann ein Schaden durch Fehler des Modells, vor allem aber durch fremde
Inhalte. Alles, was der Agent liest, wird zur Eingabe des Modells: E-Mails, Webseiten,
geteilte Dokumente oder Dateien aus fremden Quellen. Der Benutzer kontrolliert diese
Inhalte nicht. Gefährlich wird die Lage, wenn ein Agent zugleich fremde Inhalte liest,
private Daten erreicht und nach außen handeln kann.

Diese Überlegung hängt nicht von einem bestimmten Anbieter ab. Sie folgt aus dem Aufbau
jedes Agenten: Das Modell schlägt vor, das Programm handelt mit den Rechten, die es
erhalten hat. Sie gilt für Webchats mit Konnektoren, für Agenten in der Kommandozeile und
ebenso für einen lokalen Agenten mit lokalem Modell. Ein lokales Modell verhindert nur
den Abfluss an den Modellanbieter, nicht den Schaden durch Werkzeuge.

Bei einem Agenten mit Konnektoren sind nicht zwei Agenten hintereinandergeschaltet. Es
ist ein Agent, der zwei Arten von Rechten hält. Beim Webchat liegt dieser Agent beim
Anbieter, bei Claude Code auf dem eigenen Rechner.

Wirksam begrenzen lässt sich ein Schaden deshalb nur an diesen beiden Stellen. Jedes
Werkzeug und jeder Konnektor erhält nur die Funktionen und Rechte, die die Aufgabe
erfordert. Ob eine Aktion erlaubt ist, entscheidet das Zielsystem und nicht das Modell.
Folgenreiche Aktionen gibt ein Mensch frei [[OWASP-LLM06]](90-anhang.md#quellenverzeichnis).

### Folgerungen für die Architektur

Ein lokales Modell löst nur einen Teil des Problems. Es verhindert, dass Eingaben an
einen Modellanbieter gelangen. Es verhindert nicht, dass ein Agent mit zu weiten
Rechten Dateien verändert, löscht oder weitergibt. Daraus ergeben sich fünf
Anforderungen:

1. Das Modell läuft lokal, damit Eingaben in der eigenen Umgebung bleiben.
2. Chat und Agent werden getrennt, weil ein Chat keine weitreichenden Werkzeuge
   benötigt.
3. Der Agent läuft nicht im persönlichen Benutzerkonto, sondern in einer eigenen VM.
4. Die VM bindet keine allgemeinen Host-Verzeichnisse ein. Daten werden einzeln
   freigegeben.
5. Rechte werden in Schichten gekapselt. Das Modell hat keine Rechte, der Agent nur die
   seiner VM, und jedes Werkzeug nur die Rechte, die es für seine Aufgabe braucht, etwa
   nur Lesezugriff auf ein Postfach. Wird eine Schicht getäuscht, begrenzt die nächste
   den Schaden.

## Multi-Agenten-Systeme

Bisher war von einem einzelnen Agenten die Rede. Ein **Multi-Agenten-System** verteilt
eine Aufgabe auf mehrere Agenten. Jeder hat eine eigene Schleife, einen eigenen Kontext
und oft eigene Werkzeuge und Rechte. Das kann der Arbeitsteilung dienen, aber auch der
Sicherheit: Rechte lassen sich auf mehrere Agenten verteilen, statt sie in einem zu
bündeln.

### Ansätze

**Hauptagent mit Unteragenten:** Ein Hauptagent zerlegt die Aufgabe und gibt Teile an
Unteragenten ab. Diese arbeiten in einem eigenen Kontextfenster und liefern nur ein
Ergebnis zurück. In Claude Code erhält jeder Unteragent einen eigenen Systemprompt und
eine eigene Auswahl an Werkzeugen [[Claude-Code-Subagents]](90-anhang.md#quellenverzeichnis). Alle
laufen aber im selben Programm auf demselben Rechner.

**Agenten auf verschiedenen Systemen:** Ein Agent beauftragt einen anderen, der auf einem
anderen Rechner oder bei einem anderen Anbieter läuft und eigene Rechte hat. Dafür gibt
es eigene Protokolle, etwa das Agent2Agent-Protokoll (A2A). Die Agenten tauschen dabei
nur Aufgaben und Ergebnisse aus, nicht ihre internen Pläne oder Werkzeuge
[[A2A]](90-anhang.md#quellenverzeichnis). A2A ergänzt [MCP](#model-context-protocol): MCP verbindet
einen Agenten mit Werkzeugen und Daten, A2A verbindet Agenten miteinander. Ein Agent,
der über A2A eine Aufgabe erhält, kann sie selbst wieder mit MCP-Werkzeugen erledigen
[[A2A]](90-anhang.md#quellenverzeichnis).

**Getrennte Rollen gegen Prompt Injection:** Das **Dual-LLM-Muster** trennt Lesen und
Handeln [[Willison23]](90-anhang.md#quellenverzeichnis):

- Ein **privilegiertes Modell** nimmt nur Anweisungen des Benutzers entgegen und darf
  Werkzeuge aufrufen. Fremde Inhalte sieht es nie.
- Ein **isoliertes Modell** verarbeitet fremde Inhalte, etwa eine E-Mail. Es hat keine
  Werkzeuge.
- Ein gewöhnliches Programm vermittelt zwischen beiden. Es speichert die Ergebnisse
  des isolierten Modells in Variablen. Das privilegierte Modell sieht nur deren Namen,
  nie den Inhalt.

Eine präparierte E-Mail erreicht so nur das Modell, das nichts tun kann. Das Verfahren
**CaMeL** baut diesen Gedanken aus. Aus der Anfrage des Benutzers entsteht vorab ein
fester Ablauf, den fremde Daten nicht mehr verändern können. Zusätzlich trägt jeder Wert
die Angabe, woher er stammt. Regeln legen fest, wohin solche Werte beim Aufruf eines
Werkzeugs fließen dürfen [[Debenedetti25]](90-anhang.md#quellenverzeichnis). In einem Test mit
Agentenaufgaben löste CaMeL 77 % der Aufgaben mit nachweisbarer Sicherheit, gegenüber
84 % ohne Schutz [[Debenedetti25]](90-anhang.md#quellenverzeichnis). Mehr Sicherheit kostet hier also etwas
Leistungsfähigkeit.

**Planer und Ausführer:** Ein Agent plant die Schritte, ein zweiter führt sie mit eng
begrenzten Rechten aus. Dazwischen kann eine Prüfung oder eine Freigabe durch den
Benutzer liegen.

### Vor- und Nachteile

| Vorteile | Nachteile |
|---|---|
| Jeder Agent hält nur die Rechte für seinen Teil. Wird einer getäuscht, bleibt der Schaden auf seinen Bereich begrenzt. | Die Ausgabe eines Agenten ist für den nächsten wieder eine Eingabe. Eine eingeschleuste Anweisung kann so von Agent zu Agent wandern. |
| Lesen und Handeln lassen sich trennen. Damit fällt die gefährliche Kombination aus fremden Inhalten, privaten Daten und Aktionen auseinander ([Wo Schaden entstehen kann](#wo-schaden-entstehen-kann)). | Jeder Agent braucht eine Schnittstelle, eine Anmeldung und eigene Rechte. Mehr Teile bedeuten mehr Angriffsfläche und mehr Fehler in der Konfiguration. |
| Ein Agent kann dort arbeiten, wo die Daten liegen, und nur Ergebnisse weitergeben. | Welcher Agent welche Aktion veranlasst hat, ist schwerer nachzuvollziehen. Missversteht ein Agent die Aufgabe, arbeiten die folgenden mit dem Fehler weiter. |
| Jeder Agent erhält nur einen Ausschnitt der Aufgabe. Das schont das Kontextfenster, gerade bei lokalen Modellen. | Jeder Agent stellt eigene Anfragen an ein Modell. Das kostet Zeit und Rechenleistung. Lokal teilen sich alle Agenten dieselbe Hardware. |

Eine Kette von Agenten ist nicht von selbst sicherer als ein einzelner Agent. OWASP nennt
einen kompromittierten Agenten im Verbund ausdrücklich als mögliche Ursache für zu
weitreichende Aktionen [[OWASP-LLM06]](90-anhang.md#quellenverzeichnis). Die Trennung wirkt nur, wenn ein
Agent die Ausgaben eines anderen als Daten behandelt und nicht als Anweisungen, und wenn
jeder Agent selbst eng begrenzt ist. Sonst entstehen lediglich mehr Stellen, an denen
Schaden entstehen kann.

Diese Arbeit beginnt deshalb mit einem einzelnen Agenten in einer VM, dessen Werkzeuge
eng begrenzt sind. Die Schichtung liegt damit zunächst in den Werkzeugen und nicht in
mehreren Agenten. Eine Trennung nach dem Dual-LLM-Muster ist ein möglicher späterer
Ausbau, sobald ein Agent fremde Inhalte wie E-Mails verarbeiten soll.

Das folgende Kapitel entwickelt aus diesen Grundlagen die [Architektur](03-architektur.md).
