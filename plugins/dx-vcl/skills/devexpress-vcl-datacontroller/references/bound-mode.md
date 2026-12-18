# Bound Mode

A `TcxDBDataController` (unit `cxDBData`) links a container's DB view to a `TDataSet` through a
`TDataSource` and keeps its cache synchronized with the dataset. It provides no API to change field
values: edit through the dataset (`DataSet.Edit`/`FieldValues`/`Post`) or delayed updates.
`FocusedRecordIndex` follows the active dataset record while synchronization is on
(`DataModeController.SyncMode`, default `True`).

| Member | Notes |
|---|---|
| `DataSource` | The `TDataSource`; `DataSet` gives the linked dataset |
| `KeyFieldNames` | `;`-separated key field(s); required by `GetRecordId`, `LocateByKey` |
| `MasterKeyFieldNames` / `DetailKeyFieldNames` | Set on the **detail** data controller (master / detail dataset fields) |
| `GetRecordId(ARecordIndex): Variant` | Key value of a record |
| `LocateByKey(const AKeyFieldValues: Variant): Boolean` | Focus a record by key |
| `BeginLocate` / `EndLocate` | Wrap `DataSet.Locate` to avoid a full reload |
| `GetSelectedBookmark(Index): TcxBookmark` | Grid mode: bookmark of a selected record (`TBookmark`) |
| `DataModeController.GridMode` | Default `False`; buffers only part of the dataset; grouping disables it and loads all records |
| `DataModeController.GridModeBufferCount` | Records buffered in grid mode |
| `DataModeController.DetailInSQLMode` | Default `False`; set `True` when the detail dataset is a parameterized query |
| `DataModeController.OnDetailFirst` / `OnDetailIsCurrentQuery` | Reopen a parameterized detail query only when needed |
| `Filter: TcxDBDataFilterCriteria` | See [filtering.md](filtering.md) |

## When You Need This

- `TDataSource` binding
- Master-detail key fields
- Changing selected records (`GetRecordId`)
- `LocateByKey`
- Grid mode
- Parameterized detail queries

## Bind and Set Up Master-Detail Keys

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxDBData;
// ...
tvFilms.DataController.DataSource := dsFilms;
tvStaff.DataController.DataSource := dsStaff;          // detail view
tvStaff.DataController.MasterKeyFieldNames := 'ID';    // field in the master dataset
tvStaff.DataController.DetailKeyFieldNames := 'FILMID';// field in the detail dataset
tvStaff.DataController.KeyFieldNames := 'ID';          // unique key of detail records
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxDBData.hpp"
// ...
tvFilms->DataController->DataSource = dsFilms;
tvStaff->DataController->DataSource = dsStaff;
tvStaff->DataController->MasterKeyFieldNames = "ID";
tvStaff->DataController->DetailKeyFieldNames = "FILMID";
tvStaff->DataController->KeyFieldNames = "ID";
```

***

Unless the detail dataset is a parameterized query, sort it by the `DetailKeyFieldNames` fields,
or some detail records are not found: expanding a master row shows only its first detail record.
Link several fields with `;`. The sort property depends on the dataset class:

| Detail dataset | Sort by the detail key |
|---|---|
| `TdxMemData` (unit `dxmdaset`) | `SortedFields := 'FILMID'`; in the `.dfm`: `SortedFields = 'FILMID'`. It has no `IndexFieldNames`, and an item in `Indexes` alone does not sort |
| `TFDQuery`, `TFDMemTable`, `TClientDataSet`, `TADOQuery` | `IndexFieldNames := 'FILMID'` |

Set it in the `.dfm` or before the records are loaded. Reordering the rows you add by hand is not a
fix, because real data arrives in any order. In ExpressQuantumGrid the detail View sits on a child level:
`cxGrid1Level1.Add` returns a new `TcxGridLevel` (unit `cxGridLevel`) whose `GridView` you assign
(`cxGrid1.CreateView(TcxGridDBTableView)` creates a View in code).

## Change Selected Records (Delayed Updates)

Editing the active record directly can hide/move it (filter/sort) and clears the selection. Instead,
collect key values (`KeyFieldNames` must be set), update via SQL, then call `DataSet.Refresh`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.AddKeyFieldValueToList(ARowIndex: Integer; ARowInfo: TcxRowInfo);
begin
  if ARowInfo.Level = FDataController.Groups.GroupingItemCount then // data row
    FKeyFieldList.Add(Pointer(Integer(FDataController.GetRecordId(ARowInfo.RecordIndex))));
end;

procedure TForm1.Button1Click(Sender: TObject);
var
  I: Integer;
begin
  FKeyFieldList := TList.Create;
  try
    FDataController := tvOrders.DataController;
    FDataController.ForEachRow(True, AddKeyFieldValueToList);
    UpdateQuery.SQL.Text := 'UPDATE Orders SET SaleDate = :SaleDate WHERE OrderNo = :OrderNo';
    UpdateQuery.ParamByName('SaleDate').Value := Now;
    for I := 0 to FKeyFieldList.Count - 1 do
    begin
      UpdateQuery.ParamByName('OrderNo').Value := Integer(FKeyFieldList[I]);
      UpdateQuery.ExecSQL;
    end;
  finally
    FKeyFieldList.Free;
    tvOrders.DataController.DataSet.Refresh;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::AddKeyFieldValueToList(int ARowIndex, const TcxRowInfo &ARowInfo)
{
  if (ARowInfo.Level == FDataController->Groups->GroupingItemCount) // data row
    FKeyFieldList->Add((void*)(NativeInt)(int)FDataController->GetRecordId(ARowInfo.RecordIndex));
}

void __fastcall TForm1::Button1Click(TObject *Sender)
{
  FKeyFieldList = new TList();
  try {
    FDataController = tvOrders->DataController;
    FDataController->ForEachRow(true, AddKeyFieldValueToList);
    UpdateQuery->SQL->Text = "UPDATE Orders SET SaleDate = :SaleDate WHERE OrderNo = :OrderNo";
    UpdateQuery->ParamByName("SaleDate")->Value = Now();
    for (int i = 0; i < FKeyFieldList->Count; i++) {
      UpdateQuery->ParamByName("OrderNo")->Value = (int)(NativeInt)FKeyFieldList->Items[i];
      UpdateQuery->ExecSQL();
    }
  } __finally {
    delete FKeyFieldList;
    tvOrders->DataController->DataSet->Refresh();
  }
}
```

