# Troubleshooting — DevExpress ExpressDataController (VCL)

Symptoms and fixes for provider, bound, and server mode, filtering, and grouping problems.

## When You Need This

- Fix an empty or wrong provider-mode control, or slow provider-mode sorting
- Fix a filter that does not filter, lost selection, missing detail records, grid mode, or a failing server-mode source

| Symptom | Fix |
|---|---|
| Provider-mode control is empty | Override signatures must match exactly ([provider-mode.md](provider-mode.md)); call `CustomDataSource.DataChanged` after loading data |
| Provider-mode columns show wrong values after reordering | Override `GetItemHandle` to return the column's `DataBinding` and identify columns by `DataBinding.Data` |
| Slow sorting/filtering in provider mode | Implement `GetInfoForCompare` and return `True` from `IsNativeCompare` |
| Filter conditions added but no rows filtered | Set `DataController.Filter.Active := True` (default `False`) |
| Selection lost after editing selected dataset records | Collect keys with `GetRecordId` (needs `KeyFieldNames`), update, then `DataSet.Refresh` |
| Grouping turns grid mode off | Expected: grouping disables `GridMode` and loads all records |
| Detail view misses records | Sort the detail dataset by `DetailKeyFieldNames` (unless it is a parameterized query): `SortedFields` on `TdxMemData`, `IndexFieldNames` on FireDAC/ClientDataSet/ADO ([bound-mode.md](bound-mode.md)) |
| Server-mode source fails on `Active := True` | Set `Connection`, `SQLAdapterClassName` (or `SQLAdapter`), `TableName`/`SQL`, and valid `KeyFieldNames` first; InterBase supports table-based sources only |
