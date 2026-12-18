# Key API — DevExpress ExpressDataController (VCL)

The main members of `TcxCustomDataController` (unit `cxCustomData`).

## When You Need This

- Look up a data controller member (values, filter, summary, groups, selection, row ↔ record mapping)
- Check a member's type or exact name before using it in code

| Member | Notes |
|---|---|
| `RecordCount` (r/w), `Values[RecordIndex, ItemIndex]` (r/w Variant) | Unbound/provider data access; `ItemIndex` = column `Index` |
| `CustomDataSource` | Assign to enter provider mode |
| `Filter: TcxDataFilterCriteria` | `TcxDBDataFilterCriteria` on `TcxDBDataController`; `Active` defaults to `False`; `Root` conditions combine with AND (`Root.BoolOperatorKind := fboOr`) |
| `Summary: TcxDataSummary` | `FooterSummaryItems`, `DefaultGroupSummaryItems`, `OnAfterSummary` |
| `Groups: TcxDataControllerGroups` | `GroupingItemCount`, `ChildCount[]`, `ChildDataGroupIndex[,]`, `GroupValues[]`, `DataGroupIndexByRowIndex[]` (not `TcxRowInfo.GroupIndex`) |
| `BeginUpdate` / `EndUpdate` | Batch changes; one repaint |
| `ForEachRow(ASelectedRows, AProc)` | `AProc: TcxDataControllerEachRowProc` (method, `of object`) |
| `GetSelectedCount`, `GetSelectedRowIndex(I)`, `GetRowInfo(ARowIndex): TcxRowInfo` | Selected-row loop |
| `RowCount`, `GetRowIndexByRecordIndex(ARecordIndex, AMakeVisible)` | Row ↔ record mapping |
| `FilteredRecordCount`, `FilteredRecordIndex[I]`, `FocusedRecordIndex` | Filtered records / focus |
| `SaveToStream` / `LoadFromStream` | Unbound data persistence |
| `IsGridMode`, `IsProviderMode` | Mode checks |
