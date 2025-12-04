pageextension 50101 MyExtension extends "Item Card"
{
    layout
    {
        addlast(Item)
        {
            group("Replenishment Setup")
            {
                Caption = 'Replenishment Setup';
                field("Replenishment Minimum"; Rec."Replenishment Minimum")
                {
                    ApplicationArea = All;
                }
                field("Replenishment Quantity"; Rec."Replenishment Quantity")
                {
                    ApplicationArea = All;
                }
                field("Preferred Vendor No."; Rec."Preferred Vendor No.")
                {
                    ApplicationArea = All;
                }
            }
        }

        addlast(factboxes)
        {
            part(ReplenishmentFactBox; "Replenishment Factbox")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}