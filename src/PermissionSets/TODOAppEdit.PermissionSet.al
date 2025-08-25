permissionset 50100 "TODO App - Edit"
{
    Caption = 'TODO Management - Edit';
    Assignable = true;

    Permissions =
        tabledata "TODO Task" = RIMD,
        tabledata "TODO Category" = RIMD,
        tabledata "TODO Setup" = RIMD,
        tabledata "TODO Time Log" = RIMD,
        table "TODO Task" = X,
        table "TODO Category" = X,
        table "TODO Setup" = X,
        table "TODO Time Log" = X,
        page "TODO Task List" = X,
        page "TODO Task Card" = X,
        page "TODO Categories" = X,
        page "TODO Setup" = X,
        page "TODO Time Log Card" = X,
        page "TODO Time Summary FactBox" = X,
        codeunit "TODO Task Manager" = X,
        codeunit "TODO Task Validator" = X,
        codeunit "TODO Notification Manager" = X;
}
