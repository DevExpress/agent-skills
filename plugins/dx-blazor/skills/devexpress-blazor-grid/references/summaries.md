# Summaries — Blazor Grid

When you need to: create total or group summaries; control summary text; calculate a custom summary.

## Total Summaries (Footer Row)

```razor
<DxGrid Data="@Orders">
    <Columns>
        <DxGridDataColumn FieldName="Amount" />
        <DxGridDataColumn FieldName="Quantity" />
    </Columns>
    <TotalSummary>
        <DxGridSummaryItem SummaryType="GridSummaryItemType.Sum" FieldName="Amount" />
        <DxGridSummaryItem SummaryType="GridSummaryItemType.Count" FieldName="Amount" />
        <DxGridSummaryItem SummaryType="GridSummaryItemType.Avg" FieldName="Amount" />
    </TotalSummary>
</DxGrid>
```

## Group Summaries

```razor
<GroupSummary>
    <DxGridSummaryItem SummaryType="GridSummaryItemType.Sum" FieldName="Amount" />
</GroupSummary>
```

A `Count` group summary shows the number of rows in each group next to the group value. To show a group summary under its column in the footer of the group, set `FooterColumnName`.

## Summary Item Types

| `GridSummaryItemType` | Description |
|---|---|
| `Sum` | Sum of values |
| `Count` | Row count |
| `Avg` | Average of values |
| `Min` | Minimum value |
| `Max` | Maximum value |
| `Custom` | Custom calculation via `CustomSummary` event |

## Summary Display Text

A summary value uses the column's `DisplayFormat` by default. Override it per item with `ValueDisplayFormat`, or change the whole text with `DisplayText` / `CustomizeSummaryDisplayText`.

| API | Purpose |
|---|---|
| `ValueDisplayFormat` | .NET format for the summary **value** only: `"n2"`, `"c0"`, `"~${0:n0}"` |
| `DisplayText` | Pattern for the whole summary. `{0}` = formatted value, `{1}` = column caption: `"Average {1}: {0}"` |
| `DxGrid.CustomizeSummaryDisplayText` | Event for per-item text. Identify the item with `e.Item.Name`, read `e.Value`, set `e.DisplayText` |

```razor
<DxGrid Data="@Orders" ShowGroupPanel="true">
    <Columns>
        <DxGridDataColumn FieldName="Category" GroupIndex="0" />
        <DxGridDataColumn FieldName="Quantity" />
        <DxGridDataColumn FieldName="UnitPrice" DisplayFormat="c" Caption="Price" />
    </Columns>
    <GroupSummary>
        <DxGridSummaryItem SummaryType="GridSummaryItemType.Count" DisplayText="{0} products" />
    </GroupSummary>
    <TotalSummary>
        <DxGridSummaryItem SummaryType="GridSummaryItemType.Sum" FieldName="Quantity"
                           DisplayText="Total quantity: {0}" ValueDisplayFormat="n0" />
        <DxGridSummaryItem SummaryType="GridSummaryItemType.Avg" FieldName="UnitPrice"
                           DisplayText="Average {1}: {0}" />
    </TotalSummary>
</DxGrid>
```

To total a calculated value such as `Quantity * UnitPrice` without adding a property to the model, put the summary on an unbound column (`UnboundExpression`; see [columns-and-templates.md](columns-and-templates.md#unbound-columns)).

## Custom Summary

By default a summary reads `<function>: <value>` (a Count item, or an item shown in its own column) or `<function> of <column caption>: <value>` (an item shown in another column's footer). A `Custom` item has no meaningful default text. Give every custom item a unique `Name` and set the text in `CustomizeSummaryDisplayText` (or via `DisplayText`).

```razor
<DxGrid CustomSummary="OnCustomSummary"
        CustomizeSummaryDisplayText="OnCustomizeSummaryDisplayText">
    <TotalSummary>
        <DxGridSummaryItem SummaryType="GridSummaryItemType.Custom"
                           FieldName="Amount"
                           Name="ordersOver100" />
    </TotalSummary>
</DxGrid>

@code {
    void OnCustomSummary(GridCustomSummaryEventArgs e) {
        if (e.SummaryStage == GridCustomSummaryStage.Start)
            e.TotalValue = 0;
        else if (e.SummaryStage == GridCustomSummaryStage.Calculate) {
            var val = Convert.ToDecimal(e.GetRowValue("Amount"));
            if (val > 100)
                e.TotalValue = (int)e.TotalValue + 1;
        }
    }

    void OnCustomizeSummaryDisplayText(GridCustomizeSummaryDisplayTextEventArgs e) {
        if (e.Item.Name == "ordersOver100")
            e.DisplayText = $"Orders above 100: {e.Value}";
    }
}
```
