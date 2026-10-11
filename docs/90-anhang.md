# Anhang

## Beispiel einer kontrollierten NAS-Anbindung

### Zweck

Dieser Abschnitt beschreibt beispielhaft, wie ein externer Datenspeicher, etwa ein
NAS, einer KI-Umgebung kontrolliert zur Verfügung gestellt werden kann. Das NAS ist
keine Voraussetzung der Grundinstallation.

### Grundsatz

Ein NAS sollte nicht pauschal in die Agenten-VM eingebunden werden. Stattdessen wird
ein eigener Datenbereich mit einem dedizierten Benutzer und minimalen Rechten
bereitgestellt.

### Bereitstellungsvarianten

1. **Dateiübergabe:** Der Benutzer kopiert ausgewählte Dateien in einen
   Eingangsordner.
2. **Read-only-Freigabe:** Ein Dienst erhält Leserechte auf einen klar abgegrenzten
   Datenbestand.
3. **Vermittelnder Dateidienst:** Ein Dienst stellt nur geprüfte Dateioperationen
   bereit.
4. **Dedizierte Austauschfreigabe:** Ein separates Verzeichnis wird mit eng
   begrenzten Rechten eingebunden.

Die Wahl hängt vom Schutzbedarf, der gewünschten Automatisierung und den technischen
Fähigkeiten des Speichersystems ab.

### Sicherheitsregeln

- Keine pauschale Freigabe bestehender NAS-Verzeichnisse.
- Dedizierter Benutzer statt persönlichem Administrator.
- Rechte nach dem Prinzip der geringsten Rechte.
- Schreibrechte nur auf ausdrücklich vorgesehene Zielbereiche.
- Originaldaten möglichst schreibgeschützt halten.
- Sicherung und Wiederherstellung vor automatisierten Änderungen prüfen.
- Zugriffe protokollieren.

## Glossar

| Begriff | Erklärung |
|---|---|
| Agent | Anwendung, die ein Modell mit Werkzeugen und Aktionen verbindet |
| API | Programmierschnittstelle zur Kommunikation zwischen Softwarekomponenten |
| Container | Isolierte Ausführungsumgebung für Anwendungen, die typischerweise den Kernel des Host-Systems teilt |
| Geringste Rechte (Least Privilege) | Prinzip, nach dem ein Benutzer oder Prozess nur die minimal notwendigen Rechte erhält |
| Host | System, auf dem die LLM-Laufzeit arbeitet |
| Inferenz | Anwendung eines trainierten Modells auf eine Eingabe |
| Kontextfenster | Anzahl der Token, die ein Modell gleichzeitig berücksichtigen kann |
| KV-Cache | Speicher für Zwischenergebnisse bereits verarbeiteter Token |
| LLM | Large Language Model; großes Sprachmodell |
| MoE | Mixture of Experts; Modellarchitektur, die je Token nur einen Teil der Gewichte nutzt |
| Parameter | Im Training gelernte Zahlenwerte eines Modells, auch Gewichte genannt |
| Prompt Injection | Manipulation eines Modells durch speziell formulierte Eingaben oder Inhalte |
| Quantisierung | Speicherung der Gewichte mit geringerer Genauigkeit |
| Sandbox | Technisch eingeschränkte Ausführungsumgebung |
| SSH | Verschlüsseltes Protokoll für Fernzugriff und Administration |
| Token | Kleinste Texteinheit, die ein Sprachmodell verarbeitet |
| Unified Memory | Gemeinsam von CPU und GPU genutzter Speicher |
| VM | Virtuelle Maschine mit eigenem Gastbetriebssystem |
| VRAM | Eigener Speicher einer Grafikkarte |

## Quellenverzeichnis

Das Quellenverzeichnis wird während der technischen Ausarbeitung ergänzt. Vorrangig
sollen offizielle Dokumentationen verwendet werden.

Vorgesehene Quellenbereiche:

- Apple Platform Security und macOS-Benutzerhandbuch;
- Apple-Dokumentation zu FileVault, Firewall und entfernter Anmeldung;
- Dokumentation der ausgewählten LLM-Laufzeit;
- Dokumentation von Open WebUI;
- Dokumentation der eingesetzten Virtualisierungslösung und Linux-Distribution;
- Dokumentation der eingesetzten Agenten- und Werkzeugkomponenten;
- Veröffentlichungen zu Quantisierung und Inferenzleistung.
