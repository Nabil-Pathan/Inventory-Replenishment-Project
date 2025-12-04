codeunit 50103 "Replenishment Job Runner"
{
    trigger OnRun()
    begin
        RunReplenishmentCheck();
    end;

    procedure RunReplenishmentCheck()
    var
        Item: Record Item;
        Manager: Codeunit "Replenishment Manager";
    begin
        Item.SetFilter("Replenishment Minimum", '>0');
        Item.SetFilter("Replenishment Quantity", '>0');
        Item.SetFilter("Preferred Vendor No.", '<>''''');

        if Item.FindSet() then begin
            repeat
                Manager.CheckAndCreateIfNeeded(Item."No.");
            until Item.Next() = 0;
        end;
    end;
}