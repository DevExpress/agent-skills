# Design Time: Image Lists, Gallery and Live Tiles — DevExpress ExpressTileControl (VCL)

A verified `.dfm` with image lists, hot-tracking, a gallery tile, styled text, and live-tile options. The minimal form and the tile `.dfm` rules are in [design-time-dfm.md](design-time-dfm.md).

## When You Need This

- Assign image-list glyphs to tiles in a `.dfm`
- Assign a picture file to a tile (stored in the form)
- Write hot-tracking, fonts, a gallery (mosaic) tile, or live-tile options into a `.dfm`

## Picture File on a Tile (verified)

"Assign picture `C:\Pictures\Alert.bmp` to a tile" in a design-time project means **embed it in the `.dfm`**, as
the IDE's Image Picker does: the image is stored in the form and the file is not needed at run time. Do not write
`Glyph.Image.LoadFromFile` code for this; load from disk only when the developer asks for run-time loading.

Embed with the `icons-to-dfm.ps1` script of the `devexpress-vcl-icon-library` skill, if installed (`-Glyph <tile>.Glyph.Image`); it
writes `Glyph.Image.SourceDPI = 96` and `Glyph.Image.Data = { … }` into the tile's block, replacing a previous image.
It takes `.svg`, `.png`, `.bmp`, `.jpg`/`.jpeg`, and `.gif` files as they are (no conversion):

```powershell
powershell -ExecutionPolicy Bypass -File <icon-library skill>/scripts/icons-to-dfm.ps1 -Dfm Unit1.dfm -Glyph tiPhotos.Glyph.Image -Path "C:\Pictures\Alert.bmp"
```

