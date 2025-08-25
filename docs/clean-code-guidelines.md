# Clean Code Guidelines für AL-Entwicklung

## Überblick

Diese Guidelines definieren Clean Code Prinzipien speziell für die Entwicklung von Microsoft Dynamics 365 Business Central Extensionen mit der AL-Sprache.

## 🎯 SOLID Prinzipien in AL

### Single Responsibility Principle (SRP)
**Jede Klasse/Codeunit sollte nur einen Grund zur Änderung haben.**

✅ **Gut:**
```al
codeunit 50100 "TODO Task Validator"
{
    /// <summary>
    /// Validates TODO task data before saving
    /// </summary>
    procedure ValidateTask(var TODOTask: Record "TODO Task"): Boolean
    begin
        exit(ValidateTitle(TODOTask) and ValidateDueDate(TODOTask));
    end;
}
```

❌ **Schlecht:**
```al
codeunit 50100 "TODO Task Manager"
{
    // Macht zu viele verschiedene Dinge:
    // Validierung, Speicherung, E-Mail-Versand, Reporting
    procedure ProcessTask(var TODOTask: Record "TODO Task")
    begin
        // Validation logic
        // Save logic  
        // Email logic
        // Report generation
    end;
}
```

### Open/Closed Principle (OCP)
**Objekte sollten für Erweiterungen offen, aber für Änderungen geschlossen sein.**

✅ **Gut:**
```al
codeunit 50100 "TODO Task Handler"
{
    [IntegrationEvent(false, false)]
    procedure OnBeforeCreateTask(var TODOTask: Record "TODO Task")
    begin
    end;

    procedure CreateTask(var TODOTask: Record "TODO Task")
    begin
        OnBeforeCreateTask(TODOTask);
        TODOTask.Insert();
        OnAfterCreateTask(TODOTask);
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterCreateTask(var TODOTask: Record "TODO Task")
    begin
    end;
}
```

## 📝 Naming Conventions

### Object Naming
- **Tables**: Substantive, singular: `"TODO Task"`, `"TODO Category"`
- **Pages**: Beschreibend: `"TODO Task List"`, `"TODO Task Card"`
- **Codeunits**: Verb + Substantiv: `"TODO Task Manager"`, `"TODO Filter Handler"`

### Variable Naming
```al
// ✅ Gut - sprechende Namen
local procedure CalculateTaskPriority()
var
    CurrentTask: Record "TODO Task";
    HighPriorityCount: Integer;
    TotalTaskCount: Integer;
    PriorityPercentage: Decimal;
begin
end;

// ❌ Schlecht - kryptische Abkürzungen
local procedure CalcTP()
var
    CT: Record "TODO Task";
    HPC: Integer;
    TTC: Integer;
    PP: Decimal;
begin
end;
```

### Field Naming
```al
table 50100 "TODO Task"
{
    fields
    {
        field(1; "Task ID"; Code[20]) { }
        field(2; "Task Title"; Text[100]) { }
        field(3; "Task Description"; Text[250]) { }
        field(10; "Due Date"; Date) { }
        field(11; "Created Date Time"; DateTime) { }
        field(12; "Status Code"; Code[20]) { }
        field(13; "Priority Level"; Option) 
        { 
            OptionMembers = Low,Normal,High,Critical;
        }
    }
}
```

## 🏗️ Funktions-Design

### Funktionslänge
**Funktionen sollten maximal 20-30 Zeilen haben.**

✅ **Gut:**
```al
local procedure ValidateTaskTitle(TaskTitle: Text[100]): Boolean
begin
    if TaskTitle = '' then
        Error('Task title cannot be empty.');
    
    if StrLen(TaskTitle) < 3 then
        Error('Task title must be at least 3 characters long.');
    
    exit(true);
end;
```

### Parameter-Anzahl
**Maximal 3-4 Parameter pro Funktion. Bei mehr Parameters: Record oder Temporary Table verwenden.**

✅ **Gut:**
```al
procedure CreateTaskFromTemplate(var TODOTask: Record "TODO Task"; TemplateCode: Code[20])
begin
    // Implementation
end;
```

❌ **Schlecht:**
```al
procedure CreateTask(Title: Text[100]; Description: Text[250]; DueDate: Date; Priority: Option; CategoryCode: Code[20]; AssignedTo: Code[50]; CreatedBy: Code[50])
begin
    // Zu viele Parameter
end;
```

## 🔍 Error Handling

