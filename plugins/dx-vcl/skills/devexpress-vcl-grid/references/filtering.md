# Filtering — DevExpress ExpressQuantumGrid (VCL)

Applying filters in code, and the grid's filter UI elements (Filter Row, Filter Panel, Filter
Dropdown, Filter Builder Dialog). See
[grouping-sorting-and-navigation.md](grouping-sorting-and-navigation.md) for grouping and sorting.

## When You Need This

- Filter in code (`Filter.Root`), Filter Row, filter drop-downs, Filter Builder, Excel-style popups, `TcxFilterControl`, date grouping (`DateTimeHandling`)

## Applying a Filter in Code

The base filter object is `View.DataController.Filter` (`TcxDataFilterCriteria`/
`TcxDBDataFilterCriteria`). Build complex conditions through `Filter.Root` (a
`TcxFilterCriteriaItemList`) with `Clear`, `BoolOperatorKind`, and `AddItem(column, operator, value,
displayValue)`:

# [Delphi](#tab/tabid-delphi)
```delphi
const
  cExpressQuantumGridID = 3;
  cXtraGridID = 7;
procedure TForm1.SetOnlyGridsFilter;
begin
  with tvCustomers.DataController.Filter.Root do
  begin
    Clear;
    BoolOperatorKind := fboOr;
    AddItem(tvCustomersPRODUCTID, foEqual, cExpressQuantumGridID, 'ExpressQuantumGrid');
    AddItem(tvCustomersPRODUCTID, foEqual, cXtraGridID, 'XtraGrid');
  end;
  tvCustomers.DataController.Filter.Active := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
const int cExpressQuantumGridID = 3, cXtraGridID = 7;
void TForm1::SetOnlyGridsFilter()
{
  TcxFilterCriteriaItemList *root = tvCustomers->DataController->Filter->Root;
  root->Clear();
  root->BoolOperatorKind = fboOr;
  root->AddItem(tvCustomersPRODUCTID, foEqual, cExpressQuantumGridID, "ExpressQuantumGrid");
  root->AddItem(tvCustomersPRODUCTID, foEqual, cXtraGridID, "XtraGrid");
  tvCustomers->DataController->Filter->Active = true;
}
```

***

`Filter.Active` (default `False`) applies the criteria. `Root` holds `TcxFilterCriteriaItem` conditions
(item, `TcxFilterOperatorKind` operator — `foEqual`/`foNotEqual`/`foLess`/`foLessEqual`/`foGreater`/
`foGreaterEqual`/`foLike`/`foNotLike`/`foContains`/`foBetween`/`foInList`, unit `cxFilter` — value,
display text). Do not confuse with `TDataSet.Filter`.

Nested AND/OR group — `AddItemList(boolOperator)` returns the child `TcxFilterCriteriaItemList`:

# [Delphi](#tab/tabid-delphi)
```delphi
// (Country = 'Germany' OR Country = 'France') AND Amount > 90
with tvOrders.DataController.Filter do
begin
  BeginUpdate;
  try
    Root.Clear;
    Root.BoolOperatorKind := fboAnd;
    with Root.AddItemList(fboOr) do
    begin
      AddItem(tvOrdersCountry, foEqual, 'Germany', 'Germany');
      AddItem(tvOrdersCountry, foEqual, 'France', 'France');
    end;
    Root.AddItem(tvOrdersAmount, foGreater, 90, '90');
    Active := True;
  finally
    EndUpdate;
  end;
end;
tvOrders.FilterBox.Visible := fvAlways;  // Filter Panel: fvNonEmpty (default)/fvAlways/fvNever
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDataFilterCriteria *filter = tvOrders->DataController->Filter;
filter->BeginUpdate();
try {
  filter->Root->Clear();
  filter->Root->BoolOperatorKind = fboAnd;
  TcxFilterCriteriaItemList *countries = filter->Root->AddItemList(fboOr);
  countries->AddItem(tvOrdersCountry, foEqual, "Germany", "Germany");
  countries->AddItem(tvOrdersCountry, foEqual, "France", "France");
  filter->Root->AddItem(tvOrdersAmount, foGreater, 90, "90");
  filter->Active = true;
}
__finally { filter->EndUpdate(); }
tvOrders->FilterBox->Visible = fvAlways;
```

***

Result counts: `DataController.FilteredRecordCount` (records passing the filter; `RecordCount` stays the
total), `ViewData.RowCount` (visible rows, incl. group rows).

**Custom item in a column's filter dropdown** (`OnGetFilterValues` adds it; `OnUserFiltering` fires
when it is picked; `fviUserEx` items + `OnUserFilteringEx` can be combined in multi-select popups):

