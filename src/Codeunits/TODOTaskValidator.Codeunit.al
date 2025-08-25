codeunit 50101 "TODO Task Validator"
{
    /// <summary>
    /// Validates TODO task data according to business rules
    /// </summary>

    procedure ValidateTaskData(var TODOTask: Record "TODO Task"): Boolean
    begin
        if not ValidateTitle(TODOTask."Task Title") then
            exit(false);

        if not ValidateDueDate(TODOTask."Due Date") then
            exit(false);

        if not ValidateProgress(TODOTask."Progress %") then
            exit(false);

        if not ValidateCategory(TODOTask."Category Code") then
            exit(false);

        exit(true);
    end;

    local procedure ValidateTitle(TaskTitle: Text[100]): Boolean
    begin
        if TaskTitle = '' then
            Error(EmptyTitleErr);

        if StrLen(TaskTitle) < 3 then
            Error(TitleTooShortErr);

        exit(true);
    end;

    local procedure ValidateDueDate(DueDate: Date): Boolean
    var
        TODOSetup: Record "TODO Setup";
        MinDate: Date;
    begin
        if DueDate = 0D then
            exit(true); // Optional field

        TODOSetup.GetRecordOnce();

        // Check if due date is too far in the past (more than 1 year)
        MinDate := CalcDate('<-1Y>', Today);
        if DueDate < MinDate then
            Error(DueDateTooEarlyErr, DueDate);

        exit(true);
    end;

    local procedure ValidateProgress(Progress: Decimal): Boolean
    begin
        if (Progress < 0) or (Progress > 100) then
            Error(InvalidProgressErr, Progress);

        exit(true);
    end;

    local procedure ValidateCategory(CategoryCode: Code[20]): Boolean
    var
        TODOCategory: Record "TODO Category";
    begin
        if CategoryCode = '' then
            exit(true); // Optional field

        if not TODOCategory.Get(CategoryCode) then
            Error(CategoryNotFoundErr, CategoryCode);

        if not TODOCategory.Active then
            Error(CategoryInactiveErr, CategoryCode);

        exit(true);
    end;

    procedure ValidateUserTaskLimit(UserID: Code[50]): Boolean
    var
        TODOTask: Record "TODO Task";
        TODOSetup: Record "TODO Setup";
        TaskCount: Integer;
    begin
        TODOSetup.GetRecordOnce();

        if TODOSetup."Max Tasks Per User" = 0 then
            exit(true); // No limit

        TODOTask.SetRange("Assigned To", UserID);
        TODOTask.SetFilter("Status Code", '<>%1', TODOTask."Status Code"::Completed);
        TaskCount := TODOTask.Count;

        if TaskCount >= TODOSetup."Max Tasks Per User" then
            Error(TaskLimitExceededErr, TODOSetup."Max Tasks Per User", UserID);

        exit(true);
    end;

    var
        EmptyTitleErr: Label 'Task title cannot be empty.';
        TitleTooShortErr: Label 'Task title must be at least 3 characters long.';
        DueDateTooEarlyErr: Label 'Due date %1 is too early. Please select a date within the last year.', Comment = '%1 = Due Date';
        InvalidProgressErr: Label 'Progress %1 is invalid. Progress must be between 0 and 100.', Comment = '%1 = Progress value';
        CategoryNotFoundErr: Label 'Category %1 does not exist.', Comment = '%1 = Category Code';
        CategoryInactiveErr: Label 'Category %1 is not active.', Comment = '%1 = Category Code';
        TaskLimitExceededErr: Label 'User %2 has reached the maximum number of tasks (%1). Complete or delete existing tasks before creating new ones.', Comment = '%1 = Max tasks, %2 = User ID';
}
