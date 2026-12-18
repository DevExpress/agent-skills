# Grouping, Sorting, and Navigation — DevExpress ExpressQuantumGrid (VCL)

Grouping and sorting columns in code, the Group By Box and group rows, selecting records/cells
programmatically, pinned rows and merged cells. See
[filtering.md](filtering.md) for filtering, and [summaries.md](summaries.md) for footer/group
summaries.

## When You Need This

- Group/sort in code, Group By box, check-box multi-select, hot tracking, pinned rows, merged cells, group intervals

## Grouping

`Column.GroupIndex: Integer` (default `-1`) groups data by that column when set to `0`, `1`, `2`,
and so on; the value is the column's position among the other group columns. Set it back to `-1` to
ungroup.

Block end-user grouping with a column's `Options.Grouping := False`, or grid-wide with
`OptionsCustomize.ColumnGrouping := False` (Table View; `OptionsCustomize.ItemGrouping` on other
Views).

| UI element | Description | Key property |
|---|---|---|
| **Group By Box** | The drop-target strip where users drag column headers to group | `OptionsView.GroupByBox`; `OptionsView.GroupByHeaderLayout := ghlHorizontal` lines headers up horizontally |
| **Group Row** | Appears per distinct group value; shows caption, value, and group summaries | Style through `Styles.Group`/`Styles.OnGetGroupStyle`; layout through `OptionsView.GroupRowStyle`/`GroupRowHeight`; `OptionsBehavior.FixedGroups` |
| **Group Footer Panel** | Shown under each group when enabled, displaying group summaries | `OptionsView.GroupFooters` (`gfInvisible` default / `gfVisibleWhenExpanded` / `gfAlwaysVisible`) |
| **Group By Box Popup Menu** | Right-click menu on the Group By box (expand/collapse all groups, clear grouping, hide box) | Gated by `TcxGridPopupMenu.UseBuiltInPopupMenus` |
| **Group Row Popup Menu** | Right-click menu on a group row (sort by group value or summary value) | Gated by `TcxGridPopupMenu.UseBuiltInPopupMenus` |

A **data group** is the set of records combined under a grouping condition; groups are indexed and
hierarchical when grouping by multiple columns, accessible through `DataController.Groups`
(`TcxDataControllerGroups`, unit `cxCustomData`): `Groups.ChildCount[-1]` = number of top-level groups,
`Groups.ChildDataGroupIndex[-1, I]` = the I-th top-level group (in display order). Rows as displayed
(group + data rows, collapsed children excluded): `ViewData.RowCount`, `ViewData.Rows[I]`
(`.Values[Column.Index]`, `is TcxGridGroupRow`).

## Sorting

`Column.SortOrder: TdxSortOrder` (`soNone`/`soAscending`/`soDescending`, unit `dxCore`) and
`Column.SortIndex: Integer` (`-1` default; position within a multi-column sort). FireDAC
(`FireDAC.Stan.Intf`) also declares `soDescending`: list `dxCore` **after** the FireDAC units in `uses`
or write `dxCore.soDescending`, else `E2010 Incompatible types: 'TdxSortOrder' and 'TFDSortOption'`.

# [Delphi](#tab/tabid-delphi)
```delphi
tvCustomers.BeginUpdate;
tvCustomers.DataController.ClearSorting(True);
tvCustomersState.SortOrder := soDescending;
tvCustomersCity.SortOrder := soAscending;
tvCustomersLastName.SortOrder := soAscending;
tvCustomers.EndUpdate;
```

# [C++](#tab/tabid-cpp)
```cpp
tvCustomers->BeginUpdate();
tvCustomers->DataController->ClearSorting(true);
tvCustomersState->SortOrder = soDescending;
tvCustomersCity->SortOrder = soAscending;
tvCustomersLastName->SortOrder = soAscending;
tvCustomers->EndUpdate();
```

***

