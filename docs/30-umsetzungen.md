# Umsetzungen

Dieses Kapitel beschreibt, was für alle konkreten Umsetzungen gilt. Jede Plattform
erhält anschließend ein eigenes Kapitel.

## Übersicht

| Plattform | Kapitel | Status |
|---|---|---|
| Mac mini mit Apple Silicon | [Umsetzung auf dem Mac mini](31-umsetzung-mac-mini.md) | Geplant |
| PC ohne dedizierte GPU | Noch nicht vorhanden | Mögliche Erweiterung |
| PC mit dedizierter GPU | Noch nicht vorhanden | Mögliche Erweiterung |

## Vorgehen

Jede Umsetzung folgt möglichst derselben Reihenfolge:

1. Ersteinrichtung des Betriebssystems und Updates;
2. Systemabsicherung, Festplattenverschlüsselung und Firewall;
3. Benutzerkonten und Rechte;
4. Netzwerk und SSH;
5. Betrieb ohne Monitor und Tastatur (Headless-Betrieb);
6. Installation und Test der LLM-Laufzeit;
7. Installation und Absicherung der Weboberfläche;
8. Aufbau des lokalen Arbeitsbereichs;
9. Einrichtung und Prüfung der Linux-VM;
10. kontrollierte Agenten- und Werkzeugfunktionen;
11. Erprobung der Anwendungsfälle;
12. Überwachung, Sicherung, Tests und Abnahme.

Die Reihenfolge kann sich ändern, wenn technische Prüfungen dies erforderlich
machen. Sicherheits- und Rechtefragen müssen jedoch vor der Freigabe von
Agentenwerkzeugen geklärt sein.

## Dokumentation von Änderungen

Für jede relevante Änderung werden nach Möglichkeit festgehalten:

- Zeitpunkt und betroffene Komponente;
- Zweck und Begründung;
- verwendete Befehle;
- geänderte Konfigurationsdateien;
- Berechtigungen;
- Testergebnis;
- gegebenenfalls das Rückbauverfahren.

## Betrieb, Wartung und Wiederherstellung

Je Plattform zu dokumentieren sind:

- Betriebssystem- und Sicherheitsupdates;
- Updates der LLM-Laufzeit und Weboberfläche;
- Updates der Linux-VM und ihrer Werkzeuge;
- Modellversionen und Modellprüfsummen, soweit verfügbar;
- Konfigurationssicherung;
- Sicherung der Arbeitsdaten;
- Wiederherstellung der VM;
- Wiederherstellung nach Ausfall des Hosts;
- Protokollierung und Speicherüberwachung.

Eine Sicherung der Modelle allein ist nicht ausreichend. Auch Konfigurationen,
Benutzer- und Rechteinformationen sowie wichtige Arbeitsdaten müssen
berücksichtigt werden.

## Tests und Abnahme

### Funktionstests

- Zugriff auf die Weboberfläche von einem Client;
- erfolgreiche Modellanfrage;
- SSH-Administration;
- Neustart und automatischer Dienststart;
- Ausführung einer Testaufgabe in der VM.

### Sicherheitstests

- Zugriff des Dienstkontos auf fremde Benutzerverzeichnisse;
- Zugriff der VM auf nicht freigegebene Host-Verzeichnisse;
- Erreichbarkeit nicht benötigter Netzwerkdienste;
- Versuch einer nicht erlaubten Dateioperation;
- Verhalten bei manipulierten Eingabedokumenten;
- Nachvollziehbarkeit und Protokollierung von Aktionen.

Tests werden nur in eigens dafür vorgesehenen Testverzeichnissen und mit
ungefährlichen Beispieldaten durchgeführt.

### Abnahmekriterien

Ein Umsetzungsschritt gilt erst dann als abgeschlossen, wenn er dokumentiert ist
und die zugehörigen Prüfungen erfolgreich durchgeführt wurden.
