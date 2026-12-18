# Data Shaping — Blazor Grid

When you need to: sort, group, or filter grid data; configure the filter row and its editors, filter panel, search box, or column filter menu. Summaries are in [summaries.md](summaries.md).

## Sorting

### Sort in the UI
Users click column headers to sort. Hold `Shift` to multi-sort; hold `Ctrl` to clear a column's sort.

Disable sorting globally:
```razor
<DxGrid AllowSort="false" ...>
```

Disable sorting per column:
```razor
<DxGridDataColumn FieldName="Id" AllowSort="false" />
```

### Initial Sort in Markup

```razor
<DxGridDataColumn FieldName="Name" SortOrder="GridColumnSortOrder.Ascending" SortIndex="0" />
<DxGridDataColumn FieldName="Price" SortOrder="GridColumnSortOrder.Descending" SortIndex="1" />
```

### Sort Programmatically

```csharp
// Wrap parameter changes in BeginUpdate / EndUpdate
Grid.BeginUpdate();
var col = Grid.GetDataColumns().First(c => c.FieldName == "Price");
col.SortIndex = 0;
col.SortOrder = GridColumnSortOrder.Descending;
Grid.EndUpdate();
```

## Grouping

Enable the group panel (users drag columns to group):

```razor
<DxGrid ShowGroupPanel="true" ...>
    <Columns>
        <DxGridDataColumn FieldName="Category" GroupIndex="0" />
        <DxGridDataColumn FieldName="Name" />
    </Columns>
</DxGrid>
```

Group by date interval:
```razor
<DxGridDataColumn FieldName="OrderDate"
                  GroupIndex="0"
                  GroupInterval="GridColumnGroupInterval.DateYear" />
```

## Filtering

### Search Box

```razor
<DxGrid ShowSearchBox="true" ...>
```

### Filter Row

```razor
<DxGrid ShowFilterRow="true" ...>
```

Users type values into filter cells below column headers. The Grid generates a filter-row editor from the column's data type.

#### Customize Filter Row Editors

Pick the lightest option that does the job:

| Goal | Use |
|---|---|
| Replace the auto-generated editor with a drop-down list, masked input, etc. | Column `EditSettings`; see [columns-and-templates.md](columns-and-templates.md#editsettings--built-in-editor-settings). One declaration covers the edit cell and the filter row |
| Tweak one setting of the auto-generated editor at runtime (clear button, list render mode) | `DxGrid.CustomizeFilterRowEditor` event (`e.FieldName`, `e.EditSettings`) |
| Hide the filter editor for one column | `FilterRowEditorVisible="false"` on the column |
| Set the initial value or operator | `FilterRowValue`, `FilterRowOperatorType` on the column |
| Full control (predefined criteria, custom editor, extra buttons) | `FilterRowCellTemplate` on the column, or `DataColumnFilterRowCellTemplate` on the Grid for all columns |

Set `FilterRowOperatorType="GridFilterRowOperatorType.Equal"` on a drop-down column to match the selected value exactly.

`FilterRowCellTemplate` `context` members: `DataColumn`, `Grid`, `FilterCriteria` (bind to apply arbitrary criteria), `FilterRowValue` (bind an editor value; the editor must use a **nullable** value type).

A numeric editor bound to `FilterRowValue`: `<DxSpinEdit Value="(decimal?)context.FilterRowValue" ValueChanged="(decimal? v) => context.FilterRowValue = v" ShowSpinButtons="false" />`.

Predefined criteria in a drop-down, bound to `FilterCriteria` (requires `@using DevExpress.Data.Filtering`):

```razor
<DxGridDataColumn FieldName="UnitPrice" DisplayFormat="c">
    <FilterRowCellTemplate>
        <DxComboBox @bind-Value="context.FilterCriteria"
                    Data="@PriceRanges"
                    ValueFieldName="Criteria"
                    TextFieldName="DisplayText"
                    ClearButtonDisplayMode="DataEditorClearButtonDisplayMode.Auto" />
    </FilterRowCellTemplate>
</DxGridDataColumn>

@code {
    record PriceRange(string DisplayText, CriteriaOperator Criteria);

    List<PriceRange> PriceRanges { get; } = new() {
        new("Under $100", new BinaryOperator("UnitPrice", 100m, BinaryOperatorType.Less)),
        new("$100 and over", new BinaryOperator("UnitPrice", 100m, BinaryOperatorType.GreaterOrEqual))
    };
}
```

Name the template context (`Context="filterContext"`) when a nested component declares its own `context` template; otherwise Razor reports a "same parameter name" error.

### Filter Panel & Filter Builder

```razor
<DxGrid FilterPanelDisplayMode="GridFilterPanelDisplayMode.Always" ...>
```

Displays an active filter summary.

Users can click the summary to open the visual filter builder.

Use `GridFilterPanelDisplayMode.Auto` to show the panel only when a filter is active.

### Filter Builder Operator Customization

To customize operators that appear when users edit filter criteria from the filter panel, define a
`FilterBuilderTemplate` and handle `DxFilterBuilder.CustomizeOperators`.

`DxGrid.CustomizeFilterMenu` affects the column filter menu only. It does not customize the filter
panel or filter builder operators.

```razor
<DxGrid Data="@Items"
        KeyFieldName="Id"
        FilterPanelDisplayMode="GridFilterPanelDisplayMode.Always">
    <Columns>
        <DxGridDataColumn FieldName="Name" />
        <DxGridDataColumn FieldName="DueDate" DisplayFormat="d" />
    </Columns>
    <FilterBuilderTemplate Context="filterBuilderContext">
        <DxFilterBuilder @bind-FilterCriteria="filterBuilderContext.FilterCriteria"
                         CustomizeOperators="CustomizeOperators">
            <Fields>
                @filterBuilderContext.RenderDefaultFields()
            </Fields>
        </DxFilterBuilder>
    </FilterBuilderTemplate>
</DxGrid>

@code {
    static readonly FilterBuilderOperatorType[] DueDateMonthOperators = new[] {
        FilterBuilderOperatorType.IsJanuary,
        FilterBuilderOperatorType.IsFebruary,
        FilterBuilderOperatorType.IsMarch,
        FilterBuilderOperatorType.IsApril,
        FilterBuilderOperatorType.IsMay,
        FilterBuilderOperatorType.IsJune,
        FilterBuilderOperatorType.IsJuly,
        FilterBuilderOperatorType.IsAugust,
        FilterBuilderOperatorType.IsSeptember,
        FilterBuilderOperatorType.IsOctober,
        FilterBuilderOperatorType.IsNovember,
        FilterBuilderOperatorType.IsDecember
    };

    void CustomizeOperators(FilterBuilderCustomizeOperatorsEventArgs args) {
        if (args.FieldName != "DueDate")
            return;

        foreach (var operatorType in DueDateMonthOperators)
            args.Operators.Remove(operatorType);
    }
}
```

### Set Filter Programmatically

Requires `@using DevExpress.Data.Filtering` (add to `_Imports.razor`):

```csharp
// Apply a filter expression
Grid.SetFilterCriteria(new BinaryOperator("Price", 100, BinaryOperatorType.Greater));

// Clear all filters
Grid.ClearFilter();
```
