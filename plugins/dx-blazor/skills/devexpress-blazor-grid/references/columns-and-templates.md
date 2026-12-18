# Columns & Templates — Blazor Grid

When you need to: configure columns; add command or selection columns; customize cell display or edit templates; replace a column's editor with a drop-down or another built-in editor (`EditSettings`); create unbound columns; use band (header) columns.

## Column Types

| Column Type | Class | Purpose |
|---|---|---|
| Data column | `DxGridDataColumn` | Displays and edits data source fields |
| Command column | `DxGridCommandColumn` | Shows New / Edit / Delete buttons |
| Selection column | `DxGridSelectionColumn` | Adds checkboxes for row selection |
| Band column | `DxGridBandColumn` | Groups columns under a shared header |

## DxGridDataColumn Key Properties

| Property | Type | Description |
|---|---|---|
| `FieldName` | `string` | Data source field name (required, case-sensitive) |
| `Caption` | `string` | Column header text |
| `Width` | `string` | Column width (`"150px"`, `"20%"`) |
| `MinWidth` | `int` | Minimum column width in pixels |
| `DisplayFormat` | `string` | Format string for display (`"d"`, `"C2"`, `"N0"`) |
| `Visible` | `bool` | Show or hide the column |
| `FixedPosition` | `GridColumnFixedPosition` | Freeze column to Left or Right |
| `AllowSort` | `bool` | Allow user sorting |
| `AllowGroup` | `bool` | Allow grouping by this column |
| `SortOrder` | `GridColumnSortOrder` | Ascending / Descending |
| `SortIndex` | `int` | Position in multi-column sort (0-based) |
| `GroupIndex` | `int` | Position in group-by order |
| `GroupInterval` | `GridColumnGroupInterval` | Group by date/numeric interval |
| `UnboundExpression` | `string` | Expression for calculated values |
| `UnboundType` | `GridUnboundColumnType` | Data type for unbound column |

## DxGridCommandColumn Key Properties

| Property | Type | Description |
|---|---|---|
| `Width` | `string` | Column width |
| `NewButtonVisible` | `bool` | Show the New row button |
| `EditButtonVisible` | `bool` | Show the Edit button |
| `DeleteButtonVisible` | `bool` | Show the Delete button |
| `SaveButtonVisible` | `bool` | Show Save button (edit mode) |
| `CancelButtonVisible` | `bool` | Show Cancel button (edit mode) |

## EditSettings — Built-in Editor Settings

`EditSettings` replaces the auto-generated editor of a data column with a configured built-in editor. The settings apply to the column's **edit-cell / edit-row editor and its filter-row editor**, so one declaration covers both. `DxComboBoxSettings` (`Data`, `TextFieldName`, `ValueFieldName`) and `DxCheckBoxSettings` (display texts and values) also set the items of the column filter menu. This is the simplest way to turn a text column into a drop-down. If the settings class does not support the column's data type, the Grid shows a read-only text box instead.

Drop-down of existing values (list of strings or numbers — no field names needed):

```razor
<DxGridDataColumn FieldName="Category">
    <EditSettings>
        <DxComboBoxSettings Data="@Categories"
                            ClearButtonDisplayMode="DataEditorClearButtonDisplayMode.Auto" />
    </EditSettings>
</DxGridDataColumn>

@code {
    IReadOnlyList<string> Categories { get; } = new[] { "Electronics", "Furniture", "Food", "Clothing" };
}
```

Drop-down over objects — the column stores the value field, the drop-down shows the text field:

```razor
<DxGridDataColumn FieldName="CategoryId" Caption="Category">
    <EditSettings>
        <DxComboBoxSettings Data="@Categories"
                            ValueFieldName="CategoryId"
                            TextFieldName="CategoryName" />
    </EditSettings>
</DxGridDataColumn>
```

| Settings class (examples; others exist, such as `DxSpinEditSettings`, `DxDateEditSettings`, `DxTextBoxSettings`) | Typical use |
|---|---|
| `DxComboBoxSettings` | Drop-down list (`Data`, `ValueFieldName`, `TextFieldName`, `FilteringMode`, `ClearButtonDisplayMode`) |
| `DxCheckBoxSettings` | Checkbox style (`CheckType`, `Alignment`, display texts for checked/unchecked) |
| `DxMaskedInputSettings` | Masked text input (`MaskMode`, `Mask`) |

To change one setting without replacing the editor, handle `DxGrid.CustomizeDataRowEditor` (edit cells) or `DxGrid.CustomizeFilterRowEditor` (filter row) and cast `e.EditSettings` to an interface such as `IComboBoxSettings` or `ITextEditSettings`.

## Templates

### CellDisplayTemplate — Custom Cell Rendering

