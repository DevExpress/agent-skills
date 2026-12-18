# Summaries and Cell Formatting — DevExpress ExpressQuantumTreeList (VCL)

Footer summaries aggregate all nodes; group-footer summaries aggregate the children of each parent node. Built-in kinds (`TcxSummaryKind`, unit `cxCustomData`): `skSum`, `skAverage`, `skCount`, `skMin`, `skMax` (`skNone` is the default).

## When You Need This

- Footer/group-footer summaries, `CalculatedColumn`, reading results
- Cell/summary text format (`OnGetDisplayText`, `OnSummary`)

## Adding a Summary

In the `.dfm`: add an item with `Kind` to the column's `Summary.FooterSummaryItems` or `Summary.GroupFooterSummaryItems` collection, plus `OptionsView.Footer = True` (or `GroupFooters`) on the control ([design-time-dfm.md](design-time-dfm.md)). In code:

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxTL, cxCustomData;  // skSum

cxTreeList1.OptionsView.Footer := True;                        // footer row
cxTreeList1.OptionsView.GroupFooters := tlgfVisibleWhenExpanded; // group footers (or tlgfAlwaysVisible)
with clnBudget.Summary.FooterSummaryItems.Add do
begin
  Kind := skSum;
  Format := 'SUM = $,0.00;-$,0.00';   // displays "SUM = $23.01"
end;
clnBudget.Summary.GroupFooterSummaryItems.Add.Kind := skSum;
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->OptionsView->Footer = true;
cxTreeList1->OptionsView->GroupFooters = tlgfVisibleWhenExpanded;
TcxTreeListSummaryItem *AItem = clnBudget->Summary->FooterSummaryItems->Add();
AItem->Kind = skSum;
AItem->Format = "SUM = $,0.00;-$,0.00";
clnBudget->Summary->GroupFooterSummaryItems->Add()->Kind = skSum;
```

***

`Format` pattern: `0.00` = value with two decimals, `,` = thousands separator, `;` separates positive/negative patterns, other characters are literal.

| Member | Default | Description |
|---|---|---|
| `OptionsView.Footer` | `False` | Footer row |
| `OptionsView.GroupFooters` | `tlgfInvisible` | `TcxTreeListGroupFootersMode`: `tlgfInvisible`, `tlgfVisibleWhenExpanded`, `tlgfAlwaysVisible` |
| `Column.Options.Footer` / `GroupFooter` | `True` | Per-column footer/group-footer cell |
| `SummaryItem.Kind` | `skNone` | Aggregate function |
| `SummaryItem.CalculatedColumn` | owner column | Compute from another column's values |
| `SummaryItem.AllNodes` | `True` | Group summary over all descendants (`False` = immediate children only) |
| `SummaryItem.Format`, `OnGetText` | — | Display text |
| `OptionsData.SummaryNullIgnore` | — | Skip null values |

A column can hold several items in each collection (for example, `skMin` and `skMax` footer items) — they stack
as extra footer lines. `SummaryItem.AlignHorz` (`.dfm`: with `AlignHorzAssigned = True`) aligns the text;
`SummaryItem.Visible` hides an item, `MultiLine` wraps its text.

**Control-wide access** — `TreeList.Summary` (`TcxTreeListSummary`) enumerates the items of all columns and reads
results by item (verified):

| Member | Description |
|---|---|
| `Summary.FooterSummaryCount` / `FooterSummaryItems[i]` | All footer items |
| `Summary.GroupFooterSummaryCount` / `GroupFooterSummaryItems[i]` | All group-footer items |
| `Summary.FooterSummaryValues[AItem]` / `FooterSummaryTexts[AItem]` | Footer result of an item |
| `Summary.GroupFooterSummaryValues[AItem, AParentNode]` / `GroupFooterSummaryTexts[...]` | Group result under a parent |
| `Summary.Recalculate` | Force recalculation |

# [Delphi](#tab/tabid-delphi)
```delphi
for I := 0 to cxTreeList1.Summary.GroupFooterSummaryCount - 1 do
  cxTreeList1.Summary.GroupFooterSummaryItems[I].AllNodes := False;  // immediate children only