***

`FKeyFieldList: TList` and `FDataController: TcxDBDataController` are form fields; `UpdateQuery`
is any query component with `ParamByName`/`ExecSQL`.

## Locate Without a Full Reload

# [Delphi](#tab/tabid-delphi)
```delphi
with tvEmployee.DataController do
begin
  BeginLocate;
  try
    DataSet.Locate('EmpNo', 71, []);
  finally
    EndLocate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDBDataController *dc = tvEmployee->DataController;
dc->BeginLocate();
try {
  dc->DataSet->Locate("EmpNo", 71, TLocateOptions());
} __finally {
  dc->EndLocate();
}
```

***

## Selected Records in Grid Mode

# [Delphi](#tab/tabid-delphi)
```delphi
with tvUsers.DataController do
begin
  if not IsGridMode then Exit;
  BeginUpdate;
  try
    for I := 0 to GetSelectedCount - 1 do
    begin
      DataSet.Bookmark := GetSelectedBookmark(I);
      SendEmail(DataSet.FieldValues['EMail']); // your routine
    end;
  finally
    EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDBDataController *dc = tvUsers->DataController;
if (!dc->IsGridMode()) return;
dc->BeginUpdate();
try {
  for (int i = 0; i < dc->GetSelectedCount(); i++) {
    dc->DataSet->Bookmark = dc->GetSelectedBookmark(i);
    SendEmail(dc->DataSet->FieldValues["EMail"]);
  }
} __finally {
  dc->EndUpdate();
}
```

***

## Parameterized Detail Queries

With `DataModeController.DetailInSQLMode := True`, handle `OnDetailFirst` (reopen with the new
parameter, set `AReopened := True`) and `OnDetailIsCurrentQuery` (return `True` when the query
already holds the requested key, so it is not reopened). The sample uses a FireDAC `TFDQuery`; any
parameterized query works the same way.

# [Delphi](#tab/tabid-delphi)
```delphi
uses FireDAC.Comp.Client; // TFDQuery

procedure TForm1.DBTableView1DataControllerDataModeControllerDetailFirst(
  Sender: TcxDBDataModeController; ADataSet: TDataSet;
  const AMasterDetailKeyFieldNames: string;
  const AMasterDetailKeyValues: Variant; var AReopened: Boolean);
begin
  with ADataSet as TFDQuery do
  begin
    if ParamByName('CustNo').Value = AMasterDetailKeyValues then
    begin
      First;
      Exit;
    end;
    DisableControls;
    try
      Active := False;
      ParamByName(AMasterDetailKeyFieldNames).Value := AMasterDetailKeyValues;
      Active := True;
    finally
      EnableControls;
    end;
    AReopened := True;
  end;
end;

function TForm1.DBTableView1DataControllerDataModeControllerDetailIsCurrentQuery(
  Sender: TcxDBDataModeController; ADataSet: TDataSet;
  const AMasterDetailKeyFieldNames: string;
  const AMasterDetailKeyValues: Variant): Boolean;
begin
  Result := (ADataSet as TFDQuery).ParamByName('CustNo').Value = AMasterDetailKeyValues;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include <FireDAC.Comp.Client.hpp> // TFDQuery

void __fastcall TForm1::DBTableView1DataControllerDataModeControllerDetailFirst(
  TcxDBDataModeController *Sender, TDataSet *ADataSet,
  const String AMasterDetailKeyFieldNames,
  const Variant &AMasterDetailKeyValues, bool &AReopened)
{
  TFDQuery *query = (TFDQuery *)ADataSet;
  if (query->ParamByName("CustNo")->Value == AMasterDetailKeyValues) {
    query->First();
    return;
  }
  query->DisableControls();
  try {
    query->Active = false;
    query->ParamByName(AMasterDetailKeyFieldNames)->Value = AMasterDetailKeyValues;
    query->Active = true;
  } __finally {
    query->EnableControls();
  }
  AReopened = true;
}

bool __fastcall TForm1::DBTableView1DataControllerDataModeControllerDetailIsCurrentQuery(
  TcxDBDataModeController *Sender, TDataSet *ADataSet,
  const String AMasterDetailKeyFieldNames, const Variant &AMasterDetailKeyValues)
{
  return ((TFDQuery *)ADataSet)->ParamByName("CustNo")->Value == AMasterDetailKeyValues;
}
```

***

## Troubleshooting

- **`GetRecordId`/`LocateByKey` wrong or failing**: `KeyFieldNames` unset or not unique.
- **Grouping turns off grid mode**: expected.
- **Detail query reopens on every master move**: implement `OnDetailIsCurrentQuery`.
