---
lang: de-DE
status: Entwurf -- geplant, noch nicht implementiert
subtitle: Technische Studienarbeit und Installationsdokumentation
title: Konzeption und Implementierung einer lokalen LLM-Workstation auf
  Apple Silicon
version: 0.1 -- Konzeption
---

# Deckblatt

**Arbeitstitel:** Konzeption und Implementierung einer lokalen
LLM-Workstation auf Apple Silicon\
**Untertitel:** Sicherheitsarchitektur, lokale KI-Inferenz und
kontrollierte Agentenausführung\
**Dokumenttyp:** Technische Studienarbeit und praktische
Installationsdokumentation\
**Version:** 0.1 -- Konzeption\
**Stand:** 7. September 2026

**Zielplattform:** Apple Mac mini mit Apple Silicon M5 Pro, 64 GB
Unified Memory und 512 GB SSD\
**Client:** Plattformunabhängig; Windows, macOS und Linux sind mögliche
Beispiele\
**Datenspeicherung:** Zunächst lokaler, explizit freigegebener
Arbeitsbereich; externe Speicherquellen optional

------------------------------------------------------------------------

# Abstract

Diese Arbeit beschreibt die Konzeption und schrittweise Implementierung
einer lokalen LLM-Workstation auf Basis eines Apple Mac mini mit Apple
Silicon. Ziel ist eine leistungsfähige, lokal betriebene KI-Umgebung,
die über eine Netzwerkverbindung von unterschiedlichen Client-Systemen
aus genutzt werden kann. Im Mittelpunkt stehen die lokale Inferenz
großer Sprachmodelle (Large Language Models, LLMs), eine browserbasierte
Bedienoberfläche sowie die spätere kontrollierte Ausführung von Aufgaben
durch KI-Agenten.

Ein wesentliches Gestaltungsziel ist die Trennung zwischen der Inferenz
eines Sprachmodells und der Ausführung von Aktionen. Das Sprachmodell
soll zunächst keine direkten Rechte zum Lesen, Verändern oder Löschen
von Dateien und keine unmittelbaren Möglichkeiten zur Ausführung von
Betriebssystembefehlen erhalten. Funktionen wie Dateiverarbeitung,
Softwareentwicklung oder die Nutzung von Kommandozeilenwerkzeugen sollen
ausschließlich über eine gesonderte, kontrollierte Ausführungsschicht
bereitgestellt werden.

Für autonome oder teilautonome Agenten wird als Zielarchitektur eine
separate Linux-Umgebung in einer virtuellen Maschine untersucht. Das LLM
kann dabei als eigener Dienst auf macOS laufen und über eine eng
begrenzte Schnittstelle angesprochen werden. Die virtuelle Maschine
stellt die Ausführungsumgebung für Agenten und Werkzeuge bereit. Die
konkrete Stärke der Isolation hängt von der Konfiguration der VM, ihrer
Netzwerkregeln, den freigegebenen Verzeichnissen und den
bereitgestellten Schnittstellen ab.

Die Dokumentation behandelt zunächst die begrifflichen und technischen
Grundlagen, anschließend das Sicherheits- und Berechtigungskonzept unter
macOS, den Fernzugriff, die Installation der KI-Komponenten sowie
Betrieb, Tests und Wartung. Externe Speicher wie ein NAS werden nicht
als Voraussetzung der Grundinstallation betrachtet, sondern in einem
Anhang als Beispiel für eine kontrollierte Datenbereitstellung
beschrieben.

**Status:** Dieses Dokument beschreibt eine geplante Architektur.
Installationsschritte gelten erst dann als umgesetzt, wenn sie auf dem
Zielsystem durchgeführt und dokumentiert sowie anschließend erfolgreich
getestet wurden.

------------------------------------------------------------------------

# Inhaltsverzeichnis

