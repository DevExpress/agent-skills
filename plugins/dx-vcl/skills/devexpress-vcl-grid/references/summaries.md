# Summaries — DevExpress ExpressQuantumGrid (VCL)

Footer summaries, group summaries, summary groups, and custom aggregates. Card Views do not support
summaries.

## When You Need This

- Footer/group/group-footer summaries in code or `.dfm` (any View, Banded Table included), selected-row totals, custom summaries, sorting by summary

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TcxDataSummary` | `cxCustomData` | The data controller's summary engine (`DataController.Summary`) |
| `TcxGridColumnSummary` | `cxGridTableView` | A column's `Summary` property (`FooterKind`/`FooterFormat`, `GroupKind`/`GroupFormat`, `GroupFooterKind`/`GroupFooterFormat`, `SortByGroup[Footer]Summary`) |
| `TcxGridTableSummaryItem` / `TcxGridDBTableSummaryItem` | `cxGridTableView` / `cxGridDBTableView` | A single footer/group-footer summary item (unbound/bound) |
| `TcxGridTableSummaryGroupItemLink` | `cxGridTableView` | Links a summary item into a summary group |

## Concepts

A **footer summary** is calculated against all records in the entire grid and shown in the Footer
Panel. A **group summary** is calculated per data group (when data is grouped by one or more
columns) and shown in a group row or its group footer. A **summary group**
(`TcxDataSummaryGroup`) associates a specific set of grouping columns with a specific set of group
summaries, so different summaries apply depending on which column the data happens to be grouped
by; it has `Links` (grouping-column links) and `SummaryItems` (the summaries to calculate).
Summaries are computed by the data controller, accessible through `DataController.Summary`
(`TcxDataSummary`) or, more conveniently, through a column's own `Summary` property
(`TcxGridColumnSummary`).

## Creating a Footer Summary

**Through the collection directly:**

# [Delphi](#tab/tabid-delphi)
```delphi
with tvOrders.DataController.Summary do
begin
  BeginUpdate;
  try
    with FooterSummaryItems.Add as TcxGridDBTableSummaryItem do
    begin
      Column := tvOrdersPaymentAmount;
      Kind := skSum;
      Format := 'SUM = $,0.00;-$,0.00';
    end;
  finally
    EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDataSummary *summary = tvOrders->DataController->Summary;
summary->BeginUpdate();
try {
  TcxGridDBTableSummaryItem *summaryItem =
    (TcxGridDBTableSummaryItem *)(summary->FooterSummaryItems->Add());
  summaryItem->Column = tvOrdersPaymentAmount;
  summaryItem->Kind = skSum;
  summaryItem->Format = "SUM = $,0.00;-$,0.00";
}
__finally { summary->EndUpdate(); }
```

***

**Through the column's own `Summary` property** (more convenient — automatically creates a
`TcxGridDBTableSummaryItem` in `FooterSummaryItems`):

# [Delphi](#tab/tabid-delphi)
```delphi
tvOrders.OptionsView.Footer := True;          // Footer panel is hidden by default
with tvOrdersPaymentAmount.Summary do
begin
  FooterKind := skSum;
  FooterFormat := 'SUM = $,0.00;-$,0.00';
  GroupKind := skCount;                       // Shown in group rows
  GroupFormat := 'Count = #';
  GroupFooterKind := skSum;                   // Needs OptionsView.GroupFooters := gfVisibleWhenExpanded
