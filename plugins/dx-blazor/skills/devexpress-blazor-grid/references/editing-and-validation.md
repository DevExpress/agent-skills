# Editing & Validation — Blazor Grid

When you need to: enable CRUD operations; choose an edit mode; handle save and delete events; validate user input; customize the edit form.

## Edit Modes

Set `EditMode` on `DxGrid`:

| Mode | Description |
|---|---|
| `GridEditMode.EditRow` | In-place editors appear in all cells of the edited row |
| `GridEditMode.EditForm` | An inline form replaces the edited row |
| `GridEditMode.PopupEditForm` | A popup dialog contains the edit form |
| `GridEditMode.EditCell` | Click any cell to open an in-place editor for that cell alone (batch editing) |

## Required Events

| Event | Args | When It Fires |
|---|---|---|
| `EditModelSaving` | `GridEditModelSavingEventArgs` | User clicks Save after editing a row (new or existing) |
| `DataItemDeleting` | `GridDataItemDeletingEventArgs` | User clicks Delete |
| `CustomizeEditModel` | `GridCustomizeEditModelEventArgs` | Before the edit form opens — use to initialize new-row defaults |

## Minimal Editing Setup

```razor
<DxGrid Data="@Items"
        KeyFieldName="Id"
        EditMode="GridEditMode.EditRow"
        EditModelSaving="OnSave"
        DataItemDeleting="OnDelete">
    <Columns>
        <DxGridCommandColumn />
        <DxGridDataColumn FieldName="Name" />
        <DxGridDataColumn FieldName="Price" />
    </Columns>
</DxGrid>

@code {
    List<Product> Items { get; set; } = new();

    void OnSave(GridEditModelSavingEventArgs e) {
        var model = (Product)e.EditModel;
        if (e.IsNew)
            Items.Add(model);
        else
            e.CopyChangesToDataItem();  // copies edit model changes to the data item
    }

    void OnDelete(GridDataItemDeletingEventArgs e) {
        Items.Remove((Product)e.DataItem);
    }
}
```

## EF Core Editing Pattern

```razor
@using Microsoft.EntityFrameworkCore
@inject IDbContextFactory<AppDbContext> DbFactory
@implements IDisposable

<DxGrid Data="@Products"
        KeyFieldName="Id"
        EditMode="GridEditMode.EditForm"
        CustomizeEditModel="OnCustomizeEditModel"
        EditModelSaving="OnSave"
        DataItemDeleting="OnDelete">
    <Columns>
        <DxGridCommandColumn />
        <DxGridDataColumn FieldName="Name" />
        <DxGridDataColumn FieldName="Price" />
    </Columns>
</DxGrid>

@code {
    IEnumerable<Product> Products;
    AppDbContext Db;

    protected override async Task OnInitializedAsync() {
        Db = DbFactory.CreateDbContext();
        Products = await Db.Products.ToListAsync();
    }

    void OnCustomizeEditModel(GridCustomizeEditModelEventArgs e) {
        // Initialize defaults for new rows
        if (e.IsNew)
            ((Product)e.EditModel).CreatedAt = DateTime.UtcNow;
    }

    async Task OnSave(GridEditModelSavingEventArgs e) {
        var model = (Product)e.EditModel;
        if (e.IsNew)
            await Db.Products.AddAsync(model);
        else
            e.CopyChangesToDataItem();
        await Db.SaveChangesAsync();
        Products = await Db.Products.ToListAsync();
    }

    async Task OnDelete(GridDataItemDeletingEventArgs e) {
        Db.Products.Remove((Product)e.DataItem);
        await Db.SaveChangesAsync();
        Products = await Db.Products.ToListAsync();
    }

    public void Dispose() => Db?.Dispose();
}
```

## GridEditModelSavingEventArgs Members

| Member | Type | Description |
|---|---|---|
| `EditModel` | `object` | The edit model (a copy of the data item) — cast to your type |
| `DataItem` | `object` | The original data item (null when `IsNew` is true) |
| `IsNew` | `bool` | True when a new row is being created |
| `CopyChangesToDataItem()` | `void` | Copies edit model property values to the original data item |
| `Reload` | `bool?` | `false` skips the automatic reload; see [Reload After Saving or Deleting](#reload-after-saving-or-deleting) |

## GridDataItemDeletingEventArgs Members

| Member | Type | Description |
|---|---|---|
| `DataItem` | `object` | The data item to delete — cast to your type |
| `Reload` | `bool?` | `false` skips the automatic reload; see [Reload After Saving or Deleting](#reload-after-saving-or-deleting) |

### Reload After Saving or Deleting

The Grid reloads its data after the `EditModelSaving` / `DataItemDeleting` handler returns. Update the bound collection in the handler and let the Grid do the reload:

```csharp
void OnEditModelSaving(GridEditModelSavingEventArgs e) {
    var model = (Product)e.EditModel;
    if (e.IsNew)
        Items.Add(model);
    else
        e.CopyChangesToDataItem();
    // The Grid reloads itself after the handler returns
}
```

When you call `Grid.Reload()` inside a handler yourself, set `e.Reload = false` to avoid a second reload. Call `Grid.Reload()` when the bound collection changes outside these handlers (for example, a button that modifies a `List<T>`).

## Input Validation

The Grid validates using DataAnnotation attributes on the edit model:

```csharp
public class Product {
    public int Id { get; set; }

    [Required(ErrorMessage = "Name is required")]
    [StringLength(100)]
    public string Name { get; set; }

    [Range(0.01, 99999.99, ErrorMessage = "Price must be between 0.01 and 99999.99")]
    public decimal Price { get; set; }
}
```

No additional Grid configuration is needed — the Grid reads DataAnnotation attributes automatically and highlights invalid fields.

## Programmatic Editing

```csharp
// Start editing a row
await Grid.StartEditDataItemAsync(dataItem);

// Start creating a new row
await Grid.StartEditNewRowAsync();

// Save the current edit (EditCell mode)
await Grid.SaveChangesAsync();

// Cancel editing
await Grid.CancelEditAsync();
```

## Popup Edit Form Size

Assign a CSS class with `PopupEditFormCssClass` and set the size in that class:

```razor
<DxGrid EditMode="GridEditMode.PopupEditForm"
        PopupEditFormCssClass="my-popup">
```

```css
.my-popup {
    min-width: 800px;
}
```

The popup is 500px wide by default and has its own `max-width`, so a lone `width` in your class has no effect. To make the popup wider, set `min-width` (as the DevExpress docs sample does). If a rule is still ignored, make the selector more specific than a single class.
