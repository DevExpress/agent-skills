# AccordionItem Settings and Customization

`AccordionItem` is the single element class used for both **root items** (top-level entries) and **subitems** (nested children). It has three customizable regions — **Header**, **Glyph**, and **Content** — plus a set of state and behavior properties (`ItemDisplayMode`, `ExpandButtonPosition`, animation, selection). This page covers what's configurable through properties and templates.

## When to Use This Reference

Use this when you need to:

- Customize an item's caption (`Header`) — text, custom UI, multi-line layouts
- Set or template the glyph (`Glyph`, `GlyphTemplate`, `GlyphPosition`)
- Embed editors / images / panels as item content
- Control expand-button placement and click behavior
- Configure expand / collapse animation
- Replace items via `ItemDisplayMode`, or add separator lines (`Separator`, v26.2+)
- Show a count, dot, or status icon on an item (`dx:Badge.Badge`, v26.2+)
- Show a different glyph for the selected item (`SelectedGlyph`) and color monochrome glyphs by item state (`ColorGlyphsByItemState`, v26.2+)

## AccordionItem Anatomy

Each item has three regions:

- **Header** — the caption area: text by default, but accepts any `UIElement`.
- **Glyph** — an icon, typically next to or above the header.
- **Nested content** — children placed directly inside the item element. Use sub-`AccordionItem` elements for menu hierarchy, or any other `UIElement` (editors, panels) for an inline body.
- **Expand-Collapse button** — the arrow that toggles children visibility.

## Header Customization

### Plain Text Caption

```xaml
<dxa:AccordionItem Header="Root Item">
    <dxa:AccordionItem Header="SubItem"/>
</dxa:AccordionItem>
```

### Custom UI in the Header

`Header` accepts any object:

```xaml
<dxa:AccordionItem>
    <dxa:AccordionItem.Header>
        <StackPanel Orientation="Horizontal">
            <Label Foreground="Red">Sub Item</Label>
            <dxe:SpinEdit Margin="20,0" Value="1"/>
        </StackPanel>
    </dxa:AccordionItem.Header>
</dxa:AccordionItem>
```

The header can host editors, badges, status indicators — anything WPF can render.

### Header as Whole Item

Setting `ItemDisplayMode="Header"` replaces the entire item with the `Header` content — the glyph, expand button, and item margins are dropped. Use this when the "item" is really just a custom UI element disguised as a menu entry:

```xaml
<dxa:AccordionItem ItemDisplayMode="Header">
    <dxa:AccordionItem.Header>
        <Border Background="LightCoral" Padding="8">
            <TextBlock Text="Custom Section Divider"/>
        </Border>
    </dxa:AccordionItem.Header>
</dxa:AccordionItem>
```

## Glyph Customization

### Specify a Glyph

```xaml
<dxa:AccordionItem Header="Root Item"
                   Glyph="{dx:DXImage Image=Image_32x32.png}">
    <dxa:AccordionItem Header="SubItem"
                       Glyph="{dx:DXImage Image=Map_16x16.png}"/>
</dxa:AccordionItem>
```

Use the `{dx:DXImage Image=...}` markup extension to reference the bundled DevExpress images, or `{dx:DXImage SvgImages/<Category>/<Name>.svg}` for SVG icons. Custom images: assign any `ImageSource`.

### Glyph Position

`AccordionItem.GlyphPosition` overrides the control-wide `AccordionControl.ItemGlyphPosition`:

```xaml
<dxa:AccordionItem Header="Root Item"
                   Glyph="{dx:DXImage Image=Walking_16x16.png}"
                   GlyphPosition="Right">
    ...
</dxa:AccordionItem>
```

| `GlyphPosition` | Where the icon renders |
|---|---|
| `Left` (default) | Before the header text |
| `Top` | Above the header text |
| `Right` | After the header text |
| `None` | No glyph |

There is no `Bottom` value.

To set it for all items at once: `AccordionControl.ItemGlyphPosition`.

### Custom Glyph Template

For non-trivial glyph rendering (border, badge, overlay):

```xaml
<dxa:AccordionItem Header="Root Item"
                   Glyph="{dx:DXImage Image=Walking_16x16.png}">
    <dxa:AccordionItem.GlyphTemplate>
        <DataTemplate>
            <Border BorderThickness="1" BorderBrush="Black" Background="LightYellow">
                <Image Source="{Binding}" Margin="5"/>
            </Border>
        </DataTemplate>
    </dxa:AccordionItem.GlyphTemplate>
</dxa:AccordionItem>
```

