# Drill-Down & Auxiliary Datasets — DevExpress ExpressPivotGrid (VCL)

ExpressPivotGrid can expose the underlying records behind a data cell, mirror its calculated
summaries in an auxiliary in-memory dataset, and feed its summary data into an unbound
ExpressQuantumGrid Chart View.

## When You Need This

- Underlying records of a cell, summary/drill-down datasets, charting pivot data

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TcxCustomPivotGrid.CreateDrillDownDataSource` | `cxCustomPivotGrid` | Returns a `TcxCustomDataSource` with the records behind the current selection |
| `TcxPivotGridCrossCell.CreateDrillDownDataSource` | `cxCustomPivotGrid` | Same, scoped to one cross cell |
| `TcxPivotGridDataCellViewInfo.CrossCell` | `cxCustomPivotGrid` | Maps a `HitTest.HitObject` at a data cell to its `TcxPivotGridCrossCell` |
| `TcxPivotGridCustomDataSet` | `cxPivotGridCustomDataSet` | Base in-memory read-only dataset kept in sync with a linked pivot grid (`PivotGrid`, `SynchronizeData`, `CreateData`, `OnDataChanged`, `OnCreateField`) |
| `TcxPivotGridDrillDownDataSet` | `cxPivotGridDrillDownDataSet` | Dataset of records behind end-user-selected cells; bind via `TDataSource` to any data-aware control |
| `TcxPivotGridSummaryDataSet` | `cxPivotGridSummaryDataSet` | Dataset that mirrors the pivot grid's calculated summary data |
| `TcxPivotGridChartConnection` | `cxPivotGridChartConnection` | Links a pivot grid to an unbound ExpressQuantumGrid `TcxGridChartView` |

## Basic Usage

### Display underlying records for a double-clicked cell

This opens a second form containing an unbound ExpressQuantumGrid `TcxGridTableView` populated
from the drill-down data source of the clicked cell (`ExpressQuantumGrid` ships separately):

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxCustomData, cxGrid, cxGridLevel, cxGridTableView; // plus cxCustomPivotGrid, cxDBPivotGrid

// This form contains the ExpressQuantumGrid with an unbound TableView.
TForm2 = class(TForm)
  cxGrid1Level1: TcxGridLevel;
  cxGrid1: TcxGrid;
  cxGrid1TableView1: TcxGridTableView;
end;

procedure cxShowDrillDownDataSource(ACrossCell: TcxPivotGridCrossCell);
  procedure CreateColumns(APivotGrid: TcxCustomPivotGrid; AGridView: TcxGridTableView);
  var
    I: Integer;
    AField: TcxPivotGridField;
  begin
    for I := 0 to APivotGrid.FieldCount - 1 do
    begin
      AField := APivotGrid.Fields[I];
      with AGridView.CreateColumn do
      begin
        Caption := AField.Caption;
        Visible := AField.Visible;
        Hidden := AField.Hidden;
      end;
    end;
  end;
var
  AForm: TForm2;
  ADataSource: TcxCustomDataSource;
begin
  AForm := TForm2.Create(nil);
  try
    CreateColumns(ACrossCell.PivotGrid, AForm.cxGrid1TableView1);
    ADataSource := ACrossCell.CreateDrillDownDataSource;
    try
      AForm.cxGrid1TableView1.DataController.CustomDataSource := ADataSource;
      AForm.ShowModal;
    finally
      ADataSource.Free;
    end;
  finally
    AForm.Free;
  end;
end;

procedure TForm1.cxDBPivotGrid1DblClick(Sender: TObject);
var
  ACrossCell: TcxPivotGridCrossCell;
begin
  with cxDBPivotGrid1.HitTest do
  begin
    if HitAtDataCell then
    begin
      ACrossCell := TcxPivotGridDataCellViewInfo(HitObject).CrossCell;
      cxShowDrillDownDataSource(ACrossCell);
    end;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxCustomData.hpp"
#include "cxGrid.hpp"
#include "cxGridLevel.hpp"
#include "cxGridTableView.hpp"
// unit2.h
class TForm2 : public TForm
{
__published:
        TcxGridLevel *cxGrid1Level1;
        TcxGrid *cxGrid1;
        TcxGridTableView *cxGrid1TableView1;
public:
        __fastcall TForm2(TComponent* Owner);
};
extern PACKAGE TForm2 *Form2;
void cxShowDrillDownDataSource(TcxPivotGridCrossCell *ACrossCell);

// unit2.cpp
void cxShowDrillDownDataSource(TcxPivotGridCrossCell *ACrossCell)
{
  TForm2 *AForm = new TForm2(NULL);
  try {
    for(int I = 0; I < ACrossCell->PivotGrid->FieldCount; I++) {
      TcxPivotGridField *AField = ACrossCell->PivotGrid->Fields[I];
      TcxGridColumn *AColumn = AForm->cxGrid1TableView1->CreateColumn();
      AColumn->Caption = AField->Caption;
      AColumn->Visible = AField->Visible;
      AColumn->Hidden = AField->Hidden;
    }
    TcxCustomDataSource *ADataSource = ACrossCell->CreateDrillDownDataSource();
    try {
      AForm->cxGrid1TableView1->DataController->CustomDataSource = ADataSource;
      AForm->ShowModal();
    }
    __finally {
      delete ADataSource;
    }
  }
  __finally {
    delete AForm;
  }
}

// unit1.cpp
void __fastcall TForm1::cxDBPivotGrid1DblClick(TObject *Sender)
{
  if(cxDBPivotGrid1->HitTest->HitAtDataCell) {
    TcxPivotGridCrossCell *ACrossCell =
      ((TcxPivotGridDataCellViewInfo*)cxDBPivotGrid1->HitTest->HitObject)->CrossCell;
    cxShowDrillDownDataSource(ACrossCell);
  }
}
```

