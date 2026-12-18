# Sorting, Filtering, and Search — DevExpress ExpressQuantumTreeList (VCL)

## When You Need This

- Sort (`SortOrder`, `OnCompare`)
- Filter in code (`Filter.Root.AddItem`, `foInList`)
- Filter drop-downs, panel, Filter Builder, `TcxFilterControl`
- Find Panel
- Incremental search

## Sorting

Sorting preserves the hierarchy: root nodes are sorted, then each node's children, recursively. With multiple sorted columns (order = `SortIndex`), later columns only break ties among siblings. End users: click a header (again to reverse), Shift+click to add a column, Ctrl+click to clear, or use the header context menu.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxCustomData, dxCore;  // dxCore: soAscending, soDescending, soNone (TdxSortOrder = TcxDataSortOrder)

cxTreeList1.BeginUpdate;
try
  cxTreeList1.ClearSorting;
  tlcolBudget.SortOrder := soAscending;
  tlcolLocation.SortOrder := soDescending;
finally
  cxTreeList1.EndUpdate;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->BeginUpdate();
try {
  cxTreeList1->ClearSorting();
  tlcolBudget->SortOrder = soAscending;
  tlcolLocation->SortOrder = soDescending;
}
__finally {
  cxTreeList1->EndUpdate();
}
```

***

Inspect state with `Sorted`, `SortedColumnCount`, `SortedColumns[i]`. Custom order: handle `OnCompare(Sender, ANode1, ANode2, var ACompare: Integer)`, or call `Node.CustomSort(ACompareFunc, ARecurse)` where `ACompareFunc: function(AItem1, AItem2: TcxTreeListNode): Integer`. `Node.AlphaSort(ARecurse)` sorts children alphabetically.

| Property | Default | Description |
|---|---|---|
| `OptionsBehavior.Sorting` | `True` | Header-click sorting |
| `OptionsBehavior.MultiSort` | `True` | Sorting by multiple columns |
| `Column.Options.Sorting` | `True` | Per-column override |

## Filtering in Code

`TreeList.Filter` (`TcxDataFilterCriteria`) holds the criteria; column objects are the item links. Operators come from `cxFilter`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxFilter;  // foLess, foLike, fboOr

cxTreeList1.Filter.BeginUpdate;
try
  cxTreeList1.Filter.Root.Clear;
  cxTreeList1.Filter.Root.AddItem(tlcolBudget, foLess, 100000, '100000');
  with cxTreeList1.Filter.Root.AddItemList(fboOr) do
  begin
    AddItem(tlcolLocation, foLike, 'San%', 'San%');
    AddItem(tlcolLocation, foLike, 'New%', 'New%');
  end;
  cxTreeList1.Filter.Active := True;
finally
  cxTreeList1.Filter.EndUpdate;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxFilter.hpp"

cxTreeList1->Filter->BeginUpdate();
try {
  cxTreeList1->Filter->Root->Clear();
  cxTreeList1->Filter->Root->AddItem(tlcolBudget, foLess, 100000, "100000");
  TcxFilterCriteriaItemList *AList = cxTreeList1->Filter->Root->AddItemList(fboOr);
  AList->AddItem(tlcolLocation, foLike, "San%", "San%");
  AList->AddItem(tlcolLocation, foLike, "New%", "New%");
  cxTreeList1->Filter->Active = true;
}
__finally {
  cxTreeList1->Filter->EndUpdate();
}
```

***

Clear: `Filter.Root.Clear` (or `Filter.Active := False`). Extra per-node logic: `OnFilterNode`. `Filter.AddItem(AParent: TcxFilterCriteriaItemList; AItemLink; AOperatorKind; const AValue: Variant; const ADisplayValue: string)` adds to a given group (`nil` = root). The display text should match the editor's: `Column.Properties.GetDisplayText(AValue)`.

