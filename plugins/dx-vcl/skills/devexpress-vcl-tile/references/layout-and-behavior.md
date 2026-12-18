# Layout, Behavior, Focus, Background & Title — DevExpress ExpressTileControl (VCL)

Control-level settings shared by `TdxTileControl` and `TdxTileBar` (both descend from `TdxCustomTileControl`,
unit `dxCustomTileControl`); Tile Bar specifics are in [tile-bar.md](tile-bar.md). Skins and render modes come from `LookAndFeel`
(`TcxLookAndFeel`, unit `cxLookAndFeels`: `NativeStyle := False` + `SkinName` for one control; the app-wide
skin and palette: `devexpress-vcl-appearance` skill; `RenderMode` = `rmDefault`/`rmDirectX`/`rmGDIPlus`/`rmGDI`
— app-wide: `RootLookAndFeel.RenderMode := rmGDI;` before the forms are created; `LookAndFeel.ScrollbarMode` =
`sbmDefault`/`sbmTouch`/`sbmClassic`/`sbmHybrid`); `Transparent` makes the control transparent (GDI render mode only).

## When You Need This

- Tiles per row/column (`GroupLayout`, block model), `OptionsView`, `AutoSize`, scrolling, drag and drop, hot-track/focus, `ViewInfo.Bounds`, background, `LookAndFeel`, `Title`

## Layout and Behavior

