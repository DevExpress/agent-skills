# Troubleshooting — DevExpress ExpressVerticalGrid (VCL)

Symptoms and fixes for vertical grid data, row, layout, filtering, and form-load problems.

## When You Need This

- Fix a grid that shows no rows, a row in the wrong place, or a row that ignores its value or editor
- Fix layout restore, layout style compile errors, missing filter buttons, or an access violation after `.dfm` styles

| Symptom | Solution |
|---|---|
| `TcxDBVerticalGrid` shows no rows | Activate the dataset, assign `DataController.DataSource`, then `DataController.CreateAllItems` or declare `TcxDBEditorRow` rows in the `.dfm` |
| Row was added at the top level instead of under a category | Use `AddChild(AParent, ARowClass)`, not `Add` |
| Unbound row ignores `Value` or shows the wrong editor | Set `DataBinding.ValueTypeClass` (unit `cxDataStorage`) and `EditPropertiesClass` in code; in a `.dfm`: `Properties.DataBinding.ValueType = 'Integer'` and `Properties.EditPropertiesClassName = '...'` before any `EditProperties.*` line |
| `RestoreFrom*` does not apply the layout | Row count must be identical when storing and restoring; a grid created in code needs a `Name` (unnamed grid: restore silently does nothing) |
| `lsMultiRecordView` does not compile | `TcxVerticalGrid` supports only `ulsSingleRecordView`/`ulsBandsView`; use `TcxDBVerticalGrid`/`TcxVirtualVerticalGrid` |
| No filter buttons in row headers | `OptionsBehavior.RowFiltering = bTrue` (default `bDefault` = off) on a DB/virtual grid; `OptionsView.ShowRowHeaderFilterButtons = sfbAlways` to show them without hover |
| Multi editor row shows a line, not `SeparatorString` | Set `Properties.SeparatorKind = skString` |
| Access violation when the form loads (also in the Form Designer) after adding styles | A `TcxStyle` must be nested in a `TcxStyleRepository` block in the `.dfm`; in code use `Repository.CreateItem(TcxStyle)` ([design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)) |
