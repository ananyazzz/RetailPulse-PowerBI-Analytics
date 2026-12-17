// 03_DimCustomer.m
// Customer Dimension with pre-computed RFM & Loyalty Tier attributes
let
    Source = Staging_Superstore,
    MaxOrderDate = List.Max(Source[Order Date]),
    GroupedCustomers = Table.Group(
        Source,
        {"Customer ID"},
        {
            {"Customer Name", each List.Max([Customer Name]), type text},
            {"Segment", each List.Max([Segment]), type text},
            {"First Order Date", each List.Min([Order Date]), type date},
            {"Last Order Date", each List.Max([Order Date]), type date},
            {"Total Orders", each List.Count(List.Distinct([Order ID])), Int64.Type},
            {"Lifetime Sales", each List.Sum([Sales]), Currency.Type},
            {"Lifetime Profit", each List.Sum([Profit]), Currency.Type},
            {"Avg Discount", each List.Average([Discount]), Percentage.Type}
        }
    ),
    AddedRecencyDays = Table.AddColumn(
        GroupedCustomers,
        "Recency Days",
        each Duration.Days(MaxOrderDate - [Last Order Date]),
        Int64.Type
    ),
    AddedCustomerTier = Table.AddColumn(
        AddedRecencyDays,
        "Customer Tier",
        each
            if [Lifetime Profit] < 0 then "At-Risk / Unprofitable"
            else if [Lifetime Sales] >= 5000 and [Total Orders] >= 6 then "VIP Champion"
            else if [Total Orders] >= 5 then "Loyal Repeat"
            else if [Total Orders] >= 2 then "Standard Repeat"
            else "One-Time Buyer",
        type text
    )
in
    AddedCustomerTier
