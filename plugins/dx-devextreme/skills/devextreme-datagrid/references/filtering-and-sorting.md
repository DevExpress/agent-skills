# Filtering and Sorting

## Filter UI Elements

| Element | Option | What it shows |
|---|---|---|
| Filter row | `filterRow.visible` | Per-column input row below the header |
| Search panel | `searchPanel.visible` | Global text search input in toolbar |
| Header filter | `headerFilter.visible` | Dropdown filter icon in each column header |
| Filter panel | `filterPanel.visible` | Visual filter builder bar below the grid |

These can be combined freely. For most use cases, `filterRow` + `searchPanel` is sufficient.

---

## Enabling Filter UI (all frameworks)

### jQuery

```js
$('#data-grid').dxDataGrid({
    filterRow:   { visible: true },
    searchPanel: { visible: true, width: 240, placeholder: 'Search...' },
    headerFilter: { visible: true },
    filterPanel: { visible: true }
});
```

### Angular

```html
<dx-data-grid>
    <dxo-data-grid-filter-row    [visible]="true"></dxo-data-grid-filter-row>
    <dxo-data-grid-search-panel  [visible]="true" [width]="240" placeholder="Search..."></dxo-data-grid-search-panel>
    <dxo-data-grid-header-filter [visible]="true"></dxo-data-grid-header-filter>
    <dxo-data-grid-filter-panel  [visible]="true"></dxo-data-grid-filter-panel>
</dx-data-grid>
```

### Vue (Composition API + TypeScript)

```vue
<DxDataGrid>
    <DxFilterRow    :visible="true" />
    <DxSearchPanel  :visible="true" :width="240" placeholder="Search..." />
    <DxHeaderFilter :visible="true" />
    <DxFilterPanel  :visible="true" />
</DxDataGrid>
```

```ts
import { DxDataGrid, DxFilterRow, DxSearchPanel, DxHeaderFilter, DxFilterPanel } from 'devextreme-vue/data-grid';
```

### React (TSX)

```tsx
import { DataGrid, FilterRow, SearchPanel, HeaderFilter, FilterPanel } from 'devextreme-react/data-grid';

<DataGrid>
    <FilterRow    visible={true} />
    <SearchPanel  visible={true} width={240} placeholder="Search..." />
    <HeaderFilter visible={true} />
    <FilterPanel  visible={true} />
</DataGrid>
```

### ASP.NET Core Controls

```cshtml
@(Html.DevExtreme().DataGrid()
    .ID("data-grid")
    .FilterRow(filterRow => filterRow.Visible(true))
    .SearchPanel(searchPanel => searchPanel.Visible(true).Width(240).Placeholder("Search..."))
    .HeaderFilter(headerFilter => headerFilter.Visible(true))
    .FilterPanel(filterPanel => filterPanel.Visible(true))
)
```

---

## Applying a Programmatic Filter

Use `dataSource.filter()` or the component's `filter()` method to apply a filter from code.

```js
// jQuery — filter on a column value
const grid = $('#data-grid').dxDataGrid('instance');
grid.filter(['Country', '=', 'USA']);

// Clear the filter
grid.clearFilter();
```

For a DataSource-level filter that survives reloads:

```ts
dataSource.filter(['IsActive', '=', true]);
dataSource.load();
```

---

## Per-Column Filter Configuration

Disable or customize filtering on individual columns:

```js
// jQuery — disable filtering for a specific column
{ dataField: 'InternalNotes', allowFiltering: false }

// Custom header filter values
{
    dataField: 'Status',
    headerFilter: {
        dataSource: ['Active', 'Inactive', 'Pending']
    }
}
```

```html
<!-- Angular -->
<dxi-data-grid-column dataField="InternalNotes" [allowFiltering]="false"></dxi-data-grid-column>
```

---

## Sorting

Sorting is enabled by default for all columns. Users click column headers to sort. Multi-column sort is available via Ctrl+click.

### Default sort order

```js
// jQuery — pre-sort by HireDate descending
{ dataField: 'HireDate', sortOrder: 'desc', sortIndex: 0 }
```

```html
<!-- Angular -->
<dxi-data-grid-column dataField="HireDate" sortOrder="desc" [sortIndex]="0"></dxi-data-grid-column>
```

```vue
<!-- Vue -->
<DxColumn data-field="HireDate" sort-order="desc" :sort-index="0" />
```

```tsx
// React
<Column dataField="HireDate" sortOrder="desc" sortIndex={0} />
```