1.  [Einleitung und Zielsetzung](#1-einleitung-und-zielsetzung)
2.  [Grundlagen: LLMs, Agenten und
    Isolationstechnologien](#2-grundlagen-llms-agenten-und-isolationstechnologien)
3.  [Architektur und abstraktes
    Gesamtkonzept](#3-architektur-und-abstraktes-gesamtkonzept)
4.  [Benutzer-, Rechte- und Sicherheitskonzept unter
    macOS](#4-benutzer-rechte-und-sicherheitskonzept-unter-macos)
5.  [Netzwerkarchitektur und Fernzugriff über
    SSH](#5-netzwerkarchitektur-und-fernzugriff-über-ssh)
6.  [Vorbereitung und Grundkonfiguration des Mac
    mini](#6-vorbereitung-und-grundkonfiguration-des-mac-mini)
7.  [Installation und Konfiguration der
    LLM-Laufzeit](#7-installation-und-konfiguration-der-llm-laufzeit)
8.  [Weboberfläche und API-Zugriff](#8-weboberfläche-und-api-zugriff)
9.  [Agentenausführung in einer separaten
    Linux-VM](#9-agentenausführung-in-einer-separaten-linux-vm)
10. [Kontrollierter Daten- und
    Werkzeugzugriff](#10-kontrollierter-daten-und-werkzeugzugriff)
11. [Anwendungsfälle](#11-anwendungsfälle)
12. [Betrieb, Wartung, Backup und
    Wiederherstellung](#12-betrieb-wartung-backup-und-wiederherstellung)
13. [Tests, Sicherheitsprüfung und
    Abnahme](#13-tests-sicherheitsprüfung-und-abnahme)
14. [Fazit und Ausblick](#14-fazit-und-ausblick)

-   [Anhang A: Beispiel einer kontrollierten
    NAS-Anbindung](#anhang-a-beispiel-einer-kontrollierten-nas-anbindung)
-   [Anhang B: Installations- und
    Konfigurationsprotokoll](#anhang-b-installations--und-konfigurationsprotokoll)
-   [Anhang C: Glossar](#anhang-c-glossar)
-   [Anhang D: Quellenverzeichnis](#anhang-d-quellenverzeichnis)

------------------------------------------------------------------------

# 1. Einleitung und Zielsetzung

## 1.1 Motivation

Große Sprachmodelle können bei Wissensarbeit, Softwareentwicklung und
der Analyse digitaler Inhalte unterstützen. Werden sie lokal betrieben,
können Datenverarbeitung und Inferenz innerhalb der eigenen IT-Umgebung
stattfinden. Dadurch lassen sich Datenflüsse besser kontrollieren als
bei einer ausschließlichen Nutzung externer Cloud-Dienste. Ein lokaler
Betrieb beseitigt Sicherheitsrisiken jedoch nicht automatisch: Auch
lokale Systeme benötigen ein Berechtigungs-, Netzwerk-, Update- und
Sicherheitskonzept.

## 1.2 Ziel der Arbeit

Ziel ist der Aufbau einer lokalen KI-Workstation, die:

-   Sprachmodelle lokal auf dem Mac mini ausführt;
-   von unterschiedlichen Client-Betriebssystemen über das Netzwerk
    genutzt werden kann;
-   eine browserbasierte Oberfläche und definierte
    Programmierschnittstellen bereitstellt;
-   den direkten Dateisystemzugriff der LLM-Laufzeit minimiert;
-   Agenten und ausführbare Werkzeuge in einer gesonderten Umgebung
    betreibt;
-   nur ausdrücklich freigegebene Daten und Funktionen zugänglich macht;
-   nachvollziehbar protokolliert und wartbar ist.

## 1.3 Ausgangshardware

  -----------------------------------------------------------------------
  Komponente                          Ausgangskonfiguration
  ----------------------------------- -----------------------------------
  System                              Apple Mac mini

  Prozessor                           Apple M5 Pro

  Arbeitsspeicher                     64 GB Unified Memory

  Interner Speicher                   512 GB SSD

  Netzwerk                            Ethernet

  Bedienung                           Im Regelbetrieb remote; lokale
                                      Peripherie für Einrichtung und
                                      Wartung
  -----------------------------------------------------------------------

Die tatsächliche Geräte- und Betriebssystemkonfiguration wird bei der
Inbetriebnahme verifiziert und im Konfigurationsprotokoll festgehalten.

## 1.4 Client-Unabhängigkeit

Der Client ist kein festgelegter Bestandteil der Serverarchitektur.
Grundsätzlich kann jedes geeignete System verwendet werden, das über das
Netzwerk einen Browser oder einen SSH-Client bereitstellt. Beispiele
sind Windows, macOS und Linux.

Die konkrete Einrichtung eines Clients wird als Beispiel in einem
späteren Kapitel dokumentiert. Die Serverseite soll nicht von einem
bestimmten Client-Betriebssystem abhängen.

## 1.5 Abgrenzung und Nicht-Ziele

In der ersten Ausbaustufe sind folgende Punkte ausdrücklich nicht
vorgesehen:

-   kein unbeschränkter Zugriff der KI auf persönliche
    Benutzerverzeichnisse;
-   kein Zugriff auf bestehende Foto-, Video-, Musik- oder Git-Archive;
-   keine automatische Veränderung von Originaldateien;
-   keine Veröffentlichung von Verwaltungs- oder Modell-APIs im
    Internet;
-   keine autonome Ausführung beliebiger Shell-Befehle auf dem
    macOS-Host;
-   keine Annahme, dass ein Prompt oder eine Systemanweisung eine
    technische Sicherheitsgrenze darstellt.

------------------------------------------------------------------------

# 2. Grundlagen: LLMs, Agenten und Isolationstechnologien

Dieses Kapitel führt die Begriffe ein, die für die spätere Architektur
und Sicherheitsbewertung benötigt werden.

## 2.1 Was ist ein LLM?

Ein Large Language Model (LLM), auf Deutsch großes Sprachmodell, ist ein
maschinelles Lernmodell, das auf großen Datenmengen trainiert wurde und
auf Basis einer Eingabe eine passende Ausgabe erzeugt. Typische Aufgaben
sind Textverständnis, Zusammenfassung, Übersetzung, Klassifikation,
Programmierhilfe und Codegenerierung.

Ein LLM ist zunächst ein Modell zur Verarbeitung und Erzeugung von
Informationen. Es besitzt nicht automatisch Zugriff auf Dateien,
Netzwerkressourcen oder Betriebssystemfunktionen. Solche Fähigkeiten
entstehen erst, wenn eine umgebende Anwendung entsprechende
Schnittstellen oder Werkzeuge bereitstellt.

## 2.2 Inferenz und Modelllaufzeit

Als Inferenz wird die Anwendung eines trainierten Modells auf eine
konkrete Eingabe bezeichnet. Eine Modelllaufzeit lädt das Modell,
verwaltet dessen Ressourcen und stellt eine Schnittstelle bereit, über
die Eingaben übermittelt und Ausgaben abgerufen werden können.

Beispiele für lokale Laufzeitumgebungen sind Ollama und MLX-basierte
Lösungen. Die Auswahl wird in Kapitel 7 anhand von
Hardwareunterstützung, Modellkompatibilität, Bedienbarkeit, API und
Wartbarkeit begründet.

## 2.3 Was ist ein Agent?

Ein KI-Agent ist eine Anwendung, die ein Modell zur Planung oder
Entscheidungsunterstützung nutzt und zusätzlich Werkzeuge ausführen
kann. Werkzeuge können beispielsweise Dateizugriffe, Suchfunktionen,
Git-Kommandos, Skripte oder Testläufe sein.

Ein Agent besteht daher nicht nur aus dem LLM. Zur Agentenarchitektur
gehören mindestens:

-   ein Modellzugang;
-   eine Steuerungs- bzw. Orchestrierungskomponente;
-   eine Auswahl verfügbarer Werkzeuge;
-   eine Berechtigungsprüfung;
-   eine Ausführungsumgebung;
-   eine Protokollierung der Aktionen.

Die Bereitstellung eines Werkzeugs bedeutet nicht, dass jede vom Modell
vorgeschlagene Aktion ausgeführt werden darf. Die Anwendung muss die
Aktion unabhängig prüfen und gegebenenfalls eine menschliche Freigabe
verlangen.

## 2.4 Unterschied zwischen LLM und Agent

  -----------------------------------------------------------------------
  Eigenschaft             LLM allein              Agent mit Werkzeugen
  ----------------------- ----------------------- -----------------------
  Text erzeugen           Ja                      Über das angebundene
                                                  LLM

  Inhalte analysieren     Ja, soweit sie als      Ja
                          Eingabe bereitgestellt  
                          werden                  

  Dateien selbstständig   Nicht ohne              Möglich, wenn ein
  lesen                   bereitgestellte         Dateitool freigegeben
                          Schnittstelle           ist

  Dateien verändern       Nicht ohne              Möglich, wenn ein
                          bereitgestellte         Schreibwerkzeug
                          Schnittstelle           freigegeben ist

  Shell-Befehle ausführen Nicht allein            Möglich, wenn ein
                                                  entsprechendes Werkzeug
                                                  vorhanden ist

  Berechtigungen          Nicht Aufgabe des       Muss durch die
  erzwingen               Modells                 umgebende Software und
                                                  das Betriebssystem
                                                  erfolgen
  -----------------------------------------------------------------------

## 2.5 Was ist eine Sandbox?

Eine Sandbox ist eine technische Ausführungsumgebung, die Programme oder
Prozesse auf bestimmte Ressourcen und Aktionen beschränkt. Dazu können
Dateisystemzugriffe, Netzwerkverbindungen, Gerätezugriffe und
Prozessrechte gehören.

Der Begriff bezeichnet keine einzelne Technologie. Die tatsächliche
Schutzwirkung hängt davon ab, welche Ressourcen freigegeben sind und ob
die Isolationsgrenze korrekt umgesetzt wurde.

Eine Sandbox sollte nach dem Prinzip der geringsten Rechte gestaltet
werden: Ein Prozess erhält nur die Rechte, die er für seine konkrete
Aufgabe benötigt.

## 2.6 Was ist ein Container?

Ein Container bündelt eine Anwendung mit ihren Laufzeitabhängigkeiten
und isoliert bestimmte Aspekte ihrer Ausführung. Container teilen sich
in der Regel den Kernel des zugrunde liegenden Betriebssystems. Sie sind
deshalb nicht mit einer vollständig eigenständigen virtuellen Maschine
gleichzusetzen.

Container können für reproduzierbare Anwendungen und begrenzte
Ausführungsumgebungen nützlich sein. Ihre Sicherheitswirkung hängt unter
anderem von Benutzerrechten, Capabilities, Mounts, Netzwerkregeln und
der Container-Laufzeit ab.

Auf macOS laufen Linux-Container üblicherweise innerhalb einer Linux-VM.
Freigegebene Host-Verzeichnisse und Schnittstellen müssen daher
besonders sorgfältig konfiguriert werden.

## 2.7 Was ist eine virtuelle Maschine?

Eine virtuelle Maschine (VM) stellt einen eigenständigen virtuellen
Computer mit einem eigenen Gastbetriebssystem bereit. Auf dem Mac mini
kann beispielsweise eine Linux-VM betrieben werden.

Die VM bildet eine zusätzliche Isolationsgrenze gegenüber Prozessen, die
direkt auf macOS laufen. Sie ist jedoch keine absolute
Sicherheitsgarantie. Risiken können unter anderem durch gemeinsam
genutzte Ordner, Netzwerkfreigaben, Zwischenablagen, Geräteweitergabe,
Fehlkonfigurationen oder Schwachstellen der Virtualisierungssoftware
entstehen.

## 2.8 Warum LLM und Agent getrennt werden

Die geplante Architektur trennt zwei Aufgaben:

1.  **Inferenz:** Das LLM läuft als Dienst auf macOS. Es verarbeitet
    Anfragen und liefert Antworten bzw. strukturierte Vorschläge.
2.  **Aktion:** Ein Agent läuft in einer separaten Linux-VM. Er erhält
    nur die Werkzeuge und Datenzugriffe, die für eine Aufgabe
    ausdrücklich freigegeben wurden.

Die Kommunikation erfolgt über eine begrenzte API-Verbindung. Die VM
erhält keinen pauschalen Zugriff auf das macOS-Dateisystem. Es werden
nur die erforderlichen Schnittstellen und Daten bereitgestellt.

Diese Trennung reduziert die Auswirkungen einer fehlerhaften oder
manipulierten Agentenaktion. Sie schützt jedoch nicht automatisch vor
allen Risiken: Auch die API, die Datenübergabe, die VM-Konfiguration und
die freigegebenen Werkzeuge müssen abgesichert werden.

## 2.9 Prompt Injection und Vertrauensgrenzen

Prompt Injection bezeichnet den Versuch, ein Modell durch speziell
formulierte Inhalte zu unerwünschten Ausgaben oder Aktionen zu
verleiten. Solche Inhalte können beispielsweise in Dokumenten,
Webseiten, Quellcode oder E-Mails stehen.

Ein Systemprompt ist keine Zugriffskontrolle. Sicherheitsentscheidungen
müssen deshalb außerhalb des Modells durch Berechtigungsprüfungen,
erlaubte Werkzeuge, Pfadprüfungen, Netzwerkregeln und Freigabeprozesse
durchgesetzt werden.

------------------------------------------------------------------------

# 3. Architektur und abstraktes Gesamtkonzept

## 3.1 Architekturziele

Die Architektur soll lokale Inferenz, flexible Client-Nutzung und
kontrollierte Agentenausführung ermöglichen. Die Komponenten werden so
getrennt, dass ein Ausfall oder eine Fehlfunktion eines Agenten nicht
automatisch zu einem vollständigen Zugriff auf den macOS-Host führt.

## 3.2 Logische Komponenten

  ------------------------------------------------------------------------
  Komponente              Aufgabe                  Geplanter Ort
  ----------------------- ------------------------ -----------------------
  LLM-Laufzeit            Modelle laden und        macOS-Host
                          Inferenz bereitstellen   

  Modellablage            Lokale Modellgewichte    Interne SSD; Archiv
                          und Metadaten            optional extern

  Weboberfläche           Menschliche Interaktion  macOS-Host oder
                                                   gesonderter Dienst

  API                     Definierte Kommunikation Host, nur gezielt
                          zwischen Komponenten     erreichbar

  Agent/Orchestrator      Aufgaben planen und      Linux-VM
                          Werkzeuge aufrufen       

  Werkzeuge               Datei-, Git-, Shell- und Linux-VM
                          Testfunktionen           

  Arbeitsdaten            Explizit freigegebene    Zunächst lokaler,
                          Eingaben und Ergebnisse  begrenzter
                                                   Arbeitsbereich

  Client                  Browser- und             Beliebiges
                          Administrationszugriff   unterstütztes
                                                   Betriebssystem
  ------------------------------------------------------------------------

## 3.3 Datenfluss

Der vorgesehene Ablauf einer Agentenaufgabe:

1.  Ein Benutzer stellt über die Weboberfläche eine Aufgabe.
2.  Die Anwendung übermittelt die erforderlichen Eingaben an das LLM.
3.  Das LLM erzeugt eine Antwort oder einen strukturierten
    Handlungsvorschlag.
4.  Der Agent in der Linux-VM interpretiert den Vorschlag.
5.  Die Werkzeug- und Berechtigungsschicht prüft die angeforderte
    Aktion.
6.  Bei Bedarf wird eine menschliche Freigabe eingeholt.
7.  Nur die erlaubte Aktion wird ausgeführt.
8.  Ergebnis und Protokoll werden zurückgegeben.

## 3.4 Vertrauenszonen

Die Architektur unterscheidet mindestens folgende Zonen:

-   **Host-Zone:** macOS, Systemverwaltung und LLM-Laufzeit.
-   **Interaktionszone:** Weboberfläche und API-Zugriff.
-   **Agentenzone:** Linux-VM mit Agenten und Werkzeugen.
-   **Datenzone:** explizit freigegebene Arbeitsdaten.
-   **Externe Zone:** optionale Clients und externe Speicherquellen.

Die Übergänge zwischen den Zonen werden dokumentiert und technisch
beschränkt.

## 3.5 Client-Unabhängigkeit

Clients benötigen keine lokale Modellinstallation. Für die normale
Nutzung genügt grundsätzlich ein aktueller Browser und eine
Netzwerkverbindung zum freigegebenen Dienst. Für die Administration kann
ein SSH-Client verwendet werden.

------------------------------------------------------------------------

# 4. Benutzer-, Rechte- und Sicherheitskonzept unter macOS

## 4.1 Grundprinzipien

Die macOS-Konfiguration folgt dem Prinzip der geringsten Rechte.
Administrative Tätigkeiten, persönliche Nutzung und der Betrieb
technischer Dienste sollen voneinander getrennt werden.

## 4.2 Benutzerrollen

Vorgesehen sind mindestens:

  -----------------------------------------------------------------------
  Rolle                               Zweck
  ----------------------------------- -----------------------------------
  Administratorkonto                  Systeminstallation, Updates und
                                      administrative Änderungen

  Persönlicher                        Interaktive Wartung und
  Administrationsbenutzer             SSH-Administration

  Dienstbenutzer `ai-service`         Betrieb der dafür vorgesehenen
                                      KI-Dienste
  -----------------------------------------------------------------------

Die endgültige Anzahl der Konten und ihre Rechte werden vor der
Implementierung festgelegt. Ein Dienstkonto soll kein Administrator sein
und kein interaktives Arbeitskonto ersetzen.

## 4.3 Benutzer- und Systemverzeichnisse

Die relevanten Verzeichnisse werden in der Implementierungsphase anhand
des installierten macOS geprüft und dokumentiert. Dazu gehören
insbesondere:

-   `/Users`: Home-Verzeichnisse lokaler Benutzer;
-   `/Applications`: installierte Anwendungen;
-   `/Library`: systemweite und anwendungsbezogene Ressourcen;
-   `~/Library`: benutzerspezifische Anwendungsdaten und Einstellungen;
-   `/System`: geschützte Systembestandteile;
-   `/opt/homebrew`: üblicher Installationspfad von Homebrew auf Apple
    Silicon, sofern Homebrew verwendet wird.

Die Existenz eines Verzeichnisses bedeutet nicht, dass ein
Dienstbenutzer automatisch darauf zugreifen darf. Eigentümer, Gruppen,
POSIX-Rechte, ACLs und macOS-Datenschutzmechanismen sind gemeinsam zu
betrachten.

## 4.4 POSIX-Rechte und ACLs

Die klassischen POSIX-Rechte unterscheiden zwischen Eigentümer, Gruppe
und anderen Benutzern. Für jede Kategorie werden Lese-, Schreib- und
Ausführungsrechte definiert.

macOS unterstützt zusätzlich Access Control Lists (ACLs), mit denen
differenziertere Berechtigungen vergeben werden können. Bei der
Konfiguration ist zu vermeiden, dass unbeabsichtigte ACL-Einträge die
erwartete Zugriffsbeschränkung aufheben.

## 4.5 Home-Verzeichnis des Dienstkontos

Das Dienstkonto erhält ein eigenes Home-Verzeichnis. Anwendungsdaten,
Konfigurationen und temporäre Dateien sollen nicht im persönlichen
Home-Verzeichnis eines Administrators abgelegt werden.

Ein geplanter Arbeitsbereich könnte beispielsweise unter einem
dedizierten Pfad liegen. Der endgültige Pfad wird erst nach Prüfung der
Benutzer- und Rechtekonfiguration festgelegt.

## 4.6 macOS App Sandbox und Prozessrechte

Die App Sandbox ist ein von Apple bereitgestellter Mechanismus, der
insbesondere für entsprechend signierte und mit passenden Entitlements
konfigurierte Anwendungen relevant ist. Sie ist nicht automatisch für
jedes beliebige Kommandozeilenprogramm oder jeden lokal gestarteten
Dienst aktiv.

Daher darf die Planung nicht davon ausgehen, dass eine gewöhnliche
Installation von Ollama oder eines Agenten bereits durch die App Sandbox
eingeschränkt wird.

## 4.7 Sicherheitsgrenzen

Für die erste Ausbaustufe gelten folgende Regeln:

-   Das LLM erhält keine Administratorrechte.
-   Die LLM-Laufzeit erhält keine pauschalen Zugriffsrechte auf
    Benutzerverzeichnisse.
-   Agentenwerkzeuge werden nicht direkt auf dem macOS-Host mit
    weitreichenden Rechten ausgeführt.
-   Schreib- und Löschoperationen werden zunächst deaktiviert oder durch
    Freigaben geschützt.
-   Geheimnisse und Zugangsdaten werden nicht in Modellprompts oder
    ungeschützten Konfigurationsdateien abgelegt.

------------------------------------------------------------------------

# 5. Netzwerkarchitektur und Fernzugriff über SSH

## 5.1 Grundsätze

Der Mac mini wird im Heimnetz über Ethernet erreichbar gemacht. Die
konkrete IP-Adressierung wird dokumentiert. Bevorzugt wird eine
DHCP-Reservierung im Router oder DHCP-Server, damit die Adresse stabil
bleibt, ohne eine kollidierende manuelle Konfiguration am Host zu
erzeugen.

## 5.2 SSH

SSH (Secure Shell) ermöglicht eine verschlüsselte administrative
Verbindung zu einem entfernten System. Die Anmeldung soll bevorzugt über
kryptografische Schlüssel erfolgen.

Geplant sind:

-   Aktivierung der macOS-Funktion „Entfernte Anmeldung";
-   Beschränkung auf ausdrücklich berechtigte Benutzer;
-   Schlüsselpaar auf dem Administrationsclient;
-   passwortgeschützter privater Schlüssel;
-   Prüfung der Host-Identität;
-   Beschränkung des Zugriffs auf das lokale Netzwerk;
-   keine Router-Portfreigabe für SSH.

## 5.3 Client-Beispiele

Die Serverseite bleibt plattformunabhängig. Ein späteres Unterkapitel
beschreibt beispielhaft die Nutzung mit Windows OpenSSH. Entsprechende
SSH-Clients sind auch unter macOS und Linux verfügbar.

## 5.4 Headless-Betrieb

Nach erfolgreicher Einrichtung soll der Mac mini ohne dauerhaft
angeschlossenen Monitor, Tastatur und Maus betrieben werden können. Vor
dem Entfernen der Peripherie werden Fernzugriff, Neustartverhalten,
Netzwerkverfügbarkeit und Wartungsmöglichkeiten getestet.

------------------------------------------------------------------------

# 6. Vorbereitung und Grundkonfiguration des Mac mini

Dieses Kapitel wird während der tatsächlichen Einrichtung mit den
konkreten Schritten ergänzt.

Geplante Inhalte:

-   Ersteinrichtung von macOS;
-   Prüfung der Hardware- und Betriebssystemdaten;
-   Installation verfügbarer Sicherheitsupdates;
-   FileVault;
-   macOS-Firewall;
-   Benutzer- und Gruppenverwaltung;
-   Netzwerk- und Hostnamenkonfiguration;
-   SSH;
-   Energie- und Ruhezustandseinstellungen;
-   Verzeichnisstruktur;
-   Basisüberwachung.

Jeder Schritt erhält eine Kennzeichnung: **geplant**, **ausgeführt**,
**geprüft** oder **abgeschlossen**.

------------------------------------------------------------------------

# 7. Installation und Konfiguration der LLM-Laufzeit

## 7.1 Auswahlkriterien

Die Laufzeit wird anhand folgender Kriterien ausgewählt:

-   Unterstützung von Apple Silicon;
-   Modellkompatibilität;
-   Speicherverwaltung;
-   API-Verfügbarkeit;
-   Update- und Wartungsmodell;
-   nachvollziehbare Konfiguration;
-   Möglichkeit, den Netzwerkzugriff auf das erforderliche Minimum zu
    beschränken.

## 7.2 Kandidaten

Ollama wird als möglicher Einstiegskandidat betrachtet. MLX-basierte
Lösungen werden als Alternative bzw. Ergänzung evaluiert. Die endgültige
Entscheidung wird nach einem Funktionstest dokumentiert.

## 7.3 Modellverwaltung

Modelle werden nach Einsatzzweck und Ressourcenbedarf ausgewählt. Die
interne SSD ist zunächst der Speicherort für aktive Modelle. Ein
externes Laufwerk ist keine Voraussetzung der ersten Ausbaustufe.

## 7.4 API-Sicherheit

Die Modell-API soll nicht ungeschützt im gesamten Netzwerk
veröffentlicht werden. Der Zugriff wird auf die tatsächlich benötigten
Komponenten begrenzt.

------------------------------------------------------------------------

# 8. Weboberfläche und API-Zugriff

Eine Weboberfläche ermöglicht die Nutzung vom Client aus, ohne dort ein
lokales Modell installieren zu müssen.

Open WebUI wird als Kandidat betrachtet. Zu prüfen sind:

-   Authentifizierung;
-   Benutzerverwaltung;
-   Verbindung zur LLM-Laufzeit;
-   Netzwerkbindung;
-   API-Schlüssel und Geheimnisverwaltung;
-   Updateverfahren;
-   Protokollierung;
-   Rechte der Webanwendung.

Die Weboberfläche ist nicht mit der Agenten-Sandbox gleichzusetzen. Eine
Chat-Oberfläche darf nicht automatisch weitreichende Werkzeuge erhalten.

------------------------------------------------------------------------

# 9. Agentenausführung in einer separaten Linux-VM

## 9.1 Zielsetzung

Autonome oder teilautonome Agenten können Dateien verändern, Programme
ausführen und auf externe Ressourcen zugreifen. Diese Fähigkeiten
erhöhen das Schadenspotenzial bei Fehlkonfigurationen oder manipulierten
Eingaben.

Deshalb soll die Agentenausführung nicht unmittelbar auf dem macOS-Host
stattfinden, sondern in einer separaten Linux-VM.

## 9.2 Trennung von Inferenz und Ausführung

Das LLM verbleibt zunächst auf macOS und nutzt die Hardware des Mac mini
für die Inferenz. Die Linux-VM führt den Agenten und dessen Werkzeuge
aus.

Die VM sendet Modellanfragen über eine definierte Schnittstelle an den
LLM-Dienst. Antworten bzw. Handlungsvorschläge werden innerhalb der VM
weiterverarbeitet. Werkzeuge dürfen nur nach Prüfung durch die
Berechtigungsschicht ausgeführt werden.

## 9.3 Warum das LLM außerhalb der VM laufen kann

Die rechenintensive Modellinferenz soll direkt auf dem
Apple-Silicon-Host erfolgen. Dadurch kann die native Laufzeit die für
macOS und Apple Silicon vorgesehenen Ressourcen und Optimierungen
nutzen.

Die Agentenlogik benötigt dagegen häufig eine Linux-Umgebung, weil viele
Entwicklungs- und Automatisierungswerkzeuge dort gut unterstützt werden.
Die VM kann unabhängig vom Modell aktualisiert, zurückgesetzt und mit
eigenen Netzwerk- und Dateirechten betrieben werden.

## 9.4 Kommunikationsschnittstelle

Die VM soll nur den erforderlichen Endpunkt der LLM-Laufzeit erreichen
können. Die API wird nicht pauschal für andere Netzwerkgeräte geöffnet.

Zu prüfen sind insbesondere:

-   Netzwerkmodus der VM;
-   Firewallregeln auf Host und Gast;
-   Bind-Adresse und Erreichbarkeit der API;
-   Authentifizierung bzw. Zugriffsbeschränkung;
-   Verhinderung unnötiger eingehender Verbindungen;
-   Protokollierung.

## 9.5 Dateizugriff der VM

Es werden keine allgemeinen Host-Verzeichnisse eingebunden. Für Aufgaben
werden nur ausdrücklich freigegebene Arbeitsdaten bereitgestellt.

Mögliche Verfahren sind:

-   kontrollierte Übergabe einzelner Dateien;
-   ein dediziertes Austauschverzeichnis mit minimalen Rechten;
-   ein vermittelnder Dienst, der einzelne Dateioperationen anbietet.

Die konkrete Methode wird nach einer Sicherheits- und Praxisevaluierung
ausgewählt.

## 9.6 Grenzen der VM-Isolation

Eine VM ist eine zusätzliche Sicherheitsgrenze, aber keine absolute
Garantie. Gemeinsam genutzte Ordner, Netzwerkverbindungen,
Zwischenablage, Geräteweitergabe und Virtualisierungssoftware können
neue Angriffsflächen darstellen.

Die VM wird deshalb möglichst minimal konfiguriert und erhält nur die
notwendigen Ressourcen und Schnittstellen.

------------------------------------------------------------------------

# 10. Kontrollierter Daten- und Werkzeugzugriff

## 10.1 Grundprinzip

Datenzugriff wird nicht dadurch gewährt, dass ein Modell darum bittet.
Er wird durch die umgebende Anwendung und das Betriebssystem technisch
begrenzt.

## 10.2 Arbeitsbereiche

Für die erste Ausbaustufe wird ein eigener Arbeitsbereich angelegt. Er
enthält getrennte Bereiche für Eingaben, temporäre Verarbeitung,
Ergebnisse und Protokolle.

Die genaue Verzeichnisstruktur und die Rechte werden während der
Implementierung festgelegt.

## 10.3 Werkzeugfreigabe

Werkzeuge werden einzeln freigegeben. Ein Agent erhält beispielsweise
nicht automatisch eine uneingeschränkte Shell, nur weil er eine Datei
lesen können soll.

Für jede Werkzeugklasse werden Zweck, erlaubte Parameter, Dateipfade,
Netzwerkzugriffe und Freigabeanforderungen dokumentiert.

## 10.4 Menschliche Freigabe

Schreib-, Verschiebe- und Löschoperationen werden zunächst nur nach
expliziter Freigabe ermöglicht. Später können eng begrenzte, reversible
Aktionen automatisiert werden.

------------------------------------------------------------------------

# 11. Anwendungsfälle

## 11.1 Softwareentwicklung

Mögliche Funktionen:

-   Analyse eines freigegebenen Git-Repositories;
-   Erklärung und Überarbeitung von Code;
-   Erstellung von Tests;
-   Ausführung von Tests in der Linux-VM;
-   Vorschläge für Änderungen;
-   nachvollziehbare Ergebnis- und Änderungsprotokolle.

## 11.2 Dateiverarbeitung

Mögliche Funktionen:

-   Analyse bereitgestellter Dateien;
-   Klassifikation und Metadatenextraktion;
-   Vorschläge für Dateinamen und Ordnerstrukturen;
-   Erstellung von Berichten;
-   kontrollierte Umbenennung und Verschiebung nach Freigabe.

Persönliche Archive und Originaldaten bleiben in der ersten Ausbaustufe
ausgeschlossen.

------------------------------------------------------------------------

# 12. Betrieb, Wartung, Backup und Wiederherstellung

Zu dokumentieren sind:

-   Betriebssystem- und Sicherheitsupdates;
-   Updates der LLM-Laufzeit und Weboberfläche;
-   Updates der Linux-VM und ihrer Werkzeuge;
-   Modellversionen und Modellprüfsummen, soweit verfügbar;
-   Konfigurationssicherung;
-   Backup der Arbeitsdaten;
-   Wiederherstellung der VM;
-   Wiederherstellung nach Ausfall des Mac mini;
-   Protokollierung und Speicherüberwachung.

Ein Backup der Modelle allein ist nicht ausreichend. Auch
Konfigurationen, Benutzer- und Rechteinformationen sowie wichtige
Arbeitsdaten müssen berücksichtigt werden.

------------------------------------------------------------------------

# 13. Tests, Sicherheitsprüfung und Abnahme

## 13.1 Funktionstests

-   Zugriff auf die Weboberfläche von einem Client;
-   erfolgreiche Modellanfrage;
-   SSH-Administration;
-   Neustart und automatischer Dienststart;
-   Ausführung einer Testaufgabe in der VM.

## 13.2 Sicherheitstests

-   Zugriff des Dienstkontos auf fremde Home-Verzeichnisse;
-   Zugriff der VM auf nicht freigegebene Host-Verzeichnisse;
-   Erreichbarkeit nicht benötigter Netzwerkdienste;
-   Versuch einer nicht erlaubten Dateioperation;
-   Verhalten bei manipulierten Eingabedokumenten;
-   Nachvollziehbarkeit und Protokollierung von Aktionen.

Tests werden nur in eigens dafür vorgesehenen Testverzeichnissen und mit
ungefährlichen Beispieldaten durchgeführt.

## 13.3 Abnahmekriterien

Ein Kapitel gilt erst dann als abgeschlossen, wenn die Umsetzung
dokumentiert und die zugehörigen Prüfungen erfolgreich durchgeführt
wurden.

------------------------------------------------------------------------

# 14. Fazit und Ausblick

Das Fazit bewertet die erreichten Ziele anhand der tatsächlich
durchgeführten Tests. Mögliche Erweiterungen sind zusätzliche Modelle,
weitere Agenten, kontrollierte externe Datenquellen, eine gezielte
NAS-Anbindung und zusätzliche Automatisierungsfunktionen.

------------------------------------------------------------------------

# Anhang A: Beispiel einer kontrollierten NAS-Anbindung

## A.1 Zweck

Dieser Anhang beschreibt beispielhaft, wie ein externer Datenspeicher --
etwa ein NAS -- einer KI-Umgebung kontrolliert zur Verfügung gestellt
werden kann. Das NAS ist keine Voraussetzung der Grundinstallation.

## A.2 Grundsatz

Ein NAS sollte nicht pauschal in die Agenten-VM eingebunden werden.
Stattdessen wird ein eigener Datenbereich mit einem dedizierten Benutzer
und minimalen Rechten bereitgestellt.

## A.3 Beispiel: Synology 

## A.4 Kontrollierte Bereitstellungsvarianten

Mögliche Verfahren sind:

1.  **Dateiübergabe:** Der Benutzer kopiert ausgewählte Dateien in einen
    Eingangsordner.
2.  **Read-only-Freigabe:** Ein Dienst erhält Leserechte auf einen klar
    abgegrenzten Datenbestand.
3.  **Vermittelnder Dateidienst:** Ein Dienst stellt nur geprüfte
    Dateioperationen bereit.
4.  **Dedizierte Austauschfreigabe:** Ein separates Verzeichnis wird mit
    eng begrenzten Rechten eingebunden.

Die Wahl hängt vom Schutzbedarf, der gewünschten Automatisierung und den
technischen Fähigkeiten des Speichersystems ab.

## A.5 Sicherheitsregeln

-   Keine pauschale Freigabe bestehender NAS-Verzeichnisse.
-   Dedizierter Benutzer statt persönlichem Administrator.
-   Rechte nach dem Prinzip der geringsten Privilegien.
-   Schreibrechte nur auf ausdrücklich vorgesehene Zielbereiche.
-   Originaldaten möglichst schreibgeschützt halten.
-   Backup und Wiederherstellung vor automatisierten Änderungen prüfen.
-   Zugriffe protokollieren.

------------------------------------------------------------------------

# Anhang B: Installations- und Konfigurationsprotokoll

Dieser Anhang wird während der Einrichtung fortgeschrieben.

  Datum   Komponente        Änderung                  Status    Prüfergebnis
  ------- ----------------- ------------------------- --------- --------------
  --      macOS             Noch nicht eingerichtet   Geplant   --
  --      Benutzerkonzept   Noch nicht umgesetzt      Geplant   --
  --      SSH               Noch nicht eingerichtet   Geplant   --
  --      LLM-Laufzeit      Noch nicht installiert    Geplant   --
  --      Linux-VM          Noch nicht eingerichtet   Geplant   --

------------------------------------------------------------------------

# Anhang C: Glossar

  -----------------------------------------------------------------------
  Begriff                             Erklärung
  ----------------------------------- -----------------------------------
  Agent                               Anwendung, die ein Modell mit
                                      Werkzeugen und Aktionen verbindet

  API                                 Programmierschnittstelle zur
                                      Kommunikation zwischen
                                      Softwarekomponenten

  Container                           Isolierte
                                      Anwendungsausführungsumgebung, die
                                      typischerweise den Kernel des
                                      Host-Systems teilt

  Inferenz                            Anwendung eines trainierten Modells
                                      auf eine Eingabe

  LLM                                 Large Language Model; großes
                                      Sprachmodell

  Least Privilege                     Prinzip, nach dem ein Benutzer oder
                                      Prozess nur die minimal notwendigen
                                      Rechte erhält

  Prompt Injection                    Manipulation eines Modells durch
                                      speziell formulierte Eingaben oder
                                      Inhalte

  Sandbox                             Technisch eingeschränkte
                                      Ausführungsumgebung

  SSH                                 Verschlüsseltes Protokoll für
                                      Fernzugriff und Administration

  VM                                  Virtuelle Maschine mit eigenem
                                      Gastbetriebssystem
  -----------------------------------------------------------------------

------------------------------------------------------------------------

# Anhang D: Quellenverzeichnis

Das Quellenverzeichnis wird während der technischen Ausarbeitung
ergänzt. Vorrangig sollen offizielle Dokumentationen der eingesetzten
Betriebssysteme, Laufzeitumgebungen und Virtualisierungslösungen
verwendet werden.

Vorgesehene Quellenbereiche:

-   Apple Platform Security und macOS Benutzerhandbuch;
-   Apple-Dokumentation zu FileVault, Firewall und Remote Login;
-   Dokumentation der ausgewählten LLM-Laufzeit;
-   Dokumentation von Open WebUI;
-   Dokumentation der eingesetzten Virtualisierungslösung;
-   Dokumentation der Linux-Distribution;
-   Dokumentation der eingesetzten Agenten- und Werkzeugkomponenten.

------------------------------------------------------------------------

# Dokumentationskonventionen

## Statuskennzeichnung

-   **Geplant:** Konzeption beschlossen, noch nicht umgesetzt.
-   **In Arbeit:** Umsetzung begonnen.
-   **Implementiert:** Konfiguration wurde vorgenommen.
-   **Geprüft:** Zugehörige Tests wurden durchgeführt.
-   **Abgeschlossen:** Umsetzung, Dokumentation und Prüfung sind
    vollständig.

## Technische Änderungen

Für jede relevante Änderung werden nach Möglichkeit festgehalten:

-   Datum;
-   betroffene Komponente;
-   Zweck und Begründung;
-   verwendete Befehle;
-   geänderte Konfigurationsdateien;
-   Berechtigungen;
-   Testergebnis;
-   gegebenenfalls Rückbauverfahren.

## Versionspflege

Diese Markdown-Datei ist die maßgebliche Quelldokumentation. Eine
spätere Überführung in OpenDocument Text (ODT) und PDF erfolgt aus
dieser Quelle. Die Versionshistorie kann zusätzlich in einem
Git-Repository gepflegt werden.
