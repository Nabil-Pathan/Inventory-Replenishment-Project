// codeunit 50102 ItemLedgerSubscribers
// {
//     [EventSubscriber(ObjectType::Table, Database::"Item Ledger Entry", 'OnAfterInsertEvent', '', true, true)]
//     local procedure ILEOnAfterInsert(var Rec: Record "Item Ledger Entry")
//     var
//         ReplenishmentManager: Codeunit "Replenishment Manager";
//     begin
//         ReplenishmentManager.CheckAndCreateIfNeeded(Rec."Item No.");
//     end;

//     [EventSubscriber(ObjectType::Table, Database::"Item Ledger Entry", 'OnAfterModifyEvent', '', true, true)]
//     local procedure ILEOnAfterModify(var Rec: Record "Item Ledger Entry"; var xRec: Record "Item Ledger Entry")
//     var
//         ReplenishmentManager: Codeunit "Replenishment Manager";
//     begin
//         ReplenishmentManager.CheckAndCreateIfNeeded(Rec."Item No.");
//     end;
// }