end;
```

# [C++](#tab/tabid-cpp)
```cpp
tvOrders->OptionsView->Footer = true;
TcxGridColumnSummary *summary = tvOrdersPaymentAmount->Summary;
summary->FooterKind = skSum;
summary->FooterFormat = "SUM = $,0.00;-$,0.00";
summary->GroupKind = skCount;
summary->GroupFormat = "Count = #";
summary->GroupFooterKind = skSum;
```

***

`TcxSummaryKind` values: `skNone`, `skSum`, `skAverage`, `skCount`, `skMax`, `skMin`.

### Footer Summary in the `.dfm`

Table and Banded Table Views store footer summaries the same way. This fragment was verified on a
`TcxGridDBBandedTableView`: the form loads and the footer shows the column's sum. In an existing View block, add
the `FooterSummaryItems` item and the `OptionsView.Footer` line, and keep the other lines. If
`FooterSummaryItems` already exists (even as `<>`), add the item to that collection instead of writing a second
one. In a `.dfm`, `Column` links the item to its column. An `ItemLink` line fails to load.
`OptionsView.Footer = True` goes on the View, not under `DataController`. Full rules and load errors: [design-time-dfm.md](design-time-dfm.md),
"ExpressQuantumGrid DFM Rules" 5–6.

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

Footer text beyond `Format`: the item's `OnGetText` event (`OnGetText = Handler` line inside the `item`; signature in
[events.md](events.md)) rewrites `AText`, for example `AText := 'TOTAL' + #13#10 + AText` with
`OptionsView.FooterAutoHeight = True`; right-align it with the column's `FooterAlignmentHorz = taRightJustify`
(group rows: `GroupSummaryAlignment`) — [table-view-options.md](table-view-options.md).

## Creating a Group Summary / Summary Groups

# [Delphi](#tab/tabid-delphi)
```delphi
with tvOrders.DataController.Summary do
begin
  BeginUpdate;
  try
    SummaryGroups.Clear;
    // First summary group: grouped by CustomerID
    with SummaryGroups.Add do
    begin
      TcxGridTableSummaryGroupItemLink(Links.Add).Column := tvOrdersCustomerID;
      with SummaryItems.Add as TcxGridDBTableSummaryItem do
      begin
        Column := tvOrdersPaymentAmount;
        Kind := skSum;
        Format := 'Amount Paid: $,0';
      end;
      with SummaryItems.Add as TcxGridDBTableSummaryItem do
      begin
        Column := tvOrdersPaymentAmount;
        Kind := skCount;
        Format := 'Records: 0';
      end;
    end;
    // Second summary group: grouped by ProductID
    with SummaryGroups.Add do
    begin
      TcxGridTableSummaryGroupItemLink(Links.Add).Column := tvOrdersProductID;
      with SummaryItems.Add as TcxGridDBTableSummaryItem do
      begin
        Column := tvOrdersQuantity;
        Kind := skSum;
        Position := spFooter;
        Format := 'TOTAL = 0';
      end;
    end;
  finally
    EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxDataSummary * summary = tvOrders->DataController->Summary;
summary->BeginUpdate();
try {
  summary->SummaryGroups->Clear();
  TcxDataSummaryGroup *summaryGroup;
  TcxGridDBTableSummaryItem *summaryItem;
  //The first summary group
  summaryGroup = summary->SummaryGroups->Add();
  //Add proposed grouping column(s)
  ((TcxGridTableSummaryGroupItemLink *)summaryGroup->Links->Add())->Column = tvOrdersCustomerID;
  //Add summary items
  summaryItem = (TcxGridDBTableSummaryItem *)summaryGroup->SummaryItems->Add();
  summaryItem->Column = tvOrdersPaymentAmount;
  summaryItem->Kind = skSum;
  summaryItem->Format = "Amount Paid: $,0";
  summaryItem = (TcxGridDBTableSummaryItem *)summaryGroup->SummaryItems->Add();
  summaryItem->Column = tvOrdersPaymentAmount;
  summaryItem->Kind = skCount;
  summaryItem->Format = "Records: 0";
  //The second summary group
  summaryGroup = summary->SummaryGroups->Add();
  //Add proposed grouping column(s)
  ((TcxGridTableSummaryGroupItemLink *)summaryGroup->Links->Add())->Column = tvOrdersProductID;
  //Add summary items
  summaryItem = (TcxGridDBTableSummaryItem *)summaryGroup->SummaryItems->Add();
  summaryItem->Column = tvOrdersQuantity;
  summaryItem->Kind = skSum;
  summaryItem->Position = spFooter;
  summaryItem->Format = "TOTAL = 0";
} __finally {
  summary->EndUpdate();
}
```

