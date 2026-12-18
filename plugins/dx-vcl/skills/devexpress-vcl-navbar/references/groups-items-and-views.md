# Groups, Items & Views — DevExpress ExpressNavBar (VCL)

Creating items/groups/links in code: [SKILL.md Quick Start](../SKILL.md#quick-start--groups-items-links-images-view).
In the `.dfm`: [design-time-dfm.md](design-time-dfm.md) (a group links items through its `Links` entries).

## When You Need This

- View names and switching
- Hamburger Menu/Accordion
- Child groups, separators
- Activate/expand groups
- Icon View, images
- `OnLinkClick`, `Item.Action`
- Hints
- Customization Form
- Scrolling
- Skins

## Structure

| Task | API |
|---|---|
| Link an item into a group | `Group.CreateLink(Item)` → `TdxNavBarItemLink`; one item can be linked into many groups |
| Enumerate links | `Group.LinkCount`, `Group.Links[I]`; `Link.Item` is the referenced item (links take caption/images from it) |
| Show/hide a group or item | `Visible` (`TdxNavBarCustomItem`) |
| Disable an item (grayed, not clickable) | `Item.Enabled := False` |
| Remove a link / a group | `Group.RemoveLink(ALink.Index)` (or `RemoveLink(ALink)`); `NavBar.Groups.Delete(AGroup.Index)` (also destroys its group control). Items stay in `NavBar.Items` |
| Reorder groups | `Group.Index := N` |
| Scroll a group / link into view | `NavBar.MakeGroupVisible(AGroup)` (also expands the group; call in `FormShow` or later), `NavBar.MakeLinkVisible(ALink)` |
| Batch changes | `NavBar.BeginUpdate; try … finally NavBar.EndUpdate; end;` |
| Separator line between links | Item of class `TdxNavBarSeparator` (unit `dxNavBarGroupItems`): `NavBar.Items.Add(TdxNavBarSeparator)`, then `Group.CreateLink(…)`; not selectable |
| Nest groups (Accordion/Hamburger hierarchies) | `OptionsBehavior.Common.AllowChildGroups := True`, then `ChildGroup.MoveTo(ParentGroup, APosition)` (`nil` = root); read `Group.Parent`, `Group.Level`, `Group.ChildCount`. `.dfm`: `ParentGroupIndex`/`Position` ([design-time-dfm.md](design-time-dfm.md), rule 9) |
| Only one expanded group at a time | `OptionsBehavior.Common.AllowMultipleGroupExpansion := False` (root groups); per parent group: `Group.OptionsExpansion.AllowMultipleGroupExpansion := False` (its child groups) |
| Group that cannot collapse / has no expand button | `Group.OptionsExpansion.Expandable := False` / `ShowExpandButton := False` |
| Group without a header (links only) | `Group.ShowCaption := False`; all headers: `OptionsView.Common.ShowGroupCaptions := False` |
| Group fills the remaining height (Explorer Bar) | `Group.UseRestSpace := True` (typically with an embedded control) |
| Mouse cursors | `NavBar.Cursors.HotTrackedLinkCursor` / `HotTrackedGroupCursor` / `DragCursor` / `DragCopyCursor` |

## Views

`View` is an integer ID: `dxNavBar1.View := dxNavBarViewsFactory.GetIDFromName('<Name>');`
(`GetIDFromName` returns **-1**, no exception, if the name is not registered — check before assigning).

| Category | View names |
|---|---|
| Side Bar (one active group; group buttons top/bottom) | `BaseView`, `FlatView`, `Office1View`, `Office2View`, `Office3View`, `VSToolBoxView`, `XP1View`, `XP2View` |
| Navigation Pane (Side Bar + overflow panel, splitter, collapse arrow) | `Office11NavigationPaneView`, `Office12NavigationPaneView`, `SkinNavigationPaneView`¹ |
| Explorer Bar (all groups, each expands independently) | `ExplorerBarView`, `UltraFlatExplorerBarView`, `AdvExplorerBarView`, `XPExplorerBarView`, `Office11ExplorerBarView`, `Office11TaskPaneView`, `Office12ExplorerBarView`, `VistaExplorerBarView`, `SkinExplorerBarView`¹ |
| Modern | `AccordionView`¹, `HamburgerMenu`¹ |

¹ Skin-based view (ExpressSkins Library). `dxNavBar` itself registers all 22 views, skin ones included
(verified: `AccordionView` = 20, `HamburgerMenu` = 21 with only `dxNavBar` in `uses`). Add a painter unit —
`dxSkinsdxNavBarPainter` (Skin*), `dxSkinsdxNavBarAccordionViewPainter`, `dxSkinsdxNavBarHamburgerMenuPainter`
— only to use its painter class (the `ViewStyle` casts below). The hamburger view name is `HamburgerMenu`
(`HamburgerMenuView` returns -1). Group header images
and header signs appear only in Explorer Bar views. Assigning `View` resets default styles
([classic-styles.md](classic-styles.md)).

### Skins (skin-based views)

Only the four ¹ views are skinned; all others use their own draw routines plus classic styles. By default
they follow the application skin/palette (Project Settings files, or a `TdxSkinController` for run-time
switching — `devexpress-vcl-appearance` skill). For an individual skin, set
`TdxCustomNavBar.DefaultUseGlobalSkin := bFalse` (class property, `TdxDefaultBoolean`, unit `dxCore`;
before forms are created) and cast `ViewStyle` to the view's painter (`TdxNavBarSkinNavPanePainter` /
`TdxNavBarSkinExplorerBarPainter` in `dxSkinsdxNavBarPainter`, `TdxNavBarAccordionViewPainter` — ancestor of
`TdxNavBarHamburgerMenuPainter`). Vector skins always use the global palette.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSkinsdxNavBarPainter;

