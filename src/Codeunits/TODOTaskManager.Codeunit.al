codeunit 50100 "TODO Task Manager"
{
    /// <summary>
    /// Central management codeunit for TODO tasks
    /// </summary>

    procedure CreateTask(var TODOTask: Record "TODO Task"): Boolean
    var
        TaskValidator: Codeunit "TODO Task Validator";
        NotificationMgmt: Codeunit "TODO Notification Manager";
    begin
        // Generate Task ID if not already set
        // if TODOTask."Task ID" = '' then
        //     TODOTask."Task ID" := GetTransactionNos();

        // Validate task data
        if not TaskValidator.ValidateTaskData(TODOTask) then
            exit(false);

        // Set default values
        SetDefaultValues(TODOTask);

        // Fire before event
        OnBeforeCreateTask(TODOTask);

        // Insert task
        if not TODOTask.Insert(true) then
            exit(false);

        // Send notifications
        if GetTODOSetup()."Enable Notifications" then
            NotificationMgmt.NotifyTaskCreated(TODOTask);

        // Fire after event
        OnAfterCreateTask(TODOTask);

        exit(true);
    end;

    // procedure PrepareNewTask(var TODOTask: Record "TODO Task"): Boolean
    // var
    //     TaskValidator: Codeunit "TODO Task Validator";
    // begin
    //     // Generate Task ID if not already set
    //     if TODOTask."Task ID" = '' then
    //         TODOTask."Task ID" := GetTransactionNos();

    //     // Validate task data
    //     if not TaskValidator.ValidateTaskData(TODOTask) then
    //         exit(false);

    //     // Set default values
    //     SetDefaultValues(TODOTask);

    //     // Fire before event
    //     OnBeforeCreateTask(TODOTask);

    //     exit(true);
    // end;

    procedure OnTaskInserted(var TODOTask: Record "TODO Task")
    var
        NotificationMgmt: Codeunit "TODO Notification Manager";
    begin
        // Send notifications
        if GetTODOSetup()."Enable Notifications" then
            NotificationMgmt.NotifyTaskCreated(TODOTask);

        // Fire after event
        OnAfterCreateTask(TODOTask);
    end;

    procedure UpdateTask(var TODOTask: Record "TODO Task"): Boolean
    var
        xTODOTask: Record "TODO Task";
        TaskValidator: Codeunit "TODO Task Validator";
    begin
        xTODOTask := TODOTask;

        // Validate task data
        if not TaskValidator.ValidateTaskData(TODOTask) then
            exit(false);

        // Fire before event
        OnBeforeModifyTask(TODOTask, xTODOTask);

        // Update task
        if not TODOTask.Modify(true) then
            exit(false);

        // Fire after event
        OnAfterModifyTask(TODOTask, xTODOTask);

        exit(true);
    end;

    procedure DeleteTask(var TODOTask: Record "TODO Task"): Boolean
    begin
        if not Confirm(DeleteTaskQst, false, TODOTask."Task Title") then
            exit(false);

        // Fire before event
        OnBeforeDeleteTask(TODOTask);

        // Delete task
        if not TODOTask.Delete(true) then
            exit(false);

        // Fire after event
        OnAfterDeleteTask(TODOTask);

        exit(true);
    end;

    procedure MarkTaskAsCompleted(var TODOTask: Record "TODO Task")
    begin
        TODOTask.Validate("Status Code", TODOTask."Status Code"::Completed);
        TODOTask.Modify(true);

        OnAfterTaskCompleted(TODOTask);
    end;

    procedure DuplicateTask(SourceTask: Record "TODO Task"; var NewTask: Record "TODO Task"): Boolean
    begin
        NewTask.Init();
        NewTask.TransferFields(SourceTask);

        // Clear system fields
        Clear(NewTask."Task ID");
        Clear(NewTask."Created Date Time");
        Clear(NewTask."Created By");
        Clear(NewTask."Modified Date Time");
        Clear(NewTask."Modified By");
        Clear(NewTask."Completed Date Time");
        Clear(NewTask."Completed By");

        // Reset status and progress
        NewTask."Status Code" := NewTask."Status Code"::Open;
        NewTask."Progress %" := 0;

        // Adjust title
        NewTask."Task Title" := CopyStr('Copy of ' + SourceTask."Task Title", 1, 100);

        // Adjust due date
        if SourceTask."Due Date" <> 0D then
            NewTask."Due Date" := CalcDate('<+1W>', SourceTask."Due Date");

        exit(CreateTask(NewTask));
    end;

    procedure GetOpenTasksCount(UserID: Code[50]): Integer
    var
        TODOTask: Record "TODO Task";
    begin
        TODOTask.SetRange("Assigned To", UserID);
        TODOTask.SetRange("Status Code", TODOTask."Status Code"::Open);
        exit(TODOTask.Count);
    end;

    procedure GetOverdueTasksCount(UserID: Code[50]): Integer
    var
        TODOTask: Record "TODO Task";
    begin
        TODOTask.SetRange("Assigned To", UserID);
        TODOTask.SetFilter("Due Date", '<%1', Today);
        TODOTask.SetFilter("Status Code", '<>%1', TODOTask."Status Code"::Completed);
        exit(TODOTask.Count);
    end;

    local procedure SetDefaultValues(var TODOTask: Record "TODO Task")
    var
        TODOSetup: Record "TODO Setup";
    begin
        TODOSetup.GetRecordOnce();

        if TODOTask."Priority Level" = TODOTask."Priority Level"::Low then
            if TODOSetup."Default Priority" <> TODOTask."Priority Level"::Low then
                TODOTask."Priority Level" := TODOSetup."Default Priority";

        if (TODOTask."Category Code" = '') and (TODOSetup."Default Category Code" <> '') then
            TODOTask."Category Code" := TODOSetup."Default Category Code";

        if TODOTask."Due Date" = 0D then
            if Format(TODOSetup."Default Due Date Formula") <> '' then
                TODOTask."Due Date" := CalcDate(TODOSetup."Default Due Date Formula", Today);

        if (TODOTask."Assigned To" = '') and TODOSetup."Auto Assign Tasks" then
            TODOTask."Assigned To" := CopyStr(UserId, 1, 50);
    end;

    local procedure GetTODOSetup(): Record "TODO Setup"
    var
        TODOSetup: Record "TODO Setup";
    begin
        TODOSetup.GetRecordOnce();
        exit(TODOSetup);
    end;

    procedure GetTransactionNos() TransactionNo: Code[20]
    var
        TODOSetup: Record "TODO Setup";
        NoSeries: Codeunit "No. Series";
    begin
        TODOSetup.Get();
        TransactionNo := NoSeries.GetNextNo(TODOSetup."Transaction Nos.", today, true);
    end;

    [IntegrationEvent(false, false)]
    procedure OnBeforeCreateTask(var TODOTask: Record "TODO Task")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterCreateTask(var TODOTask: Record "TODO Task")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnBeforeModifyTask(var TODOTask: Record "TODO Task"; xTODOTask: Record "TODO Task")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterModifyTask(var TODOTask: Record "TODO Task"; xTODOTask: Record "TODO Task")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnBeforeDeleteTask(var TODOTask: Record "TODO Task")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterDeleteTask(var TODOTask: Record "TODO Task")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterTaskCompleted(var TODOTask: Record "TODO Task")
    begin
    end;

    var
        DeleteTaskQst: Label 'Do you want to delete task "%1"?', Comment = '%1 = Task Title';
}
