# Design Time: Writing the `.dfm` — DevExpress ExpressNavBar (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressNavBar in a `.dfm`

One `TdxNavBar` block holds its groups (`TdxNavBarGroup`) and items (`TdxNavBarItem`) as `object` blocks
nested directly inside it, as siblings. A group shows an item through an entry in the group's `Links`
collection, and the entry points to the item by name. The
view is an integer `View` ID on the nav bar. Image lists are separate components directly under the form.

### Minimal Form (verified)

The Quick Start at design time: a "Local" group that links "Inbox" and "Outbox", 16x16/32x32 image lists, and
the `AdvExplorerBarView` view. It also wires an item click handler.

```dfm
object Form1: TForm1
  Caption = 'Form1'
  ClientHeight = 400
  ClientWidth = 600
  TextHeight = 15
  object dxNavBar1: TdxNavBar
    Left = 0
    Top = 0
    Width = 200
    Height = 400
    Align = alLeft
    ActiveGroupIndex = 0
    TabOrder = 0
    View = 10
    OptionsImage.LargeImages = ilLarge
    OptionsImage.SmallImages = ilSmall
    object nbgLocal: TdxNavBarGroup
      Caption = 'Local'
      LargeImageIndex = 4
      SmallImageIndex = 4
      UseSmallImages = False
      Links = <
        item
          Item = nbiInbox
        end
        item
          Item = nbiOutbox
        end>
    end
    object nbiInbox: TdxNavBarItem
      Caption = 'Inbox'
      LargeImageIndex = 3
      SmallImageIndex = 3
      OnClick = nbiInboxClick
    end
    object nbiOutbox: TdxNavBarItem
      Caption = 'Outbox'
    end
  end
  object ilSmall: TImageList
  end
  object ilLarge: TImageList
    Height = 32
    Width = 32
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  dxNavBar, dxNavBarCollns;  // the IDE also adds dxNavBarBase, cxClasses (harmless)

type
  TForm1 = class(TForm)
    dxNavBar1: TdxNavBar;
    nbgLocal: TdxNavBarGroup;
    nbiInbox: TdxNavBarItem;
    nbiOutbox: TdxNavBarItem;
    ilSmall: TImageList;
    ilLarge: TImageList;
    procedure nbiInboxClick(Sender: TObject);
  end;

procedure TForm1.nbiInboxClick(Sender: TObject);
begin
  Caption := 'Inbox clicked';
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h (after the IDE's <System.Classes.hpp>, <Vcl.Controls.hpp>, <Vcl.Forms.hpp>)
#include "dxNavBar.hpp"
#include "dxNavBarCollns.hpp"
class TForm1 : public TForm
{
__published:  // IDE-managed
  TdxNavBar *dxNavBar1;
  TdxNavBarGroup *nbgLocal;
  TdxNavBarItem *nbiInbox;
  TdxNavBarItem *nbiOutbox;
  TImageList *ilSmall;
  TImageList *ilLarge;
  void __fastcall nbiInboxClick(TObject *Sender);
public:
  __fastcall TForm1(TComponent *Owner);
};

// Unit1.cpp
#pragma link "dxNavBar"
#pragma link "dxNavBarCollns"
#pragma resource "*.dfm"
void __fastcall TForm1::nbiInboxClick(TObject *Sender)
{
  Caption = "Inbox clicked";
}
```

***

The image lists are empty: images are binary, so add them in code, never by hand in the `.dfm` (an index past
the end draws nothing, no error).

### NavBar DFM Rules

1. Write groups, items, style items (`TdxNavBarStyleItem`) and group controls as direct children of the
   `TdxNavBar` block. The IDE writes them in this order: groups, items, styles, group controls. Do not nest an
   item inside a group. The navigation hierarchy comes only from `Links`.
2. Link items through the group's `Links = < item Item = <ItemName> end … >`, with the item name bare (no
   quotes). An item can appear later in the file than the group that links it. A link entry has only `Item`
   (plus `Position` when `OptionsBehavior.Common.AllowChildGroups = True`). `Caption` and images come from
   the item. An empty group is written as `Links = <>`.
3. The nav bar has no `Groups =` / `Items =` collection properties. Each group and each item is its own named
   `object` block, and each needs a form field. IDE default names are `dxNavBar1Group1` and `dxNavBar1Item1`.
4. `View` is an integer ID, not a view name. IDs: 0 BaseView, 1 FlatView, 2 Office1View, 3 Office2View,
   4 Office3View, 5 VSToolBoxView, 6 XP1View, 7 XP2View, 8 ExplorerBarView, 9 UltraFlatExplorerBarView,
   10 AdvExplorerBarView, 11 XPExplorerBarView, 12 Office11TaskPaneView, 13 Office11NavigationPaneView,
   14 SkinExplorerBarView, 15 SkinNavigationPaneView, 16 Office11ExplorerBarView,
   17 Office12NavigationPaneView, 18 Office12ExplorerBarView, 19 VistaExplorerBarView, 20 AccordionView,
   21 HamburgerMenu. -1 means "follow LookAndFeel"; the IDE stores that as `ViewReal = <n>`.
5. Always write `View`. If you omit it, the default depends on the global-skin setting (it was
   `AccordionView` here). An ID that is not registered is replaced with the last registered view (21) without
   any error. `dxNavBar` already registers every view in the list, so no extra unit is needed.
