table 50102 "TODO Setup"
{
    Caption = 'TODO Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }

        field(10; "Default Priority"; Enum "TODO Priority")
        {
            Caption = 'Default Priority';
            DataClassification = CustomerContent;
            InitValue = Normal;
        }

        field(15; "Default Category Code"; Code[20])
        {
            Caption = 'Default Category Code';
            DataClassification = CustomerContent;
            TableRelation = "TODO Category";
        }

        field(20; "Default Due Date Formula"; DateFormula)
        {
            Caption = 'Default Due Date Formula';
            DataClassification = CustomerContent;
        }

        field(25; "Auto Assign Tasks"; Boolean)
        {
            Caption = 'Auto Assign Tasks to Creator';
            DataClassification = CustomerContent;
            InitValue = true;
        }

        field(30; "Enable Notifications"; Boolean)
        {
            Caption = 'Enable Notifications';
            DataClassification = CustomerContent;
            InitValue = true;
        }

        field(35; "Notification Days Before"; Integer)
        {
            Caption = 'Notification Days Before Due Date';
            DataClassification = CustomerContent;
            InitValue = 1;
            MinValue = 0;
            MaxValue = 30;
        }

        field(40; "Max Tasks Per User"; Integer)
        {
            Caption = 'Maximum Tasks Per User';
            DataClassification = CustomerContent;
            InitValue = 100;
            MinValue = 0;
        }

        field(50; "Archive Completed Tasks"; Boolean)
        {
            Caption = 'Archive Completed Tasks';
            DataClassification = CustomerContent;
            InitValue = false;
        }

        field(55; "Archive After Days"; Integer)
        {
            Caption = 'Archive Completed Tasks After (Days)';
            DataClassification = CustomerContent;
            InitValue = 30;
            MinValue = 1;
        }
        field(56; "Transaction Nos."; Code[20])
        {
            Caption = 'Transaction Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        "Primary Key" := '';
    end;

    procedure GetRecordOnce()
    begin
        if not Get() then begin
            Init();
            Insert();
        end;
    end;
}
