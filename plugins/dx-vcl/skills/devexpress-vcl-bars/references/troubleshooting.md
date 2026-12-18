# Troubleshooting — DevExpress ExpressBars (VCL)

Symptoms, causes, and fixes for toolbar, Ribbon, and status bar problems.

## When You Need This

- Fix a missing toolbar, Ribbon command, contextual tab, QAT, or Application Button, or a Windows title bar on a Ribbon form
- Fix duplicate buttons, undeclared Ribbon styles, C++ linker errors, a toolbar in the status bar, or a wrongly restored layout

| Symptom | Cause | Solution |
|---|---|---|
| C++ linker error / runtime-created control missing | Unit not linked | `#pragma link "<unit>"` (e.g. `dxBar`, `dxRibbon`, `dxStatusBar`, `cxBarEditItem`) |
| Toolbar not visible | `Visible` is `False`, or (Ribbon) not docked to a group | Set `Visible := True` after docking |
| Ribbon shows no commands | `BarManager` unassigned or group without `ToolBar` | Assign both |
| Duplicate/disconnected buttons for one command | `AddButton` called twice | Create once, then `ItemLinks.Add(ExistingItem)` |
| `rsOffice365` etc. undeclared | Missing `dxRibbonSkins` | Add it to `uses`/`#include` |
| Contextual tabs / title-bar QAT / Application Button missing, Backstage View misbehaves | Ribbon placed on a plain `TForm` | Derive the form from `TdxRibbonForm`, `SupportNonClientDrawing := True` (SKILL.md rule 5) |
| The default Windows title bar is still shown although the form is a `TdxRibbonForm` with `SupportNonClientDrawing = True` | `DisableAero` not set (default `False`) | `DisableAero := True` in the form's `FormCreate` (SKILL.md rule 5) |
| Toolbar needed inside the status bar | `TdxStatusBar` has no toolbar panel | Use `TdxRibbonStatusBar` + `TdxStatusBarToolbarPanelStyle` |
| Saved layout restores wrongly | Code-created items have no `Name` | Set `Name` (`GetUniqueItemName`) before saving |