### Strukturiertes Error Handling
```al
codeunit 50100 "TODO Task Manager"
{
    procedure CreateTask(var TODOTask: Record "TODO Task"): Boolean
    var
        TaskValidator: Codeunit "TODO Task Validator";
    begin
        if not TaskValidator.ValidateTask(TODOTask) then
            exit(false);

        if not InsertTask(TODOTask) then begin
            LogError('Failed to insert task: ' + TODOTask."Task Title");
            exit(false);
        end;

        exit(true);
    end;

    local procedure InsertTask(var TODOTask: Record "TODO Task"): Boolean
    begin
        if TODOTask.Insert() then
            exit(true);
        
        exit(false);
    end;

    local procedure LogError(ErrorMessage: Text)
    var
        ActivityLog: Record "Activity Log";
    begin
        ActivityLog.LogActivity(TODOTask.RecordId, ActivityLog.Status::Failed, 
                              'TODO Management', ErrorMessage, '');
    end;
}
```

## 📊 Code-Kommentierung

### XML-Dokumentation
```al
codeunit 50100 "TODO Task Manager"
{
    /// <summary>
    /// Creates a new TODO task with validation and business logic
    /// </summary>
    /// <param name="TODOTask">The task record to create</param>
    /// <returns>True if task was created successfully, false otherwise</returns>
    procedure CreateTask(var TODOTask: Record "TODO Task"): Boolean
    var
        TaskValidator: Codeunit "TODO Task Validator";
    begin
        // Validate task data before creation
        if not TaskValidator.ValidateTask(TODOTask) then
            exit(false);

        // Set system fields
        SetSystemFields(TODOTask);

        // Insert with error handling
        exit(InsertTaskSafely(TODOTask));
    end;
}
```

### Inline-Kommentare
```al
local procedure CalculateTaskPriority(var TODOTask: Record "TODO Task")
begin
    // Priority calculation based on due date and category
    if TODOTask."Due Date" <= Today then
        TODOTask."Priority Level" := TODOTask."Priority Level"::Critical
    else if TODOTask."Due Date" <= CalcDate('+3D', Today) then
        TODOTask."Priority Level" := TODOTask."Priority Level"::High;
    
    // Override priority for specific categories
    if IsUrgentCategory(TODOTask."Category Code") then
        TODOTask."Priority Level" := TODOTask."Priority Level"::Critical;
end;
```

## 🔧 Refactoring Guidelines

### Magic Numbers vermeiden
```al
// ❌ Schlecht
if TaskCount > 100 then
    Message('Too many tasks');

// ✅ Gut
procedure CheckTaskLimit(TaskCount: Integer)
var
    MaxTasksPerUser: Integer;
begin
    MaxTasksPerUser := GetMaxTasksPerUser();
    if TaskCount > MaxTasksPerUser then
        Error('Maximum number of tasks (%1) exceeded.', MaxTasksPerUser);
end;
```

### String-Literale als Konstanten
```al
codeunit 50100 "TODO Constants"
{
    var
        TaskStatusOpenTxt: Label 'OPEN', Locked = true;
        TaskStatusInProgressTxt: Label 'IN_PROGRESS', Locked = true;
        TaskStatusCompletedTxt: Label 'COMPLETED', Locked = true;
        
        TaskCreatedMsg: Label 'Task "%1" has been created successfully.';
        TaskUpdatedMsg: Label 'Task "%1" has been updated.';
}
```

## 🧪 Testbarkeit

### Dependency Injection für bessere Testbarkeit
```al
codeunit 50100 "TODO Task Manager"
{
    var
        TaskValidator: Codeunit "TODO Task Validator";
        NotificationManager: Codeunit "TODO Notification Manager";

    procedure SetDependencies(NewTaskValidator: Codeunit "TODO Task Validator"; NewNotificationManager: Codeunit "TODO Notification Manager")
    begin
        TaskValidator := NewTaskValidator;
        NotificationManager := NewNotificationManager;
    end;

    procedure CreateTask(var TODOTask: Record "TODO Task"): Boolean
    begin
        if not TaskValidator.ValidateTask(TODOTask) then
            exit(false);

        TODOTask.Insert();
        NotificationManager.SendTaskCreatedNotification(TODOTask);
        exit(true);
    end;
}
```

