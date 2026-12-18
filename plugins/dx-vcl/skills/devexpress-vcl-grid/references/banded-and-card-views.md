# Banded and Card Views — DevExpress ExpressQuantumGrid (VCL)

Class names/units: [views-overview.md](views-overview.md#view-types).

## When You Need This

- Bands (create, multi-row, fixed, nested; `.dfm`)
- Fixed columns
- Card View rows and layers

## Banded Table View

Columns are `TcxGridBandedColumn`/`TcxGridDBBandedColumn`; bands are `TcxGridBand` (`View.Bands`).
A View declared in the `.dfm` has the bands of its `Bands = <…>` collection (the IDE writes one); a View
created in code with `CreateView` has no bands — add them before columns can be displayed. New columns are
linked to the first visible band; a column with no band is not displayed.

### Create bands, assign columns, fix and nest bands

# [Delphi](#tab/tabid-delphi)
```delphi
btvItems.Bands.Clear;                        // Remove bands loaded from the .dfm, if any
for I := 0 to 2 do
  btvItems.Bands.Add;
btvItems.Bands[0].Caption := 'Issue Info';
btvItems.Bands[1].Caption := 'Issue Status';
btvItems.Bands[2].Caption := 'Owner Info';
btvItems.DataController.CreateAllItems;
btvItemsTYPE.Position.BandIndex := 1;        // Moves the column to band 1
btvItemsSTATUS.Position.BandIndex := 1;
btvItemsSTATUS.Position.ColIndex := 0;       // First column in the band
btvItemsCREATEDDATE.Position.RowIndex := 1;  // Second row within the band
btvItemsDESCRIPTION.Position.LineCount := 2; // Cell spans two lines
btvItems.Bands[0].FixedKind := fkLeft;       // Does not scroll horizontally
btvItems.Bands[2].FixedKind := fkRight;
// Nested bands: a new parent band for bands 1 and 2
AParentBand := btvItems.Bands.Add;           // AParentBand: TcxGridBand
AParentBand.Caption := 'Additional Info';
btvItems.Bands[1].Position.BandIndex := AParentBand.Index;
btvItems.Bands[2].Position.BandIndex := AParentBand.Index;
```

# [C++](#tab/tabid-cpp)
```cpp
btvItems->Bands->Clear();
for (int I = 0; I < 3; I++)
  btvItems->Bands->Add();
btvItems->Bands->Items[0]->Caption = "Issue Info";
btvItems->Bands->Items[1]->Caption = "Issue Status";
btvItems->Bands->Items[2]->Caption = "Owner Info";
btvItems->DataController->CreateAllItems();
btvItemsTYPE->Position->BandIndex = 1;
btvItemsSTATUS->Position->BandIndex = 1;
btvItemsSTATUS->Position->ColIndex = 0;
btvItemsCREATEDDATE->Position->RowIndex = 1;
btvItemsDESCRIPTION->Position->LineCount = 2;
btvItems->Bands->Items[0]->FixedKind = Cxgridtableview::fkLeft;  // Unqualified fkLeft is ambiguous
btvItems->Bands->Items[2]->FixedKind = Cxgridtableview::fkRight;
TcxGridBand *AParentBand = btvItems->Bands->Add();
AParentBand->Caption = "Additional Info";
btvItems->Bands->Items[1]->Position->BandIndex = AParentBand->Index;
btvItems->Bands->Items[2]->Position->BandIndex = AParentBand->Index;
```

***

`TcxGridBandedColumn.Position`: `BandIndex` (`-1` hides the column), `ColIndex`, `RowIndex`,
`LineCount`. `TcxGridBand.Position.BandIndex` sets the parent band (`ParentBand`/`ChildBands` read the
hierarchy). `FixedKind`: `fkNone`/`fkLeft`/`fkRight`.

| Property | Description |
|---|---|
| `OptionsView.BandHeaders` / `BandHeaderHeight` / `BandHeaderLineCount` | Band header visibility and sizing |
| `OptionsView.HighlightFixedBands` / `FixedBandHighlightColor` / `FixedBandSeparatorColor` / `FixedBandSeparatorWidth` | Fixed-band appearance |
| `OptionsCustomize.BandMoving` / `BandSizing` / `BandHiding` / `NestedBands` | End-user band customization |
| `OptionsCustomize.BandsQuickCustomization` / `BandsQuickCustomizationReordering` / `BandsQuickCustomizationShowCommands` | Quick Band Customization button |
| `TcxGridBand.Options.Moving` / `Sizing` / `HoldOwnColumnsOnly` | Per-band overrides |

### Nested and Fixed Bands in the `.dfm` (verified)

A child band is an item of the same `Bands` collection with `Position.BandIndex = <parent band index>`; columns go
to the leaf bands. Unbound columns (`DataBinding.ValueType`, no `FieldName`) can sit in a DB View (as the demo
does, set `DataController.KeyFieldNames`; fill them with `DataController.SetValue(ARecordIndex, Column.Index, V)`):

```dfm
    object bvCustomers: TcxGridDBBandedTableView
      DataController.DataSource = dsCustomers
      DataController.KeyFieldNames = 'ID'
      Bands = <
        item
          Caption = 'Unbound'
          FixedKind = fkLeft
        end
        item
          Caption = 'Bound'
        end
        item
          Caption = 'Customer'
          Position.BandIndex = 1
        end
        item
          Caption = 'Order'
          Position.BandIndex = 1
        end>
      object bvCustomersSelected: TcxGridDBBandedColumn
        Caption = 'Selected'
        DataBinding.ValueType = 'Boolean'
        PropertiesClassName = 'TcxCheckBoxProperties'
        Position.BandIndex = 0
        Position.ColIndex = 0
        Position.RowIndex = 0
      end
      object bvCustomersName: TcxGridDBBandedColumn
        DataBinding.FieldName = 'Name'
        Position.BandIndex = 2
        Position.ColIndex = 0
        Position.RowIndex = 0
      end
      object bvCustomersAmount: TcxGridDBBandedColumn
        DataBinding.FieldName = 'Amount'
        Position.BandIndex = 3
        Position.ColIndex = 0
        Position.RowIndex = 0
      end
    end
```

Multi-row bands: more columns with the same `Position.BandIndex`/`ColIndex` and `Position.RowIndex = 1, 2, …`;
`Position.LineCount = 3` makes a cell span three lines (for example, a photo next to stacked rows).
`OptionsView.CellAutoHeight = True` sizes rows to content.

Non-banded Table Views fix single columns with `TcxCustomGridColumn.FixedKind`
(`fkNone`/`fkLeft`/`fkRight`/`fkLeftDynamic`) plus `OptionsView.HighlightFixedColumns`/
`FixedColumnHighlightColor`/`FixedColumnSeparatorWidth`/`FixedColumnSeparatorColor`. In the `.dfm`: `FixedKind =
fkLeft` in the column block. `FixedColumnHighlightColor` is a `TdxAlphaColor` (`dxColorToAlphaColor(clRed, 40)` from
`dxCoreGraphics`; `TdxAlphaColors.Default` resets). When fixing a column in code, also move it next to the other fixed
columns: `View.VisibleColumnCountByFixedKind[fkLeft]` gives their count (`AColumn.Index := …`, then `FixedKind`).

## Card View

Rows are `TcxGridCardViewRow`/`TcxGridDBCardViewRow` (`View.Rows`), created with `CreateRow`, or for every
dataset field with `DataController.CreateAllItems`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGridDBCardView, cxCheckBox;

var
  ARow: TcxGridDBCardViewRow;
begin
  ARow := cvCars.CreateRow;
  ARow.DataBinding.FieldName := 'Model';
  ARow.Kind := rkCaption;                     // Shown in the card caption
  ARow := cvCars.CreateRow;
  ARow.DataBinding.FieldName := 'Automatic';
  ARow.Caption := 'Automatic Transmission';
  ARow.PropertiesClass := TcxCheckBoxProperties;
  TcxCheckBoxProperties(ARow.Properties).ValueChecked := 'Yes';
  TcxCheckBoxProperties(ARow.Properties).ValueUnchecked := 'No';
  cvCars.LayoutDirection := ldVertical;       // Cards flow top-to-bottom
  cvCars.OptionsView.CellAutoHeight := True;
  cvCars.OptionsView.CellTextMaxLineCount := 2;
  cvCars.OptionsView.CellEndEllipsis := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGridDBCardView.hpp"
#include "cxCheckBox.hpp"
#pragma link "cxGridDBCardView"
#pragma link "cxCheckBox"

TcxGridDBCardViewRow *ARow = cvCars->CreateRow();
ARow->DataBinding->FieldName = "Model";
ARow->Kind = rkCaption;
ARow = cvCars->CreateRow();
ARow->DataBinding->FieldName = "Automatic";
ARow->Caption = "Automatic Transmission";
ARow->PropertiesClass = __classid(TcxCheckBoxProperties);
TcxCheckBoxProperties *AProps = (TcxCheckBoxProperties *)ARow->Properties;
AProps->ValueChecked = "Yes";
AProps->ValueUnchecked = "No";
cvCars->LayoutDirection = ldVertical;
cvCars->OptionsView->CellAutoHeight = true;
cvCars->OptionsView->CellTextMaxLineCount = 2;
cvCars->OptionsView->CellEndEllipsis = true;
```

***

| Member | Description |
|---|---|
| `TcxGridCardViewRow.Kind` | `rkData` (default), `rkCaption` (card title), `rkCategory` (category header) |
| `Row.Position.BeginsLayer` + View `RowLayout` (`rlHorizontal`/`rlVertical`) | Splits a card into layers of rows |
| `Row.CategoryRow` / `CategoryItems`, `Row.Expanded` / `Options.Expanding` | Category grouping and expand/collapse |
| `Row.Options.ShowCaption` | Hide a row caption (e.g., an image row) |
| `LayoutDirection` (`ldHorizontal`/`ldVertical`) | Card flow direction |
| `OptionsView.CardWidth` / `CardAutoWidth` / `CardIndent` / `CardBorderWidth` | Card sizing |
| `OptionsView.CaptionWidth` / `RowCaptionAutoHeight` / `RowCaptionEndEllipsis` | Row caption layout |
| `OptionsView.CategoryIndent` / `CategorySeparatorWidth` / `LayerSeparatorWidth` | Spacing |
| `OptionsCustomize.CardExpanding` / `CardSizing` / `RowExpanding` / `RowHiding` / `RowMoving` / `LayeredRows` | End-user customization |
| `Styles.CaptionRow` / `CategoryRow` / `RowCaption` / `CategorySeparator`; `Styles.StyleSheet` (`TcxGridCardViewStyleSheet`) | Styling |

Also: `OptionsCustomize.RowFiltering` + `OptionsView.ShowRowFilterButtons = sfbAlways` (filter buttons on row
captions), `OptionsView.CategoryRowCaptionInRowAlternateCaption`, `Position.LineCount` (row height in lines). A row
height in pixels (for example, a 150 px photo row) comes from the View's `OnGetCellHeight`:
`if AItem = cvCarsPhoto then AHeight := 150` (signature in [events.md](events.md); rows have no `Position.Height`).

### Card View in the `.dfm` (verified)

`Position.BeginsLayer = True` starts a new layer (with the default `RowLayout = rlHorizontal`, layers stack
vertically); `False` keeps the row beside the previous one. A computed caption row has no field —
`DataBinding.IsNullValueType = True` + `OnGetDisplayText` (paint-time text):

```dfm
    object cvCars: TcxGridDBCardView
      DataController.DataSource = dsCars
      OptionsCustomize.RowFiltering = True
      OptionsView.CardWidth = 250
      OptionsView.ShowRowFilterButtons = sfbAlways
      object cvCarsCaption: TcxGridDBCardViewRow
        DataBinding.IsNullValueType = True
        OnGetDisplayText = cvCarsCaptionGetDisplayText
        Kind = rkCaption
        Position.BeginsLayer = True
      end
      object cvCarsName: TcxGridDBCardViewRow
        DataBinding.FieldName = 'Name'
        Position.BeginsLayer = True
      end
      object cvCarsCategory: TcxGridDBCardViewRow
        DataBinding.FieldName = 'Category'
        Position.BeginsLayer = False
      end
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cvCarsCaptionGetDisplayText(Sender: TcxCustomGridTableItem;
  ARecord: TcxCustomGridRecord; var AText: string);
begin
  AText := Format('Record %d', [ARecord.Index + 1]);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cvCarsCaptionGetDisplayText(TcxCustomGridTableItem *Sender,
  TcxCustomGridRecord *ARecord, UnicodeString &AText)
{
  AText = Format("Record %d", ARRAYOFCONST((ARecord->Index + 1)));
}
```

***

Image/memo rows: `PropertiesClass := TcxImageProperties` (`GraphicClassName := 'TJPEGImage'`,
`Stretch`) or `TcxBlobEditProperties` (`BlobEditKind := bekPict`/`BlobPaintStyle := bpsText`); other
editor properties: MCP. Card Views do not support grouping or summaries.
