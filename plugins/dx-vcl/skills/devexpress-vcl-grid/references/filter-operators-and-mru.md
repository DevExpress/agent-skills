# Date Operators, Value Lists, Expressions, MRU — DevExpress ExpressQuantumGrid (VCL)

Value-less date operators, value-list and expression filters, and the MRU filter list. Applying a filter in code is in [filtering.md](filtering.md).

## When You Need This

- Filter by relative dates (today, last week, this month)
- Filter by a list of values or by an expression
- Configure the most-recently-used filter list

## Date Operators, Value Lists, Expressions, MRU (verified)

`TcxFilterOperatorKind` also has value-less date operators (pass `Null` and `''`): `foYesterday`, `foToday`,
`foTomorrow`, `foLast7Days`, `foLastWeek`, `foLast14Days`, `foLastTwoWeeks`, `foLast30Days`, `foLastMonth`,
`foLastYear`, `foInPast`, `foThisWeek`, `foThisMonth`, `foThisYear`, `foNext7Days` … `foNextYear`, `foInFuture`;
plus `foNotBetween`, `foNotInList`, `foNotContains`, `foBeginsWith`, `foEndsWith`.
`Filter.AddItem(AParent, item, operator, value, displayText)` is the filter-level overload (`nil` parent = root).
`foInList`/`foBetween` take a list Variant built with `VarListArrayCreate`/`VarListArrayAddValue` (unit `cxVariants`).
`AddExpressionItem` compares a column with an expression (`[Caption]` references, as in calculated columns):

# [Delphi](#tab/tabid-delphi)
```delphi
// uses cxFilter, cxVariants;
var
  AList: TcxFilterCriteriaItemList;
  AValues: Variant;
  AMRUFilter: TcxDataFilterCriteria;
begin
  with tvOrders.DataController.Filter do
  begin
    BeginUpdate;
    try
      Root.Clear;
      AddItem(nil, tvOrdersAmount, foGreaterEqual, 200, '200');      // nil = Root
      AList := Root.AddItemList(fboOr);
      AddItem(AList, tvOrdersDate, foThisYear, Null, '');             // date operators: no value
      AddItem(AList, tvOrdersDate, foInPast, Null, '');
      AValues := VarListArrayCreate('USA');
      VarListArrayAddValue(AValues, 'France');
      Root.AddItem(tvOrdersCountry, foInList, AValues, 'USA;France');
      Root.AddExpressionItem(tvOrdersSalesPrice, foLessEqual, '[List Price] * 95%', '[List Price] * 95%');
      Active := True;
    finally
      EndUpdate;
    end;
  end;
  // Pre-fill the filter MRU list (shown in the Filter Panel / column dropdowns)
  AMRUFilter := tvOrders.DataController.CreateFilter;
  try
    AMRUFilter.AddItem(nil, tvOrdersAmount, foGreater, 300, '300');
    tvOrders.Filtering.AddFilterToMRUItems(AMRUFilter);
  finally
    AMRUFilter.Free;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// #include "cxFilter.hpp", "cxVariants.hpp" (+ #pragma link)
TcxDataFilterCriteria *AFilter = tvOrders->DataController->Filter;
AFilter->BeginUpdate();
try {
  AFilter->Root->Clear();
  AFilter->AddItem(NULL, tvOrdersAmount, foGreaterEqual, 200, "200");
  TcxFilterCriteriaItemList *AList = AFilter->Root->AddItemList(fboOr);
  AFilter->AddItem(AList, tvOrdersDate, foThisYear, Null(), "");
  AFilter->AddItem(AList, tvOrdersDate, foInPast, Null(), "");
  Variant AValues = VarListArrayCreate("USA");
  VarListArrayAddValue(AValues, "France");
  AFilter->Root->AddItem(tvOrdersCountry, foInList, AValues, "USA;France");
  AFilter->Root->AddExpressionItem(tvOrdersSalesPrice, foLessEqual, "[List Price] * 95%", "[List Price] * 95%");
  AFilter->Active = true;
}
__finally { AFilter->EndUpdate(); }
TcxDataFilterCriteria *AMRUFilter = tvOrders->DataController->CreateFilter();
try {
  AMRUFilter->AddItem(NULL, tvOrdersAmount, foGreater, 300, "300");
  tvOrders->Filtering->AddFilterToMRUItems(AMRUFilter);
}
__finally { delete AMRUFilter; }
```

***

`Filtering.ExpressionEditing := True` lets users type expressions in the Filter Builder; `Filtering.MRUItemsList`
/ `ColumnMRUItemsList` show the MRU lists; `Filtering.Position` = `fpTop`/`fpBottom` (default) places the Filter
Panel. **Filter Row value in code** (applies like a user entry, using the column's `Options.FilterRowOperator`):
`tvOrders.ViewData.FilterRow.Values[tvOrdersCountry.Index] := 'UK'` (C++:
`tvOrders->ViewData->FilterRow->Values[tvOrdersCountry->Index] = "UK"`). A display text that matches the
column editor: `tvOrdersPrice.Properties.GetDisplayText(AValue)`.

**Date handling** (View `DateTimeHandling`, unit `dxDateRanges` for the enum): `Grouping` = `dtgDefault`/
`dtgByDateAndTime`/`dtgRelativeToToday` (Today/Yesterday/Last Week… group rows)/`dtgByHour`/`dtgByDate`/
`dtgByMonth`/`dtgByYear` (per column: `Column.DateTimeGrouping`); `IgnoreTimeForFiltering := True` filters dates
by day; `Filters` picks the date items of the filter drop-down: a set of `dtfRelativeDays`, `dtfRelativeDayPeriods`,
`dtfRelativeWeeks`, `dtfRelativeMonths`, `dtfRelativeYears`, `dtfPastFuture`, `dtfMonths`, `dtfYears`. In the `.dfm`:
`DateTimeHandling.Grouping = dtgRelativeToToday`, `DateTimeHandling.Filters = [dtfRelativeDays, dtfRelativeDayPeriods,
dtfMonths]` (View), `DateTimeGrouping = dtgByMonth` (column). Drop single special items (for example, future periods) in
the column's `OnGetFilterValues`: loop `AValueList` backwards and `AValueList.Delete(I)` entries with
`AValueList[I].Kind = fviSpecial` whose `Value` (an integer, `VarType = varByte`) equals `Integer(foTomorrow)`,
`Integer(foNext7Days)`, `Integer(foNextWeek)`, …, `Integer(foInFuture)` (unit `cxFilter`).
