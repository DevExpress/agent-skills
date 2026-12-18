# Master-Detail and Levels — DevExpress ExpressQuantumGrid (VCL)

A master-detail hierarchy = nested `TcxGridLevel`s (each with a View) + key fields on the **detail
View's `DataController`**. Base classes used below: `TcxCustomGridTableView`, `TcxCustomGridRecord`
(unit `cxGridCustomTableView`), `TcxCustomGridView` (`cxGridCustomView`), `TcxGridMasterDataRow`
(`cxGridTableView`).

## When You Need This

- Levels, key fields, master-detail `.dfm`, detail and root tabs, the detail View, expanding rows

## TcxGridLevel and GridView

`TcxGridLevel` (unit `cxGridLevel`) has no "relation" property; `Add` creates a child (detail) level.
Root levels: `Grid.Levels`; `Grid.ActiveLevel` switches root tabs (`OnActiveTabChanged`).

| Member | Description |
|---|---|
| `Add` | Adds a new child (detail) level; returns the new `TcxGridLevel` |
| `GridView` | The View shown by this level (read/write) |
| `Items` / `Count` / `VisibleItems` / `VisibleCount` | Child-level collection accessors |
| `Caption` | Tab caption text |
| `MaxDetailHeight` | Caps the height of the detail View(s) under this level (`0` = unrestricted) |
| `Options.DetailTabsPosition` (or `TcxCustomGrid.RootLevelOptions.DetailTabsPosition` for root tabs) | Whether/where sibling-level tabs are shown (`dtpNone`/`dtpTop`/etc.) |

Data-linking members live on `TcxDBDataController` (unit `cxDBData`, the ancestor of
`TcxGridDBDataController`):

| Member | Description |
|---|---|
| `DataSource` | The `TDataSource` this View is bound to |
| `MasterKeyFieldNames` | Field(s) in the **master** dataset |
| `DetailKeyFieldNames` | Field(s) in the **current (detail)** dataset that correspond to `MasterKeyFieldNames` |
| `KeyFieldNames` | Field(s) that uniquely identify each detail record (needed for edit/navigate/delete) |

## Building the Level Structure in Code

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ARootLevel, AChildLevel: TcxGridLevel;
begin
  ARootLevel := cxGrid1.Levels.Add;        // Root level
  AChildLevel := ARootLevel.Add;           // Child (detail) level under it

  // Create and assign a View to the child level
  AChildLevel.GridView := TcxGridDBTableView(cxGrid1.CreateView(TcxGridDBTableView));
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxGridLevel *ARootLevel = cxGrid1->Levels->Add();       // Root level
TcxGridLevel *AChildLevel = ARootLevel->Add();           // Child (detail) level under it

// Create and assign a View to the child level
AChildLevel->GridView = (TcxGridDBTableView *)cxGrid1->CreateView(__classid(TcxGridDBTableView));
```

***

## Setting Up the Master-Detail Relationship

Bind the detail View to its own dataset (`DataController.DataSource`), set the key fields on the
**detail** View's `DataController`, and sort/index the **detail dataset** (not the `TDataSource`) on
the detail key (not needed for parameterized queries):

# [Delphi](#tab/tabid-delphi)
```delphi
tvFilmsPersonsStaff.DataController.KeyFieldNames := 'ID';        // Needed to edit/navigate/delete details
tvFilmsPersonsStaff.DataController.MasterKeyFieldNames := 'ID';  // Field of the master dataset
tvFilmsPersonsStaff.DataController.DetailKeyFieldNames := 'FILMID';
tblFilmsPersonsStaff.IndexFieldNames := 'FILMID';  // TTable/TFDTable/TFDQuery etc.
// Tabs for sibling levels: root level tabs and the child tabs of lvFilms
cxGrid1.RootLevelOptions.DetailTabsPosition := dtpTop;
lvFilms.Options.DetailTabsPosition := dtpTop;
lvFilms.Caption := 'Films';
lvFilms.MaxDetailHeight := 200;
```

# [C++](#tab/tabid-cpp)
```cpp
tvFilmsPersonsStaff->DataController->KeyFieldNames = "ID";
tvFilmsPersonsStaff->DataController->MasterKeyFieldNames = "ID";
tvFilmsPersonsStaff->DataController->DetailKeyFieldNames = "FILMID";
tblFilmsPersonsStaff->IndexFieldNames = "FILMID";
cxGrid1->RootLevelOptions->DetailTabsPosition = dtpTop;
lvFilms->Options->DetailTabsPosition = dtpTop;
lvFilms->Caption = "Films";
lvFilms->MaxDetailHeight = 200;
```

***

Multiple key fields are separated by semicolons. Independent tables can sit side by side as several
root levels (switched through root tabs). `DetailTabsPosition`: `dtpNone`/`dtpTop`/`dtpLeft`.

> Master-detail is **not supported in Server Mode** ([data-binding-modes.md](data-binding-modes.md#server-mode)).

### Master-Detail in the `.dfm` (verified)

All three Views are direct children of the grid; the detail levels nest inside the master level; key fields go on
each **detail** View. Two sibling details (Table and Card) under one master get tabs through the master level's
`Options.DetailTabsPosition`:

```dfm
  object cxGrid1: TcxGrid
    object tvCustomers: TcxGridDBTableView
      DataController.DataSource = dsCustomers
      DataController.KeyFieldNames = 'ID'
      DataController.OnDetailExpanded = tvCustomersDataControllerDetailExpanded
      object tvCustomersName: TcxGridDBColumn
        DataBinding.FieldName = 'Name'
      end
    end
    object tvOrders: TcxGridDBTableView
      DataController.DataSource = dsOrders
      DataController.DetailKeyFieldNames = 'CustomerID'
      DataController.KeyFieldNames = 'OrderID'
      DataController.MasterKeyFieldNames = 'ID'
      object tvOrdersProduct: TcxGridDBColumn
        DataBinding.FieldName = 'Product'
      end
    end
    object cvOrders: TcxGridDBCardView
      DataController.DataSource = dsOrders
      DataController.DetailKeyFieldNames = 'CustomerID'
      DataController.KeyFieldNames = 'OrderID'
      DataController.MasterKeyFieldNames = 'ID'
      object cvOrdersProduct: TcxGridDBCardViewRow
        DataBinding.FieldName = 'Product'
        Position.BeginsLayer = True
      end
    end
    object lvCustomers: TcxGridLevel
      GridView = tvCustomers
      MaxDetailHeight = 200
      Options.DetailTabsPosition = dtpTop
      object lvOrdersTable: TcxGridLevel
        Caption = 'Orders'
        GridView = tvOrders
      end
      object lvOrdersCards: TcxGridLevel
        Caption = 'Order cards'
        GridView = cvOrders
      end
    end
  end
