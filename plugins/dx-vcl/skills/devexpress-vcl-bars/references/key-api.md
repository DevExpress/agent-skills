# Key API — DevExpress ExpressBars (VCL)

Units for Backstage View, galleries, menus, and other specialized elements, and the main members of the manager, bars, Ribbon, status bar, and bar items.

## When You Need This

- Find the unit of a Backstage View, gallery, Mini Toolbar, radial menu, Application Menu pane, skin chooser, or search box
- Look up how to add bars, items, and links, dock a bar, build a Ribbon or status bar, or persist the layout

| Member | Notes |
|---|---|
| `TdxBarManager.Bars.Add` / `AddToolBar(AIsMainMenu, ANeedEditCaption)` | New `TdxBar`; `AddToolBar(True)` = main menu (one per manager, `MainMenuBar`) |
| `TdxBar.ItemLinks.AddButton` / `AddSubItem` / `AddItem(AClass)` | New item **and** link |
| `ItemLinks.Add(AItem)` | New link to an **existing** item; `TdxBarItem.Links`/`LinkCount` list its links |
| `TdxBarManager.AddItem(AClass)` / `AddButton` | Item only (no link yet) |
| `TdxBar.DockingStyle` (`dsTop`/`dsLeft`/`dsRight`/`dsBottom`/`dsNone`), `Visible` | Dock edge; a code-created bar stays hidden until `Visible := True`. In a `.dfm` write `Visible = True` for every shown bar (incl. Ribbon toolbars) |
| `BeginUpdate` / `EndUpdate` | Batch changes (manager and Ribbon) |
| `TdxRibbon.BarManager`, `Tabs.Add`, `Tab.Groups.Add.ToolBar`, `QuickAccessToolbar.Toolbar` | Ribbon structure; search bar: `CaptionAreaSearchToolbar`/`TabAreaSearchToolbar` ([office-search-box.md](office-search-box.md#host-it-in-the-ribbon-add-a-search-bar-to-the-ribbon)). `Style` defaults to `rs2007` in code and in a `.dfm` without a `Style` line (the IDE writes `rsOffice365` on drop) |
| `TdxStatusBar.Panels.Add`, `Panel.PanelStyleClass` | Status bar panel + its type. Container panel: parent the hosted control to `TdxStatusBarContainerPanelStyle(Panel.PanelStyle).Container` (auto-created in code; must be written explicitly in a `.dfm`) |
| `TcxBarEditItem.PropertiesClass` / `RepositoryItem`, `EditValue` / `CurEditValue` | Embedded editor. In `Properties.OnChange` read **`CurEditValue`** — `EditValue` is still the previous value there. `EditValue :=` in code fires only the item's `OnChange`, not `Properties.OnChange` ([details](bar-in-place-editors.md#reading-and-reacting-to-the-value)) |
| `TdxBarManager.PopupMenuLinks` | Bind a `TdxBarPopupMenu` to a standard VCL control (DevExpress controls: assign it to their own `PopupMenu`) |
| `TdxBarItem.Action` | Drive an item from a `TAction` (caption, image, shortcut, enabled, checked) |
| `StoreInRegistry`/`RegistryPath`, `SaveToIniFile`/`LoadFromIniFile`, `SaveToStream` | Layout persistence (items matched by `Name`) |

## Other Units

| Unit | Declares |
|---|---|
| `dxRibbonBackstageView`, `dxRibbonBackstageViewGalleryControl`, `dxRibbonGallery`, `dxRibbonColorGallery`, `dxRibbonMiniToolbar`, `dxRibbonRadialMenu`, `dxTabbedMDI` | Backstage View (+ its recent-files gallery control), galleries (+ drop-down gallery), color gallery, Mini Toolbar, radial menu, tabbed MDI |
| `dxBarApplicationMenu` | `TdxBarExtraPaneItem` (Application Menu recent-documents pane; the menu itself is in `dxRibbon`) |
| `dxRibbonCustomizationForm` | Link it to enable the end-user "Customize the Ribbon" dialog |
| `dxSkinChooserGallery` | `TdxSkinChooserGalleryItem`, `TdxRibbonSkinSelector` (runtime skin pickers) |
| `dxOfficeSearchBox` | `TdxOfficeSearchBoxProperties` |