# [Delphi](#tab/tabid-delphi)
```delphi
const cOnlyGrids = 100;

procedure TForm1.tvCustomersPRODUCTIDGetFilterValues(Sender: TcxCustomGridTableItem;
  AValueList: TcxDataFilterValueList);
begin
  AValueList.Add(fviUser, cOnlyGrids, 'ONLY GRIDS', True);
end;

procedure TForm1.tvCustomersPRODUCTIDUserFiltering(Sender: TcxCustomGridTableItem;
  const AValue: Variant; const ADisplayText: string);
begin
  if AValue = cOnlyGrids then
    SetOnlyGridsFilter;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
const int cOnlyGrids = 100;

void __fastcall TForm1::tvCustomersPRODUCTIDGetFilterValues(TcxCustomGridTableItem *Sender,
  TcxDataFilterValueList *AValueList)
{
  AValueList->Add(fviUser, cOnlyGrids, "ONLY GRIDS", true);
}

void __fastcall TForm1::tvCustomersPRODUCTIDUserFiltering(TcxCustomGridTableItem *Sender,
  const Variant &AValue, const UnicodeString ADisplayText)
{
  if (AValue == cOnlyGrids)
    SetOnlyGridsFilter();
}
```

***

Date operators, value lists, expressions, and MRU filters: [filter-operators-and-mru.md](filter-operators-and-mru.md).

### Standalone Filter Control

`TcxFilterControl` (unit `cxFilterControl`, ExpressEditors) is the Filter Builder embedded on a form. Bind it to a
View with `LinkComponent = tvOrders` in the `.dfm`; `UpdateFilter` reloads it after you change the View's filter in
code, `ApplyFilter` pushes its criteria to the View. The control's full member list: the DevExpress Documentation MCP.

## Typical Filter UI Setup (Table View)

# [Delphi](#tab/tabid-delphi)
```delphi
// uses cxFilter, dxFilterPopupWindow;  (foContains, fcdsTokens; fpmExcel)
tvEmployees.FilterRow.Visible := True;
tvEmployees.FilterRow.OperatorCustomization := True;     // Users pick the operator per cell
tvEmployeesLastName.Options.FilterRowOperator := foContains;
tvEmployees.OptionsView.ShowColumnFilterButtons := sfbAlways; // sfbDefault/sfbWhenSelected/sfbAlways
tvEmployees.Filtering.ColumnPopupMode := fpmExcel;        // Excel-style dropdowns
tvEmployees.FilterBox.CriteriaDisplayStyle := fcdsTokens;  // Filter Panel shows tokens
```

# [C++](#tab/tabid-cpp)
```cpp
// #include "cxFilter.hpp", "dxFilterPopupWindow.hpp" (+ #pragma link for each)
tvEmployees->FilterRow->Visible = true;
tvEmployees->FilterRow->OperatorCustomization = true;
tvEmployeesLastName->Options->FilterRowOperator = foContains;
tvEmployees->OptionsView->ShowColumnFilterButtons = sfbAlways;
tvEmployees->Filtering->ColumnPopupMode = fpmExcel;
tvEmployees->FilterBox->CriteriaDisplayStyle = fcdsTokens;
```

***

Header filter buttons as smart tags: `OptionsView.HeaderFilterButtonShowMode = fbmSmartTag` (`fbmDefault`/`fbmButton`;
unit `cxLookAndFeelPainters`). Search box inside a column's drop-down: column `Options.FilteringPopupIncrementalFiltering
= True` (+ `Options.FilteringPopupIncrementalFilteringOptions = [ifoHighlightSearchText, ifoUseContainsOperator]`,
unit `cxTextEdit`).

### Font of the Filter Drop-Down (verified)

The drop-down's value list has its own style. Set it in the column's `OnGetFilterValues` (it runs while the popup
opens, so the container exists); `FilterValueContainer` is a protected member of `TdxFilterPopupWindow`, reached with
an access class. Assign the handler to every column whose drop-down should follow the cell font.

# [Delphi](#tab/tabid-delphi)
```delphi
// uses dxFilterPopupWindow, dxFilterValueContainer, cxStyles, cxGraphics;
type
  TdxFilterPopupWindowAccess = class(TdxFilterPopupWindow);

procedure TForm1.tvSalesRegionGetFilterValues(Sender: TcxCustomGridTableItem;
  AValueList: TcxDataFilterValueList);
var
  AParams: TcxViewParams;
  AContainer: TdxCustomFilterValueContainer;
begin
  Sender.Styles.GetContentParams(nil, AParams);  // the column's cell style
  AContainer := TdxFilterPopupWindowAccess(Sender.GridView.Controller.FilterPopup).FilterValueContainer;
  if AContainer <> nil then
  begin
    AContainer.Style.Font := AParams.Font;
    AContainer.Style.TextColor := AParams.TextColor;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// #include "dxFilterPopupWindow.hpp", "dxFilterValueContainer.hpp" (+ #pragma link)
