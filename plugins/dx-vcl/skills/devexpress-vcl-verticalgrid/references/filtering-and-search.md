# Filtering, Find Panel, Incremental Search & Scrollbar Annotations — DevExpress ExpressVerticalGrid (VCL)

Everything here applies to `TcxDBVerticalGrid`/`TcxVirtualVerticalGrid` only (`TcxVerticalGrid` has no
`DataController` filter, `Filtering`, `FilterBox`, `FindPanel`, or `ScrollbarAnnotations`). A verified
`.dfm` with these settings: [design-time-dfm-data-aware.md](design-time-dfm-data-aware.md#data-aware-grid-with-filtering-search-and-calculated-rows-verified).

## When You Need This

- Filter in code (`DataController.Filter`, `ItemLink`)
- Row filter buttons and popups, filter panel, Filter Builder, `TcxFilterControl`
- Find Panel
- Incremental search
- Scrollbar annotations

## Filter in Code

`DataController.Filter` (`TcxDataFilterCriteria`, unit `cxFilter` for the enums). A row is identified by
its **`Properties.ItemLink`** (multi editor items: `Properties.Editors[I].ItemLink`). `Root` is a
`TcxFilterCriteriaItemList`; `AddItemList(fboAnd|fboOr|fboNotAnd|fboNotOr)` nests a group.

| Call | Use |
|---|---|
| `Filter.AddItem(AParent, AItemLink, AOperator, AValue, ADisplayText)` | Condition in `AParent` (`nil` = `Root`) |
| `AList.AddItem(AItemLink, AOperator, AValue, ADisplayText)` | Condition in a group |
| `AList.AddExpressionItem(AItemLink, AOperator, AExpression, ADisplayText)` | Compare with an expression (`'[List Price] * 95%'`, `'[To]'`) — rows referenced by caption |
| `Filter.Active := True` | Apply (`BeginUpdate`/`EndUpdate` around several changes) |

Operators (`TcxFilterOperatorKind`): `foEqual`, `foNotEqual`, `foLess`, `foLessEqual`, `foGreater`,
`foGreaterEqual`, `foLike`, `foNotLike`, `foBetween`, `foNotBetween`, `foInList`, `foNotInList`,
`foContains`, `foNotContains`, `foBeginsWith`, `foEndsWith`, and value-less date operators (`AValue = Null`):
`foYesterday`, `foToday`, `foTomorrow`, `foLast7Days`, `foLastWeek`, `foLastMonth`, `foLastYear`, `foInPast`,
`foThisWeek`, `foThisMonth`, `foThisYear`, `foNextWeek`, `foNextMonth`, `foNextYear`, `foInFuture`, ...
`foInList` takes a list variant built with `VarListArrayCreate`/`VarListArrayAddValue` (unit `cxVariants`).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxFilter, cxVariants;
// ...
var
  AList: TcxFilterCriteriaItemList;
  AValue: Variant;
begin
  with cxDBVerticalGrid1.DataController.Filter do
  begin
    BeginUpdate;
    try
      Root.Clear;
      // Price >= 20 AND (DueDate this year OR last year)
      AddItem(nil, rowPrice.Properties.ItemLink, foGreaterEqual, 20, '20');
      AList := Root.AddItemList(fboOr);
      AList.AddItem(rowDueDate.Properties.ItemLink, foThisYear, Null, '');
      AList.AddItem(rowDueDate.Properties.ItemLink, foLastYear, Null, '');
      // Name IN ('New York', 'Boston')
      AValue := VarListArrayCreate('New York');
      VarListArrayAddValue(AValue, 'Boston');
      Root.AddItem(rowCity.Properties.ItemLink, foInList, AValue, 'New York;Boston');
      // Total >= [Unit Price] * 2  (expression operand)
      Root.AddExpressionItem(rowTotal.Properties.ItemLink, foGreaterEqual,
        '[Unit Price] * 2', '[Unit Price] * 2');
      Active := True;
    finally
      EndUpdate;
    end;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxFilter.hpp"
#include "cxVariants.hpp"
// ...
TcxDataFilterCriteria *AFilter = cxDBVerticalGrid1->DataController->Filter;
AFilter->BeginUpdate();
try
{
  AFilter->Root->Clear();
  AFilter->AddItem(NULL, rowPrice->Properties->ItemLink, foGreaterEqual, 20, "20");
  TcxFilterCriteriaItemList *AList = AFilter->Root->AddItemList(fboOr);
  AList->AddItem(rowDueDate->Properties->ItemLink, foThisYear, Null(), "");
  AList->AddItem(rowDueDate->Properties->ItemLink, foLastYear, Null(), "");
  Variant AValue = VarListArrayCreate("New York");
  VarListArrayAddValue(AValue, "Boston");
  AFilter->Root->AddItem(rowCity->Properties->ItemLink, foInList, AValue, "New York;Boston");
  AFilter->Root->AddExpressionItem(rowTotal->Properties->ItemLink, foGreaterEqual,
    "[Unit Price] * 2", "[Unit Price] * 2");
  AFilter->Active = true;
}
__finally
{
  AFilter->EndUpdate();
}
```

***

Display text for a value: `rowPrice.Properties.EditProperties.GetDisplayText(AValue)`. Result:
`DataController.FilteredRecordCount`. Clear: `Filter.Root.Clear` (or `Filter.Clear`).

## Filter UI

| Element | Settings (grid unless noted) |
|---|---|
| Row header filter buttons | `OptionsBehavior.RowFiltering = bTrue` (`TdxDefaultBoolean`, unit `dxCore`; `bDefault` = off); `OptionsView.ShowRowHeaderFilterButtons` (`sfbDefault`, `sfbWhenSelected`, `sfbAlways`); per row `Properties.Options.Filtering = False` hides it |
| Popup kind | `Filtering.RowPopupMode` (`TdxFilterPopupWindowMode`, unit `dxFilterPopupWindow`): `fpmDefault`, `fpmClassic`, `fpmExcel`; per row `Properties.Options.FilterPopupMode` |
| Classic popup | `Filtering.RowPopup`: `MultiSelect` (default `True`), `ApplyMultiSelectChanges` (`fpacImmediately`/`fpacOnButtonClick`, unit `dxFilterValueContainer`), `MRUItemsList`, `MRUItemsListCount`, `FilteredItemsList`, `FilteredItemsListShowFilteredItemsOnly`, `MaxDropDownItemCount`, `DropDownWidth`, `AddValueItems`; per row `Properties.Options.FilterPopup.*` + `FilterPopup.IncrementalFiltering.Enabled` (search box in the popup) |
| Excel-style popup | `Filtering.RowExcelPopup` (unit `dxFilterValueContainer`): `ApplyChanges` (`efacImmediately`/`efacOnTabOrOKButtonClick`), `DateTimeValuesPageType` (`dvptTree`/`dvptList`), `NumericValuesPageType` (`nvptRange`/`nvptList`), `DefaultPage` (`dpValues`/`dpFilters`), `FilteredItemsList`; per row `Properties.Options.ExcelFilterPopup.*` |
| Filter panel | `FilterBox.Visible` (`fvNever` default, `fvNonEmpty`, `fvAlways`), `FilterBox.CriteriaDisplayStyle` (`fcdsText`/`fcdsTokens`, unit `cxFilter`), `FilterBox.Position` (`fpBottom`/`fpTop`), `FilterBox.CustomizeDialog` (button that opens the Filter Builder), `FilterBox.MRUItemsList` |
| Filter Builder dialog | `Filtering.RunCustomizeDialog` (optionally a row's `Properties`); `Filtering.ExpressionEditing = True` lets users type expression operands in it |
| Custom popup values | Row events `Properties.OnGetFilterValues`, `OnUserFiltering`, `OnUserFilteringEx` |

All of these are published — write them in the `.dfm` (`Filtering.RowPopupMode = fpmExcel`,
`Properties.Options.FilterPopup.IncrementalFiltering.Enabled = True` in a row block).

### Embedded Filter Control

`TcxFilterControl` (unit `cxFilterControl`) is a filter-builder panel placed on the form and linked to the
grid in the `.dfm` with `LinkComponent = cxDBVerticalGrid1` (verified). Call `UpdateFilter` after building
`DataController.Filter` in code and `ApplyFilter` to push its criteria to the grid. Full member list (save/load,
display style): the DevExpress Documentation MCP.

## Find Panel

Users type a query to filter (or search) records and highlight matches. Settings: the grid's `FindPanel`
(`TcxControlOptionsFindPanel`); enum types in unit `cxFindPanel` (`fcb*` in `cxCustomData`).

| Aspect | Member |
|---|---|
| Visibility | `FindPanel.DisplayMode`: `fpdmNever` (default), `fpdmManual` (Ctrl+F / `ShowFindPanel`, `HideFindPanel`, `IsFindPanelVisible`), `fpdmAlways` |
| Filter vs. search | `FindPanel.Behavior`: `fcbDefault`/`fcbFilter` (hide non-matching records), `fcbSearch` (keep all records, Prev/Next buttons jump between matches; combine with `ScrollbarAnnotations.Active` to mark matches) |
| Position / layout | `FindPanel.Position`: `fppTop` (default), `fppBottom`; `FindPanel.Layout`: `fplDefault`, `fplCompact` |
| Buttons | `ShowClearButton`, `ShowFindButton` (filter mode), `ShowPreviousButton`, `ShowNextButton` (search mode), `ShowCloseButton` (no effect with `fpdmAlways`) |
| Behavior | `HighlightSearchResults`, `UseExtendedSyntax` (`+` must match, `-` exclude, `%`/`_` wildcards, space separates criteria), `UseDelayedFind` + `ApplyInputDelay` (ms, default 1000), `FocusContentOnApplyFilter`, `ClearFindFilterTextOnClose`, `InfoText`, `MRUItemsListCount` |
| Rows searched | Per row `Properties.Options.FilteringWithFindPanel` (default `True`) |
| Appearance | `Styles.FindPanel`, `Styles.SearchResultHighlight` |
| Search text in code | `DataController.FindCriteria.Text`; events `OnFindCriteriaChanged`, `OnFindPanelVisibilityChanged` |
| Result | `DataController.FilteredRecordCount` (matching records; all: `RecordCount`), `FocusedRecordIndex` |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxFindPanel, cxCustomData;
// ...
cxDBVerticalGrid1.FindPanel.DisplayMode := fpdmManual;
cxDBVerticalGrid1.FindPanel.Behavior := fcbSearch;
cxDBVerticalGrid1.FindPanel.UseExtendedSyntax := True;
rowPhone.Properties.Options.FilteringWithFindPanel := False;   // not searched
cxDBVerticalGrid1.DataController.FindCriteria.Text := 'cali +manager';
cxDBVerticalGrid1.ShowFindPanel;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxFindPanel.hpp"
#include "cxCustomData.hpp"
// ...
cxDBVerticalGrid1->FindPanel->DisplayMode = fpdmManual;
cxDBVerticalGrid1->FindPanel->Behavior = fcbSearch;
cxDBVerticalGrid1->FindPanel->UseExtendedSyntax = true;
rowPhone->Properties->Options->FilteringWithFindPanel = false;
cxDBVerticalGrid1->DataController->FindCriteria->Text = "cali +manager";
cxDBVerticalGrid1->ShowFindPanel();
```

***

## Incremental Search

Users type while a cell of the search row is focused (not editing) and the grid jumps to the first record
whose value starts with the typed text. Set
`OptionsBehavior.IncSearch = True` and `OptionsBehavior.IncSearchItem = <editor row>` (in the `.dfm`:
`OptionsBehavior.IncSearchItem = rowName`); per row `Properties.Options.IncSearch`; highlight style
`Styles.IncSearch`. In code use `DataController.Search` (item index = `Properties.ItemIndex`):

# [Delphi](#tab/tabid-delphi)
```delphi
with cxDBVerticalGrid1.DataController.Search do
begin
  Locate(rowName.Properties.ItemIndex, 'JOHN');  // returns True if found; focuses the record
  LocateNext(True);                              // next match (False = previous)
  // Searching, SearchText, Cancel
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDataControllerSearch *ASearch = cxDBVerticalGrid1->DataController->Search;
ASearch->Locate(rowName->Properties->ItemIndex, "JOHN");
ASearch->LocateNext(true);
```

***

## Scrollbar Annotations

Colored marks on the record scrollbar (records scroll horizontally, so marks sit on the horizontal
scrollbar in Multiple Records View). Settings: `ScrollbarAnnotations` (`.dfm`: `ScrollbarAnnotations.Active = True`).

| Member | Description |
|---|---|
| `ScrollbarAnnotations.Active` | Turns annotations on (default `False`) |
| `ShowErrors` | Records with a validation error (`OnValidateDrawValue` setting `AData.ErrorType` — [inplace-editors.md](inplace-editors.md#validation)) |
| `ShowSearchResults` | Find Panel matches (`FindPanel.Behavior = fcbSearch`) |
| `ShowFocusedRow` | Focused record |
| `CustomAnnotations` | Collection of `TdxCustomScrollbarAnnotation` (`Color: TdxAlphaColor`, `Alignment` `saaNear`/`saaCenter`/`saaFar`/`saaClient`, `Width`, `MinHeight`, `MaxHeight`, `Offset`, `Visible`); fill each with record indexes in `OnPopulateCustomScrollbarAnnotationRowIndexList(Sender; AAnnotationIndex: Integer; ARowIndexList: TdxScrollbarAnnotationRowIndexList)` |
| `OnGetScrollbarAnnotationHint` | `(Sender: TObject; AAnnotationRowIndexLists: TdxScrollbarAnnotationRowIndexLists; var AHint: string)` — hint for the hovered mark |
| `GoToNextScrollbarAnnotation(AKinds, AGoForward = True, AGoOnCycle = False)` | Focus the next/previous annotated record |

Unit `dxScrollbarAnnotations`: kind IDs `dxFocusedRowScrollbarAnnotationID`,
`dxSearchResultScrollbarAnnotationID`, `dxErrorScrollbarAnnotationID` (custom annotations: their collection
index); look of the predefined kinds — global records `dxErrorScrollbarAnnotationStyle`,
`dxSearchResultScrollbarAnnotationStyle`, `dxFocusedRowScrollbarAnnotationStyle` (fields `Color`
(`dxacDefault` = skin color), `Alignment`, `Width`, `MinHeight`, `MaxHeight`, `Offset`) — change them before
the grid paints, then `LookAndFeel.Refresh`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxScrollbarAnnotations, System.StrUtils;

procedure TForm1.cxDBVerticalGrid1GetScrollbarAnnotationHint(Sender: TObject;
  AAnnotationRowIndexLists: TdxScrollbarAnnotationRowIndexLists; var AHint: string);
var
  AList: TdxScrollbarAnnotationRowIndexList;
  ARecordIndex: Integer;
begin
  AHint := '';
  if AAnnotationRowIndexLists.TryGetValue(dxErrorScrollbarAnnotationID, AList) then
    for ARecordIndex in AList do
      AHint := AHint + IfThen(AHint <> '', sLineBreak) +
        VarToStr(rowTaskName.Properties.Values[ARecordIndex]) + ' is overdue';
end;

procedure TForm1.cxDBVerticalGrid1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_F2 then  // F2 / Shift+F2: next / previous error
    cxDBVerticalGrid1.GoToNextScrollbarAnnotation([dxErrorScrollbarAnnotationID], not (ssShift in Shift));
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxScrollbarAnnotations.hpp"

void __fastcall TForm1::cxDBVerticalGrid1GetScrollbarAnnotationHint(TObject *Sender,
  TdxScrollbarAnnotationRowIndexLists *AAnnotationRowIndexLists, UnicodeString &AHint)
{
  AHint = "";
  TdxScrollbarAnnotationRowIndexList *AList;
  if (AAnnotationRowIndexLists->TryGetValue(dxErrorScrollbarAnnotationID, AList))
    for (int I = 0; I < AList->Count; I++)
    {
      if (!AHint.IsEmpty()) AHint += sLineBreak;
      AHint += VarToStr(rowTaskName->Properties->Values[AList->Items[I]]) + " is overdue";
    }
}

void __fastcall TForm1::cxDBVerticalGrid1KeyDown(TObject *Sender, WORD &Key, TShiftState Shift)
{
  if (Key == VK_F2)
  {
    TdxScrollbarAnnotationKinds AKinds;
    AKinds << dxErrorScrollbarAnnotationID;
    cxDBVerticalGrid1->GoToNextScrollbarAnnotation(AKinds, !Shift.Contains(ssShift));
  }
}
```

***
