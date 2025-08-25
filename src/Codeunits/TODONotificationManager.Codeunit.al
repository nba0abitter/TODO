codeunit 50102 "TODO Notification Manager"
{
    /// <summary>
    /// Manages notifications for TODO tasks
    /// </summary>

    procedure NotifyTaskCreated(TODOTask: Record "TODO Task")
    var
        Notification: Notification;
    begin
        Notification.Id := CreateGuid();
        Notification.Message := StrSubstNo(TaskCreatedMsg, TODOTask."Task Title");
        Notification.Scope := NotificationScope::LocalScope;
        Notification.AddAction(ViewTaskTxt, Codeunit::"TODO Notification Manager", 'ViewTask');
        Notification.SetData('TaskID', TODOTask."Task ID");
        Notification.Send();
    end;

    procedure NotifyTaskOverdue(TODOTask: Record "TODO Task")
    var
        Notification: Notification;
    begin
        Notification.Id := CreateGuid();
        Notification.Message := StrSubstNo(TaskOverdueMsg, TODOTask."Task Title", TODOTask."Due Date");
        Notification.Scope := NotificationScope::LocalScope;
        Notification.AddAction(ViewTaskTxt, Codeunit::"TODO Notification Manager", 'ViewTask');
        Notification.AddAction(RescheduleTaskTxt, Codeunit::"TODO Notification Manager", 'RescheduleTask');
        Notification.SetData('TaskID', TODOTask."Task ID");
        Notification.Send();
    end;

    procedure NotifyTaskDueSoon(TODOTask: Record "TODO Task")
    var
        Notification: Notification;
    begin
        Notification.Id := CreateGuid();
        Notification.Message := StrSubstNo(TaskDueSoonMsg, TODOTask."Task Title", TODOTask."Due Date");
        Notification.Scope := NotificationScope::LocalScope;
        Notification.AddAction(ViewTaskTxt, Codeunit::"TODO Notification Manager", 'ViewTask');
        Notification.AddAction(MarkCompletedTxt, Codeunit::"TODO Notification Manager", 'MarkCompleted');
        Notification.SetData('TaskID', TODOTask."Task ID");
        Notification.Send();
    end;

    procedure ProcessOverdueNotifications()
    var
        TODOTask: Record "TODO Task";
        TODOSetup: Record "TODO Setup";
    begin
        TODOSetup.GetRecordOnce();

        if not TODOSetup."Enable Notifications" then
            exit;

        // Find overdue tasks
        TODOTask.SetFilter("Due Date", '<%1', Today);
        TODOTask.SetFilter("Status Code", '<>%1', TODOTask."Status Code"::Completed);
        TODOTask.SetRange("Assigned To", CopyStr(UserId, 1, 50));

        if TODOTask.FindSet() then
            repeat
                NotifyTaskOverdue(TODOTask);
            until TODOTask.Next() = 0;
    end;

    procedure ProcessDueSoonNotifications()
    var
        TODOTask: Record "TODO Task";
        TODOSetup: Record "TODO Setup";
        DueDate: Date;
    begin
        TODOSetup.GetRecordOnce();

        if not TODOSetup."Enable Notifications" then
            exit;

        DueDate := CalcDate('<+' + Format(TODOSetup."Notification Days Before") + 'D>', Today);

        // Find tasks due soon
        TODOTask.SetRange("Due Date", DueDate);
        TODOTask.SetFilter("Status Code", '<>%1', TODOTask."Status Code"::Completed);
        TODOTask.SetRange("Assigned To", CopyStr(UserId, 1, 50));

        if TODOTask.FindSet() then
            repeat
                NotifyTaskDueSoon(TODOTask);
            until TODOTask.Next() = 0;
    end;

    procedure ViewTask(Notification: Notification)
    var
        TODOTask: Record "TODO Task";
        TODOTaskCard: Page "TODO Task Card";
        TaskID: Code[20];
    begin
        TaskID := CopyStr(Notification.GetData('TaskID'), 1, 20);

        if TODOTask.Get(TaskID) then begin
            TODOTaskCard.SetRecord(TODOTask);
            TODOTaskCard.Run();
        end;
    end;

    procedure RescheduleTask(Notification: Notification)
    var
        TODOTask: Record "TODO Task";
        TaskID: Code[20];
        NewDueDate: Date;
    begin
        TaskID := CopyStr(Notification.GetData('TaskID'), 1, 20);

        if TODOTask.Get(TaskID) then begin
            NewDueDate := TODOTask."Due Date" + 7; // Add one week
            TODOTask.Validate("Due Date", NewDueDate);
            TODOTask.Modify(true);

            Message(TaskRescheduledMsg, TODOTask."Task Title", NewDueDate);
        end;
    end;

    procedure MarkCompleted(Notification: Notification)
    var
        TODOTask: Record "TODO Task";
        TODOTaskManager: Codeunit "TODO Task Manager";
        TaskID: Code[20];
    begin
        TaskID := CopyStr(Notification.GetData('TaskID'), 1, 20);

        if TODOTask.Get(TaskID) then begin
            TODOTaskManager.MarkTaskAsCompleted(TODOTask);
            Message(TaskCompletedMsg, TODOTask."Task Title");
        end;
    end;

    var
        TaskCreatedMsg: Label 'Task "%1" has been created successfully.', Comment = '%1 = Task Title';
        TaskOverdueMsg: Label 'Task "%1" was due on %2 and is now overdue.', Comment = '%1 = Task Title, %2 = Due Date';
        TaskDueSoonMsg: Label 'Task "%1" is due on %2.', Comment = '%1 = Task Title, %2 = Due Date';
        TaskRescheduledMsg: Label 'Task "%1" has been rescheduled to %2.', Comment = '%1 = Task Title, %2 = New Due Date';
        TaskCompletedMsg: Label 'Task "%1" has been marked as completed.', Comment = '%1 = Task Title';
        ViewTaskTxt: Label 'View Task';
        RescheduleTaskTxt: Label 'Reschedule';
        MarkCompletedTxt: Label 'Mark Completed';
}
