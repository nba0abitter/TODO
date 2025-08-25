permissionset 50105 "TODO Time Tracking"
{
    Caption = 'TODO Time Tracking';
    Assignable = true;

    Permissions = 
        table "TODO Time Log" = X,
        page "TODO Time Log Card" = X,
        page "TODO Time Summary FactBox" = X;
}