More operators (`cxFilter`): `foEqual`/`foNotEqual`, `foLess`/`foLessEqual`/`foGreater`/`foGreaterEqual`, `foLike`/`foNotLike`, `foContains`/`foNotContains`/`foBeginsWith`/`foEndsWith`, `foBetween`/`foNotBetween`, `foInList`/`foNotInList`, and value-less date operators (`foToday`, `foYesterday`, `foThisWeek`, `foThisMonth`, `foThisYear`, `foLastYear`, `foLast7Days`, ... — pass `Null` and `''`). Value lists for `foInList`/`foBetween` are built with `VarListArrayCreate`/`VarListArrayAddValue` (unit `cxVariants`). **Expression items** compare a column with a formula over other columns (column captions in brackets) — `AddExpressionItem` has the same parameters as `AddItem` (verified):

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxFilter, cxVariants;

var
  AList: TcxFilterCriteriaItemList;
  AValue: Variant;
begin
  cxTreeList1.Filter.BeginUpdate;
  try
    cxTreeList1.Filter.Root.Clear;
    AList := cxTreeList1.Filter.Root.AddItemList(fboOr);
    AList.AddExpressionItem(colSalesPrice, foLessEqual, '[List Price] * 95%', '[List Price] * 95%');
    AList.AddExpressionItem(colSalesPrice, foGreaterEqual, '[List Price] * 105%', '[List Price] * 105%');
    AValue := VarListArrayCreate('New York');
    VarListArrayAddValue(AValue, 'Boston');
    cxTreeList1.Filter.Root.AddItem(colFrom, foInList, AValue, 'New York;Boston');
    cxTreeList1.Filter.AddItem(nil, colSalesDate, foThisYear, Null, '');
    cxTreeList1.Filter.Active := True;
  finally
    cxTreeList1.Filter.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxFilter.hpp"
#include "cxVariants.hpp"

cxTreeList1->Filter->BeginUpdate();
try {
  cxTreeList1->Filter->Root->Clear();
  TcxFilterCriteriaItemList *AList = cxTreeList1->Filter->Root->AddItemList(fboOr);
  AList->AddExpressionItem(colSalesPrice, foLessEqual, "[List Price] * 95%", "[List Price] * 95%");
  AList->AddExpressionItem(colSalesPrice, foGreaterEqual, "[List Price] * 105%", "[List Price] * 105%");
  Variant AValue = VarListArrayCreate("New York");
  VarListArrayAddValue(AValue, "Boston");
  cxTreeList1->Filter->Root->AddItem(colFrom, foInList, AValue, "New York;Boston");
  cxTreeList1->Filter->AddItem(NULL, colSalesDate, foThisYear, Null(), "");
  cxTreeList1->Filter->Active = true;
}
__finally {
  cxTreeList1->Filter->EndUpdate();
}
```

***

`Filtering.ExpressionEditing := True` lets end users edit such expressions in the filter UI. To focus the first node that passes the filter: `if cxTreeList1.AbsoluteVisibleCount > 0 then cxTreeList1.AbsoluteVisibleItems[0].Focused := True` (`AbsoluteVisibleItems` = expanded, non-filtered nodes in display order).

Result of a filter: non-matching nodes are hidden, but **ancestors of a matching node stay visible** (filter `Location = 'Toronto'` still shows `Headquarters` → `Sales` → `Toronto office`); footer/group summaries recalculate over the visible nodes. `Node.Visible` is **not** changed by filtering (stays `True`) — to enumerate or count the nodes that pass, walk the visible chain from the hidden root (after `FullExpand`, since `GetNextVisible` skips collapsed children):

# [Delphi](#tab/tabid-delphi)
```delphi
ACount := 0;
ANode := cxTreeList1.Root.GetNextVisible;  // first visible node (filtered out ones are skipped)
while ANode <> nil do
begin
  Inc(ACount);
  ANode := ANode.GetNextVisible;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
