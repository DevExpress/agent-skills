# End-User Customization, Categories & Manager Options — DevExpress ExpressBars (VCL)

What end users can change at run time (Customization Form, drag and drop), item categories and groups, and keyboard/hint options of `TdxBarManager`. Item types and common item properties are in [bar-item-types-and-customization.md](bar-item-types-and-customization.md).

## When You Need This

- Allow or forbid run-time toolbar customization
- Organize items into categories or item groups
- Set accelerators, shortcuts, hints, and other `TdxBarManager` options

## End-User Customization

End-users can rearrange/add/remove items and create toolbars through the **Customization Form** (and drag and drop) by default. Control it with:

| Property/Method | Level | Description |
|---|---|---|
| `TdxBarManager.CanCustomize` | Manager | Set `False` to prevent *any* end-user customization of *any* toolbar this manager maintains |
| `TdxBar.AllowCustomizing` | Toolbar | Set `False` to exclude one specific toolbar from customization |
| `TdxBar.AllowQuickCustomizing` | Toolbar | Controls the toolbar's own dropdown "Quick Customization" button (only shown when `TdxBarManager.Style` isn't `bmsStandard`) |
| `TdxBarSubItem.AllowCustomizing` | Submenu | Same idea, scoped to one submenu's own contents |
| `TdxBar.NotDocking` | Toolbar | Set of docking styles the toolbar may **not** dock to; include `dsNone` to also prevent moving a floating toolbar |
| `TdxBarManager.Customizing(Show: Boolean)` | Manager | Opens (`True`) or closes (`False`) the Customization Form in code |
| `TdxBarItem.Description` | Item | Text shown for the item on the Customization Form's Commands page |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxBar;
// Lock one toolbar so end-users can't move, dock, or customize it
with dxBarManager1.Bars[0] do
begin
  AllowCustomizing := False;
  AllowQuickCustomizing := False;
  NotDocking := [dsNone, dsLeft, dsTop, dsRight, dsBottom];
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxBar.hpp"
// Lock one toolbar so end-users can't move, dock, or customize it
TdxBar *ABar = dxBarManager1->Bars->Items[0];
ABar->AllowCustomizing = false;
ABar->AllowQuickCustomizing = false;
ABar->NotDocking = ABar->NotDocking << dsNone << dsLeft << dsTop << dsRight << dsBottom;
```

***

End-users open the Customization Form via the toolbar context menu (**Customize...**), the Quick
Customization button, or by double-clicking free dock-row space (bar `WholeRow = False`) — none work if `CanCustomize` is `False`.

## Categories & Item Groups

**Categories** organize items on the Customization Form's Commands page: `TdxBarManager.Categories`
(a `TStrings`; a default category always exists), `TdxBarItem.Category` (index), `CategoryVisible[i]`
(category shown on the Commands page), `CategoryItemsVisible[i]` (`ivAlways`/`ivNever`/`ivInCustomizing`/
`ivNotInCustomizing` for all items of a category), `GetItemsByCategory`/`GetAllItemsByCategory`.
**Item groups** (`TdxBarManager.CreateGroup` → `TdxBarGroup`: `Add(AItem)`, `Visible`, `Enabled`; list in
`Groups`) switch visibility/availability of a set of items at once; not shown to end-users.

In the `.dfm`, categories are three parallel lists on the manager (one entry per category; `ItemsVisibles`:
`0` = `ivNever`, `1` = `ivInCustomizing`, `2` = `ivAlways`, `3` = `ivNotInCustomizing`), and each item names its
category by index (verified):

```dfm
  object dxBarManager1: TdxBarManager
    Categories.Strings = (
      'Default'
      'File')
    Categories.ItemsVisibles = (
      2
      2)
    Categories.Visibles = (
      True
      True)
    ...
    object btnSave: TdxBarLargeButton
      Action = acSave
      Category = 1
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
with dxBarManager1 do
begin
  AutoHideEmptyBars := True;   // hide toolbars that become empty
  if CategoryItemsVisible[0] = ivAlways then
    CategoryItemsVisible[0] := ivNever
  else
    CategoryItemsVisible[0] := ivAlways;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
dxBarManager1->AutoHideEmptyBars = true;
if (dxBarManager1->CategoryItemsVisible[0] == ivAlways)
  dxBarManager1->CategoryItemsVisible[0] = ivNever;
else
  dxBarManager1->CategoryItemsVisible[0] = ivAlways;
```

***

To make items undeletable/unmodifiable by end-users: put them in their own category, set
`CategoryVisible[ThatIndex] := False`, and set `AllowCustomizing := False` on every toolbar that shows them.

## Keyboard, Hints & Other Manager Options

- **Accelerators**: `&` in `Caption` (Alt+letter on the active toolbar/main menu). **Shortcuts**:
  `TdxBarItem.ShortCut` (e.g., `ShortCut(Ord('S'), [ssCtrl])`, unit `Vcl.Menus`).
- `TdxBarManager.UseF10ForMenu` — F10/Alt focuses the main menu.
- Hints: `ShowHint`, `ShowHintForDisabledItems`, `ShowShortCutInHint`; Ribbon-style rich tips: `TdxBarItem.ScreenTip` (see [ribbon-advanced-ui.md](ribbon-advanced-ui.md#screentips)).
- `ImageOptions.Images` / `LargeImages` — shared image lists for `ImageIndex` / `LargeImageIndex`.
- `Style` (keep `bmsUseLookAndFeel`; others deprecated) / `LookAndFeel` — see [skins.md](skins.md).
- Customization Form Help button: `ShowHelpButton := True`, `HelpButtonGlyph`, handle `OnHelpButtonClick`.
- `AllowReset` / `TdxBar.AllowReset` — let users restore defaults.
- Menus: `MenuAnimations` (`maNone`, `maRandom`, `maUnfold`, `maSlide`, `maFade`); `UseSystemFont` (menu/bar font
  = Windows menu font); `ImageOptions.StretchGlyphs` (default `True`; `False` keeps glyphs at their own size).
  All published — `.dfm` lines on the manager block.
