pageextension 50100 "TODO Business Manager RC" extends "Business Manager Role Center"
{
    layout
    {
        // addlast(Control54)
        // {
        //     part(TODOTasks; "TODO Task Activities")
        //     {
        //         ApplicationArea = Basic, Suite;
        //         Caption = 'My TODO Tasks';
        //     }
        // }
    }

    actions
    {
        addlast(sections)
        {
            group(TODOManagement)
            {
                Caption = 'TODO Management';
                ToolTip = 'Manage your tasks and todo items.';

                action(MyTasks)
                {
                    Caption = 'My Tasks';
                    ApplicationArea = Basic, Suite;
                    RunObject = page "TODO Task List";
                    RunPageView = where("Status Code" = filter('<>Completed'));
                    ToolTip = 'View and manage your assigned tasks.';
                }

                action(NewTask)
                {
                    Caption = 'New Task';
                    ApplicationArea = Basic, Suite;
                    RunObject = page "TODO Task Card";
                    RunPageMode = Create;
                    Image = New;
                    ToolTip = 'Create a new task.';
                }

                action(OverdueTasks)
                {
                    Caption = 'Overdue Tasks';
                    ApplicationArea = Basic, Suite;
                    RunObject = page "TODO Task List";
                    RunPageView = where("Due Date" = filter('<Today'), "Status Code" = filter('<>Completed'));
                    Image = Warning;
                    ToolTip = 'View overdue tasks that need attention.';
                }

                action(TODOCategories)
                {
                    Caption = 'Categories';
                    ApplicationArea = Basic, Suite;
                    RunObject = page "TODO Categories";
                    Image = Category;
                    ToolTip = 'Manage task categories.';
                }

                action(TODOSetup)
                {
                    Caption = 'TODO Setup';
                    ApplicationArea = Basic, Suite;
                    RunObject = page "TODO Setup";
                    Image = Setup;
                    ToolTip = 'Configure TODO management settings.';
                }
            }
        }
    }
}
