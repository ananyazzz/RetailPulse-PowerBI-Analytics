// 04_DimProduct.m
// Product Dimension with surrogate ProductKey (resolves 32 Product ID reuse collisions)
let
    Source = Staging_Superstore,
    SelectCols = Table.SelectColumns(Source, {"Product ID", "Product Name", "Category", "Sub-Category"}),
    DistinctProducts = Table.Distinct(SelectCols),
    SortedProducts = Table.Sort(DistinctProducts, {{"Category", Order.Ascending}, {"Sub-Category", Order.Ascending}, {"Product ID", Order.Ascending}, {"Product Name", Order.Ascending}}),
    AddedProductKey = Table.AddIndexColumn(SortedProducts, "ProductKey", 1, 1, Int64.Type),
    ReorderedCols = Table.ReorderColumns(AddedProductKey, {"ProductKey", "Product ID", "Product Name", "Category", "Sub-Category"})
in
    ReorderedCols