```razor
<DxGridDataColumn FieldName="Status">
    <CellDisplayTemplate>
        @{
            var status = (string)context.Value;
            <span class="badge @(status == "Active" ? "bg-success" : "bg-secondary")">
                @status
            </span>
        }
    </CellDisplayTemplate>
</DxGridDataColumn>
```

`context` is `GridDataColumnCellDisplayTemplateContext`:
- `context.Value` — raw cell value
- `context.DisplayText` — formatted text
- `context.DataItem` — full data item
- `context.Grid` — the grid instance

### CellEditTemplate — Custom Editor in Edit Mode

`context.EditModel` is typed `object`: **cast it to your model type** before reading or writing its properties. Name the template context (`Context="cellEditContext"`); this is required when a nested component declares its own `context` template, otherwise Razor reports a "same parameter name" error. For DevExpress editors inside an edit template use `@bind-Value`, or, when you use `Value` + `ValueChanged`, also set `ValueExpression` (for example `ValueExpression="() => model.Priority"`); the editors require it in edit templates and forms.

```razor
<DxGridDataColumn FieldName="Priority">
    <CellEditTemplate Context="cellEditContext">
        @{
            var model = (TaskItem)cellEditContext.EditModel;
        }
        <DxComboBox Data="@Priorities"
                    Value="@model.Priority"
                    ValueChanged="(int v) => model.Priority = v"
                    ValueExpression="() => model.Priority" />
    </CellEditTemplate>
</DxGridDataColumn>
```

Prefer [`EditSettings`](#editsettings--built-in-editor-settings) when you only need a drop-down list or a different built-in editor; use `CellEditTemplate` for custom markup or logic (for example, dependent drop-downs).

### HeaderCaptionTemplate — Custom Column Header

```razor
<DxGridDataColumn FieldName="Revenue">
    <HeaderCaptionTemplate>
        <strong>Revenue ($)</strong>
    </HeaderCaptionTemplate>
</DxGridDataColumn>
```

### EditFormTemplate — Custom Edit Form

When `EditMode` is `EditForm` or `PopupEditForm`, use `EditFormTemplate` to design the form:

```razor
<DxGrid Data="@Employees" EditMode="GridEditMode.EditForm" ...>
    <Columns>...</Columns>
    <EditFormTemplate Context="editFormContext">
        <DxFormLayout>
            <DxFormLayoutItem Caption="First Name:">
                @editFormContext.GetEditor("FirstName")
            </DxFormLayoutItem>
            <DxFormLayoutItem Caption="Last Name:">
                @editFormContext.GetEditor("LastName")
            </DxFormLayoutItem>
        </DxFormLayout>
    </EditFormTemplate>
</DxGrid>
```

> Use `Context="editFormContext"` to avoid naming conflicts with parent `context` parameters.

### ToolbarTemplate — Grid Toolbar

```razor
<DxGrid Data="@Items">
    <ToolbarTemplate>
        <DxToolbar>
            <DxToolbarItem Text="Export" IconUrl="@Icons.DocumentPdf" Click="ExportData" />
        </DxToolbar>
    </ToolbarTemplate>
    <Columns>...</Columns>
</DxGrid>
```

Toolbar item icons come from the DevExpress Icon Library (`DevExpress.Images.Blazor` package, `@using DevExpress.Images.Blazor`). See the Icons rule in [SKILL.md](../SKILL.md).

## Unbound Columns

Unbound columns calculate their values using an expression or via the `UnboundColumnData` event:

```razor
<DxGridDataColumn FieldName="FullName"
                  UnboundType="GridUnboundColumnType.String"
                  UnboundExpression="[FirstName] + ' ' + [LastName]" />
```

Or handle `UnboundColumnData`:

```razor
<DxGrid UnboundColumnData="OnUnboundColumnData" ...>
    <Columns>
        <DxGridDataColumn FieldName="FullName" UnboundType="GridUnboundColumnType.String" />
    </Columns>
</DxGrid>

@code {
    void OnUnboundColumnData(GridUnboundColumnDataEventArgs e) {
        if (e.FieldName == "FullName") {
            var item = (Employee)e.DataItem;
            e.Value = $"{item.FirstName} {item.LastName}";
        }
    }
}
```

## Band (Header) Columns

Group related data columns under a shared header:

```razor
<DxGrid Data="@Items">
    <Columns>
        <DxGridDataColumn FieldName="Name" />
        <DxGridBandColumn Caption="Address">
            <Columns>
                <DxGridDataColumn FieldName="City" />
                <DxGridDataColumn FieldName="Country" />
            </Columns>
        </DxGridBandColumn>
    </Columns>
</DxGrid>
```
