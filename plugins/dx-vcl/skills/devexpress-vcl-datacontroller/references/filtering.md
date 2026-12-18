# Filtering

`DataController.Filter` is a `TcxDataFilterCriteria` (unit `cxCustomData`; bound mode:
`TcxDBDataFilterCriteria`, unit `cxDBData`), both descending from `TcxFilterCriteria` (unit `cxFilter`).
It holds a tree of conditions you can build in code, independent of any filter UI.

| Member | Notes |
|---|---|
| `AddItem(AParent, AItemLink, AOperatorKind, AValue, ADisplayValue)` | `AParent = nil` adds at the root; `AItemLink` = the column/item |
| `Root: TcxFilterCriteriaItemList` | `Root.AddItem(AItemLink, AOperatorKind, AValue, ADisplayValue)`, `Root.Clear` |
| `Root.BoolOperatorKind` | How the list's conditions combine: `fboAnd` (default) or `fboOr` (unit `cxFilter`) |
| `Root.AddItemList(ABoolOperatorKind): TcxFilterCriteriaItemList` | Nested bracket group, for example `A AND (B OR C)`; add conditions to the returned list |
| `Active` | **Default `False`** — set `True` to apply the criteria |
| `FilterText` (read-only, public) | Readable text of the criteria, for example `(Amount > 50) AND ((Region = 'North') OR (Category = 'Dairy'))` |
| `Clear`, `BeginUpdate`/`EndUpdate` | Reset / batch changes |
| `PercentWildcard` (`'%'`), `UnderscoreWildcard` (`'_'`) | `foLike` wildcards: any number of chars / exactly one char |
| `OnGetValueList` (`TcxDataFilterCriteria`) | Customize the value list offered for an item |
| `OnBeforeChange` (`TcxDBDataFilterCriteria`) | Receives generated filter text (bound mode) |

## When You Need This

- Filter conditions in code (`Filter.AddItem`, `Root.AddItem`), OR and nested groups, operators (`foBetween`, `foInList`, …), expressions, activating a filter

## Operators (`TcxFilterOperatorKind`)

`foEqual`, `foNotEqual`, `foLess`, `foLessEqual`, `foGreater`, `foGreaterEqual`, `foLike`,
`foNotLike`, `foBetween`, `foNotBetween`, `foInList`, `foNotInList`, `foContains`, `foNotContains`,
`foBeginsWith`, `foEndsWith`, and date-relative `foYesterday`, `foToday`, `foTomorrow`,
`foLast7Days`, `foLastWeek`, `foLast14Days`, `foLastTwoWeeks`, `foLast30Days`, `foLastMonth`,
`foLastYear`, `foInPast`, `foThisWeek`, `foThisMonth`, `foThisYear`, `foNext7Days`, `foNextWeek`,
`foNext14Days`, `foNextTwoWeeks`, `foNext30Days`, `foNextMonth`, `foNextYear`, `foInFuture`.
Date-relative operators ignore the value and display value (pass `Null`/`''`).
`foBetween` needs a two-element variant array; `foInList` a variant array of values.

## Simple, Date-Relative, Range, and List Conditions

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxFilter, cxVariants; // cxVariants: VarBetweenArrayCreate
var
  V: Variant;
  d1, d2: TDateTime;
begin
  with cxGrid1DBTableView1.DataController.Filter do
  begin
    BeginUpdate;
    try
      // ID = 101
      AddItem(nil, cxGrid1DBTableView1ID, foEqual, 101, '101');
      // date-relative: value ignored
      AddItem(nil, cxGrid1DBTableView1PurchaseDate, foYesterday, Null, '');
      // inclusive range
      d1 := EncodeDate(2000, 1, 1);
      d2 := EncodeDate(2000, 1, 3);
      AddItem(nil, cxGrid1DBTableView1PurchaseDate, foBetween,
        VarBetweenArrayCreate(d1, d2), DateToStr(d1) + ';' + DateToStr(d2));
      // membership
      V := VarArrayCreate([0, 2], varVariant);
      V[0] := 1; V[1] := 2; V[2] := 3;
      AddItem(nil, cxGrid1DBTableView1ID, foInList, V, '(1, 2, 3)');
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
#include "cxVariants.hpp" // VarBetweenArrayCreate

