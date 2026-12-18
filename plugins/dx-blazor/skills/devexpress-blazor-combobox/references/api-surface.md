# DxComboBox API Surface

When you need to: look up a `DxComboBox` or `DxListEditorColumn` member, its type, or its allowed values. Confirm anything not listed here with `devexpress_docs_search`.

## `DxComboBox<TData, TValue>` — most-used members

| Property / Event | Type | Description |
|---|---|---|
| `Data` | `IEnumerable<TData>` | Binds the drop-down list to a data source |
| `DataAsync` | `Func<CancellationToken, Task<IEnumerable<TData>>>` | Asynchronous data loading |
| `Value` / `@bind-Value` | `TValue` | Selected value; use `@bind-Value` for two-way binding |
| `ValueChanged` | `EventCallback<TValue>` | Fired when the value changes |
| `TextFieldName` | `string` | Field name to display as item text (for custom object collections) |
| `ValueFieldName` | `string` | Field whose values become item values — use it when `TValue` differs from `TData` (e.g. `int` Id for a `Product` collection) |
| `KeyFieldName` | `string` | Key field used to identify and compare items when `Value` is a business object (`TValue` = `TData`). Does **not** make `Value` a scalar — use `ValueFieldName` for that |
| `KeyFieldNames` | `string[]` | Multiple key fields for composite keys |
| `GroupFieldName` | `string` | Field used to group items in the list |
| `DisabledFieldName` | `string` | Boolean field that marks items as disabled |
| `NullText` | `string` | Prompt text displayed when value is null |
| `ClearButtonDisplayMode` | `DataEditorClearButtonDisplayMode` | Controls Clear button visibility (`Auto`, `Never`) |
| `ShowDropDownButton` | `bool` | Shows/hides the built-in drop-down toggle button |
| `AllowUserInput` | `bool` | Allows typing a custom value not in the list |
| `SearchMode` | `ListSearchMode` | `Default`, `AutoSearch`, `None` (disables search). **Set `AutoSearch` explicitly** whenever users must type to filter: with the default value the edit box can stay read-only and nothing is filtered |
| `SearchFilterCondition` | `ListSearchFilterCondition` | `Default`, `Contains`, `StartsWith`, `Equals` |
| `SearchTextParseMode` | `ListSearchTextParseMode` | How multiple words are combined: `Default`, `GroupWordsByAnd`, `GroupWordsByOr`, `ExactMatch` |
| `SearchDelay` | `int` | Debounce delay (ms) before search fires |
| `EditFormat` | `string` | Format string for the edit box value in multi-column mode |
| `DropDownDirection` | `DropDownDirection` | `Down` (default), `Up` |
| `DropDownWidthMode` | `DropDownWidthMode` | `ContentOrEditorWidth` (default), `ContentWidth`, `EditorWidth` |
| `SizeMode` | `SizeMode` | `Small`, `Medium` (default), `Large` |
| `DataLoadMode` | `ListDataLoadMode` | `Auto` (default), `OnDemand` |
| `ListRenderMode` | `ListRenderMode` | `Entire` (renders all items), `Virtual` (virtual scrolling) |
| `InputCssClass` | `string` | CSS class applied to the input element |
| `InputId` | `string` | HTML `id` of the input element (for label association) |
| `ItemDisplayTemplate` | `RenderFragment<ComboBoxItemDisplayTemplateContext<TData>>` | Customises drop-down item rendering |
| `EditBoxDisplayTemplate` | `RenderFragment<ComboBoxEditBoxDisplayTemplateContext<TData, TValue>>` | Customises selected-value rendering in the edit box |
| `ColumnCellDisplayTemplate` | `RenderFragment<ComboBoxColumnCellDisplayTemplateContext<TData>>` | Customises all column cells in multi-column mode |
| `ValidateBy` | `ComboBoxValidateBy` | `Auto` (default; validates by `Text` and/or `Value`, depending on which is specified. If both are specified, validates by Value), `Text`, `Value` |

## `DxListEditorColumn` — for multi-column drop-down

| Property | Type | Description |
|---|---|---|
| `FieldName` | `string` | Data source field for this column |
| `Caption` | `string` | Column header text |
| `Width` | `string` | Column width (CSS value, e.g. `"50px"`) |
| `SearchEnabled` | `bool` | Include this column in search operations |
| `CellDisplayTemplate` | `RenderFragment<ListBoxColumnCellDisplayTemplateContext>` | Per-column cell template |

## Enum values

`DataEditorClearButtonDisplayMode`: `Auto`, `Never` · `ListDataLoadMode`: `Auto`, `OnDemand` · `ListRenderMode`: `Entire`, `Virtual` · `DropDownDirection`: `Down`, `Up` · `DropDownWidthMode`: `ContentOrEditorWidth`, `ContentWidth`, `EditorWidth` · `SizeMode`: `Small`, `Medium`, `Large`. Search enums are in the table above.
