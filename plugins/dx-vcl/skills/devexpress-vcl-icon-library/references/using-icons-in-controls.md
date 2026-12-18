# Using Icons in Controls — Ribbon, Toolbars, Actions, Buttons, and Other DevExpress Controls

Use this when you need to:
- connect an image list to a Ribbon/Bar Manager and give items small and large icons;
- set the Ribbon application button glyph, a Ribbon group's collapsed glyph, or QAT icons;
- give actions (`TActionList`) icons that bar items and buttons pick up;
- set icons on `TcxButton`, NavBar, grid columns, tree list nodes, layout items, tabs, edit buttons, tiles.

Every `Images`-type property below accepts the same `TcxImageList`. One 16×16 SVG list per form (or one shared
list on a data module) is the normal setup.

## Ribbon and Toolbars (verified)

| What | `.dfm` / code |
|---|---|
| Image source for all items | `TdxBarManager.ImageOptions.Images = ilIcons` |
| Large Ribbon button (`TdxBarLargeButton`) | `LargeImageIndex = N` — drawn at 32×32 from the same SVG list (`ImageOptions.SVGOptions.UseRegularAsLarge`, default `True`; size `ImageOptions.SVGOptions.LargeSize`, default 32) |
| Small button (`TdxBarButton`, `TdxBarSubItem`, ...) | `ImageIndex = N` |
| Same item in the QAT / a collapsed group | Nothing extra: `LargeImageIndex` also sets `ImageIndex` (`SyncImageIndex`, default `True`) |
| Different small icon on a large button | `SyncImageIndex = False`, then `ImageIndex = M` (in this order) |
| Item bound to an action | `Action = actSave`; the item shows the action's `ImageIndex` from `TActionList.Images` (works for large and small items) |
| Per-item picture instead of the list | `Glyph` / `LargeGlyph` (`TdxSmartGlyph`; `icons-to-dfm.ps1 -Glyph btnX.LargeGlyph`) — overrides the list |
| PNG icons | `ImageOptions.Images` = 16×16 list, `ImageOptions.LargeImages` = 32×32 list with the same order |

```delphi
// The same wiring in code (components created at run time)
dxBarManager1.ImageOptions.Images := ilIcons;
btnNew.LargeImageIndex := 0;   // TdxBarLargeButton
btnCut.ImageIndex := 3;        // TdxBarButton
```

```cpp
dxBarManager1->ImageOptions->Images = ilIcons;
btnNew->LargeImageIndex = 0;   // TdxBarLargeButton
btnCut->ImageIndex = 3;        // TdxBarButton
```

### Ribbon Application Button and Group Glyphs

| Element | Property | Script |
|---|---|---|
| Application button (left of the tabs) | `TdxRibbon.ApplicationButton.Glyph` | `-Glyph dxRibbon1.ApplicationButton.Glyph` |
| Ribbon group shown collapsed (narrow window) | `Glyph` of the group's `TdxBar` | `-Glyph barFile.Glyph` |
| Toolbar caption / customization icon | `TdxBar.Glyph` | same |

Choose the group glyph from the group's main command (File → `Actions\New.svg`, Clipboard → `Edit\Paste.svg`).

### What a Finished Ribbon Has

- Every command in a Ribbon group has an icon; primary commands are `TdxBarLargeButton`, secondary ones small
  `TdxBarButton` (2–3 stacked per column).
- QAT items (Save, Undo, Redo) reuse the same items, so they show the same icons.
- The application button and each group have a glyph.
- All icons are SVG from one collection/style.

## Actions (verified)

```dfm
  object ActionList1: TActionList
    Images = ilIcons
    object actSave: TAction
      Caption = 'Save'
      ImageIndex = 2
      OnExecute = actSaveExecute
    end
  end
```

Give `TActionList.Images` the **same** list as the Bar Manager. An action without an `OnExecute` handler is
disabled (and so are its items) — write the handler.

## TcxButton (verified)

| Need | Properties |
|---|---|
| Icon from a list | `OptionsImage.Images = ilIcons`, `OptionsImage.ImageIndex = N` |
| Own icon | `OptionsImage.Glyph` — script `-Glyph btnX.OptionsImage.Glyph -GlyphSize 16` (without `-GlyphSize` the library SVG draws 32×32) |
| Larger icon from a 16×16 SVG list | Code: `OptionsImage.SVGOptions.UseRegularAsLarge := True; OptionsImage.SVGOptions.LargeSize.Width := 32; ...Height := 32;` (default `False` on `TcxButton`) |
| Icon only | `PaintStyle = bpsGlyph` |

## Other Controls

Property names from the DevExpress API reference; all are used in `.dfm` files of the installed DevExpress demos.

| Control (unit) | Image list | Per element |
|---|---|---|
| `TdxNavBar` (`dxNavBar`) | `OptionsImage.SmallImages`, `OptionsImage.LargeImages` | `TdxNavBarGroup`/`TdxNavBarItem`: `SmallImageIndex`, `LargeImageIndex` |
| `TcxPageControl` / `TcxTabControl` (`cxPC`) | `Images` | `TcxTabSheet.ImageIndex` |
| `TdxLayoutControl` (`dxLayoutControl`) | `OptionsImage.Images` | Layout item/group: `CaptionOptions.ImageIndex`, or `CaptionOptions.Glyph` (`-GlyphSize 16`) |
| `TcxGrid` (`cxGrid`) | `Images` (grid) or `<View>.Images` (overrides) | Column: `HeaderImageIndex`, or `HeaderGlyph` |
| `TcxTreeList` (`cxTL`) | `Images` | Node: `ImageIndex` (code) |
| `TcxButtonEdit` and other button editors (`cxButtonEdit`) | `Properties.Images` | `Properties.Buttons[i].Kind = bkGlyph` + `ImageIndex`, or `Glyph` (`-GlyphSize 16`) |
| `TcxImageComboBox` (`cxImageComboBox`) | `Properties.Images` | Item `ImageIndex` |
| `TdxTileControl` item (`dxTileControl`) | — | `Glyph.Image` (`TdxSmartGlyph`; script `-Glyph tileItem1.Glyph.Image`) |

Before writing any of these into a `.dfm`, confirm the property is published on that class (DevExpress Docs MCP);
when unsure, set it in code.

## Sharing One List Across Forms

Put `ilIcons` on a data module (`dmImages`) and refer to it as `dmImages.ilIcons` in each form's `.dfm`
(`ImageOptions.Images = dmImages.ilIcons`). Add the data module unit to the form unit's `uses` and create the data module **before** the forms in the `.dpr`
(`Application.CreateForm(TdmImages, dmImages);` first). Index numbers are then project-wide — append only.
