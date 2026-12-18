# Ribbon Layout, Minimize-Button Menu & QAT Options — DevExpress ExpressBars (VCL)

Classic vs. Simplified (single-row) Ribbon, reacting to a layout change, the `rsOffice365` minimize-button
drop-down and its customization, Quick Access Toolbar visibility/position, form icon. Ribbon basics:
[ribbon.md](ribbon.md).

## When You Need This

- Classic/Simplified layout
- Minimize-button menu
- QAT `Visible`/`Position`
- `ShowFormIcon`

## Classic and Simplified layout (verified)

| Member | Notes |
|---|---|
| `TdxRibbon.Layout: TdxRibbonLayout` (unit `dxRibbon`) | **Public, not published — code only, never in the `.dfm`** (form-load error). Default `TdxRibbonLayout.Default` (= Classic) |
| `TdxRibbonLayout` values | **Scoped** enum: write `TdxRibbonLayout.Default`, `TdxRibbonLayout.Classic`, `TdxRibbonLayout.Simplified` (C++: `TdxRibbonLayout::Simplified`). `rlSimplified` or a bare `Simplified` does not compile |
| Styles | Only `Style = rsOffice365` switches layouts. Other styles ignore `Layout` (the value is kept and applies again when the style returns to `rsOffice365`); `rs2016Tablet` is always single-row |
| Simplified content | One row of small buttons (Ribbon height 165 → 101 px at 96 DPI). A link is shown only if its `ViewLevels` includes `ivlSmallIconWithText` or `ivlSmallIcon` (an empty `ViewLevels` = all levels). Give every item a small image (`ImageIndex` or `Glyph`). Submenus open inside the same drop-down |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRibbon, dxRibbonSkins;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  DisableAero := True;
  dxRibbon1.Style := rsOffice365;                    // Layout has an effect only in this style
  dxRibbon1.Layout := TdxRibbonLayout.Simplified;    // public: code only
  FLastLayout := dxRibbon1.Layout;                   // FLastLayout: TdxRibbonLayout field
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbon.hpp"
#include "dxRibbonSkins.hpp"

void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  DisableAero = true;
  dxRibbon1->Style = rsOffice365;
  dxRibbon1->Layout = TdxRibbonLayout::Simplified;
  FLastLayout = dxRibbon1->Layout;                   // TdxRibbonLayout FLastLayout;
}
```

***

### React to a layout change

A layout switch (from code or from the minimize-button menu below) changes the Ribbon's height: handle the
Ribbon's `OnResize` (`TNotifyEvent`, published: `OnResize = dxRibbon1Resize` in the Ribbon block) and compare
with the saved value (verified):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMainForm.dxRibbon1Resize(Sender: TObject);
begin
  if dxRibbon1.Layout <> FLastLayout then
  begin
    FLastLayout := dxRibbon1.Layout;
    UpdateCommandViewLevels;            // your code: e.g. adapt modules to the new layout
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::dxRibbon1Resize(TObject *Sender)
{
  if (dxRibbon1->Layout != FLastLayout) {
    FLastLayout = dxRibbon1->Layout;
    UpdateCommandViewLevels();
  }
}
```

***

`OnResize` may fire while the form loads (before `FormCreate`) — do not touch objects created in `FormCreate`
without a `nil` check there.

## Minimize-button drop-down (`rsOffice365`)

With `Style = rsOffice365` the button at the right end of the group area (`ShowMinimizeButton`, default `True`)
opens a menu instead of minimizing: **Ribbon layout** — Classic / Simplified (sets `Layout`); **Show Ribbon** —
Auto-hide (needs a `TdxRibbonForm`) / Show tabs only (`ShowTabGroups := False`) / Always show; **Show Quick
Access Toolbar** (`QuickAccessToolbar.Visible`). Other styles show a plain minimize button.

To choose the menu's items, handle `OnMinimizeButtonPopulatePopupMenu`. It is **protected** in `TdxCustomRibbon`
and marked "for internal use" (may change between versions): assign it in code through a descendant
("access") class; it cannot be set in the `.dfm`. Compile-verified (Delphi):

| Parameter | Use |
|---|---|
| `APopupMenuController: TdxRibbonMinimizeButtonPopupMenuController` | `AddItem(TItemKind.X)` adds a built-in entry; `TItemKind` (nested scoped enum) = `RibbonClassic`, `RibbonSimplified`, `AutoHideRibbon`, `ShowTabs`, `ShowTabsAndCommands`, `QuickAccessToolbarVisibility`. The section headers ("Ribbon layout", "Show Ribbon") are added automatically before `RibbonClassic` and `AutoHideRibbon` |
| `APopupMenu: TdxRibbonPopupMenu` | The temporary menu (freed after it closes): `APopupMenu.ItemLinks.Add(ExistingItem)` appends your own command |
| `var AHandled: Boolean` | `True` = only your items; `False` (default) = the built-in items are added after yours |