TcxDataFilterCriteria *AFilter = cxGrid1DBTableView1->DataController->Filter;
AFilter->BeginUpdate();
try {
  AFilter->AddItem(NULL, cxGrid1DBTableView1ID, foEqual, 101, "101");
  AFilter->AddItem(NULL, cxGrid1DBTableView1PurchaseDate, foYesterday, Null(), "");
  TDateTime d1 = EncodeDate(2000, 1, 1);
  TDateTime d2 = EncodeDate(2000, 1, 3);
  AFilter->AddItem(NULL, cxGrid1DBTableView1PurchaseDate, foBetween,
    VarBetweenArrayCreate(d1, d2), DateToStr(d1) + ";" + DateToStr(d2));
  int Bounds[2] = {0, 2};
  Variant V = VarArrayCreate(Bounds, 1, varVariant);
  V.PutElement(1, 0); V.PutElement(2, 1); V.PutElement(3, 2);
  AFilter->AddItem(NULL, cxGrid1DBTableView1ID, foInList, V, "(1, 2, 3)");
  AFilter->Active = true;
} __finally {
  AFilter->EndUpdate();
}
```

***

## Expression Conditions and List Values

- `AddExpressionItem(AItemLink, AOperatorKind, AExpression, ADisplayValue)` (on `Filter.Root` or any item
  list; `Filter.AddExpressionItem(AParent, …)` takes the parent list first) compares an item with an
  expression instead of a constant, e.g. `Root.AddExpressionItem(tvOrdersSalesPrice, foLessEqual,
  '[List Price] * 95%', '[List Price] * 95%')`. The expression uses the calculated-column syntax (`[Caption]`
  references).
- `VarListArrayCreate(AValue)` / `VarListArrayAddValue(var V, AValue)` (unit `cxVariants`) build the value list
  for `foInList`/`foNotInList` without a manual `VarArrayCreate`.

## OR Conditions and Nested Groups

`Amount > 50 AND (Region = 'North' OR Category = 'Dairy')`. Check the result with `FilteredRecordCount`.

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AList: TcxFilterCriteriaItemList; // unit cxFilter
begin
  with tvSales.DataController.Filter do
  begin
    BeginUpdate;
    try
      Root.Clear;
      Root.BoolOperatorKind := fboAnd;           // fboOr: any root condition matches
      Root.AddItem(tvSalesAmount, foGreater, 50, '50');
      AList := Root.AddItemList(fboOr);          // bracket group
      AList.AddItem(tvSalesRegion, foEqual, 'North', 'North');
      AList.AddItem(tvSalesCategory, foEqual, 'Dairy', 'Dairy');
      Active := True;
    finally
      EndUpdate;
    end;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDataFilterCriteria *AFilter = tvSales->DataController->Filter;
AFilter->BeginUpdate();
try {
  AFilter->Root->Clear();
  AFilter->Root->BoolOperatorKind = fboAnd;
  AFilter->Root->AddItem(tvSalesAmount, foGreater, 50, "50");
  TcxFilterCriteriaItemList *AList = AFilter->Root->AddItemList(fboOr);
  AList->AddItem(tvSalesRegion, foEqual, "North", "North");
  AList->AddItem(tvSalesCategory, foEqual, "Dairy", "Dairy");
  AFilter->Active = true;
} __finally {
  AFilter->EndUpdate();
}
```

***

## Custom Wildcards for `foLike`

Set the wildcard before adding the condition.

