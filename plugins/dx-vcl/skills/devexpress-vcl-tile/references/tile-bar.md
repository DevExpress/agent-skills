# The Tile Bar — DevExpress ExpressTileControl (VCL)

Control-level options shared with `TdxTileControl` (layout model, focus, background, skins, title):
[layout-and-behavior.md](layout-and-behavior.md).

## When You Need This

- `TdxTileBar`: position, `tbis*` sizes, drop-down popups
- A "tile menu" whose items have sub-items (two-level menu): bar tiles that drop down sub-tiles

## `TdxTileBar` (unit `dxTileBar`)

A single scrollable row/column of tiles used as the main menu. It fills its parent; the tile strip docks to
one edge and the **active detail page fills the rest** (shown while at least one tile has a detail page).
At run time the bar is always `Align = alClient` (`Align` is not published): other controls on the same parent
need an edge `Align` (`alBottom`, `alLeft`, ...) — the bar takes the remaining area (verified).
Groups, text, glyphs, `Style`, `OnClick`, `DetailOptions`, action bars work as in `TdxTileControl`. Differences:

| Member | Description |
|---|---|
| `OptionsView.Position` (`TdxTileBarPosition`) | `tbpTop` (default), `tbpLeft`, `tbpRight`, `tbpBottom` — strip edge |
| `CreateItem(ASize: TdxTileBarItemSize; AGroup = nil)` | **`tbisRegular` / `tbisLarge`** (not `tcis*`); returns `TdxTileBarItem` |
| `TdxTileBarItem.Size` | `TdxTileBarItemSize`. A regular tile is 80 × 60; a drop-down button takes 25 of that, so a caption over ~6 characters is cut (`Пред…`) — use `Size = tbisLarge` for such tiles (verified) |
| Defaults | `ItemMoving = False`, `ScrollMode = smScrollButtons`, `ItemCheckMode = tcicmNone` |

### Popup controls

A Tile Bar tile can also drop down any `TWinControl` as a popup over the detail page (for example, a menu for
that page). Setting `PopupOptions.PopupControl` adds a drop-down button to the tile; the popup closes when it
loses focus. Its length matches the bar; its other dimension keeps the control's own size.

