# Troubleshooting — DevExpress ExpressQuantumGrid (VCL)

Symptoms, causes, and fixes for grid build, data, and form-load problems.

## When You Need This

- Fix a grid, View, master-detail level, column, filter, or summary that shows nothing or the wrong thing
- Fix a compile/link error, a restored layout, or an access violation after `.dfm` style edits
- Fix a lost edit, missing bound-mode events, vanishing unbound values, a raw custom footer value, or an export of the wrong View

| Symptom | Cause | Solution |
|---|---|---|
| Grid shows nothing | Level has no `GridView`; `DataController.DataSource` unset; dataset inactive; Card/Chart View has no rows/series | Assign the View, bind the data source, activate the dataset, create items (`CreateAllItems`) |
| Banded View shows no columns | Columns not linked to a band | Set `Position.BandIndex` |
| Master-detail rows empty | Key fields missing on the **detail** View's `DataController`; detail dataset not indexed on the detail key | Set `MasterKeyFieldNames`/`DetailKeyFieldNames` (+ `KeyFieldNames`); set the detail dataset's `IndexFieldNames` |
| Wrong/plain editor in a column | Default editor follows field type / `ValueType` | Set `PropertiesClass` (or `RepositoryItem`) |
| Filter built in code has no effect | `DataController.Filter.Active` is `False` | Set it to `True` |
| Footer summary invisible | Footer hidden | `OptionsView.Footer := True` |
| Groups collapsed at startup | Expansion is not stored in the `.dfm` | `View.ViewData.Expand(False)` in `OnShow` |
| C++ linker error / class not created | Missing `#pragma link` | Add one per DevExpress unit used |
| `E2010 Incompatible types: 'TdxSortOrder' and 'TFDSortOption'` | FireDAC unit after `dxCore` in `uses` (both declare `soDescending`) | Put `dxCore` after FireDAC units, or `dxCore.soDescending` |
| Delphi "incompatible types" on a style event | Handler parameter declared `out` | Event types use `var AStyle: TcxStyle` |
| `RestoreFrom*` ignores hidden/shown columns | Columns created in code have no `Name`; items are matched by name | Set `Column.Name` before `StoreTo*` ([advanced-features.md](advanced-features.md#persisting-grid-layout)) |
| Access violation when the form loads (also in the Form Designer) after adding styles | A `TcxStyle` block outside a `TcxStyleRepository` block in the `.dfm` | Nest every style in a repository block; in code use `Repository.CreateItem(TcxStyle)` ([design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)) |
| Typed value lost after a handler writes another cell | `OnEditValueChanged` fires before the grid stores the edit; writing another cell reloads the editor | Call `Controller.EditingController.Edit.PostEditValue` first ([editing-patterns.md](editing-patterns.md#writing-cells-of-the-edited-record-without-posting)) |
| `DataController.OnBeforePost`/`OnNewRecord`/`OnAfterPost` missing in a DB View or never fires | Published and called only in unbound/provider mode | Use the dataset's `BeforePost` (+ `Abort`) / `OnNewRecord` ([editing-patterns.md](editing-patterns.md#validation-and-new-record-defaults-in-bound-mode)) |
| Unbound column values in a DB View disappear | A post reloads the data; or no `KeyFieldNames` | `KeyFieldNames` + `DataController.DataModeController.SmartRefresh = True` ([editing-patterns.md](editing-patterns.md#unbound-check-box-column-in-a-db-view)) |
| Rows added to the dataset in code do not appear | `SmartRefresh = True` skips outside changes | `SmartRefresh := False`, `DataController.RefreshExternalData`, `SmartRefresh := True` |
| `skNone` footer shows a raw number | `Format` is ignored for `skNone` | Format in the item's `OnGetText` ([summaries-custom-and-detail.md](summaries-custom-and-detail.md#a-footer-value-computed-from-other-totals)) |
| Calculated column shows `#NAME?` | Unknown function (for example, `IIF`) | Spreadsheet functions: `IF(cond, a, b)` |
| Export contains the wrong View | `ExportGrid*` exports the active root tab's View | Set `Grid.ActiveLevel` first ([printing-and-export.md](printing-and-export.md#export)) |
| `E2003 Undeclared identifier: 'evsValue'` / `'NavigatorButtonCount'` / `'lsimImmediate'` / `'poLandscape'` | Unit missing | `cxDataUtils` / `cxNavigator` / `cxControls` / `dxPrintUtils` |
