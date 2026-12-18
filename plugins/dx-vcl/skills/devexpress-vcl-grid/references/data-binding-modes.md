# Data Access Modes — DevExpress ExpressQuantumGrid (VCL)

The mode follows from the View class: **DB** Views (`TcxGridDB*View`) = Bound; **ServerMode** Views =
Server; other Views = Unbound or Provider. Class/unit list: [views-overview.md](views-overview.md#view-types).

| Mode | Data controller / source | Use for |
|---|---|---|
| Bound | `TcxGridDBDataController` (ancestor `TcxDBDataController`, unit `cxDBData`) → `TDataSource` | Datasets of small-to-medium size (default) |
| Server | `TcxGridServerModeDataController` (`cxGridServerModeDataDefinitions`) → server-mode data source | 50,000+ records; SQL-side sort/filter/group/summaries |
| Provider | `DataController.CustomDataSource` → `TcxCustomDataSource` descendant (`cxCustomData`) | Non-DB data (lists, files) with full edit control |
| Unbound | `DataController.RecordCount` / `Values[]` | Data you push in code |

## When You Need This

- Bound, Grid Mode, Server Mode, Provider (`TcxCustomDataSource`), Unbound modes

## Bound

See the [Quick Start](../SKILL.md#quick-start-example) and
[master-detail-and-levels.md](master-detail-and-levels.md). **Grid Mode**
(`DataController.DataModeController.GridMode := True`) loads only `GridModeBufferCount` records at a
time: no automatic sort/filter/summaries/smart refresh (handle data controller events), switches off
when the user groups data, and in master-detail must be enabled on both master and detail Views. For
an accurate scrollbar thumb the dataset must be sequenced (`IsSequenced`), rows equal-height
(`CellAutoHeight = False` or `OptionsView.DataRowHeight` set), `Preview.AutoHeight = False`, and the
View not a master. `DataModeController.SmartRefresh` (default `False`; non-grid mode only) reloads only changed records —
requires a key field and all edits made through the grid.

## Server Mode

Views: `TcxGridServerModeTableView` / `TcxGridServerModeBandedTableView` (replace the DB Views).
Data sources (one per View): table-based `TdxServerModeFireDACDataSource` /
`TdxServerModeDBXDataSource` / `TdxServerModeADODataSource` (`TableName`), or query-based
`TdxServerModeFireDACQueryDataSource` / `TdxServerModeDBXQueryDataSource` /
`TdxServerModeADOQueryDataSource` (`SQL`); units `dxServerModeFireDACDataSource` /
`dxServerModeDBXDataSource` / `dxServerModeADODataSource`; connection `TFDConnection` /
`TSQLConnection` / `TADOConnection`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxServerModeFireDACDataSource, cxGridServerModeTableView;

dxServerModeFireDACDataSource1.Connection := FDConnection1;      // Connected = True
dxServerModeFireDACDataSource1.SQLAdapterClassName := 'TdxServerModeMSSQLAdapter'; // Required before Active
dxServerModeFireDACDataSource1.TableName := 'Orders';
dxServerModeFireDACDataSource1.KeyFieldNames := 'OrderID';       // Mandatory unique key (';'-separated)
dxServerModeFireDACDataSource1.Active := True;
tvOrders.DataController.DataSource := dxServerModeFireDACDataSource1; // tvOrders: TcxGridServerModeTableView
tvOrders.DataController.CreateAllItems;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxServerModeFireDACDataSource.hpp"
#include "cxGridServerModeTableView.hpp"
#pragma link "dxServerModeFireDACDataSource"
#pragma link "cxGridServerModeTableView"

dxServerModeFireDACDataSource1->Connection = FDConnection1;
dxServerModeFireDACDataSource1->SQLAdapterClassName = "TdxServerModeMSSQLAdapter";
dxServerModeFireDACDataSource1->TableName = "Orders";
dxServerModeFireDACDataSource1->KeyFieldNames = "OrderID";
dxServerModeFireDACDataSource1->Active = true;
tvOrders->DataController->DataSource = dxServerModeFireDACDataSource1;
tvOrders->DataController->CreateAllItems();
```

***

### Server Mode View in the `.dfm` (verified)

Columns are `TcxGridServerModeColumn` (unit `cxGridServerModeTableView`) / `TcxGridServerModeBandedColumn` (unit
`cxGridServerModeBandedTableView`); summary items name the field and the column. The data source is assigned (and
activated) in code, as above.

```dfm
    object smvMail: TcxGridServerModeTableView
      DataController.Summary.FooterSummaryItems = <
        item
          Kind = skCount
          FieldName = 'Subject'
          Column = smvMailSubject
        end>
      OptionsView.Footer = True
      object smvMailSubject: TcxGridServerModeColumn
        DataBinding.FieldName = 'Subject'
      end
      object smvMailSent: TcxGridServerModeColumn
        DataBinding.FieldName = 'Sent'
        DateTimeGrouping = dtgByMonth
      end
    end
```

Several Server Mode Views over one data source (for example, Table and Banded on two root tabs): move it in
`TcxGrid.OnActiveTabChanged` — set the other View's `DataController.DataSource := nil`, assign the source to
`ALevel.GridView`'s data controller, and keep `DataSource.Active := True`. `SQLAdapterClass :=
TdxServerModeMSSQLAdapter` (unit `dxServerModeSQLAdapters`) is the class-reference alternative to
`SQLAdapterClassName`.

SQL adapters: `TdxServerModeMSSQLAdapter`, `TdxServerModeMSAccessAdapter`, `TdxServerModeMySQLAdapter`,
`TdxServerModeFirebirdAdapter`, `TdxServerModeInterBaseAdapter` (not with query sources),
`TdxServerModeOracleAdapter`, `TdxServerModeAdvantageAdapter`, `TdxServerModePostgreSQLAdapter`,
`TdxServerModeSQLiteAdapter` (or set `SQLAdapter`/`SQLAdapterClass`).

**Not supported in Server Mode**: master-detail; custom sorting (`OnCompare`), sorting by display
text, custom filtering (`OnFilterRecord`) and grouping; custom summaries (`OnSummary`); unbound
columns; web-style checkbox row selection; editing when the source is query-based or a database
view. Query `SQL`: every expression in the SELECT list needs an alias (`DX0`, `DXRESULTSET`,
`DXROWNUMBER` are reserved); row-limit clauses require `ORDER BY`.

## Provider

Override `GetRecordCount` and `GetValue` (add `SetValue`, `InsertRecord`, `AppendRecord`,
`DeleteRecord` for editing) in a `TcxCustomDataSource` descendant and assign it to a non-DB View.
Record handles are `0..GetRecordCount-1` regardless of sorting/filtering; `GetDefaultItemID(index)`
returns a stable column ID (creation order). Call `DataChanged` after the underlying data changes.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCustomData, cxDataStorage;

type
  TListDataSource = class(TcxCustomDataSource)
  protected
    function GetRecordCount: Integer; override;
    function GetValue(ARecordHandle: TcxDataRecordHandle;
      AItemHandle: TcxDataItemHandle): Variant; override;
  public
    Items: TStrings;
  end;

function TListDataSource.GetRecordCount: Integer;
begin
  Result := Items.Count;
end;

function TListDataSource.GetValue(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle): Variant;
begin
  case GetDefaultItemID(Integer(AItemHandle)) of
    0: Result := Integer(ARecordHandle);       // First created column
    1: Result := Items[Integer(ARecordHandle)]; // Second created column
  end;
end;

// Create columns (CreateColumn + DataBinding.ValueTypeClass := TcxIntegerValueType / TcxStringValueType),
// then: tvList.DataController.CustomDataSource := FListDataSource;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxCustomData.hpp"
#include "cxDataStorage.hpp"
#pragma link "cxCustomData"
#pragma link "cxDataStorage"

class TListDataSource : public TcxCustomDataSource {
protected:
  virtual int __fastcall GetRecordCount();
  virtual Variant __fastcall GetValue(TcxDataRecordHandle ARecordHandle,
    TcxDataItemHandle AItemHandle);
public:
  TStrings *Items;
};

int __fastcall TListDataSource::GetRecordCount() { return Items->Count; }

Variant __fastcall TListDataSource::GetValue(TcxDataRecordHandle ARecordHandle,
  TcxDataItemHandle AItemHandle)
{
  int ARecord = (int)(NativeInt)ARecordHandle;
  switch (GetDefaultItemID((int)(NativeInt)AItemHandle)) {
    case 0: return Variant(ARecord);
    case 1: return Variant(Items->Strings[ARecord]);
  }
  return Variant();
}
// tvList->DataController->CustomDataSource = FListDataSource;
```

***

Map an item handle to a column without relying on creation order: `TcxGridTableView(View).Columns[Integer(AItemHandle)].DataBinding.Item.ID`
(or `.Index`). Override `GetDisplayText(ARecordHandle, AItemHandle): string` to format values (for example,
file sizes) while `GetValue` keeps the sortable raw value; override `SetValue` to accept edits. After the source's
data changes, call `DataChanged`; then locate a record with `DataController.FindRecordIndexByText(AStartRecordIndex,
AItemIndex, AText, APartialCompare, ACircular, AForward)` and convert it with
`DataController.GetRowIndexByRecordIndex(ARecordIndex, False)` before setting `Controller.FocusedRowIndex`. Free a
provider the form owns in `OnDestroy` after `DataController.CustomDataSource := nil`.

For custom column IDs, set `DataBinding.Data` per column and override `GetDefaultItemID`. Override
`IsMultiThreadingSupported` to return `True` for a thread-safe source. Master-detail: give the detail
View its own source whose `GetRecordCount`/`GetValue` use `DataController.GetMasterRecordIndex`.

## Unbound

No data source: set each column's `DataBinding.ValueTypeClass` (classes in unit **`cxDataStorage`**:
`TcxStringValueType`, `TcxIntegerValueType`, `TcxFloatValueType`, `TcxCurrencyValueType`,
`TcxBooleanValueType`, `TcxDateTimeValueType`, ...) or `ValueType` string, then `RecordCount` and
`Values[recordIndex, itemIndex]`. User edits are reported through `DataController.OnDataChanged`. Card
and Chart Views cannot be **master** Views in unbound master-detail.

### Single View

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxDataStorage;

tvPlanetsPERIOD.DataBinding.ValueTypeClass := TcxFloatValueType;
tvPlanetsDISTANCE.DataBinding.ValueTypeClass := TcxIntegerValueType;
tvPlanetsNAME.DataBinding.ValueTypeClass := TcxStringValueType;

tvPlanets.DataController.RecordCount := 2;
with tvPlanets.DataController do
begin
  BeginUpdate;
  try
    Values[0, tvPlanetsPERIOD.Index] := 87.97;
    Values[0, tvPlanetsDISTANCE.Index] := 57910;
    Values[0, tvPlanetsNAME.Index] := 'Mercury';
    Values[1, tvPlanetsPERIOD.Index] := 365.26;
    Values[1, tvPlanetsDISTANCE.Index] := 149600;
    Values[1, tvPlanetsNAME.Index] := 'Earth';
  finally
    EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
tvPlanetsPERIOD->DataBinding->ValueTypeClass = __classid(TcxFloatValueType);
tvPlanetsDISTANCE->DataBinding->ValueTypeClass = __classid(TcxIntegerValueType);
tvPlanetsNAME->DataBinding->ValueTypeClass = __classid(TcxStringValueType);

tvPlanets->DataController->RecordCount = 2;
TcxCustomDataController *dc = tvPlanets->DataController;
dc->BeginUpdate();
try {
  dc->Values[0][tvPlanetsPERIOD->Index] = 87.97;
  dc->Values[0][tvPlanetsDISTANCE->Index] = 57910;
  dc->Values[0][tvPlanetsNAME->Index] = "Mercury";
  dc->Values[1][tvPlanetsPERIOD->Index] = 365.26;
  dc->Values[1][tvPlanetsDISTANCE->Index] = 149600;
  dc->Values[1][tvPlanetsNAME->Index] = "Earth";
}
__finally { dc->EndUpdate(); }
```

***

### Master-Detail

Build the grid and level structure in code, create columns with an explicit `ValueTypeClass`, then
populate each master record's detail data controller through `GetDetailDataController`:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.CreateGrid;
begin
  FGrid := TcxGrid.Create(Self);
  with FGrid do
  begin
    FMasterTableView := CreateView(TcxGridTableView) as TcxGridTableView;
    Levels.Add.GridView := FMasterTableView;
    FDetailTableView := CreateView(TcxGridTableView) as TcxGridTableView;
    Levels[0].Add.GridView := FDetailTableView;
    Align := alClient;
    Parent := Self;
  end;
end;

// Column creation:
with FMasterTableView.CreateColumn do
begin
  Caption := 'Planet';
  Name := 'mtPlanet';
  DataBinding.ValueTypeClass := TcxStringValueType;
  Width := 90;
end;

procedure TForm1.FillDetailView;
var
  I: Integer;
  ADetDataController: TcxCustomDataController;
begin
  with FMasterTableView.DataController do
  begin
    BeginUpdate;
    try
      for I := 0 to RecordCount - 1 do
      begin
        ADetDataController := GetDetailDataController(I, 0); // 0 = relation/detail-level index
        with ADetDataController do
        begin
          BeginUpdate;
          try
            RecordCount := 2;
            Values[0, 0] := 'Io';
            Values[1, 0] := 'Europa';
          finally
            EndUpdate;
          end;
        end;
      end;
    finally
      EndUpdate;
    end;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGrid.hpp"
#include "cxGridLevel.hpp"
#include "cxGridTableView.hpp"
#include "cxDataStorage.hpp"
#pragma link "cxGrid"
#pragma link "cxGridLevel"
#pragma link "cxGridTableView"
#pragma link "cxDataStorage"

void TForm1::CreateGrid() {
  FGrid = new TcxGrid(this);
  FMasterTableView = (TcxGridTableView*)
    FGrid->CreateView(__classid(TcxGridTableView));
  FGrid->Levels->Add()->GridView = FMasterTableView;
  FDetailTableView = (TcxGridTableView*)
    FGrid->CreateView(__classid(TcxGridTableView));
  FGrid->Levels->Items[0]->Add()->GridView = FDetailTableView;
  FGrid->Align = alClient;
  FGrid->Parent = this;
}

// Column creation:
TcxGridColumn * AColumn;
AColumn = FMasterTableView->CreateColumn();
AColumn->DataBinding->ValueTypeClass =
  __classid(TcxStringValueType);
AColumn->Caption = "Planet";
AColumn->Name = "mtPlanet";
AColumn->Width = 90;

void TForm1::FillDetailView() {
  TcxCustomDataController * AMasterDataController =    FMasterTableView->DataController;
  AMasterDataController->BeginUpdate();
  try {
    for(int I = 0; I < AMasterDataController->RecordCount; I++) {
      TcxCustomDataController * ADetailDataController =        AMasterDataController->GetDetailDataController(I, 0);
      ADetailDataController->BeginUpdate();
      try {
        ADetailDataController->RecordCount = 2;
        ADetailDataController->Values[0][0] = "Io";
        ADetailDataController->Values[1][0] = "Europa";
      } __finally {
        ADetailDataController->EndUpdate();
      }
    }
  } __finally {
    AMasterDataController->EndUpdate();
  }
}
```

***

`GetDetailDataController(ARecordIndex, ARelationIndex)` (on `TcxCustomDataController`, unit
`cxCustomData`) returns a clone of the detail data controller for a specific record in the master
controller. `ARecordIndex` is the master record's natural (unsorted) index; `ARelationIndex` is the
zero-based index of the master-detail relationship (which child level, if there are several).