```

A Chart View can be a detail too (`TcxGridDBChartView` with the same three key-field lines). Expand every detail's
groups when a master row opens — `DataController.OnDetailExpanded(ADataController: TcxCustomDataController;
ARecordIndex: Integer)`: `tvCustomers.DataController.GetDetailDataController(ARecordIndex, 0).Groups.FullExpand`.
Hide all details at run time with `lvOrdersTable.Visible := False` (collapse first:
`tvCustomers.ViewData.Collapse(True)`).

## Getting the Detail View at Runtime

Use `TcxGridMasterDataRow` (unit `cxGridTableView`; there is no `GetDetailGrid` method):

| Member | Description |
|---|---|
| `ActiveDetailGridView` | The active detail View for this master row (read-only) |
| `ActiveDetailGridViewExists` | Whether an active detail View exists for the row |
| `ActiveDetailIndex` | Index of the active detail level/View; assign to switch which sibling detail is shown |
| `ActiveDetailLevel` | The `TcxGridLevel` owning the active detail; assign a sibling level to switch tabs (`AMasterRow.ActiveDetailLevel := lvOrdersCards`, after `Expand(False)`) |
| `DetailGridViews[Index]` | Any of the master row's detail Views, indexed by grid level index |
| `DetailGridViewCount` | Number of detail Views (equals the level's `Count`) |
| `Expand(ARecurse)` (inherited from `TcxCustomGridRecord`) | Must be called before `ActiveDetailGridView` is populated — it creates the detail clone if it does not exist yet |

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ARecord: TcxCustomGridRecord;
  ADetailView: TcxCustomGridView;
begin
  ADetailView := nil;
  ARecord := TcxGridTableView(Grid.FocusedView).Controller.FocusedRecord;
  if ARecord is TcxGridMasterDataRow then
    with TcxGridMasterDataRow(ARecord) do
    begin
      Expand(False);
      ADetailView := ActiveDetailGridView;
    end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxCustomGridRecord *ARecord;
TcxCustomGridView *ADetailView = NULL;
TcxGridMasterDataRow *AMasterRow;
ARecord = ((TcxGridTableView*)Grid->FocusedView)->Controller->FocusedRecord;
if (AMasterRow = dynamic_cast<TcxGridMasterDataRow*>(ARecord))
{
  AMasterRow->Expand(false);
  ADetailView = AMasterRow->ActiveDetailGridView;
}
```

***

### Switch between sibling details

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ToggleActiveDetail;
  function NextVisibleLevelIndex(ADetailLevel: TcxGridLevel): Integer;
  begin
    Result := 0;
    with ADetailLevel do
      if (Parent.VisibleCount > 1) and (VisibleIndex < Parent.VisibleCount - 1) then
        Result := Parent.VisibleItems[VisibleIndex + 1].Index;
  end;
var
  AView: TcxCustomGridTableView;
  ARecord: TcxCustomGridRecord;
begin
  AView := TcxCustomGridTableView(Grid.FocusedView);
  ARecord := AView.Controller.FocusedRecord;
  if ARecord is TcxGridMasterDataRow then
    with TcxGridMasterDataRow(ARecord) do
    begin
      Expand(False);
      ActiveDetailIndex := NextVisibleLevelIndex(ActiveDetailLevel);
    end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
