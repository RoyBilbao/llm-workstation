# Hardwareplattformen

Dieses Kapitel ordnet die Plattformen ein, auf denen das Konzept umgesetzt werden
kann. Die Aussagen sind allgemeine Erwartungen. Messwerte folgen im Kapitel
[Benchmarks](50-benchmarks.md).

## Vergleichskriterien

- für Modelle nutzbarer Speicher;
- Speicherbandbreite;
- Rechenleistung, vor allem für die Prompt-Verarbeitung;
- Unterstützung durch LLM-Laufzeiten;
- Leistungsaufnahme im Leerlauf und unter Last;
- Lautstärke und Platzbedarf;
- Anschaffungskosten und Erweiterbarkeit;
- Aufwand für Einrichtung und Wartung.

## Plattformen im Überblick

| Merkmal | Apple Silicon | PC ohne dedizierte GPU | PC mit dedizierter GPU |
|---|---|---|---|
| Speicher für Modelle | Unified Memory, gemeinsam mit dem System | Arbeitsspeicher | VRAM, Auslagerung in den Arbeitsspeicher möglich |
| Begrenzender Faktor | Bandbreite und Rechenleistung | Meist die Bandbreite | Meist die Größe des VRAM |
| Erweiterbarkeit | Speicher nicht nachrüstbar | Speicher häufig nachrüstbar | Grafikkarte austauschbar oder ergänzbar |
| Typische Stärke | Größere Modelle bei geringer Leistungsaufnahme | Niedrige Einstiegskosten | Hohe Geschwindigkeit, solange das Modell in den VRAM passt |
| Status in dieser Arbeit | Geplant, siehe [Mac mini](31-umsetzung-mac-mini.md) | Mögliche Erweiterung | Mögliche Erweiterung |

PCs mit integrierter Grafik und gemeinsam genutztem, breit angebundenem Speicher
liegen zwischen diesen Gruppen und werden bei Bedarf gesondert betrachtet.

## Auswahl der ersten Plattform

Die erste Umsetzung erfolgt auf einem Mac mini mit Apple Silicon. Der gemeinsame
Speicher erlaubt Modelle, die den Grafikspeicher vieler einzelner Grafikkarten
überschreiten. Gleichzeitig eignet sich das kompakte Gerät für den dauerhaften
Betrieb ohne Monitor und Tastatur.

Ob diese Erwartungen zutreffen, wird anhand der Messungen bewertet.
