page 50106 "TODO Time Log Card"
{
    Caption = 'Time Log Entry';
    PageType = Card;
    SourceTable = "TODO Time Log";

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General';

                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number.';
                    Editable = false;
                }

                field("Task ID"; Rec."Task ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the task ID.';

                    trigger OnValidate()
                    var
                        TODOTask: Record "TODO Task";
                    begin
                        if TODOTask.Get(Rec."Task ID") then
                            TaskTitleVar := TODOTask."Task Title"
                        else
                            TaskTitleVar := '';
                        CurrPage.Update(false);
                    end;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        TODOTask: Record "TODO Task";
                        TODOTaskList: Page "TODO Task List";
                    begin
                        if TODOTaskList.RunModal() = Action::LookupOK then begin
                            TODOTaskList.GetRecord(TODOTask);
                            Rec."Task ID" := TODOTask."Task ID";
                            TaskTitleVar := TODOTask."Task Title";
                            CurrPage.Update(false);
                        end;
                    end;
                }

                field("Task Title"; TaskTitleVar)
                {
                    ApplicationArea = All;
                    Caption = 'Task Title';
                    ToolTip = 'Shows the title of the related task.';
                    Editable = false;
                }

                field("User ID"; Rec."User ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user who logged the time.';
                }

                field("Entry Type"; Rec."Entry Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of time entry.';
                }

                field("Description"; Rec."Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a description of the work performed.';
                    MultiLine = true;
                }

                field("Billable"; Rec."Billable")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if this time is billable.';
                }
            }

            group(TimeDetails)
            {
                Caption = 'Time Details';

                field("Start Time"; Rec."Start Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the time tracking started.';
                }

                field("End Time"; Rec."End Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the time tracking ended.';
                }

                field("Break Time (Minutes)"; Rec."Break Time (Minutes)")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies break time in minutes.';
                }

                field("Duration (Hours)"; Rec."Duration (Hours)")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the duration in hours.';
                    Style = StrongAccent;
                }

                field("Duration Text"; DurationTextVar)
                {
                    ApplicationArea = All;
                    Caption = 'Duration (Formatted)';
                    ToolTip = 'Shows the duration in a readable format.';
                    Editable = false;
                }
            }

            group(SystemInfo)
            {
                Caption = 'System Information';

                field("Created Date Time"; Rec."Created Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the entry was created.';
                    Editable = false;
                }

                field("Created By"; Rec."Created By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who created the entry.';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(ViewTask)
            {
                Caption = 'View Task';
                ApplicationArea = All;
                Image = Task;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'View the related task.';

                trigger OnAction()
                var
                    TODOTask: Record "TODO Task";
                    TODOTaskCard: Page "TODO Task Card";
                begin
                    if TODOTask.Get(Rec."Task ID") then begin
                        TODOTaskCard.SetRecord(TODOTask);
                        TODOTaskCard.Run();
                    end;
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        TODOTask: Record "TODO Task";
    begin
        if TODOTask.Get(Rec."Task ID") then
            TaskTitleVar := TODOTask."Task Title"
        else
            TaskTitleVar := '';

        DurationTextVar := Rec.GetDurationText();
    end;

    var
        TaskTitleVar: Text[100];
        DurationTextVar: Text[50];
}
