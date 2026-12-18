# Adaptivity and Appearance — DevExpress Blazor Toolbar

## When to Use This Reference

- Configuring adaptive layout for narrow containers or mobile screens
- Applying render styles (Contained, Plain) to the toolbar or individual items
- Setting size mode (Small, Medium, Large)
- Controlling drop-down display modes
- Styling items with `CssClass` (where the CSS rule must live)
- Customizing the toolbar title

## Adaptivity

`DxToolbar` can automatically hide item text or move items to an overflow submenu when the container is too narrow to show everything.

### Collapse Items to Icons

When the container narrows, items that have an icon (`IconUrl` or `IconCssClass`) collapse to icon-only display (text hidden):

```razor
<DxToolbar AdaptivityAutoCollapseItemsToIcons="true">
    <DxToolbarItem Text="Bold"   IconUrl="@Icons.TextFontBold" />
    <DxToolbarItem Text="Italic" IconUrl="@Icons.TextFontItalic" />
    <DxToolbarItem Text="Save"   IconUrl="@Icons.Save" />
</DxToolbar>
```

### Hide Root Items to Overflow Submenu

When there is insufficient space, root-level items without enough room are moved to an overflow drop-down button:

```razor
<DxToolbar AdaptivityMinRootItemCount="2">
    <DxToolbarItem Text="Bold"   IconUrl="@Icons.TextFontBold"   AdaptivePriority="1" AdaptiveText="Bold" />
    <DxToolbarItem Text="Italic" IconUrl="@Icons.TextFontItalic" AdaptivePriority="1" AdaptiveText="Italic" />
    <DxToolbarItem Text="Undo"   IconUrl="@Icons.ArrowUndo" AdaptivePriority="2" AdaptiveText="Undo" />
    <DxToolbarItem Text="Redo"   IconUrl="@Icons.ArrowRedo" AdaptivePriority="2" AdaptiveText="Redo" />
</DxToolbar>
```

### Adaptivity Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `AdaptivityAutoCollapseItemsToIcons` | `bool` | `false` | Collapses item text when space is limited |
| `AdaptivityAutoHideRootItems` | `bool` | `true` | Moves root items to overflow submenu |
| `AdaptivityMinRootItemCount` | `int` | `0` | Keep at least N root items visible |

### Per-Item Adaptive Properties

| Property | Type | Description |
|---|---|---|
| `AdaptivePriority` | `int` | Items with a **higher** value are hidden first; items with lower values stay visible longer (default: `0`) |
| `AdaptiveText` | `string` | Text used when the item appears in the overflow submenu |

## Render Styles

Control the visual fill style of toolbar items.

### Toolbar-Level Style

Applies the same style to all items:

```razor
<!-- Contained (filled background) -->
<DxToolbar ItemRenderStyleMode="ToolbarRenderStyleMode.Contained">
    <DxToolbarItem Text="Save" RenderStyle="ButtonRenderStyle.Success" />
    <DxToolbarItem Text="Delete" RenderStyle="ButtonRenderStyle.Danger" />
</DxToolbar>

<!-- Plain (no background, bordered) -->
<DxToolbar ItemRenderStyleMode="ToolbarRenderStyleMode.Plain">
    <DxToolbarItem Text="Action" />
</DxToolbar>
```

### Per-Item Style

Override the style for a specific item:

```razor
<DxToolbar>
    <DxToolbarItem Text="Bold" />
    <DxToolbarItem Text="Delete"
                   RenderStyle="ButtonRenderStyle.Danger"
                   RenderStyleMode="ButtonRenderStyleMode.Contained" />
</DxToolbar>
```

### Available Render Styles (`ButtonRenderStyle`)

`Primary`, `Secondary`, `Success`, `Info`, `Warning`, `Danger`, `Dark`, `Light`, `Link`

## Item CSS Classes

Use an item's `CssClass` for custom appearance (background, border, text color) and `DropDownCssClass` for its drop-down panel. Where the CSS rule lives decides whether it matches:

- **Global stylesheet**: put the rule in a stylesheet such as `wwwroot/app.css`, linked in `App.razor`. A plain `.my-class` selector works there.
- **Scoped `Component.razor.css`**: works only if `<Project>.styles.css` is linked, and the selector must start with `::deep` (`::deep .my-class`); a plain `.my-class` never matches. `::deep` compiles to `[b-xxx] .my-class`, so the Toolbar must also sit inside an element written in that component's own markup (any wrapper `<div>`, whatever its class). A Toolbar placed directly at the component root is not matched.

## Size Mode

Control the size of toolbar items. Applies to the component and all its children:

```razor
<DxToolbar SizeMode="SizeMode.Small">
    <DxToolbarItem Text="Compact Action" />
</DxToolbar>
```

Available: `Small`, `Medium` (default), `Large`.

## Drop-Down Display Mode

Control how sub-menus are shown. Set at the toolbar level or per item:

```razor
<!-- All drop-downs show as modal dialogs -->
<DxToolbar DropDownDisplayMode="DropDownDisplayMode.ModalDialog">
    <DxToolbarItem Text="Options">
        <Items>
            <DxToolbarItem Text="Settings" />
            <DxToolbarItem Text="Preferences" />
        </Items>
    </DxToolbarItem>
</DxToolbar>

<!-- Bottom sheet for mobile UX -->
<DxToolbar DropDownDisplayMode="DropDownDisplayMode.ModalBottomSheet">
    <DxToolbarItem Text="Share">
        <Items>
            <DxToolbarItem Text="Copy Link" />
            <DxToolbarItem Text="Send by Email" />
        </Items>
    </DxToolbarItem>
</DxToolbar>
```

## Toolbar Title

Display a static title or use a custom template:

```razor
<!-- Static title text -->
<DxToolbar Title="My Document">
    <DxToolbarItem Text="Save" />
</DxToolbar>

<!-- Custom title template (e.g., editable field) -->
<DxToolbar>
    <TitleTemplate>
        <InputText @bind-Value="documentTitle"
                   class="form-control form-control-sm"
                   style="width: 200px;" />
    </TitleTemplate>
    <Items>
        <DxToolbarItem Text="Save" />
    </Items>
</DxToolbar>

@code {
    string documentTitle = "Untitled";
}
```