int NextVisibleLevelIndex(TcxGridLevel * ADetailLevel) {
  int AIndex = 0;
  if (ADetailLevel) {
    TcxGridLevel * AParent = ADetailLevel->Parent;
    if (AParent->VisibleCount > 1  &&
      ADetailLevel->VisibleIndex < AParent->VisibleCount - 1)
      AIndex = AParent->VisibleItems[ADetailLevel->VisibleIndex + 1]->Index;
  }
  return AIndex;
}
void __fastcall TForm1::ToggleActiveDetail() {
  TcxCustomGridTableView * AView =
    (TcxCustomGridTableView*)Grid->FocusedView;
  TcxCustomGridRecord * ARecord = AView->Controller->FocusedRecord;
  TcxGridMasterDataRow * AMasterRow;
  if (AMasterRow = dynamic_cast<TcxGridMasterDataRow*>(ARecord)) {
    AMasterRow->Expand(false);
    AMasterRow->ActiveDetailIndex =
      NextVisibleLevelIndex(AMasterRow->ActiveDetailLevel);
  }
}
```

***

## Detail View Events and the Master Row

Every expanded master row shows its own **clone** of the detail (pattern) View, and the pattern's event handlers fire
on the clones: `Sender` is the clone, never the pattern component (`Sender <> tvSettlements`; compare
`Sender.PatternGridView = tvSettlements`, or `Sender.IsDetail`). `Sender.MasterGridRecord` is the master row that owns
the clone (verified). Show the focused settlement with its state:

# [Delphi](#tab/tabid-delphi)
```delphi
// .dfm, detail View block: OnFocusedRecordChanged = tvSettlementsFocusedRecordChanged
procedure TForm1.tvSettlementsFocusedRecordChanged(Sender: TcxCustomGridTableView;
  APrevFocusedRecord, AFocusedRecord: TcxCustomGridRecord; ANewItemRecordFocusingChanged: Boolean);
begin
  if (AFocusedRecord <> nil) and AFocusedRecord.IsData then
    Panel1.Caption := VarToStr(AFocusedRecord.Values[tvSettlementsName.Index]) + ', ' +
      VarToStr(Sender.MasterGridRecord.Values[tvStatesName.Index]);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvSettlementsFocusedRecordChanged(TcxCustomGridTableView *Sender,
  TcxCustomGridRecord *APrevFocusedRecord, TcxCustomGridRecord *AFocusedRecord,
  bool ANewItemRecordFocusingChanged)
{
  if (AFocusedRecord && AFocusedRecord->IsData)
    Panel1->Caption = VarToStr(AFocusedRecord->Values[tvSettlementsName->Index]) + ", " +
      VarToStr(Sender->MasterGridRecord->Values[tvStatesName->Index]);
}
```

***

Item indexes (`tvSettlementsName.Index`) are the same in the pattern and its clones. A clone's own items:
`Sender.Items[I]`, or `TcxGridDBTableView(Sender).GetColumnByFieldName('Name')`. When focus moves between the master
and a detail, the grid's `OnFocusedViewChanged(Sender: TcxCustomGrid; APrevFocusedView, AFocusedView: TcxCustomGridView)`
fires. `cxGrid1.FocusedView` is the focused clone. Totals of a detail per master row: [summaries-custom-and-detail.md](summaries-custom-and-detail.md#footers-in-detail-views).

## Empty Details: Expand Buttons and Expanding

`OptionsView.ExpandButtonsForEmptyDetails = False` on the **master** View (Table/Banded; default `True`) hides the
expand button of master rows that have no detail records. Veto expanding in
`DataController.OnDetailExpanding(ADataController: TcxCustomDataController; ARecordIndex: Integer; var AAllow:
Boolean)`. A DB master View decides "has detail records" itself. Override that with
`DataController.OnDetailHasChildren` (signature in [events.md](events.md#data-controller-events-datacontrolleronxxx---line-in-the-view-block)),
for example, when the detail dataset is a parameterized query.

## Expanding, Collapsing, and Walking the Hierarchy

| Call | Effect |
|---|---|
| `View.ViewData.Records[I].Expanded := True` | Expands one group/master row (no-op for data rows) |
| `Record.Expand(ARecurse)` / `Collapse(ARecurse)` | Group row: `True` also expands nested group rows. Master row: `True` also expands master rows inside its details at all nesting levels. Card: `ARecurse` ignored |
| `View.ViewData.Expand(ARecurse)` / `Collapse(ARecurse)` | All group/master rows of the View; `ARecurse = True` also affects detail Views |
| `Record.ParentRecord` + `Focused := True` | Move focus up to the owning master/group row |
| `Record.Expand(False)` then `GetFirstFocusableChild` (master row) or `ViewData.Records[Record.Index + 1]` (group row) | Move focus down into the first child |

`ViewData.Records` covers only rows visible or reachable by scrolling (not rows inside collapsed
groups). Other runtime notes:

- Pattern vs. clone Views (`Clones`, `Synchronization`, `OnGetGridView`): see
  [views-overview.md](views-overview.md#pattern-and-clone-views).
- `DataController.ClearDetails` destroys open detail clones and recreates them from the pattern View.
- Grid Mode master-detail requires Grid Mode on both master and detail Views
  ([data-binding-modes.md](data-binding-modes.md#bound)).