TdxNavBarSkinNavPanePainter(dxNavBar1.ViewStyle).SkinName := 'Caramel';
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSkinsdxNavBarPainter.hpp"

static_cast<TdxNavBarSkinNavPanePainter*>(dxNavBar1->ViewStyle)->SkinName = "Caramel";
```

***

### Let users switch views at runtime

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMainForm.FormCreate(Sender: TObject);
var
  I: Integer;
begin
  for I := 0 to dxNavBarViewsFactory.Count - 1 do
    ViewsCombo.Items.Add(dxNavBarViewsFactory.Names[I]);
  ViewsCombo.ItemIndex := ViewsCombo.Items.IndexOf('AdvExplorerBarView');
end;

procedure TMainForm.ViewsComboChange(Sender: TObject);
begin
  NavBar.View := dxNavBarViewsFactory.IDs[TComboBox(Sender).ItemIndex];
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::FormCreate(TObject *Sender)
{
  for (int I = 0; I < dxNavBarViewsFactory()->Count; I++)
    ViewsCombo->Items->Add(dxNavBarViewsFactory()->Names[I]);
  ViewsCombo->ItemIndex = ViewsCombo->Items->IndexOf("AdvExplorerBarView");
}

void __fastcall TMainForm::ViewsComboChange(TObject *Sender)
{
  NavBar->View = dxNavBarViewsFactory()->IDs[static_cast<TComboBox*>(Sender)->ItemIndex];
}
```

***

## Hamburger Menu & Accordion

| Property | Values / default |
|---|---|
| `OptionsView.HamburgerMenu.NavigationPaneMode` | `npmCompact` (default; icon bar at bottom), `npmFull` (full-size root-group buttons at bottom), `npmNone` (root groups and content share the menu) |
| `OptionsView.HamburgerMenu.ShowHeader` / `ShowOverflowPanel` | Header / overflow panel visibility |
| `OptionsBehavior.HamburgerMenu.DisplayMode` | `dmInline` (default; part of parent layout), `dmOverlay`, `dmOverlayMinimal` (single hamburger button when collapsed) |
| `OptionsBehavior.HamburgerMenu.Collapsed` | Collapse/expand the menu in code (animated if `OptionsBehavior.Common.AllowExpandAnimation`) |
| `OptionsBehavior.HamburgerMenu.SelectedGroupPopupMode` | `pmDocked` (default) / `pmUnDocked` |
| `OptionsView.HamburgerMenu.ChildLevelIndent` / `SpaceBetweenGroups` | Child-group indent / gap between groups in px (`-1` = skin default) |
| `TdxNavBar.OnGetOverlaySize` | `procedure(Sender: TObject; var AWidth, AHeight: Integer)` — size of the expanded menu in `dmOverlay`/`dmOverlayMinimal` |
| `Group.Align := vaBottom` (+ `ShowCaption := False`) | Dock a root group (e.g. "Settings") to the bottom of the menu |

