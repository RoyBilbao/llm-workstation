# Abstract

Diese Arbeit beschreibt die Konzeption und schrittweise Implementierung einer
lokalen LLM-Workstation. Ziel ist eine leistungsfähige, lokal betriebene
KI-Umgebung, die über das Netzwerk von unterschiedlichen Client-Systemen aus
genutzt werden kann. Im Mittelpunkt stehen die lokale Inferenz großer
Sprachmodelle (Large Language Models, LLMs), eine browserbasierte
Bedienoberfläche sowie die spätere kontrollierte Ausführung von Aufgaben durch
KI-Agenten.

Ein wesentliches Gestaltungsziel ist die Trennung zwischen der Inferenz eines
Sprachmodells und der Ausführung von Aktionen. Das Sprachmodell erhält keine
direkten Rechte zum Lesen, Verändern oder Löschen von Dateien und keine
unmittelbare Möglichkeit, Betriebssystembefehle auszuführen. Funktionen wie
Dateiverarbeitung, Softwareentwicklung oder die Nutzung von
Kommandozeilenwerkzeugen werden ausschließlich über eine gesonderte,
kontrollierte Ausführungsschicht bereitgestellt.

Für autonome oder teilautonome Agenten wird als Zielarchitektur eine separate
Linux-Umgebung in einer virtuellen Maschine (VM) untersucht. Das LLM läuft als
eigener Dienst auf dem Host und wird über eine eng begrenzte Schnittstelle
angesprochen. Wie stark die Isolation tatsächlich ist, hängt von der
Konfiguration der VM, ihren Netzwerkregeln, den freigegebenen Verzeichnissen und
den bereitgestellten Schnittstellen ab.

Die Arbeit behandelt zunächst die Grundlagen und entwickelt daraus ein
hardwareneutrales Architektur- und Sicherheitskonzept. Darauf folgt die konkrete
Umsetzung. Erste Referenzimplementierung ist ein Apple Mac mini mit Apple
Silicon. Weitere Plattformen, etwa PCs mit und ohne dedizierte Grafikkarte,
können ergänzt und anhand einer gemeinsamen Benchmark-Methodik verglichen werden.

**Status:** Die Architektur ist geplant. Installationsschritte gelten erst dann
als umgesetzt, wenn sie auf dem Zielsystem durchgeführt, dokumentiert und
erfolgreich getestet wurden.