***

- The returned data source is a `TcxPivotGridCrossCellDataSource` (unit `cxCustomPivotGrid`): `RecordCount`,
  `FieldCount`, `PivotGridFields[I]` (the pivot field behind item `I`), `Values[ARecordHandle, AItemHandle]`. Building the
  columns from `FieldCount`/`PivotGridFields[I]` (create the data source first) keeps them aligned with the data
  source's items — required in OLAP mode, where the drill-down has its own item set:
  `for I := 0 to TcxPivotGridCrossCellDataSource(ADataSource).FieldCount - 1 do AField := TcxPivotGridCrossCellDataSource(ADataSource).PivotGridFields[I]; …`
- Cell without a click: `PivotGrid.ViewData.Cells[ARow, ACol].Owner` is the `TcxPivotGridCrossCell` of a computed cell
  (check `ViewData.RowCount * ViewData.ColumnCount > 0` first).
- `HitObject` may have no cross cell — test `ACrossCell <> nil`.

## Common Scenarios

### Mirror calculated summaries in another data-aware control

Add a `TcxPivotGridSummaryDataSet` component to the form, link it to a pivot grid via its `PivotGrid`
property, and bind it via a `TDataSource` to any data-aware control:

```delphi
PivotGridSummaryDataSet1.PivotGrid := cxDBPivotGrid1;
PivotGridSummaryDataSet1.SynchronizeData := True; // Auto-recreates the dataset on data/layout changes
DataSource1.DataSet := PivotGridSummaryDataSet1;
```

### Bind a drill-down dataset to a data-aware control

Add a `TcxPivotGridDrillDownDataSet` component, link it to a pivot grid via `PivotGrid`, and bind
it the same way. End-users select cells; their underlying records populate the dataset. ADO MD OLAP
provider: documented as unsupported — see [olap-mode.md](olap-mode.md#olap-mode-limitations).

### Connect pivot grid data to a chart

Add a `TcxPivotGridChartConnection` component, set its `PivotGrid` and `GridChartView` properties,
then choose `SourceForCategories` (`sfcRows` default \| `sfcColumns`) and `SourceData` (`sdAllShown` default — static
chart of all displayed cells \| `sdSelected` — dynamic chart of selected cells; enable
`OptionsSelection.MultiSelect` for Ctrl+click ranges; selecting a total cell charts its whole row/column).
Call `Refresh` to rebuild. Customize labels via `OnGetDataCells`/`OnGetSeriesDisplayText`. Requires the
separately installed ExpressQuantumGrid.

### Datasets and chart connection in the `.dfm` (verified)

The components sit at the form root. The chart connection needs a `TcxGrid` with a `TcxGridChartView` level
(units `cxGrid`, `cxGridLevel`, `cxGridCustomView`, `cxGridChartView`); its `uses` units are
`cxPivotGridChartConnection`, `cxPivotGridCustomDataSet`, `cxPivotGridSummaryDataSet`, `cxPivotGridDrillDownDataSet`.

```dfm
  object cxGrid1: TcxGrid
    Left = 0
    Top = 350
    Width = 900
    Height = 250
    Align = alBottom
    TabOrder = 1
    object cxGrid1ChartView1: TcxGridChartView
      DiagramColumn.Active = True
    end
    object cxGrid1Level1: TcxGridLevel
      GridView = cxGrid1ChartView1
    end
  end
  object cxPivotGridChartConnection1: TcxPivotGridChartConnection
    GridChartView = cxGrid1ChartView1
    PivotGrid = cxPivotGrid1
    SourceData = sdSelected
    Left = 480
    Top = 200
  end
  object cxPivotGridSummaryDataSet1: TcxPivotGridSummaryDataSet
    PivotGrid = cxPivotGrid1
    SynchronizeData = True
    OnDataChanged = cxPivotGridSummaryDataSet1DataChanged
    Left = 520
    Top = 200
  end
  object dsSummary: TDataSource
    DataSet = cxPivotGridSummaryDataSet1
    Left = 560
    Top = 200
  end
  object cxPivotGridDrillDownDataSet1: TcxPivotGridDrillDownDataSet
    PivotGrid = cxPivotGrid1
    SynchronizeData = True
    Left = 520
    Top = 240
  end
  object dsDrillDown: TDataSource
    DataSet = cxPivotGridDrillDownDataSet1
    Left = 560
    Top = 240
  end
```

Preselect cells so a `sdSelected` chart or a drill-down dataset is not empty at startup (after data is loaded,
e.g. in `OnShow`): `PivotGrid.DataController.ClearSelection; PivotGrid.ViewData.Selection.Add(Rect(0, 0, 0, 3));`
(`Rect(ACol1, ARow1, ACol2, ARow2)`), then `ChartConnection.Refresh`.

### Rebuild bound views when a pivot dataset changes

`OnDataChanged` (`TNotifyEvent`) fires after a synchronized dataset is recreated — its fields change with the
pivot layout, so recreate the bound grid's columns/series there. In a `TcxPivotGridSummaryDataSet` each
dataset field's `Tag` is `Ord(<pivot field Area>) + 1` (`faColumn` = 1, `faRow` = 2, `faData` = 4; the first
field `RecId` has `Tag = 0`), which tells category fields from value fields:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.cxPivotGridSummaryDataSet1DataChanged(Sender: TObject);
var
  I: Integer;
  AField: TField;
