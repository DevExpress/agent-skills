# Design Time: Writing the `.dfm` — DevExpress ExpressTileControl (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressTileControl in a `.dfm`

A form holds one `TdxTileControl` (or `TdxTileBar`) block. The IDE writes every group, tile, and action-bar
button as a separate `object` block **directly under the control's block** (not as a `< … >` collection and not nested in each other). Each tile names its group
by position (`GroupIndex`). Only animated frames are nested — inside their tile's block.

### Minimal Form (verified)

The SKILL.md Quick Start as a form: a tile control, one group, two tiles with `Text1` and a shared `OnClick`.

```dfm
object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 400
  ClientWidth = 600
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object dxTileControl1: TdxTileControl
    Left = 0
    Top = 0
    Width = 600
    Height = 400
    TabOrder = 0
    object dxTileControl1Group1: TdxTileControlGroup
      Index = 0
    end
    object tiDevExpress: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 0
      Text1.AssignedValues = []
      Text1.Value = 'Open DevExpress'
      Text2.AssignedValues = []
      Text3.AssignedValues = []
      Text4.AssignedValues = []
      OnClick = TileItemClick
    end
    object tiDocumentation: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 1
      Text1.AssignedValues = []
      Text1.Value = 'Open Documentation'
      Text2.AssignedValues = []
      Text3.AssignedValues = []
      Text4.AssignedValues = []
      OnClick = TileItemClick
    end
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Winapi.Windows, Winapi.ShellAPI, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  dxCustomTileControl, dxTileControl;  // the IDE also adds cxGraphics, cxControls, cxClasses, ...

type
  TForm1 = class(TForm)
    dxTileControl1: TdxTileControl;
    dxTileControl1Group1: TdxTileControlGroup;
    tiDevExpress: TdxTileControlItem;
    tiDocumentation: TdxTileControlItem;
    procedure TileItemClick(Sender: TdxTileControlItem);
  end;
...
procedure TForm1.TileItemClick(Sender: TdxTileControlItem);
begin
  if Sender = tiDocumentation then
    ShellExecute(0, 'open', 'https://docs.devexpress.com', nil, nil, SW_SHOW)
  else
    ShellExecute(0, 'open', 'https://www.devexpress.com', nil, nil, SW_SHOW);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include "dxCustomTileControl.hpp"
#include "dxTileControl.hpp"

class TForm1 : public TForm
{
__published:
  TdxTileControl *dxTileControl1;
  TdxTileControlGroup *dxTileControl1Group1;
  TdxTileControlItem *tiDevExpress;
  TdxTileControlItem *tiDocumentation;
  void __fastcall TileItemClick(TdxTileControlItem *Sender);
  ...
};

// Unit1.cpp
#include <shellapi.h>
#pragma link "dxCustomTileControl"
#pragma link "dxTileControl"
#pragma resource "*.dfm"

void __fastcall TForm1::TileItemClick(TdxTileControlItem *Sender)
{
  if (Sender == tiDocumentation)
    ShellExecute(0, L"open", L"https://docs.devexpress.com", NULL, NULL, SW_SHOW);
  else
    ShellExecute(0, L"open", L"https://www.devexpress.com", NULL, NULL, SW_SHOW);
}
```

***

### Groups, Sizes, Frames, Action Bar, Detail Page (verified)

Group captions, tile sizes/text alignment, a live tile with two frames, an action-bar button, a detail panel,
and vertical group layout (form header as above). Every `object` needs a form field — including
`pnlInbox: TPanel` (`Vcl.ExtCtrls` / `#include <Vcl.ExtCtrls.hpp>`), `abiExit: TdxTileControlActionBarItem`, and
both `TdxTileControlItemFrame`s; handlers: `TileItemClick(Sender: TdxTileControlItem)`,
`abiExitClick(Sender: TdxTileControlActionBarItem)`.

