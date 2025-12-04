codeunit 50101 "Replenishment Manager"
{
    SingleInstance = true;

    procedure CheckAndCreateIfNeeded(ItemNo: Code[20])
    var
        ItemRec: Record Item;
        NeedQuantity: Decimal;
        CreatedPurchaseOrderNo: Code[20];
    begin
        if not ItemRec.Get(ItemNo) then
            exit;
        if ItemRec."Replenishment Minimum" <= 0 then
            exit;
        if ItemRec."Replenishment Quantity" <= 0 then
            exit;
        if ItemRec."Preferred Vendor No." = '' then
            exit;
        NeedQuantity := CalculateReplenishmentNeeded(ItemRec);

        if NeedQuantity > 0 then begin
            if CheckPurchaseOrderExists(ItemRec."No.", ItemRec."Preferred Vendor No.") then begin
                exit;
            end
            else begin
                CreatedPurchaseOrderNo := CreatePurchaseOrderForItem(ItemRec, NeedQuantity);
                SendEmailNotification(CreatedPurchaseOrderNo, ItemRec, NeedQuantity);
            end;
        end;
    end;

    procedure CalculateReplenishmentNeeded(var ItemRec: Record Item): Decimal
    var
        OnHand: Decimal;
        Needed: Decimal;
    begin
        OnHand := GetOnHandFromInventoryEntries(ItemRec."No.");

        if OnHand < ItemRec."Replenishment Minimum" then
            Needed := ItemRec."Replenishment Quantity"
        else
            Needed := 0;
        exit(Needed);
    end;

    procedure GetOnHandFromInventoryEntries(ItemNo: Code[20]): Decimal
    var
        ILE: Record "Item Ledger Entry";
        SumQty: Decimal;
    begin
        SumQty := 0;
        ILE.SetCurrentKey("Item No.");
        ILE.SetRange("Item No.", ItemNo);
        if ILE.FindSet() then begin
            repeat
                SumQty += ILE.Quantity;
            until ILE.Next() = 0;
        end;
        exit(SumQty);
    end;

    procedure CreatePurchaseOrderForItem(var ItemRec: Record Item; NeedQuantity: Decimal): Code[20]
    var
        PurchaseHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
        PurchaseHeaderInsert: Record "Purchase Header";
        Vendor: Record Vendor;
    begin
        if not Vendor.Get(ItemRec."Preferred Vendor No.") then
            Error('Vendor not found');
        PurchaseHeader.Init();
        PurchaseHeader."Document Type" := PurchaseHeader."Document Type"::Order;
        PurchaseHeader.Validate("Buy-from Vendor No.", Vendor."No.");
        PurchaseHeader.Validate("Buy-from Vendor Name", Vendor.Name);
        PurchaseHeader.Insert(true);

        PurchaseLine.Init();
        PurchaseLine."Document Type" := PurchaseHeader."Document Type";
        PurchaseLine."Document No." := PurchaseHeader."No.";
        PurchaseLine.Validate(Type, PurchaseLine.Type::Item);
        PurchaseLine.Validate("No.", ItemRec."No.");
        PurchaseLine.Validate(Quantity, NeedQuantity);
        // PurchaseLine.Validate("Direct Unit Cost", ItemRec."Standard Cost");
        PurchaseLine.Insert(true);

        Message('Auto Created Purchase Order %1 for Item %2 (Quantity: %3)', PurchaseHeader."No.", ItemRec."No.", NeedQuantity);
        exit(PurchaseHeader."No.");
    end;

    procedure CheckPurchaseOrderExists(ItemNo: Code[20]; VendorNo: Code[20]): Boolean
    var
        PurchaseHeader: Record "Purchase Header";
        PurchaseLine: Record "Purchase Line";
    begin
        PurchaseHeader.SetRange("Document Type", PurchaseHeader."Document Type"::Order);
        PurchaseHeader.SetRange("Buy-from Vendor No.", VendorNo);
        PurchaseHeader.SetRange(Status, PurchaseHeader.Status::Open);


        if PurchaseHeader.FindSet() then begin
            repeat
                PurchaseLine.Reset();
                PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::Order);
                PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
                PurchaseLine.SetRange(Type, PurchaseLine.Type::Item);
                PurchaseLine.SetRange("No.", ItemNo);

                if PurchaseLine.FindFirst() then
                    exit(true)
            until PurchaseHeader.Next() = 0;
        end;
        exit(false);
    end;

    procedure SendEmailNotification(PoNo: Code[20]; ItemRec: Record Item; NeedQuantity: Decimal)
    var
        Email: Codeunit Email;
        EmailMessage: Codeunit "Email Message";
        RecipientEmail: Text;
        Subject: Text[100];
        EmailContent: Text[200];
    begin
        RecipientEmail := 'nabilkhan9624@gmail.com';
        Subject := StrSubstNo('Auto-Created Purchase Order %1 for %2', PoNo, ItemRec."No.");
        EmailContent := StrSubstNo(
        'A new Purchase Order %1 has been automatically created for item %2 (%3) with quantity %4.',
        PoNo, ItemRec."No.", ItemRec.Description, NeedQuantity);
        EmailMessage.Create(RecipientEmail, Subject, EmailContent);
        Email.Send(EmailMessage, Enum::"Email Scenario"::Default);
    end;
}