The glyph is drawn at its own size (`Glyph.Align`, `Glyph.Mode` adjust it); a picture that fills the tile is the
background, `Style.Texture` ([groups-and-items.md](groups-and-items.md#tile-content-and-appearance)).

## Image Lists, Hot-Tracking, Gallery Tile, Styled Text, Live-Tile Options (verified)

A desktop-style start screen: a shared image list (`Images`) with per-tile `Glyph.ImageIndex`, a small tile with
its own list, outer-frame hot-tracking, title and action-bar fonts, group caption font, a mosaic tile
(`GalleryImages`), a large font on one text block, a disabled word-wrapped tile, and a live tile whose second frame
has its own style. Fields: `ilTiles`, `ilSmall: TcxImageList` (`cxImageList`), `icPeople: TcxImageCollection`
(`cxGraphics`), plus every `object` below; handlers: `TileControl1ContextPopup(Sender: TObject; MousePos: TPoint;
var Handled: Boolean)`, `TileControl1ItemCheck(Sender: TdxCustomTileControl; AItem: TdxTileControlItem)`,
`TileControl1KeyPress(Sender: TObject; var Key: Char)`, `ItemActiveFrameChanged(Sender: TdxTileControlItem)`,
`abiExitClick`/`abiResizeClick(Sender: TdxTileControlActionBarItem)`. Fill `ilTiles`/`ilSmall`/`icPeople` in code.

```dfm
  object ilTiles: TcxImageList
    SourceDPI = 96
    Height = 48
    Width = 48
    FormatVersion = 1
    Left = 40
    Top = 40
  end
  object ilSmall: TcxImageList
    SourceDPI = 96
    FormatVersion = 1
    Left = 120
    Top = 40
  end
  object icPeople: TcxImageCollection
    Left = 80
    Top = 40
  end
  object TileControl1: TdxTileControl
    Left = 0
    Top = 0
    Width = 900
    Height = 600
    ActionBars.Color = 11219793
    ActionBars.Font.Charset = DEFAULT_CHARSET
    ActionBars.Font.Color = clWhite
    ActionBars.Font.Height = -11
    ActionBars.Font.Name = 'Segoe UI'
    ActionBars.Font.Style = []
    Images = ilTiles
    LookAndFeel.ScrollbarMode = sbmHybrid
    OptionsBehavior.GroupMoving = True
    OptionsBehavior.ItemHotTrackMode = tcihtmOuterFrame
    OptionsItemAnimate.AnimateText = False
    OptionsView.GroupIndent = 64
    OptionsView.GroupMaxRowCount = 5
    OptionsView.IndentHorz = 64
    OptionsView.ItemHeight = 148
    OptionsView.ItemWidth = 148
    TabOrder = 0
    Title.Font.Charset = DEFAULT_CHARSET
    Title.Font.Color = clWhite
    Title.Font.Height = -43
    Title.Font.Name = 'Segoe UI Light'
    Title.Font.Style = []
    Title.IndentVert = 50
    Title.Text = 'Start (press Esc to exit)'
    OnContextPopup = TileControl1ContextPopup
    OnItemCheck = TileControl1ItemCheck
    OnKeyPress = TileControl1KeyPress
    object abiExit: TdxTileControlActionBarItem
      Align = abiaRight
      Caption = 'Exit'
      Position = abipTopBar
      OnClick = abiExitClick
    end
    object abiResizeLarge: TdxTileControlActionBarItem
      Tag = 2
      Caption = 'Large'
      OnClick = abiResizeClick
    end
    object grpWork: TdxTileControlGroup
      Caption.Font.Charset = DEFAULT_CHARSET
      Caption.Font.Color = clWhite
      Caption.Font.Height = -21
      Caption.Font.Name = 'Segoe UI'
      Caption.Font.Style = []
      Caption.Text = 'My Workspace'
      Index = 0
    end
    object tiPeople: TdxTileControlItem
      AnimationInterval = 1000
      GalleryImages = icPeople
      Glyph.ImageIndex = 0
      GroupIndex = 0
      IndexInGroup = 0
      RowCount = 2
      Size = tcisExtraLarge
      Style.GradientBeginColor = 11219793
      Text3.Value = 'People'
    end
    object tiCalendar: TdxTileControlItem
      Glyph.Align = oaBottomLeft
      Glyph.ImageIndex = 1
      Glyph.Mode = ifmStretch
      GroupIndex = 0
      IndexInGroup = 1
      Size = tcisLarge
      Text2.AssignedValues = [avFont]
      Text2.Font.Charset = DEFAULT_CHARSET
      Text2.Font.Color = clDefault
      Text2.Font.Height = -48
      Text2.Font.Name = 'Segoe UI'
      Text2.Font.Style = []
      Text2.IndentHorz = 12
      Text2.Value = '27'
      Text4.IndentHorz = 12
      Text4.Value = 'Day'
    end
    object tiGames: TdxTileControlItem
      Glyph.ImageIndex = 0
      Glyph.Images = ilSmall
      GroupIndex = 0
      IndexInGroup = 2
      Size = tcisSmall
    end
    object tiTravel: TdxTileControlItem
      Enabled = False
      GroupIndex = 0
      IndexInGroup = 3
      Text3.Value = 'Service is offline'
      Text3.WordWrap = True
    end
    object tiFoods: TdxTileControlItem
      AnimationInterval = 1000
      AnimationMode = amScrollDownFade
      GroupIndex = 0
      IndexInGroup = 4
      OptionsAnimate.AnimateText = True
      Size = tcisLarge
      OnActiveFrameChanged = ItemActiveFrameChanged
      object tiFoodsFrame1: TdxTileControlItemFrame
        Glyph.ImageIndex = 1
        Text3.Value = 'Foods & Drink'
      end
      object tiFoodsFrame2: TdxTileControlItemFrame
        ParentStyle = False
        Style.BorderColor = 3355185
        Style.GradientBeginColor = clMaroon
        Text3.IndentHorz = 10
        Text3.IndentVert = 10
        Text3.Value = 'Steps, time, distance: walking can reach health'
        Text3.WordWrap = True
      end
    end
  end
```
