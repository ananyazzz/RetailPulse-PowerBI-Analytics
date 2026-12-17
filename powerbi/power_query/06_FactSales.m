// 06_FactSales.m
// Star Schema Fact Table joined to surrogate ProductKey and GeoKey
let
    Source = Staging_Superstore,
    JoinedProduct = Table.NestedJoin(
        Source,
        {"Product ID", "Product Name", "Category", "Sub-Category"},
        DimProduct,
        {"Product ID", "Product Name", "Category", "Sub-Category"},
        "DimProd",
        JoinKind.LeftOuter
    ),
    ExpandedProduct = Table.ExpandTableColumn(JoinedProduct, "DimProd", {"ProductKey"}, {"ProductKey"}),
    JoinedGeo = Table.NestedJoin(
        ExpandedProduct,
        {"Country", "Region", "State", "City", "Postal Code"},
        DimGeography,
        {"Country", "Region", "State", "City", "Postal Code"},
        "DimGeo",
        JoinKind.LeftOuter
    ),
    ExpandedGeo = Table.ExpandTableColumn(JoinedGeo, "DimGeo", {"GeoKey"}, {"GeoKey"}),
    AddedOrderDateKey = Table.AddColumn(ExpandedGeo, "OrderDateKey", each Date.Year([Order Date]) * 10000 + Date.Month([Order Date]) * 100 + Date.Day([Order Date]), Int64.Type),
    AddedShipDateKey = Table.AddColumn(AddedOrderDateKey, "ShipDateKey", each Date.Year([Ship Date]) * 10000 + Date.Month([Ship Date]) * 100 + Date.Day([Ship Date]), Int64.Type),
    SelectedFactCols = Table.SelectColumns(
        AddedShipDateKey,
        {
            "Row ID", "Order ID", "OrderDateKey", "ShipDateKey", "Customer ID",
            "ProductKey", "GeoKey", "Ship Mode", "Ship Days",
            "Sales", "Quantity", "Discount", "Discount Band", "Profit", "Estimated Cost"
        }
    ),
    RenamedCols = Table.RenameColumns(SelectedFactCols, {{"Row ID", "SalesLineID"}})
in
    RenamedCols
