# LLM-Workstation

Konzeption, Aufbau und Vergleich lokaler Systeme für den Betrieb großer
Sprachmodelle (LLMs).

**[Zur Dokumentation](docs/README.md)**

## Worum geht es?

Dieses Projekt dokumentiert im Stil einer Studienarbeit, wie sich eine eigene LLM
lokal und kontrolliert betreiben lässt. Es beginnt mit den Grundlagen, entwickelt
daraus ein hardwareneutrales Architektur- und Sicherheitskonzept und setzt dieses
anschließend auf konkreter Hardware um.

Die wichtigsten Grundsätze:

- **Lokal:** Modelle laufen auf eigener Hardware im eigenen Netzwerk.
- **Getrennt:** Das Sprachmodell und die Ausführung von Aktionen sind voneinander
  isoliert.
- **Technisch abgesichert:** Ein Prompt ist keine Sicherheitsgrenze. Rechte werden
  außerhalb des Modells durchgesetzt.
- **Nachvollziehbar:** Planung, Umsetzung und Tests werden klar unterschieden.

## Stand

| Bereich | Status |
|---|---|
| Grundlagen und Konzept | Entwurf |
| [Umsetzung auf dem Mac mini](docs/31-umsetzung-mac-mini.md) | Geplant |
| [Benchmarks](docs/50-benchmarks.md) | Methodik im Entwurf, noch keine Messungen |
| PC ohne und mit dedizierter GPU | Mögliche Erweiterung |

## Einstieg

- **Neu im Thema:** [Grundlagen](docs/02-grundlagen.md)
- **Aufbau des Systems:** [Architektur](docs/03-architektur.md) und
  [Sicherheitskonzept](docs/04-sicherheitskonzept.md)
- **Konkrete Einrichtung:** [Umsetzung auf dem Mac mini](docs/31-umsetzung-mac-mini.md)
- **Hardware im Vergleich:** [Hardwareplattformen](docs/05-hardwareplattformen.md)

## Lizenz

- **Dokumentation:** [CC BY 4.0](LICENSE). Das gilt für Texte, Abbildungen,
  Messergebnisse und Codebeispiele sowie für die daraus erzeugten PDF- und
  ODT-Dateien. Weitergabe und Bearbeitung sind erlaubt, wenn „RoyBilbao“ als Urheber
  genannt, die Lizenz verlinkt und Änderungen kenntlich gemacht werden.
- **Werkzeuge in `build/`:** [GPL 2.0 oder neuer](build/LICENSE).

## English summary

This project documents how to run large language models locally, written in German
in the style of a study thesis. It covers the fundamentals, a hardware-independent
architecture and security concept, and a reference implementation on an Apple Mac
mini. Benchmarks and comparisons with PCs and dedicated GPUs are intended to
follow. The implementation is currently in the planning stage.

The documentation, including its code examples, is licensed under CC BY 4.0. The
tools in `build/` are licensed under GPL 2.0 or later.