6. Set the initially active group with `ActiveGroupIndex = <n>`. `ActiveGroup` is public only.
7. Embedded controls: set `OptionsGroupControl.UseControl = True` and `ShowControl = True` on the group, then
   add a `TdxNavBarGroupControl` block inside the nav bar block, after all groups. Set its `GroupIndex = <n>`
   to the group's 0-based index and nest the hosted controls inside it (the block below is verified).
   Size the block for what it hosts: `OriginalHeight` ≥ the bottom of the lowest control + 8 (the default
   ~41 px clips the rest), and every control's `Left + Width` ≤ the group control's client width, which is
   **narrower than the nav bar**: nav bar `Width` − 26 in Explorer Bar views (10, 14), − 22 (12), − 4 (15,
   20), − 2 (13), full width (21); verified. A 220 px Explorer Bar gives 194 px, so `Left = 8` allows
   `Width` ≤ 186. `Anchors` with `akRight` does not fix an overflow (the control keeps it).

   ```dfm
   object nbgOptionsControl: TdxNavBarGroupControl
     TabOrder = 0
     GroupIndex = 1
     OriginalHeight = 40
     object cbShowHints: TCheckBox
       Left = 8
       Top = 8
       Caption = 'Show hints'
       TabOrder = 0
     end
   end
   ```
8. Custom styles: add `object nbsHeader: TdxNavBarStyleItem` (with `Style.Font.*` and
   `Style.AssignedValues = [savFont]`) inside the nav bar block. Assign it in the group with
   `CustomStyles.Header = nbsHeader`. The field type `TdxNavBarStyleItem` needs `dxNavBarStyles` in `uses`.
   List every `Style.*` value you set in `AssignedValues` (`savAlphaBlending`, `savAlphaBlending2`,
   `savBackColor`, `savBackColor2`, `savFont`, `savGradientMode`, `savHAlignment`, `savVAlignment`, `savImage`);
   an unlisted value is ignored. Gradient example (verified): `Style.BackColor = clYellow`,
   `Style.BackColor2 = clLime`, `Style.GradientMode = gmBackwardDiagonal`, `Style.AlphaBlending = 120`,
   `Style.AssignedValues = [savAlphaBlending, savBackColor, savBackColor2, savGradientMode]`.
9. Child groups (Accordion / Hamburger Menu): set `OptionsBehavior.Common.AllowChildGroups = True` on the nav
   bar. Then **every** group block gets `ParentGroupIndex` (0-based index of the parent group among the group
   blocks; `-1` = root) and `Position` (order inside the parent), and every `Links` entry gets `Position` too.
   Links and child groups share one position sequence inside a parent (link at 0, child groups at 1, 2 below).
   Without `AllowChildGroups = True` the loader ignores the hierarchy.
10. Separator link: `object nbSep1: TdxNavBarSeparator` (an item class; field type needs `dxNavBarGroupItems`
    in `uses`), linked like any item. Items bound to an action: `Action = actRefresh` (a `TAction` in a
    `TActionList` on the form) instead of `Caption`/images.
11. A `TdxNavBarGroupControl` may host another `TdxNavBar` (`Align = alClient`), a tree view, a list view, etc.
    The IDE also writes `UseStyle = True` (group control background follows the nav bar style) — optional.
12. `TdxNavBarOfficeNavigationBar` (unit `dxNavBarOfficeNavigationBar`) is a separate control under the form
    (or panel), not inside the nav bar: `ItemProvider = nbMain`, `Items = <>`, optional `Images = ilLarge`,
    `OnQueryPeekFormContent = …`. Own items instead of `ItemProvider` (`Items = < item … end >`) and a vertical
    bar: verified block in [office-navigation-bar.md](office-navigation-bar.md).

Child groups, separator, and hosted nav bar (verified): [design-time-dfm-child-groups.md](design-time-dfm-child-groups.md).

### NavBar Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Invalid class typecast.` | Item block nested inside a group block | Move the item block up a level, to a direct child of the nav bar |
| `Access violation … Read of address 00000000.` | Group/item blocks written directly under the form | Nest them inside the `TdxNavBar` block |
| `Class TdxNavBarItemLink not found.` | Link written as `object …: TdxNavBarItemLink` | Use the group's `Links = < item Item = … end >` |
| `Error reading dxNavBar1.Groups: Property Groups does not exist.` | `Groups = < … >` collection on the nav bar | One `object …: TdxNavBarGroup` block per group |
| `Error reading dxNavBar1.View: Invalid property value.` | `View = 'AdvExplorerBarView'` (name) | Use the integer ID (`View = 10`) |
| `Error reading dxNavBar1.ActiveGroup: Property ActiveGroup does not exist.` | Public-only property | `ActiveGroupIndex = 0` |
| `Error reading nbgLocal.Links: Error reading TdxNavBarItemLink.Caption: Property Caption does not exist.` | Item properties written on the link | Set `Caption`/images on the item block |
| `Error reading nbgLocal.Links: Error reading TdxNavBarItemLink.Item: Invalid property value.` | `Item = 'nbiInbox'` (quoted) | `Item = nbiInbox` |
| `Invalid the TdxNavBarGroupControl parent or group.` | Group control nested in a group block, placed before the groups, or `GroupIndex` out of range | Move it into the nav bar block after the groups; fix `GroupIndex` |
| No error, but the link is empty (`Link.Item = nil`) | `Item =` names a component that does not exist | Fix the item name |
| No error, but the wrong view appears | Unknown `View` ID (falls back to 21), or `View` line omitted | Write a valid ID from rule 4 |
| No error, but child groups appear as root groups | `ParentGroupIndex`/`Position` written without `OptionsBehavior.Common.AllowChildGroups = True` | Add it to the nav bar block (rule 9) |
