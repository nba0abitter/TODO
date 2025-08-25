permissionset 50101 "TODO App - View"
{
    Caption = 'TODO Management - View';
    Assignable = true;

    Permissions =
        tabledata "TODO Task" = R,
        tabledata "TODO Category" = R,
        tabledata "TODO Setup" = R,
        table "TODO Task" = X,
        table "TODO Category" = X,
        table "TODO Setup" = X,
        page "TODO Task List" = X,
        page "TODO Task Card" = X,
        page "TODO Categories" = X,
        page "TODO Setup" = X,
        codeunit "TODO Task Validator" = X,
        codeunit "TODO Notification Manager" = X;
}