Disable end-user sorting with `OptionsCustomize.ColumnSorting` (View level) or `Options.Sorting`
(column level). Group rows normally sort by the grouped column's `SortOrder`; to sort by a
calculated summary instead, use a summary item's `Sorted` property, or a column's
`Summary.SortByGroupFooterSummary`/`Summary.SortByGroupSummary` (see
[summaries.md](summaries.md)).

## Selecting Records and Cells

# [Delphi](#tab/tabid-delphi)
```delphi
// Focus and select the first record
tvFilms.ViewData.Records[0].Focused := True;
```

# [C++](#tab/tabid-cpp)
```cpp
// Focus and select the first record
tvFilms->ViewData->Records[0]->Focused = true;
```

***

Multi-select requires `OptionsSelection.MultiSelect := True`:

# [Delphi](#tab/tabid-delphi)
```delphi
AView.OptionsSelection.MultiSelect := True;
AView.Controller.ClearSelection;
with AView.DataController.DataSet do
begin
  First;
  while not EOF do
  begin
    if FieldValues['PaymentAmount'] > 100000 then
      AView.Controller.FocusedRecord.Selected := True;
    Next;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
AView->OptionsSelection->MultiSelect = true;
AView->Controller->ClearSelection();
TDataSet * ADataSet = AView->DataController->DataSet;
ADataSet->First();
while(! ADataSet->Eof) {
  if (ADataSet->FieldValues["PaymentAmount"] > 100000)
    AView->Controller->FocusedRecord->Selected = true;
  ADataSet->Next();
}
```

***

Other selection helpers: `DataController.ChangeRowSelection(rowIndex, True)`,
`DataController.SelectRows(0, 5)` (range), `DataController.SelectAll`.

Cell selection requires `OptionsSelection.CellMultiSelect := True`:

# [Delphi](#tab/tabid-delphi)
```delphi
tvFilms.Columns[0].Selected := True;
```

# [C++](#tab/tabid-cpp)
```cpp
tvFilms->Columns[0]->Selected = true;
```

***

Range/whole-column selection: `Controller.SelectColumns(Columns[3], Columns[5])`,
`Controller.SelectAllColumns`, `Controller.SelectCells(AFromColumn, AToColumn, AFromRowIndex, AToRowIndex)`,
and `Controller.ClearCellSelection` to clear. Read the selection (Table View controller) through
`SelectedRowCount`/`SelectedRows[I]` (`TcxCustomGridRow`, use `.RecordIndex`) and
`SelectedColumnCount`/`SelectedColumns[J]`; react in the View's `OnSelectionChanged`
([events.md](events.md)). Sum of selected cells:

# [Delphi](#tab/tabid-delphi)
```delphi
ASum := 0;
with tvSheet.Controller do
  for I := 0 to SelectedRowCount - 1 do
    for J := 0 to SelectedColumnCount - 1 do
    begin
      V := tvSheet.DataController.GetValue(SelectedRows[I].RecordIndex, SelectedColumns[J].Index);
      if not VarIsNull(V) then
        ASum := ASum + V;
    end;
```

# [C++](#tab/tabid-cpp)
```cpp
double ASum = 0;
TcxGridTableController *AController = tvSheet->Controller;
for (int I = 0; I < AController->SelectedRowCount; I++)
  for (int J = 0; J < AController->SelectedColumnCount; J++) {
    Variant V = tvSheet->DataController->GetValue(AController->SelectedRows[I]->RecordIndex,
      AController->SelectedColumns[J]->Index);
    if (!VarIsNull(V))
      ASum += (double)V;
  }
```

***

`OptionsSelection.InvertSelect` (default `True`) paints the focused/selected row inverted; `False` with
`CellSelect` keeps cell-level focus. `OptionsSelection.HideFocusRectOnExit`/`UnselectFocusedRecordOnExit` control
what remains visible when the grid loses focus. `Controller.FocusRecord(ARowIndex, ASyncSelection)` focuses a row;
`DataController.SyncSelectionFocusedRecord` re-syncs selection with focus.

