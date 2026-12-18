# Custom Summaries, Detail Footers, and Reading Values — DevExpress ExpressQuantumGrid (VCL)

Custom aggregates, footer values computed from other totals, null handling, footers in detail Views, and reading
summary values in code. Creating footer/group summaries and their `.dfm`: [summaries.md](summaries.md).

## When You Need This

- A footer value that is not a plain Sum/Average/Count (a ratio of two totals, a weighted value)
- Leave empty cells out of an average; format a computed footer value
- Per-master totals in a detail View, read from the master; read footer/group values in code

## Custom Summary Events

| Event (owner) | Delphi signature |
|---|---|
| `OnSummary` (`TcxDataSummaryItems`: `DataController.Summary.FooterSummaryItems`, `DefaultGroupSummaryItems`, `SummaryGroups[I].SummaryItems`; assign in code) | `(ASender: TcxDataSummaryItems; Arguments: TcxSummaryEventArguments; var OutArguments: TcxSummaryEventOutArguments)` — fires per record while a value is calculated |
| `OnAfterSummary` (`TcxDataSummary`; `.dfm` line `DataController.Summary.OnAfterSummary = …` in the View block) | `(ASender: TcxDataSummary)` — fires after all values are calculated |

Members (unit `cxCustomData`): `Arguments.RecordIndex`, `Arguments.SummaryItem`; `OutArguments.Value` (the
record's value), `SummaryValue`, `CountValue`, `Done` (`True` = the record is handled; leave it out of the default
calculation). A common `OnSummary` use: several footer items per column (positive/negative/grand total) with
`OptionsView.FooterMultiSummaries := True`, telling them apart by `Arguments.SummaryItem.Tag`. In `OnAfterSummary`,
read `ASender.FooterSummaryValues[I]`, `ASender.GroupSummaryValues[…]`, `ASender.DataController.Groups`, and write
`ASender.FooterSummaryValues[I]`.

**Empty cells**: `DataController.Summary.Options = [soNullIgnore]` leaves `Null` values out of averages instead of
counting them as 0 (verified: 10, 20, empty → average 15). The option set also holds `soSelectedRecords`.

## A Footer Value Computed From Other Totals

