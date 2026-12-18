# Key API — ExpressDockingLibrary (VCL)

Members of `TdxCustomDockControl` (inherited by panels, sites, and containers; unit `dxDockControl`) and of the global docking controller.

## When You Need This

- Look up a dock control member (`DockTo`, `MakeFloating`, `UnDock`, `Close`, `CaptionButtons`, `AllowDock`, `DockState`, ...)
- Use the global `dxDockingController` (enumerate dock controls, batch changes, save/load layouts)

## `TdxCustomDockControl` (unit `dxDockControl`)

| Member | Description |
|---|---|
| `DockTo(AControl, AType, AIndex)` | Dock to a site/panel/container; `AType`: `dtClient`/`dtLeft`/`dtTop`/`dtRight`/`dtBottom`; `AIndex` = position in a container (negative → last) |
| `MakeFloating` / `MakeFloating(X, Y)` | Float (optionally at screen coordinates) |
| `UnDock` | Remove from its parent (not displayed); `Visible := False` instead keeps it docked |
| `Close` | Hide, undock, or free, per manager options `doUndockOnClose`/`doFreeOnClose` |
| `Visible`, `AutoHide`, `ShowCaption` (default `True`), `ImageIndex`; panel `Caption` | State and caption |
| `CaptionButtons` | `TdxCaptionButtons` **set**; default `[cbMaximize, cbHide, cbClose]`; none: `[]` (in a `.dfm` too — never `<>`) |
| `AllowDock` / `AllowDockClients` | `TdxDockingTypes`; how this control docks / what may dock into it (default: all five) |
| `AllowFloating` / `Dockable` | `False` = cannot float / end-users cannot drag-dock it (code `DockTo` still works); float-only = `AllowDock := []` |
| `LayoutDockSite`, `ParentDockControl`, `TabContainer`, `SideContainer`, `DockIndex` | Layout navigation |
| `DockType` (read-only), `FloatDockSite` | Current `dt*` dock type; float site or `nil` (= not floating) |
| `DockState` (read-only) | `dsDocked`, `dsFloating`, `dsHidden`, `dsUndocked`, `dsDestroyed` |
| `CanAutoHide` | `True` when the Auto Hide command applies (docked on a site, not inside an auto hidden container) |
| `Activate` | Make it the active dock control |

## Docking Controller

`dxDockingController`: `DockControlCount`/`DockControls[I]`, `BeginUpdate`/`EndUpdate`, `ActiveDockControl`,
`GetDockControlAtPos(ScreenPoint)`, `SaveLayoutTo*`/`LoadLayoutFrom*` (IniFile/Registry/Stream).
