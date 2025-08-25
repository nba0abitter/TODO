# AL Development Best Practices für Business Central

## Überblick

Diese Best Practices sind speziell für die Entwicklung von Microsoft Dynamics 365 Business Central Extensions mit der AL-Sprache konzipiert und basieren auf Microsoft-Standards sowie Community-Erfahrungen.

## 🏗️ Projektstruktur

### App.json Konfiguration
```json
{
    "id": "12345678-1234-1234-1234-123456789012",
    "name": "TODO Management",
    "publisher": "Your Company",
    "version": "1.0.0.0",
    "brief": "Comprehensive task management for Business Central",
    "description": "Advanced TODO management system with filtering, categorization, and Business Central integration",
    "privacyStatement": "",
    "EULA": "",
    "help": "",
    "url": "",
    "logo": "",
    "dependencies": [
        {
            "id": "63ca2fa4-4f03-4f2b-a480-172fef340d3f",
            "publisher": "Microsoft",
            "name": "System Application",
            "version": "20.0.0.0"
        },
        {
            "id": "437dbf0e-84ff-417a-965d-ed2bb9650972",
            "publisher": "Microsoft", 
            "name": "Base Application",
            "version": "20.0.0.0"
        }
    ],
    "screenshots": [],
    "platform": "20.0.0.0",
    "application": "20.0.0.0",
    "idRanges": [
        {
            "from": 50100,
            "to": 50149
        }
    ],
    "resourceExposurePolicy": {
        "allowDebugging": true,
        "allowDownloadingSource": false,
        "includeSourceInSymbolFile": false
    },
    "runtime": "9.0",
    "features": [
        "NoImplicitWith"
    ]
}
```

### Ordnerstruktur
```
TODO_App/
├── src/
│   ├── Tables/
│   │   ├── TODOTask.Table.al
│   │   ├── TODOCategory.Table.al
│   │   └── TODOPriority.Table.al
│   ├── Pages/
│   │   ├── TODOTaskList.Page.al
│   │   ├── TODOTaskCard.Page.al
│   │   └── TODOCategories.Page.al
│   ├── Codeunits/
│   │   ├── TODOManagement.Codeunit.al
│   │   └── TODOTaskHandler.Codeunit.al
│   ├── PageExtensions/
│   │   └── CustomerCardExt.PageExt.al
│   ├── Enums/
│   │   ├── TODOStatus.Enum.al
│   │   └── TODOPriority.Enum.al
│   └── PermissionSets/
│       └── TODOPermissions.PermissionSet.al
├── test/
│   └── src/
│       ├── TODOTaskManagerTest.Codeunit.al
│       └── TODOValidationTest.Codeunit.al
└── app.json
```

## 📊 Datenmodell Best Practices

### Table Design
```al
table 50100 "TODO Task"
{
    Caption = 'TODO Task';
    DataClassification = CustomerContent;
    
    fields
    {
        field(1; "Task ID"; Code[20])
        {
            Caption = 'Task ID';
            DataClassification = CustomerContent;
            
            trigger OnValidate()
            begin
                if "Task ID" <> xRec."Task ID" then
                    TestField("Status Code", Status::Open);
            end;
        }
        
        field(2; "Task Title"; Text[100])
        {
            Caption = 'Task Title';
            DataClassification = CustomerContent;
            NotBlank = true;
        }
        
        field(10; "Due Date"; Date)
        {
            Caption = 'Due Date';
            DataClassification = CustomerContent;
            
            trigger OnValidate()
            begin
                if "Due Date" < Today then
                    if not Confirm(PastDueDateQst) then
                        Error('');
            end;
        }
        
        field(15; "Status Code"; Enum "TODO Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
        }
        
        field(20; "Priority Level"; Enum "TODO Priority")
        {
            Caption = 'Priority';
            DataClassification = CustomerContent;
        }
        
        // System fields
        field(100; "Created Date Time"; DateTime)
        {
            Caption = 'Created Date Time';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        
        field(101; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
            TableRelation = User."User Name";
        }
    }
    
    keys
    {
        key(PK; "Task ID") { Clustered = true; }
        key(Status; "Status Code", "Priority Level") { }
        key(DueDate; "Due Date", "Status Code") { }
        key(User; "Created By", "Status Code") { }
    }
    
    trigger OnInsert()
    begin
        SetSystemFields();
    end;
    
    trigger OnModify()
    begin
        "Modified Date Time" := CurrentDateTime;
        "Modified By" := UserId;
    end;
    
    local procedure SetSystemFields()
    begin
        "Created Date Time" := CurrentDateTime;
        "Created By" := UserId;
        "Modified Date Time" := "Created Date Time";
        "Modified By" := "Created By";
    end;
    
    var
        PastDueDateQst: Label 'The due date is in the past. Do you want to continue?';
}
```