### Unit-Test Beispiel
```al
codeunit 50200 "TODO Task Manager Test"
{
    Subtype = Test;

    [Test]
    procedure TestCreateTask_WithValidData_ShouldSucceed()
    var
        TODOTask: Record "TODO Task";
        TaskManager: Codeunit "TODO Task Manager";
        Result: Boolean;
    begin
        // Arrange
        InitializeTestTask(TODOTask);

        // Act
        Result := TaskManager.CreateTask(TODOTask);

        // Assert
        Assert.IsTrue(Result, 'Task creation should succeed with valid data');
        Assert.IsTrue(TODOTask.Find(), 'Task should exist in database');
    end;

    local procedure InitializeTestTask(var TODOTask: Record "TODO Task")
    begin
        TODOTask.Init();
        TODOTask."Task ID" := 'TEST001';
        TODOTask."Task Title" := 'Test Task';
        TODOTask."Due Date" := CalcDate('+7D', Today);
    end;
}
```

## 📈 Performance Guidelines

### Effiziente Datenbankzugriffe
```al
// ✅ Gut - Verwendung von SetRange für bessere Performance
local procedure GetOpenTasksForUser(UserID: Code[50]): Integer
var
    TODOTask: Record "TODO Task";
begin
    TODOTask.SetRange("Assigned To", UserID);
    TODOTask.SetRange("Status Code", 'OPEN');
    exit(TODOTask.Count);
end;

// ❌ Schlecht - Iteration über alle Records
local procedure GetOpenTasksForUserSlow(UserID: Code[50]): Integer
var
    TODOTask: Record "TODO Task";
    Count: Integer;
begin
    if TODOTask.FindSet() then
        repeat
            if (TODOTask."Assigned To" = UserID) and (TODOTask."Status Code" = 'OPEN') then
                Count += 1;
        until TODOTask.Next() = 0;
    exit(Count);
end;
```

### Optimierte Schleifen
```al
// ✅ Gut - Verwendung von FindSet für bessere Performance
local procedure ProcessPendingTasks()
var
    TODOTask: Record "TODO Task";
begin
    TODOTask.SetRange("Status Code", 'PENDING');
    if TODOTask.FindSet(true) then
        repeat
            ProcessSingleTask(TODOTask);
        until TODOTask.Next() = 0;
end;
```

## 🔒 Security Best Practices

### Permissions und TableData
```al
codeunit 50100 "TODO Task Manager"
{
    Permissions = 
        tabledata "TODO Task" = rimd,
        tabledata "TODO Category" = r;

    procedure CreateTask(var TODOTask: Record "TODO Task"): Boolean
    begin
        // Verify user permissions
        if not HasCreatePermission() then
            Error('Insufficient permissions to create tasks.');

        // Continue with task creation
        exit(CreateTaskInternal(TODOTask));
    end;

    local procedure HasCreatePermission(): Boolean
    var
        TODOTask: Record "TODO Task";
    begin
        exit(TODOTask.WritePermission);
    end;
}
```

## 📋 Code Review Checklist

### Vor dem Commit
- [ ] Alle Funktionen haben sprechende Namen
- [ ] Keine Magic Numbers oder String-Literale
- [ ] Error Handling implementiert
- [ ] XML-Dokumentation vorhanden
- [ ] Unit-Tests geschrieben
- [ ] Performance-Aspekte berücksichtigt
- [ ] Security-Aspekte beachtet
- [ ] AL-Formatter angewendet

### Coding Standards
- [ ] Einrückung: 4 Spaces
- [ ] Zeilenlänge: Max. 120 Zeichen
- [ ] Keine trailing whitespaces
- [ ] Konsistente Namenskonventionen
- [ ] Verwendung von AL-Language-Extensions

## 🛠️ Tools und Extensions

### Empfohlene VS Code Extensions
- **AL Language** - Microsoft AL Language Support
- **AL Object Designer** - Object Designer für AL
- **AL Test Runner** - Test-Ausführung
- **AL Code Outline** - Code-Navigation
- **AL Variable Helper** - Variable-Management

### Static Code Analysis
```json
// settings.json für AL-Projekte
{
    "al.enableCodeAnalysis": true,
    "al.codeAnalyzers": [
        "${AppSourceCop}",
        "${CodeCop}",
        "${PerTenantExtensionCop}",
        "${UICop}"
    ],
    "al.ruleSetPath": ".vscode/ruleset.json"
}
```

## 📚 Weiterführende Ressourcen

- [Microsoft AL Development Guidelines](https://docs.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-simple-statements)
- [Business Central Performance Guidelines](https://docs.microsoft.com/en-us/dynamics365/business-central/dev-itpro/performance/)
- [AL Best Practices](https://docs.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-simple-statements)

---

**Version**: 1.0  
**Letzte Aktualisierung**: August 2025  
**Autor**: Business Central Development Team
