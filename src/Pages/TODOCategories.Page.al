page 50102 "TODO Categories"
{
    Caption = 'TODO Categories';
    PageType = List;
    SourceTable = "TODO Category";
    UsageCategory = Administration;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            repeater(Categories)
            {
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unique code for the category.';
                }

                field("Description"; Rec."Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the category.';
                }

                field("Color"; Rec."Color")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the color associated with the category.';
                }

                field("Active"; Rec."Active")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the category is active and can be used.';
                }

                field("Sort Order"; Rec."Sort Order")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the sort order for the category.';
                }

                field(UsageCount; Rec.GetUsageCount())
                {
                    ApplicationArea = All;
                    Caption = 'Usage Count';
                    ToolTip = 'Shows how many tasks use this category.';
                    Editable = false;
                }

                field("Created Date Time"; Rec."Created Date Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the category was created.';
                    Editable = false;
                }

                field("Created By"; Rec."Created By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who created the category.';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(CreateDefaultCategories)
            {
                Caption = 'Create Default Categories';
                ApplicationArea = All;
                Image = Setup;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Create a set of default categories.';

                trigger OnAction()
                begin
                    CreateDefaultCategoriesProcedure();
                    CurrPage.Update(false);
                end;
            }

            action(ShowInactiveCat)
            {
                Caption = 'Show Inactive';
                ApplicationArea = All;
                Image = ShowList;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Show or hide inactive categories.';

                trigger OnAction()
                begin
                    if Rec.GetFilter(Active) = '' then begin
                        Rec.SetRange(Active, true);
                        CurrPage.Caption := 'TODO Categories (Active Only)';
                    end else begin
                        Rec.SetRange(Active);
                        CurrPage.Caption := 'TODO Categories';
                    end;

                    CurrPage.Update(false);
                end;
            }
        }

        area(navigation)
        {
            action(TasksUsingCategory)
            {
                Caption = 'Tasks Using This Category';
                ApplicationArea = All;
                Image = TaskList;
                ToolTip = 'View all tasks that use this category.';

                trigger OnAction()
                var
                    TODOTask: Record "TODO Task";
                    TODOTaskList: Page "TODO Task List";
                begin
                    TODOTask.SetRange("Category Code", Rec.Code);
                    TODOTaskList.SetTableView(TODOTask);
                    TODOTaskList.Run();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        // Show only active categories by default
        Rec.SetRange(Active, true);
    end;

    local procedure CreateDefaultCategoriesProcedure()
    var
        TODOCategory: Record "TODO Category";
        DefaultCategories: List of [Text];
        CategoryCode: Text;
        Counter: Integer;
    begin
        // Define default categories
        DefaultCategories.Add('BUSINESS|Business|Blue|10');
        DefaultCategories.Add('PERSONAL|Personal|Green|20');
        DefaultCategories.Add('URGENT|Urgent|Red|5');
        DefaultCategories.Add('PROJECT|Project|Yellow|30');
        DefaultCategories.Add('MEETING|Meeting|Orange|40');
        DefaultCategories.Add('FOLLOWUP|Follow-up|Purple|50');
        DefaultCategories.Add('ADMIN|Administration|Pink|60');

        foreach CategoryCode in DefaultCategories do
            if not TODOCategory.Get(SelectStr(1, CategoryCode)) then begin
                TODOCategory.Init();
                TODOCategory.Code := CopyStr(SelectStr(1, CategoryCode), 1, 20);
                TODOCategory.Description := CopyStr(SelectStr(2, CategoryCode), 1, 50);

                // Set color based on text
                case SelectStr(3, CategoryCode) of
                    'Blue':
                        TODOCategory.Color := TODOCategory.Color::Blue;
                    'Green':
                        TODOCategory.Color := TODOCategory.Color::Green;
                    'Red':
                        TODOCategory.Color := TODOCategory.Color::Red;
                    'Yellow':
                        TODOCategory.Color := TODOCategory.Color::Yellow;
                    'Orange':
                        TODOCategory.Color := TODOCategory.Color::Orange;
                    'Purple':
                        TODOCategory.Color := TODOCategory.Color::Purple;
                    'Pink':
                        TODOCategory.Color := TODOCategory.Color::Pink;
                end;

                TODOCategory.Active := true;
                Evaluate(TODOCategory."Sort Order", SelectStr(4, CategoryCode));
                TODOCategory.Insert(true);
                Counter += 1;
            end;

        Message(DefaultCategoriesCreatedMsg, Counter);
    end;

    var
        DefaultCategoriesCreatedMsg: Label '%1 default categories have been created.', Comment = '%1 = Number of categories';
}