```dfm
  object pnlInbox: TPanel
    Left = 0
    Top = 0
    Width = 300
    Height = 200
    Caption = 'Inbox: 3 unread messages'
    TabOrder = 1
    Visible = False
  end
  object dxTileControl1: TdxTileControl
    Left = 0
    Top = 0
    Width = 720
    Height = 480
    OptionsView.GroupLayout = glVertical
    TabOrder = 0
    object abiExit: TdxTileControlActionBarItem
      Align = abiaRight
      Caption = 'Exit'
      OnClick = abiExitClick
    end
    object grpMail: TdxTileControlGroup
      Caption.Text = 'Mail'
      Index = 0
    end
    object grpMedia: TdxTileControlGroup
      Caption.Text = 'Media'
      Index = 1
    end
    object tiInbox: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 0
      Size = tcisLarge
      DetailOptions.DetailControl = pnlInbox
      DetailOptions.ShowTab = True
      DetailOptions.Caption = 'Inbox'
      Text1.Value = 'Inbox'
      Text1.Align = oaMiddleCenter
      Text1.Font.Height = -21
      Text2.Value = '3 unread'
      Text2.Align = oaBottomLeft
      OnClick = TileItemClick
    end
    object tiCalendar: TdxTileControlItem
      GroupIndex = 0
      IndexInGroup = 1
      Size = tcisSmall
      Text1.Value = 'Cal'
      OnClick = TileItemClick
    end
    object tiPhotos: TdxTileControlItem
      GroupIndex = 1
      IndexInGroup = 0
      AnimationInterval = 2000
      AnimationMode = amFade
      Text1.Value = 'Photos'
      OnClick = TileItemClick
      object tiPhotosdxTileControlItemFrame1: TdxTileControlItemFrame
        Text1.Value = 'Beach'
      end
      object tiPhotosdxTileControlItemFrame2: TdxTileControlItemFrame
        Text1.Value = 'Mountains'
      end
    end
  end
```

