page 50101 "Replenishment List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = Item;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.")
                {
                }
                field(Description; Rec.Description)
                {
                }
                field("Replenishment Minimum"; Rec."Replenishment Minimum")
                {
                }
                field("Replenishment Quantity"; Rec."Replenishment Quantity")
                {
                }
                field("Preferred Vendor No."; Rec."Preferred Vendor No.")
                {
                }
                field(OnHand; OnHand)
                {

                }
            }
        }
        area(Factboxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            action(CreatePOs)
            {
                Caption = 'Create POs for selection';
                ApplicationArea = All;
                trigger OnAction()
                var
                    SelectedItem: Record Item;
                    ReplenishmentManager: Codeunit "Replenishment Manager";
                begin
                    CurrPage.SetSelectionFilter(SelectedItem);

                    if SelectedItem.IsEmpty() then
                        Error('No rows selected');
                    if SelectedItem.FindSet() then
                        repeat
                            ReplenishmentManager.CheckAndCreateIfNeeded(SelectedItem."No.");
                        until SelectedItem.Next() = 0;
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        ReplenishmentManager: Codeunit "Replenishment Manager";
    begin
        OnHand := ReplenishmentManager.GetOnHandFromInventoryEntries(Rec."No.");
    end;

    var

        OnHand: Decimal;
}