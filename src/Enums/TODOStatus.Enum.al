enum 50100 "TODO Status"
{
    Extensible = true;
    Caption = 'TODO Status';

    value(0; Open)
    {
        Caption = 'Open';
    }

    value(1; "In Progress")
    {
        Caption = 'In Progress';
    }

    value(2; Completed)
    {
        Caption = 'Completed';
    }

    value(3; Cancelled)
    {
        Caption = 'Cancelled';
    }
}
