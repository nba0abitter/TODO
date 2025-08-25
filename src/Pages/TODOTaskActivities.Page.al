page 50104 "TODO Task Activities"
{
    Caption = 'TODO Task Activities';
    PageType = CardPart;
    SourceTable = "TODO Task";
    RefreshOnActivate = true;

    layout
    {
        area(content)
        {
            cuegroup(TaskOverview)
            {
                Caption = 'My Tasks';

                field(OpenTasks; OpenTasksCount)
                {
                    ApplicationArea = All;
                    Caption = 'Open Tasks';
                    ToolTip = 'Number of open tasks assigned to you.';
                    DrillDownPageId = "TODO Task List";

                    trigger OnDrillDown()
                    var
                        TODOTask: Record "TODO Task";
                        TODOTaskList: Page "TODO Task List";
                    begin
                        TODOTask.SetRange("Assigned To", CopyStr(UserId, 1, 50));
                        TODOTask.SetRange("Status Code", TODOTask."Status Code"::Open);
                        TODOTaskList.SetTableView(TODOTask);
                        TODOTaskList.Run();
                    end;
                }

                field(InProgressTasks; InProgressTasksCount)
                {
                    ApplicationArea = All;
                    Caption = 'In Progress';
                    ToolTip = 'Number of tasks currently in progress.';
                    DrillDownPageId = "TODO Task List";

                    trigger OnDrillDown()
                    var
                        TODOTask: Record "TODO Task";
                        TODOTaskList: Page "TODO Task List";
                    begin
                        TODOTask.SetRange("Assigned To", CopyStr(UserId, 1, 50));
                        TODOTask.SetRange("Status Code", TODOTask."Status Code"::"In Progress");
                        TODOTaskList.SetTableView(TODOTask);
                        TODOTaskList.Run();
                    end;
                }

                field(OverdueTasks; OverdueTasksCount)
                {
                    ApplicationArea = All;
                    Caption = 'Overdue';
                    ToolTip = 'Number of overdue tasks.';
                    Style = Unfavorable;
                    StyleExpr = OverdueTasksCount > 0;
                    DrillDownPageId = "TODO Task List";

                    trigger OnDrillDown()
                    var
                        TODOTask: Record "TODO Task";
                        TODOTaskList: Page "TODO Task List";
                    begin
                        TODOTask.SetRange("Assigned To", CopyStr(UserId, 1, 50));
                        TODOTask.SetFilter("Due Date", '<%1', Today);
                        TODOTask.SetFilter("Status Code", '<>%1', TODOTask."Status Code"::Completed);
                        TODOTaskList.SetTableView(TODOTask);
                        TODOTaskList.Run();
                    end;
                }

                field(CompletedTasks; CompletedTasksCount)
                {
                    ApplicationArea = All;
                    Caption = 'Completed This Week';
                    ToolTip = 'Number of tasks completed this week.';
                    Style = Favorable;
                    DrillDownPageId = "TODO Task List";

                    trigger OnDrillDown()
                    var
                        TODOTask: Record "TODO Task";
                        TODOTaskList: Page "TODO Task List";
                    begin
                        TODOTask.SetRange("Assigned To", CopyStr(UserId, 1, 50));
                        TODOTask.SetRange("Status Code", TODOTask."Status Code"::Completed);
                        TODOTask.SetFilter("Completed Date Time", '%1..%2', CreateDateTime(CalcDate('<-CW>', Today), 0T), CreateDateTime(CalcDate('<CW>', Today), 235959T));
                        TODOTaskList.SetTableView(TODOTask);
                        TODOTaskList.Run();
                    end;
                }
            }

            cuegroup(QuickActions)
            {
                Caption = 'Quick Actions';

                actions
                {
                    action(NewTask)
                    {
                        ApplicationArea = All;
                        Caption = 'New Task';
                        ToolTip = 'Create a new task.';

                        trigger OnAction()
                        var
                            TODOTask: Record "TODO Task";
                            TODOTaskCard: Page "TODO Task Card";
                        begin
                            TODOTask.Init();
                            TODOTaskCard.SetRecord(TODOTask);
                            if TODOTaskCard.RunModal() = Action::OK then
                                UpdateCounters();
                        end;
                    }

                    action(ViewAllTasks)
                    {
                        ApplicationArea = All;
                        Caption = 'View All Tasks';
                        ToolTip = 'View all your tasks.';

                        trigger OnAction()
                        var
                            TODOTask: Record "TODO Task";
                            TODOTaskList: Page "TODO Task List";
                        begin
                            TODOTask.SetRange("Assigned To", CopyStr(UserId, 1, 50));
                            TODOTaskList.SetTableView(TODOTask);
                            TODOTaskList.Run();
                        end;
                    }
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        UpdateCounters();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        UpdateCounters();
    end;

    local procedure UpdateCounters()
    var
        TODOTask: Record "TODO Task";
        UserID: Code[50];
    begin
        UserID := CopyStr(UserId, 1, 50);

        // Count open tasks
        TODOTask.SetRange("Assigned To", UserID);
        TODOTask.SetRange("Status Code", TODOTask."Status Code"::Open);
        OpenTasksCount := TODOTask.Count;

        // Count in progress tasks
        TODOTask.SetRange("Status Code", TODOTask."Status Code"::"In Progress");
        InProgressTasksCount := TODOTask.Count;

        // Count overdue tasks
        TODOTask.SetFilter("Due Date", '<%1', Today);
        TODOTask.SetFilter("Status Code", '<>%1', TODOTask."Status Code"::Completed);
        OverdueTasksCount := TODOTask.Count;

        // Count completed tasks this week
        TODOTask.SetRange("Status Code", TODOTask."Status Code"::Completed);
        TODOTask.SetFilter("Completed Date Time", '%1..%2', CreateDateTime(CalcDate('<-CW>', Today), 0T), CreateDateTime(CalcDate('<CW>', Today), 235959T));
        TODOTask.SetRange("Due Date");
        CompletedTasksCount := TODOTask.Count;

        CurrPage.Update(false);
    end;

    var
        OpenTasksCount: Integer;
        InProgressTasksCount: Integer;
        OverdueTasksCount: Integer;
        CompletedTasksCount: Integer;
}