**Clipboard**: Ctrl+C already copies the selected rows (`OptionsBehavior.CopyRecordsToClipboard`, default `True`) with
the column captions as the first line (`OptionsBehavior.CopyCaptionsToClipboard`, default `True`; verified), so a
"copy with headers" request needs no code. Select several rows with `OptionsSelection.MultiSelect = True`. A "Copy
all" button: `tvStates.CopyToClipboard(True)` (`False` = selected records only). The text is tab-separated.

### Check Box (Web-Style) Multi-Selection

`.dfm` lines in the Table View block (verified): `OptionsSelection.MultiSelect = True`,
`OptionsSelection.CheckBoxVisibility = [cbvDataRow, cbvGroupRow, cbvColumnHeader]`,
`OptionsSelection.CheckBoxPosition = cbpFirstColumn` (or `cbpIndicator`), `OptionsSelection.MultiSelectMode = msmPersistent`
(selection survives clicks; `msmStandard` default), `OptionsSelection.ShowCheckBoxesDynamically` (boxes appear on
hover; first-column position only), `OptionsSelection.ClearPersistentSelectionOnOutsideClick`. Group check boxes
select their children when `DataController.Options` includes `dcoMultiSelectionSyncGroupWithChildren`. Footer
summaries over the selection only: `DataController.Summary.Options = [soSelectedRecords]`. Not available in Server
Mode.

### Hot Tracking

`OptionsBehavior.HotTrack = True` highlights the row (or the cell when `OptionsSelection.CellMultiSelect`) under the
mouse with `Styles.HotTrack = <TcxStyle>`; `OptionsBehavior.HotTrackSelection` extends it to selected rows.
Custom paint: `RowLayout.OnCustomDrawRowHotTrack` ([events.md](events.md)).

## Row and Group Presentation

| Feature | `.dfm` / code (verified) |
|---|---|
| **Pinned (fixed) data rows** | `OptionsCustomize.DataRowFixing = True` (pin button/popup); `FixedDataRows.PinVisibility` = `rpvNever`/`rpvAlways`/`rpvHotTrack`/`rpvRowHotTrack`; `FixedDataRows.PinClickAction` = `rpcaNone`/`rpcaShowPopup`/`rpcaFixToTop`/`rpcaFixToBottom`; `FixedDataRows.SeparatorWidth`. In code: `TcxGridDataRow(tv.ViewData.Rows[I]).FixedState := rfsFixedToTop` (`rfsNotFixed`/`rfsFixedToBottom`; enum in `cxCustomData`); counts `ViewData.FixedTopRowCount`/`FixedBottomRowCount` |
| **Merged cells** | Column `Options.CellMerging = True` — adjacent equal values in the column are drawn as one cell (sort by that column first) |
| **Merged grouping** | `OptionsBehavior.ColumnMergedGrouping = True` lets users drop a column onto a grouped column header; in the `.dfm`, the merged column has `GroupIndex` and `IsChildInMergedGroup = True` |
| **Office-style group rows** | `OptionsView.GroupRowStyle = grsOffice11` (`grsStandard` default); `OptionsView.GroupRowHeight`; `OptionsBehavior.FixedGroups = True` keeps the current group row on top while scrolling |
| **Group by sorting** | `OptionsCustomize.GroupBySorting = True` — clicking a header regroups by that column |
| **Groups always expanded** | `DataController.Options` + `dcoGroupsAlwaysExpanded` (no collapse buttons) |
| **Row auto height / sizing** | `OptionsView.CellAutoHeight`, `OptionsView.DataRowHeight`, `OptionsCustomize.DataRowSizing`/`GroupRowSizing`; per cell `OnGetCellHeight` (call `View.SizeChanged` after changing inputs) |
| **Grid lines / header** | `OptionsView.GridLines` = `glBoth`/`glNone`/`glVertical`/`glHorizontal`; `OptionsView.Header = False` hides column headers |

