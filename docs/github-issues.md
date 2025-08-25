# GitHub Issues Template

Diese Datei enthält vorgefertigte GitHub Issues, die direkt in das Repository übernommen werden können.

## Epic Issues

### Epic 1: Datenmodell & Grundstruktur

```markdown
# Epic 1: Datenmodell & Grundstruktur 🏗️

## Beschreibung
Aufbau der Basis-Datenstrukturen und Tabellen für die Business Central Todo-App.

## Ziele
- Implementierung aller erforderlichen Tables
- Etablierung der Datenbeziehungen  
- Definierung der Geschäftsregeln
- Sicherstellung der Datenintegrität

## Akzeptanzkriterien
- [ ] Alle Tables erstellt und konfiguriert
- [ ] Datenbeziehungen implementiert
- [ ] Grundlegende Validierungsregeln aktiv
- [ ] Unit-Tests für Datenmodell vorhanden

## User Stories
- #[US-1.1] Todo-Basisdatenmodell
- #[US-1.2] Kategorien-Verwaltung  
- #[US-1.3] Prioritäten-System
- #[US-1.4] Status-Management

## Labels
- `epic`
- `backend`
- `database`
- `high-priority`

## Milestone
Sprint 1

## Assignee
[Entwickler-Name]

## Estimated Story Points
21
```

### Epic 2: Benutzeroberfläche

```markdown
# Epic 2: Benutzeroberfläche 🖥️

## Beschreibung
Entwicklung der Pages und UI-Komponenten für die optimale Benutzerinteraktion in Business Central.

## Ziele
- Implementierung aller erforderlichen Pages
- Benutzerfreundliche UI-Gestaltung
- Responsive Design für verschiedene Bildschirmgrößen
- Barrierefreie Bedienung

## Akzeptanzkriterien
- [ ] Alle Pages erstellt und getestet
- [ ] UI-Guidelines eingehalten
- [ ] Navigation zwischen Pages funktional
- [ ] Accessibility-Standards erfüllt

## User Stories
- #[US-2.1] Aufgaben-Listenansicht
- #[US-2.2] Aufgaben-Detailansicht
- #[US-2.3] Kategorie-Verwaltung
- #[US-2.4] App-Konfiguration

## Labels
- `epic`
- `frontend`
- `ui/ux`
- `high-priority`

## Milestone
Sprint 2-3

## Assignee
[UI-Entwickler-Name]

## Estimated Story Points
34
```

## User Story Issues

### US-1.1: Todo-Basisdatenmodell

```markdown
# US-1.1: Todo-Basisdatenmodell

## User Story
**Als** Business Central Administrator  
**möchte ich** eine strukturierte Datenbasis für Aufgaben haben  
**damit** alle Todo-Informationen konsistent gespeichert werden können.

## Akzeptanzkriterien
- [ ] Table "TODO Task" (50100) mit allen Pflichtfeldern erstellt
- [ ] Primärschlüssel und Indizes definiert
- [ ] Datentypen und Längenbegrenzungen festgelegt
- [ ] Grundlegende Validierungsregeln implementiert

## Tasks
- [ ] Table 50100 "TODO Task" erstellen
- [ ] Felder definieren (ID, Titel, Beschreibung, Status, etc.)
- [ ] Primärschlüssel und Indizes festlegen
- [ ] Feldvalidierung implementieren

## Technische Details
### Felder-Definition
- **ID**: Code[20] - Eindeutige Aufgaben-ID
- **Title**: Text[100] - Aufgaben-Titel
- **Description**: Text[250] - Detailbeschreibung
- **Status**: Option - Status der Aufgabe
- **Priority**: Option - Prioritätsstufe
- **Category Code**: Code[20] - Verweis auf Kategorie
- **Due Date**: Date - Fälligkeitsdatum
- **Created Date**: DateTime - Erstellungsdatum
- **Created By**: Code[50] - Ersteller
- **Modified Date**: DateTime - Änderungsdatum
- **Modified By**: Code[50] - Bearbeiter

### Indizes
- Primärschlüssel: ID
- Sekundärindizes: Status, Due Date, Category Code

## Definition of Done
- [ ] Code implementiert und kompiliert
- [ ] Unit-Tests geschrieben (min. 80% Coverage)
- [ ] Code-Review erfolgreich abgeschlossen
- [ ] Dokumentation aktualisiert
- [ ] Integration-Tests bestanden

## Labels
- `user-story`
- `backend`
- `table`
- `high-priority`

## Epic
Epic 1: Datenmodell & Grundstruktur

## Sprint
Sprint 1

## Story Points
8

## Assignee
[Backend-Entwickler]
```

