page 50103 "TODO Setup"
{
    Caption = 'TODO Setup';
    PageType = Card;
    SourceTable = "TODO Setup";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = 'General Settings';

                field("Default Priority"; Rec."Default Priority")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default priority for new tasks.';
                }

                field("Default Category Code"; Rec."Default Category Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default category for new tasks.';
                }

                field("Default Due Date Formula"; Rec."Default Due Date Formula")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the default due date formula for new tasks (e.g., +7D for 7 days from creation).';
                }

                field("Auto Assign Tasks"; Rec."Auto Assign Tasks")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether new tasks should be automatically assigned to their creator.';
                }

                field("Max Tasks Per User"; Rec."Max Tasks Per User")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the maximum number of active tasks per user (0 = no limit).';
                }
            }

            group(Notifications)
            {
                Caption = 'Notification Settings';

                field("Enable Notifications"; Rec."Enable Notifications")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether to enable task notifications.';
                }

                field("Notification Days Before"; Rec."Notification Days Before")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how many days before the due date to send notifications.';
                    Enabled = Rec."Enable Notifications";
                }
            }

            group(Archiving)
            {
                Caption = 'Archive Settings';

                field("Archive Completed Tasks"; Rec."Archive Completed Tasks")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether completed tasks should be automatically archived.';
                }

                field("Archive After Days"; Rec."Archive After Days")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies after how many days completed tasks should be archived.';
                    Enabled = Rec."Archive Completed Tasks";
                }
            }
            group(Numberseries)
            {
                Caption = 'Number Series Settings';

                field("Transaction Nos."; Rec."Transaction Nos.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number series to use for task IDs.';
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(ResetToDefaults)
            {
                Caption = 'Reset to Defaults';
                ApplicationArea = All;
                Image = Restore;
                ToolTip = 'Reset all settings to their default values.';

                trigger OnAction()
                begin
                    if Confirm(ResetToDefaultsQst) then begin
                        ResetToDefaultsProcedure();
                        CurrPage.Update(false);
                        Message(SettingsResetMsg);
                    end;
                end;
            }

            action(TestNotifications)
            {
                Caption = 'Test Notifications';
                ApplicationArea = All;
                Image = TestFile;
                ToolTip = 'Send a test notification to verify notification settings.';
                Enabled = Rec."Enable Notifications";

                trigger OnAction()
                var
                    TestTask: Record "TODO Task";
                    NotificationMgmt: Codeunit "TODO Notification Manager";
                begin
                    // Create a temporary test task
                    TestTask.Init();
                    TestTask."Task ID" := 'TEST001';
                    TestTask."Task Title" := 'Test Notification Task';
                    TestTask."Due Date" := Today;

                    NotificationMgmt.NotifyTaskDueSoon(TestTask);
                    Message(TestNotificationSentMsg);
                end;
            }
        }

        area(navigation)
        {
            action(Categories)
            {
                Caption = 'Categories';
                ApplicationArea = All;
                Image = Category;
                RunObject = page "TODO Categories";
                ToolTip = 'View and manage task categories.';
            }

            action(TaskList)
            {
                Caption = 'Task List';
                ApplicationArea = All;
                Image = TaskList;
                RunObject = page "TODO Task List";
                ToolTip = 'View all tasks.';
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.GetRecordOnce();
    end;

    local procedure ResetToDefaultsProcedure()
    begin
        Rec."Default Priority" := Rec."Default Priority"::Normal;
        Rec."Default Category Code" := '';
        Clear(Rec."Default Due Date Formula");
        Rec."Auto Assign Tasks" := true;
        Rec."Enable Notifications" := true;
        Rec."Notification Days Before" := 1;
        Rec."Max Tasks Per User" := 100;
        Rec."Archive Completed Tasks" := false;
        Rec."Archive After Days" := 30;
        Rec.Modify();
    end;

    var
        ResetToDefaultsQst: Label 'Do you want to reset all settings to their default values?';
        SettingsResetMsg: Label 'Settings have been reset to default values.';
        TestNotificationSentMsg: Label 'Test notification has been sent.';
}