### Enum Definitions
```al
enum 50100 "TODO Status"
{
    Extensible = true;
    
    value(0; Open) { Caption = 'Open'; }
    value(1; "In Progress") { Caption = 'In Progress'; }
    value(2; Completed) { Caption = 'Completed'; }
    value(3; Cancelled) { Caption = 'Cancelled'; }
}

enum 50101 "TODO Priority"
{
    Extensible = true;
    
    value(0; Low) { Caption = 'Low'; }
    value(1; Normal) { Caption = 'Normal'; }
    value(2; High) { Caption = 'High'; }
    value(3; Critical) { Caption = 'Critical'; }
}
```

## 🖥️ Page Development

### List Page
```al
page 50100 "TODO Task List"
{
    Caption = 'TODO Tasks';
    PageType = List;
    SourceTable = "TODO Task";
    UsageCategory = Lists;
    ApplicationArea = All;
    Editable = false;
    
    layout
    {
        area(content)
        {
            repeater(Tasks)
            {
                field("Task ID"; Rec."Task ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unique identifier for the task.';
                }
                
                field("Task Title"; Rec."Task Title")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the title of the task.';
                }
                
                field("Status Code"; Rec."Status Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the current status of the task.';
                }
                
                field("Priority Level"; Rec."Priority Level")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the priority level of the task.';
                    
                    trigger OnValidate()
                    begin
                        CurrPage.Update();
                    end;
                }
                
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the task is due.';
                    Style = Attention;
                    StyleExpr = IsOverdue();
                }
            }
        }
        
        area(factboxes)
        {
            part(TaskDetails; "TODO Task FactBox")
            {
                ApplicationArea = All;
                SubPageLink = "Task ID" = field("Task ID");
            }
        }
    }
    
    actions
    {
        area(processing)
        {
            action(NewTask)
            {
                Caption = 'New Task';
                ApplicationArea = All;
                Image = New;
                Promoted = true;
                PromotedCategory = New;
                
                trigger OnAction()
                var
                    TODOTask: Record "TODO Task";
                    TODOTaskCard: Page "TODO Task Card";
                begin
                    TODOTask.Init();
                    TODOTaskCard.SetRecord(TODOTask);
                    TODOTaskCard.SetTableView(TODOTask);
                    TODOTaskCard.Run();
                end;
            }
            
            action(MarkCompleted)
            {
                Caption = 'Mark as Completed';
                ApplicationArea = All;
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;
                
                trigger OnAction()
                var
                    TODOTaskManager: Codeunit "TODO Task Manager";
                begin
                    TODOTaskManager.MarkTaskAsCompleted(Rec);
                    CurrPage.Update();
                end;
            }
        }
        
        area(navigation)
        {
            action(Categories)
            {
                Caption = 'Categories';
                ApplicationArea = All;
                Image = Category;
                RunObject = page "TODO Categories";
            }
        }
    }
    
    views
    {
        view(OpenTasks)
        {
            Caption = 'Open Tasks';
            Filters = where("Status Code" = const(Open));
        }
        
        view(OverdueTasks)
        {
            Caption = 'Overdue Tasks';
            Filters = where("Due Date" = filter('<Today'), "Status Code" = filter(<> Completed));
        }
        
        view(HighPriority)
        {
            Caption = 'High Priority';
            Filters = where("Priority Level" = const(High));
        }
    }
    
    local procedure IsOverdue(): Boolean
    begin
        exit((Rec."Due Date" < Today) and (Rec."Status Code" <> Rec."Status Code"::Completed));
    end;
}
```

