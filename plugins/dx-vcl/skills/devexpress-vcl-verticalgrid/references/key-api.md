# Key API — DevExpress ExpressVerticalGrid (VCL)

The main members of the vertical grids, their rows, and row properties.

## When You Need This

- Look up a member of `TcxCustomVerticalGrid` (rows, options, styles, Find Panel, filtering, persistence)
- Look up a row member (`TcxCustomRow`) or a row properties class (`Row.Properties`)

## `TcxCustomVerticalGrid` (all grids)

| Member | Description |
|---|---|
| `Rows` (`TcxVerticalGridRows`) | All rows (`Count`, `Items[]`) |
| `Add(ARowClass)` / `AddChild(AParent, ARowClass)` | Create a top-level / child row; returns `TcxCustomRow` (cast it) |
| `ClearRows` | Delete all rows |
| `FocusedRow`, `RowByName`, `RowByCaption` | Focused row; first row with the given name/caption |
| `FirstRow`/`LastRow`/`NextRow`/`PrevRow` (+ `*VisibleRow`) | Row navigation |
| `FullExpand` / `FullCollapse`, `TopVisibleRowIndex` | Expand/collapse all; vertical scroll position |
| `OptionsView` (`TcxvgOptionsView`) | `PaintStyle`, `RowHeaderWidth`, `ValueWidth`, `CategoryExplorerStyle`, `GridLines`, band options |
| `OptionsBehavior` (`TcxvgOptionsBehavior`) | `AlwaysShowEditor`, `RowSizing`, `HeaderSizing`, `BandSizing`, `RowFiltering`, `CellHints`; DB/virtual: `IncSearch`/`IncSearchItem`, `AllowChangeRecord` |
| `OptionsData` | `Editing` (+ `Appending`/`Deleting`/`Inserting` on DB/virtual grids) |
| `Styles` (`TcxVerticalGridStyles`) | Element styles + `OnGet*Style` events |
| `Customizing` (`TcxVerticalGridCustomizing`) | Customization Form (`Visible`, `ShowCategoryTab`) |
| `FindPanel` (virtual/DB grids only), `ShowFindPanel`/`HideFindPanel` | Find Panel |
| `Filtering`, `FilterBox`, `ScrollbarAnnotations`, `GoToNextScrollbarAnnotation` (virtual/DB grids only) | Row filter popups, filter panel, scrollbar marks |
| `ConditionalFormatting` | Excel-style formatting rules (`Add`, `ShowRulesManagerDialog`) |
| `Images` | Image list for row header images (`Properties.ImageIndex`) |
| `OnDrawBackground`/`OnDrawRowHeader`/`OnDrawValue` | Custom painting |
| `StoreTo*`/`RestoreFrom*` (`IniFile`, `Registry`, `Stream`) | Layout persistence |

## `TcxCustomRow` (all rows)

| Member | Description |
|---|---|
| `Rows`, `Parent`, `Index`, `HasChildren` | Child rows; parent (`nil` = top level; assign to reparent); position in level |
| `Expanded`, `Expand(ARecursive)`, `Collapse(ARecursive)` | Expanded state |
| `MakeVisible` | Expand parents and scroll into view |
| `AbsoluteIndex`, `VisibleIndex`, `Visible`, `Height` | Position/visibility/size |
| `Options` (`TcxRowOptions`) | `Focusing`, `Moving`, `CanMovedToCustomizationForm`, `ShowInCustomizationForm`, `ShowExpandButton` |
| `Styles` | Per-row `Header`/`Content` styles |

## Row properties (`Row.Properties`)

| Class | Key members |
|---|---|
| `TcxCaptionRowProperties` (category rows; base of the editor row properties) | `Caption`, `Hint`, `ImageIndex`, `HeaderAlignmentHorz`/`Vert` |
| `TcxCustomEditorRowProperties` (editor rows, multi editor items) | `EditPropertiesClass`, `EditProperties`, `RepositoryItem`, `DataBinding` (`ValueTypeClass` or, DB rows, `FieldName`; `Expression`), `Value`, `Values[ARecordIndex]`, `ItemLink`/`ItemIndex` (filter/search/data controller), `Options` (`Editing`, `Filtering`, `FilteringWithFindPanel`, `FilterPopup`), `ShowExpressionEditor`, `OnGetEditProperties`/`OnGetEditingProperties`, `OnGetDisplayText`, `OnValidateDrawValue` |
| `TcxMultiEditorRowProperties` | `Editors` — collection of `TcxEditorRowItemProperties` (`TcxDBEditorRowItemProperties` in DB rows) |
