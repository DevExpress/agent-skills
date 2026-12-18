# Appearance & In-Place Editors — DevExpress ExpressPivotGrid (VCL)

All types are in unit `cxCustomPivotGrid` unless noted. Styles are `TcxStyle` objects from a `TcxStyleRepository`
(`.dfm` rules: [design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)).

## When You Need This

- Styles and style events, display text, hints, header images, in-place editors in data cells (progress bar, currency),
  the locked-state image
- Set grand totals apart from totals

Custom draw and value highlighting (max/min, rule colors, data bars): [custom-draw-and-highlighting.md](custom-draw-and-highlighting.md).
Style colors for dark palettes and run-time skin changes: [colors-and-palettes.md](colors-and-palettes.md).

## Appearance and display text

| Element | Style (`Styles.`) | Dynamic style / custom draw | Text |
|---|---|---|---|
| Data cells | `Content`, `Selected`, `Inactive`, `MaximumValue`/`MinimumValue` (+ `Column*`/`Row*` variants) | `Styles.OnGetContentStyle`, `OnCustomDrawCell` | `Field.DisplayFormat`, `Field.OnGetDisplayText` |
| Totals / grand totals | `Total`, `ColumnHeader`, `RowHeader` | `Styles.OnGetColumnHeaderStyle`/`OnGetRowHeaderStyle`, `OnCustomDrawColumnHeader`/`OnCustomDrawRowHeader` | `Field.OnGetTotalDisplayText`, `OptionsView.ColumnGrandTotalText`/`RowGrandTotalText` |
| Field headers / data field anchor | `FieldHeader` | `Styles.OnGetFieldHeaderStyle`, `OnCustomDrawFieldHeader` | `Caption`, `ImageIndex` (`FieldHeaderImages`), `OptionsDataField.Caption` |
| Grouping values | `ColumnHeader`, `RowHeader` | as for totals | `Field.OnGetGroupValueDisplayText` |

Hints: `OptionsBehavior.CellHints` (default `False`), `FieldHeaderHints` (`True`), `GroupHeaderHints`; `OnGetCellHint`.
`Field.DataVisibility` limits which cell kinds show a data field's values.

Other grid styles: `Styles.Background`, `HeaderBackground` (header areas), `FilterSeparator`, `Prefilter`,
`ColumnHeaderArea`/`RowHeaderArea`/`DataHeaderArea`/`FilterHeaderArea`. Column widths of the Grand Total
column/row header: `OptionsView.ColumnGrandTotalWidth`/`RowGrandTotalWidth` (0 = auto);
`OptionsView.FilterSeparator` (default `True`) draws the line under the filter area.

### Style events (all `Styles.`; return a `TcxStyle` from a repository)

| Event | Signature after `Sender: TcxCustomPivotGrid;` | Typical test |
|---|---|---|
| `OnGetContentStyle` | `ACell: TcxPivotGridDataCellViewInfo; var AStyle: TcxStyle` | `ACell.DataField`, `ACell.Value` (Variant, Null when empty), `IsTotal`, `IsGrandTotal`, `Row`/`Column` |
| `OnGetColumnHeaderStyle` / `OnGetRowHeaderStyle` | `AItem: TcxPivotGridViewDataItem; var AStyle: TcxStyle` | `AItem.Field`, `AItem.IsTotal`, `AItem.IsGrandTotal`, `AItem.GroupItem.Value`/`RecordIndex` |
| `OnGetFieldHeaderStyle` | `AField: TcxPivotGridField; var AStyle: TcxStyle` | `AField.Area`, `AField.Group`, `AField.SortBySummaryInfo.Field` (`AField` can be `nil`) |

`AItem.GroupItem.RecordIndex = cxPivotGridOthersRecordIndex` identifies the "Others" row/column of a
`TopValueShowOthers` field (`AItem.GroupItem` is `nil` for grand totals — test it first).

