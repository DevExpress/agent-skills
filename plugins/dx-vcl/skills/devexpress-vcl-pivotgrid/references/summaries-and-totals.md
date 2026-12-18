# Summaries & Totals — DevExpress ExpressPivotGrid (VCL)

A data cell shows a summary of a data field over the records that share the cell's column and row
field values. Totals (subtotals) summarize outer grouping values; grand totals summarize everything shown.

## When You Need This

- `SummaryType`, custom summaries, totals and grand totals, `SummaryVariation`

## Key Classes and Units (all `cxCustomPivotGrid`)

| Member | Purpose |
|---|---|
| `TcxPivotGridField.SummaryType` | `stSum` (default), `stCount`, `stMin`, `stMax`, `stAverage`, `stStdDev`, `stStdDevP`, `stVariance`, `stVarianceP`, `stCountDistinct`, `stCustom` |
| `TcxPivotGridField.OnCalculateCustomSummary` | `procedure(Sender: TcxPivotGridField; ASummary: TcxPivotGridCrossCellSummary)` — fires per cell when `SummaryType = stCustom` |
| `TcxPivotGridCrossCellSummary` | `Records` (record indexes), `GetValue(ARecordIndex)`, `Custom` (write result), built-in results `Count`, `Sum`, `Min`, `Max`, `Average`, `StdDev`, `StdDevP`, `Variance`, `VarianceP`, `DistinctCount` |
| `TcxPivotGridField.SummaryVariation` | `svNone` (default), `svAbsolute`, `svPercent` (vs. previous column), `svPercentOfColumn`, `svPercentOfRow` |
| `TcxPivotGridField.TotalsVisibility` / `CustomTotals` | `tvAutomatic` (default) \| `tvCustom` \| `tvNone`; `CustomTotals.Add(ASummaryType)` returns a `TcxPivotGridCustomTotal` (`SummaryType`, `DisplayFormat`) |

Summary type limits: string fields support only Count, Count Distinct, Min, Max; other non-numeric
fields only Count and Count Distinct — other functions leave cells blank.

## Custom summary

Set `SummaryType := stCustom` (and `DisplayFormat := '0.00%'` here). Percentage of orders over $50,000:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.pgfPaymentAmountCalculateCustomSummary(
  Sender: TcxPivotGridField; ASummary: TcxPivotGridCrossCellSummary);
var
  I: Integer;
  APaymentAmount, AOrderCount: Variant;
begin
  AOrderCount := 0;
  with ASummary do
  begin
    for I := 0 to Records.Count - 1 do
    begin
      APaymentAmount := GetValue(Records[I]);
      if APaymentAmount > 50000 then
        Inc(AOrderCount);
    end;
    if Count > 0 then
      Custom := AOrderCount / Count * 100;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::pgfPaymentAmountCalculateCustomSummary(
  TcxPivotGridField *Sender, TcxPivotGridCrossCellSummary *ASummary)
{
  Variant AOrderCount = 0;
  Variant APaymentAmount = 0;
  for (int I = 0; I < ASummary->Records->Count; I++) {
    APaymentAmount = ASummary->GetValue(ASummary->Records->Items[I]);
    if (APaymentAmount > 50000)
      AOrderCount = AOrderCount + 1;
  }
  if (ASummary->Count > 0)
    ASummary->Custom = AOrderCount / ASummary->Count * 100;
}
```

***

Built-in results are precalculated, e.g. `ASummary.Custom := ASummary.Sum / ASummary.Count;`.
They are `Variant`s: Null for an empty cross cell. Read results in code via `ViewData` — [getting-started.md](getting-started.md#read-computed-values-any-cell-headers-grand-totals).

## Totals

- **Automatic totals** use each data field's `SummaryType`; shown only for grouping values that have nested values (never for the innermost row/column field). With several data fields: one column total per data field and one row total — set `OptionsDataField.Area := dfaRow` to reverse.
- **Custom totals** replace automatic totals for one column/row field and can show several functions:

# [Delphi](#tab/tabid-delphi)
```delphi
PivotGridPaymentType.TotalsVisibility := tvCustom;
PivotGridPaymentType.CustomTotals.Add(stAverage);
PivotGridPaymentType.CustomTotals.Add(stMax).DisplayFormat := '$,0.00';
```

# [C++](#tab/tabid-cpp)
```cpp
PivotGridPaymentType->TotalsVisibility = tvCustom;
PivotGridPaymentType->CustomTotals->Add(stAverage);
PivotGridPaymentType->CustomTotals->Add(stMax)->DisplayFormat = "$,0.00";
```

***

In the `.dfm`, `CustomTotals` is a collection on the row/column field block; an `item` without `SummaryType`
is `stSum` (verified):

```dfm
    object pgfCategoryName: TcxDBPivotGridField
      Area = faRow
      AreaIndex = 0
      CustomTotals = <
        item
          SummaryType = stAverage
        end
        item
        end
        item
          SummaryType = stMax
          DisplayFormat = '$,0'
        end>
      DataBinding.FieldName = 'CategoryName'
      TotalsVisibility = tvCustom
      Visible = True
    end
```

Custom totals work in OLAP mode too (call `CustomTotals.Add` after `RetrieveFields`).

## Totals & grand totals options (`OptionsView`)

| Property | Default | Description |
|---|---|---|
| `ColumnTotals` / `RowTotals` | `True` | Show subtotals |
| `ColumnGrandTotals` / `RowGrandTotals` | `True` | Show the right-hand Grand Total column(s) (one per data field) / the bottom Grand Total row |
| `TotalsForSingleValues` | `False` | Show a subtotal when a value has only one nested value |
| `GrandTotalsForSingleValues` | `False` | Show grand totals when the outer field has only one value |
| `ColumnTotalsLocation` | `ctlFar` | `ctlFar` \| `ctlNear` |
| `RowTotalsLocation` | `rtlFar` | `rtlFar` \| `rtlNear` \| `rtlTree` |
| `TotalsLocation` | — | `tlFar` \| `tlNear` \| `tlCustom` |
| `ColumnGrandTotalText` / `RowGrandTotalText` | — | Grand total captions |
| `OptionsData.VariationNullIgnore` | `True` | Skip nulls in summary variation |

Sort by grand total / Top N: [grouping-sorting-filtering.md](grouping-sorting-filtering.md#sort-by-summary-and-top-n).
Let end-users switch a data field's summary type from its header menu (`fpmiSummaryType`):
[customization-and-ui.md](customization-and-ui.md#field-header-menu-items-and-runtime-summary-change).
Summary variation is commonly shown on a second field bound to the same data (one plain, one `svAbsolute`/`svPercent`) and colored by sign in `Styles.OnGetContentStyle`; `svPercentOfColumn`/`svPercentOfRow` pair well with a progress-bar editor — [appearance-and-editors.md](appearance-and-editors.md#in-place-editors-in-data-cells).

## Troubleshooting

- **Custom totals don't appear**: `TotalsVisibility` must be `tvCustom` on a column/row field (not a data field) that has nested values.
- **`OnCalculateCustomSummary` never fires**: `SummaryType` isn't `stCustom`, or the grid is in OLAP mode (unsupported).