int ACount = 0;
TcxTreeListNode *ANode = cxTreeList1->Root->GetNextVisible();
while (ANode != NULL) {
  ACount++;
  ANode = ANode->GetNextVisible();
}
```

***

## Filter UI

| UI | How |
|---|---|
| Column filter buttons/dropdowns | **Off by default**: `OptionsCustomizing.ColumnFiltering := bTrue` (`TdxDefaultBoolean`, unit `dxCore`; `bDefault` = off). `OptionsView.ShowColumnFilterButtons`: `sfbDefault`, `sfbWhenSelected`, `sfbAlways` (unit `cxLookAndFeelPainters`). Per column: `Column.Options.Filtering` |
| Filter panel (shows the active filter) | `FilterBox.Visible := fvAlways` / `fvNonEmpty` (default `fvNever`; enum in `dxFilterBox`); `FilterBox.CriteriaDisplayStyle := fcdsTokens` (removable tokens) or `fcdsText` (unit `cxFilter`); `FilterBox.TokenCriteria.ItemRemoval` (default `True`) shows a remove button on tokens |
| Filter Builder dialog | `cxTreeList1.Filtering.RunCustomizeDialog;` (C++: `->RunCustomizeDialog()`), the navigator's Filter button, or **(Custom...)** in a filter dropdown |
| Embedded filter editor | A `TcxFilterControl` on the form (below) |

Suppress/replace the dialog with `OnFilterCustomization` or `OnFilterDialogShow`; customize its contents in `OnFilterControlDialogShow`.

### Filter Dropdowns: Classic and Excel-Style

`Filtering.ColumnPopupMode` (`TdxFilterPopupWindowMode`, unit `dxFilterPopupWindow`): `fpmDefault` (= classic),
`fpmClassic` (value list with check boxes), `fpmExcel` (Values/Filters tabs like Excel). Each mode has its own
option set (verified `.dfm`):

```dfm
    FilterBox.CriteriaDisplayStyle = fcdsTokens
    FilterBox.Visible = fvNonEmpty
    Filtering.ColumnExcelPopup.ApplyChanges = efacImmediately
    Filtering.ColumnExcelPopup.DateTimeValuesPageType = dvptTree
    Filtering.ColumnExcelPopup.FilteredItemsList = True
    Filtering.ColumnExcelPopup.NumericValuesPageType = nvptRange
    Filtering.ColumnPopup.ApplyMultiSelectChanges = fpacOnButtonClick
    Filtering.ColumnPopup.MaxDropDownItemCount = 15
    Filtering.ColumnPopupMode = fpmExcel
    OptionsCustomizing.ColumnFiltering = bTrue
    OptionsView.ShowColumnFilterButtons = sfbAlways
    object cxTreeList1Name: TcxTreeListColumn
      Options.FilterPopup.IncrementalFiltering.Enabled = True