***

`TcxSummaryPosition` values: `spFooter`, `spGroup`. Plain group summaries not tied to a summary
group are added to `DataController.Summary.DefaultGroupSummaryItems`, or set through a column's
`GroupKind`/`GroupFooterKind` properties (`TcxGridColumnSummary`).

### Group-Footer Summaries and Summary Groups in the `.dfm` (verified)

A `DefaultGroupSummaryItems` item with `Position = spFooter` appears in group footers (needs
`OptionsView.GroupFooters = gfVisibleWhenExpanded` or `gfAlwaysVisible`); without `Position` it is shown in the group
row. A summary group links grouping columns to its own items:

```dfm
      DataController.Summary.DefaultGroupSummaryItems = <
        item
          Kind = skSum
          Position = spFooter
          Column = tvOrdersAmount
        end>
      DataController.Summary.SummaryGroups = <
        item
          Links = <
            item
              Column = tvOrdersCountry
            end>
          SummaryItems.Separator = ';'
          SummaryItems = <
            item
              Format = 'Count = 0'
              Kind = skCount
              Column = tvOrdersName
            end>
        end>
      OptionsView.GroupFooters = gfVisibleWhenExpanded
```

Related `.dfm` lines: `DataController.Summary.Options = [soSelectedRecords]` (totals of the selected rows only —
pairs with check-box selection) or `[soNullIgnore]` (empty cells are left out of averages, not counted as 0),
`OptionsView.GroupSummaryLayout = gslAlignWithColumns` (group-row summaries line up under their columns instead of
one text after the group caption; `gslAlignWithColumnsAndDistribute`, default `gslStandard`; verified in
[table-view-options.md](table-view-options.md#table-view-options-in-the-dfm-verified)), `OptionsView.FooterMultiSummaries`/`GroupFooterMultiSummaries = True` (several
items per column, stacked), `OptionsView.FooterAutoHeight = True`. A summary item may carry `FieldName = 'Amount'`
(DB/Server Mode Views) in addition to or instead of `Column`. Adding a footer item **in code** without a typed cast:
`AItem := tv.DataController.Summary.FooterSummaryItems.Add; AItem.ItemLink := AColumn; AItem.Kind := skSum;`
(`ItemLink` is the code-side name of `Column`; `.dfm` uses `Column`).

## Custom Summaries, Ratios, Detail Footers, Reading Values

Custom aggregates (`OnSummary`, `OnAfterSummary`, a `skNone` footer computed from other totals such as population ÷
area), footers in detail Views and reading them from the master, and reading footer/group values in code:
[summaries-custom-and-detail.md](summaries-custom-and-detail.md).

## Sorting by a Summary Value

A summary item's `Sorted` property (has no effect on footer summaries), or a column's
`Summary.SortByGroupFooterSummary`/`Summary.SortByGroupSummary`, sorts group rows by the calculated
summary instead of the grouped column's own value. This cannot be combined with summaries that are
calculated only over selected records (`Summary.Options` with `soSelectedRecords`/
`soMultipleSelectedRecords` set).

## Footer, Footer Popup Menu, and Group Footer Panel

The **Footer Panel** displays at the bottom of Table/Banded Table Views (`OptionsView.Footer`); the
**Footer Popup Menu** (right-click the footer or a group footer) lets end users pick a column's
summary type, or choose None to disable it (gated by `TcxGridPopupMenu.UseBuiltInPopupMenus`); the
**Group Footer Panel** is shown under each group when `OptionsView.GroupFooters` is not `gfInvisible`.
