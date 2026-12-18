# Data Binding — Blazor Grid

When you need to: bind the Grid to different data sources; choose between in-memory, EF Core, server-mode, or custom binding; understand feature availability per binding mode.

## Data Binding Modes

| Mode | Best For | Large Datasets | WASM |
|---|---|---|---|
| **In-memory** (`List<T>`, `IEnumerable<T>`) | Small/medium collections | ❌ | ✅ |
| **GridDevExtremeDataSource\<T\>** over an `IQueryable<T>` (e.g. a `DbSet<T>`) | Large datasets; the query provider (EF Core, LINQ to Objects) shapes the data | ✅ | ✅ over a Web API URL; a DbContext runs on the server only |
| **Server Mode** (`EntityInstantFeedbackSource`) | Large datasets (10,000+ rows) | ✅ | ❌ |
| **GridDevExtremeDataSource\<T\>** over a Web API | `IQueryable` published as an HTTP service (DevExtreme.AspNet.Data) | ✅ | ✅ |
| **GridCustomDataSource** | Full custom implementation | ✅ | ✅ |

## In-Memory Data Binding

Bind the `Data` property to any `IEnumerable<T>` or `IListSource`:

```razor
<DxGrid Data="@Items" KeyFieldName="Id">
    <Columns>
        <DxGridDataColumn FieldName="Name" />
        <DxGridDataColumn FieldName="Amount" />
    </Columns>
</DxGrid>

@code {
    List<Product> Items { get; set; }

    protected override void OnInitialized() {
        Items = ProductService.GetAll();
    }
}
```

## EF Core — Large IQueryable via GridDevExtremeDataSource

Wrap the `IQueryable<T>` (e.g., a `DbSet<T>`) in a `GridDevExtremeDataSource<T>` and assign the wrapper to `Data`. The Grid loads data on demand and delegates sorting, filtering, grouping, and summaries to the query provider:

```razor
@using Microsoft.EntityFrameworkCore
@inject IDbContextFactory<NorthwindContext> DbFactory
@implements IDisposable

<DxGrid Data="@GridDataSource" KeyFieldName="EmployeeId">
    <Columns>
        <DxGridDataColumn FieldName="FirstName" />
        <DxGridDataColumn FieldName="LastName" />
    </Columns>
</DxGrid>

@code {
    object GridDataSource { get; set; }
    NorthwindContext Db { get; set; }

    protected override void OnInitialized() {
        Db = DbFactory.CreateDbContext();
        GridDataSource = new GridDevExtremeDataSource<Employee>(Db.Employees);
    }

    public void Dispose() => Db?.Dispose();
}
```

For a small or medium table, load it into a list instead (`Employees = await Db.Employees.ToListAsync();`) and bind as [in-memory](#in-memory-data-binding) data.

### GridDevExtremeDataSource Limitations

- Edit Cell mode, custom sorting, and custom summaries are unavailable
- Interval and custom grouping are unavailable
- Search, filtering, sorting, and grouping by display text are unavailable
- Unbound columns are unavailable
- `AllPages` mode of the Select All checkbox is unavailable
- Call `WaitForDataLoadAsync()` before API that reads Grid data (`GetRowValue`, `GetTotalSummaryValue`, ...) and `WaitForRemoteSourceRowLoadAsync(int)` before API that takes a visible row index (`SelectRow`, `StartEditRowAsync`, `SetFocusedRowIndex`, ...)
- Specify `KeyFieldName` to call `SetFocusedDataItemAsync` or to export selected rows only

## Server Mode (Large Datasets — Blazor Server only)

Use `EntityInstantFeedbackSource` (async, non-blocking) or `EntityServerModeSource` (synchronous) for 10,000+ rows. The Grid loads data on demand; all shaping is delegated to the database.

```razor
@using DevExpress.Data.Linq
@using Microsoft.EntityFrameworkCore
@inject IDbContextFactory<NorthwindContext> DbFactory
@implements IDisposable

<DxGrid Data="@DataSource" KeyFieldName="EmployeeId">
    <Columns>
        <DxGridDataColumn FieldName="FirstName" />
        <DxGridDataColumn FieldName="LastName" />
    </Columns>
</DxGrid>

@code {
    EntityInstantFeedbackSource DataSource;
    NorthwindContext Db;

    protected override void OnInitialized() {
        Db = DbFactory.CreateDbContext();
        DataSource = new EntityInstantFeedbackSource(e => {
            e.KeyExpression = "EmployeeId";
            e.QueryableSource = Db.Employees;
        });
    }

    public void Dispose() {
        DataSource?.Dispose();
        Db?.Dispose();
    }
}
```

Required NuGet: `DevExpress.Data` (included with `DevExpress.Blazor`).
Required namespace: `DevExpress.Data.Linq`.

### Server Mode Limitations

The following features are **not supported** with `EntityServerModeSource` / `EntityInstantFeedbackSource`:

- Edit Cell mode
- Sorting/filtering by display text
- Custom sort/group algorithms
- Unbound columns whose values are calculated in the `UnboundColumnData` event (`UnboundExpression` unbound columns are supported)
- Custom summaries (only `Finalize` stage fires)

## Feature Support Matrix

| Feature | In-Memory | GridDevExtremeDataSource | Server Mode | Custom |
|---|---|---|---|---|
| Sorting | ✅ | ✅ | ✅ | ✅ |
| Grouping | ✅ | ✅ | ✅ | ✅ |
| Filtering | ✅ | ✅ | ✅ | ✅ |
| Interval grouping | ✅ | ❌ | ✅ | ❌ |
| Total/Group summaries | ✅ | ✅ | ✅ | ✅ |
| Unbound columns | ✅ | ❌ | ⚠️ | ❌ |
| Edit Row / Edit Form | ✅ | ✅ | ✅ | ✅ |
| Edit Cell | ✅ | ❌ | ❌ | ⚠️ |
| Custom summaries | ✅ | ❌ | ⚠️ | ❌ |
| WebAssembly | ✅ | ✅ | ❌ | ✅ |
