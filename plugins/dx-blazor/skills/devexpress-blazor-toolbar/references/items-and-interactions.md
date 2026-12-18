# Items and Interactions — DevExpress Blazor Toolbar

## When to Use This Reference

- Adding drop-down sub-menus to toolbar items
- Creating checked or radio-group items
- Handling click events
- Adding icons, navigation links, and tooltips
- Using custom item templates
- Submitting a form from a toolbar button
- Binding the toolbar to a data collection and handling its item clicks

## Item Alignment

Use `Alignment="ToolbarItemAlignment.Right"` to push items to the right side of the toolbar:

```razor
<DxToolbar>
    <DxToolbarItem Text="New" />
    <DxToolbarItem Text="Save" />
    <DxToolbarItem Text="Settings"
                   IconUrl="@Icons.SettingsGear"
                   Alignment="ToolbarItemAlignment.Right" />
</DxToolbar>
```

## Visual Separators

Use `BeginGroup="true"` to insert a vertical separator before an item:

```razor
<DxToolbar>
    <DxToolbarItem Text="Cut" />
    <DxToolbarItem Text="Copy" />
    <DxToolbarItem Text="Paste" />
    <DxToolbarItem Text="Undo" BeginGroup="true" />
    <DxToolbarItem Text="Redo" />
</DxToolbar>
```

## Drop-Down Sub-Menus

Nest `DxToolbarItem` components inside a parent item's `Items` tag to create a drop-down:

```razor
<DxToolbar>
    <DxToolbarItem Text="Format">
        <Items>
            <DxToolbarItem Text="Bold" />
            <DxToolbarItem Text="Italic" />
            <DxToolbarItem Text="Underline" />
        </Items>
    </DxToolbarItem>
    <DxToolbarItem Text="Insert">
        <Items>
            <DxToolbarItem Text="Image" />
            <DxToolbarItem Text="Table" />
            <DxToolbarItem Text="Link" />
        </Items>
    </DxToolbarItem>
</DxToolbar>
```

Control how the sub-menu appears with `DropDownDisplayMode` on the toolbar or individual item:

```razor
<!-- Modal dialog for this item only -->
<DxToolbarItem Text="Help"
               DropDownDisplayMode="DropDownDisplayMode.ModalDialog">
    <Items>
        <DxToolbarItem Text="Documentation" />
        <DxToolbarItem Text="About" />
    </Items>
</DxToolbarItem>
```

Available values: `Auto` (default), `DropDown`, `ModalDialog`, `ModalBottomSheet`.

## Click Events

Handle clicks with the `Click` event callback:

```razor
<DxToolbar>
    <DxToolbarItem Text="Delete" Click="OnDeleteClicked" />
</DxToolbar>

@code {
    void OnDeleteClicked(ToolbarItemClickEventArgs e) {
        Console.WriteLine($"Clicked: {e.ItemName}");
    }
}
```

For items without child items, `Click` fires when the user clicks the item.

## Navigation Links

Use `NavigateUrl` for items that should navigate to a URL. These work even without interactive render mode:

```razor
<DxToolbar>
    <DxToolbarItem Text="Home" NavigateUrl="/" />
    <DxToolbarItem Text="Docs" NavigateUrl="https://docs.devexpress.com" />
</DxToolbar>
```

## Icons

Use the **DevExpress Icon Library** (`DevExpress.Images.Blazor` NuGet package) and assign icons through `IconUrl`. Icons adapt to the current theme (Fluent / Classic) and `SizeMode` automatically:

```razor
@* _Imports.razor: @using DevExpress.Images.Blazor *@
<DxToolbarItem Text="New"  IconUrl="@Icons.DocumentBlank" />
<DxToolbarItem Text="Save" IconUrl="@Icons.Save" />

<!-- Monochrome icon colored through IconCssClass (applied to the icon's <svg>) -->
<DxToolbarItem Text="Delete" IconUrl="@Icons.Delete.PaletteNeutral" IconCssClass="icon-danger" />
```

```css
/* global CSS (wwwroot/app.css): the class lands on the inner <svg> */
.icon-danger { color: var(--dxds-icon-color-red, #ED3D3B); }
```

