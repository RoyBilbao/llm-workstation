# Einleitung und Zielsetzung

## Motivation

Große Sprachmodelle können bei Wissensarbeit, Softwareentwicklung und der Analyse
digitaler Inhalte unterstützen. Werden sie lokal betrieben, können
Datenverarbeitung und Inferenz innerhalb der eigenen IT-Umgebung stattfinden.
Dadurch lassen sich Datenflüsse besser kontrollieren als bei einer
ausschließlichen Nutzung externer Cloud-Dienste.

Ein lokaler Betrieb beseitigt Sicherheitsrisiken jedoch nicht automatisch: Auch
lokale Systeme benötigen ein Berechtigungs-, Netzwerk-, Update- und
Sicherheitskonzept.

## Ziel der Arbeit

Ziel ist der Aufbau einer lokalen KI-Workstation, die:

- Sprachmodelle lokal ausführt;
- von unterschiedlichen Client-Betriebssystemen über das Netzwerk genutzt werden
  kann;
- eine browserbasierte Oberfläche und definierte Programmierschnittstellen
  bereitstellt;
- den direkten Dateisystemzugriff der LLM-Laufzeit minimiert;
- Agenten und ausführbare Werkzeuge in einer gesonderten Umgebung betreibt;
- nur ausdrücklich freigegebene Daten und Funktionen zugänglich macht;
- nachvollziehbar protokolliert und wartbar ist.

Darüber hinaus soll die Arbeit verschiedene Hardwareplattformen nachvollziehbar
vergleichbar machen.

## Abgrenzung und Nicht-Ziele

In der ersten Ausbaustufe sind folgende Punkte ausdrücklich nicht vorgesehen:

- kein unbeschränkter Zugriff der KI auf persönliche Benutzerverzeichnisse;
- kein Zugriff auf bestehende Foto-, Video-, Musik- oder Git-Archive;
- keine automatische Veränderung von Originaldateien;
- keine Veröffentlichung von Verwaltungs- oder Modell-APIs im Internet;
- keine autonome Ausführung beliebiger Shell-Befehle auf dem Host;
- keine Annahme, dass ein Prompt oder eine Systemanweisung eine technische
  Sicherheitsgrenze darstellt.

## Aufbau der Arbeit

Die Arbeit führt vom Allgemeinen zum Konkreten:

1. Die [Grundlagen](02-grundlagen.md) klären Begriffe und technische
   Zusammenhänge und zeigen, welche Daten heutige KI-Werkzeuge erreichen können.
2. [Architektur](03-architektur.md) und
   [Sicherheitskonzept](04-sicherheitskonzept.md) beschreiben das Gesamtkonzept
   unabhängig von einer bestimmten Hardware.
3. Die [Hardwareplattformen](05-hardwareplattformen.md) werden anhand
   gemeinsamer Kriterien eingeordnet.
4. Die [Umsetzungen](30-umsetzungen.md) übertragen das Konzept auf konkrete
   Systeme, zuerst auf den [Mac mini](31-umsetzung-mac-mini.md).
5. Die [Benchmarks](50-benchmarks.md) vergleichen die Plattformen.
6. Das [Fazit](80-fazit.md) bewertet die Ergebnisse, der
   [Anhang](90-anhang.md) enthält ergänzendes Material.

## Quellenangaben

Belege stehen in eckigen Klammern, zum Beispiel [[Kwon23]](90-anhang.md#quellenverzeichnis), und führen zum
[Quellenverzeichnis](90-anhang.md#quellenverzeichnis). Aussagen ohne Beleg sind
Allgemeinwissen, eigene Überlegungen oder Entscheidungen dieser Arbeit.

## Statuskennzeichnung

Die Arbeit unterscheidet durchgehend zwischen Planung und Umsetzung:

| Status | Bedeutung |
|---|---|
| Geplant | Konzeptionell vorgesehen, noch nicht umgesetzt |
| In Arbeit | Umsetzung begonnen |
| Implementiert | Konfiguration wurde vorgenommen |
| Geprüft | Zugehörige Tests wurden durchgeführt |
| Abgeschlossen | Umsetzung, Dokumentation und Prüfung sind vollständig |