| Member | Description |
|---|---|
| `OptionsView.GroupLayout`, `GroupMaxRowCount`, `GroupBlockMaxColumnCount` | Where groups go and how tiles wrap — see [the layout model](#group-layout-blocks-rows-and-columns). Qualify as `TdxTileControlGroupLayout.glVertical` (cxGraphics also declares `gl*`) |
| `OptionsView.ItemWidth` / `ItemHeight` | Regular-tile size in pixels (default 120); other sizes derive from it. An old `.dfm` line `OptionsView.ItemSize = 170` still loads and sets both (legacy, write-only) — write `ItemWidth`/`ItemHeight` |
| `OptionsView.CenterContentHorz` / `CenterContentVert` | Center the tile block instead of anchoring it to `IndentHorz`/`IndentVert` (default `False`) |
| `OptionsView.IndentHorz`/`IndentVert` (74/40), `GroupIndent` (56), `ItemIndent` (8) | Margins around the content / gap between groups / gap between tiles (Tile Control defaults, px) |
| `OptionsView.FixedIndentHorz` / `FixedIndentVert` | `True` = the margins stay on screen while scrolling (applied to the view area); `False` (Tile Control default; Tile Bar default `True`) = they scroll with the content |
| `AutoSize` (default `False`), `BorderStyle` (`cxcbsNone` default / `cxcbsDefault`, unit `cxControls`) | `AutoSize := True` sizes the control to its content — needs `Align` other than the default `alClient` (`alLeft` → width follows the tile columns, height from the parent). `BorderStyle := cxcbsDefault` draws a border |
| `OptionsBehavior.ScrollMode` | `smDefault` (drag/tap/arrow keys), `smScrollbars` (+ wheel, scrollbars; Tile Control default), `smScrollButtons` (+ edge scroll buttons; Tile Bar default). Qualify as `TdxTileControlScrollMode.smDefault` (dxGDIPlusClasses also declares `smDefault`) |
| `OptionsBehavior.ItemMoving` | Drag tiles within/between groups (dropping between groups creates a group). Default `True` (Tile Control) / `False` (Tile Bar) |
| `OptionsBehavior.GroupMoving` | Drag whole groups by their empty area (default `False`) |
| `OptionsBehavior.GroupRenaming` | Edit group captions at runtime (default `False`); toggle it from a "Customize" action-bar button |
| `OptionsBehavior.ItemHotTrackMode` | Tile under the mouse: `tcihtmFrame` (Tile Control default; frame in `Style.FocusedColor`), `tcihtmOuterFrame` (frame 1 px outside the tile in `ItemOuterFrameColor`; `clDefault` = the tile's `Style.GradientBeginColor`), `tcihtmHighlight` (Tile Bar default; alpha-blended `ItemHotTrackHighlightColor`, a `TdxAlphaColor` = `$AARRGGBB`: code `dxMakeAlphaColor(clSilver, 63)` (unit `dxCoreGraphics`), `.dfm` the decimal integer, e.g. `1069596864` = `$3FC0C0C0`), `tcihtmNone` |
| `OptionsBehavior.ItemFocusMode` | Keyboard-focused tile: `tcifmDefault` (Tile Control default) / `tcifmOuterFrame` (Tile Bar default). `HideFocusOnItemHotTrack := True` hides the focus frame while another tile is hot-tracked |
| `OptionsBehavior.ItemPressAnimation` | Animate a pressed tile (default `True` Tile Control / `False` Tile Bar) |
| `Images` (`TCustomImageList`) | Shared image list for tiles' and frames' `Glyph.ImageIndex` ([groups-and-items.md](groups-and-items.md#tile-content-and-appearance)) |
| `Controller.HottrackedItem` (read-only) | Tile under the mouse (`nil` if none) |
| `Controller.FocusedItem` (read/write) | Focused tile (`nil` if none). Assign it to focus a tile in code (verified): fires `OnItemFocusChanging` `(Sender: TdxCustomTileControl; AItem: TdxTileControlItem; var AAllow: Boolean)`, then `OnItemFocusChange` `(Sender: TdxCustomTileControl; AFocusedItem, ANewFocusedItem: TdxTileControlItem)` — both also fire on keyboard/mouse focus moves, so a focus-driven filter belongs in `OnItemFocusChange`. `TdxTileBar` also publishes `FocusedItem` (`.dfm`: `FocusedItem = tbiTasks`) |
| `DragAndDropState` (`TcxDragAndDropState`, unit `cxControls`) | `ddsNone`, `ddsStarting`, `ddsInProcess`; not `ddsNone` while a tile or group is being dragged |
| `FinishDragAndDrop(Accepted: Boolean)` | `False` cancels the current tile or group drag |

### Esc: cancel drag → leave renaming → close

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxControls;  // ddsNone

procedure TForm1.TileControl1KeyPress(Sender: TObject; var Key: Char);   // OnKeyPress of the control
begin
  if Key = #27 then
    if TileControl1.DragAndDropState <> ddsNone then
      TileControl1.FinishDragAndDrop(False)
    else if TileControl1.OptionsBehavior.GroupRenaming then
      TileControl1.OptionsBehavior.GroupRenaming := False
    else
      Close;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxControls.hpp"  // ddsNone

void __fastcall TForm1::TileControl1KeyPress(TObject *Sender, System::WideChar &Key)
{
  if (Key == 27) {
    if (TileControl1->DragAndDropState != ddsNone)
      TileControl1->FinishDragAndDrop(false);
    else if (TileControl1->OptionsBehavior->GroupRenaming)
      TileControl1->OptionsBehavior->GroupRenaming = false;
    else
      Close();
  }
}
```

***

Set `ItemMoving`/`GroupMoving := False` to make a Tile Control behave like a rich list box (for example, a
gallery on a detail page — see [dataset-and-gallery.md](dataset-and-gallery.md#tile-gallery--list-box-style-tile-control)).
Code for `GroupLayout`/`CenterContent*`/`Style` gradient: [getting-started.md](getting-started.md#typical-first-configuration).

## Group Layout: Blocks, Rows and Columns

A group arranges its tiles in **logical blocks**, filled across then down; when a block is full, the next block
starts to its right. Measured in regular tiles (verified):

- Block width = `OptionsView.GroupBlockMaxColumnCount` columns (Tile Control default 2, Tile Bar 1).
- Block height = the row count: `GroupMaxRowCount` (default 4) with `glVertical` or `AutoSize = True`; with
  `glHorizontal`, as many rows as fit the control's height, at most `GroupMaxRowCount`.
- `tcisSmall` = a quarter (2×2 smalls per regular cell); `tcisLarge` = 2 columns × 1 row; `tcisExtraLarge` =
  2 × 2; item `RowCount` adds rows. A large tile spans 2 columns **even in a 1-column block** (it overflows into
  the next block column), so a 1-column list uses regular tiles.
- `GroupLayout` places the **groups**: `glHorizontal` (default) side by side, scrolling horizontally;
  `glVertical` stacked top to bottom, scrolling vertically. It does not make a group one tile wide.

| Goal | Settings |
|---|---|
| One tile per row (vertical list/menu) | `glVertical`, `GroupBlockMaxColumnCount = 1`, `GroupMaxRowCount = 1000` (any number ≥ the tile count), `tcisRegular` tiles — or keep the block of 2 and use `tcisLarge` tiles |
| N tiles per row, groups stacked | `glVertical`, `GroupBlockMaxColumnCount = N`, large `GroupMaxRowCount` |
| One row of tiles (strip, drop-down panel) | `GroupMaxRowCount = 1` (with `glVertical`, `GroupBlockMaxColumnCount = N` caps a row at N) |
| Default start screen | `glHorizontal`; `GroupMaxRowCount` caps the rows per block |

A left-docked list that sizes its width to the tiles, with a border (verified; tile blocks follow the group block
as usual):

```dfm
  object tcList: TdxTileControl
    Left = 0
    Top = 0
    Width = 240
    Height = 350
    Align = alLeft
    AutoSize = True
    BorderStyle = cxcbsDefault
    OptionsBehavior.ItemCheckMode = tcicmNone
    OptionsBehavior.ItemMoving = False
    OptionsView.GroupBlockMaxColumnCount = 1
    OptionsView.GroupLayout = glVertical
    OptionsView.GroupMaxRowCount = 1024
    OptionsView.IndentHorz = 8
    OptionsView.IndentVert = 8
    OptionsView.ItemHeight = 100
    OptionsView.ItemWidth = 100
    TabOrder = 1
    object tcListGroup1: TdxTileControlGroup
      Index = 0
    end
  end
```

## Tile Rectangle (anchor a popup or callout)

`Item.ViewInfo.Bounds` (public; documented as internal) is the tile's current rectangle in the **client
coordinates of its control** (verified; `ViewInfo.Visible` = on screen). Read it after the control is shown —
it changes with scrolling and layout. `ClientToScreen` converts it for a screen-positioned popup:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tbiLanguagesClick(Sender: TdxTileControlItem);
var
  R: TRect;
  P: TPoint;
begin
  R := Sender.ViewInfo.Bounds;
  CalloutPopup1.Popup(TileBar1, R);   // TdxCalloutPopup (unit dxCallOutPopup): owner control + rect in its client coordinates
  // or a screen point under the tile:
  P := Sender.TileControl.ClientToScreen(Point(R.Left, R.Bottom));
  // PopupMenu1.Popup(P.X, P.Y);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tbiLanguagesClick(TdxTileControlItem *Sender)
{
  TRect R = Sender->ViewInfo->Bounds;
  CalloutPopup1->Popup(TileBar1, R);  // TdxCalloutPopup (dxCallOutPopup.hpp)
  TPoint P = Sender->TileControl->ClientToScreen(TPoint(R.Left, R.Bottom));
  // PopupMenu1->Popup(P.X, P.Y);
}
```

***

## Control Background: `Style`

Control-level `Style` (`TdxTileControlStyle`) has the same members as a tile's `Style` — `Gradient`
(`gmHorizontal` default, `gmVertical`, `gmForwardDiagonal`, `gmBackwardDiagonal`; needs non-`clDefault`
`GradientBeginColor`/`GradientEndColor`), `Texture`/`Stretch` (texture overrides the fill), `BorderColor`,
`Font` — plus `FocusedColor`, `CheckedItemFrameColor`, `CheckedItemCheckMarkColor`.

**When the background colors apply** (verified):

| Control paints with | Control `Style` gradient colors | Control `Style.Texture` | Tile `Style` colors |
|---|---|---|---|
| No skin (`NativeStyle = False`, no skin anywhere) | Yes | Yes | Yes |
| A skin — app-wide (Project Settings, `TdxSkinController`, `RootLookAndFeel`) or its own `LookAndFeel.SkinName` | **Ignored** (the skin's tile-control background is drawn) | Yes | Yes |
| `Transparent = True` (GDI render mode) | Ignored — the parent shows through | Ignored | Yes |

To keep a colored background under an app-wide skin, take this one control out of skinning:
`LookAndFeel.NativeStyle := False; LookAndFeel.SkinName := '';` (`.dfm`: `LookAndFeel.NativeStyle = False` and
`LookAndFeel.SkinName = ''`, verified). Its title, group captions and action bars then use the non-skinned look
too. Alternatively set `Transparent = True` and color the parent (for example, a `TdxCalloutPopup`'s `Color`). The reverse —
make a control that sets its own `LookAndFeel` values follow the app-wide skin again: `LookAndFeel.AssignedValues := []`.

## Tile Control Title

`Title` (`TdxTileControlTitle`) sits above tiles and detail pages. The main page shows it only if `Text` or
`Glyph` is set; detail pages always show it (Back button + tabs between text and glyph).

| Member | Description |
|---|---|
| `Title.Text` / `Title.Glyph` (`TdxSmartGlyph`) | Content |
| `Title.Color` / `Title.Font` | Background; font for text and tab captions |
| `Title.TabsFontSize`, `TabsTextColor`, `TabsActiveTextColor`, `TabsHotTextColor`, `TabsDisabledTextColor` | Detail-page tab captions |
| `Title.IndentHorz` / `IndentVert` | Glyph offsets |

# [Delphi](#tab/tabid-delphi)
```delphi
TileControl1.Title.Text := 'My App';
TileControl1.Title.Glyph.LoadFromFile('logo.png');
```

# [C++](#tab/tabid-cpp)
```cpp
TileControl1->Title->Text = "My App";
TileControl1->Title->Glyph->LoadFromFile("logo.png");
```

***

## Troubleshooting

- **Tiles will not drag**: `OptionsBehavior.ItemMoving := True` (off by default on `TdxTileBar`).
- **Background not visible**: a skin is active (control `Style` colors are ignored under skins — see
  [above](#control-background-style)); `Transparent` must be `False`; an assigned `Style.Texture` hides the gradient.
- **`glVertical` still shows two tiles per row**: the block is `GroupBlockMaxColumnCount` (default 2) columns
  wide — set it to 1 ([layout model](#group-layout-blocks-rows-and-columns)).
- **`AutoSize` has no effect**: `Align` is still the default `alClient`.
- **Detail page stays on screen after switching tiles**: the page control had a `Parent` when assigned in code —
  see [detail-pages-and-animation.md](detail-pages-and-animation.md#detail-pages).

The Tile Bar (`TdxTileBar`): [tile-bar.md](tile-bar.md).