- `IconUrl` takes precedence over `IconCssClass`. When `IconUrl` is set, `IconCssClass` only styles the icon.
- `IconCssClass` alone still accepts an icon-font class when the project already references that font.
- For version-specific icon API, see [Icons](../SKILL.md#icons).
- In data-bound mode, store `Icons.*` values in a `string` data field and map it with `DxToolbarDataMapping.IconUrl`.
- For icon-only items (no `Text`), set `Tooltip` and `AdaptiveText` so the item has an accessible name and a label in the overflow menu.
- Library icons follow the size mode; a `SizeNN` modifier does not fix the rendered size. For a fixed pixel size, set `width` and `height` in an `IconCssClass` class.

Do not guess icon names: a name that does not exist fails the build with `CS0117`. Use names from the examples in this skill, or look up names, variants, and modifiers in [DevExpress Icon Library](https://docs.devexpress.com/Blazor/406294/styling-and-themes/icons/icon-library).

## Checked Items (Toggle)

Use `@bind-Checked` and `GroupName` to create checkable items. Items with a unique `GroupName` act as toggles. Items sharing a `GroupName` act as a radio group — only one can be checked at a time:

```razor
<DxToolbar>
    <!-- Toggle item (on/off) -->
    <DxToolbarItem @bind-Checked="ShowPanel"
                   GroupName="ShowPanel"
                   Text="Show Panel"
                   IconUrl="@Icons.ListBullet" />

    <!-- Radio group (only one checked at a time) -->
    <DxToolbarItem @bind-Checked="ViewList"
                   GroupName="ViewMode"
                   Text="List View"
                   BeginGroup="true" />
    <DxToolbarItem @bind-Checked="ViewGrid"
                   GroupName="ViewMode"
                   Text="Grid View" />
    <DxToolbarItem @bind-Checked="ViewCard"
                   GroupName="ViewMode"
                   Text="Card View" />
</DxToolbar>

@code {
    bool ShowPanel { get; set; } = true;
    bool ViewList  { get; set; } = true;
    bool ViewGrid  { get; set; } = false;
    bool ViewCard  { get; set; } = false;
}
```

> **Always set `GroupName`**: an item with `@bind-Checked` and no `GroupName` never toggles, so give every independent toggle its own unique name.

## Tooltips

```razor
<DxToolbarItem IconUrl="@Icons.Save"
               Tooltip="Save"
               Click="SaveToCloud" />
```

## Custom Item Content

Use `ChildContent` when you want to replace only the inner content area and keep the default item border, icon layout, and drop-down button:

```razor
<DxToolbarItem Text="Docs">
    <ChildContent>
        <span class="text-decoration-underline text-primary">Docs</span>
    </ChildContent>
    <Items>
        <DxToolbarItem Text="API Reference" />
        <DxToolbarItem Text="Examples" />
    </Items>
</DxToolbarItem>
```

Use `Template` when you need to replace the entire item surface with fully custom markup, **or when the item must contain an interactive element** (input, `DxSearchBox`, `DxSpinEdit`, `DxComboBox`). A toolbar item renders as a `<button>` element and HTML does not allow interactive content inside a button, so keep `ChildContent` for non-interactive markup (text, badges, icons).

Set the width on the editor's own `CssClass`. Theme rules can outrank a single-class selector, so scope the selector under the toolbar's own `CssClass`:

```razor
<DxToolbar CssClass="my-toolbar">
    <Items>
        <DxToolbarItem>
            <Template>
                <DxSearchBox CssClass="toolbar-search-box" aria-label="Search" />
            </Template>
        </DxToolbarItem>
    </Items>
</DxToolbar>
```

```css
.my-toolbar .toolbar-search-box {
    width: 200px;
}
```

The item grows to fit the editor. These do not set the editor's width:

- A width on the item's `CssClass`, even with `w-100` on the editor: the item gets wider, but the editor inside keeps its default width.
- A `Width` attribute on the editor: it has no effect.
- A CSS rule for the inner `input` element: it does not size the editor's root element.

`Template` replaces the whole item content, so built-in visuals such as the default border and the drop-down button are not preserved. If editors in neighboring templated items sit closer together than regular items, add a margin through the item's `CssClass`, or use `BeginGroup="true"` if a group separator is acceptable.

## Form Submission

Set `SubmitFormOnClick="true"` on a toolbar item placed inside the `EditForm` to submit the form when the item is clicked:

```razor
<EditForm Model="model" OnValidSubmit="HandleSubmit">
    <DataAnnotationsValidator />

    <DxToolbar>
        <DxToolbarItem Text="Submit" SubmitFormOnClick="true" />
    </DxToolbar>

    <InputText @bind-Value="model.Name" />
</EditForm>

@code {
    MyModel model = new();

    void HandleSubmit() {
        // Called by EditForm when the model is valid
    }
}
```

> `EditContext.Validate()` only runs validation - it does not submit the form or invoke the submit callbacks. Use `SubmitFormOnClick="true"` to submit from a toolbar item.

## Item Visibility and Enabled State

```razor
<DxToolbarItem Text="Delete"
               Enabled="@canDelete"
               Visible="@isAdmin" />

@code {
    bool canDelete = false;
    bool isAdmin = true;
}
```

## Data Binding

Bind the toolbar to a flat or hierarchical data collection. Use `DxToolbarDataMapping` to map data properties to toolbar item properties:

```razor
<DxToolbar Data="@menuItems">
    <DataMappings>
        <DxToolbarDataMapping Text="Label" Key="Id" ParentKey="ParentId" />
    </DataMappings>
</DxToolbar>

@code {
    record MenuItem(int Id, int? ParentId, string Label);

    List<MenuItem> menuItems = new() {
        new(1, null, "File"),
        new(2, 1,    "New"),
        new(3, 1,    "Open"),
        new(4, 1,    "Save"),
        new(5, null, "Edit"),
        new(6, 5,    "Cut"),
        new(7, 5,    "Copy"),
        new(8, 5,    "Paste"),
    };
}
```

Top-level items have `ParentKey` value = `null` (or the default of the key type). The `DxToolbarDataMapping` properties are listed in `SKILL.md`.

### Handle Item Clicks

When using `Data`, handle item interactions via the toolbar-level `ItemClick` event:

```razor
<DxToolbar Data="@items" ItemClick="OnItemClick">
    <DataMappings>
        <DxToolbarDataMapping Text="Label" Key="Id" ParentKey="ParentId" Name="Code" />
    </DataMappings>
</DxToolbar>

@code {
    record MenuItem(int Id, int? ParentId, string Code, string Label);

    List<MenuItem> items = new() {
        new(1, null, "file", "File"),
        new(2, 1,    "new",  "New"),
        new(3, 1,    "save", "Save"),
    };

    void OnItemClick(ToolbarItemClickEventArgs e) {
        Console.WriteLine($"Clicked item: {e.ItemName}"); // ItemName is the mapped Name value (null if Name is not mapped)
    }
}
```

## Global Click Handler (Template-Based Items)

For template-based toolbars (`<Items>` mode), use `DxToolbar.ItemClick` as an alternative to wiring `Click` on each item. Assign a `Name` to each item for identification:

```razor
<DxToolbar ItemClick="OnItemClick">
    <Items>
        <DxToolbarItem Text="New"  Name="new" />
        <DxToolbarItem Text="Open" Name="open" />
        <DxToolbarItem Text="Save" Name="save" />
    </Items>
</DxToolbar>

@code {
    void OnItemClick(ToolbarItemClickEventArgs e) {
        switch (e.ItemName) {
            case "new":  OnNew();  break;
            case "open": OnOpen(); break;
            case "save": OnSave(); break;
        }
    }

    void OnNew()  { }
    void OnOpen() { }
    void OnSave() { }
}
```

## Split Drop-Down Button

Use `SplitDropDownButton="true"` on a parent item to split it into a main button and a separate drop-down arrow. Clicking the main area fires `Click`; clicking the arrow opens the sub-menu:

```razor
<DxToolbar>
    <Items>
        <DxToolbarItem Text="Paste" SplitDropDownButton="true" Click="OnPaste">
            <Items>
                <DxToolbarItem Text="Paste Special" />
                <DxToolbarItem Text="Paste as Plain Text" />
                <DxToolbarItem Text="Paste Formatting Only" />
            </Items>
        </DxToolbarItem>
    </Items>
</DxToolbar>

@code {
    void OnPaste(ToolbarItemClickEventArgs _) { /* main paste action */ }
}
```

> `SplitDropDownButton` requires the parent item to have child `<Items>`. Without children, the button renders normally.
