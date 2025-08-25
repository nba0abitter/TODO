page 50107 "TODO Time Summary FactBox"
{
    Caption = 'Time Summary';
    PageType = CardPart;
    SourceTable = "TODO Task";

    layout
    {
        area(content)
        {
            group(TimeSummary)
            {
                Caption = 'Time Summary';

                field("Estimated Hours"; Rec."Estimated Hours")
                {
                    ApplicationArea = All;
                    Caption = 'Estimated Hours';
                    ToolTip = 'Estimated hours for this task.';
                }

                field("Actual Hours"; Rec."Actual Hours")
                {
                    ApplicationArea = All;
                    Caption = 'Actual Hours';
                    ToolTip = 'Actual hours spent on this task.';
                    Style = StrongAccent;
                }

                field("Remaining Hours"; Rec."Remaining Hours")
                {
                    ApplicationArea = All;
                    Caption = 'Remaining Hours';
                    ToolTip = 'Remaining hours to complete this task.';
                }

                field("Progress Percentage"; ProgressPercentage)
                {
                    ApplicationArea = All;
                    Caption = 'Progress %';
                    ToolTip = 'Progress percentage based on time.';
                    Editable = false;
                }

                field("Timer Status"; 'Manual Tracking')
                {
                    ApplicationArea = All;
                    Caption = 'Timer Status';
                    ToolTip = 'Current timer status.';
                    Editable = false;
                    Style = Favorable;
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ProgressPercentage := Rec.GetProgressPercentage();
    end;

    var
        ProgressPercentage: Decimal;
}