Both views support child groups (see Structure) and [skins](#skins-skin-based-views). A typical Hamburger
layout: root groups = sections (Mail, Calendar …) whose `OnClick` switches the main content; child groups =
sub-menus (filters, accounts); a group control can host check boxes or a layout control.

**Responsive display mode** — switch `DisplayMode` by form width (in `OnResize`) and re-expand when going
back to inline:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNavBar;

procedure TForm1.FormResize(Sender: TObject);
var
  AMode: TdxNavBarHamburgerMenuDisplayMode;
begin
  if nbMain = nil then Exit; // OnResize also fires while the form is still loading
  if Width < MulDiv(800, CurrentPPI, 96) then
    AMode := dmOverlayMinimal          // only the hamburger button when collapsed
  else if Width < MulDiv(950, CurrentPPI, 96) then
    AMode := dmOverlay                 // icon strip; expands over the content
  else
    AMode := dmInline;
  if AMode <> nbMain.OptionsBehavior.HamburgerMenu.DisplayMode then
  begin
    nbMain.OptionsBehavior.HamburgerMenu.DisplayMode := AMode;
    if AMode = dmInline then
      nbMain.OptionsBehavior.HamburgerMenu.Collapsed := False;
  end;
end;

procedure TForm1.nbMainGetOverlaySize(Sender: TObject; var AWidth, AHeight: Integer);
begin
  AHeight := ClientHeight - nbMain.Top; // overlay covers the form height below the menu's top
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxNavBar.hpp"

void __fastcall TForm1::FormResize(TObject *Sender)
{
  if (nbMain == nullptr) return; // OnResize also fires while the form is still loading
  TdxNavBarHamburgerMenuDisplayMode AMode;
  if (Width < MulDiv(800, CurrentPPI, 96))
    AMode = dmOverlayMinimal;
  else if (Width < MulDiv(950, CurrentPPI, 96))
    AMode = dmOverlay;
  else
    AMode = dmInline;
  if (AMode != nbMain->OptionsBehavior->HamburgerMenu->DisplayMode)
  {
    nbMain->OptionsBehavior->HamburgerMenu->DisplayMode = AMode;
    if (AMode == dmInline)
      nbMain->OptionsBehavior->HamburgerMenu->Collapsed = false;
  }
}

void __fastcall TForm1::nbMainGetOverlaySize(TObject *Sender, int &AWidth, int &AHeight)
{
  AHeight = ClientHeight - nbMain->Top;
}
```

***

**Command links without a persistent selection** (with `AllowSelectLinks = True` elsewhere): handle the
group's `OnSelectedLinkChanged` and reset `Group.SelectedLinkIndex := -1` so a clicked command link does not
stay highlighted.

## Active vs expanded groups

- **Side Bar / Navigation Pane / Hamburger**: one active group shows its links — `ActiveGroup` /
  `ActiveGroupIndex`; handle `OnActiveGroupChanged` (`TNotifyEvent`).
- **Explorer Bar**: `Group.OptionsExpansion.Expanded`; react with `Group.OnExpanded` / `Group.OnCollapsed`.
  Example — keep all groups in sync with `bgLocal`:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.bgLocalExpanded(Sender: TObject); // bgLocalCollapsed: mirror with False
var
  I: Integer;
begin
  for I := 0 to nbMain.Groups.Count - 1 do
    if not nbMain.Groups[I].OptionsExpansion.Expanded then // touch only groups not yet expanded
      nbMain.Groups[I].OptionsExpansion.Expanded := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::bgLocalExpanded(TObject *Sender) // bgLocalCollapsed: mirror with false
{
  for (int I = 0; I < nbMain->Groups->Count; I++)
    if (!nbMain->Groups->Items[I]->OptionsExpansion->Expanded) // touch only groups not yet expanded
      nbMain->Groups->Items[I]->OptionsExpansion->Expanded = true;
}
```

***

Keyboard: `&` in a group caption gives Alt+letter expand/collapse; with `TabStop := True`, Tab moves through
groups/links/overflow panel and Enter/Space expands a focused header or clicks a focused link.

## Navigation Pane, Explorer Bar and Office12 Options

Collapsing the Navigation Pane and closing its popup, Explorer Bar options (`Embedded`, …), and Office12 color
schemes: [view-specific-options.md](view-specific-options.md).

## Office Navigation Bar

The Outlook-style `TdxNavBarOfficeNavigationBar` (own items or mirroring this nav bar's root groups through
`ItemProvider`, vertical/horizontal, selection events, peek form): [office-navigation-bar.md](office-navigation-bar.md).

## Images & Icon View

| Setting | Effect |
|---|---|
| `Group.LinksUseSmallImages` | `True` → links use `OptionsImage.SmallImages[Item.SmallImageIndex]`; `False` → `LargeImages[Item.LargeImageIndex]` |
| `Group.UseSmallImages` | Same choice for the group header image (Explorer Bar views only) |
| `Group.ShowAsIconView := True` | Links as images only, arranged across then down — **Side Bar views only** (ignored by Explorer Bar views) |

## Clicking and selecting links

| Need | API |
|---|---|
| Per-item handler | `Item.OnClick` (`TNotifyEvent`; `Sender` is the `TdxNavBarItem`, so one handler can serve several items) |
| One handler for every link | `TdxNavBar.OnLinkClick` / `OnLinkPress` — `procedure(Sender: TObject; ALink: TdxNavBarItemLink)`; use `ALink.Item` |
| Actions framework | `Item.Action` (`TBasicAction`); ignored if `OnClick` is assigned |
| Precedence (only one runs per click) | `Item.OnClick` → else `Item.Action` → else `TdxNavBar.OnLinkClick`. Mixing per-item `OnClick` with `OnLinkClick` means `OnLinkClick` is **not** raised for those items. Group headers likewise: `Group.OnClick` → else `TdxNavBar.OnGroupClick` |
| Highlight selection | `OptionsBehavior.Common.AllowSelectLinks := True` (the clicked link becomes selected before the handler runs); `EachGroupHasSelectedLink` = one selection per group (`True`) or per control |
| Read/react to selection | `Group.SelectedLinkIndex` (-1 = none; published, also settable), `Link.IsSelected`, `Group.OnSelectedLinkChanged` |
| Clear every selection | `nbMain.DeSelectLinks` — sets `SelectedLinkIndex := -1` in all groups (verified) |
| Scroll a group's links | `Group.TopVisibleLinkIndex` (published `Integer`; the link shown at the top — Side Bar views only, where links that do not fit get scroll buttons; out-of-range values are clamped), `Group.OnTopVisibleLinkChanged` |
| Accelerator | `&` before a caption character (Alt+letter clicks the link) |

## Hints

Static text: `Group.Hint` / `Item.Hint`; enable with `OptionsBehavior.Common.ShowGroupsHint` / `ShowLinksHint`.
Dynamic text:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.dxNavBar1GetGroupHint(Sender: TObject; AGroup: TdxNavBarGroup; var AHint: string);
begin
  AHint := AGroup.Caption;
end;

procedure TForm1.dxNavBar1GetLinkHint(Sender: TObject; ALink: TdxNavBarItemLink; var AHint: string);
begin
  AHint := ALink.Item.Caption;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::dxNavBar1GetGroupHint(TObject *Sender, TdxNavBarGroup *AGroup, UnicodeString &AHint)
{
  AHint = AGroup->Caption;
}

void __fastcall TForm1::dxNavBar1GetLinkHint(TObject *Sender, TdxNavBarItemLink *ALink, UnicodeString &AHint)
{
  AHint = ALink->Item->Caption;
}
```

***

Hint box style: assign a custom style to `OptionsStyle.CustomStyles.Hint` ([classic-styles.md](classic-styles.md)).
App-wide hint look: `TcxHintStyleController` (ExpressEditors).

## Runtime Customization Form

`NavBar.Customization.Visible := True` shows a form where end users add/delete groups, move items between
groups, and hide items (drag between *Groups and links* and *Items* panes). Bounds: `Customization.FormBounds`.