```

| Property | Values / default | Description |
|---|---|---|
| `Filtering.ColumnExcelPopup.ApplyChanges` | `efacImmediately` (default), `efacOnTabOrOKButtonClick` | When Excel-popup changes apply |
| `Filtering.ColumnExcelPopup.NumericValuesPageType` | `nvptRange` (default, slider), `nvptList` | Numeric Values page |
| `Filtering.ColumnExcelPopup.DateTimeValuesPageType` | `dvptTree` (default, year/month/day tree), `dvptList` | Date Values page |
| `Filtering.ColumnExcelPopup.DefaultPage` | `dpValues` (default), `dpFilters` | Initial tab |
| `Filtering.ColumnPopup.MultiSelect` | `True` | Check boxes in the classic dropdown |
| `Filtering.ColumnPopup.ApplyMultiSelectChanges` | `fpacImmediately` (default), `fpacOnButtonClick` | Classic: apply on each check or on OK |
| `Filtering.ColumnPopup.MRUItemsList` / `MRUItemsListCount` | `True` / 5 | Recently used filters on top (classic, `MultiSelect = False`) |
| `Filtering.ColumnPopup.MaxDropDownItemCount`, `DropDownWidth` | — | Classic dropdown size |
| `...FilteredItemsList` (both popups) | `False` | List only values present in the currently filtered nodes |
| `Column.Options.FilterPopup.IncrementalFiltering.Enabled` | `False` | Search box in the column's dropdown |

Enum units for code (Delphi `uses`): `fpm*` — `dxFilterPopupWindow`; `efac*`/`nvpt*`/`dvpt*`/`dp*`/`fpac*` — `dxFilterValueContainer` (compile-verified).

### Standalone Filter Control (`TcxFilterControl`)

A filter editor docked on the form instead of a dialog (unit `cxFilterControl`). Link it to the tree list with
`LinkComponent = cxTreeList1` in its `.dfm` block (verified); call `UpdateFilter` after changing `Filter` in code
and `ApplyFilter` to push its criteria to the tree list. Full `.dfm` block and members: the DevExpress Documentation MCP.

## Find Panel

A search box that filters nodes and highlights matches. Settings live in `TreeList.FindPanel` (`TcxControlOptionsFindPanel`):

| Member | Description |
|---|---|
| `FindPanel.DisplayMode` | `fpdmNever` (default), `fpdmManual` (Ctrl+F, or `TreeList.ShowFindPanel`/`HideFindPanel`), `fpdmAlways` (unit `cxFindPanel`) |
| `FindPanel.Behavior` | `fcbDefault`/`fcbFilter` (hide non-matching nodes) or `fcbSearch` (keep all nodes, highlight matches, Previous/Next buttons and F3 move between them; pairs with [scrollbar annotations](customization-and-visual-elements.md#scrollbar-annotations)) — `TcxDataFindCriteriaBehavior`, unit `cxCustomData` |
| `FindPanel.Layout` | `fplDefault` or `fplCompact` (single compact box) |
| `FindPanel.Position` | `fppTop` (default) or `fppBottom` |
| `FindPanel.ApplyInputDelay` | Delay in ms (default 1000) before a typed string is applied when `UseDelayedFind = True` |
| `FindPanel.ClearFindFilterTextOnClose` | Default `True` |
| `FindPanel.HighlightSearchResults`, `UseExtendedSyntax` (`+word` must match, `-word` must not match, `"exact phrase"`), `UseDelayedFind`, `ShowClearButton`/`ShowCloseButton`/`ShowFindButton`, `ShowPreviousButton`/`ShowNextButton` (search behavior), `InfoText`, `MRUItems` | Behavior and contents |
| `TreeList.FindCriteria.Text` | Read/set the search string in code (applies it) |
| `Styles.FindPanel`, `Styles.SearchResultHighlight` | Appearance |
| `Column.Options.FilteringWithFindPanel` | Exclude a column from the search |
| `OnFindPanelVisibilityChanged` | Visibility change event |

## Incremental Search

Typing in a focused cell jumps to the first node whose value in that column starts with the typed text; Ctrl+Down / Ctrl+Up find the next/previous match.

# [Delphi](#tab/tabid-delphi)
```delphi
cxTreeList1.OptionsBehavior.IncSearch := True;               // default False
cxTreeList1.OptionsBehavior.IncSearchItem := tlcolDepartment; // default: focused column
cxTreeList1.OptionsBehavior.ExpandOnIncSearch := True;       // expand collapsed parents of matches
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->OptionsBehavior->IncSearch = true;
cxTreeList1->OptionsBehavior->IncSearchItem = tlcolDepartment;
cxTreeList1->OptionsBehavior->ExpandOnIncSearch = true;
```

***

In code: assign `SearchingText`, advance with `FindNext(AForward)` (returns `False` when nothing more matches), and stop with `CancelSearching`. Searching a column requires its `Options.IncSearch = True` (default). Highlight style: `Styles.IncSearch`.