ATotal := cxTreeList1.Summary.FooterSummaryValues[clnBudget.Summary.FooterSummaryItems[0]];
```

# [C++](#tab/tabid-cpp)
```cpp
for (int I = 0; I < cxTreeList1->Summary->GroupFooterSummaryCount; I++)
  cxTreeList1->Summary->GroupFooterSummaryItems[I]->AllNodes = false;
Variant ATotal = cxTreeList1->Summary->FooterSummaryValues[clnBudget->Summary->FooterSummaryItems->Items[0]];
```

***

Read results per node: `Node.FooterSummaryValues[i]` / `FooterSummaryTexts[i]` / `FooterSummaryCount`. **Footer** values live on the hidden root: `cxTreeList1.Root.FooterSummaryValues[i]`. Here `i` counts the footer items of **all** columns in the order they were added (`Root.FooterSummaryCount` = total), not the item's `Index` in its column. **Group footer** values live on the parent node: `AParent.FooterSummaryValues[i]` over the group-footer items (all descendants when `AllNodes = True`). End users can change summaries via the footer / group-footer context menus ([customization-and-visual-elements.md](customization-and-visual-elements.md#context-menus)).

## Custom Summary Calculation

Handle `OnSummary` (per node) and optionally `OnAfterSummary`. `Arguments.Node` / `Arguments.SummaryItem` describe the node; set `OutArguments.Done := True` to exclude the node from the built-in calculation, or supply `OutArguments.Value`/`SummaryValue`/`CountValue`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tlDepartmentsSummary(ASender: TcxCustomTreeList;
  const Arguments: TcxTreeListSummaryEventArguments;
  var OutArguments: TcxTreeListSummaryEventOutArguments);
begin
  if Arguments.Node.Values[clBudget.ItemIndex] <= 100000 then
    OutArguments.Done := True;  // exclude small departments
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tlDepartmentsSummary(TcxCustomTreeList *ASender,
  const TcxTreeListSummaryEventArguments &Arguments,
  TcxTreeListSummaryEventOutArguments &OutArguments)
{
  if (Arguments.Node->Values[clBudget->ItemIndex] <= 100000)
    OutArguments.Done = true;
}
```

***

## Cell Value Formatting

- **Data cells**: the in-place editor's display format (`Column.Properties`; for example, `DisplayFormat` of text-based editor properties such as `TcxCurrencyEditProperties`), or `Column.OnGetDisplayText` for full control.
- **Footer/group-footer cells**: `SummaryItem.Format`, or `SummaryItem.OnGetText(Sender: TcxTreeListSummaryItem; const AValue: Variant; var AText: string)`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.clnNameGetDisplayText(Sender: TcxTreeListColumn;
  ANode: TcxTreeListNode; var Value: string);
begin
  if ANode.Count > 0 then
    Value := Value + ' (' + IntToStr(ANode.Count) + ')';  // append child count
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::clnNameGetDisplayText(TcxTreeListColumn *Sender,
  TcxTreeListNode *ANode, String &Value)
{
  if (ANode->Count > 0)
    Value = Value + " (" + IntToStr(ANode->Count) + ")";
}
```

***

## Troubleshooting

- **No summary shown**: footer/group footers hidden (`OptionsView.Footer`, `OptionsView.GroupFooters`), column `Options.Footer`/`GroupFooter` set to `False`, or `Kind` left at `skNone`.
- **`OptionsView.GroupFooters := True` does not compile**: it is an enum — use `tlgfVisibleWhenExpanded` or `tlgfAlwaysVisible`.
- **`skSum` undeclared (Delphi)**: add `cxCustomData` to `uses`.