begin
  SummaryChartView.BeginUpdate; // a TcxGridDBChartView bound to dsSummary
  try
    SummaryChartView.ClearSeries;
    SummaryChartView.ClearDataGroups;
    for I := 0 to cxPivotGridSummaryDataSet1.FieldCount - 1 do
    begin
      AField := cxPivotGridSummaryDataSet1.Fields[I];
      if AField.Tag = 0 then Continue; // RecId
      case TcxPivotGridFieldArea(AField.Tag - 1) of
        faColumn, faRow: SummaryChartView.CreateDataGroup.DataBinding.FieldName := AField.FieldName;
        faData: SummaryChartView.CreateSeries.DataBinding.FieldName := AField.FieldName;
      end;
    end;
  finally
    SummaryChartView.EndUpdate;
  end;
  // A TcxGridDBTableView: SummaryTableView.ClearItems; SummaryTableView.DataController.CreateAllItems;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::cxPivotGridSummaryDataSet1DataChanged(TObject *Sender)
{
  SummaryChartView->BeginUpdate();
  try {
    SummaryChartView->ClearSeries();
    SummaryChartView->ClearDataGroups();
    for (int I = 0; I < cxPivotGridSummaryDataSet1->FieldCount; I++) {
      TField *AField = cxPivotGridSummaryDataSet1->Fields->Fields[I];
      if (AField->Tag == 0) continue;
      switch ((TcxPivotGridFieldArea)(AField->Tag - 1)) {
        case faColumn: case faRow:
          SummaryChartView->CreateDataGroup()->DataBinding->FieldName = AField->FieldName; break;
        case faData:
          SummaryChartView->CreateSeries()->DataBinding->FieldName = AField->FieldName; break;
      }
    }
  }
  __finally {
    SummaryChartView->EndUpdate();
  }
}
```

***

`OnCreateField(Sender: TcxPivotGridCustomDataSet; APivotGridField: TcxPivotGridField; ADataSetField: TField)`
customizes each dataset field as it is created (e.g. `DisplayFormat`).

## Configuration Options

| Property | Description |
|---|---|
| `TcxPivotGridCustomDataSet.SynchronizeData` | Auto-recreates the dataset when the linked pivot grid's summary data, field layout, or (for drill-down) selection changes |
| `TcxPivotGridCustomDataSet.CreateData` | Manually recreates the dataset's structure and contents |
| `TcxPivotGridCustomDataSet.OnCreateField` | Fires after a dataset field has been created — customize it further |

## Troubleshooting

- **Drill-down dataset stays empty**: `SynchronizeData` is `False` and `CreateData` was never called manually, or no cells are currently selected.
- **`CreateDrillDownDataSource` raises/returns unexpected data in ADO MD OLAP mode**: Documented ADO MD provider limitation (the current provider implements drill-down; test it) — see [olap-mode.md](olap-mode.md#olap-mode-limitations); build columns from `TcxPivotGridCrossCellDataSource.PivotGridFields`, not from the grid's `Fields`.
- **Chart shows nothing**: Confirm `PivotGrid` and `GridChartView` are both assigned on `TcxPivotGridChartConnection`, and that ExpressQuantumGrid is installed.
