# View-Specific Options — DevExpress ExpressNavBar (VCL)

When you need to: collapse a Navigation Pane view or close its popup in code, set Explorer Bar view options
(including `Embedded` for a nav bar hosted in another nav bar's group), or pick an Office12 view color scheme.
View names and IDs: [groups-items-and-views.md](groups-items-and-views.md#views).

## Collapse the Navigation Pane (Navigation Pane views)

Set `OptionsBehavior.NavigationPane.Collapsible := True` to show the collapse arrow in the header;
`OptionsBehavior.NavigationPane.Collapsed` sets the state in code. `OptionsView.NavigationPane.ShowOverflowPanel`
toggles the overflow panel. React with `OnCollapsed` / `OnExpanded` (`TNotifyEvent`; the older
`OnNavigationPaneCollapsed`/`OnNavigationPaneExpanded` are compatibility aliases):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.nbMainCollapsed(Sender: TObject);
begin
  nbMain.OptionsView.NavigationPane.ShowOverflowPanel := False;
  nbMain.ActiveGroup := bgContacts;
end;
// OnExpanded: ShowOverflowPanel := True; ActiveGroup := bgMail;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::nbMainCollapsed(TObject *Sender)
{
  nbMain->OptionsView->NavigationPane->ShowOverflowPanel = false;
  nbMain->ActiveGroup = bgContacts;
}
// OnExpanded: ShowOverflowPanel = true; ActiveGroup = bgMail;
```

***

Collapsed-pane extras: `OptionsView.NavigationPane.ShowActiveGroupCaptionWhenCollapsed`,
`OptionsBehavior.NavigationPane.AdjustWidthByPopup` (the popup of a collapsed pane takes the expanded width).

| Other Navigation Pane options | Effect |
|---|---|
| `OptionsView.NavigationPane.MaxVisibleGroups` | Number of large group buttons above the overflow panel (`-1` = all that fit, `0` = none — all groups go to the overflow panel) |
| `OptionsView.NavigationPane.ShowHeader` / `OverflowPanelUseSmallImages` | Header visibility / overflow panel icon size |
| `OptionsBehavior.NavigationPane.AllowCustomizing` | Overflow panel menu that lets end users show/hide/reorder group buttons (default `True`) |
| `OptionsBehavior.NavigationPane.ShowOverflowPanelHints` | Hints over overflow panel icons |

When the pane is collapsed, the active group opens in a popup. Close it in code after a link or an embedded
control performs its action (painter class: `TdxNavBarNavigationPanePainter`, unit `dxNavBarOffice11Views`;
every Navigation Pane view, including `SkinNavigationPaneView`, descends from it):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNavBarOffice11Views;

if nbMain.Painter is TdxNavBarNavigationPanePainter then
  TdxNavBarNavigationPanePainter(nbMain.Painter).Controller.ClosePopupControl;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxNavBarOffice11Views.hpp"

TdxNavBarNavigationPanePainter *APainter = dynamic_cast<TdxNavBarNavigationPanePainter*>(nbMain->Painter);
if (APainter != nullptr)
  APainter->Controller->ClosePopupControl();
```

***

## Explorer Bar options

| Property | Effect |
|---|---|
| `OptionsView.ExplorerBar.SpaceBetweenGroups` | Gap between groups (px, default 0) |
| `OptionsView.ExplorerBar.ShowSpecialGroup` | Draw the active group (`ActiveGroup`/`ActiveGroupIndex`) as the highlighted "special" group (XP-style Explorer Bar views) |
| `OptionsView.Common.ShowGroupCaptions` | Hide all group headers (all views) |

A nav bar hosted inside another nav bar's group control (an Explorer Bar inside a Navigation Pane group,
see [design-time-dfm.md](design-time-dfm.md) rule 11) looks seamless with a skin painter flag:
`if nbInner.Painter is TdxNavBarSkinExplorerBarPainter then TdxNavBarSkinExplorerBarPainter(nbInner.Painter).Embedded := True;`
(unit `dxSkinsdxNavBarPainter`; C++: `dynamic_cast<TdxNavBarSkinExplorerBarPainter*>(nbInner->Painter)`, then
`->Embedded = true`).

## Color schemes (Office12 views)

`Office12NavigationPaneView` and `Office12ExplorerBarView` have built-in color schemes `Blue` (default),
`Black`, `Silver` (verified). Use `GetNavBarColorSchemes` (unit `dxNavBarSkinBasedViews`) after `View` is set;
it returns `nil` for classic views and may return an empty name list for others (e.g. `VistaExplorerBarView`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNavBarSkinBasedViews;

var
  ASchemes: IdxNavBarColorSchemes;
begin
  ASchemes := GetNavBarColorSchemes(nbMain.Painter);
  if ASchemes <> nil then
  begin
    ASchemes.PopulateNames(cbScheme.Items);  // fill a combo box
    ASchemes.SetName('Black');               // GetName returns the current scheme
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxNavBarSkinBasedViews.hpp"

_di_IdxNavBarColorSchemes ASchemes = GetNavBarColorSchemes(nbMain->Painter);
if (ASchemes)
{
  ASchemes->PopulateNames(cbScheme->Items);
  ASchemes->SetName("Black");
}
```

***

View ID constants for code comparisons (`if nbMain.View = dxNavBarHamburgerMenu …`) are in unit
`dxNavBarConsts`: `dxNavBarBaseView` … `dxNavBarSkinExplorerBarView` (14), `dxNavBarSkinNavigatorPaneView` (15),
`dxNavBarAccordionView` (20), `dxNavBarHamburgerMenu` (21); `dxNavBarViewsFactory.IndexOfID(nbMain.View)` maps
an ID back to the factory index (e.g. to preselect a view combo).
