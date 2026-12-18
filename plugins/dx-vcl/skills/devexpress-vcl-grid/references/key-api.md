# Key API — DevExpress ExpressQuantumGrid (VCL)

Units for enums and features, and the main members of the grid, levels, Table Views, and columns.

## When You Need This

- Find the unit that declares an enum or feature class (`skSum`, `soAscending`, `foEqual`, `bTrue`, export, styles, ...)
- Look up a member of `TcxGrid`, `TcxGridLevel`, a Table View, or a column before using it

## Units for Enums and Features

| Unit | Purpose |
|---|---|
| `cxDataStorage` | Value types for unbound/provider columns (`TcxStringValueType`, …) |
| `cxGridExportLink` (+ `cxExport`) | `ExportGridTo*` / `ExportGridDataTo*` |
| `cxGridPopupMenu` | `TcxGridPopupMenu` (built-in context menus) |
| `cxStyles` | `TcxStyle`, `TcxStyleRepository` |
| `dxCore` | `TdxSortOrder` (`soNone`/`soAscending`/`soDescending`), `TdxDefaultBoolean` (`bFalse`/`bTrue`/`bDefault`) |
| `cxCustomData` / `cxFilter` | Data controller, summaries (`skSum`, `spFooter`), filter criteria (`foEqual`, `fboOr`, `fviUser`, `fcdsTokens`) |
| `cxFindPanel` | Find Panel enums (`fpdmManual`, `fplCompact`) |
| `dxFilterPopupWindow` | Filter popup mode (`fpmClassic`/`fpmExcel`) |
| `cxGraphics` | `TcxCanvas` (custom draw) |
| `cxGridViewLayoutContainer` + `dxLayoutContainer` | Layout View layout items/groups (`TcxGridLayoutItem`, `TdxLayoutGroup`) |
| `dxSpreadSheetConditionalFormattingRules` | Conditional formatting rule classes |
| `cxDataUtils` / `cxNavigator` / `cxControls` | `evsValue` (`DataController.SetEditValue`) / `NavigatorButtonCount` (first custom navigator button index) / `lsimImmediate` (`BeginUpdate` loading image) |
| `cxDBData` | `TcxDBDataController` (DB View data controller ancestor; `OnDetailHasChildren`, `DataModeController`) |
| `dxPSCore` + `dxPScxGridLnk` + `dxPrnPg` + `dxPrintUtils` | Print/PDF: `TdxComponentPrinter`, `TdxGridReportLink`, `PrinterPage`, `poLandscape` |
| `dxSpreadSheet` + `dxSpreadSheetCore` | `TdxSpreadSheet`/`TdxSpreadSheetTableView` in `IcxExportBeforeSave.OnBeforeSave` |
| `cxVariants` / `dxScrollbarAnnotations` / `cxFilterControl` / `dxFilterValueContainer` | `VarListArrayCreate` (`foInList`) / annotation IDs / `TcxFilterControl` / Excel popup enums (`efac*`, `dvpt*`, `nvpt*`) |

## Classes

| Class (unit) | Members |
|---|---|
| `TcxGrid` (`cxGrid`) | `Levels` (root), `ActiveLevel`, `ActiveView`, `FocusedView`, `CreateView(AViewClass)`, `Views[]`/`ViewCount`, `RootLevelOptions.DetailTabsPosition`, `LookAndFeel` |
| `TcxGridLevel` (`cxGridLevel`) | `GridView`, `Add` (child level), `Items[]`/`Count`, `Caption` (tab text), `Options.DetailTabsPosition`, `MaxDetailHeight` |
| Table View (`TcxGridTableView`/`TcxGridDBTableView`) | `DataController` (`DataSource`, `KeyFieldNames`, `MasterKeyFieldNames`, `DetailKeyFieldNames`, `Filter`, `Summary`, `CreateAllItems`), `CreateColumn`, `Columns[]`/`ColumnCount`, `OptionsView`/`OptionsBehavior`/`OptionsCustomize`/`OptionsData`/`OptionsSelection`, `FilterRow`/`FilterBox`/`Filtering`/`FindPanel`, `Preview`, `Navigator`, `Styles`, `Controller` (focus/selection; `Controller.EditingController.Edit`), `ViewData` (records), `ApplyBestFit`, `BeginUpdate`/`EndUpdate`, `CopyToClipboard(ACopyAll)`, `MasterGridRecord` (detail clones) |
| Column (`TcxGridColumn`/`TcxGridDBColumn`) | `DataBinding.FieldName` (DB) / `DataBinding.ValueType`/`ValueTypeClass` (unbound) / `DataBinding.Expression`, `Caption`, `Width`, `Visible`, `Properties`/`PropertiesClass`/`RepositoryItem`, `SortOrder`/`SortIndex`, `GroupIndex` (`-1` = none), `Summary` (`FooterKind`/`GroupKind`/…), `EditValue` (focused record's edit buffer), `Options`, `Styles` |