| Member | Description |
|---|---|
| `TdxTileBarItem.PopupOptions.PopupControl` | The popup control |
| `PopupOptions.BorderColor` (default `clNone` = no border), `BorderWidth`/`BorderHeight` (default 1), `Color` | Popup frame/background (`Color` applies when the control's `ParentColor = True`) |
| Bar `ShowPopupWindow(AItem)` / `HidePopupWindow` | Show/hide in code |
| Bar `OnPopupActivating` / `OnPopupDeactivating` | `(Sender: TdxCustomTileControl; AItem: TdxTileControlItem; var AAllow: Boolean)` — veto |
| Bar `OnPopupActivate` / `OnPopupDeactivate` | `(Sender: TdxCustomTileControl; AItem: TdxTileControlItem)` — shown / hidden |

A drop-down menu of choices is typically another `TdxTileControl` as the popup control (`Align = alNone`,
`Transparent = True`, one row: `OptionsView.GroupMaxRowCount = 1`, `ItemCheckMode = tcicmNone`,
`ItemMoving = False`, `FixedIndentHorz`/`FixedIndentVert = True`); its tiles' `OnClick` applies the choice and calls
`TileBar1.HidePopupWindow`. To pre-select a choice the first time it opens, set
`PopupTiles.Controller.FocusedItem` in the bar's `OnPopupActivate`.

### Menu with Sub-Items in the `.dfm` (verified)

A "tile menu with items and sub-items" maps to this pattern: each menu item is a `TdxTileBarItem`, its sub-items
are tiles of a separate `TdxTileControl` assigned to `PopupOptions.PopupControl` (the drop-down button appears on
the bar tile; clicking it shows the sub-tiles under the bar). Below: two items with two sub-items each, plus a
separate `TdxTileControl` with three tiles docked to the bottom (form header as in
[design-time-dfm.md](design-time-dfm.md#minimal-form-verified)). At load the popup controls lose their `Parent`
and are hidden until dropped down — position and `Visible` in the `.dfm` do not matter; `Align = alNone` and
`Height` (the popup's height for a top/bottom bar) do.

```dfm
  object tcFileMenu: TdxTileControl
    Left = 0
    Top = 0
    Width = 300
    Height = 130
    Align = alNone
    OptionsBehavior.ItemCheckMode = tcicmNone
    OptionsBehavior.ItemMoving = False
    OptionsView.FixedIndentHorz = True
    OptionsView.FixedIndentVert = True
    OptionsView.GroupMaxRowCount = 1
    TabOrder = 0
    Transparent = True
    object tcFileMenuGroup1: TdxTileControlGroup
      Index = 0
    end
    object tiFileOpen: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 0
      Text1.Value = 'Open'
      OnClick = SubItemClick
    end
    object tiFileSave: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 1
      Text1.Value = 'Save'
      OnClick = SubItemClick
    end
  end
  object tcViewMenu: TdxTileControl
    Left = 0
    Top = 0
    Width = 300
    Height = 130
    Align = alNone
    OptionsBehavior.ItemCheckMode = tcicmNone
    OptionsBehavior.ItemMoving = False
    OptionsView.FixedIndentHorz = True
    OptionsView.FixedIndentVert = True
    OptionsView.GroupMaxRowCount = 1
    TabOrder = 1
    Transparent = True
    object tcViewMenuGroup1: TdxTileControlGroup
      Index = 0
    end
    object tiViewZoomIn: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 0
      Text1.Value = 'Zoom In'
      OnClick = SubItemClick
    end
    object tiViewZoomOut: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 1
      Text1.Value = 'Zoom Out'
      OnClick = SubItemClick
    end
  end
  object tcTiles: TdxTileControl
    Left = 0
    Top = 300
    Width = 720
    Height = 180
    Align = alBottom
    TabOrder = 2
    object tcTilesGroup1: TdxTileControlGroup
      Index = 0
    end
    object tiMail: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 0
      Text1.Value = 'Mail'
    end
    object tiCalendar: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 1
      Text1.Value = 'Calendar'
    end
    object tiPhotos: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 2
      Text1.Value = 'Photos'
    end
  end
  object tbMenu: TdxTileBar
    Left = 0
    Top = 0
    Width = 720
    Height = 300
    TabOrder = 3
    object tbMenuGroup1: TdxTileControlGroup
      Index = 0
    end
    object tbiFile: TdxTileBarItem
      GroupIndex = 0
      IndexInGroup = 0
      PopupOptions.PopupControl = tcFileMenu
      Text1.Value = 'File'
    end
    object tbiView: TdxTileBarItem
      GroupIndex = 0
      IndexInGroup = 1
      PopupOptions.PopupControl = tcViewMenu
      Text1.Value = 'View'
    end
  end
```

Every `object` needs a form field: `TdxTileBar`/`TdxTileBarItem` (`dxTileBar`), the popup and bottom controls
`TdxTileControl` (`dxTileControl`), groups and tiles (`dxCustomTileControl`). A sub-tile click handler applies
the choice and closes the popup:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.SubItemClick(Sender: TdxTileControlItem);
begin
  // act on Sender (for example, compare with tiFileOpen)
  tbMenu.HidePopupWindow;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::SubItemClick(TdxTileControlItem *Sender)
{
  // act on Sender (for example, compare with tiFileOpen)
  tbMenu->HidePopupWindow();
}
```

***

### Create a Tile Bar menu in code

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxTileBar, dxCustomTileControl;

procedure TForm1.BuildMenu;
var
  AGroup: TdxTileControlGroup;
  AItem: TdxTileBarItem;
begin
  TileBar1.OptionsView.Position := tbpLeft;
  TileBar1.BeginUpdate;
  try
    AGroup := TileBar1.Groups.Add;
    AItem := TileBar1.CreateItem(tbisRegular, AGroup);
    AItem.Text1.Value := 'Orders';
    AItem.DetailOptions.DetailControl := OrdersFrame;   // shown in the remaining area; no Parent if created in code
    AItem.PopupOptions.PopupControl := OrdersMenuPanel; // optional drop-down
  finally
    TileBar1.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxTileBar.hpp"
#include "dxCustomTileControl.hpp"

void __fastcall TForm1::BuildMenu()
{
  TileBar1->OptionsView->Position = tbpLeft;
  TileBar1->BeginUpdate();
  try {
    TdxTileControlGroup *AGroup = TileBar1->Groups->Add();
    TdxTileBarItem *AItem = TileBar1->CreateItem(tbisRegular, AGroup);
    AItem->Text1->Value = "Orders";
    AItem->DetailOptions->DetailControl = OrdersFrame;    // shown in the remaining area; no Parent if created in code
    AItem->PopupOptions->PopupControl = OrdersMenuPanel;  // optional drop-down
  }
  __finally {
    TileBar1->EndUpdate();
  }
}
```

***

## Troubleshooting

- **Tile Bar detail area in the wrong place**: check `OptionsView.Position`.
- **Bar tile caption cut with an ellipsis** (most often on a tile with a drop-down button): `Size = tbisLarge`.
- **`Control '…' has no parent window` from `SubTile.Click` in code**: a closed drop-down's tile control has no
  parent — call the handler directly instead (`SoapClick(tiSoap)`) (verified).
- **Sub-items disabled**: `Enabled = False` in the sub-tile's block — it is shown dimmed in the drop-down and
  ignores clicks (verified).
- **Previous page stays on screen / covers the bar after switching tiles**: the page control had a `Parent` when
  assigned in code — see [detail-pages-and-animation.md](detail-pages-and-animation.md#detail-pages).
