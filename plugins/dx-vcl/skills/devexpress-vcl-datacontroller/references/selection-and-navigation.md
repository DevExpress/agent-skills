# Selection & Row Navigation

All members below belong to `TcxCustomDataController` (unit `cxCustomData`).

| Member | Notes |
|---|---|
| `GetSelectedCount`, `GetSelectedRowIndex(Index)` | Selected rows (data **and** group rows), by row index |
| `GetRowInfo(ARowIndex): TcxRowInfo` | Record: `RecordIndex`, `RowIndex`, `Level`, `GroupIndex`, `DataRowIndex`, `Expanded`. For a group row, `RecordIndex` is a record of that group; `GroupIndex` is not a data group index — use `Groups.DataGroupIndexByRowIndex[ARowIndex]` ([summaries-and-grouping.md](summaries-and-grouping.md)) |
| `RowCount` | Visible rows only. Groups start collapsed: after grouping, only group rows count until `Groups.FullExpand` |
| `ForEachRow(ASelectedRows, AProc)` | Calls `AProc: procedure(ARowIndex: Integer; ARowInfo: TcxRowInfo) of object` for selected (`True`) or all rows; works in every mode, including grid mode |
| `FilteredRecordCount`, `FilteredRecordIndex[Index]` | Records that pass the active filter |
| `FocusedRecordIndex` (r/w) | In bound mode, moves the dataset cursor |
| `BeginUpdate` / `EndUpdate` | Wrap loops that change data or focus |

A row is a data row when `ARowInfo.Level = Groups.GroupingItemCount` (lower = group row).
In unbound/provider mode change values through `Values[RecordIndex, ItemIndex]`; in bound mode see
[bound-mode.md](bound-mode.md#change-selected-records-delayed-updates).

## When You Need This

- Change selected rows (`ForEachRow`, `GetSelectedRowIndex`), data vs. group rows, filtered records, `BeginUpdate`, `FindRecordIndexByText`, Find Panel

## Change Selected Rows — Loop (Unbound/Provider)

# [Delphi](#tab/tabid-delphi)
```delphi
var
  I: Integer;
  ARowInfo: TcxRowInfo;
begin
  with tvOrders.DataController do
  begin
    BeginUpdate;
    try
      for I := 0 to GetSelectedCount - 1 do
      begin
        ARowInfo := GetRowInfo(GetSelectedRowIndex(I));
        if ARowInfo.Level = Groups.GroupingItemCount then // skip group rows
          Values[ARowInfo.RecordIndex, tvOrdersSaleDate.Index] := Now;
      end;
    finally
      EndUpdate;
    end;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxCustomDataController *dc = tvOrders->DataController;
dc->BeginUpdate();
try {
  for (int i = 0; i < dc->GetSelectedCount(); i++) {
    TcxRowInfo ARowInfo = dc->GetRowInfo(dc->GetSelectedRowIndex(i));
    if (ARowInfo.Level == dc->Groups->GroupingItemCount) // skip group rows
      dc->Values[ARowInfo.RecordIndex][tvOrdersSaleDate->Index] = Now();
  }
} __finally {
  dc->EndUpdate();
}
```

***

## Change Selected Rows — `ForEachRow` Callback

`AProc` must be a method (`of object`), not an anonymous method.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.SetSaleDate(ARowIndex: Integer; ARowInfo: TcxRowInfo);
begin
  with tvOrders.DataController do
    if ARowInfo.Level = Groups.GroupingItemCount then
      Values[ARowInfo.RecordIndex, tvOrdersSaleDate.Index] := Now;
end;

// caller
tvOrders.DataController.BeginUpdate;
try
  tvOrders.DataController.ForEachRow(True, SetSaleDate);
finally
  tvOrders.DataController.EndUpdate;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::SetSaleDate(int ARowIndex, const TcxRowInfo &ARowInfo)
{
  TcxCustomDataController *dc = tvOrders->DataController;
  if (ARowInfo.Level == dc->Groups->GroupingItemCount)
    dc->Values[ARowInfo.RecordIndex][tvOrdersSaleDate->Index] = Now();
}

// caller
TcxCustomDataController *dc = tvOrders->DataController;
dc->BeginUpdate();
try {
  dc->ForEachRow(true, SetSaleDate);
} __finally {
  dc->EndUpdate();
}
```

***

## Iterate Filtered Records (Bound Mode)

Filter, then focus each filtered record to read its dataset fields (or collect keys for
`LocateByKey`/`DataSet.Locate` later).

# [Delphi](#tab/tabid-delphi)
```delphi
with tvUsers.DataController do
begin
  Filter.Clear;
  Filter.Root.AddItem(tvUsersCITY, foEqual, 'Los Angeles', 'Los Angeles');
  Filter.Active := True;
  BeginUpdate;
  try
    for I := 0 to FilteredRecordCount - 1 do
    begin
      FocusedRecordIndex := FilteredRecordIndex[I];
      AKeyList.Add(Pointer(Integer(DataSet.FieldValues['ID'])));
    end;
  finally
    EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDBDataController *dc = tvUsers->DataController;
dc->Filter->Clear();
dc->Filter->Root->AddItem(tvUsersCITY, foEqual, "Los Angeles", "Los Angeles");
dc->Filter->Active = true;
dc->BeginUpdate();
try {
  for (int i = 0; i < dc->FilteredRecordCount; i++) {
    dc->FocusedRecordIndex = dc->FilteredRecordIndex[i];
    AKeyList->Add((void*)(NativeInt)(int)dc->DataSet->FieldValues["ID"]);
  }
} __finally {
  dc->EndUpdate();
}
```

***

## Find Text: `FindCriteria` and `FindRecordIndexByText`

- `DataController.FindCriteria` (`TcxDataFindCriteria`, unit `cxCustomData`) is the engine behind the Find Panel:
  `Text` (assign to search, `''` clears), `Behavior` (`fcbDefault`, `fcbFilter` — hide non-matching rows,
  `fcbSearch` — highlight only), `UseExtendedSyntax`, `MatchCount`, `MatchRowIndexes[I]`. The control's
  Find Panel options (`FindPanel.*`) are documented in each control's skill.
- `FindRecordIndexByText(AStartRecordIndex, AItemIndex, AText, APartialCompare, ACircular, AForward[, ACaseSensitive]): Integer`
  returns the record index of the next record whose item text matches (`-1` if none); focus it with
  `FocusedRecordIndex`.

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ARecordIndex: Integer;
begin
  with tvFiles.DataController do
  begin
    ARecordIndex := FindRecordIndexByText(0, tvFilesName.Index, 'readme', True, False, True);
    if ARecordIndex <> -1 then
      FocusedRecordIndex := ARecordIndex;
    FindCriteria.Text := 'ana +tr';   // Find Panel search in code
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxCustomDataController *dc = tvFiles->DataController;
int ARecordIndex = dc->FindRecordIndexByText(0, tvFilesName->Index, "readme", true, false, true);
if (ARecordIndex != -1)
  dc->FocusedRecordIndex = ARecordIndex;
dc->FindCriteria->Text = "ana +tr";
```

***
