# Benchmarks

**Status:** Geplant. Es liegen noch keine Messungen vor.

Dieses Kapitel legt fest, wie die Plattformen verglichen werden, und nimmt später
die Ergebnisse auf.

## Ziel

Die Messungen sollen zeigen, welche Modelle auf welcher Hardware sinnvoll nutzbar
sind. Im Vordergrund steht die praktische Nutzung durch einzelne Anwender, nicht
der maximale Durchsatz eines Serversystems.

## Messgrößen

| Messgröße | Einheit | Aussage |
|---|---|---|
| Zeit bis zum ersten Token | s | Wahrgenommene Reaktionszeit |
| Prompt-Verarbeitung | Token/s | Geschwindigkeit beim Einlesen der Eingabe |
| Generierung | Token/s | Geschwindigkeit der Ausgabe |
| Ladezeit des Modells | s | Wartezeit beim ersten Aufruf oder Modellwechsel |
| Maximaler Speicherbedarf | GB | Nutzbare Modellgröße und Reserve |
| Leistungsaufnahme | W | Verbrauch im Leerlauf und unter Last |
| Energie pro Token | J/Token | Effizienz der Generierung |

Die Zeit bis zum ersten Token reicht vom Absenden der Anfrage bis zum Empfang des
ersten Tokens. Sie enthält auch Wartezeiten und Netzwerklaufzeit und steigt mit der
Länge des Prompts [[NVIDIA-Metriken]](90-anhang.md#quellenverzeichnis). Deshalb wird angegeben, ob auf dem Host oder über
das Netzwerk gemessen wurde. Prompt-Verarbeitung und Generierung werden getrennt
gemessen, wie es auch das Werkzeug `llama-bench` vorsieht [[Llama-Bench]](90-anhang.md#quellenverzeichnis).

Geschwindigkeit sagt nichts über die Qualität der Antworten aus. Die Eignung für
konkrete Aufgaben wird gesondert anhand der
[Anwendungsfälle](03-architektur.md#anwendungsfälle) bewertet.

## Vergleichbarkeit

Für einen fairen Vergleich gelten folgende Regeln:

- gleiches Modell und möglichst gleiche Quantisierung auf allen Plattformen;
- gleiche Prompts, Kontextlängen und Ausgabelängen;
- gleiche Einstellungen für die Textgenerierung;
- keine anderen rechenintensiven Programme während der Messung;
- mehrere Durchläufe, angegeben werden Median und Streuung; liefert ein Werkzeug wie
  `llama-bench` standardmäßig Mittelwert und Standardabweichung [[Llama-Bench]](90-anhang.md#quellenverzeichnis), werden
  die Einzelwerte ausgewertet;
- Leistungsaufnahme an der Steckdose messen, damit die Verluste des Netzteils enthalten
  sind;
- Messung mit kaltem und mit bereits geladenem Modell getrennt ausweisen;
- Zwischenspeicherung von Prompts berücksichtigen oder abschalten.

Die Ausgabe eines Modells ist nicht in jedem Fall reproduzierbar (siehe
[Auswahl des nächsten Tokens](02-grundlagen.md#auswahl-des-nächsten-tokens)). Für die
Textgenerierung gilt deshalb:

- Temperatur, Seed und gegebenenfalls Top-k und Top-p werden festgelegt und angegeben.
- Für Geschwindigkeitsmessungen wird eine feste Ausgabelänge vorgegeben, damit
  unterschiedliche Antworten die Messung nicht verfälschen.
- Bei Qualitätsvergleichen werden mehrere Durchläufe ausgewertet. Ein einzelner
  Durchlauf gilt nicht als Ergebnis, auch nicht mit Temperatur 0.

Nutzen zwei Plattformen unterschiedliche Laufzeiten oder Modellformate, wird dies
angegeben. Das Ergebnis vergleicht dann die Kombination aus Hardware und Software,
nicht die Hardware allein.

Für Laufzeit und Modellformat gilt (siehe [GGUF und MLX](02-grundlagen.md#gguf-und-mlx)):

- **Gemeinsame Basis ist GGUF mit llama.cpp.** Dieselbe Modelldatei läuft auf allen
  Plattformen, sodass sich die Hardware vergleichen lässt.
- **Auf dem Mac wird MLX zusätzlich gemessen.** Diese Werte gelten als eigene Messreihe
  und werden nur mit Angabe des Formats neben die GGUF-Werte gestellt.
- **Die Quantisierung wird mit Namen angegeben,** etwa Q4_K_M oder MLX 4 Bit. Die Angabe
  „4 Bit“ allein reicht nicht.
- **Herstellerangaben werden nachgemessen.** Geschwindigkeitsvergleiche der Anbieter
  dienen als Anhaltspunkt, nicht als Ergebnis.

## Testszenarien

| Szenario | Eingabe | Ausgabe | Zweck |
|---|---|---|---|
| Kurzer Chat | Kurz | Mittel | Alltägliche Nutzung |
| Dokumentanalyse | Lang | Kurz | Prompt-Verarbeitung |
| Codegenerierung | Mittel | Lang | Dauerhafte Generierung |
| Langer Kontext | Sehr lang | Mittel | Einfluss des KV-Cache |

Die Geschwindigkeit der Generierung hängt von der Länge des bereits vorhandenen Kontexts
ab (siehe [Einfluss der Eingabelänge](02-grundlagen.md#einfluss-der-eingabelänge)).
Zusätzlich zu den Szenarien wird sie deshalb in einer Messreihe über mehrere
Kontextlängen erfasst, etwa 0, 1 000, 8 000, 32 000 und 64 000 Token. `llama-bench`
unterstützt das mit der Option `-d`, die den KV-Cache vor jedem Test mit der angegebenen
Zahl von Token füllt [[Llama-Bench]](90-anhang.md#quellenverzeichnis). Bei Ollama muss das Kontextfenster
dafür ausreichend groß eingestellt sein. Ein Token-pro-Sekunde-Wert ohne Angabe der
Kontextlänge ist nicht vergleichbar.

Konkrete Modelle, Prompts und Token-Anzahlen werden vor der ersten Messung
festgelegt.

## Angaben je Messung

- Plattform mit Prozessor, Grafikkarte und Speicher;
- Betriebssystem und Treiberversion;
- LLM-Laufzeit mit Version und Einstellungen;
- bei Laufzeiten mit mehreren Rechenwegen der verwendete, etwa llama.cpp oder MLX in Ollama;
- Einstellungen der Textgenerierung: Temperatur, Seed, Top-k, Top-p;
- Modell, Version, Format und Quantisierung;
- bei MoE-Modellen Parameter insgesamt und aktive Parameter je Token;
- Kontextlänge und Testszenario;
- Anzahl der Durchläufe;
- Messverfahren für die Leistungsaufnahme.

## Ergebnisse

| Plattform | Modell | Quantisierung | Szenario | Erster Token | Prompt | Generierung | Speicher | Leistung |
|---|---|---|---|---|---|---|---|---|
| Mac mini | – | – | – | – | – | – | – | – |
