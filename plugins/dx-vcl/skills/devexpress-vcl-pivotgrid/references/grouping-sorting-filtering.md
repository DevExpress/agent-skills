# Grouping, Sorting & Filtering — DevExpress ExpressPivotGrid (VCL)

None of the features below except plain `SortOrder` and field filters work in OLAP mode — see [olap-mode.md](olap-mode.md#olap-mode-limitations).

## When You Need This

- Group intervals, sorting, sort by summary and Top N, field filters, prefilter in code

## Key Members (all `cxCustomPivotGrid`)

| Member | Purpose |
|---|---|
| `TcxPivotGridField.GroupInterval` | `giDefault`, `giDate`, `giDateDay`, `giDateDayOfWeek`, `giDateDayOfYear`, `giDateWeekOfMonth`, `giDateWeekOfYear`, `giDateMonth`, `giDateQuarter`, `giDateYear`, `giYearAge`, `giMonthAge`, `giWeekAge`, `giDayAge`, `giAlphabetical`, `giNumeric`, `giCustom` |
| `TcxPivotGridField.GroupIntervalRange` | Interval length for `giNumeric` (10 → 0-9, 10-19, ...) and the `gi*Age` modes |
| `OnGetGroupValue` / `OnGetGroupValueDisplayText` | Custom grouping value / its text (with `giCustom`) |
| `TcxPivotGridField.SortOrder` | `TcxDataSortOrder`: `soNone` (default), `soAscending`, `soDescending` (declared in unit `dxCore` — add it to `uses` if the compiler cannot resolve them); end-users click the header |
| `TcxCustomPivotGrid.OnCompare` | `procedure(Sender: TcxCustomPivotGrid; AField: TcxPivotGridField; const AValue1, AValue2: Variant; var Compare: Integer)` — return 1/0/-1 for ascending order; needed when display text from `OnGetGroupValueDisplayText` should drive order. `Compare` arrives holding the default result, and the handler runs for every row/column field: change it only for the fields you sort (`if AField = pgfCategory then …`). The grid checks whether `OnCompare` is assigned when it recalculates — after assigning it at run time call `FullRefresh` |
| `SortBySummaryInfo.Field` / `.SummaryType` | Sort a column/row field by another data field's grand totals (`SummaryType` default `stSum`) |
| `TopValueCount` / `TopValueShowOthers` | Show only the first N values in the current sort order / roll the rest into "Others" |
| `TcxPivotGridField.Filter` | `Values` (list), `FilterType` (`ftIncluded` \| `ftExcluded`), `Clear`, `HasFilter`, `OnChange` |
| `OptionsPrefilter` | `Visible` (`pfvNever` \| `pfvNonEmpty` default \| `pfvAlways`), `Position` (`pfpTop` \| `pfpBottom`), `CustomizeButton`, `MRUItemsList` |
| `ShowPrefilterDialog` | Opens the filter builder dialog (prefilter criteria) |
| `OptionsData.SummaryNullIgnore` | Default `False`; controls processing of records with NULL values |

## Group date values

```delphi
PivotGridPurchaseDate.GroupInterval := giDateMonth; // C++: PivotGridPurchaseDate->GroupInterval = giDateMonth;
```

## Custom grouping: month + year

`giDateMonth` groups by month across years (all Januaries together). To group by month within each year
("Jan 2025", "Feb 2025", …), set `GroupInterval := giCustom` and handle the two events below.

**Both handlers also receive `Null`** (verified: an unbound grid calls `OnGetGroupValue` for records whose value is
not set yet, for example after `DataController.RecordCount` is set and before `Values` are filled). Without the
`VarIsNull` guard, `VarToDateTime` raises "Could not convert variant of type (Null) into type (Date)" at startup.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.DateUtils, System.Variants;

procedure TMyForm.pgfPurchaseDateGetGroupValue(
  Sender: TcxPivotGridField; ARecordIndex: Integer; var AValue: Variant);
var
  ADateTime: TDateTime;
begin
  if VarIsNull(AValue) or VarIsEmpty(AValue) then Exit; // keep Null: an empty group
  ADateTime := VarToDateTime(AValue);
  AValue := EncodeDate(YearOf(ADateTime), MonthOf(ADateTime), 1);
end;

procedure TMyForm.pgfPurchaseDateGetGroupValueDisplayText(
  Sender: TcxPivotGridField; const AGroupValue: Variant; var AText: string);
begin
  if VarIsNull(AGroupValue) or VarIsEmpty(AGroupValue) then Exit;
  AText := FormatSettings.LongMonthNames[MonthOf(AGroupValue)] + ' ' + IntToStr(YearOf(AGroupValue));
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include <System.DateUtils.hpp>

void __fastcall TMyForm::pgfPurchaseDateGetGroupValue(
  TcxPivotGridField *Sender, int ARecordIndex, Variant &AValue)
{
  if (VarIsNull(AValue) || VarIsEmpty(AValue)) return; // keep Null: an empty group
  TDateTime ADateTime = VarToDateTime(AValue);
  AValue = EncodeDate(YearOf(ADateTime), MonthOf(ADateTime), 1);
}

void __fastcall TMyForm::pgfPurchaseDateGetGroupValueDisplayText(
  TcxPivotGridField *Sender, const Variant &AGroupValue, String &AText)
{
  if (VarIsNull(AGroupValue) || VarIsEmpty(AGroupValue)) return;
  // C++ static arrays are 0-based
  AText = FormatSettings.LongMonthNames[MonthOf(AGroupValue) - 1] + " " + IntToStr(YearOf(AGroupValue));
}
```

***

The group values are the first day of each month, so the default value sort keeps the columns in date order.
When the handlers are assigned in the `.dfm` (`OnGetGroupValue = pgfPurchaseDateGetGroupValue` in the field
block), declare them in the form's published section (Delphi: the unnamed section before `private`; C++:
`__published:`). A handler declared under `private` or `public` stops the form from loading with
"Error reading pgfPurchaseDate.OnGetGroupValue: Invalid property value".

## Sort by summary and Top N

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxCore; // soDescending
// ...
PivotGridCarName.SortBySummaryInfo.Field := PivotGridPaymentAmount; // by Payment Amount grand totals
PivotGridCarName.SortOrder := soDescending;
PivotGridCarName.TopValueCount := 5;          // Top 5 car names
PivotGridCarName.TopValueShowOthers := True;  // remaining values -> "Others"
```

# [C++](#tab/tabid-cpp)
```cpp
PivotGridCarName->SortBySummaryInfo->Field = PivotGridPaymentAmount;
PivotGridCarName->SortOrder = soDescending;
PivotGridCarName->TopValueCount = 5;
PivotGridCarName->TopValueShowOthers = true;
```

***

`.dfm` equivalent (field block): `SortBySummaryInfo.Field = PivotGridPaymentAmount`, `SortOrder = soDescending`,
`TopValueCount = 5`, `TopValueShowOthers = True`. More sort-by-summary members:

| Member | Description |
|---|---|
| `SortBySummaryInfo.SummaryType` | Which summary of the data field to sort by (default `stSum`; set it to the data field's `SummaryType` when that is not `stSum`) |
| `SortBySummaryInfo.Field := nil` | Back to sorting by value |
| `SortBySummaryInfo.Conditions.Add(AField, AValue)` | Sort by the summaries in one column/row instead of the grand total: `pgfMonth.SortBySummaryInfo.Conditions.Add(pgfYear, 2016)` sorts months by the 2016 column (`AValue` = that field's group value) |
| `OptionsBehavior.SortBySummaryDefaultOrder` | `TcxDataSortOrder`; order applied when sort-by-summary is turned on (`soNone` default keeps the field's `SortOrder`) |
| `Field.SortedBySummary` (read-only) | `True` while the field is sorted by a summary |

The "Others" row/column of `TopValueShowOthers` can be styled: [appearance-and-editors.md](appearance-and-editors.md#style-events-all-styles-return-a-tcxstyle-from-a-repository).

## Filter a field in code

# [Delphi](#tab/tabid-delphi)
```delphi
PivotGrid.BeginUpdate;
try
  with PivotGridPurchaseDate.Filter do
  begin
    Values.Clear;
    Values.Add(EncodeDate(2002, 2, 1));
    Values.Add(EncodeDate(2002, 2, 2));
    FilterType := ftIncluded; // ftExcluded hides the listed values instead
  end;
finally
  PivotGrid.EndUpdate;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
PivotGrid->BeginUpdate();
try {
  TcxPivotGridFieldFilter *AFilter = PivotGridPurchaseDate->Filter;
  AFilter->Values->Clear();
  AFilter->Values->Add(EncodeDate(2002, 2, 1));
  AFilter->Values->Add(EncodeDate(2002, 2, 2));
  AFilter->FilterType = ftIncluded;
}
__finally {
  PivotGrid->EndUpdate();
}
```

***

Filtered-out records are excluded from all summaries. Any field (row, column, data, filter) can be filtered.
`FilterType` defaults to `ftExcluded`; `ftExcluded` with an empty `Values` list shows all values (resets the
filter); `Filter.Clear` does the same. Field filters are not written as text in the `.dfm` — set them in code.

**Hide NULL values** (the empty row/column header): `Null` is a valid filter value (verified — the NULL group and
its records disappear from all summaries and grand totals; `ftIncluded` with only `Null` shows just that group):

```delphi
pgfRegion.Filter.Values.Add(Null);          // unit System.Variants; FilterType stays ftExcluded
pgfRegion.Filter.FilterType := ftExcluded;  // explicit, in case it was changed
// C++: pgfRegion->Filter->Values->Add(Null()); pgfRegion->Filter->FilterType = ftExcluded;
```

### Drive a field filter from your own combo box

`Field.GroupValueList` (`TcxPivotGridVariantList`: `Count`, default `Values[I]` = group value, `IndexOf`) holds the field's
distinct group values (after grouping — years for a `giDateYear` field); `Field.GetGroupValueDisplayText(AValue)`
returns the text shown for one. Both are filled once data is loaded.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.FillYearCombo;
var
  I: Integer;
begin
  cbYear.Properties.Items.Clear;
  cbYear.Properties.Items.Add('(All)');
  for I := 0 to pgfOrderYear.GroupValueList.Count - 1 do
    cbYear.Properties.Items.Add(pgfOrderYear.GetGroupValueDisplayText(pgfOrderYear.GroupValueList[I]));
  pgfOrderYear.Options.Filtering := False; // the combo replaces the header filter button
end;

procedure TMyForm.cbYearPropertiesChange(Sender: TObject);
begin
  pgfOrderYear.Filter.Values.Clear;
  if cbYear.ItemIndex <= 0 then
    pgfOrderYear.Filter.FilterType := ftExcluded // nothing excluded = all
  else
  begin
    pgfOrderYear.Filter.FilterType := ftIncluded;
    pgfOrderYear.Filter.Values.Add(pgfOrderYear.GroupValueList[cbYear.ItemIndex - 1]);
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::FillYearCombo()
{
  cbYear->Properties->Items->Clear();
  cbYear->Properties->Items->Add("(All)");
  for (int I = 0; I < pgfOrderYear->GroupValueList->Count; I++)
    cbYear->Properties->Items->Add(pgfOrderYear->GetGroupValueDisplayText(pgfOrderYear->GroupValueList->Values[I]));
  pgfOrderYear->Options->Filtering = false;
}

void __fastcall TMyForm::cbYearPropertiesChange(TObject *Sender)
{
  pgfOrderYear->Filter->Values->Clear();
  if (cbYear->ItemIndex <= 0)
    pgfOrderYear->Filter->FilterType = ftExcluded;
  else {
    pgfOrderYear->Filter->FilterType = ftIncluded;
    pgfOrderYear->Filter->Values->Add(pgfOrderYear->GroupValueList->Values[cbYear->ItemIndex - 1]);
  }
}
```

***

## Prefilter in code

The prefilter is the data controller's filter criteria: `PivotGrid.DataController.Filter`
(`TcxDataFilterCriteria`, unit `cxCustomData`; `TcxDBDataFilterCriteria` in a `TcxDBPivotGrid`). Add
conditions to `Root` with a **pivot field** as the item link; operators and `fbo*` are in unit `cxFilter`.
The grid's `OnFilterChanged` (`TNotifyEvent`) fires on every prefilter change (code, the `ShowPrefilterDialog`
dialog, the prefilter panel) and on field filter changes (verified).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxFilter;
// ...
with PivotGrid.DataController.Filter do
begin
  BeginUpdate;
  try
    Root.Clear;
    Root.BoolOperatorKind := fboOr; // default fboAnd
    Root.AddItem(pgfCategoryName, foEqual, 'Seafood', 'Seafood');
    Root.AddItem(pgfCategoryName, foLike, '%/%', '"/"');      // ADisplayValue = text in the panel
    // nested group: Root.AddItemList(fboAnd).AddItem(pgfOrderDate, foGreaterEqual, ADate, DateToStr(ADate));
    Active := True;
  finally
    EndUpdate;
  end;
end;
// Clear: PivotGrid.DataController.Filter.Clear;  Test: Filter.IsEmpty, Filter.Active
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxFilter.hpp"
// ...
TcxDataFilterCriteria *AFilter = PivotGrid->DataController->Filter;
AFilter->BeginUpdate();
try {
  AFilter->Root->Clear();
  AFilter->Root->BoolOperatorKind = fboOr;
  AFilter->Root->AddItem(pgfCategoryName, foEqual, "Seafood", "Seafood");
  AFilter->Root->AddItem(pgfCategoryName, foLike, "%/%", "\"/\"");
  AFilter->Active = true;
}
__finally {
  AFilter->EndUpdate();
}
```

***

Operators (`TcxFilterOperatorKind`): `foEqual`, `foNotEqual`, `foLess`, `foLessEqual`, `foGreater`,
`foGreaterEqual`, `foLike`, `foNotLike`, `foBetween`, `foNotBetween`, `foInList`, `foNotInList`, `foContains`,
`foBeginsWith`, `foEndsWith`, date operators `foToday`, `foThisYear`, `foLastMonth`, …. Prefilter is not available in OLAP mode.

## End-user filtering/sorting rights

| Property | Default | Effect |
|---|---|---|
| `OptionsCustomize.Filtering` / `Sorting` | `True` | Grid-wide; `False` hides filter buttons / disables header-click sorting (code still works) |
| `Field.Options.Filtering` / `Sorting` | `True` | Per field (when the grid-wide option is `True`) |
| `Field.Options.FilteringPopupIncrementalFiltering` | `False` | Search box in the filter dropdown |
| `OptionsView.HeaderFilterButtonShowMode` (`TcxPivotGridFilterButtonShowMode`) | `pgfbmButton` | `pgfbmSmartTag` = a small smart-tag glyph instead of the drop-down button (highlighted while the field is filtered; not with `NativeStyle`). Pivot-specific enum: the grid's `fbm*` values do not compile here (`E2010`) |
| `OptionsView.ShowHeaderFilterButtons` (`TcxPivotGridShowHeaderFilterButtons`) | `pgsfbAlways` | `pgsfbWhenSelected` = only the hot-tracked header shows its button |
| `OptionsView.FilterDropDownMaxItemCount` / `FilterDropDownWidth` | — | Size of the filter drop-down list |
| `OptionsCustomize.QuickPrefiltering` | `True` | "Show Prefilter Dialog" item in the header area menu |
