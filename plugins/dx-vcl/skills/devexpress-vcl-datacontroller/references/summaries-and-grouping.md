# Summaries & Grouping

`DataController.Summary` (`TcxDataSummary`, unit `cxCustomData`) calculates footer and group
summaries; `DataController.Groups` (`TcxDataControllerGroups`) navigates data groups in code.

| Member | Notes |
|---|---|
| `Summary.FooterSummaryItems` / `Summary.DefaultGroupSummaryItems` | Item collections; `Add` returns a `TcxDataSummaryItem`. Overload: `Add(AItemLink, APosition, AKind, AFormat = '')` |
| `TcxDataSummaryItem.Kind` | `skNone` (default; calculates nothing — placeholder), `skSum`, `skCount`, `skAverage`, `skMin`, `skMax` |
| `TcxDataSummaryItem.ItemLink` | The column/item to summarize (code). In a grid `.dfm` the item is written as `Column = <column name>` — an `ItemLink` line fails to load ([design-time-dfm.md](design-time-dfm.md)) |
| `TcxDataSummaryItem.Position` | Group summaries only: `spGroup` (group row, next to the expand button) or `spFooter` (group footer). No effect on footer summaries |
| `DefaultGroupSummaryItems.BeginText` / `EndText` | Text around group-row summaries (for example, `{` `}`) |
| `Summary.FooterSummaryValues[Index]`, `Summary.GroupSummaryValues[DataGroupIndex, Index]` | Read/write calculated values; `Index` = item position in its collection |
| `Summary.OnAfterSummary: procedure(ASender: TcxDataSummary) of object` | Fires after all summaries are calculated |
| `Summary.BeginUpdate` / `EndUpdate` | Batch summary changes |
| `Groups.GroupingItemCount`, `Groups.ChildCount[DataGroupIndex]`, `Groups.ChildDataGroupIndex[ParentDataGroupIndex, ChildIndex]` | Walk groups; top level parent = `-1`; children come in group-row order |
| `Groups.GroupValues[DataGroupIndex]`, `Groups.DataGroupIndexByRowIndex[RowIndex]` | Grouping value of a data group; data group of a group row. `TcxRowInfo.GroupIndex` is **not** a data group index |
| `Groups.FullExpand` | Groups start collapsed: `RowCount` counts only group rows until they are expanded |

Grouping a grid View in code (`Column.GroupIndex := 0`) regroups immediately — `Groups` and `GroupSummaryValues`
can be read on the next line.

# [Delphi](#tab/tabid-delphi)
```delphi
// one line per top-level group: "East=90 North=160 South=200"
with tvSales.DataController do
  for I := 0 to Groups.ChildCount[-1] - 1 do
  begin
    AGroupIndex := Groups.ChildDataGroupIndex[-1, I];
    S := S + VarToStr(Groups.GroupValues[AGroupIndex]) + '=' +
      VarToStr(Summary.GroupSummaryValues[AGroupIndex, 0]) + ' ';
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxCustomDataController *dc = tvSales->DataController;
for (int i = 0; i < dc->Groups->ChildCount[-1]; i++) {
  TcxDataGroupIndex AGroupIndex = dc->Groups->ChildDataGroupIndex[-1][i];
  S += VarToStr(dc->Groups->GroupValues[AGroupIndex]) + "=" +
    VarToStr(dc->Summary->GroupSummaryValues[AGroupIndex][0]) + " ";
}
```

***

## When You Need This

- Footer/group summaries for any grid View, Banded Table included (code or `.dfm`), reading results, `OnAfterSummary`, walking data groups

## Footer Summary

# [Delphi](#tab/tabid-delphi)
```delphi
FTableView.OptionsView.Footer := True; // grid View option that shows the footer
with FTableView.DataController.Summary.FooterSummaryItems.Add do
begin
  Kind := skCount;
  ItemLink := FTableView.Columns[0];
end;
```

# [C++](#tab/tabid-cpp)
```cpp
FTableView->OptionsView->Footer = true;
TcxDataSummaryItem *AItem = FTableView->DataController->Summary->FooterSummaryItems->Add();
AItem->Kind = skCount;
AItem->ItemLink = FTableView->Columns[0];
```

***

### Footer Summary in the `.dfm`

Banded, card, and plain table Views all use `DataController.Summary`. This fragment was verified on a
`TcxGridDBBandedTableView`: the form loads and the footer shows the column's sum. In an existing View block, add
the `FooterSummaryItems` item and the `OptionsView.Footer` line, and keep the other lines. If
`FooterSummaryItems` already exists (even as `<>`), add the item to that collection instead of writing a second
one. `Column` replaces code's `ItemLink`. `OptionsView.Footer = True` goes on the View, not under
`DataController`. Full rules and load errors: [design-time-dfm.md](design-time-dfm.md), "Data Controller DFM
Rules" 3–4.

