// 05_DimGeography.m
// Geography Dimension with surrogate GeoKey (resolves Postal Code 92024 multi-city collision)
let
    Source = Staging_Superstore,
    SelectCols = Table.SelectColumns(Source, {"Country", "Region", "State", "City", "Postal Code"}),
    DistinctGeo = Table.Distinct(SelectCols),
    SortedGeo = Table.Sort(DistinctGeo, {{"Region", Order.Ascending}, {"State", Order.Ascending}, {"City", Order.Ascending}, {"Postal Code", Order.Ascending}}),
    AddedGeoKey = Table.AddIndexColumn(SortedGeo, "GeoKey", 1, 1, Int64.Type),
    ReorderedCols = Table.ReorderColumns(AddedGeoKey, {"GeoKey", "Country", "Region", "State", "City", "Postal Code"})
in
    ReorderedCols
