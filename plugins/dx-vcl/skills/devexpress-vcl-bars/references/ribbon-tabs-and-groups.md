# Ribbon Tabs, Groups & Other Elements — DevExpress ExpressBars (VCL)

Members of Ribbon tabs, groups, and toolbar containers, and the other Ribbon elements. Ribbon setup and the required Ribbon Form are in [ribbon.md](ribbon.md).

## When You Need This

- Add, activate, or hide Ribbon tabs and add groups; react to tab changes
- Put toolbars into Ribbon groups (toolbar containers)
- Configure the Quick Access Toolbar, tab-area toolbars, the Application Button, Help button, or key tips

## Tabs, Groups, and Toolbar Containers

| Member | Description |
|---|---|
| `Ribbon.Tabs.Add` / `Tabs[i]` | Create / access a `TdxRibbonTab` |
| `Ribbon.ActiveTab` / `Tab.Active` | Select a tab |
| `Ribbon.OnTabChanging` / `OnTabChanged` | React to tab switching (`OnTabChanged: procedure(Sender: TdxCustomRibbon)`) |
| `Tab.Visible`, `Ribbon.ShowTabHeaders`, `Ribbon.ShowTabGroups` | Hide a tab / all tab headers / minimize the Ribbon (`ShowTabGroups := False`) |
| `Tab.Groups.Add.ToolBar` | Group hosting a toolbar; one toolbar may appear only once per tab |
| `Group.Caption` | Group title other than the toolbar caption |
| `QuickAccessToolbar.Toolbar` / `.Position` (`qtpAboveRibbon`/`qtpBelowRibbon`) / `.Visible` | QAT content, position, visibility (all published); end-users can add commands via the Ribbon context menu ([QAT options](ribbon-layout-and-qat.md#quick-access-toolbar-options)) |
| `Layout` (`TdxRibbonLayout.Classic`/`.Simplified`, code only) | Single-row Simplified Ribbon, `rsOffice365` only — [ribbon-layout-and-qat.md](ribbon-layout-and-qat.md) |
| `Ribbon.PopupMenuItems` | Set of commands in the Ribbon context menu: `rpmiItems`, `rpmiMoreCommands`, `rpmiQATPosition`, `rpmiQATAddRemoveItem`, `rpmiMinimizeRibbon`, `rpmiCustomizeRibbon`, `rpmiCustomizeQAT` (default: all). **The Customize Ribbon and Customize QAT commands appear only when the unit `dxRibbonCustomizationForm` is linked** (add it to `uses`; it registers the end-user Ribbon customization dialog, also opened by `Ribbon.ShowCustomizationForm(rcfmCustomizeRibbon)` / `rcfmCustomizeQuickAccessToolbar`); without it the menu offers `rpmiMoreCommands` instead |
| `TabAreaToolbar.Toolbar`, `TabAreaSearchToolbar.Toolbar` | Toolbars in the tab-header row; not end-user customizable. The search toolbar works with every `Style`, including the default `rs2007` ([office-search-box.md](office-search-box.md#host-it-in-the-ribbon-add-a-search-bar-to-the-ribbon)). The search toolbar typically hosts the [Office Search Box](office-search-box.md) |
| `CaptionAreaSearchToolbar.Toolbar` (+ `.Alignment`) | Search toolbar in the form caption — `rsOffice365` only, with `SupportNonClientDrawing` and the form's `DisableAero := True` (code). The Ribbon moves a search toolbar between the caption and tab-area containers when `Style` changes. **Adding a search bar**: [office-search-box.md](office-search-box.md#host-it-in-the-ribbon-add-a-search-bar-to-the-ribbon) |
| `ApplicationButton.Glyph` / `.StretchGlyph` / `.Text` / `.Visible` / `.Menu` / `.ScreenTip` / `.KeyTip` | Application Button (needs `ShowTabHeaders`; on a plain `TForm`, also QAT above the Ribbon). `Text` is the caption in `rs2010`+ styles (`'File'`); `Glyph` is drawn in `rs2007`. Menu choice per style, `ApplicationMenuPopup`, `OnApplicationMenuClick`: [ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md) |
| `HelpButton` + `OnHelpButtonClick` | Assigning `OnHelpButtonClick` (`procedure(Sender: TdxCustomRibbon)`) shows the Help button at the right of the tab row; `HelpButton.Glyph`, `HelpButton.ScreenTip` |
| `TabAreaToolbar.Visible`, `TabAreaSearchToolbar.Visible`, `QuickAccessToolbar.Visible` | Show/hide a container without unassigning its toolbar |
| `BackgroundImage` (`TdxSmartGlyph`) | Decorative image in the Ribbon's top-right corner: `BackgroundImage.LoadFromFile(...)`, `.Clear`, `.Empty` |
| `ShowFormIcon` (`TdxDefaultBoolean`) | Form icon in a Ribbon form caption: `bDefault`/`bTrue`/`bFalse` |
| `EnableTabAero` (default `True`) | Lets Aero glass extend over the tab row where the color scheme supports it. DevExpress demos emulate the Windows "Scenic" Ribbon with `rs2010` + `EnableTabAero := False` + a `TdxBarApplicationMenu` |
| `Tab.KeyTip`, `TdxBar.KeyTip` (group) | KeyTips; in the `.dfm`: `KeyTip = 'H'` in the tab block |
| `Style` | `TdxRibbonStyle` (unit `dxRibbonSkins`). The IDE writes `rsOffice365` on drop; `TdxRibbon.Create` keeps declared default `rs2007` — set it explicitly in code; a hand-written `.dfm` without a `Style = ...` line also loads as `rs2007` |
| `UseGlobalSkin` | Leave at `bDefault`: the Ribbon then follows the project-wide setting (DevExpress Project Settings, `<Project>.dxSettings`). Set `bFalse` only for an individual `ColorSchemeName`. **Public, not published — code only, never in `.dfm`** ([skins.md](skins.md)) |
| `ColorSchemeName` / `ColorSchemeAccent` | Built-in Ribbon skin per style or any skin name / Office accent — values in [skins.md](skins.md) |

Large and small images: provide both (`ImageOptions.Images`/`LargeImages`); QAT and Tab Area Toolbar show
small icons only. `TdxBarItemLink.ButtonGroup` (`bgpStart` on the first link, `bgpMember` on the following ones) groups adjacent links; `TdxBarItemLink.ViewLevels` restricts
how a link renders as the Ribbon narrows (`ivlLargeIconWithText`, `ivlLargeControlOnly`, `ivlSmallIconWithText`,
`ivlSmallIcon`, `ivlControlOnly`). Both are link properties, written in the `ItemLinks` entry (verified):

```dfm
      ItemLinks = <
        item
          ButtonGroup = bgpStart
          Visible = True
          ItemName = 'btnBold'
        end
        item
          ButtonGroup = bgpMember
          Visible = True
          ItemName = 'btnItalic'
        end
        item
          ViewLevels = [ivlLargeControlOnly, ivlSmallIconWithText, ivlSmallIcon, ivlControlOnly]
          Visible = True
          ItemName = 'btnCut'
        end>
```

The `ViewLevels` set above (no `ivlLargeIconWithText`) makes a large button render small (icon + text, then
icon only) — the usual way to stack three small commands next to one large one in a group.

## Other Ribbon Elements

| Element | Class (unit) | Notes |
|---|---|---|
| Ribbon Status Bar | `TdxRibbonStatusBar` (`dxRibbonStatusBar`) | See [status-bar.md](status-bar.md) |
| Custom Ribbon context menu | `TdxRibbonPopupMenu` (`dxRibbon`) | Set its `Ribbon` property; attach to controls via `PopupMenuLinks` like a `TdxBarPopupMenu` ([popup-menus-and-persistence.md](popup-menus-and-persistence.md)) |
| Mini Toolbar | `TdxRibbonMiniToolbar` (`dxRibbonMiniToolbar`) | Floating formatting toolbar over a selection; `.dfm` and `Popup` calls: [mini-toolbar-and-radial-menu.md](mini-toolbar-and-radial-menu.md#mini-toolbar) |
| Radial Menu | `TdxRibbonRadialMenu` (`dxRibbonRadialMenu`) | See [mini-toolbar-and-radial-menu.md](mini-toolbar-and-radial-menu.md#radial-menu) |

Converting a toolbar UI: map existing toolbars to tab groups (`Group.ToolBar`), frequent commands to the QAT,
application-level commands to the Application Menu. Guidelines: ≤ 9 tabs, ≤ 7 groups per tab, ≤ 10 items per group, short captions.