**Totals vs. grand totals**: `Styles.Total` styles every total cell (`IsTotal`). To give grand totals a look of
their own, return a style for `ACell.IsGrandTotal` from `OnGetContentStyle` — a style returned by a
`Styles.OnGet*Style` event takes precedence over the `Styles.*` property (verified). Do the same for headers in `OnGetColumnHeaderStyle`/`OnGetRowHeaderStyle` with
`AItem.IsGrandTotal` / `AItem.IsTotalItem`.

**Header styles under a skin**: with a skin active (verified with `WXI`), the skin paints row/column header
cells; a header style's `TextColor` and `Font` apply, its `Color` (background) does not. Give header styles
a text color that reads on the skin's header background — a white-text style meant for a dark cell makes the
header caption invisible. Data cell styles keep their `Color`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.cxPivotGrid1StylesGetHeaderStyle(Sender: TcxCustomPivotGrid;
  AItem: TcxPivotGridViewDataItem; var AStyle: TcxStyle);
begin
  if (AItem.GroupItem <> nil) and (AItem.GroupItem.RecordIndex = cxPivotGridOthersRecordIndex) then
    AStyle := stBold;
end;

procedure TMyForm.cxPivotGrid1StylesGetContentStyle(Sender: TcxCustomPivotGrid;
  ACell: TcxPivotGridDataCellViewInfo; var AStyle: TcxStyle);
begin
  if (ACell.DataField = pgfVariation) and not VarIsNull(ACell.Value) then
    if ACell.Value < 0 then AStyle := stRed else AStyle := stBlue;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::cxPivotGrid1StylesGetHeaderStyle(TcxCustomPivotGrid *Sender,
  TcxPivotGridViewDataItem *AItem, TcxStyle *&AStyle)
{
  if (AItem->GroupItem && AItem->GroupItem->RecordIndex == cxPivotGridOthersRecordIndex)
    AStyle = stBold;
}

void __fastcall TMyForm::cxPivotGrid1StylesGetContentStyle(TcxCustomPivotGrid *Sender,
  TcxPivotGridDataCellViewInfo *ACell, TcxStyle *&AStyle)
{
  if (ACell->DataField == pgfVariation && !VarIsNull(ACell->Value))
    AStyle = (double(ACell->Value) < 0) ? stRed : stBlue;
}
```

***

### Header images

`FieldHeaderImages` (image list) + `Field.ImageIndex` (and `ImageAlign`) put an icon on field headers.
`GroupHeaderImages` + the field's `OnGetGroupImageIndex` put icons on row/column value headers:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.pgfCategoryGetGroupImageIndex(Sender: TcxPivotGridField;
  const AItem: TcxPivotGridViewDataItem; var AImageIndex: Integer;
  var AImageAlignHorz: TAlignment; var AImageAlignVert: TcxAlignmentVert);
begin
  if AItem.IsTotal then
  begin // a custom total: TcxPivotGridViewDataTotalItem(AItem).Total is the TcxPivotGridCustomTotal (nil for an automatic total)
    if (TcxPivotGridViewDataTotalItem(AItem).Total <> nil) and
      (TcxPivotGridViewDataTotalItem(AItem).Total.SummaryType = stSum) then
      AImageIndex := 8;
  end
  else
    AImageIndex := Sender.GroupValueList.IndexOf(AItem.GroupItem.Value); // one image per value
  if not AItem.Expanded then
    AImageAlignVert := vaCenter;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::pgfCategoryGetGroupImageIndex(TcxPivotGridField *Sender,
  TcxPivotGridViewDataItem* const AItem, int &AImageIndex,
  TAlignment &AImageAlignHorz, TcxAlignmentVert &AImageAlignVert)
{
  if (AItem->IsTotal) {
    TcxPivotGridViewDataTotalItem *ATotalItem = static_cast<TcxPivotGridViewDataTotalItem*>(AItem);
    if (ATotalItem->Total && ATotalItem->Total->SummaryType == stSum)
      AImageIndex = 8;
  }
  else
    AImageIndex = Sender->GroupValueList->IndexOf(AItem->GroupItem->Value);
  if (!AItem->Expanded)
    AImageAlignVert = vaCenter;
}
```

***

### In-place editors in data cells

