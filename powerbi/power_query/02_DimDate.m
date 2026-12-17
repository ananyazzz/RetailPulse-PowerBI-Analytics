// 02_DimDate.m
// Contiguous Date Dimension covering Order Date & Ship Date (2014-01-01 to 2018-01-31)
let
    StartDate = #date(2014, 1, 1),
    EndDate = #date(2018, 1, 31),
    DayCount = Duration.Days(EndDate - StartDate) + 1,
    DateList = List.Dates(StartDate, DayCount, #duration(1, 0, 0, 0)),
    ToTable = Table.FromList(DateList, Splitter.SplitByNothing(), {"Date"}, null, ExtraValues.Error),
    TypedDate = Table.TransformColumnTypes(ToTable, {{"Date", type date}}),
    AddedDateKey = Table.AddColumn(TypedDate, "DateKey", each Date.Year([Date]) * 10000 + Date.Month([Date]) * 100 + Date.Day([Date]), Int64.Type),
    AddedYear = Table.AddColumn(AddedDateKey, "Year", each Date.Year([Date]), Int64.Type),
    AddedQuarter = Table.AddColumn(AddedYear, "Quarter", each Date.QuarterOfYear([Date]), Int64.Type),
    AddedQuarterLabel = Table.AddColumn(AddedQuarter, "Quarter Label", each "Q" & Text.From([Quarter]) & " " & Text.From([Year]), type text),
    AddedMonthNum = Table.AddColumn(AddedQuarterLabel, "Month Number", each Date.Month([Date]), Int64.Type),
    AddedMonthName = Table.AddColumn(AddedMonthNum, "Month Name", each Date.MonthName([Date], "en-US"), type text),
    AddedMonthShort = Table.AddColumn(AddedMonthName, "Month Short", each Text.Start([Month Name], 3), type text),
    AddedYearMonth = Table.AddColumn(AddedMonthShort, "Year-Month", each Text.From([Year]) & "-" & Text.PadStart(Text.From([Month Number]), 2, "0"), type text),
    AddedYearMonthSort = Table.AddColumn(AddedYearMonth, "YearMonthSort", each [Year] * 100 + [Month Number], Int64.Type),
    AddedDayOfWeek = Table.AddColumn(AddedYearMonthSort, "Day of Week", each Date.DayOfWeek([Date], Day.Monday) + 1, Int64.Type),
    AddedDayName = Table.AddColumn(AddedDayOfWeek, "Day Name", each Date.DayOfWeekName([Date], "en-US"), type text),
    AddedIsWeekend = Table.AddColumn(AddedDayName, "Is Weekend", each if [Day of Week] >= 6 then 1 else 0, Int64.Type)
in
    AddedIsWeekend