# [Delphi](#tab/tabid-delphi)
```delphi
FDataController.Filter.PercentWildcard := '*';     // UnderscoreWildcard := '?' works the same way
FDataController.Filter.BeginUpdate;
try
  FDataController.Filter.Root.Clear;
  FDataController.Filter.Root.AddItem(DBTableView1Customer, foLike, 'Mc*', 'Mc...');
  // with UnderscoreWildcard = '?': AddItem(DBTableView1Customer, foLike, '?an?', '.an.')
finally
  FDataController.Filter.EndUpdate;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
FDataController->Filter->PercentWildcard = L'*';
FDataController->Filter->BeginUpdate();
try {
  FDataController->Filter->Root->Clear();
  FDataController->Filter->Root->AddItem(DBTableView1Customer, foLike, "Mc*", "Mc...");
} __finally {
  FDataController->Filter->EndUpdate();
}
```

***

## Customize a Filter Value List (`OnGetValueList`)

`TcxDataFilterValueList` members: `FindItemByValue(AValue)`, `FindItemByKind(AKind)`,
`Delete(AIndex)`, `Add(AKind, AValue, ADisplayText, ANoSorting)`. Kinds (`TcxFilterValueItemKind`,
unit `cxFilter`): `fviAll`, `fviCustom`, `fviBlanks`, `fviNonBlanks`, `fviUser`, `fviUserEx`,
`fviValue`, `fviMRU`, `fviMRUSeparator`, `fviSpecial`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.DBTableView1DataControllerFilterGetValueList(
  Sender: TcxFilterCriteria; AItemIndex: Integer; AValueList: TcxDataFilterValueList);
var
  AIndex: Integer;
begin
  if AItemIndex = DBTableView1EmpNo.Index then
  begin
    AIndex := AValueList.FindItemByValue(2);
    if AIndex <> -1 then
      AValueList.Delete(AIndex);
    AIndex := AValueList.FindItemByKind(fviCustom);
    if AIndex <> -1 then
      AValueList.Delete(AIndex);
  end;
  if AItemIndex = DBTableView1SaleDate.Index then
    AValueList.Add(fviUser, '', 'Filter TODAY', True);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::DBTableView1DataControllerFilterGetValueList(
  TcxFilterCriteria *Sender, int AItemIndex, TcxDataFilterValueList *AValueList)
{
  if (AItemIndex == DBTableView1EmpNo->Index) {
    int AIndex = AValueList->FindItemByValue(2);
    if (AIndex != -1)
      AValueList->Delete(AIndex);
    AIndex = AValueList->FindItemByKind(fviCustom);
    if (AIndex != -1)
      AValueList->Delete(AIndex);
  }
  if (AItemIndex == DBTableView1SaleDate->Index)
    AValueList->Add(fviUser, "", "Filter TODAY", true);
}
```

***

## Route Bound-Mode Filter Text into a Query (`OnBeforeChange`)

`Query1.SQL` lines 0–1 hold `SELECT * FROM ...`; line 2 receives the `WHERE` clause.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.DBTableView1DataControllerFilterBeforeChange(
  Sender: TcxDBDataFilterCriteria; ADataSet: TDataSet; const AFilterText: string);
begin
  Query1.DisableControls;
  try
    Query1.Active := False;
    if AFilterText <> '' then
      Query1.SQL[2] := 'WHERE ' + AFilterText
    else
      Query1.SQL[2] := '';
    Query1.Active := True;
  finally
    Query1.EnableControls;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::DBTableView1DataControllerFilterBeforeChange(
  TcxDBDataFilterCriteria *Sender, TDataSet *ADataSet, const String AFilterText)
{
  Query1->DisableControls();
  try {
    Query1->Active = false;
    Query1->SQL->Strings[2] = (AFilterText != "") ? String("WHERE ") + AFilterText : String();
    Query1->Active = true;
  } __finally {
    Query1->EnableControls();
  }
}
```

***

## Troubleshooting

- **Conditions exist but nothing is filtered**: `Filter.Active` is `False`.
- **Too few records with several conditions**: `Root` combines them with AND; set `Root.BoolOperatorKind := fboOr` or use `Root.AddItemList(fboOr)`.
- **Type error with `foBetween`/`foInList`**: pass a variant array (`VarBetweenArrayCreate`/`VarArrayCreate`).
- **Custom wildcard ignored**: set `PercentWildcard`/`UnderscoreWildcard` before adding the condition.
