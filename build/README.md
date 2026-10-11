# PDF und ODT erzeugen

Das Skript fügt die nummerierten Kapitel aus `docs/` zu einem Dokument zusammen.

## Voraussetzungen

Benötigt wird nur Docker. Pandoc und Typst laufen im Container und müssen nicht
installiert werden. Das Image `pandoc/typst` (rund 92 MB) wird beim ersten Aufruf
automatisch geladen. Seine Version ist in `build.sh` festgelegt.

Unter Windows mit WSL gibt es zwei Möglichkeiten:

- **Docker Engine direkt in der WSL-Distribution:** Docker Desktop ist dann nicht
  nötig. Der Docker-Dienst muss laufen und der eigene Benutzer darauf zugreifen
  dürfen, zum Beispiel über die Gruppe `docker`.
- **Docker Desktop:** Die Integration für die verwendete Distribution muss aktiv
  sein: *Settings → Resources → WSL integration*.

Ob Docker bereit ist, zeigt `docker info`.

## Verwendung

```bash
build/build.sh        # PDF und ODT
build/build.sh pdf    # nur PDF
build/build.sh odt    # nur ODT
```

Die Ergebnisse liegen in `dist/` und werden nicht versioniert.

Das Inhaltsverzeichnis im ODT ist nach dem Öffnen zunächst leer. LibreOffice füllt
es über *Extras → Aktualisieren → Verzeichnisse und Tabellen*. Im PDF ist es immer
vollständig.

## Dateien

| Datei | Aufgabe |
|---|---|
| `build.sh` | Ablauf und Aufrufe im Container |
| `chapters.lua` | Kapitel zusammenfügen, Links und Tabellen anpassen |
| `metadata.yaml` | Titel, Untertitel und Sprache |
| `style.typ` | Gestaltung des PDF |
| `reference.odt` | Formatvorlage des ODT, in LibreOffice bearbeitbar |

Neue Kapitel werden anhand ihrer Nummer automatisch eingeordnet. Datei `00` wird
zum Abstract, Dateien ab `90` erhalten keine Kapitelnummer. Links auf fehlende
Kapitel oder Überschriften brechen den Vorgang mit einer Meldung ab.

## Lizenz

Alle Dateien in diesem Ordner stehen unter der [GPL 2.0 oder neuer](LICENSE)
(`GPL-2.0-or-later`), Copyright 2026 RoyBilbao.

`reference.odt` ist eine angepasste Fassung der Standardvorlage von
[Pandoc](https://github.com/jgm/pandoc), Copyright John MacFarlane. Geändert wurden
2026 Seitenformat, Überschriften, Kapitelnummerierung, Seitenumbrüche und Tabellen.

Die erzeugten Dokumente in `dist/` stehen wie die Texte unter
[CC BY 4.0](../LICENSE).