# [Delphi](#tab/tabid-delphi)
```delphi
type
  TdxCustomRibbonAccess = class(TdxCustomRibbon);   // implementation section: exposes the protected event

procedure TMainForm.FormCreate(Sender: TObject);
begin
  TdxCustomRibbonAccess(dxRibbon1).OnMinimizeButtonPopulatePopupMenu := RibbonMinimizeButtonPopulatePopupMenu;
end;

procedure TMainForm.RibbonMinimizeButtonPopulatePopupMenu(Sender: TdxCustomRibbon;
  APopupMenuController: TdxRibbonMinimizeButtonPopupMenuController;
  APopupMenu: TdxRibbonPopupMenu; var AHandled: Boolean);
type
  TItemKind = TdxRibbonMinimizeButtonPopupMenuController.TItemKind;
begin
  APopupMenuController.AddItem(TItemKind.RibbonClassic);
  APopupMenuController.AddItem(TItemKind.RibbonSimplified);
  APopupMenuController.AddItem(TItemKind.QuickAccessToolbarVisibility);
  AHandled := True;                                    // no "Show Ribbon" section
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here (C++Builder toolchain unavailable) — written by analogy with the Delphi sample.
class TdxCustomRibbonAccess : public TdxCustomRibbon
{
public:
  __property OnMinimizeButtonPopulatePopupMenu;       // re-declared public
};

void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  static_cast<TdxCustomRibbonAccess*>(static_cast<TdxCustomRibbon*>(dxRibbon1))->OnMinimizeButtonPopulatePopupMenu =
    RibbonMinimizeButtonPopulatePopupMenu;
}

void __fastcall TMainForm::RibbonMinimizeButtonPopulatePopupMenu(TdxCustomRibbon *Sender,
  TdxRibbonMinimizeButtonPopupMenuController *APopupMenuController, TdxRibbonPopupMenu *APopupMenu, bool &AHandled)
{
  typedef TdxRibbonMinimizeButtonPopupMenuController::TItemKind TItemKind;
  APopupMenuController->AddItem(TItemKind::RibbonClassic);
  APopupMenuController->AddItem(TItemKind::RibbonSimplified);
  APopupMenuController->AddItem(TItemKind::QuickAccessToolbarVisibility);
  AHandled = true;
}
```

***

The Ribbon context menu (`PopupMenuItems`: `rpmiMinimizeRibbon`, `rpmiQATPosition`, …) is a separate menu —
[ribbon-tabs-and-groups.md](ribbon-tabs-and-groups.md#tabs-groups-and-toolbar-containers).

## Quick Access Toolbar options

| Member | Notes |
|---|---|
| `QuickAccessToolbar.Visible` | Published, default `True`; `False` hides the QAT but keeps its toolbar assigned |
| `QuickAccessToolbar.Position` | `qtpAboveRibbon` (default, in the title bar of a `TdxRibbonForm`) / `qtpBelowRibbon` (type `TdxQuickAccessToolbarPosition`, unit `dxRibbon`) |
| End-user switches | Ribbon context menu (`rpmiQATPosition`, `rpmiQATAddRemoveItem`), the minimize-button menu item `QuickAccessToolbarVisibility` |

`.dfm` lines in the Ribbon block (verified on a loaded form):

```dfm
    QuickAccessToolbar.Position = qtpBelowRibbon
    QuickAccessToolbar.Toolbar = barQAT
    QuickAccessToolbar.Visible = False
    ShowFormIcon = bFalse
```

An options group with "Show QAT" plus "Above"/"Below" commands: one `bsChecked` button for visibility and two
`bsChecked` buttons with a shared `GroupIndex` for the position; in their `OnClick` set
`QuickAccessToolbar.Visible := btnQATVisible.Down` and `QuickAccessToolbar.Position := qtpAboveRibbon/qtpBelowRibbon`;
enable the position buttons only while the QAT is visible. The end user can also change both from the menus
above, so sync `Down`/`Enabled` from `Visible`/`Position` in the actions' `OnUpdate` (when the buttons are bound
to `TAction`s) rather than only in your own `OnClick`.

## Other caption/button options

| Member | Notes |
|---|---|
| `ShowFormIcon` (`TdxDefaultBoolean`, published) | `bFalse` hides the form icon in a Ribbon form caption |
| `ApplicationButton.Visible` (published) | Hides the Application Button / "File" tab; `ApplicationMenuPopup` still opens its menu ([ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md#open-the-menu-from-code-a-separate-file-tab-verified)) |
| `ShowMinimizeButton`, `MinimizeOnTabDblClick`, `ShowTabGroups`, `OnMinimizedChanged` | Minimize behavior and notification |