The `Binding` in the template resolves to the `Glyph` property value. If you have multiple templates depending on item state, set `GlyphTemplateSelector` to a `DataTemplateSelector`.

## Selected Glyph and Glyph Colors (v26.2+)

`AccordionItem.SelectedGlyph` replaces `Glyph` while the item is selected — for example, a filled icon for the selected item and outline icons for the rest (Microsoft Teams / WinUI pattern). In the NavigationRail rail, a group also shows its `SelectedGlyph` while one of its child items is selected. Without `SelectedGlyph`, the item keeps `Glyph`. The read-only `AccordionItem.ActualGlyph` returns the glyph in use.

```xaml
<dxa:AccordionItem Header="Favorites"
                   Glyph="{dx:SvgImageSource Uri='pack://application:,,,/MyApp;component/Images/star.svg'}"
                   SelectedGlyph="{dx:SvgImageSource Uri='pack://application:,,,/MyApp;component/Images/star-filled.svg'}"/>
```

Monochrome SVG glyphs can take theme colors for item states (normal, hover, pressed, selected, disabled). `AccordionControl.ColorGlyphsByItemState` (`bool?`) controls this:

| Value | Effect |
|---|---|
| `null` (default) | Glyphs are colored by item state in `NavigationRail` view mode only |
| `True` | Colored in all view modes |
| `False` | Glyphs keep their own colors in all view modes |

Only SVG shapes with `fill="currentColor"` / `stroke="currentColor"` are recolored — for example, DevExpress icon library icons with `Palette=Neutral` (`{dx:DXImage home, Set=Fluent, Palette=Neutral}`). Colored icons and raster (PNG) images keep their colors. The read-only `ActualColorGlyphsByItemState` returns the value in effect.

## Item Content

`AccordionItem` derives from `TreeViewItem`. Nested elements inside the item tag form the item's content — both sub-items and arbitrary UI work:

```xaml
<dxa:AccordionItem Header="Volume" Glyph="...">
    <dxe:TrackBarEdit Minimum="0" Maximum="100" EditValue="{Binding Volume}"/>
</dxa:AccordionItem>
```

Editors, charts, custom panels — anything that fits the panel width works inside an `AccordionItem`.

### ItemDisplayMode

Controls how the item is rendered:

| `ItemDisplayMode` | Effect |
|---|---|
| `Default` (default) | Header + Glyph + expand button + nested children |
| `Header` | Replace the whole item with the `Header` content (no glyph, no margin) |
| `Separator` (v26.2+) | A horizontal line instead of the item — see [Separators](#separators-v262) |

To hide an item, set its `Visibility` (for example, in `ItemContainerStyle`). `AccordionItem.ItemVisibilityMode` (`Visible`, `Collapsed`, `ShowSubItems`) is **read-only** — the control sets it.

### Separators (v26.2+)

```xaml
<dxa:AccordionControl>
    <dxa:AccordionItem Header="Home"/>
    <dxa:AccordionItem Header="Mail"/>
    <dxa:AccordionItem ItemDisplayMode="Separator"/>
    <dxa:AccordionItem Header="Settings"/>
</dxa:AccordionControl>
```

- Separators work in all view modes (NavigationPane shows them only between child items of the selected group). Users cannot select, focus, or click a separator; a separator never expands, and its child items are hidden.
- Set `ItemDisplayMode` when you create the item — in XAML, or in `ItemContainerStyle` for bound items (for example, a `DataTrigger` on an `IsSeparator` data property). Switching a group with children to a separator at run time is not supported.

## Expand / Collapse Behavior

### Expand on Click

By default, clicking anywhere on the header expands / collapses the item. To require clicking only the expand-collapse arrow:

```xaml
<dxa:AccordionControl ExpandItemOnHeaderClick="False">
    ...
</dxa:AccordionControl>
```

### Expand-Button Position

| Property | Scope |
|---|---|
| `AccordionItem.ExpandButtonPosition` | Per-item override |
| `AccordionControl.RootItemExpandButtonPosition` | All root items |
| `AccordionControl.SubItemExpandButtonPosition` | All subitems |

Values (`ExpandButtonPosition` enum): `Left`, `Right`, `None` (no expand button). Defaults: root items `Right`, subitems `Left`.

```xaml
<dxa:AccordionControl RootItemExpandButtonPosition="Left"
                      SubItemExpandButtonPosition="Right">
    ...
</dxa:AccordionControl>
```

### Expand Modes (Control-Wide)

`AccordionControl.ExpandMode` decides how many items can be open at the same time:

| `ExpandMode` | Behavior |
|---|---|
| `MultipleOrNone` (default) | Multiple items can be expanded, or all collapsed. |
| `Multiple` | Multiple items can be expanded. At least one stays expanded. |
| `Single` | One item is always expanded; collapsing the active one isn't allowed. |
| `SingleOrNone` | One item at a time, or all collapsed. |

```xaml
<dxa:AccordionControl ExpandMode="SingleOrNone">
    ...
</dxa:AccordionControl>
```

### Programmatic Expand / Collapse

```csharp
accordion.ExpandItem(item);   // Expand a specific item
accordion.CollapseItem(item); // Collapse it
accordion.ExpandAll();
accordion.CollapseAll();
```

Or bind `AccordionItem.IsExpanded`:

```xaml
<dxa:AccordionItem Header="Settings"
                   IsExpanded="{Binding ShowSettings, Mode=TwoWay}"/>
```

### Animation

Default: expand / collapse animates smoothly. To disable:

```xaml
<dxa:AccordionControl AllowAnimation="False"/>
```

`AccordionItem.AllowAnimation` is **read-only** — items take the value from `AccordionControl.AllowAnimation`. Do not set it on an item.

## Selection

`AccordionItem.IsSelected` is bindable; `AccordionControl.SelectedItem` exposes the currently selected item.

```xaml
<dxa:AccordionControl SelectedItem="{Binding CurrentSection, Mode=TwoWay}"
                      ItemsSource="{Binding Sections}"
                      DisplayMemberPath="Name"/>
```

When binding to data, the `SelectedItem` is the underlying data object (e.g., `Section`), not the `AccordionItem` wrapper.

For NavigationPane view mode, use `SelectedRootItem` — see [view-modes.md](view-modes.md).

Set `AccordionItem.CanSelect="False"` for an item that should only expand (or open its flyout in the NavigationRail rail) and never become the selected item.

## Item Badges (v26.2+)

An item can display a badge: a count (unread messages), a dot that marks something new, a short string, or a status icon. Badges work in all view modes — at the end of the row in the item tree, on the icon in the NavigationRail rail. Use the same `DevExpress.Xpf.Core.Badge` object as bar items and Ribbon pages, attached with the `dx:Badge.Badge` attached property (`xmlns:dx="http://schemas.devexpress.com/winfx/2008/xaml/core"`):

```xaml
<dxa:AccordionControl ViewMode="NavigationRail">
    <dxa:AccordionItem Header="Mail" Glyph="{dx:DXImage mail, Set=Fluent, Palette=Neutral, Size=Size16}">
        <dx:Badge.Badge>
            <dx:Badge Content="3"/>
        </dx:Badge.Badge>
    </dxa:AccordionItem>
    <dxa:AccordionItem Header="Tasks">
        <dx:Badge.Badge>
            <!-- An empty badge is a dot -->
            <dx:Badge/>
        </dx:Badge.Badge>
    </dxa:AccordionItem>
</dxa:AccordionControl>
```

For data-bound items, assign the badge in `ItemContainerStyle` — each item gets its own badge, and bindings use the item's data:

```xaml
<dxa:AccordionControl ItemsSource="{Binding Pages}" DisplayMemberPath="Title">
    <dxa:AccordionControl.ItemContainerStyle>
        <Style TargetType="dxa:AccordionItem">
            <Setter Property="dx:Badge.Badge">
                <Setter.Value>
                    <dx:Badge Content="{Binding UnreadCount}" BadgeKind="{Binding Severity}"/>
                </Setter.Value>
            </Setter>
        </Style>
    </dxa:AccordionControl.ItemContainerStyle>
</dxa:AccordionControl>
```

**Statuses and icons.** `Badge.BadgeKind` sets the color: `Information` (default, accent blue), `Neutral` (gray, v26.2+), `Success` (green), `Warning` (orange), `Error` (red), `None`. `Badge.Glyph` (`char?`, v26.2+) displays a round status icon from the Segoe Fluent Icons font; the `dx:BadgeGlyphs` class (v26.2+) has the WinUI status symbols `Attention`, `Informational`, `Success`, `Caution`, `Critical`. If both `Content` and `Glyph` are set, the badge shows `Content`.

```xaml
<!-- A count -->
<dx:Badge Content="5"/>
<!-- A green dot -->
<dx:Badge BadgeKind="Success"/>
<!-- A red status icon -->
<dx:Badge BadgeKind="Error" Glyph="{x:Static dx:BadgeGlyphs.Critical}"/>
<!-- A gray count -->
<dx:Badge BadgeKind="Neutral" Content="3"/>
```

**Forms.** The accordion adapts the value to the location: `0` hides the badge; a rail icon fits a count up to `99+` and strings up to three characters (longer strings become a dot); a tree row fits a count up to `999+`. The item tooltip shows the full value, and the read-only `AccordionItem.IsBadgeTrimmed` is `true` while a badge is shortened.

**Notes.** Groups do not sum child badges — assign a group badge yourself. NavigationPane does not show badges in the collapsed item list, the group buttons, or on the selected group. Screen readers read the badge as the item status (`AutomationProperties.ItemStatus`). To restyle all accordion badges, set the inherited `dx:Badge.ControlStyle` attached property on the accordion (`{x:Null}` restores default bar-item-sized badges).

## Per-Item Properties Quick Reference

| Property | Use |
|---|---|
| `Header` | Caption text or `UIElement` |
| `Glyph` | Icon (`ImageSource`) |
| `SelectedGlyph` (v26.2+) | Icon shown while the item is selected; read-only `ActualGlyph` returns the icon in use |
| `GlyphTemplate` / `GlyphTemplateSelector` | Custom glyph rendering |
| `GlyphPosition` | `Left`, `Top`, `Right`, `None` |
| `Items` | Child items (or any nested UI) |
| `ItemDisplayMode` | `Default`, `Header`, or `Separator` (v26.2+) |
| `ItemVisibilityMode` (read-only) | `Visible`, `Collapsed`, `ShowSubItems` |
| `IsExpanded` | Expand state (bindable; inherited from `TreeViewItem`) |
| `IsSelected` | Selection state (bindable; inherited from `TreeViewItem`) |
| `CanSelect` | `false` = the item expands / opens its flyout but is never selected |
| `ItemLevel` (read-only) | Zero-based depth (`0` = root) |
| `ExpandButtonPosition` | Per-item arrow placement |
| `AllowAnimation` (read-only) | Mirrors `AccordionControl.AllowAnimation` |
| `SearchTag` | Extra text included in the search index — see [search.md](search.md) |
| `ShowInCollapsedMode` | Show in the collapsed strip (see [view-modes.md](view-modes.md)) |
| `PeekFormTemplate` | Hover preview content (NavigationPane mode) |
| `Placement` (v26.2+) | `Top` (default) or `Bottom` — pins a root item to the NavigationRail footer |
| `HasSelectedSubItem` (read-only, v26.2+) | `true` when a child item is selected |
| `IsBadgeTrimmed` (read-only, v26.2+) | `true` when the item's badge is shortened (`99+`, a dot) |
| `dx:Badge.Badge` (attached, v26.2+ for accordion items) | Count / dot / status badge |
| `Command` / `CommandParameter` | Command executed when the item is clicked (there is no `Click` event) |

## Common Patterns

### Item with Editor Inside

```xaml
<dxa:AccordionItem Header="Volume" Glyph="{dx:DXImage SvgImages/Audio/Audio_16x16.svg}">
    <dxe:TrackBarEdit Minimum="0" Maximum="100"
                      EditValue="{Binding Volume, Mode=TwoWay}"/>
</dxa:AccordionItem>
```

### Item with Click Action (No Children)

```xaml
<dxa:AccordionItem Header="Refresh"
                   Glyph="{dx:DXImage SvgImages/Actions/Refresh.svg}"
                   Command="{Binding RefreshCommand}"/>
```

Leaf items (no children) can act like buttons via `Command` / `CommandParameter`. `AccordionItem` has no `Click` event — for code-behind logic, handle `AccordionControl.SelectedItemChanged`; set `CanSelect="False"` if the item should run its command without becoming selected.

### Item with Multi-Line Header

```xaml
<dxa:AccordionItem>
    <dxa:AccordionItem.Header>
        <StackPanel>
            <TextBlock Text="Notifications" FontWeight="Bold"/>
            <TextBlock Text="3 new alerts" FontSize="11" Foreground="Gray"/>
        </StackPanel>
    </dxa:AccordionItem.Header>
</dxa:AccordionItem>
```

### Glyph with Badge

On v26.2+, use the built-in badge (it adapts to the rail and tree and is read by screen readers):

```xaml
<dxa:AccordionItem Header="Inbox" Glyph="{dx:DXImage SvgImages/Mail/Inbox.svg}">
    <dx:Badge.Badge>
        <dx:Badge Content="3"/>
    </dx:Badge.Badge>
</dxa:AccordionItem>
```

On earlier versions, overlay the count in a `GlyphTemplate`:

```xaml
<dxa:AccordionItem Header="Inbox" Glyph="{dx:DXImage SvgImages/Mail/Inbox.svg}">
    <dxa:AccordionItem.GlyphTemplate>
        <DataTemplate>
            <Grid>
                <Image Source="{Binding}"/>
                <TextBlock Text="3" Background="Red" Foreground="White"
                           HorizontalAlignment="Right" VerticalAlignment="Top"
                           Padding="3,0" FontSize="10"/>
            </Grid>
        </DataTemplate>
    </dxa:AccordionItem.GlyphTemplate>
</dxa:AccordionItem>
```

## Common Issues

- **Custom header is rendered as text, not UI** — `Header` was set to a string; use `<dxa:AccordionItem.Header>` element syntax for a UI element.
- **Glyph doesn't show** — wrong source. Use `{dx:DXImage Image=...png}`, `{dx:DXImage SvgImages/...svg}`, or a packed `Uri`. Verify the image exists.
- **`ItemDisplayMode="Header"` loses the icon** — by design. `Header` mode replaces the whole item; the glyph won't render. Put it inside the header content if you want it back.
- **`GlyphPosition` ignored** — the control might have an explicit `ItemGlyphPosition` overriding it. Per-item beats per-control, but verify nothing else is interfering.
- **Item doesn't expand on header click** — `AccordionControl.ExpandItemOnHeaderClick="False"`. Set to `True` (default), or click the arrow.
- **Embedded editor doesn't bind** — `DataContext` of the item is its underlying data object (when bound), not the window's DataContext. For ViewModel commands, bind through `RelativeSource` or use the `dx:` MVVM helpers.
- **`AllowAnimation` / `ItemVisibilityMode` on an item fails to compile** — both are read-only on `AccordionItem`. Set `AccordionControl.AllowAnimation`; hide items via `Visibility`.
- **Badge doesn't appear** — `Content` is `0` (hidden by design), or the item is a NavigationPane group button / the selected group. `dx:Badge.Badge` on accordion items requires v26.2+.
- **`SelectedGlyph` / neutral icons are not recolored** — only SVG shapes with `currentColor` follow item state colors, and only when `ActualColorGlyphsByItemState` is `true` (default only in NavigationRail; set `ColorGlyphsByItemState="True"` for other view modes).

## Source Material

- accordion-items: https://docs.devexpress.com/content/WPF/118548?md=true
- adding-accordion-items: https://docs.devexpress.com/content/WPF/119831?md=true
- item-header-customization: https://docs.devexpress.com/content/WPF/119847?md=true
- item-glyph-customization: https://docs.devexpress.com/content/WPF/119848?md=true
- item-content-customization: https://docs.devexpress.com/content/WPF/119849?md=true
- expanding-and-collapsing: https://docs.devexpress.com/content/WPF/119808?md=true
- selection: https://docs.devexpress.com/content/WPF/118345?md=true
- Badge class (bar items, Ribbon, accordion items): https://docs.devexpress.com/WPF/DevExpress.Xpf.Core.Badge
- AccordionItem.SelectedGlyph (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Accordion.AccordionItem.SelectedGlyph
- ItemDisplayMode.Separator (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Accordion.ItemDisplayMode.Separator