```cshtml
<!-- ASP.NET Core Controls -->
@(Html.DevExtreme().DataGrid()
    .ID("data-grid")
    .Columns(columns => {
        columns.Add().DataField("HireDate").SortOrder(SortOrder.Descending).SortIndex(0);
    })
)
```

### Disable sorting globally

```js
// jQuery
$('#data-grid').dxDataGrid({ sorting: { mode: 'none' } });
```

### Disable sorting per column

```js
{ dataField: 'Photo', allowSorting: false }
```

---

## Remote Filtering and Sorting

When using a `CustomStore` with server-side data, set `remoteOperations: true` so the grid passes filter/sort state to `LoadOptions` instead of processing locally.

```js
// jQuery
$('#data-grid').dxDataGrid({ remoteOperations: true });
```

For fine-grained control:

```js
remoteOperations: {
    filtering: true,
    sorting: true,
    paging: true,
    grouping: false,    // group client-side
    summary: false      // summarize client-side
}
```

---

## Semantic Search (AI)

Semantic search matches by meaning: "clothing" finds products whose names do not contain that word. DataGrid has no built-in semantic search; the server compares embeddings and returns the matches (DevExtreme ships no AI service, the demo uses Azure OpenAI). To add it:

1. Set `remoteOperations: true`.
2. In `onEditorPreparing`, replace the search panel editor's `onValueChanged` so it reloads the data source instead of filtering on the client.
3. Send the search panel text to a server endpoint through `loadParams`.

The examples below use `createStore` from DevExtreme.AspNet.Data and pass `searchValue` through `loadParams`. A `CustomStore` works too: add `searchValue` to the request in its `load` function (see [Binding to a Remote Data Source](getting-started.md#binding-to-a-remote-data-source)).

### jQuery

Load the `devextreme-aspnet-data` script on the page: it defines `DevExpress.data.AspNet.createStore`.

~~~html
<div id="data-grid"></div>
~~~

```js
let searchValue = '';

$('#data-grid').dxDataGrid({
    dataSource: DevExpress.data.AspNet.createStore({
        key: 'ID',
        loadUrl: '/api/products/search',
        loadParams: { searchValue: () => searchValue }
    }),
    remoteOperations: true,
    searchPanel: { visible: true },
    onEditorPreparing(e) {
        if (e.parentType === 'searchPanel') {
            let timeout;
            e.editorOptions.onValueChanged = (args) => {
                clearTimeout(timeout);
                timeout = setTimeout(() => {
                    searchValue = args.value;
                    e.component.getDataSource().reload();
                }, e.updateValueTimeout);
            };
        }
    }
});
```

### Angular, Vue and React

Use the same pattern with the framework's own bindings: a `DataSource` over `createStore` (`devextreme-aspnet-data-nojquery`) with `loadParams: { searchValue: () => ... }`, and the `onEditorPreparing` handler from the jQuery example.

- **Angular**: keep `searchValue` as a component field, bind `(onEditorPreparing)`, and reload with `this.dataSource.reload()`.
- **Vue**: keep `searchValue` as a plain variable (or a `ref`, read as `.value`) and bind `@editor-preparing`.
- **React**: keep the text in `useRef`, not `useState`, so `loadParams` does not read a stale value. Create the `DataSource` with `useMemo` and the handler with `useCallback`.

### ASP.NET Core Controls

```cshtml
@(Html.DevExtreme().DataGrid()
    .ID("data-grid")
    .DataSource(d => d.Mvc()
        .Controller("ProductsSearch")
        .LoadAction("Get")
        .Key("ID")
        .LoadParams(new { searchValue = new JS("getSearchValue") })
    )
    .RemoteOperations(true)
    .SearchPanel(searchPanel => searchPanel.Visible(true))
    .OnEditorPreparing("onEditorPreparing")
)

<script>
    let searchValue = '';

    function getSearchValue() { return searchValue; }

    function onEditorPreparing(e) {
        if (e.parentType === 'searchPanel') {
            let timeout;
            e.editorOptions.onValueChanged = function(args) {
                clearTimeout(timeout);
                timeout = setTimeout(() => {
                    searchValue = args.value;
                    e.component.getDataSource().reload();
                }, e.updateValueTimeout);
            };
        }
    }
</script>
```

The server action reads `searchValue`, for example `Get(string searchValue, DataSourceLoadOptions loadOptions)`.

> **Demos**: [DataGrid — Semantic Search](https://js.devexpress.com/Demos/WidgetsGallery/Demo/DataGrid/SemanticSearch/) (jQuery, Angular, React, Vue), [ASP.NET Core DataGrid — Semantic Search](https://demos.devexpress.com/AspNetCore/Demo/DataGrid/SemanticSearch)
