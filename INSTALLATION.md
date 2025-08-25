# TODO Management App - Installation & Setup Guide

## 📋 Übersicht

Diese Business Central Extension implementiert ein umfassendes Aufgabenmanagement-System mit folgenden Funktionen:

- **Aufgaben-CRUD**: Erstellen, Bearbeiten, Löschen von TODO-Aufgaben
- **Kategorisierung**: Flexibles Kategorie-System für Organisation
- **Priorisierung**: 4 Prioritätsstufen (Niedrig, Normal, Hoch, Kritisch)
- **Status-Tracking**: Open, In Progress, Completed, Cancelled
- **Role Center Integration**: Dashboard mit Aufgaben-Übersicht
- **Benachrichtigungen**: Automatische Erinnerungen für überfällige Aufgaben

## 🔧 Installation

### Voraussetzungen
- Microsoft Dynamics 365 Business Central (Version 20.0 oder höher)
- AL Development Environment (VS Code mit AL Extension)
- Entsprechende Berechtigungen für App-Installation

### Installation Steps

1. **Projekt klonen/herunterladen**
   ```bash
   git clone [repository-url]
   cd TODO_App_mit_KI
   ```

2. **VS Code öffnen**
   ```bash
   code .
   ```

3. **AL Extension konfigurieren**
   - Sicherstellen, dass die AL Language Extension installiert ist
   - Launch.json an Ihre BC-Umgebung anpassen

4. **App kompilieren und installieren**
   - `Ctrl+Shift+P` → "AL: Package"
   - Extension (.app-Datei) wird erstellt
   - Extension in Business Central installieren

## ⚙️ Konfiguration

### 1. Initial Setup
Nach der Installation:

1. **TODO Setup öffnen**
   - Suchen Sie nach "TODO Setup"
   - Konfigurieren Sie Standard-Einstellungen:
     - Standard-Priorität für neue Aufgaben
     - Standard-Kategorie
     - Standard-Fälligkeitsdatum-Formel
     - Benachrichtigungseinstellungen

2. **Kategorien erstellen**
   - Öffnen Sie "TODO Categories"
   - Klicken Sie auf "Create Default Categories" oder erstellen Sie eigene
   - Standard-Kategorien: Business, Personal, Urgent, Project, Meeting, Follow-up, Administration

3. **Berechtigungen zuweisen**
   - Weisen Sie Benutzern das Permission Set "TODO - Edit" oder "TODO - View" zu
   - "TODO - Edit": Vollzugriff auf alle Funktionen
   - "TODO - View": Nur Lese-Zugriff

### 2. Role Center Integration
Die App integriert sich automatisch in folgende Role Center:
- Business Manager Role Center
- Weitere Role Center können durch Page Extensions hinzugefügt werden

## 📚 Benutzung

### Neue Aufgabe erstellen
1. Öffnen Sie "TODO Task List" oder verwenden Sie "New Task" Action
2. Füllen Sie die erforderlichen Felder aus:
   - Task Title (Pflichtfeld)
   - Task Description (optional)
   - Due Date
   - Priority Level
   - Category
   - Assigned To

### Aufgaben verwalten
- **Status ändern**: Open → In Progress → Completed
- **Filtern**: Nach Status, Priorität, Kategorie, Fälligkeitsdatum
- **Views verwenden**: Vordefinierte Filter für häufige Abfragen
- **Duplicate**: Aufgabe duplizieren für ähnliche Tasks

### Dashboard verwenden
Das Role Center zeigt:
- Anzahl offener Aufgaben
- Aufgaben in Bearbeitung
- Überfällige Aufgaben
- Diese Woche abgeschlossene Aufgaben

## 🔍 Objektübersicht

### Tables
- **TODO Task (50100)**: Haupttabelle für Aufgaben
- **TODO Category (50101)**: Kategorien-Verwaltung
- **TODO Setup (50102)**: App-Konfiguration

