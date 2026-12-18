# Per-Control Appearance Reference

Most controls follow the global skin/palette and can override it through `TcxControl.LookAndFeel`
(`SkinName`, `NativeStyle`, `RenderMode`; `LookAndFeel.Reset` restores global settings). Some controls
have **their own** mechanism ([table below](#each-controls-own-overrides)). Every per-control
`SkinName` needs the skin's `dxSkin<Name>` unit, exactly like the global skin
([rule](../SKILL.md#every-skin-needs-its-registration-unit-easy-to-miss)). For a vector skin set on one
control, the palette always comes from the global `SkinPaletteName`.

> **Following the global skin is a project setting — leave `UseGlobalSkin`/`DefaultUseGlobalSkin` at
> `bDefault`.** Whether the Ribbon, Bar Manager, Status Bar, Layout Control, and NavBar use the global skin
> is decided by DevExpress **Project Settings** (the generated `<Project>.dxSettings` unit). At startup that
> setting is written into the `cxDefaultUseGlobalSkin` variable (unit `cxLookAndFeels`), which every flag
> left at `bDefault` resolves to; without project settings the library's compile-time default applies
> (`USEGLOBALSKINASDEFAULT` in `cxVer.inc`, defined in a standard installation). The flags
> (`TdxDefaultBoolean`, unit `dxCore`) are only for **exceptions**:
>
> | Class | Instance flag | Class flag |
> |-------|---------------|------------|
> | `TdxBarManager` | — (uses `Style`) | `TdxBarManager.DefaultUseGlobalSkin` |
> | `TdxCustomRibbon` | `UseGlobalSkin` | `TdxCustomRibbon.DefaultUseGlobalSkin` |
> | `TdxCustomStatusBar` | — | `TdxCustomStatusBar.DefaultUseGlobalSkin` |
> | `TdxCustomLayoutControl` | `UseGlobalSkin` | `TdxCustomLayoutControl.DefaultUseGlobalSkin` |
> | `TdxCustomNavBar` | — | `TdxCustomNavBar.DefaultUseGlobalSkin` |
>
> `bDefault` on the instance flag defers to the class flag; `bDefault` on the class flag defers to
> `cxDefaultUseGlobalSkin`. Set a flag only when one control must differ from the project setting — most
> often `Ribbon.UseGlobalSkin := bFalse` for an individual Ribbon color scheme — or when the project has no
> DevExpress Project Settings and you must force the behavior in code.
>
> **Code only, never `.dfm`.** The instance flags `TdxCustomRibbon.UseGlobalSkin` and
> `TdxCustomLayoutControl.UseGlobalSkin` are **public, not published**: they must never be written as a
> `.dfm` property line (the form fails to load). Assign them in code
> (`FormCreate` or right after creating the control). The class flags are set in the project source before
> any form is created.

Forcing the class flags at startup — only when the project has no DevExpress Project Settings (project
source, before `Application.Initialize`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Vcl.Forms, dxCore, dxBar, dxRibbon, dxStatusBar, dxLayoutControl, dxNavBar;
// ...
begin
  TdxBarManager.DefaultUseGlobalSkin := bTrue;
  TdxCustomRibbon.DefaultUseGlobalSkin := bTrue;
  TdxCustomStatusBar.DefaultUseGlobalSkin := bTrue;
  TdxCustomLayoutControl.DefaultUseGlobalSkin := bTrue;
  TdxCustomNavBar.DefaultUseGlobalSkin := bTrue;
  Application.Initialize;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
#include "dxRibbon.hpp"
#include "dxStatusBar.hpp"
#include "dxLayoutControl.hpp"
#include "dxNavBar.hpp"
// in _tWinMain, before Application->Initialize():
TdxBarManager::DefaultUseGlobalSkin = bTrue;
TdxCustomRibbon::DefaultUseGlobalSkin = bTrue;
TdxCustomStatusBar::DefaultUseGlobalSkin = bTrue;
TdxCustomLayoutControl::DefaultUseGlobalSkin = bTrue;
TdxCustomNavBar::DefaultUseGlobalSkin = bTrue;
```

***

## When You Need This

- A control that ignores the global skin
- A plain `Style.Color` under a skin

## Each Control's Own Overrides

Summary of each control's own appearance mechanism. Before writing an override, confirm the members with
the DevExpress Documentation MCP (`technologies: ["VCL"]`):

| Control | Its own mechanism |
|---|---|
| Bar Manager / Ribbon / Status Bar | `TdxBarManager.Style = bmsUseLookAndFeel` + `LookAndFeel.SkinName`; per-toolbar `Font`/`Color`; Ribbon `UseGlobalSkin := bFalse` (code only) + `Style`/`ColorSchemeName`/`ColorSchemeAccent`; run-time skin picker (`TdxSkinChooserGalleryItem`, `TdxRibbonSkinSelector`) |
| Docking Manager / Dock Panels | `TdxDockingManager.LookAndFeel`, `DockStyle`, `Font`/`Color` with panel `ManagerFont`/`ManagerColor` |
| Editors | Per-state `Style.LookAndFeel` → `TcxEditStyleController` → `TcxDefaultEditStyleController` → global skin; `LookAndFeel.Reset` |
| Layout Control | A `TdxLayoutCxLookAndFeel`/`TdxLayoutSkinLookAndFeel` with `LookAndFeel.SkinName` in the control's, group's, or item's `LayoutLookAndFeel` (works while `UseGlobalSkin` stays `bDefault`; verified) |
| NavBar | Only Accordion, Hamburger, Skin Explorer Bar, and Skin Navigation Pane views use skins (painter `SkinName`); other views use classic `TdxNavBarStyle` styles |
| Page Control / Tab Control | `Properties.Style`; only the `Skin` painting style uses the skin engine |
| Tile Control | `LookAndFeel`; tile/frame `Style` |
| Grid, Tree List, Vertical Grid, Pivot Grid | `LookAndFeel`, plus the control's own `Styles` |

## A Plain Color on One Control Under a Skin

While a skin is active, the skin paints a control's background and borders: `Color` / `Style.Color` are
**ignored** (verified: a `TcxGroupBox` with `Style.Color = 4144959` stays light under `WXI`). To show your own
color on one control, take that control off the skin — set its own look & feel to native style, which has
priority over the inherited skin — and keep the rest of the form skinned. Verified `.dfm` (a dark 40 px strip
under `WXI`):

```dfm
  object gbStrip: TcxGroupBox
    Left = 0
    Top = 0
    Align = alTop
    PanelStyle.Active = True
    ParentBackground = False
    ParentColor = False
    Style.BorderStyle = ebsNone
    Style.Color = 4144959
    Style.LookAndFeel.NativeStyle = True
    StyleDisabled.LookAndFeel.NativeStyle = True
    TabOrder = 0
    Height = 40
    Width = 500
  end
```

Editors (`TcxGroupBox`, `TcxLabel`, `TcxTextEdit`, …) keep the override in `Style.LookAndFeel` (repeat it in
`StyleDisabled`/`StyleFocused`/`StyleHot` for the states you use); other `TcxControl`s use `LookAndFeel.NativeStyle`.
In code: `gbStrip.Style.LookAndFeel.NativeStyle := True; gbStrip.Style.Color := $3F3F3F;`. Text color is set
separately (`Style.TextColor`). For a color that must follow the skin/palette instead of a fixed one, read it from
the skin: [skin-colors-and-change-notifications.md](skin-colors-and-change-notifications.md).

## General Rule for Any Control Not Listed Here

It follows the global skin by default and can be overridden only through its own `TcxControl.LookAndFeel`
(`SkinName`, `NativeStyle`, `RenderMode`; `Reset` restores the global settings) — confirm with the
DevExpress Docs MCP before assuming any other mechanism.
