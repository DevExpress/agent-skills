# Design Time: Writing the `.dfm` — DevExpress Icon Library (VCL)

An agent cannot use the Form Designer or the Image Picker, so "add icons at design time" means editing text: the
image list and glyph blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for icons. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## Icons in a `.dfm`

### What the IDE Stores

A `TcxImageList` with Icon Library images (written by the Image Picker or by `icons-to-dfm.ps1`):

```dfm
  object ilIcons: TcxImageList
    SourceDPI = 96
    FormatVersion = 1
    Left = 24
    Top = 24
    ImageInfo = <
      item
        ImageClass = 'TdxSmartImage'
        Image.Data = {
          3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574
          ...}
      end
      item
        ImageClass = 'TdxSmartImage'
        Image.Data = {
          ...}
      end>
  end
```

- `Image.Data` is the **raw bytes of the `.svg` file** as hex (`3C3F786D6C` = `<?xml`), 32 bytes per line. A PNG item
  has `ImageClass = 'TdxPNGImage'` and the raw `.png` bytes.
- `Height = N` / `Width = N` lines follow `SourceDPI` when the list is not 16×16.
- The item order is the image index (first item = 0).
- A list saved by older versions may hold a single `Bitmap = { ... }` blob instead of `ImageInfo` — do not add
  `ImageInfo` items to such a list; create a new list.