### Card Page
```al
page 50101 "TODO Task Card"
{
    Caption = 'TODO Task Card';
    PageType = Card;
    SourceTable = "TODO Task";
    
    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';
                
                field("Task ID"; Rec."Task ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unique identifier for the task.';
                }
                
                field("Task Title"; Rec."Task Title")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the title of the task.';
                }
                
                field("Task Description"; Rec."Task Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a detailed description of the task.';
                    MultiLine = true;
                }
                
                field("Status Code"; Rec."Status Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the current status of the task.';
                }
                
                field("Priority Level"; Rec."Priority Level")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the priority level of the task.';
                }
            }
            
            group(Dates)
            {
                Caption = 'Dates';
                
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the task is due.';
                }
                
                field("Created Date Time"; Rec."Created Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the task was created.';
                }
                
                field("Created By"; Rec."Created By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who created the task.';
                }
            }
        }
    }
    
    actions
    {
        area(processing)
        {
            action(MarkCompleted)
            {
                Caption = 'Mark as Completed';
                ApplicationArea = All;
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec."Status Code" <> Rec."Status Code"::Completed;
                
                trigger OnAction()
                var
                    TODOTaskManager: Codeunit "TODO Task Manager";
                begin
                    TODOTaskManager.MarkTaskAsCompleted(Rec);
                    CurrPage.Update();
                end;
            }
        }
    }
}
```

## ⚙️ Codeunit Development

### Management Codeunit
```al
codeunit 50100 "TODO Task Manager"
{
    /// <summary>
    /// Central management codeunit for TODO tasks
    /// </summary>
    
    procedure CreateTask(var TODOTask: Record "TODO Task"): Boolean
    var
        TaskValidator: Codeunit "TODO Task Validator";
        TaskNotification: Codeunit "TODO Notification Manager";
    begin
        // Validate task data
        if not TaskValidator.ValidateTaskData(TODOTask) then
            exit(false);
            
        // Set default values
        SetDefaultValues(TODOTask);
        
        // Insert task
        if not TODOTask.Insert(true) then
            exit(false);
            
        // Send notifications
        TaskNotification.NotifyTaskCreated(TODOTask);
        
        exit(true);
    end;
    
    procedure MarkTaskAsCompleted(var TODOTask: Record "TODO Task")
    begin
        TODOTask.Validate("Status Code", TODOTask."Status Code"::Completed);
        TODOTask.Modify(true);
        
        OnAfterTaskCompleted(TODOTask);
    end;
    
    local procedure SetDefaultValues(var TODOTask: Record "TODO Task")
    var
        TODOSetup: Record "TODO Setup";
    begin
        if TODOSetup.Get() then begin
            if TODOTask."Priority Level" = TODOTask."Priority Level"::" " then
                TODOTask."Priority Level" := TODOSetup."Default Priority";
                
            if TODOTask."Due Date" = 0D then
                TODOTask."Due Date" := CalcDate(TODOSetup."Default Due Date Formula", Today);
        end;
    end;
    
    [IntegrationEvent(false, false)]
    procedure OnAfterTaskCompleted(var TODOTask: Record "TODO Task")
    begin
    end;
    
    [IntegrationEvent(false, false)]
    procedure OnBeforeCreateTask(var TODOTask: Record "TODO Task"; var IsHandled: Boolean)
    begin
    end;
}
```

### Validation Codeunit
```al
codeunit 50101 "TODO Task Validator"
{
    /// <summary>
    /// Validates TODO task data according to business rules
    /// </summary>
    
    procedure ValidateTaskData(var TODOTask: Record "TODO Task"): Boolean
    begin
        if not ValidateTitle(TODOTask."Task Title") then
            exit(false);
            
        if not ValidateDueDate(TODOTask."Due Date") then
            exit(false);
            
        exit(true);
    end;
    
    local procedure ValidateTitle(TaskTitle: Text[100]): Boolean
    begin
        if TaskTitle = '' then begin
            Error(EmptyTitleErr);
            exit(false);
        end;
        
        if StrLen(TaskTitle) < 3 then begin
            Error(TitleTooShortErr);
            exit(false);
        end;
        
        exit(true);
    end;
    
    local procedure ValidateDueDate(DueDate: Date): Boolean
    var
        TODOSetup: Record "TODO Setup";
    begin
        if DueDate = 0D then
            exit(true); // Optional field
            
        TODOSetup.Get();
        if DueDate < CalcDate(TODOSetup."Min Due Date Formula", Today) then begin
            Error(DueDateTooEarlyErr, DueDate);
            exit(false);
        end;
        
        exit(true);
    end;
    
    var
        EmptyTitleErr: Label 'Task title cannot be empty.';
        TitleTooShortErr: Label 'Task title must be at least 3 characters long.';
        DueDateTooEarlyErr: Label 'Due date %1 is too early. Please select a later date.';
}
```

