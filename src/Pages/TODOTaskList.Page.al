page 50100 "TODO Task List"
{
    Caption = 'TODO Tasks';
    PageType = List;
    SourceTable = "TODO Task";
    UsageCategory = Lists;
    ApplicationArea = All;
    Editable = false;
    CardPageId = "TODO Task Card";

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
                    Style = Strong;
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
                    ToolTip = 'Specifies when the task is due.';
                }

                field("Progress %"; Rec."Progress %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the completion progress of the task.';
                }

                field("Assigned To"; Rec."Assigned To")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who is assigned to the task.';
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
            group(NewGroup)
            {
                Caption = 'New';

                action(NewTask)
                {
                    Caption = 'New Task';
                    ApplicationArea = All;
                    Image = New;
                    Promoted = true;
                    PromotedCategory = New;
                    PromotedIsBig = true;
                    PromotedOnly = true;
                    ToolTip = 'Create a new task.';

                    trigger OnAction()
                    var
                        TODOTask: Record "TODO Task";
                        TODOTaskCard: Page "TODO Task Card";
                    begin
                        TODOTask.Init();
                        TODOTaskCard.SetRecord(TODOTask);
                        TODOTaskCard.SetTableView(TODOTask);
                        if TODOTaskCard.RunModal() = Action::OK then
                            CurrPage.Update(false);
                    end;
                }

                action(DuplicateTask)
                {
                    Caption = 'Duplicate';
                    ApplicationArea = All;
                    Image = Copy;
                    Promoted = true;
                    PromotedCategory = New;
                    ToolTip = 'Create a copy of the selected task.';

                    trigger OnAction()
                    var
                        NewTask: Record "TODO Task";
                        TODOTaskManager: Codeunit "TODO Task Manager";
                    begin
                        if TODOTaskManager.DuplicateTask(Rec, NewTask) then begin
                            Message(TaskDuplicatedMsg, Rec."Task Title", NewTask."Task ID");
                            CurrPage.Update(false);
                        end;
                    end;
                }
            }

            group(ProcessGroup)
            {
                Caption = 'Process';

                action(MarkCompleted)
                {
                    Caption = 'Mark as Completed';
                    ApplicationArea = All;
                    Image = Approve;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Mark the selected task as completed.';
                    Enabled = Rec."Status Code" <> Rec."Status Code"::Completed;

                    trigger OnAction()
                    var
                        TODOTaskManager: Codeunit "TODO Task Manager";
                    begin
                        TODOTaskManager.MarkTaskAsCompleted(Rec);
                        CurrPage.Update(false);
                    end;
                }

                action(SetInProgress)
                {
                    Caption = 'Set In Progress';
                    ApplicationArea = All;
                    Image = Process;
                    Promoted = true;
                    PromotedCategory = Process;
                    ToolTip = 'Mark the selected task as in progress.';
                    Enabled = Rec."Status Code" = Rec."Status Code"::Open;

                    trigger OnAction()
                    begin
                        Rec.Validate("Status Code", Rec."Status Code"::"In Progress");
                        Rec.Modify(true);
                        CurrPage.Update(false);
                    end;
                }

                action(DeleteTask)
                {
                    Caption = 'Delete';
                    ApplicationArea = All;
                    Image = Delete;
                    ToolTip = 'Delete the selected task.';

                    trigger OnAction()
                    var
                        TODOTaskManager: Codeunit "TODO Task Manager";
                    begin
                        if TODOTaskManager.DeleteTask(Rec) then
                            CurrPage.Update(false);
                    end;
                }
            }
        }

        area(navigation)
        {
            group(SetupGroup)
            {
                Caption = 'Setup';

                action(Categories)
                {
                    Caption = 'Categories';
                    ApplicationArea = All;
                    Image = Category;
                    RunObject = page "TODO Categories";
                    ToolTip = 'View and manage task categories.';
                }

                action(Setup)
                {
                    Caption = 'TODO Setup';
                    ApplicationArea = All;
                    Image = Setup;
                    RunObject = page "TODO Setup";
                    ToolTip = 'Configure TODO management settings.';
                }
            }
        }

        area(reporting)
        {
            action(ExportTasks)
            {
                Caption = 'Export to Excel';
                ApplicationArea = All;
                Image = Excel;
                ToolTip = 'Export task list to Excel.';

                trigger OnAction()
                begin
                    // TODO: Implement Excel export functionality
                    Message('Excel export functionality will be implemented in a future version.');
                end;
            }
        }
    }

    views
    {
        view(AllTasks)
        {
            Caption = 'All Tasks';
        }

        view(MyOpenTasks)
        {
            Caption = 'My Open Tasks';
            Filters = where("Assigned To" = field("Created By"), "Status Code" = const(Open));
        }

        view(MyInProgressTasks)
        {
            Caption = 'My In Progress Tasks';
            Filters = where("Assigned To" = field("Created By"), "Status Code" = const("In Progress"));
        }

        view(OverdueTasks)
        {
            Caption = 'Overdue Tasks';
            Filters = where("Status Code" = filter('<>Completed'));
        }

        view(HighPriorityTasks)
        {
            Caption = 'High Priority Tasks';
            Filters = where("Priority Level" = const(High));
        }

        view(CompletedTasks)
        {
            Caption = 'Completed Tasks';
            Filters = where("Status Code" = const(Completed));
        }
    }

    trigger OnOpenPage()
    begin
        // Set default filter to show current user's tasks
        if Rec.GetFilter("Assigned To") = '' then
            Rec.SetRange("Assigned To", CopyStr(UserId, 1, 50));
    end;

    var
        TaskDuplicatedMsg: Label 'Task "%1" has been duplicated. New task ID: %2', Comment = '%1 = Original Task Title, %2 = New Task ID';
}
