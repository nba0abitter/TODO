# Business Central Todo App

Eine umfassende Aufgabenverwaltungs-App für Microsoft Dynamics 365 Business Central.

## 📋 Projektübersicht

Diese App ermöglicht die Verwaltung von Aufgaben (Todos) direkt in Business Central mit folgenden Kernfunktionen:
- Erstellen und Bearbeiten von Aufgaben
- Filtern nach Status, Priorität, Kategorie und Fälligkeitsdatum
- Integration in die Business Central UI über Actions
- Rollenbasierte Berechtigungen

## 🏗️ App-Architektur

### Business Central Objekte

#### Tables
- **TODO Task (Table 50100)** - Haupttabelle für Aufgaben
- **TODO Category (Table 50101)** - Kategorien für Aufgaben
- **TODO Priority (Table 50102)** - Prioritätsstufen
- **TODO Status (Table 50103)** - Status-Definitionen

#### Pages
- **TODO Task List (Page 50100)** - Listenansicht aller Aufgaben
- **TODO Task Card (Page 50101)** - Detailansicht einer Aufgabe
- **TODO Categories (Page 50102)** - Kategorienverwaltung
- **TODO Setup (Page 50103)** - App-Konfiguration

#### Codeunits
- **TODO Management (Codeunit 50100)** - Hauptgeschäftslogik
- **TODO Task Handler (Codeunit 50101)** - Aufgaben-spezifische Funktionen
- **TODO Filter Manager (Codeunit 50102)** - Filter- und Suchfunktionen

#### Page Extensions
- **Role Center Extensions** - Integration in verschiedene Role Center
- **Customer Card Extension** - Verknüpfung zu Kunden-spezifischen Aufgaben

## 🎯 Funktionalitäten

### Kern-Features
1. **Aufgaben-CRUD-Operationen**
   - Erstellen, Lesen, Aktualisieren, Löschen von Aufgaben
   - Bulk-Operationen für mehrere Aufgaben

2. **Erweiterte Filter-Optionen**
   - Status-Filter (Offen, In Bearbeitung, Abgeschlossen)
   - Prioritäts-Filter (Niedrig, Normal, Hoch, Kritisch)
   - Kategorie-Filter (Benutzerdefiniert)
   - Datums-Filter (Fälligkeitsdatum, Erstellungsdatum)

3. **Business Central Integration**
   - Actions in der Ribbon-Bar
   - Kontextmenü-Integration
   - Role Center Widgets

## 📊 Projektmanagement

### Epic-Struktur

#### Epic 1: Datenmodell & Grundstruktur
**Ziel**: Aufbau der Basis-Datenstrukturen und Tabellen

#### Epic 2: Benutzeroberfläche
**Ziel**: Implementierung der Pages und UI-Komponenten

#### Epic 3: Geschäftslogik
**Ziel**: Entwicklung der Codeunits und Geschäftsprozesse

#### Epic 4: Integration & Actions
**Ziel**: Business Central UI-Integration und Action-Implementation

#### Epic 5: Testing & Qualitätssicherung
**Ziel**: Umfassende Tests und Code-Review

## 🔄 Git-Branching-Strategie

### Branching-Modell: Git Flow

```
main
├── develop
    ├── feature/epic1-data-model
    ├── feature/epic2-ui-pages
    ├── feature/epic3-business-logic
    ├── feature/epic4-bc-integration
    └── release/v1.0.0
```

### Branch-Konventionen
- `main`: Produktive Releases
- `develop`: Entwicklungs-Hauptbranch
- `feature/[epic-name]`: Feature-spezifische Branches
- `hotfix/[issue-name]`: Kritische Bugfixes
- `release/[version]`: Release-Vorbereitung

## 🏃‍♂️ Erste Schritte

1. Repository klonen
2. AL Extension Development Tools installieren
3. Business Central Development Environment einrichten
4. Feature-Branch erstellen
5. Entwicklung nach User Stories beginnen

## 📚 Weitere Dokumentation

- [Detailliertes Backlog](docs/backlog.md)
- [User Stories](docs/user-stories.md)
- [GitHub Issues Template](docs/github-issues.md)
- [Clean Code Guidelines](docs/clean-code-guidelines.md)
- [AL Development Best Practices](docs/al-best-practices.md)

## 🔧 Entwicklungsumgebung

### Voraussetzungen
- Visual Studio Code
- AL Language Extension
- Business Central Development Environment
- Git für Versionskontrolle

### Setup
```bash
# Repository klonen
git clone [repository-url]

# AL Extension Dependencies installieren
# (wird über VS Code AL Extension verwaltet)

# Lokale Entwicklungsumgebung konfigurieren
# app.json und launch.json anpassen
```

## 📄 Lizenz

[Lizenzinformationen hier einfügen]

---

**Erstellt**: August 2025  
**Projektleitung**: Business Central Development Team  
**Status**: In Entwicklung
