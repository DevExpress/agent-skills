# View Modes

`AccordionControl` has three rendering modes — **Accordion** (the default classic accordion: root items stack vertically, expanding to show children inline), **NavigationPane** (Outlook-style: root items appear as a tab strip, the selected root's children fill the rest of the pane), and **NavigationRail** (v26.2+, WinUI `NavigationView`-style adaptive side navigation). On top of the first two, the **Collapse Mode** orthogonally compacts the whole control into a strip with glyph-only items. This page covers these concepts plus the `OfficeNavigationBar` integration.

## When to Use This Reference

Use this when you need to:

- Switch between Accordion, NavigationPane, and NavigationRail modes (`ViewMode`)
- Build Windows Settings / Microsoft Teams-style navigation: an adaptive pane, a rail of icons, footer items, the pane (☰) and Back buttons in the `ThemedWindow` header (`NavigationRail`, v26.2+)
- Integrate with `OfficeNavigationBar` (Outlook-2013-style)
- Configure Compact Navigation (`CompactNavigation`)
- Use the Peek Form (hover preview in NavigationPane)
- Collapse the whole panel into a glyph-only strip (`IsCollapseButtonVisible`)
- Show items in collapsed mode (`ShowInCollapsedMode`)
- Display a popup on hover when collapsed

## ViewMode — Accordion vs NavigationPane vs NavigationRail

```xaml
<dxa:AccordionControl ViewMode="NavigationPane">
    ...
</dxa:AccordionControl>
```

| `AccordionViewMode` | Behavior |
|---|---|
| `Accordion` (default) | Classic accordion. All root items stack vertically. Expanding one shows its children inline. |
| `NavigationPane` | Outlook-style. Root items appear as a horizontal tab strip at the bottom; the selected root's children fill the rest of the panel. |
| `NavigationRail` (v26.2+) | WinUI-style side navigation: an item tree or a narrow rail of root-item icons, toggled by a pane button (☰). See [NavigationRail Mode](#navigationrail-mode-v262). |

> The enum value for the classic layout is `Accordion` — there is no `Default` value, so `ViewMode="Default"` does not compile.

### NavigationPane Mode

- **Only one root item's children are shown at a time** — selected via the strip at the bottom, or programmatically via `SelectedRootItem`.
- Root items the strip can't fit collapse into an **overflow panel** (the `...` menu).
- When the user clicks the accordion's collapse button (or `IsExpanded="False"`), the overflow panel switches to vertical orientation along the side.

```xaml
<dxa:AccordionControl ViewMode="NavigationPane"
                      SelectedRootItem="{Binding CurrentSection, Mode=TwoWay}">
    <dxa:AccordionItem Header="Mail" Glyph="..."/>
    <dxa:AccordionItem Header="Calendar" Glyph="..."/>
    <dxa:AccordionItem Header="People" Glyph="..."/>
</dxa:AccordionControl>
```

Set `SelectedRootItem` (not `SelectedItem`) to drive the active section from the ViewModel.

### When to Pick Each

| Use Accordion when | Use NavigationPane when |
|---|---|
| Multiple categories should be visible/expandable at once | Switching between top-level sections (Mail / Calendar / People) is the primary navigation |
| Settings tree, properties panel | Outlook-like app, line-of-business app sections |
| Hierarchy is more than 2 levels deep | Hierarchy is shallow (root + children) |

Use `NavigationRail` (v26.2+) for page-based apps with a modern Windows look (Windows Settings, Microsoft Store, Microsoft Teams): the pane adapts to the window width, root items become a rail of icons, and the pane / Back buttons go to the `ThemedWindow` header.

## NavigationRail Mode (v26.2+)

`ViewMode="NavigationRail"` makes the accordion work like the WinUI `NavigationView`: the pane displays the item tree with icons and captions, or a narrow rail of root-item icons, and users open / close it with the pane button (☰). Items, data binding, selection, and templates do not change — an existing accordion switches with the `ViewMode` property alone.

> `AccordionViewMode.NavigationRail` and every API in this section require DevExpress **v26.2+**. On earlier versions, use [Collapse Mode](#collapse-mode-orthogonal-to-viewmode) for a compact sidebar.

```xaml
<dx:ThemedWindow x:Class="MyApp.MainWindow"
                 xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                 xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                 xmlns:dx="http://schemas.devexpress.com/winfx/2008/xaml/core"
                 xmlns:dxa="http://schemas.devexpress.com/winfx/2008/xaml/accordion"
                 Title="MyApp" Width="1100" Height="700">
    <Grid>
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="Auto"/>
            <ColumnDefinition/>
        </Grid.ColumnDefinitions>
        <dxa:AccordionControl ViewMode="NavigationRail"
                              PaneDisplayMode="Auto"
                              ShowSearchControl="True"
                              RootItemDisplayMode="Item">
            <dxa:AccordionItem Header="Home" Glyph="{dx:DXImage home, Set=Fluent, Palette=Neutral, Size=Size16}"/>
            <dxa:AccordionItem Header="Mail" Glyph="{dx:DXImage mail, Set=Fluent, Palette=Neutral, Size=Size16}">
                <dx:Badge.Badge>
                    <dx:Badge Content="3"/>
                </dx:Badge.Badge>
            </dxa:AccordionItem>
            <dxa:AccordionItem Header="Settings" Placement="Bottom"
                               Glyph="{dx:DXImage settings_gear, Set=Fluent, Palette=Neutral, Size=Size16}"/>
        </dxa:AccordionControl>
        <!-- Page content (for example, a NavigationFrame) in Grid.Column="1" -->
    </Grid>
</dx:ThemedWindow>
```

- **Host in `dx:ThemedWindow`.** The pane button (and a `NavigationFrame` Back button) appear in the window header. In a plain `Window`, the pane button stays in the top row of the pane.
- **Size to content.** Place the accordion in a `Width="Auto"` column — the rail, the hidden pane, and the open pane have their own widths.
- **`RootItemDisplayMode="Item"`** makes tree root items look like regular rows (WinUI look) instead of group headers (`Group`, the default).
- **Icons.** `{dx:DXImage <icon>, Set=Fluent, Palette=Neutral, Size=Size16}` takes an icon from the DevExpress icon library (add the `DevExpress.Images` NuGet package). The tree displays glyphs at image size (hence `Size16`); the rail uses the theme's glyph size. Neutral icons follow item state colors — see [items.md](items.md#selected-glyph-and-glyph-colors-v262).
- **Badges** (`dx:Badge.Badge`) and **footer items** (`Placement="Bottom"`) are described below and in [items.md](items.md#item-badges-v262).

### Pane Display Modes

| `PaneDisplayMode` (`AccordionPaneDisplayMode`) | Pane |
|---|---|
| `Auto` (default) | Chooses `Expanded`, `Compact`, or `Minimal` from the window width (see below). |
| `Expanded` | Item tree next to the content. Closing the pane leaves the rail. |
| `Compact` | Rail of root-item icons. Opening the pane shows the tree over the content. |
| `Minimal` | Pane hidden. The pane button in the window header or Ribbon (or your own button) opens the tree over the content. |

`Auto` compares the **window** width with two thresholds:

| Window width | Mode |
|---|---|
| Less than `CompactModeThresholdWidth` (default `641`) | `Minimal` — only if the hidden pane can be reopened (pane button in the window header / Ribbon, or `PaneButtonsLocation="External"`); otherwise `Compact` |
| `CompactModeThresholdWidth` to `ExpandedModeThresholdWidth` (default `1008`) | `Compact` |
| `ExpandedModeThresholdWidth` or more | `Expanded` |

- The read-only `ActualPaneDisplayMode` returns the mode in effect.
- Set `CompactModeThresholdWidth="0"` to never hide the pane; set `PaneDisplayMode` to `Expanded`, `Compact`, or `Minimal` to fix one mode.

### Open and Close the Pane

- In NavigationRail mode, `AccordionControl.IsExpanded` means "the pane is open"; the pane button toggles it. The theme sets `IsCollapseButtonVisible="True"` in this mode — set it to `False` to hide the pane button.
- The read-only `PaneState` (`AccordionPaneState`) combines the mode and `IsExpanded`: `Inline` (tree next to content), `Compact` (rail), `Overlay` (tree over content), `Hidden` (`Minimal`, closed). It is `None` in other view modes. Use it in triggers instead of combining several properties.
- `PaneOpening` / `PaneClosing` (`AccordionPaneChangingEventArgs`) fire when users open or close the pane and when code sets `IsExpanded`. Set `e.Cancel = true` to keep the current state. They do **not** fire when the display mode changes (window resize in `Auto`, a new `PaneDisplayMode`, switching to NavigationRail).

```csharp
void OnPaneClosing(object sender, AccordionPaneChangingEventArgs e) {
    e.Cancel = viewModel.HasUnsavedChanges;
}
```

### Pane Width

- In NavigationRail mode, the control ignores its own `Width`, `MinWidth`, and `MaxWidth`. Size the open pane with `OpenPaneWidth` (default `320`), `OpenPaneMinWidth`, and `OpenPaneMaxWidth`; `OpenPaneWidth="NaN"` makes the pane as wide as the tree. If you set `Width` / `MinWidth` / `MaxWidth` and leave the matching `OpenPane*` property unset, the value applies to the open pane. Read-only `ActualOpenPaneWidth` returns the width within the limits.
- The rail is as wide as its widest item. `RailItemMaxContentWidth` (the theme sets 56px) trims long captions with an ellipsis; `RailItemMinContentWidth` sets the minimum. Set both to the same value to fix the rail width.

### Rail Items, Groups, Search

- `ShowRailItemCaptions` (default `true`) shows captions below rail icons (Teams style). `False` shows icons only; the header appears in a tooltip.
- A root item with child items is a **group**: in the rail, a click opens a **flyout** with its child items; in the tree, a click expands it. For a group without a page of its own, set `AccordionItem.CanSelect="False"` so it only opens / expands.
- Read-only `AccordionItem.HasSelectedSubItem` is `true` on the parent groups of a selected child item.
- Root items without a glyph display `AccordionControl.DefaultGlyph` in the rail — specify a `Glyph` for every root item.
- With `ShowSearchControl="True"`, the expanded pane shows the search box; the rail shows a search button that opens the pane and focuses the box (Ctrl+F does the same).
- One selection indicator slides to the selected item; `AllowAnimation="False"` disables the slide.
- `ItemDisplayMode="Header"` items appear as header rows in the tree and as lines in the rail; `ItemDisplayMode="Separator"` (v26.2+) draws a line — see [items.md](items.md#separators-v262).

### Footer Items

Set `AccordionItem.Placement="Bottom"` (`AccordionItemPlacement`: `Top` (default), `Bottom`) to pin a **root** item to the bottom of the pane in every pane state. Other items scroll under the footer. The footer shows up to `FooterMaxItemCount` rows (default `4`); the rest scroll inside the footer. `Placement` has an effect only in NavigationRail mode.

```xaml
<dxa:AccordionControl ViewMode="NavigationRail">
    <dxa:AccordionItem Header="Home"/>
    <dxa:AccordionItem Header="Mail"/>
    <dxa:AccordionItem Header="Account" Placement="Bottom"/>
    <dxa:AccordionItem Header="Settings" Placement="Bottom"/>
</dxa:AccordionControl>
```

For data-bound items, set `Placement` in `ItemContainerStyle` (`<Setter Property="Placement" Value="{Binding Placement}"/>`).

### Pane Button Location

| `PaneButtonsLocation` (`AccordionPaneButtonsLocation`) | Pane button (☰) |
|---|---|
| `Auto` (default) | The `ThemedWindow` header; the top row of the pane when the header is unavailable (plain `Window`, tabbed window, `ToolbarItemsSource` in use, another accordion already uses the header) or in `ThemedWindow.LeftPanelContent` without a Back button. In a Ribbon window, the Ribbon page header button. |
| `Pane` | The top row of the pane. |
| `WindowHeader` | The `ThemedWindow` header (falls back to the pane). |
| `External` | No built-in button. Your own button sets `IsExpanded`. |

The read-only `ActualPaneToggleButtonLocation` (`AccordionPaneToggleButtonLocation`: `None`, `Pane`, `WindowHeader`, `Ribbon`, `External`, `Unavailable`) returns the location in effect. `Unavailable` means `PaneDisplayMode="Minimal"` with no window header for the button (for example, in a plain `Window`) — switch to `External` and add your own button:

```xaml
<dxa:AccordionControl x:Name="accordion" ViewMode="NavigationRail" PaneButtonsLocation="External"/>
<!-- Elsewhere in the layout -->
<ToggleButton Content="&#x2630;" IsChecked="{Binding IsExpanded, ElementName=accordion}"/>
```

### Page Navigation and the Window Back Button

The accordion has no navigation API of its own. It works with the DevExpress navigation infrastructure (`DevExpress.Wpf.Controls` package):

- Set the `dxwuin:Navigation.NavigateTo` (page type, view name, or view model), `Navigation.NavigationParameter`, and `Navigation.NavigationTarget` (a `NavigationFrame` or a navigation service such as `dxwuin:FrameNavigationService`) attached properties on items. An item navigates on click, Enter, or Space; a selection from code does not navigate.
- When the frame navigates by itself (Back, a view-model `Navigate` call), the accordion selects the item with the same `NavigateTo` and `NavigationParameter` values (only items with `NavigationTarget` set).
- `NavigationFrame.SyncWithWindowBackButton="True"` (v26.2+, default `false`) shows the `ThemedWindow` header Back button while the frame can go back.

```xaml
<!-- xmlns:dxwui="http://schemas.devexpress.com/winfx/2008/xaml/windowsui"
     xmlns:dxwuin="http://schemas.devexpress.com/winfx/2008/xaml/windowsui/navigation" -->
<dxa:AccordionControl ViewMode="NavigationRail">
    <dxa:AccordionItem Header="Home"
                       dxwuin:Navigation.NavigateTo="{x:Type local:HomePage}"
                       dxwuin:Navigation.NavigationTarget="{Binding ElementName=frame}"/>
    <dxa:AccordionItem Header="Calendar" CanSelect="False">
        <dxa:AccordionItem Header="Week"
                           dxwuin:Navigation.NavigateTo="{x:Type local:CalendarPage}"
                           dxwuin:Navigation.NavigationParameter="Week"
                           dxwuin:Navigation.NavigationTarget="{Binding ElementName=frame}"/>
    </dxa:AccordionItem>
</dxa:AccordionControl>
<dxwui:NavigationFrame x:Name="frame" Grid.Column="1"
                       Source="{x:Type local:HomePage}"
                       SyncWithWindowBackButton="True"/>
```

For data-bound items, put the `dxwuin:Navigation.*` setters in `ItemContainerStyle`. With custom navigation, handle `SelectedItemChanged` (`AccordionSelectedItemChangedEventArgs.NewItem`) and set `SelectedItem` when your frame navigates.

### Mica / Acrylic Backdrop

When the `ThemedWindow` has a backdrop (`BackdropType="Mica"`, `MicaAlt`, or `Acrylic`, v26.2+), the inline pane is transparent. Group flyouts and the overlay pane use the popup backdrop: the static `ThemedWindow.DefaultPopupBackdropType` (default `Acrylic`) or the `dx:ThemedWindow.PopupBackdropType` attached property (set on the window or the accordion; `None` = solid popups). Popup backdrops require Windows 11 22H2+.

### Limitations

- The footer applies only to root items; users cannot drag items to reorder them.
- Groups do not combine child badges — assign a badge to the group yourself.
- The window Back button is unavailable in a plain `Window`, tabbed windows, and Ribbon windows with the `Office2007` Ribbon style — add your own Back button (`frame.GoBack()` when `frame.CanGoBack`).

## Integration with OfficeNavigationBar

The `OfficeNavigationBar` (the Outlook 2013+ tab strip at the bottom) pairs with `AccordionControl` in NavigationPane mode:

```xaml
<DockPanel>
    <dxn:OfficeNavigationBar DockPanel.Dock="Bottom"
                             AccordionControl="{Binding ElementName=accordion}"/>
    <dxa:AccordionControl x:Name="accordion" ViewMode="NavigationPane">
        ...
    </dxa:AccordionControl>
</DockPanel>
```

(`xmlns:dxn="http://schemas.devexpress.com/winfx/2008/xaml/navigation"`)

- The accordion **auto-switches to NavigationPane mode** when linked to an `OfficeNavigationBar`.
- The bar shows root items as tabs; the accordion shows the selected root's children.

### Compact Navigation

`AccordionControl.CompactNavigation` toggles between two NavigationPane layouts:

| `CompactNavigation` | Effect |
|---|---|
| `false` (default) | The `OfficeNavigationBar` is visible; root items appear as tabs in the bar. |
| `true` | The `OfficeNavigationBar` is **hidden**, replaced by the accordion's own **Overflow Panel** at the bottom of the panel — a more compact look. |

```xaml
<dxa:AccordionControl ViewMode="NavigationPane" CompactNavigation="True">
    ...
</dxa:AccordionControl>
```

End users can toggle this from the `OfficeNavigationBar`'s **Navigation Options** menu via the **Compact Navigation** check box (shown only when the nav bar is linked to an accordion).

### Peek Form

In NavigationPane mode, hovering over a root item's tab shows a **Peek Form** popup — useful for quick previews (recent emails, today's calendar) without switching sections.

```xaml
<dxa:AccordionItem Header="Calendar" Glyph="...">
    <dxa:AccordionItem.PeekFormTemplate>
        <DataTemplate>
            <StackPanel Width="240" Margin="8">
                <TextBlock Text="Today" FontWeight="Bold"/>
                <TextBlock Text="10:00 — Daily standup"/>
                <TextBlock Text="14:30 — Design review"/>
            </StackPanel>
        </DataTemplate>
    </dxa:AccordionItem.PeekFormTemplate>
</dxa:AccordionItem>
```

## Collapse Mode (Orthogonal to ViewMode)

Collapse mode is a **separate concept** from view mode. It turns the whole panel into a compact strip — useful for sidebars that should optionally shrink to icons only. Works in both `Accordion` and `NavigationPane` view modes.

> In `NavigationRail` view mode (v26.2+), `IsExpanded` opens and closes the navigation pane instead, and the collapse button is the pane button (☰). The summary item, `ShowInCollapsedMode`, and `CollapsedItemDisplayMode` settings below do not apply there — see [NavigationRail Mode](#navigationrail-mode-v262).

### Enable the Collapse Button

```xaml
<dxa:AccordionControl IsCollapseButtonVisible="True">
    ...
</dxa:AccordionControl>
```

Users click the button to collapse / expand the panel. Programmatic toggle:

```xaml
<dxa:AccordionControl IsExpanded="False">
    ...
</dxa:AccordionControl>
```

When collapsed, the panel shows:

1. The **summary item** (a generic "menu" entry that opens a popup with all items)
2. Optionally, individual items that opted in via `ShowInCollapsedMode="True"`

### Summary Item

```xaml
<dxa:AccordionControl IsCollapseButtonVisible="True"
                      SummaryItemHeader="Items"
                      SummaryItemGlyph="{dx:DXImage Image=Technology_16x16.png}"
                      SummaryItemPosition="Top">
    ...
</dxa:AccordionControl>
```

| Property | Use |
|---|---|
| `SummaryItemHeader` | Caption shown on the summary entry |
| `SummaryItemGlyph` | Icon shown on the summary entry |
| `SummaryItemPosition` | `Top` or `Bottom` placement |

Clicking the summary entry opens a popup with the full menu.

### Show Specific Items When Collapsed

```xaml
<dxa:AccordionControl IsCollapseButtonVisible="True">
    <dxa:AccordionItem Header="Mail" Glyph="..." ShowInCollapsedMode="True">
        <dxa:AccordionItem Header="Inbox"/>
        <dxa:AccordionItem Header="Drafts"/>
    </dxa:AccordionItem>
    <dxa:AccordionItem Header="Settings" Glyph="..."/>  <!-- not shown when collapsed -->
</dxa:AccordionControl>
```

Items with `ShowInCollapsedMode="True"` appear directly in the collapsed strip; others are reachable only via the summary popup.

### Glyph-Only Collapsed Look

```xaml
<dxa:AccordionControl IsCollapseButtonVisible="True"
                      CollapsedItemDisplayMode="Glyph">
    ...
</dxa:AccordionControl>
```

`CollapsedItemDisplayMode` controls what's shown for each collapsed-mode item:

| Value | Effect |
|---|---|
| `ContentAndGlyph` (default) | Header text + glyph |
| `Glyph` | Glyph only (hamburger-bar-style) |
| `Content` | Header only |

### Show Popup on Hover

```xaml
<dxa:AccordionControl IsCollapseButtonVisible="True"
                      ShowPopupOnHover="True"
                      PopupHideDelay="500">
    ...
</dxa:AccordionControl>
```

When `ShowPopupOnHover="True"`, hovering an item in the collapsed strip opens its child popup (no click required). `PopupHideDelay` (an `int` in milliseconds, default `400`) controls how long the popup stays after the mouse leaves; if the user starts interacting with the popup contents, it stays open.

## Common Patterns

### Hamburger-Style Collapsible Sidebar

```xaml
<dxa:AccordionControl IsCollapseButtonVisible="True"
                      IsExpanded="{Binding IsMenuExpanded, Mode=TwoWay}"
                      CollapsedItemDisplayMode="Glyph"
                      ShowPopupOnHover="True">
    <dxa:AccordionItem Header="Home"     Glyph="..." ShowInCollapsedMode="True"/>
    <dxa:AccordionItem Header="Reports"  Glyph="..." ShowInCollapsedMode="True">
        <dxa:AccordionItem Header="Sales"/>
        <dxa:AccordionItem Header="Inventory"/>
    </dxa:AccordionItem>
    <dxa:AccordionItem Header="Settings" Glyph="..." ShowInCollapsedMode="True"/>
</dxa:AccordionControl>
```

Bind `IsExpanded` to a ViewModel boolean to programmatically expand / collapse (e.g., on window resize, on hotkey).

### Outlook-Style Pane with Compact Navigation

```xaml
<DockPanel>
    <dxn:OfficeNavigationBar DockPanel.Dock="Bottom"
                             AccordionControl="{Binding ElementName=acc}"/>
    <dxa:AccordionControl x:Name="acc"
                          ViewMode="NavigationPane"
                          CompactNavigation="True"
                          SelectedRootItem="{Binding ActiveSection, Mode=TwoWay}">
        <dxa:AccordionItem Header="Mail">
            <dxa:AccordionItem Header="Inbox"/>
            <dxa:AccordionItem Header="Sent"/>
        </dxa:AccordionItem>
        <dxa:AccordionItem Header="Calendar">
            <dxa:AccordionItem Header="Today"/>
            <dxa:AccordionItem Header="This Week"/>
        </dxa:AccordionItem>
    </dxa:AccordionControl>
</DockPanel>
```

## Common Issues

- **`SelectedItem` bind doesn't change the active section in NavigationPane** — use `SelectedRootItem`, not `SelectedItem`. Root selection is a separate property in NavigationPane mode.
- **Collapse button doesn't appear** — `IsCollapseButtonVisible` defaults to `false`. Set it to `true`.
- **Items disappear when collapsed** — they need `ShowInCollapsedMode="True"` to appear in the collapsed strip. Items without it are reachable only via the summary popup.
- **Hovering items doesn't show a popup** — `ShowPopupOnHover` defaults to `false`. Set it to `true` (only meaningful when collapsed).
- **NavigationPane shows children of multiple roots** — that's `Accordion` view mode behavior. NavigationPane shows only the selected root's children. Verify `ViewMode="NavigationPane"`.
- **`OfficeNavigationBar` link doesn't switch the view mode** — the accordion auto-switches, but verify `AccordionControl` is set on the nav bar (it's the `AccordionControl` property, not the binding direction).
- **Peek Form doesn't appear** — Peek Form requires NavigationPane mode and a defined `PeekFormTemplate`. Both must be present.
- **`ViewMode="NavigationRail"` doesn't compile** — the value requires DevExpress v26.2+. On older versions, use collapse mode.
- **NavigationRail ignores `Width`** — by design (v26.2+). Use `OpenPaneWidth` / `OpenPaneMinWidth` / `OpenPaneMaxWidth` for the open pane and `RailItemMinContentWidth` / `RailItemMaxContentWidth` for the rail; put the accordion in a `Width="Auto"` column.
- **No pane button in a narrow window** — `PaneDisplayMode="Minimal"` in a plain `Window` has nowhere to show the button (`ActualPaneToggleButtonLocation` is `Unavailable`). Host the accordion in `ThemedWindow`, or set `PaneButtonsLocation="External"` and bind your own `ToggleButton` to `IsExpanded`.
- **Pane cannot be closed / opened** — a `PaneClosing` / `PaneOpening` handler sets `e.Cancel = true`, or `IsCollapseButtonVisible="False"` hides the button.
- **`Placement="Bottom"` does nothing** — the footer exists only in NavigationRail mode and only for root items.
- **Back button doesn't appear in the window header** — set `SyncWithWindowBackButton="True"` on the `NavigationFrame` (default `false`) and host it in a `ThemedWindow`; an app-defined `ThemedWindow.ShowBackButton` / `NavigateBackCommand` takes priority.

## Source Material

- view-mode: https://docs.devexpress.com/content/WPF/120285?md=true
- collapse-mode: https://docs.devexpress.com/content/WPF/119732?md=true
- expanding-and-collapsing: https://docs.devexpress.com/content/WPF/119808?md=true
- AccordionViewMode.NavigationRail (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Accordion.AccordionViewMode.NavigationRail
- AccordionControl.PaneDisplayMode (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Accordion.AccordionControl.PaneDisplayMode
- AccordionControl.PaneButtonsLocation (v26.2+): https://docs.devexpress.com/WPF/DevExpress.Xpf.Accordion.AccordionControl.PaneButtonsLocation
