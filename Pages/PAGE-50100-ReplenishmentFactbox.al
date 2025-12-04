page 50100 "Replenishment Factbox"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = Item;

    layout
    {
        area(Content)
        {
            group(Group)
            {
                field("Replenishment Minimum"; Rec."Replenishment Minimum")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Replenishment Quantity"; Rec."Replenishment Quantity")
                {
                    Editable = false;
                }
                field("Preferred Vendor No."; Rec."Preferred Vendor No.")
                {
                    Editable = false;
                }
                field("On Hand"; OnHand)
                {
                    Caption = 'On Hand';
                    Editable = false;
                }
                field("Replenishment Needed"; ReplenishmentNeeded)
                {
                    Caption = 'Replenishment Needed';
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActionName)
            {

                trigger OnAction()
                begin

                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        ReplenishmentManagerCU: Codeunit "Replenishment Manager";
        Needed: Decimal;
    begin
        OnHand := ReplenishmentManagerCU.GetOnHandFromInventoryEntries(Rec."No.");

        if OnHand < Rec."Replenishment Minimum" then begin
            Needed := Rec."Replenishment Quantity";
        end;
        if Needed > 0 then begin
            ReplenishmentNeeded := Format(Needed);
        end
        else begin
            ReplenishmentNeeded := Format('NO');
        end;

    end;

    var
        OnHand: Decimal;
        ReplenishmentNeeded: Text[30];
}