Image lists, hot-tracking, gallery tile, styled text, live-tile options (verified): [design-time-dfm-images-and-live-tiles.md](design-time-dfm-images-and-live-tiles.md).
Tile Bar menu whose items drop down sub-tiles, next to a separate tile control (verified):
[tile-bar.md](tile-bar.md#menu-with-sub-items-in-the-dfm-verified).

### ExpressTileControl DFM Rules

1. Under the control's block, write the children in the IDE's order: `TdxTileControlActionBarItem` blocks,
   then `TdxTileControlGroup` blocks (`Index = 0, 1, …`), then tile blocks. `Groups`/`ActionBars.Items` are
   never written as `< item … >` collections; a tile block is never nested in a group block. A tile or group
   block outside the control's block (for example, directly under the form) crashes the form load (verified).
2. A tile joins a group only through `GroupIndex` (the group's position) and `IndexInGroup`. `Group = …` is
   not published. `GroupIndex` is resolved against the groups **already read**: put group blocks first.
   A tile without `GroupIndex`, or written before its group, loads without errors but is hidden.
   A `GroupIndex` past the last group silently moves the tile to the last group.
3. Tile text is a sub-object: `Text1.Value = '…'`, `Text1.Align = oaMiddleCenter`, `Text1.Font.Height = -21`.
   The IDE also writes `TextN.AssignedValues = []` for each block; leaving these lines out loads too. If you
   write it, it must be the **first** `TextN.` line and list the flags of what the block sets
   (`[avFont]` with `TextN.Font.*`, `avColor` with `TextN.Color`, `avTextColor` with `TextN.TextColor`):
   an `AssignedValues` line read after `TextN.Font.*` without `avFont` silently resets the font (verified).
   Image lists are component references (`Images = ilTiles`, `Glyph.Images = ilSmall`,
   `GalleryImages = icPeople`); a list on a data module is `dmData.ilTiles`.
4. `Size` uses `tcis*` (`tcisRegular` is the default and is not written). The largest size,
   `Size = tcisExtraLarge`, **also needs `RowCount = 2`** (the IDE writes both): without it the tile silently
   loads as `tcisLarge` (verified). In a `TdxTileBar` the tile blocks
   are `TdxTileBarItem` with `Size = tbisRegular`/`tbisLarge`; `TdxTileBar` has no published `Align` — the
   edge comes from `OptionsView.Position`.
5. `TdxTileControl.Align` defaults to `alClient`, so the IDE omits it; write `Align = alNone` to size and
   place the control yourself.
6. Animated frames are `object <Tile>dxTileControlItemFrame1: TdxTileControlItemFrame` blocks nested
   **inside their tile's block** (each frame needs a form field too), one frame per state the tile
   alternates between — the tile's own text shows only before the first switch. Detail page:
   `DetailOptions.DetailControl = <Name of a control on the form>`; it is moved into the detail site at
   run time and stays there after the page closes — keep `Visible = False` on that control (as in the
   sample above). Do not re-assign it in code (that makes it return to the form when the page closes).
7. Enum values are unqualified, as the IDE writes them: `OptionsView.GroupLayout = glVertical`
   (code needs `TdxTileControlGroupLayout.glVertical`). Event handlers: tiles
   `(Sender: TdxTileControlItem)`, action-bar buttons `(Sender: TdxTileControlActionBarItem)`, declared in
   the form's published section (before `private`/`public`): a handler under `public` builds but fails at
   load with `Error reading X.OnClick: Invalid property value`.
8. IDE default names look like `dxTileControl1Group1`; rename groups/tiles freely
   (`tiDevExpress`), keeping the field in the form class in sync.

Further lines verified to load — control block: `Align = alLeft`, `AutoSize = True`, `BorderStyle = cxcbsDefault`,
`OptionsView.GroupBlockMaxColumnCount = 1`, `OptionsView.CenterContentHorz = True`, `OptionsView.CenterContentVert = True`,
`OptionsView.GroupLayout = glHorizontal` (the default — the IDE omits it), `OptionsView.FixedIndentHorz = True`, `OptionsView.FixedIndentVert = True`,
`OptionsBehavior.ItemCheckMode = tcicmNone`, `LookAndFeel.NativeStyle = False` + `LookAndFeel.SkinName = ''` (opts
out of an app-wide skin), legacy `OptionsView.ItemSize = 100` (= `ItemWidth` + `ItemHeight`); control events
`OnItemActivateDetail`/`OnItemDeactivateDetail`/`OnItemDeactivatingDetail`/`OnItemFocusChange = <handler>`; tile block:
`Tag = 7`, `Style.GradientEndColor = clNone`, solid background `Style.GradientBeginColor = clYellow` +
`Style.GradientEndColor = clYellow`, `Style.BorderColor = clBlue`, `Style.Font.Name = 'Arial'`,
`Style.Font.Color = clBlack` (tile text is white by default — set a dark color on a light background); `TdxTileBar` block: `FocusedItem = <TdxTileBarItem name>`. A
left-docked auto-sized list: [layout-and-behavior.md](layout-and-behavior.md#group-layout-blocks-rows-and-columns).

### ExpressTileControl Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| Control is empty, no error | Tile blocks before the group blocks, or no `GroupIndex` line | Move group blocks above tiles; add `GroupIndex`/`IndexInGroup` |
| `tcisExtraLarge` tile shows as large (one row), no error | `Size = tcisExtraLarge` without `RowCount = 2` | Add `RowCount = 2` |
| Tile shows in the last group, no error | `GroupIndex` ≥ number of groups | Use the 0-based position of an existing group |
| Text-block font/color from the `.dfm` ignored, no error | `TextN.AssignedValues = […]` written after `TextN.Font.*`/`Color` lines, without the matching flag | Put `AssignedValues` first with `avFont`/`avColor`/`avTextColor`, or omit it |
| `Error reading dxTileControl1.Groups: Property is read-only.` | Groups written as `Groups = < item … end>` | One `object …: TdxTileControlGroup` block per group |
| `Error reading dxTileControl1.ActionBars.Items: Access violation at address 00000000 …` | Action-bar buttons written as a `< item … >` collection | One `object …: TdxTileControlActionBarItem` block per button under the control |
| `Error reading tiDevExpress.Group: Property Group does not exist.` | `Group = dxTileControl1Group1` (public only) | `GroupIndex = <n>` |
| `Error reading tiDevExpress.Text1: Invalid property value.` | `Text1 = '…'` | `Text1.Value = '…'` |
| `Error reading tiDevExpress.Size: Invalid property value.` | Tile Bar size (`tbisLarge`) on a `TdxTileControlItem` | `tcisSmall`/`tcisRegular`/`tcisLarge`/`tcisExtraLarge` |
| `Error reading dxTileBar1.Align: Property Align does not exist.` | `Align` written for a `TdxTileBar` | Remove it; set `OptionsView.Position` |
| `Access violation … Read of address 00000008` | Tile block nested inside a group block or outside the control's block, or `TdxTileControlItem` blocks in a `TdxTileBar` | Tiles directly under the control; `TdxTileBarItem` in a Tile Bar |
| `Access violation … Read of address 00000404` | Group block outside the control's block | Move it under the control, before the tiles |
| `Access violation … Read of address 00000010` | `TdxTileControlItemFrame` block outside a tile's block | Nest the frame block inside its tile's block |
| `Class TdxTileControlItemFrame not found` (or `TdxTileControlGroup`, `TdxTileControlActionBarItem`) | No published field of that class in the form — these classes are not registered, so every frame, group, tile and action-bar block needs its field | Declare `<Name>: <Class>;` in the form class (`__published:` in C++) for each block |
