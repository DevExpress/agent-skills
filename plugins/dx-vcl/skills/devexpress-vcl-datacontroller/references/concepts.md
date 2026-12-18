# Core Concepts & Terminology

Terms shared by every container control fed by a data controller.

| Term | Meaning | API |
|---|---|---|
| **Record index** | Address of a record in the internal table (record × item). Does not change when data is sorted. | `Values[RecordIndex, ItemIndex]`, `FocusedRecordIndex`, `TcxRowInfo.RecordIndex` |
| **Row index** | Position of a currently shown row — data rows and group rows. Rows inside collapsed groups have no row index (still reachable by record index). | `RowCount`, `GetRowInfo`, `GetRowIndexByRecordIndex(ARecordIndex, AMakeVisible)` |
| **Nesting level** | Ungrouped data is level 0; each grouping item adds a level (grouping by two items → levels 0, 1, 2). | `TcxRowInfo.Level`; data row when `Level = Groups.GroupingItemCount` |
| **Data group** | Records combined by grouping item values; addressed by a data group index. Groups nest; top-level groups have the virtual parent `-1`. | `Groups.ChildCount[-1]`, `Groups.ChildDataGroupIndex[Parent, I]` |
| **Item** | A data column. Table View/Tree List: a column; Card View: a card row; Chart View: series, data groups, and default categories. | `ItemIndex`, `ItemLink`, `GetItem(AItemIndex)` |
| **Footer summary** | Calculated over all records; shown once in the footer. | `Summary.FooterSummaryItems` |
| **Group summary** | Calculated over the records of one data group (requires grouping); shown in the group row or group footer. In Chart Views, calculated per series at each data level. | `Summary.DefaultGroupSummaryItems`, `TcxDataSummaryItem.Position` |
| **Summary group** | Association of grouping items (for example, *Customer* and *OrderNo*) with the group summaries calculated when data is grouped by them. | `Summary.SummaryGroups` |
| **Server mode** | On-demand loading of large tables with server-side shaping. | [server-mode.md](server-mode.md) |

API details: [summaries-and-grouping.md](summaries-and-grouping.md),
[selection-and-navigation.md](selection-and-navigation.md).

## When You Need This

- Record vs. row index, nesting levels, data groups, data items per View, summary kinds, `DataController.Options` flags

## Data Controller Options (`DataController.Options`)

`TcxDataControllerOptions` (unit `cxCustomData`), a set of `TcxDataControllerOption`. Default:
`[dcoAssignGroupingValues, dcoAssignMasterDetailKeys, dcoSaveExpanding]` — when you write the set, keep the
defaults you still want.

| Flag | Effect |
|---|---|
| `dcoAnsiSort` | Sort strings with the active locale settings |
| `dcoCaseInsensitive` | Case-insensitive sorting |
| `dcoAssignGroupingValues` | *Default.* A new record gets the grouping values of the focused record |
| `dcoAssignMasterDetailKeys` | *Default.* A new detail record gets the `DetailKeyFieldNames` values |
| `dcoSaveExpanding` | *Default.* Keep group expansion and selection after the dataset reloads |
| `dcoSortByDisplayText` | Sort by display text instead of values (lookup/combo box columns) |
| `dcoFocusTopRowAfterSorting` | Focus the top record after sorting |
| `dcoGroupsAlwaysExpanded` | All groups stay expanded (no collapse) |
| `dcoImmediatePost` | Post each field change to the dataset immediately |
| `dcoInsertOnNewItemRowFocusing` | Insert a dataset record as soon as the New Item Row gets focus |
| `dcoMultiSelectionSyncGroupWithChildren` | Selecting a group row selects its child rows, and vice versa |

```
DataController.Options = [dcoAssignGroupingValues, dcoAssignMasterDetailKeys, dcoSaveExpanding, dcoGroupsAlwaysExpanded]
```

# [Delphi](#tab/tabid-delphi)
```delphi
cxGrid1DBTableView1.DataController.Options :=
  cxGrid1DBTableView1.DataController.Options + [dcoGroupsAlwaysExpanded, dcoAnsiSort];
```

# [C++](#tab/tabid-cpp)
```cpp
cxGrid1DBTableView1->DataController->Options =
  cxGrid1DBTableView1->DataController->Options << dcoGroupsAlwaysExpanded << dcoAnsiSort;
```

***
