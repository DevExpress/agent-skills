# Getting Started with ExpressPivotGrid (VCL)

Units: [Required Units](../SKILL.md#required-units) (C++Builder: `#include` each header and add a matching
`#pragma link` line).

## When You Need This

- Choose a data mode and bind (code or `.dfm`)
- Unbound reports
- Provider mode
- Read cells, headers, grand totals (`ViewData`)

## Choose a data access mode

| Mode | Control | How data arrives |
|---|---|---|
| Bound | `TcxDBPivotGrid` | `DataSource` → all dataset rows are loaded to the client |
| Unbound | `TcxPivotGrid` | You set `DataController.RecordCount` and fill each field's `Values[]` |
| Provider | `TcxPivotGrid` | `DataController.CustomDataSource` := a `TcxCustomDataSource` descendant overriding `GetRecordCount`/`GetValue` — see [Provider mode](#provider-mode) |
| OLAP | `TcxPivotGrid` | `OLAPDataSource` := `TcxPivotGridOLAPDataSource` — see [olap-mode.md](olap-mode.md) |

## Bound mode

**Design time (`.dfm`)**: a `TcxDBPivotGrid` block with `DataSource = DataSource1` and one nested
`TcxDBPivotGridField` block per field (`DataBinding.FieldName`, `Area`, `AreaIndex`, `Visible = True`) —
[design-time-dfm.md](design-time-dfm.md) (also the matching `.h`).

**Code**: `DataSource` + `CreateAllFields` + set `Area` — see [Quick Start Example](../SKILL.md#quick-start-example).

## Unbound mode

Complete units: [examples/quickstart.pas](../examples/quickstart.pas), [examples/quickstart.cpp](../examples/quickstart.cpp). Rules:

1. Call `PivotGrid1.DataController.RecordCount := N` **before `BeginUpdate`** (field `Values[]` maps through row indexes, which are not rebuilt while updates are locked — otherwise "RowIndex out of range").
2. For each `CreateField`: set `Caption`, `Area`, `DataBinding.ValueType` (`'String'`, `'Float'`, `'Currency'`, `'DateTime'`, ...), and `Visible := True`.
3. Wrap field creation and `Values` writes in `BeginUpdate`/`EndUpdate`.

## Provider mode

Derive from `TcxCustomDataSource` (unit `cxCustomData`), create the fields as in unbound mode (without
`RecordCount`/`Values`), then assign the source. By default the record handle is the record index and
the item handle is the item index, which equals the field's `Index` (its position in `Fields`): fields get
consecutive indexes in creation order, area moves do not change them, but deleting a field or assigning
`Field.Index` renumbers them. For stable mapping, switch on `TcxPivotGridField(DataController.GetItem(AItemIndex))`
(or its `Tag`) in an overridden `GetItemHandle`. Call `DataChanged` after the data changes.

# [Delphi](#tab/tabid-delphi)
```delphi
type
  TSalesSource = class(TcxCustomDataSource)
  protected
    function GetRecordCount: Integer; override;
    function GetValue(ARecordHandle: TcxDataRecordHandle;
      AItemHandle: TcxDataItemHandle): Variant; override;
  end;

function TSalesSource.GetRecordCount: Integer;
begin
  Result := Length(Sales); // your array/list
end;

function TSalesSource.GetValue(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle): Variant;
begin
  case Integer(AItemHandle) of
    0: Result := Sales[Integer(ARecordHandle)].Region; // 1st field: faRow, 'String'
    1: Result := Sales[Integer(ARecordHandle)].Amount; // 2nd field: faData, 'Currency'
  end;
end;
// after CreateField calls:
PivotGrid1.DataController.CustomDataSource := TSalesSource.Create;
// not owned: free it yourself, e.g. PivotGrid1.DataController.CustomDataSource.Free in FormDestroy
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxCustomData.hpp"

class TSalesSource : public TcxCustomDataSource
{
protected:
  int __fastcall GetRecordCount() { return SalesCount; } // your array/list
  Variant __fastcall GetValue(void *ARecordHandle, void *AItemHandle)
  {
    int R = (int)(NativeInt)ARecordHandle;
    switch ((int)(NativeInt)AItemHandle) {   // item index = TcxPivotGridField::Index (creation order unless fields are deleted/re-indexed)
      case 0: return Variant(Sales[R].Region); // faRow, "String"
      case 1: return Variant(Sales[R].Amount); // faData, "Currency"
    }
    return Variant();
  }
};
// after CreateField() calls:
PivotGrid1->DataController->CustomDataSource = new TSalesSource();
// not owned: delete PivotGrid1->DataController->CustomDataSource yourself, e.g. in FormDestroy
```

***

## Read the focused cell's summary

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ACell: TPoint;
begin
  ACell := PivotGrid1.ViewData.FocusedCell; // X = column index, Y = row index
  ShowMessage(PivotGrid1.ViewData.CellsAsText[ACell.Y, ACell.X]);
  // PivotGrid1.ViewData.Cells[ACell.Y, ACell.X] returns the TcxPivotGridCrossCellSummary (Sum, Count, ...)
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TPoint ACell = PivotGrid1->ViewData->FocusedCell; // x = column index, y = row index
ShowMessage(PivotGrid1->ViewData->CellsAsText[ACell.y][ACell.x]);
// PivotGrid1->ViewData->Cells[ACell.y][ACell.x] returns the TcxPivotGridCrossCellSummary
```

***

Assign `ViewData.FocusedCell` to move focus in code; handle `OnSelectionChanged` to react to focus changes.

## Read computed values (any cell, headers, grand totals)

`ViewData` (unit `cxCustomPivotGrid`) is the calculated report, available right after `EndUpdate`:

- `RowCount` / `ColumnCount`; `Cells[Row, Col]` → `TcxPivotGridCrossCellSummary` (`Sum`, `Count`, `Min`, `Max`, `Average`, `Custom`, … as `Variant`; **Null** for an empty cross cell, `CellsAsText` = `''`). In C++, two-index properties take `[Row][Col]`.
- `Rows[I]` / `Columns[I]` → `TcxPivotGridViewDataItem`: `Value` (header **text**, e.g. `'North'`, `'2023'`, `'Others'`, `'Grand Total'`), `Field`, `IsGrandTotal`, `IsTotal`, `Level`.
- Index layout: values in their sort order (ascending by default); totals after their group (`ctlFar`/`rtlFar`); the grand total is the **last** row/column. With several data fields in the column area, each column value repeats once per data field, data fields innermost (2 quarters × 3 data fields + grand total = 9 columns).

# [Delphi](#tab/tabid-delphi)
```delphi
var
  R, C: Integer;
  AGrandTotal: Variant;
begin
  for R := 0 to PivotGrid1.ViewData.RowCount - 1 do
    if not PivotGrid1.ViewData.Rows[R].IsGrandTotal then
      for C := 0 to PivotGrid1.ViewData.ColumnCount - 1 do
        Memo1.Lines.Add(PivotGrid1.ViewData.Rows[R].Value + ' / ' +
          PivotGrid1.ViewData.Columns[C].Value + ' = ' + PivotGrid1.ViewData.CellsAsText[R, C]);
  AGrandTotal := PivotGrid1.ViewData.Cells[PivotGrid1.ViewData.RowCount - 1,
    PivotGrid1.ViewData.ColumnCount - 1].Sum; // Null if no records
end;
```

# [C++](#tab/tabid-cpp)
```cpp
for (int R = 0; R < PivotGrid1->ViewData->RowCount; R++)
  if (!PivotGrid1->ViewData->Rows[R]->IsGrandTotal)
    for (int C = 0; C < PivotGrid1->ViewData->ColumnCount; C++)
      Memo1->Lines->Add(PivotGrid1->ViewData->Rows[R]->Value + " / " +
        PivotGrid1->ViewData->Columns[C]->Value + " = " + PivotGrid1->ViewData->CellsAsText[R][C]);
Variant AGrandTotal = PivotGrid1->ViewData->Cells[PivotGrid1->ViewData->RowCount - 1]
  [PivotGrid1->ViewData->ColumnCount - 1]->Sum; // Null if no records
```

***
