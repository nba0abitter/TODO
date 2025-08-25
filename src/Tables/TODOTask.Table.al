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
        }

        field(2; "Task Title"; Text[100])
        {
            Caption = 'Task Title';
            DataClassification = CustomerContent;
            NotBlank = true;
        }

        field(3; "Task Description"; Text[250])
        {
            Caption = 'Task Description';
            DataClassification = CustomerContent;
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
            InitValue = Open;
        }

        field(20; "Priority Level"; Enum "TODO Priority")
        {
            Caption = 'Priority';
            DataClassification = CustomerContent;
            InitValue = Normal;
        }

        field(25; "Category Code"; Code[20])
        {
            Caption = 'Category Code';
            DataClassification = CustomerContent;
            TableRelation = "TODO Category";
        }
        field(30; "Assigned To"; Code[50])
        {
            Caption = 'Assigned To';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = User."User Name";
        }

        field(40; "Progress %"; Decimal)
        {
            Caption = 'Progress %';
            DataClassification = CustomerContent;
            MinValue = 0;
            MaxValue = 100;
            DecimalPlaces = 0 : 0;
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

        field(102; "Modified Date Time"; DateTime)
        {
            Caption = 'Modified Date Time';
            DataClassification = SystemMetadata;
            Editable = false;
        }

        field(103; "Modified By"; Code[50])
        {
            Caption = 'Modified By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
            TableRelation = User."User Name";
        }

        field(110; "Completed Date Time"; DateTime)
        {
            Caption = 'Completed Date Time';
            DataClassification = SystemMetadata;
            Editable = false;
        }

        field(111; "Completed By"; Code[50])
        {
            Caption = 'Completed By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
            TableRelation = User."User Name";
        }

        // Time Tracking fields
        field(120; "Estimated Hours"; Decimal)
        {
            Caption = 'Estimated Hours';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 2;
            MinValue = 0;

            trigger OnValidate()
            begin
                CalculateRemainingHours();
            end;
        }

        field(121; "Actual Hours"; Decimal)
        {
            Caption = 'Actual Hours';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 2;
            MinValue = 0;
            Editable = false; // Wird automatisch aus Time Logs berechnet
        }

        field(122; "Remaining Hours"; Decimal)
        {
            Caption = 'Remaining Hours';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 2;
            Editable = false; // Calculated field
        }

        field(123; "Current Session Start"; DateTime)
        {
            Caption = 'Current Session Start';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(126; "Timer Running"; Boolean)
        {
            Caption = 'Timer Running';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(125; "Total Break Time"; Decimal)
        {
            Caption = 'Total Break Time (Minutes)';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 0;
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Task ID")
        {
            Clustered = true;
        }

        key(Status; "Status Code", "Priority Level")
        {
        }

        key(DueDate; "Due Date", "Status Code")
        {
        }

        key(User; "Created By", "Status Code")
        {
        }

        key(Category; "Category Code", "Status Code")
        {
        }
    }

    trigger OnInsert()
    var
        TODOTaskManager: Codeunit "TODO Task Manager";
    begin
        if "Task ID" = '' then
            repeat
                "Task ID" := TODOTaskManager.GetTransactionNos();
            until not Rec.Get("Task ID");
        SetSystemFields();
        // TODOTaskManager.OnTaskInserted(Rec);
    end;

    trigger OnModify()
    begin
        "Modified Date Time" := CurrentDateTime;
        "Modified By" := CopyStr(UserId, 1, 50);

        if ("Status Code" = "Status Code"::Completed) and (xRec."Status Code" <> "Status Code"::Completed) then begin
            "Completed Date Time" := CurrentDateTime;
            "Completed By" := CopyStr(UserId, 1, 50);
            "Progress %" := 100;
        end;
    end;

    local procedure SetSystemFields()
    begin
        "Created Date Time" := CurrentDateTime;
        "Created By" := CopyStr(UserId, 1, 50);
        "Modified Date Time" := "Created Date Time";
        "Modified By" := "Created By";

        if "Assigned To" = '' then
            "Assigned To" := "Created By";
    end;

    procedure IsOverdue(): Boolean
    begin
        exit(("Due Date" <> 0D) and ("Due Date" < Today) and ("Status Code" <> "Status Code"::Completed));
    end;

    procedure GetStatusStyleExpression(): Text
    begin
        case "Status Code" of
            "Status Code"::Open:
                exit('Standard');
            "Status Code"::"In Progress":
                exit('Attention');
            "Status Code"::Completed:
                exit('Favorable');
            "Status Code"::Cancelled:
                exit('Unfavorable');
        end;
    end;

    procedure GetPriorityStyleExpression(): Text
    begin
        case "Priority Level" of
            "Priority Level"::Low:
                exit('Standard');
            "Priority Level"::Normal:
                exit('Standard');
            "Priority Level"::High:
                exit('Attention');
            "Priority Level"::Critical:
                exit('Unfavorable');
        end;
    end;

    procedure CalculateRemainingHours()
    begin
        if "Estimated Hours" > 0 then
            "Remaining Hours" := "Estimated Hours" - "Actual Hours"
        else
            "Remaining Hours" := 0;

        if "Remaining Hours" < 0 then
            "Remaining Hours" := 0;
    end;

    procedure GetCurrentSessionDuration(): Decimal
    var
        DurationMilliseconds: BigInteger;
    begin
        if not "Timer Running" or ("Current Session Start" = 0DT) then
            exit(0);

        DurationMilliseconds := CurrentDateTime - "Current Session Start";
        exit(Round(DurationMilliseconds / (1000 * 60 * 60), 0.01));
    end;

    procedure GetProgressPercentage(): Decimal
    begin
        if "Estimated Hours" = 0 then
            exit(0);

        exit(Round(("Actual Hours" / "Estimated Hours") * 100, 1));
    end;

    procedure IsOverBudget(): Boolean
    begin
        exit(("Estimated Hours" > 0) and ("Actual Hours" > "Estimated Hours"));
    end;

    var
        PastDueDateQst: Label 'The due date is in the past. Do you want to continue?';
}