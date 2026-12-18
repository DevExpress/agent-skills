# Key API — DevExpress ExpressPivotGrid (VCL)

Units for features and enums, and the main members of the pivot grid and its fields.

## When You Need This

- Find the unit for export, OLAP, charts, drill-down/summary datasets, the advanced field list, sort orders, or filter operators
- Look up a member of `TcxCustomPivotGrid` or `TcxPivotGridField` before using it

## Units for Features and Enums

| Unit | Purpose |
|---|---|
| `dxCore` | `TdxSortOrder` (= `TcxDataSortOrder`) values `soNone`/`soAscending`/`soDescending` used by `SortOrder` |
| `cxExportPivotGridLink` | Export procedures (`cxExportPivotGridToXLSX`, `...ToCSV`, `...ToHTML`, `...ToXML`, `...ToText`, `...ToExcel`, `...ToFile`) |
| `cxPivotGridOLAPDataSource` | `TcxPivotGridOLAPDataSource` — OLAP cube data source |
| `cxPivotGridOLAPADOMDProvider` / `cxPivotGridOLAPOLEDBProvider` | ADO MD / OLE DB OLAP provider classes |
| `cxPivotGridChartConnection` | `TcxPivotGridChartConnection` — feeds an ExpressQuantumGrid Chart View |
| `cxPivotGridDrillDownDataSet` / `cxPivotGridSummaryDataSet` | Datasets with underlying records / calculated summaries |
| `cxPivotGridAdvancedCustomization` | `TcxPivotGridAdvancedCustomizationForm` (`Layout`, `cfl*`) — Excel-style field list |
| `cxPivotGridOLAPConnectionDesigner` | `cxPivotGridOLAPCreateConnectionString` — run-time OLAP connection dialog |
| `cxFilter` | `fo*` operators, `fboAnd`/`fboOr` for prefilter conditions in code |

## `TcxCustomPivotGrid` (unit `cxCustomPivotGrid`)

| Member | Description |
|---|---|
| `Fields[I]` / `FieldCount` / `GetFieldByName(ACaption)` | Field access (`GetFieldByName` matches `Caption`, returns `nil` if none) |
| `CreateField` / `DeleteAllFields` | Create a blank field (`TcxDBPivotGridField` in `TcxDBPivotGrid`) / remove all |
| `Groups` | `TcxPivotGridFieldGroupCollection` — field groups |
| `DataController` | `TcxCustomDataController` (`TcxDBPivotGridDataController` in `TcxDBPivotGrid`): `RecordCount`, `Values[R, I]`, `CustomDataSource` |
| `OLAPDataSource` | Links to a `TcxPivotGridOLAPDataSource` |
| `ViewData` | Calculated report: `RowCount`/`ColumnCount`, `Cells[Row, Col]` (summary; grand total = last row/column), `CellsAsText[Row, Col]`, `Rows[I]`/`Columns[I]` (`Value` = header text, `IsGrandTotal`), `FocusedCell`, `Selection` — [getting-started.md](getting-started.md#read-computed-values-any-cell-headers-grand-totals) |
| `HitTest` | `HitAtDataCell`, `HitAtField`, `HitObject`, `Field`, ... |
| `OptionsView` / `OptionsCustomize` / `OptionsData` / `OptionsDataField` / `OptionsBehavior` / `OptionsSelection` / `OptionsPrefilter` | Areas/totals display, end-user rights, null handling, data field anchor, hints/navigation, selection, prefilter panel |
| `PopupMenus` | `FieldHeaderMenu`, `GroupValueMenu`, `HeaderAreaMenu`; `OnPopup`/`OnClick` |
| `Customization.Visible` | Shows the customization form (field list) |
| `Styles` | Cell/header/total styles and `OnGet...Style` events |
| `ShowPrefilterDialog`, `CreateDrillDownDataSource`, `CopyToClipboard`, `ApplyBestFit` | Common methods |
| `StoreTo/RestoreFrom` `IniFile`/`Registry`/`Stream` | Persist field layout (the grid needs a non-empty `Name`) |
| `BeginUpdate` / `EndUpdate` | Batch changes |
| `DataSource`, `CreateAllFields` | `TcxCustomDBPivotGrid` only (unit `cxDBPivotGrid`) |

## `TcxPivotGridField` (unit `cxCustomPivotGrid`)

| Member | Description |
|---|---|
| `Area` / `AreaIndex` / `AllowedAreas` | `faColumn`\|`faRow`\|`faData`\|`faFilter` (default `faFilter`); position; allowed drop areas |
| `Visible` / `Hidden` | Shown in its area (declared default `False`) / excluded from the customization form |
| `Caption`, `DisplayFormat`, `Index` | Header text (also the `GetFieldByName` key), value format, index in `Fields` |
| `DataBinding` | `ValueType` (all modes); `FieldName` on `TcxDBPivotGridField` |
| `Values[ARecordIndex]` | Unbound field values |
| `SummaryType` / `OnCalculateCustomSummary` / `SummaryVariation` | `stSum` default; `stCustom` fires the event; `sv*` display variation |
| `TotalsVisibility` / `CustomTotals` | `tvAutomatic`\|`tvCustom`\|`tvNone`; custom total collection |
| `GroupInterval` / `GroupIntervalRange` / `OnGetGroupValue` | Value grouping |
| `SortOrder` / `SortBySummaryInfo` / `TopValueCount` | Sorting, sort by summary, Top N |
| `Filter` | `Values` + `FilterType` (`ftIncluded`\|`ftExcluded`) |
| `Options` | Per-field `Filtering`, `Sorting`, `Moving`, `Sizing` |
| `Group`, `GroupExpanded`, `ExpandAll`/`CollapseAll` | Field group membership, expansion |
| `UniqueName` | OLAP mode: bound cube element |