### US-1.2: Kategorien-Verwaltung

```markdown
# US-1.2: Kategorien-Verwaltung

## User Story
**Als** Benutzer  
**möchte ich** Aufgaben in Kategorien einteilen können  
**damit** ich meine Todos besser organisieren kann.

## Akzeptanzkriterien
- [ ] Table "TODO Category" (50101) erstellt
- [ ] Standard-Kategorien vordefiniert
- [ ] Benutzer kann eigene Kategorien anlegen
- [ ] Referenzielle Integrität zu TODO Task

## Tasks
- [ ] Table 50101 "TODO Category" erstellen
- [ ] Standard-Kategorien definieren
- [ ] Beziehung zu TODO Task Table herstellen
- [ ] Kategorie-Validierung implementieren

## Technische Details
### Standard-Kategorien
- Personal
- Business
- Urgent
- Project
- Meeting
- Follow-up

### Felder-Definition
- **Code**: Code[20] - Kategorie-Code
- **Description**: Text[50] - Kategorie-Beschreibung
- **Color**: Option - Farbkodierung
- **Active**: Boolean - Aktiv/Inaktiv

## Definition of Done
- [ ] Code implementiert und kompiliert
- [ ] Unit-Tests geschrieben (min. 80% Coverage)
- [ ] Code-Review erfolgreich abgeschlossen
- [ ] Dokumentation aktualisiert
- [ ] Integration-Tests bestanden

## Labels
- `user-story`
- `backend`
- `table`
- `medium-priority`

## Epic
Epic 1: Datenmodell & Grundstruktur

## Sprint
Sprint 1

## Story Points
5

## Assignee
[Backend-Entwickler]
```

### US-2.1: Aufgaben-Listenansicht

```markdown
# US-2.1: Aufgaben-Listenansicht

## User Story
**Als** Benutzer  
**möchte ich** alle meine Aufgaben in einer übersichtlichen Liste sehen  
**damit** ich schnell einen Überblick über alle Todos erhalte.

## Akzeptanzkriterien
- [ ] Page "TODO Task List" (50100) zeigt alle Aufgaben an
- [ ] Spalten für wichtigste Informationen sichtbar
- [ ] Sortierung nach verschiedenen Kriterien möglich
- [ ] Schnellfilter für häufige Abfragen verfügbar

## Tasks
- [ ] Page 50100 "TODO Task List" erstellen
- [ ] Spalten-Layout definieren
- [ ] Sortier-Funktionalität implementieren
- [ ] Quick-Filter hinzufügen

## Technische Details
### Spalten-Layout
- ID
- Title
- Status
- Priority
- Category
- Due Date
- Created By

### Filter-Optionen
- Status (Offen, In Bearbeitung, Abgeschlossen)
- Priorität
- Kategorie
- Fälligkeitsdatum (Heute, Diese Woche, Überfällig)

## UI/UX Anforderungen
- Responsive Design
- Intuitive Navigation
- Keyboard-Shortcuts
- Accessibility-Standards

## Definition of Done
- [ ] Page implementiert und getestet
- [ ] UI-Tests erfolgreich
- [ ] Accessibility-Tests bestanden
- [ ] Browser-Kompatibilität getestet
- [ ] Code-Review abgeschlossen

## Labels
- `user-story`
- `frontend`
- `page`
- `high-priority`

## Epic
Epic 2: Benutzeroberfläche

## Sprint
Sprint 2

## Story Points
8

## Assignee
[Frontend-Entwickler]
```