A `TdxSmartGlyph` property stores one image directly on its component (here a Ribbon's application button):

```dfm
  object dxRibbon1: TdxRibbon
    ApplicationButton.Glyph.SourceDPI = 96
    ApplicationButton.Glyph.Data = {
      3C3F786D6C...}
    ...
```

With `-GlyphSize 16` the script also writes `<Prop>.SourceHeight = 16` and `<Prop>.SourceWidth = 16` between
`SourceDPI` and `Data` (the IDE's order).

### icons-to-dfm.ps1

The general rule below ("never hand-write binary data") still holds: **the script** writes the hex, byte-exact with
the IDE; you write only the plain property lines that refer to it (`ImageOptions.Images = ilIcons`,
`LargeImageIndex = 0`, ...). Never read, copy, or edit `Image.Data`/`Glyph.Data` blocks yourself.

| Call | Result |
|---|---|
| `-Dfm F.dfm -ImageList ilIcons -Path "a.svg,b.svg"` | No `ilIcons` in the form: inserts a new 16×16 `TcxImageList` before the root `end`. `ilIcons` exists: appends the images to its `ImageInfo` (existing indexes stay). Prints `<index>  <file>` for each added file |
| `... -ImageList ilLarge -Size 32 -Path "..._32x32.png"` | New 32×32 list (for PNG `LargeImages`) |
| `-Dfm F.dfm -Glyph btnSave.OptionsImage.Glyph -GlyphSize 16 -Path a.svg` | Sets that `TdxSmartGlyph` property of `object btnSave`, replacing any previous value |
| `-Items -OutFile items.txt -Path ...` | Writes only `item ... end` entries (for a list in a frame or inherited form you merge by hand) |

`-Path` is one quoted, comma-separated string of full paths (from `find-icon.ps1`). Accepted files: `.svg`, `.png`,
and a developer's own `.bmp`/`.jpg`/`.jpeg`/`.gif` pictures — stored as is, no conversion (verified for `-Glyph` and
`-ImageList`). `.dfm` encoding and line breaks
are preserved. Binary `.dfm` files are refused (convert them to text first). After creating a list, add the field
to the form class yourself — the script does not touch `.pas`/`.h`.

### A Ribbon with Icons (verified)

Rebuilt from exactly this text plus the script calls below; Win32 and Win64 builds and
`scripts/check-form-load.ps1` all `PASS` (RAD Studio 13, DevExpress v26.1); a screenshot confirmed every icon. The `{ ... }` blocks are what `icons-to-dfm.ps1` wrote — the
rest is hand-written. One 16×16 SVG list serves large buttons (drawn at 32×32), small buttons, the QAT, and an
action; the application button and the File group have their own glyphs.

```dfm
object frmMain: TfrmMain
  Left = 0
  Top = 0
  Caption = 'Icon Library Test'
  ClientHeight = 360
  ClientWidth = 720
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object dxRibbon1: TdxRibbon
    ApplicationButton.Glyph.SourceDPI = 96
    ApplicationButton.Glyph.Data = { ... }
    Left = 0
    Top = 0
    Width = 720
    Height = 160
    BarManager = dxBarManager1
    Style = rsOffice365
    SupportNonClientDrawing = True
    QuickAccessToolbar.Toolbar = barQAT
    object dxRibbon1Tab1: TdxRibbonTab
      Active = True
      Caption = 'Home'
      Index = 0
      Groups = <
        item
          ToolbarName = 'barFile'
        end
        item
          ToolbarName = 'barClipboard'
        end>
    end
  end
  object btnFind: TcxButton
    Left = 24
    Top = 200
    Width = 120
    Height = 32
    Caption = 'Find'
    OptionsImage.ImageIndex = 5
    OptionsImage.Images = ilIcons
    TabOrder = 1
  end
  object btnRefresh: TcxButton
    OptionsImage.Glyph.SourceDPI = 96
    OptionsImage.Glyph.SourceHeight = 16
    OptionsImage.Glyph.SourceWidth = 16
    OptionsImage.Glyph.Data = { ... }
    Left = 160
    Top = 200
    Width = 120
    Height = 32
    Caption = 'Refresh'
    TabOrder = 2
  end
  object ActionList1: TActionList
    Images = ilIcons
    Left = 560
    Top = 200
    object actFind: TAction
      Caption = 'Find'
      ImageIndex = 5
      OnExecute = actFindExecute
    end
  end
  object dxBarManager1: TdxBarManager
    Left = 400
    Top = 200
    ImageOptions.Images = ilIcons
    PopupMenuLinks = <>
    object barFile: TdxBar
      Glyph.SourceDPI = 96
      Glyph.Data = { ... }
      Caption = 'File'
      Visible = True
      ItemLinks = <
        item
          Visible = True
          ItemName = 'btnNew'
        end
        item
          Visible = True
          ItemName = 'btnOpen'
        end
        item
          Visible = True
          ItemName = 'btnSave'
        end>
    end
    object barClipboard: TdxBar
      Caption = 'Clipboard'
      Visible = True
      ItemLinks = <
        item
          Visible = True
          ItemName = 'btnCut'
        end
        item
          Visible = True
          ItemName = 'btnFindAction'
        end>
    end
    object barQAT: TdxBar
      Caption = 'Quick Access Toolbar'
      Visible = True
      ItemLinks = <
        item
          Visible = True
          ItemName = 'btnSave'
        end
        item
          Visible = True
          ItemName = 'btnUndo'
        end>
    end
    object btnNew: TdxBarLargeButton
      Caption = 'New'
      Category = 0
      LargeImageIndex = 0
    end
    object btnOpen: TdxBarLargeButton
      Caption = 'Open'
      Category = 0
      LargeImageIndex = 1
    end
    object btnSave: TdxBarLargeButton
      Caption = 'Save'
      Category = 0
      LargeImageIndex = 2
    end
    object btnCut: TdxBarButton
      Caption = 'Cut'
      Category = 0
      ImageIndex = 3
    end
    object btnUndo: TdxBarButton
      Caption = 'Undo'
      Category = 0
      ImageIndex = 4
    end
    object btnFindAction: TdxBarLargeButton
      Action = actFind
      Category = 0
    end
  end
  object ilIcons: TcxImageList
    SourceDPI = 96
    FormatVersion = 1
    Left = 24
    Top = 24
    ImageInfo = < ... >
  end
end
```

Script calls that produced the binary blocks (`$L` = the `Icon Library` folder):

```powershell
icons-to-dfm.ps1 -Dfm Main.dfm -ImageList ilIcons -Path "$L\SVG Images\Actions\New.svg,$L\SVG Images\Actions\Open.svg,$L\SVG Images\Save\Save.svg,$L\SVG Images\Edit\Cut.svg,$L\SVG Images\History\Undo.svg,$L\SVG Images\Find\Find.svg"
icons-to-dfm.ps1 -Dfm Main.dfm -Glyph dxRibbon1.ApplicationButton.Glyph -Path "$L\DevAV\Actions\About.svg"
icons-to-dfm.ps1 -Dfm Main.dfm -Glyph barFile.Glyph -Path "$L\SVG Images\Actions\New.svg"
icons-to-dfm.ps1 -Dfm Main.dfm -Glyph btnRefresh.OptionsImage.Glyph -GlyphSize 16 -Path "$L\SVG Images\Actions\Refresh.svg"
```

The form class (`TdxRibbonForm`, `DisableAero := True` in `FormCreate` — public, never in the `.dfm`) is in
[examples/quickstart.pas](../examples/quickstart.pas) / [examples/quickstart.cpp](../examples/quickstart.cpp).

### Rules for Icon Blocks

- `ImageOptions.Images`, `OptionsImage.Images`, `Images` (action list) refer to the list by **name**; the list may
  appear later in the file. A list on a data module is written `dmImages.ilIcons` (the data module must be created
  before the form — earlier in the `.dpr`'s `Application.CreateForm` calls).
- `TdxBarLargeButton`: write `LargeImageIndex` only — it also sets `ImageIndex` while loading (`SyncImageIndex`,
  default `True`), so the item has its icon when shown small (QAT, collapsed group). Write `ImageIndex` too only
  when the small icon must differ — then put `SyncImageIndex = False` before it.
- `TdxBarButton`: `ImageIndex`. An item with `Action = actX` takes the action's `ImageIndex` from the
  `TActionList.Images` list — give the action list the **same** list as the bar manager.
- A glyph property overrides the image list for that item (`Glyph`, `LargeGlyph`).
- Inherited forms and frames: the list block may sit in the ancestor `.dfm`; append there, not in the descendant.

### Form-Load Errors Specific to Icons

| Error when the form loads | Cause | Fix |
|---|---|---|
| `Error reading ilIcons.ImageInfo: Unsupported image format.` (verified) | An `Image.Data` block is not a valid image (hand edit, truncated copy, wrong `ImageClass`) | Delete that item (or the list) and rerun the script |
| `Error reading ilIcons.SourceDPI: Property SourceDPI does not exist.` (verified) | The block is declared as a standard `TImageList` (in the `.dfm` or the form class) | Declare `TcxImageList` in both |
| `Class TcxImageList not found` | Unit missing from the form unit's `uses` / not linked | Add `cxGraphics`, `cxImageList` (`#pragma link` in C++) |
| Icon index points at the wrong picture | Items were inserted instead of appended, or a list was recreated | Re-check indexes against the script's printed map |
