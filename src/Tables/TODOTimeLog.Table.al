table 50109 "TODO Time Log"
{
    Caption = 'TODO Time Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = CustomerContent;
            AutoIncrement = true;
        }

        field(2; "Task ID"; Code[20])
        {
            Caption = 'Task ID';
            DataClassification = CustomerContent;
            TableRelation = "TODO Task";
            NotBlank = true;
        }

        field(3; "User ID"; Code[50])
        {
            Caption = 'User ID';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = User."User Name";
            NotBlank = true;
        }

        field(10; "Start Time"; DateTime)
        {
            Caption = 'Start Time';
            DataClassification = CustomerContent;
            NotBlank = true;

            trigger OnValidate()
            begin
                if ("End Time" <> 0DT) and ("Start Time" > "End Time") then
                    Error('Start time cannot be after end time.');
                CalculateDuration();
            end;
        }

        field(11; "End Time"; DateTime)
        {
            Caption = 'End Time';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if ("End Time" <> 0DT) and ("Start Time" > "End Time") then
                    Error('End time cannot be before start time.');
                CalculateDuration();
            end;
        }

        field(12; "Duration (Hours)"; Decimal)
        {
            Caption = 'Duration (Hours)';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 2;
            Editable = false;
        }

        field(20; "Description"; Text[250])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }

        field(21; "Break Time (Minutes)"; Decimal)
        {
            Caption = 'Break Time (Minutes)';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 0;
            MinValue = 0;

            trigger OnValidate()
            begin
                CalculateDuration();
            end;
        }

        field(30; "Entry Type"; Enum "TODO Time Entry Type")
        {
            Caption = 'Entry Type';
            DataClassification = CustomerContent;
        }

        field(31; "Billable"; Boolean)
        {
            Caption = 'Billable';
            DataClassification = CustomerContent;
            InitValue = true;
        }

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
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }

        key(Task; "Task ID", "Start Time")
        {
        }

        key(User; "User ID", "Start Time")
        {
        }
    }

    trigger OnInsert()
    begin
        "Created Date Time" := CurrentDateTime;
        "Created By" := CopyStr(UserId, 1, 50);
        
        if "User ID" = '' then
            "User ID" := CopyStr(UserId, 1, 50);
    end;

    local procedure CalculateDuration()
    var
        DurationMilliseconds: BigInteger;
        BreakTimeMilliseconds: BigInteger;
    begin
        if ("Start Time" = 0DT) or ("End Time" = 0DT) then begin
            "Duration (Hours)" := 0;
            exit;
        end;

        DurationMilliseconds := "End Time" - "Start Time";
        BreakTimeMilliseconds := "Break Time (Minutes)" * 60 * 1000;
        
        "Duration (Hours)" := Round((DurationMilliseconds - BreakTimeMilliseconds) / (1000 * 60 * 60), 0.01);
        
        if "Duration (Hours)" < 0 then
            "Duration (Hours)" := 0;
    end;

    procedure GetDurationText(): Text[50]
    var
        Hours: Integer;
        Minutes: Integer;
        TotalMinutes: Integer;
        HoursMinutesLbl: Label '%1h %2min', Comment = '%1 = hours, %2 = minutes';
        HoursLbl: Label '%1h', Comment = '%1 = hours';
        MinutesLbl: Label '%1min', Comment = '%1 = minutes';
    begin
        if "Duration (Hours)" = 0 then
            exit('0 min');

        TotalMinutes := Round("Duration (Hours)" * 60, 1);
        Hours := TotalMinutes div 60;
        Minutes := TotalMinutes mod 60;

        if Hours > 0 then begin
            if Minutes > 0 then
                exit(StrSubstNo(HoursMinutesLbl, Hours, Minutes))
            else
                exit(StrSubstNo(HoursLbl, Hours));
        end else
            exit(StrSubstNo(MinutesLbl, Minutes));
    end;
}