A field displays its values through an ExpressEditors repository item or properties class:
`PropertiesClassName` (published string) / `PropertiesClass` (code) / `Properties`, or `RepositoryItem`
(a `TcxEditRepository` item). Add the editor's unit (`cxProgressBar`, `cxCalc`, `cxCurrencyEdit`, …) to
`uses`. Editors only display values (the pivot grid is read-only); they draw data cells, totals and grand totals.

**In the `.dfm`** write `PropertiesClassName = '<class>'` first, then the editor options as `Properties.<member>`
lines — the members are those of that properties class (verified in a `TcxDBPivotGrid`):

```dfm
    object pgfTotal: TcxDBPivotGridField
      Area = faData
      AreaIndex = 0
      IsCaptionAssigned = True
      Caption = 'Total'
      DataBinding.FieldName = 'Total'
      PropertiesClassName = 'TcxCurrencyEditProperties'
      Properties.Alignment.Horz = taRightJustify
      Properties.DisplayFormat = '$,0.00;$-,0.00'
      Visible = True
      Width = 130
      UniqueName = 'Total'
    end
    object pgfPercent: TcxDBPivotGridField
      Area = faData
      AreaIndex = 1
      IsCaptionAssigned = True
      Caption = 'Percent'
      DataBinding.FieldName = 'Percent'
      PropertiesClassName = 'TcxProgressBarProperties'
      Properties.BeginColor = 10258176
      Properties.EndColor = clNavy
      Properties.OverloadBeginColor = clWhite
      Properties.OverloadEndColor = clWhite
      Properties.PeakSize = 3
      Properties.PeakValue = 100.000000000000000000
      SummaryType = stAverage
      Visible = True
      Width = 110
      UniqueName = 'Percent'
    end
```

`TcxProgressBarProperties` (unit `cxProgressBar`): `Min`/`Max` (default 0/100 — the cell value is the bar
position), `BeginColor`/`EndColor` (bar gradient; defaults `clNavy`/`clWhite`), `ShowText` (default `True`),
`ShowPeak` (default `False`) + `PeakValue`/`PeakSize`/`PeakColor` (a marker line at a value), `ShowOverload`
(default `False`) + `OverloadValue`/`OverloadBeginColor`/`OverloadEndColor` (colors above that value). For a share of the
column, combine `PropertiesClassName = 'TcxProgressBarProperties'` with `SummaryVariation = svPercentOfColumn`.

In code: assign the class, then cast `Properties` (unit of the editor in `uses`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxProgressBar, cxCurrencyEdit;
...
pgfPercent.PropertiesClass := TcxProgressBarProperties;
with TcxProgressBarProperties(pgfPercent.Properties) do
begin
  BeginColor := $9C8700;
  EndColor := clNavy;
  PeakValue := 100;
  PeakSize := 3;
end;
pgfTotal.PropertiesClass := TcxCurrencyEditProperties;
TcxCurrencyEditProperties(pgfTotal.Properties).DisplayFormat := '$,0.00;$-,0.00';
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxProgressBar.hpp"
#include "cxCurrencyEdit.hpp"
...
pgfPercent->PropertiesClass = __classid(TcxProgressBarProperties);
TcxProgressBarProperties *AProps = static_cast<TcxProgressBarProperties*>(pgfPercent->Properties);
AProps->BeginColor = (TColor)0x9C8700;
AProps->EndColor = clNavy;
AProps->PeakValue = 100;
AProps->PeakSize = 3;
pgfTotal->PropertiesClass = __classid(TcxCurrencyEditProperties);
static_cast<TcxCurrencyEditProperties*>(pgfTotal->Properties)->DisplayFormat = "$,0.00;$-,0.00";
```

***

### Locked-state image (busy overlay)

`OptionsLockedStateImage` shows a snapshot overlay while the grid recalculates: `Mode`
(`lsimNever` default \| `lsimPending` \| `lsimImmediate`), `Effect` (`lsieNone`, `lsieLight`, `lsieDark`),
`ShowText`, `Text`, `Font`, `Color`. The enums are declared in unit `cxControls`.

```dfm
    OptionsLockedStateImage.Effect = lsieDark
    OptionsLockedStateImage.Mode = lsimPending
```
