# Troubleshooting — ExpressDockingLibrary (VCL)

Symptoms, causes, and fixes for docking, layout, appearance, and auto hide problems.

## When You Need This

- Fix a panel that floats, disappears, ignores `DockTo`, or docks in the wrong place
- Fix startup errors, access violations, layouts restored wrongly, colors ignored, or auto hide problems

| Symptom | Cause / Solution |
|---|---|
| Panel floats instead of docking | No `TdxDockSite` on that form, or the site is on another form (`ParentForm` differs) |
| `DockTo` does nothing | `AllowDock`/`AllowDockClients` forbid that dock type, the target is on another form (`ParentForm` differs), the target is auto hidden, or `dtClient` into a site that already has content |
| Center/client panel at an edge, overlapping a side panel | Its `DockTo(…, dtClient, …)` ran after the edge panels and was ignored — dock it first (Quick Start "Left, center, right") |
| `EdxException: The Parent of the TdxDockPanel must be TdxCustomDockControl` at startup | A `TdxDockPanel` block directly under the form in the `.dfm` — write the full tree or create panels in code (Core Rules) |
| Same code gives different layouts | Call `UnDock` before re-docking; wrap batches in `BeginUpdate`/`EndUpdate` |
| Panel disappears after a button moves it | `UnDock` + a rejected `DockTo` (for example, an edge `DockTo` to a panel that is now a tab) — a tabbed panel accepts only `dtClient`; dock to its `TabContainer` or the site instead (runtime-docking.md) |
| `Access violation … Read of address 00000000` at startup or in a docking handler | A panel field is `nil` (its `object` block is missing from the `.dfm` while code uses it), or a stale `TabContainer`/`SideContainer` reference to a container destroyed when it was left with one child |
| `Visible := False` ignored | Panel is auto hidden and off-screen — see runtime-docking.md "Show, Hide, Close" |
| Panel `Color` set (for example, `clYellow`) but the panel is not drawn in it | Default `LookAndFeel.NativeStyle = True` paints the theme — set the manager's `LookAndFeel.NativeStyle := False`; in a `.dfm` also write `ManagerColor = False` (appearance-and-behavior.md) |
| After `LoadLayoutFrom*`: panels in wrong places/sizes, access violation | Dock site/panels created in code have no `Name` — layouts match by `Name` (layout-persistence.md) |
| Tab position, caption buttons, `Dockable`, `ShowCaption`… revert after `LoadLayoutFrom*` | The layout file stores these settings and overwrites them on load — re-save the layout or reapply after loading (layout-persistence.md) |
| Auto hidden panel never slides out, or `ShowingControl := Panel` slides back at once | It contains the form's focused control (active panels never hide) / use `Panel.Activate` to show — appearance-and-behavior.md "Auto Hide" |
| Dynamically created panels leak | Enable `doFreeOnClose` in `TdxDockingManager.Options` |
| MDI children hidden | A client-aligned dock site covers them — use an `AutoSize` edge site (getting-started.md) |