Population density = total population ÷ total area (not the average of each row's density): a footer item with
`Kind = skNone` (the default, so the `.dfm` omits it) on its own column, filled in `OnAfterSummary` (verified). A
`skNone` item **ignores `Format`** and shows the raw value: format it in the item's `OnGetText`.

```dfm
    object tvStates: TcxGridDBTableView
      DataController.DataSource = dsStates
      DataController.Summary.FooterSummaryItems = <
        item
          Kind = skSum
          Column = tvStatesPopulation
        end
        item
          Kind = skSum
          Column = tvStatesArea
        end
        item
          OnGetText = tvStatesDensityFooterGetText
          Column = tvStatesDensity
        end>
      DataController.Summary.Options = [soNullIgnore]
      DataController.Summary.OnAfterSummary = tvStatesSummaryAfterSummary
      OptionsView.Footer = True
      object tvStatesPopulation: TcxGridDBColumn
        DataBinding.FieldName = 'Population'
      end
      object tvStatesArea: TcxGridDBColumn
        DataBinding.FieldName = 'Area'
      end
      object tvStatesDensity: TcxGridDBColumn
        Caption = 'Density'
        DataBinding.ValueType = 'Float'
      end
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvStatesSummaryAfterSummary(ASender: TcxDataSummary);
var
  AArea: Variant;
begin
  AArea := ASender.FooterSummaryValues[1];  // Item indexes as in FooterSummaryItems
  if VarIsNull(AArea) or (AArea = 0) then
    ASender.FooterSummaryValues[2] := Null
  else
    ASender.FooterSummaryValues[2] := ASender.FooterSummaryValues[0] / AArea;
end;

procedure TForm1.tvStatesDensityFooterGetText(Sender: TcxDataSummaryItem; const AValue: Variant;
  AIsFooter: Boolean; var AText: string);
begin
  if not VarIsNull(AValue) then
    AText := 'Density: ' + FormatFloat('0.00', AValue);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvStatesSummaryAfterSummary(TcxDataSummary *ASender)
{
  Variant AArea = ASender->FooterSummaryValues[1];
  if (VarIsNull(AArea) || AArea == 0)
    ASender->FooterSummaryValues[2] = Null();
  else
    ASender->FooterSummaryValues[2] = ASender->FooterSummaryValues[0] / AArea;
}

void __fastcall TForm1::tvStatesDensityFooterGetText(TcxDataSummaryItem *Sender, const Variant &AValue,
  bool AIsFooter, UnicodeString &AText)
{
  if (!VarIsNull(AValue))
    AText = "Density: " + FormatFloat("0.00", AValue);
}
```

***

The same pattern works for group rows: write `ASender.GroupSummaryValues[AGroupIndex, AItemIndex]` (indexes as in
"Reading a Summary Value at Runtime" below). `Format` strings and `DisplayFormat` use `FormatFloat`: plain text such
as `'Total: ,0'` needs no quotes, and `%` does not multiply by 100 (store percentages as 0–100).

## Footers in Detail Views

A detail View's footer is per master row: put `FooterSummaryItems` and `OptionsView.Footer = True` on the detail
(pattern) View, exactly as on a master View ([summaries.md](summaries.md#footer-summary-in-the-dfm)). Each expanded
detail shows its own totals.

Read a detail total from the master, also for collapsed rows (verified):
`tvStates.DataController.GetDetailDataController(ARecordIndex, ARelationIndex)` returns the detail's data controller
(`ARelationIndex` = index of the detail level under the master level; 0 for the first). Its
`Summary.FooterSummaryValues[I]` is that master row's detail footer value (`Null` when there are no detail records):

# [Delphi](#tab/tabid-delphi)
```delphi
function TForm1.SettlementShare(ARecordIndex: Integer): Variant;  // Share of the state's population, %
var
  ADetail: TcxCustomDataController;
  APopulation: Variant;
begin
  Result := Null;
  ADetail := tvStates.DataController.GetDetailDataController(ARecordIndex, 0);
  APopulation := tvStates.DataController.Values[ARecordIndex, tvStatesPopulation.Index];
  if (ADetail <> nil) and not VarIsNull(APopulation) and (APopulation <> 0) then
    Result := 100 * ADetail.Summary.FooterSummaryValues[0] / APopulation;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
Variant TForm1::SettlementShare(int ARecordIndex)
{
  Variant Result = Null();
  TcxCustomDataController *ADetail =
    tvStates->DataController->GetDetailDataController(ARecordIndex, 0);
  Variant APopulation = tvStates->DataController->Values[ARecordIndex][tvStatesPopulation->Index];
  if (ADetail && !VarIsNull(APopulation) && APopulation != 0)
    Result = 100 * ADetail->Summary->FooterSummaryValues[0] / APopulation;
  return Result;
}
```

***

Show it in an unbound master column (fill `DataController.Values[I, tvStatesShare.Index]` for every record after the
data loads, and again after a reload — [editing-patterns.md](editing-patterns.md#unbound-check-box-column-in-a-db-view))
or as display text in that column's `OnGetDisplayText` (`ARecord.RecordIndex`).

## Reading a Summary Value at Runtime

**Footer summary:**

# [Delphi](#tab/tabid-delphi)
```delphi
with tvOrders.DataController.Summary do
  for I := 0 to FooterSummaryItems.Count - 1 do
    if TcxGridDBTableSummaryItem(FooterSummaryItems[I]).Column = tvOrdersPurchaseDate then
      AValue := FooterSummaryValues[I];
```

# [C++](#tab/tabid-cpp)
```cpp
Variant AValue;
TcxDataSummary* ASummary = tvOrders->DataController->Summary;
for(int i = 0; i < ASummary->FooterSummaryItems->Count; i++) {
  TcxGridTableSummaryItem* AItem = (TcxGridTableSummaryItem*)ASummary->FooterSummaryItems->Items[i];
  if (AItem->Column == tvOrdersPurchaseDate)
     AValue = ASummary->FooterSummaryValues[i];
}
```

***

**Group summary:**

# [Delphi](#tab/tabid-delphi)
```delphi
AGroups := tvOrders.DataController.Groups;
with tvOrders.DataController.Summary do
  for I := 0 to GroupSummaryItems[0].Count - 1 do
    if TcxGridTableSummaryItem(GroupSummaryItems[0].Items[I]).Column = tvOrdersPurchaseDate then
      AValue := GroupSummaryValues[AGroups.ChildDataGroupIndex[-1, 4], I];
```

# [C++](#tab/tabid-cpp)
```cpp
Variant AValue;
TcxDataSummary* ASummary = tvOrders->DataController->Summary;
TcxDataControllerGroups* AGroups = tvOrders->DataController->Groups;
for (int i = 0; i < ASummary->GroupSummaryItems[0]->Count; i++) {
    TcxGridTableSummaryItem* AItem = (TcxGridTableSummaryItem*)ASummary->GroupSummaryItems[0]->Items[i];
  if (AItem->Column == tvOrdersPurchaseDate)
     AValue = ASummary->GroupSummaryValues[AGroups->ChildDataGroupIndex[-1][4]][i];
}
```

***

Related: `GroupSummaryDisplayValues` (visible-only values, indexed by row), `GroupFooterSummaryTexts`,
`GroupSummaryText`, `GroupFooterIndexOfItemLink`.