## 🔐 Permission Sets

```al
permissionset 50100 "TODO - Edit"
{
    Caption = 'TODO Management - Edit';
    Assignable = true;
    
    Permissions = 
        tabledata "TODO Task" = RIMD,
        tabledata "TODO Category" = RIMD,
        tabledata "TODO Priority" = R,
        table "TODO Task" = X,
        table "TODO Category" = X,
        table "TODO Priority" = X,
        page "TODO Task List" = X,
        page "TODO Task Card" = X,
        page "TODO Categories" = X,
        codeunit "TODO Task Manager" = X,
        codeunit "TODO Task Validator" = X;
}

permissionset 50101 "TODO - View"
{
    Caption = 'TODO Management - View';
    Assignable = true;
    
    Permissions = 
        tabledata "TODO Task" = R,
        tabledata "TODO Category" = R,
        tabledata "TODO Priority" = R,
        table "TODO Task" = X,
        table "TODO Category" = X,
        table "TODO Priority" = X,
        page "TODO Task List" = X,
        page "TODO Task Card" = X;
}
```

## 🧪 Testing Best Practices

### Unit Test Structure
```al
codeunit 50200 "TODO Task Manager Test"
{
    Subtype = Test;
    TestPermissions = Disabled;
    
    var
        LibraryAssert: Codeunit "Library Assert";
        LibraryRandom: Codeunit "Library Random";
        TODOTaskManager: Codeunit "TODO Task Manager";
        IsInitialized: Boolean;
    
    [Test]
    procedure CreateTask_WithValidData_ShouldSucceed()
    var
        TODOTask: Record "TODO Task";
        Result: Boolean;
    begin
        // [GIVEN] A valid task record
        Initialize();
        CreateValidTaskRecord(TODOTask);
        
        // [WHEN] Creating the task
        Result := TODOTaskManager.CreateTask(TODOTask);
        
        // [THEN] Task should be created successfully
        LibraryAssert.IsTrue(Result, 'Task creation should succeed');
        LibraryAssert.IsTrue(TODOTask.Find(), 'Task should exist in database');
        LibraryAssert.AreEqual(TODOTask."Status Code"::Open, TODOTask."Status Code", 'Status should be Open');
    end;
    
    [Test]
    procedure CreateTask_WithEmptyTitle_ShouldFail()
    var
        TODOTask: Record "TODO Task";
        Result: Boolean;
    begin
        // [GIVEN] A task record with empty title
        Initialize();
        CreateValidTaskRecord(TODOTask);
        TODOTask."Task Title" := '';
        
        // [WHEN] [THEN] Creating the task should fail
        asserterror Result := TODOTaskManager.CreateTask(TODOTask);
        LibraryAssert.ExpectedError('Task title cannot be empty.');
    end;
    
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
            
        // Setup test data
        CreateTestSetup();
        IsInitialized := true;
    end;
    
    local procedure CreateValidTaskRecord(var TODOTask: Record "TODO Task")
    begin
        TODOTask.Init();
        TODOTask."Task ID" := 'TEST' + Format(LibraryRandom.RandIntInRange(1000, 9999));
        TODOTask."Task Title" := 'Test Task ' + Format(LibraryRandom.RandInt(1000));
        TODOTask."Due Date" := CalcDate('+7D', Today);
        TODOTask."Priority Level" := TODOTask."Priority Level"::Normal;
    end;
    
    local procedure CreateTestSetup()
    var
        TODOSetup: Record "TODO Setup";
    begin
        if not TODOSetup.Get() then begin
            TODOSetup.Init();
            TODOSetup.Insert();
        end;
        
        TODOSetup."Default Priority" := TODOSetup."Default Priority"::Normal;
        TODOSetup."Default Due Date Formula" := '<+7D>';
        TODOSetup.Modify();
    end;
}
```

## 📈 Performance Optimierung

