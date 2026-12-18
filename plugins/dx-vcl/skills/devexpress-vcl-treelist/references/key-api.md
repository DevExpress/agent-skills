# Key API — DevExpress ExpressQuantumTreeList (VCL)

Units for enums and features, and the main members of the tree list, its nodes, and its columns.

## When You Need This

- Write C++Builder code for a tree list (class references, open arrays, casts)
- Find the unit that declares an enum or feature class (`skSum`, `soAscending`, `foLess`, ...)
- Look up a member of `TcxCustomTreeList`, `TcxTreeListNode`, or `TcxTreeListColumn` before using it

## Units for Enums and Features

| Unit | Purpose |
|---|---|
| `cxCustomData` | Enums used in code: `skSum`/`skCount`... (`TcxSummaryKind`) |
| `dxCore` | `soNone`/`soAscending`/`soDescending` (`TdxSortOrder`; `TcxDataSortOrder` is an alias) |
| `cxFilter` | Filter operators (`foEqual`, `foLess`, `fboOr`, ...) for code-built filters |
| `cxVariants` | `VarListArrayCreate`/`VarListArrayAddValue` (value lists for `foInList`/`foBetween`) |
| `cxFilterControl` | `TcxFilterControl` (embedded filter editor) |
| `dxFilterValueContainer`, `dxFilterPopupWindow` | Filter-dropdown enums: `efac*`, `nvpt*`, `dvpt*`, `fpac*` / `fpmClassic`, `fpmExcel` |
| `dxScrollbarAnnotations` | Scrollbar annotation IDs and list types |
| `dxSpreadSheetConditionalFormattingRules` | Conditional formatting rule classes |

## TcxCustomTreeList (unit `cxTL`, base of all three controls)

| Member | Description |
|---|---|
| `Columns[i]` / `ColumnCount`, `VisibleColumns[i]` / `VisibleColumnCount`, `ColumnByName` | Columns (`TcxDBTreeListColumn` objects in `TcxDBTreeList`) |
| `Bands[i]` | `TcxTreeListBands` collection (`Bands.Add`) |
| `CreateColumn(ABand = nil)` / `DeleteAllColumns` | Create a column (optionally in a band) / remove all |
| `Items[i]` / `Count` | Root-level nodes only |
| `AbsoluteItems[i]` / `AbsoluteCount` | All nodes at any level (there is **no** `Nodes` property) |
| `Root` | Hidden parent of root-level nodes (`Level = -1`) |
| `FocusedNode` / `FocusedColumn` / `TopNode` | Focus and the topmost visible node |
| `Selections[i]` / `SelectionCount`, `SelectAll`, `ClearSelection`, `DeleteSelection` | Selection |
| `FullExpand` / `FullCollapse` | Expand/collapse the whole tree |
| `BeginUpdate` / `EndUpdate` | Batch changes |
| `Filter`, `Filtering`, `FindPanel`, `SearchingText` | Filtering and search |
| `OptionsData` / `OptionsBehavior` / `OptionsSelection` / `OptionsView` / `OptionsCustomizing` | Option groups |
| `Styles`, `LookAndFeel`, `Images` / `StateImages`, `Preview` | Appearance |

## TcxTreeListNode (unit `cxTL`)

| Member | Description |
|---|---|
| `Values[Column.ItemIndex]` / `Texts[...]` | Cell value (Variant) / display string |
| `AssignValues([...])` | All values in one call |
| `TcxTreeList.AddChild(AParent)` / `Node.AddChild` | Add a child node (unbound only); also `Add`, `Insert`, `AddChildFirst` |
| `Parent`, `Items[i]`, `Count`, `Level`, `AbsoluteIndex` | Hierarchy |
| `Expanded`, `Expand(Recurse)`, `Collapse(Recurse)`, `HasChildren` | Expansion |
| `Focused`, `Selected`, `MakeVisible`, `Visible`, `IsHidden`, `Height` | State (`Visible` ignores filtering; `IsHidden` = hidden by `Visible` or a filter — or walk `Root.GetNextVisible`) |
| `FooterSummaryValues[i]` / `FooterSummaryTexts[i]` | Summary results: on `TreeList.Root` = footer (i over all columns' footer items), on a parent = its group footer |
| `Delete` / `DeleteChildren` | Remove node / its children |
| `ImageIndex`, `SelectedIndex`, `StateIndex`, `OverlayIndex`, `OverlayStateIndex` | Images (unbound) |
| `Checked`, `CheckState`, `CheckGroupType` | Check boxes (with `OptionsView.CheckGroups`) |
| `Data` | User pointer |

## TcxTreeListColumn / TcxDBTreeListColumn (units `cxTL` / `cxDBTL`)

| Member | Description |
|---|---|
| `Caption.Text` / `Caption.Glyph` | Header caption/glyph |
| `ItemIndex` | Stable data index for `Node.Values` (unlike `Index`) |
| `Position.BandIndex` / `.ColIndex` / `.RowIndex` | Location within bands |
| `DataBinding.ValueTypeClass` (unbound) / `DataBinding.FieldName` (DB) | Data type / bound field |
| `PropertiesClass` / `Properties` / `RepositoryItem` | In-place editor (any ExpressEditors editor) |
| `Options` (`Editing`, `Focusing`, `Sorting`, `Footer`, `GroupFooter`, ...) | Per-column options |
| `SortOrder` (`TcxDataSortOrder`) / `SortIndex` | Sorting |
| `Summary.FooterSummaryItems` / `.GroupFooterSummaryItems` | Summaries |
| `Visible`, `Width`, `ApplyBestFit`, `OnGetDisplayText` | Layout / display text |
| `DataBinding.Expression`, `Values[ANode]` | Calculated column / value by node |

## C++Builder Idioms

create runtime controls with `new TcxTreeList(this)` and set `Parent`; use `__classid(TcxStringValueType)` for `ValueTypeClass` and `__classid(TcxLookupComboBoxProperties)` for `PropertiesClass`. Open-array parameters (`AssignValues`) take a `Variant` array via `EXISTINGARRAY(arr)` or `(arr, count - 1)`. Casts: `(TcxDBTreeListColumn*)ADBTreeList->CreateColumn()`; enum values (`skSum`, `soAscending`, `tlbfLeft`) need no extra include beyond the control's header.
