# Groups & Items — DevExpress ExpressTileControl (VCL)

All classes below are in `dxCustomTileControl` unless noted. Creating the first group/tile:
SKILL.md [Quick Start](../SKILL.md#quick-start--a-group-with-a-clickable-tile).

## When You Need This

- Groups and tiles: create/move, `Size`/`RowCount`, captions, `Style`, `Text1`–`Text4`, `Glyph`/`Images`, shared styles, `Tag`, `OnClick`, visibility, mosaic tiles (`GalleryImages`)

## Groups and Items API

| Member | Description |
|---|---|
| Control `Groups.Add` / `CreateGroup` | New `TdxTileControlGroup` |
| Control `CreateItem(ASize, AGroup)` | New `TdxTileControlItem` (sizes below). Tile Bar: `tbisRegular`/`tbisLarge` |
| Control `DeleteItem(AItem)` / `RemoveGroup(AGroup)` | Destroy a tile / remove a group (its tiles stay in the control's `Items`) |
| Control `Items.Count` / `Items[i]`, `Groups.Count` / `Groups[i]` | All tiles (`TdxTileControlItemCollection`, every group, hidden tiles included) / all groups; `Item.Index` = position in `Items` |
| Group `Index` | Position among the control's groups; assign to reorder — the others shift, tiles and caption move with the group. Swap the first two: `TileControl1.Groups[0].Index := 1` (C++: `TileControl1->Groups->Items[0]->Index = 1`); safe in a tile's `OnClick` (verified) |
| Group `Items[i]`, `ItemCount`, `IndexOfItem` | Tiles in a group |
| Group `Add(AItem)`, `MoveItem(AItem, AIndexDest)`, `RemoveItem`, `DeleteItem`, `DeleteItems` | Manage a group's tiles |
| Group `Caption.Text` / `Caption.Font` / `Caption.Color` / `Caption.Alignment` | One-line caption above the group. `Caption.Font.Color` = text color (`Caption.Color` is the background); `Alignment` is `TAlignment`: `taLeftJustify` (default), `taCenter`, `taRightJustify` — centered over the group's width. `.dfm`: `Caption.Alignment = taCenter` + `Caption.Font.Color = clRed` (verified) |
| Item `Group` / `GroupIndex` | Owning group; assign to move; `nil` / `-1` unlinks (hides) the tile |
| Item `Move(AGroupDest, AIndexDest)`, `IndexInGroup` | Reposition a tile (0-based index) **within the same control**; another control's group: [moving-tiles.md](moving-tiles.md) |
| Item `Size` (`TdxTileControlItemSize`) | `tcisSmall` (≈ half regular), `tcisRegular` (default, `OptionsView.ItemWidth`×`ItemHeight`), `tcisLarge` (2× wide), `tcisExtraLarge` (large, two rows; a `.dfm` also needs `RowCount = 2`). Assignable at run time (for example, resizing the checked tiles — [action-bars.md](action-bars.md#act-on-checked-tiles)); the enum is ordered, so `TdxTileControlItemSize(AButton.Tag)` maps a 0..3 `Tag` to a size |
| Item `RowCount` | Enlarge a tile vertically |
| Item `Tag` (published, `NativeInt`) | Free value, e.g. a record ID: `ATile.Tag := ID`; `.dfm` `Tag = 7`; find a tile by looping `Items` ([below](#copy-a-style-and-fill-tiles-and-frames-with-one-routine)) |
| Item/Group `Visible`, `Enabled` | Hide / block interaction (activation and selection) |
| Item/Group `MakeVisible` | Scroll into view (no effect inside `BeginUpdate`/`EndUpdate` or if hidden) |
| Item `Click` | Emulate activation: fires `OnClick`, then opens the detail page if `DetailOptions.DetailControl` is set. Ignored for disabled tiles (use `ActivateDetail`) |
| Item `OnClick` | `TdxTileControlItemEvent = procedure(Sender: TdxTileControlItem)`; read `Sender.Group`/`Sender.Index` to route clicks |
| `OptionsBehavior.GroupRenaming` | Let users edit group captions at runtime (default `False`) |

## Tile Content and Appearance

| Member | Description |
|---|---|
| `Text1`..`Text4` (`TdxTileControlItemText`) | Up to four text blocks: `Value`, `Align` (`TdxTileItemInnerObjectAlignment`: `oaDefault`, `oaTopLeft`/`Center`/`Right`, `oaMiddleLeft`/`Center`/`Right`, `oaBottomLeft`/`Center`/`Right`), `Alignment`, `IndentHorz`/`IndentVert`, `Font`, `Color` (block background), `TextColor`, `Transparent` (default `True`), `WordWrap` (default `False`) |
| Text `AssignedValues` (`avColor`, `avTextColor`, `avFont`) | Which of `Color`/`TextColor`/`Font` are set on the block (else the tile `Style.Font` applies). Setting the property adds the flag; **assigning a set without a flag resets that property** — see the `.dfm` rule in [design-time-dfm.md](design-time-dfm.md#expresstilecontrol-dfm-rules) |
| `Glyph.Image` (`TdxSmartGlyph`, a `TGraphic`) | Icon/logo layered on the tile; also `Glyph.Align`, `IndentHorz`/`IndentVert`. `Image` has priority over `ImageIndex` |
| `Glyph.ImageIndex` (default `-1`) + image list | Index into the tile's `Glyph.Images` if set, otherwise into the **control's `Images`** (`TCustomImageList`, e.g. `TcxImageList`) — one list for all tiles, a per-tile `Glyph.Images` (for example, a small-icon list for `tcisSmall` tiles) overrides it. Frames publish `Glyph.ImageIndex` but not `Glyph.Images` (they use the tile's/control's list) |
| `Glyph.Mode` (`TcxImageFitMode`, unit `cxGraphics`) | `ifmNormal` (default), `ifmStretch`, `ifmProportionalStretch`, `ifmFit`, `ifmFill` |
| `Glyph.AlignWithText` | `itaNone` (default), `itaLeft`/`itaTop`/`itaRight`/`itaBottom` — links the glyph to `Text1`'s edge; then `Text1.Align`/`Alignment` are ignored and the glyph's `Align`/indents position the pair |
| `Style` (`TdxTileControlCustomStyle` — the type for variables/parameters) | Tile background. `ATile.Style := tlOther.Style` copies all members (`Assign`), so one designed tile can serve as a style template |
| `Style.Gradient`, `GradientBeginColor`/`EndColor` | Tile background gradient (`TdxSkinGradientMode`, unit `dxSkinsCore`: `gmHorizontal` default, `gmVertical`, `gmForwardDiagonal`, `gmBackwardDiagonal`). `TColor` values only — **no alpha**: `GradientEndColor = clNone`/`clDefault` paints a solid `GradientBeginColor`, and a tile is never see-through (a `Texture` with transparent pixels shows white beneath, verified). For a fade, end at the color behind the tile (the control's background) |
| `Style.Texture` (`TdxSmartImage`) / `Style.Stretch` | Background image; `smStretch` (default), `smTile`, `smNoResize` (keeps aspect ratio) |
| `Style.BorderColor`, `Style.Font` | Border and default text font |
| Frame `ParentStyle` (`TdxTileControlItemFrame` only) | Default `True` = the frame uses its tile's `Style`; set `False` to use the frame's own `Style` (`Texture` etc.). Tiles always use their own `Style` |

### Style a tile

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSkinsCore;
...
OpenDevExpressURL.Style.Gradient := gmVertical;
OpenDevExpressURL.Style.GradientBeginColor := clSkyBlue;
OpenDevExpressURL.Style.GradientEndColor := clNavy;
OpenDevExpressURL.Text1.Value := 'devexpress.com';
OpenDevExpressURL.Text1.Align := oaMiddleCenter;
OpenDevExpressURL.Text1.Font.Height := -21;
OpenDevExpressURL.Text1.Font.Style := [fsBold];
OpenDevExpressURL.Text1.IndentVert := 0;                 // glyph sits right above the text
OpenDevExpressURL.Glyph.Image.LoadFromFile('logo.png');
OpenDevExpressURL.Glyph.AlignWithText := itaTop;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSkinsCore.hpp"
...
OpenDevExpressURL->Style->Gradient = gmVertical;
OpenDevExpressURL->Style->GradientBeginColor = clSkyBlue;
OpenDevExpressURL->Style->GradientEndColor = clNavy;
OpenDevExpressURL->Text1->Value = "devexpress.com";
OpenDevExpressURL->Text1->Align = oaMiddleCenter;
OpenDevExpressURL->Text1->Font->Height = -21;
OpenDevExpressURL->Text1->Font->Style = TFontStyles() << fsBold;
OpenDevExpressURL->Text1->IndentVert = 0;                // glyph sits right above the text
OpenDevExpressURL->Glyph->Image->LoadFromFile("logo.png");
OpenDevExpressURL->Glyph->AlignWithText = itaTop;
```

***

### Gallery (mosaic) tiles

`GalleryImages` (`TcxImageCollection`, unit `cxGraphics`) turns a tile into a People-Hub-style mosaic: its frames
are replaced by the collection's images (any sizes; scaled with the aspect ratio kept), and the next image appears
every `AnimationInterval` ms. Takes effect only when the collection is non-empty and `Size <> tcisSmall` (otherwise
the tile shows its frames). Pause/resume with `Controller.StopItemContentAnimation`/`StartItemContentAnimation`.

Verified `.dfm`:

```dfm
  object icPeople: TcxImageCollection
    Left = 80
    Top = 40
  end
  ...
    object tiPeople: TdxTileControlItem
      AnimationInterval = 1000
      GalleryImages = icPeople
      GroupIndex = 0
      IndexInGroup = 0
      RowCount = 2
      Size = tcisExtraLarge
      Text3.Value = 'People'
    end
```

Image items (`TcxImageCollectionItem` blocks) hold binary `Picture.Data` — fill the collection in code:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGraphics;

icPeople.Items.Add.Picture.LoadFromFile('person1.png');   // one Add per image
icPeople.Items.Add.Picture.Assign(ABitmap);               // or any TGraphic
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGraphics.hpp"

icPeople->Items->Add()->Picture->LoadFromFile("person1.png");   // one Add per image
icPeople->Items->Add()->Picture->Assign(ABitmap);               // or any TGraphic
```

***

### Copy a style and fill tiles and frames with one routine

Tiles (`TdxTileControlItem`) and frames (`TdxTileControlItemFrame`) share the base class `TdxTileControlCustomItem`
(public `Text1`..`Text4`, `Style`). Their `Glyph` is declared on each class; both glyph types descend from
`TdxTileControlItemCustomGlyph` (`Image`, `ImageIndex`, `Align`, `AlignWithText`, `Mode`, indents):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.FillAgentContent(AItem: TdxTileControlCustomItem; const AName, APhone: string);
var
  AGlyph: TdxTileControlItemCustomGlyph;
begin
  AItem.Style := tlAgents.Style;            // copies tlAgents' gradient, border, font, texture (Assign)
  AItem.Text1.Align := oaTopLeft;
  AItem.Text1.Value := AName;
  AItem.Text2.Align := oaBottomLeft;
  AItem.Text2.Value := APhone;
  if AItem is TdxTileControlItem then
    AGlyph := TdxTileControlItem(AItem).Glyph
  else
    AGlyph := TdxTileControlItemFrame(AItem).Glyph;
  AGlyph.Align := oaMiddleRight;
  AGlyph.Mode := ifmProportionalStretch;    // unit cxGraphics
end;

// callers: a tile (with an ID in Tag) and a frame of a live tile
ATile := TileControl1.CreateItem(tcisLarge, AGroup);
ATile.Tag := AgentID;
FillAgentContent(ATile, AName, APhone);
FillAgentContent(tlAgents.Frames.Add, AName, APhone);

// find a tile by its ID
for I := 0 to TileControl1.Items.Count - 1 do
  if TileControl1.Items[I].Tag = AgentID then
  begin
    TileControl1.Items[I].MakeVisible;
    TileControl1.Items[I].Click;
    Break;
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::FillAgentContent(TdxTileControlCustomItem *AItem, const UnicodeString AName,
  const UnicodeString APhone)
{
  AItem->Style = tlAgents->Style;           // copies tlAgents' gradient, border, font, texture (Assign)
  AItem->Text1->Align = oaTopLeft;
  AItem->Text1->Value = AName;
  AItem->Text2->Align = oaBottomLeft;
  AItem->Text2->Value = APhone;
  TdxTileControlItemCustomGlyph *AGlyph;
  if (TdxTileControlItem *ATile = dynamic_cast<TdxTileControlItem*>(AItem))
    AGlyph = ATile->Glyph;
  else
    AGlyph = static_cast<TdxTileControlItemFrame*>(AItem)->Glyph;
  AGlyph->Align = oaMiddleRight;
  AGlyph->Mode = ifmProportionalStretch;    // cxGraphics.hpp
}

// callers
TdxTileControlItem *ATile = TileControl1->CreateItem(tcisLarge, AGroup);
ATile->Tag = AgentID;
FillAgentContent(ATile, AName, APhone);
FillAgentContent(tlAgents->Frames->Add(), AName, APhone);

for (int I = 0; I < TileControl1->Items->Count; I++)
  if (TileControl1->Items->Items[I]->Tag == AgentID) {
    TileControl1->Items->Items[I]->MakeVisible();
    TileControl1->Items->Items[I]->Click();
    break;
  }
```

***

Populating tiles/frames from a dataset, tile galleries, syncing with an image slider:
[dataset-and-gallery.md](dataset-and-gallery.md).

## Troubleshooting

- **Tile vanishes after `Move`, empty slot in the target group**: the group belongs to another control —
  [copy and delete instead](moving-tiles.md).
- **Tile not visible**: tile has no visible group (`Group = nil`/`GroupIndex = -1`), `Visible = False`, or was
  created in a hidden group.
- **Text overlaps image**: adjust text-block `Align`, `IndentHorz`/`IndentVert`, `Transparent`.
- **Glyph vs. background**: `Glyph.Image` is the icon; `Style.Texture` is the background.
- **Frame shows no image**: set the frame's `ParentStyle := False` before assigning `Style.Texture`.
- **`Glyph.ImageIndex` shows nothing**: no image list — set the control's `Images` (or the tile's `Glyph.Images`); a `Glyph.Image` overrides the index.
- **Gallery tile shows no mosaic**: `GalleryImages` is empty or the tile is `tcisSmall`.
- **`E2003 Undeclared identifier 'TdxTileControlItemStyle'`**: the item style class is `TdxTileControlCustomStyle` (the control's own `Style` is `TdxTileControlStyle`).