### Effiziente Datenabfragen
```al
// ✅ Gut - Verwendung von SetRange
procedure GetOpenTasksCount(UserID: Code[50]): Integer
var
    TODOTask: Record "TODO Task";
begin
    TODOTask.SetRange("Created By", UserID);
    TODOTask.SetRange("Status Code", TODOTask."Status Code"::Open);
    exit(TODOTask.Count);
end;

// ✅ Gut - Verwendung von FindSet für Iterationen
procedure ProcessOverdueTasks()
var
    TODOTask: Record "TODO Task";
    NotificationMgmt: Codeunit "TODO Notification Manager";
begin
    TODOTask.SetFilter("Due Date", '<%1', Today);
    TODOTask.SetFilter("Status Code", '<>%1', TODOTask."Status Code"::Completed);
    
    if TODOTask.FindSet() then
        repeat
            NotificationMgmt.SendOverdueNotification(TODOTask);
        until TODOTask.Next() = 0;
end;
```

### Batch-Operationen
```al
procedure MarkMultipleTasksCompleted(var TODOTask: Record "TODO Task")
begin
    if TODOTask.FindSet(true) then
        repeat
            TODOTask."Status Code" := TODOTask."Status Code"::Completed;
            TODOTask.Modify();
        until TODOTask.Next() = 0;
end;
```

## 🔄 Integration Events

### Event Definition
```al
codeunit 50100 "TODO Task Manager"
{
    [IntegrationEvent(false, false)]
    procedure OnBeforeCreateTask(var TODOTask: Record "TODO Task"; var IsHandled: Boolean)
    begin
    end;
    
    [IntegrationEvent(false, false)]
    procedure OnAfterCreateTask(var TODOTask: Record "TODO Task")
    begin
    end;
    
    [IntegrationEvent(false, false)]
    procedure OnBeforeModifyTask(var TODOTask: Record "TODO Task"; xTODOTask: Record "TODO Task"; var IsHandled: Boolean)
    begin
    end;
}
```

### Event Subscriber
```al
codeunit 50110 "TODO Event Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TODO Task Manager", 'OnAfterCreateTask', '', false, false)]
    local procedure OnAfterCreateTask(var TODOTask: Record "TODO Task")
    var
        ActivityLog: Record "Activity Log";
    begin
        ActivityLog.LogActivity(TODOTask.RecordId, ActivityLog.Status::Success, 
                              'TODO Management', 'Task created: ' + TODOTask."Task Title", '');
    end;
}
```

## 🚀 Deployment Guidelines

### Launch.json Konfiguration
```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Your own server",
            "request": "launch",
            "type": "al",
            "environmentType": "OnPrem",
            "server": "http://localhost",
            "serverInstance": "BC200",
            "authentication": "UserPassword",
            "startupObjectId": 50100,
            "startupObjectType": "Page",
            "breakOnError": true,
            "launchBrowser": true
        }
    ]
}
```

### Settings.json für AL
```json
{
    "al.enableCodeAnalysis": true,
    "al.codeAnalyzers": [
        "${AppSourceCop}",
        "${CodeCop}",
        "${PerTenantExtensionCop}",
        "${UICop}"
    ],
    "al.ruleSetPath": ".vscode/ruleset.json",
    "al.assemblyProbingPaths": [
        "./.netpackages"
    ]
}
```

## 📋 Code Review Checklist

### Funktionale Aspekte
- [ ] Geschäftslogik korrekt implementiert
- [ ] Error Handling vorhanden
- [ ] Validierungen implementiert
- [ ] Performance optimiert

### Code Quality
- [ ] Naming Conventions eingehalten
- [ ] Clean Code Prinzipien befolgt
- [ ] Kommentierung angemessen
- [ ] Keine Code-Duplikation

### AL-spezifisch
- [ ] Korrekte Object-IDs verwendet
- [ ] Permissions definiert
- [ ] Data Classification gesetzt
- [ ] ToolTips vorhanden
- [ ] ApplicationArea gesetzt

### Testing
- [ ] Unit-Tests vorhanden
- [ ] Test-Coverage ausreichend
- [ ] Integration-Tests geschrieben
- [ ] Manuelle Tests durchgeführt

---

**Version**: 1.0  
**Letzte Aktualisierung**: August 2025  
**Autor**: Business Central Development Team