**Custom group intervals** (for example, "Today / Yesterday / Older" for a date column, or year ranges such as
"1790–1850" / "After 1900") are defined in code: make equal-interval values compare as equal in
`DataController.OnCompare` while the column is grouped, and show the interval name in
the column's `OnGetDisplayText` for group rows (`ARecord is TcxGridGroupRow`). For a group row, `AText` arrives as the
whole caption (`'Admitted : 7/4/1776'`, the column caption included), and the handler replaces all of it. For dates
alone, `DateTimeHandling.Grouping = dtgRelativeToToday` does this without code ([filtering.md](filtering.md)). Named
date ranges of your own replace the built-in ones in the column's `OnInitGroupingDateRanges(Sender:
TcxCustomGridTableItem; ADateRanges: TcxGridDateRanges)` (range classes: the DevExpress Documentation MCP).

# [Delphi](#tab/tabid-delphi)
```delphi
function TForm1.DateBucket(const V: Variant): Integer;  // 0 = today, 1 = yesterday, 2 = older
begin
  if VarIsNull(V) then Exit(2);
  Result := Min(DaysBetween(Date, Trunc(VarToDateTime(V))), 2);  // System.DateUtils, System.Math
end;

procedure TForm1.tvMailDataControllerCompare(ADataController: TcxCustomDataController;
  ARecordIndex1, ARecordIndex2, AItemIndex: Integer; const V1, V2: Variant; var Compare: Integer);
begin
  if (AItemIndex = tvMailSent.Index) and (tvMailSent.GroupIndex <> -1) then
    Compare := DateBucket(V1) - DateBucket(V2)
  else
    Compare := VarCompare(V1, V2);  // cxVariants
end;

procedure TForm1.tvMailSentGetDisplayText(Sender: TcxCustomGridTableItem;
  ARecord: TcxCustomGridRecord; var AText: string);
const
  SBucket: array[0..2] of string = ('Today', 'Yesterday', 'Older');
begin
  if ARecord is TcxGridGroupRow then
    AText := SBucket[DateBucket(ARecord.Values[Sender.Index])];
end;
```

# [C++](#tab/tabid-cpp)
```cpp
int TForm1::DateBucket(const Variant &V)  // 0 = today, 1 = yesterday, 2 = older
{
  if (VarIsNull(V)) return 2;
  return std::min(DaysBetween(Date(), Int(VarToDateTime(V))), 2);
}

void __fastcall TForm1::tvMailDataControllerCompare(TcxCustomDataController *ADataController,
  int ARecordIndex1, int ARecordIndex2, int AItemIndex, const Variant &V1, const Variant &V2, int &Compare)
{
  if (AItemIndex == tvMailSent->Index && tvMailSent->GroupIndex != -1)
    Compare = DateBucket(V1) - DateBucket(V2);
  else
    Compare = VarCompare(V1, V2);
}

void __fastcall TForm1::tvMailSentGetDisplayText(TcxCustomGridTableItem *Sender,
  TcxCustomGridRecord *ARecord, UnicodeString &AText)
{
  static const UnicodeString SBucket[3] = {"Today", "Yesterday", "Older"};
  if (dynamic_cast<TcxGridGroupRow*>(ARecord))
    AText = SBucket[DateBucket(ARecord->Values[Sender->Index])];
}
```

***

`.dfm`: `DataController.OnCompare = tvMailDataControllerCompare` in the View block; `OnGetDisplayText =
tvMailSentGetDisplayText` in the column block. Custom compare disables Server Mode support.

## Find Panel, Incremental Search, Navigation, Hit Tests

Find Panel and incremental search, focusing/moving between records and levels, and hit tests (record or cell under the
mouse): [find-panel-and-navigation.md](find-panel-and-navigation.md).