### Pages
- **TODO Task List (50100)**: Listenansicht aller Aufgaben
- **TODO Task Card (50101)**: Detailansicht/Bearbeitung
- **TODO Categories (50102)**: Kategorie-Verwaltung
- **TODO Setup (50103)**: Konfigurationsseite
- **TODO Task Activities (50104)**: Dashboard-Widget

### Codeunits
- **TODO Task Manager (50100)**: Zentrale Geschäftslogik
- **TODO Task Validator (50101)**: Validierung von Daten
- **TODO Notification Manager (50102)**: Benachrichtigungs-System

### Enums
- **TODO Status (50100)**: Status-Definitionen
- **TODO Priority (50101)**: Prioritäts-Stufen

### Permission Sets
- **TODO - Edit (50100)**: Vollzugriff
- **TODO - View (50101)**: Nur Lesezugriff

## 🚀 Erweiterte Features

### Benachrichtigungen
- Automatische Benachrichtigungen für überfällige Aufgaben
- Erinnerungen vor Fälligkeitsdatum
- Konfigurierbar über TODO Setup

### Integration Events
Die App bietet Integration Events für Erweiterungen:
- OnBeforeCreateTask
- OnAfterCreateTask
- OnBeforeModifyTask
- OnAfterModifyTask
- OnAfterTaskCompleted

### Batch-Operationen
- Mehrere Aufgaben gleichzeitig bearbeiten
- Status von mehreren Aufgaben ändern
- Kategorien für mehrere Aufgaben setzen

## 🔧 Anpassungen

### Neue Kategorien hinzufügen
```al
// Beispiel für Event Subscriber
[EventSubscriber(ObjectType::Codeunit, Codeunit::"TODO Task Manager", 'OnAfterCreateTask', '', false, false)]
local procedure OnAfterCreateTask(var TODOTask: Record "TODO Task")
begin
    // Custom logic after task creation
end;
```

### Custom Validierung
```al
// Event Subscriber für zusätzliche Validierung
[EventSubscriber(ObjectType::Codeunit, Codeunit::"TODO Task Validator", 'OnBeforeValidateTask', '', false, false)]
local procedure OnBeforeValidateTask(var TODOTask: Record "TODO Task"; var IsValid: Boolean)
begin
    // Custom validation logic
end;
```

## 🐛 Troubleshooting

### Häufige Probleme

1. **App kompiliert nicht**
   - Überprüfen Sie AL Extension Version
   - Stellen Sie sicher, dass alle Dependencies verfügbar sind
   - Überprüfen Sie Object ID Ranges in app.json

2. **Permission Errors**
   - Stellen Sie sicher, dass die Permission Sets korrekt zugewiesen sind
   - Überprüfen Sie Benutzer-Berechtigungen

3. **Role Center Integration funktioniert nicht**
   - Überprüfen Sie, ob die Page Extension korrekt installiert ist
   - Stellen Sie sicher, dass der Benutzer das entsprechende Role Center verwendet

4. **Benachrichtigungen funktionieren nicht**
   - Überprüfen Sie TODO Setup → Enable Notifications
   - Stellen Sie sicher, dass Notification Framework aktiviert ist

### Debug-Tipps
1. Verwenden Sie den AL Debugger in VS Code
2. Überprüfen Sie Event Log für Fehler
3. Testen Sie mit minimal reproduzierbarem Szenario

## 📞 Support

Bei Problemen oder Fragen:
1. Überprüfen Sie diese Dokumentation
2. Konsultieren Sie die AL Best Practices Dokumentation
3. Erstellen Sie ein Issue im GitHub Repository

## 📈 Nächste Schritte

Nach erfolgreicher Installation:
1. Schulen Sie Benutzer in der App-Nutzung
2. Konfigurieren Sie Kategorien entsprechend Ihren Bedürfnissen
3. Überwachen Sie die Nutzung und sammeln Sie Feedback
4. Planen Sie Updates und Erweiterungen

---

**Version**: 1.0.0  
**Erstellt**: August 2025  
**Kompatibilität**: Business Central 20.0+
