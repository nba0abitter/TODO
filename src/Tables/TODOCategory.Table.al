table 50101 "TODO Category"
{
    Caption = 'TODO Category';
    DataClassification = CustomerContent;
    LookupPageId = "TODO Categories";
    DrillDownPageId = "TODO Categories";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            DataClassification = CustomerContent;
            NotBlank = true;
        }

        field(2; "Description"; Text[50])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
            NotBlank = true;
        }

        field(10; "Color"; Option)
        {
            Caption = 'Color';
            DataClassification = CustomerContent;
            OptionMembers = " ",Blue,Green,Red,Yellow,Orange,Purple,Pink;
            OptionCaption = ' ,Blue,Green,Red,Yellow,Orange,Purple,Pink';
        }

        field(15; "Active"; Boolean)
        {
            Caption = 'Active';
            DataClassification = CustomerContent;
            InitValue = true;
        }

        field(20; "Sort Order"; Integer)
        {
            Caption = 'Sort Order';
            DataClassification = CustomerContent;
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
        key(PK; "Code")
        {
            Clustered = true;
        }

        key(Description; "Description")
        {
        }

        key(SortOrder; "Sort Order", "Description")
        {
        }
    }

    trigger OnInsert()
    begin
        "Created Date Time" := CurrentDateTime;
        "Created By" := CopyStr(UserId, 1, 50);
    end;

    trigger OnDelete()
    var
        TODOTask: Record "TODO Task";
    begin
        TODOTask.SetRange("Category Code", Code);
        if not TODOTask.IsEmpty then
            Error(CategoryInUseErr, Code);
    end;

    procedure GetUsageCount(): Integer
    var
        TODOTask: Record "TODO Task";
    begin
        TODOTask.SetRange("Category Code", Code);
        exit(TODOTask.Count);
    end;

    var
        CategoryInUseErr: Label 'Category %1 cannot be deleted because it is used by existing tasks.', Comment = '%1 = Category Code';
}
