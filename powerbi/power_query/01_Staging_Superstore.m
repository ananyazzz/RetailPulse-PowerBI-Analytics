// 01_Staging_Superstore.m
// Power Query (M) staging query for Sample - Superstore.csv
// Replace FilePath parameter with your local CSV path or Power BI parameter pFilePath
let
    Source = Csv.Document(
        File.Contents("Sample - Superstore.csv"),
        [Delimiter = ",", Columns = 21, Encoding = 1252, QuoteStyle = QuoteStyle.Csv]
    ),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),
    ChangedTypes = Table.TransformColumnTypes(
        PromotedHeaders,
        {
            {"Row ID", Int64.Type},
            {"Order ID", type text},
            {"Order Date", type date},
            {"Ship Date", type date},
            {"Ship Mode", type text},
            {"Customer ID", type text},
            {"Customer Name", type text},
            {"Segment", type text},
            {"Country", type text},
            {"City", type text},
            {"State", type text},
            {"Postal Code", type text},
            {"Region", type text},
            {"Product ID", type text},
            {"Category", type text},
            {"Sub-Category", type text},
            {"Product Name", type text},
            {"Sales", Currency.Type},
            {"Quantity", Int64.Type},
            {"Discount", Percentage.Type},
            {"Profit", Currency.Type}
        },
        "en-US"
    ),
    // Trim whitespace across text fields and zero-pad Postal Code to 5 digits
    TrimmedText = Table.TransformColumns(
        ChangedTypes,
        {
            {"Order ID", Text.Trim, type text},
            {"Ship Mode", Text.Trim, type text},
            {"Customer ID", Text.Trim, type text},
            {"Customer Name", Text.Trim, type text},
            {"Segment", Text.Trim, type text},
            {"Country", Text.Trim, type text},
            {"City", Text.Trim, type text},
            {"State", Text.Trim, type text},
            {"Postal Code", each Text.PadStart(Text.Trim(_), 5, "0"), type text},
            {"Region", Text.Trim, type text},
            {"Product ID", Text.Trim, type text},
            {"Category", Text.Trim, type text},
            {"Sub-Category", Text.Trim, type text},
            {"Product Name", Text.Trim, type text}
        }
    ),
    // Remove exact duplicate line items (excl. Row ID; removes Row ID 3407 on US-2014-150119)
    SortedByRowId = Table.Sort(TrimmedText, {{"Row ID", Order.Ascending}}),
    DeduplicatedLines = Table.Distinct(
        SortedByRowId,
        {
            "Order ID", "Order Date", "Ship Date", "Ship Mode", "Customer ID",
            "Country", "City", "State", "Postal Code", "Region",
            "Product ID", "Product Name", "Sales", "Quantity", "Discount", "Profit"
        }
    ),
    AddedShipDays = Table.AddColumn(
        DeduplicatedLines,
        "Ship Days",
        each Duration.Days([Ship Date] - [Order Date]),
        Int64.Type
    ),
    AddedDiscountBand = Table.AddColumn(
        AddedShipDays,
        "Discount Band",
        each
            if [Discount] = 0 then "0% (No Discount)"
            else if [Discount] <= 0.10 then "1-10%"
            else if [Discount] <= 0.20 then "11-20%"
            else if [Discount] <= 0.30 then "21-30%"
            else if [Discount] <= 0.50 then "31-50%"
            else ">50%",
        type text
    ),
    AddedEstimatedCost = Table.AddColumn(
        AddedDiscountBand,
        "Estimated Cost",
        each [Sales] - [Profit],
        Currency.Type
    )
in
    AddedEstimatedCost
