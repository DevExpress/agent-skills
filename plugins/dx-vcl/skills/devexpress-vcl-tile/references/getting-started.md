# Getting Started — DevExpress ExpressTileControl (VCL)

Units: see [Required Units](../SKILL.md#required-units). First tile in code: SKILL.md
[Quick Start](../SKILL.md#quick-start--a-group-with-a-clickable-tile). Full units:
[quickstart.pas](../examples/quickstart.pas) / [quickstart.cpp](../examples/quickstart.cpp).

## When You Need This

- Map a tile layout to `.dfm` blocks
- Create the control in code
- C++ `#pragma link` errors

## Tile Layout in the `.dfm`

Full rules and verified forms: [design-time-dfm.md](design-time-dfm.md).

| Task | `.dfm` |
|---|---|
| Add the control | `object …: TdxTileControl` block — `Align` defaults to `alClient` (fills the parent's client area), so it is not written |
| Add a group | `object …: TdxTileControlGroup` block (`Index = 0, 1, …`) directly under the control, before the tiles |
| Add tiles | `object …: TdxTileControlItem` blocks directly under the control, after the groups, with `GroupIndex`/`IndexInGroup` and `Size = tcisSmall`/`tcisLarge`/`tcisExtraLarge` (`tcisRegular` is the default; `tcisExtraLarge` also needs `RowCount = 2`). Never nested in a group block or written as a `< item … >` collection |
| Name tiles | The block name (`object tiInbox: TdxTileControlItem`) is the form field you use in code (for example, `HouseDetailPage.Frames.Add`) |
| Click handler | `OnClick = TileItemClick` in the tile's block, plus a published `TileItemClick(Sender: TdxTileControlItem)` in the form class |
| Frames / detail / action bars | `TdxTileControlItemFrame` blocks nested in the tile's block; `DetailOptions.DetailControl = <control name>`; one `TdxTileControlActionBarItem` block per button under the control (not `ActionBars.Items = < … >`) |

## Typical First Configuration

Gradient background, groups stacked vertically, centered content, shown in code:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSkinsCore;  // gmVertical
...
MainTileControl.Style.Gradient := gmVertical;
MainTileControl.Style.GradientBeginColor := clNavy;
MainTileControl.Style.GradientEndColor := clBlack;
MainTileControl.OptionsView.GroupLayout := TdxTileControlGroupLayout.glVertical;   // groups top to bottom (qualified: cxGraphics also declares glVertical)
MainTileControl.OptionsView.CenterContentHorz := True;
MainTileControl.OptionsView.CenterContentVert := True;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSkinsCore.hpp"  // gmVertical
...
MainTileControl->Style->Gradient = gmVertical;
MainTileControl->Style->GradientBeginColor = clNavy;
MainTileControl->Style->GradientEndColor = clBlack;
MainTileControl->OptionsView->GroupLayout = TdxTileControlGroupLayout::glVertical;   // groups top to bottom
MainTileControl->OptionsView->CenterContentHorz = true;
MainTileControl->OptionsView->CenterContentVert = true;
```

***

`glVertical` stacks the groups; tiles per row inside a group come from `GroupBlockMaxColumnCount` (default 2) —
[layout model](layout-and-behavior.md#group-layout-blocks-rows-and-columns).

## Create the Control in Code

`Create(AOwner)` only sets the owner — assign `Parent` (and `Align`) or the control never renders.
Groups/items created afterward need no parent/owner.

# [Delphi](#tab/tabid-delphi)
```delphi
FTileControl := TdxTileControl.Create(Self);
FTileControl.Parent := Self;
FTileControl.Align := alClient;
```

# [C++](#tab/tabid-cpp)
```cpp
FTileControl = new TdxTileControl(this);
FTileControl->Parent = this;
FTileControl->Align = alClient;
```

***

> **C++Builder linker**: when the control is created only in code (or on a linker error), add
> `#pragma link "dxTileControl"` and `#pragma link "dxCustomTileControl"` (plus `"dxTileBar"`,
> `"dxGDIPlusClasses"` when used) to the `.cpp`.