```dfm
    object BandedTableView: TcxGridDBBandedTableView
      DataController.DataSource = DataSource1
      DataController.Summary.FooterSummaryItems = <
        item
          Format = ',0.00'
          Kind = skSum
          Column = BandedTableViewPAYMENTAMOUNT
        end>
      OptionsView.Footer = True
      Bands = <
        item
        end>
      object BandedTableViewPAYMENTAMOUNT: TcxGridDBBandedColumn
        DataBinding.FieldName = 'PAYMENTAMOUNT'
        Position.BandIndex = 0
        Position.ColIndex = 0
        Position.RowIndex = 0
      end
    end
```

Then build and run `check-form-load.ps1`. A successful build does not verify the `.dfm`.

## Group Summaries + Custom Value in `OnAfterSummary`

Group by VendorNo, add a sum (index 0), a count (index 1), and an `skNone` placeholder (index 2)
that `OnAfterSummary` fills with sum / count for each top-level group.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.Initialize;
begin
  DBTableView1VendorNo.GroupIndex := 0; // grid column grouping
  DBTableView1VendorNo.Visible := False;
  with DBTableView1.DataController.Summary do
  begin
    BeginUpdate;
    try
      DefaultGroupSummaryItems.BeginText := '{';
      DefaultGroupSummaryItems.EndText := '}';
      DefaultGroupSummaryItems.Add(DBTableView1ListPrice, spFooter, skSum);
      DefaultGroupSummaryItems.Add(DBTableView1Description, spFooter, skCount);
      DefaultGroupSummaryItems.Add(DBTableView1Description, spGroup, skNone);
      OnAfterSummary := MyAfterSummary;
    finally
      EndUpdate;
    end;
  end;
end;

procedure TForm1.MyAfterSummary(ASender: TcxDataSummary);
var
  I: Integer;
  AGroupIndex: TcxDataGroupIndex;
  ASum, ACount: Variant;
begin
  with DBTableView1.DataController do
    for I := 0 to Groups.ChildCount[-1] - 1 do
    begin
      AGroupIndex := Groups.ChildDataGroupIndex[-1, I];
      ASum := Summary.GroupSummaryValues[AGroupIndex, 0];
      ACount := Summary.GroupSummaryValues[AGroupIndex, 1];
      if not (VarIsNull(ASum) or VarIsNull(ACount)) then
        Summary.GroupSummaryValues[AGroupIndex, 2] :=
          Format('%m / %d = %m', [Double(ASum), Integer(ACount), Double(ASum / ACount)]);
    end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::Initialize()
{
  DBTableView1VendorNo->GroupIndex = 0;
  DBTableView1VendorNo->Visible = false;
  TcxDataSummary *ASummary = DBTableView1->DataController->Summary;
  ASummary->BeginUpdate();
  try {
    ASummary->DefaultGroupSummaryItems->BeginText = "{";
    ASummary->DefaultGroupSummaryItems->EndText = "}";
    ASummary->DefaultGroupSummaryItems->Add(DBTableView1ListPrice, spFooter, skSum);
    ASummary->DefaultGroupSummaryItems->Add(DBTableView1Description, spFooter, skCount);
    ASummary->DefaultGroupSummaryItems->Add(DBTableView1Description, spGroup, skNone);
    ASummary->OnAfterSummary = MyAfterSummary;
  } __finally {
    ASummary->EndUpdate();
  }
}

void __fastcall TForm1::MyAfterSummary(TcxDataSummary *ASender)
{
  TcxCustomDataController *dc = DBTableView1->DataController;
  for (int i = 0; i < dc->Groups->ChildCount[-1]; i++) {
    TcxDataGroupIndex AGroupIndex = dc->Groups->ChildDataGroupIndex[-1][i];
    Variant ASum = dc->Summary->GroupSummaryValues[AGroupIndex][0];
    Variant ACount = dc->Summary->GroupSummaryValues[AGroupIndex][1];
    if (!(VarIsNull(ASum) || VarIsNull(ACount)))
      dc->Summary->GroupSummaryValues[AGroupIndex][2] =
        Format("%m / %d = %m", ARRAYOFCONST(((double)ASum, (int)ACount, (double)(ASum / ACount))));
  }
}
```

***

## Troubleshooting

- **Summary is empty**: `Kind` left at `skNone`, `ItemLink` unassigned, or a numeric kind on a text item.
- **`OnAfterSummary` value disappears**: it is recomputed only when the event fires again; write it there every time.
- **`Could not convert variant of type (Null)` in `OnAfterSummary`**: in bound mode it also fires while a dataset record is appended, before its fields are set; check `Values[R, I]` with `VarIsNull` before arithmetic.
- **Summary values per group come out identical**: the code passed `TcxRowInfo.GroupIndex`; use `Groups.ChildDataGroupIndex` or `Groups.DataGroupIndexByRowIndex[RowIndex]`.
- **Range error in `ChildDataGroupIndex`**: start from parent `-1` and keep the child index below `ChildCount[Parent]`.