class TdxFilterPopupWindowAccess : public TdxFilterPopupWindow
{
public:
  TdxCustomFilterValueContainer *GetContainer() { return FilterValueContainer; }
};

void __fastcall TForm1::tvSalesRegionGetFilterValues(TcxCustomGridTableItem *Sender,
  TcxDataFilterValueList *AValueList)
{
  TcxViewParams AParams;
  Sender->Styles->GetContentParams(NULL, AParams);
  TdxCustomFilterValueContainer *AContainer = static_cast<TdxFilterPopupWindowAccess *>(
    (TdxFilterPopupWindow *)Sender->GridView->Controller->FilterPopup)->GetContainer();
  if (AContainer)
  {
    AContainer->Style->Font = AParams.Font;
    AContainer->Style->TextColor = AParams.TextColor;
  }
}
```

***

## Filter UI Elements

| Element | What it is | Key properties |
|---|---|---|
| **Filter Row** | An in-place-editor row under the column headers, an alternative to filter dropdowns | `FilterRow.Visible`; update timing through `FilterRow.ApplyChanges` (`fracOnCellExit`/`fracImmediately`/`fracDelayed` with `FilterRow.ApplyInputDelay`) |
| **Filter Panel** | The strip showing the applied filter's description, with a checkbox and clear button | `FilterBox.Visible` (`fvNonEmpty`/`fvAlways`/`fvNever`); display style through `FilterBox.CriteriaDisplayStyle` (`fcdsText` or `fcdsTokens`); `FilterBox.CustomizeDialog` shows the "Customize" button that opens the Filter Builder Dialog |
| **Filter Dropdown** | The per-column popup listing unique values plus `(All)`/`(Custom...)`/`(Blanks)`/`(NonBlanks)` | Visibility through `OptionsCustomize.ColumnFiltering` (Table View) or `Options.Filtering`/`Options.FilteringPopup` (column); style through `ColumnPopupMode` (`fpmClassic`/`fpmExcel`/`fpmDefault`) |
| **Filter Builder Dialog** | Full dialog for unlimited nested AND/OR/NOT conditions across any column, with save/load to `.flt` files | Invoked with `View.Filtering.RunCustomizeDialog` (no column argument) |
| **Custom Filter Dialog** | Lightweight single-column dialog limited to 1-2 conditions | Invoked with `Filtering.RunCustomizeDialog(column)` — falls back to the Filter Builder Dialog if the filter cannot be represented with one column |
| **Filter MRU List Button** | Reapplies a previously used filter criteria from a chronological list | Shown on the filter panel once 2 or more unique criteria have been applied and `FilterBox.CriteriaDisplayStyle = fcdsText`; sized through `FilterBox.MRUItemsListDropDownCount`/`Filtering.MRUItemsListCount` |

## Excel-Style Filter Dropdown Customization

Configured on the Table View's `Filtering` property (`TcxGridTableFiltering`):

| Property | Description |
|---|---|
| `ColumnPopupMode` | `fpmClassic`/`fpmExcel`/`fpmDefault` — switches the whole View between the classic and Excel-style popup |
| `ColumnExcelPopup.DateTimeValuesPageType` / `NumericValuesPageType` | Values page for date (`dvptDefault`/`dvptTree`/`dvptList`) / numeric (`nvptDefault`/`nvptRange`/`nvptList`) columns; enums in unit `dxFilterValueContainer` |
| `ColumnExcelPopup.ApplyChanges` | `efacDefault`/`efacImmediately`/`efacOnTabOrOKButtonClick` |
| `FilterBox.TokenCriteria.ItemRemoval` (on `FilterBox`, not `Filtering`) | `False` hides the delete button on Filter Panel tokens (`fcdsTokens`) |
| `ColumnFilteredItemsList` / `ColumnFilteredItemsListShowFilteredItemsOnly` | Whether the popup lists all values or only currently filtered ones |
| `ColumnMRUItemsList` / `ColumnMRUItemsListCount` | Per-column MRU list in the filter dropdown |
| `ColumnAddValueItems` | Boolean (default `True`): whether column value items (`fviValue`) are listed in filter dropdowns; set `False` for large datasets (per column: `Options.FilteringAddValueItems`) |

## Programmatic Filter Row/Panel Notes

String-field filtering in the Filter Row uses LIKE semantics with wildcards from
`DataController.Filter.PercentWildcard`/`UnderscoreWildcard`; case sensitivity is controlled by the
`fcoCaseInsensitive` flag on `DataController.Filter.Options`.
