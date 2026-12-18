# Key API — DevExpress ExpressTileControl (VCL)

Main members of `TdxTileControl`/`TdxTileBar` and their tiles, with links to the reference that covers each.

## When You Need This

- Look up a member of the control or a tile before using it

## Members

| Member | Notes |
|---|---|
| `Groups.Add` / `CreateGroup` | New `TdxTileControlGroup` |
| `CreateItem(ASize, AGroup = nil)` | `tcisSmall`/`tcisRegular` (default)/`tcisLarge`/`tcisExtraLarge`; `nil` group = last visible group (or a new one). `CreateItem(AIsLarge: Boolean, ...)` is a legacy overload. **`TdxTileBar.CreateItem` takes `tbisRegular`/`tbisLarge`** and returns `TdxTileBarItem` |
| `BeginUpdate` / `EndUpdate` | Batch changes |
| Item `Text1`..`Text4`, `Glyph`, `Style`, `OnClick` | Tile content, appearance, click |
| Item `Frames`, `ActiveFrameIndex`, `AnimationMode` | Live (animated) tiles |
| Control `Images` + item `Glyph.ImageIndex`; item `GalleryImages` | Image-list glyphs; mosaic tile |
| Control `CheckedItems`/`CheckedItemCount`, `OnItemCheck` | Selected tiles |
| Item `DetailOptions.DetailControl`, `OnActivateDetail` | Detail page |
| Control `ActionBars.Items`, `OnActionBarsHide`/`Show` | Context action bars |
| Control `OptionsView`, `OptionsBehavior`, `Style`, `Title` | Layout, behavior, background, title |

Details: groups and tiles — [groups-and-items.md](groups-and-items.md); live tiles and detail pages —
[detail-pages-and-animation.md](detail-pages-and-animation.md); selection and action bars —
[action-bars.md](action-bars.md); layout and behavior — [layout-and-behavior.md](layout-and-behavior.md);
Tile Bar — [tile-bar.md](tile-bar.md).