## Bug Issue Template

```markdown
# Bug: [Kurze Beschreibung]

## Beschreibung
[Detaillierte Beschreibung des Bugs]

## Schritte zur Reproduktion
1. Schritt 1
2. Schritt 2
3. Schritt 3

## Erwartetes Verhalten
[Was sollte passieren]

## Tatsächliches Verhalten
[Was passiert stattdessen]

## Screenshots/Videos
[Falls vorhanden]

## Umgebung
- Browser: [z.B. Chrome 91.0]
- Business Central Version: [z.B. 20.0]
- Betriebssystem: [z.B. Windows 10]

## Severity
- [ ] Critical (Blocker)
- [ ] High (Major funktionality affected)
- [ ] Medium (Minor functionality affected)
- [ ] Low (Cosmetic issue)

## Labels
- `bug`
- `needs-investigation`

## Assignee
[Developer Name]

## Priority
[High/Medium/Low]
```

## Feature Request Template

```markdown
# Feature Request: [Feature Name]

## Ist-Zustand
[Aktuelle Situation beschreiben]

## Gewünschter Zustand
[Was soll implementiert werden]

## Nutzen/Begründung
[Warum ist diese Funktion wichtig]

## Lösungsvorschlag
[Wenn vorhanden, Ideen zur Umsetzung]

## Akzeptanzkriterien
- [ ] Kriterium 1
- [ ] Kriterium 2
- [ ] Kriterium 3

## Definition of Done
- [ ] Feature implementiert
- [ ] Tests geschrieben und bestanden
- [ ] Dokumentation aktualisiert
- [ ] Code-Review abgeschlossen

## Labels
- `enhancement`
- `feature-request`

## Priority
[High/Medium/Low]

## Story Points
[Schätzung]

## Milestone
[Sprint/Release]
```

## Issue-Labels

### Typ-Labels
- `epic` - Epic-Level Issues
- `user-story` - User Story Issues
- `task` - Technische Tasks
- `bug` - Fehlerberichte
- `enhancement` - Verbesserungen
- `feature-request` - Neue Features

### Priorität-Labels
- `critical` - Kritische Issues
- `high-priority` - Hohe Priorität
- `medium-priority` - Mittlere Priorität
- `low-priority` - Niedrige Priorität

### Komponenten-Labels
- `backend` - Backend-Entwicklung
- `frontend` - Frontend-Entwicklung
- `database` - Datenbank-bezogen
- `ui/ux` - User Interface/Experience
- `testing` - Test-bezogen
- `documentation` - Dokumentation

### Status-Labels
- `ready` - Bereit zur Bearbeitung
- `in-progress` - In Bearbeitung
- `needs-review` - Review erforderlich
- `blocked` - Blockiert
- `done` - Abgeschlossen

## Milestone-Definition

### Sprint 1 (Wochen 1-2)
- Fokus: Datenmodell & Grundstruktur
- Ziel: Alle Tables implementiert und getestet

### Sprint 2 (Wochen 3-4)
- Fokus: Basis-UI (List & Card Pages)
- Ziel: Grundlegende Benutzeroberfläche funktional

### Sprint 3 (Wochen 5-6)
- Fokus: Erweiterte UI & Geschäftslogik
- Ziel: Vollständige CRUD-Operationen

### Sprint 4 (Wochen 7-8)
- Fokus: Geschäftslogik & Filter
- Ziel: Erweiterte Funktionalitäten

### Sprint 5 (Wochen 9-10)
- Fokus: Business Central Integration
- Ziel: Actions und Role Center Integration

### Sprint 6 (Wochen 11-12)
- Fokus: Finalisierung & Testing
- Ziel: Produktionsreife App

---

**Hinweis**: Diese Templates können direkt in GitHub Issues kopiert und angepasst werden. Vergessen Sie nicht, die Platzhalter wie [Entwickler-Name] und [Sprint] durch tatsächliche Werte zu ersetzen.
