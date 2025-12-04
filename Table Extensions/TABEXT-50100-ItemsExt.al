tableextension 50100 ItemExt extends Item
{
    fields
    {
        field(50100; "Replenishment Minimum"; Decimal)
        {
            Caption = 'Replenishment Minimum';
            DecimalPlaces = 0 : 5;
        }
        field(50101; "Replenishment Quantity"; Decimal)
        {
            Caption = 'Replenishment Quantity';
            DecimalPlaces = 0 : 5;
        }
        field(50102; "Preferred Vendor No."; Code[20])
        {
            Caption = 'Preferred Vendor No.';
            TableRelation = Vendor;
        }
    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}