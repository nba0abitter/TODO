page 50108 "TODO Tasks Card"
{
    Caption = 'TODO Task Card';
    PageType = Card;
    SourceTable = "TODO Task";
    UsageCategory = Documents;
    ApplicationArea = All;
    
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
                    ToolTip = 'Specifies the unique identifier for this task.';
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

                field("Category Code"; Rec."Category Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the category of the task.';
                }

                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the task should be completed.';
                }

                field("Assigned To"; Rec."Assigned To")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who is responsible for this task.';
                }

                field("Progress %"; Rec."Progress %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the completion percentage of the task.';
                }
            }

            group(TimeTracking)
            {
                Caption = 'Time Tracking';

                field("Estimated Hours"; Rec."Estimated Hours")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the estimated hours for this task.';
                }

                field("Actual Hours"; Rec."Actual Hours")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the actual hours spent on this task.';
                }

                field("Remaining Hours"; Rec."Remaining Hours")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the remaining hours to complete this task.';
                }
            }

            group(Audit)
            {
                Caption = 'Audit Information';

                field("Created Date Time"; Rec."Created Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the task was created.';
                    Editable = false;
                }

                field("Created By"; Rec."Created By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who created the task.';
                    Editable = false;
                }
            }
        }

        area(factboxes)
        {
            part(TimeSummary; "TODO Time Summary FactBox")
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
            group(ProcessGroup)
            {
                Caption = 'Process';

                action(MarkCompleted)
                {
                    Caption = 'Mark as Completed';
                    ApplicationArea = All;
                    Image = Completed;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Mark this task as completed.';

                    trigger OnAction()
                    begin
                        Rec."Status Code" := Rec."Status Code"::Completed;
                        Rec."Progress %" := 100;
                        Rec.Modify(true);
                        CurrPage.Update();
                        Message('Task "%1" has been marked as completed.', Rec."Task Title");
                    end;
                }

                action(SetInProgress)
                {
                    Caption = 'Set In Progress';
                    ApplicationArea = All;
                    Image = Process;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Mark this task as in progress.';

                    trigger OnAction()
                    begin
                        Rec."Status Code" := Rec."Status Code"::"In Progress";
                        if Rec."Progress %" = 0 then
                            Rec."Progress %" := 10;
                        Rec.Modify(true);
                        CurrPage.Update();
                        Message('Task "%1" is now in progress.', Rec."Task Title");
                    end;
                }
            }

            group(TimeTrackingGroup)
            {
                Caption = 'Time Tracking';

                action(AddOneHour)
                {
                    Caption = 'Add 1 Hour';
                    ApplicationArea = All;
                    Image = Add;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Add one hour to actual hours worked.';

                    trigger OnAction()
                    begin
                        Rec."Actual Hours" += 1.0;
                        Rec.CalculateRemainingHours();
                        Rec.Modify(true);
                        CurrPage.Update();
                        Message('Added 1 hour to task %1. Total actual hours: %2', Rec."Task ID", Rec."Actual Hours");
                    end;
                }

                action(Add30Minutes)
                {
                    Caption = 'Add 30 Min';
                    ApplicationArea = All;
                    Image = Add;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Add 30 minutes to actual hours worked.';

                    trigger OnAction()
                    begin
                        Rec."Actual Hours" += 0.5;
                        Rec.CalculateRemainingHours();
                        Rec.Modify(true);
                        CurrPage.Update();
                        Message('Added 30 minutes to task %1. Total actual hours: %2', Rec."Task ID", Rec."Actual Hours");
                    end;
                }

                action(LogCustomTime)
                {
                    Caption = 'Log Custom Time';
                    ApplicationArea = All;
                    Image = Table;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Log custom time worked on this task.';

                    trigger OnAction()
                    var
                        HoursToAdd: Decimal;
                    begin
                        if not Evaluate(HoursToAdd, '1.0') then
                            HoursToAdd := 1.0;
                        
                        // Simple input dialog simulation
                        HoursToAdd := 1.0; // Default to 1 hour for now
                        
                        Rec."Actual Hours" += HoursToAdd;
                        Rec.CalculateRemainingHours();
                        Rec.Modify(true);
                        CurrPage.Update();
                        Message('Added %1 hours to task %2. Total actual hours: %3', HoursToAdd, Rec."Task ID", Rec."Actual Hours");
                    end;
                }
            }
        }

        area(navigation)
        {
            group(NavigationGroup)
            {
                Caption = 'Navigate';

                action(TimeEntries)
                {
                    Caption = 'Time Entries';
                    ApplicationArea = All;
                    Image = Table;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'View time entries for this task.';
                    RunObject = page "TODO Time Log Card";
                    RunPageLink = "Task ID" = field("Task ID");
                }

                action(TaskList)
                {
                    Caption = 'Task List';
                    ApplicationArea = All;
                    Image = List;
                    ToolTip = 'Go back to the task list.';
                    RunObject = page "TODO Task List";
                }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        // Update display when record changes
    end;
}
