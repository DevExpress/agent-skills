# Group Box, Panel & Splitter — DevExpress ExpressEditors (VCL)

Container and layout helpers: `TcxGroupBox` (captioned frame or flat panel), `TdxPanel` (lightweight framed panel
with draggable borders), `TcxSplitter`. All take the skin. `TdxCheckGroupBox` (group box with a check box) →
[check-radio-and-toggle.md](check-radio-and-toggle.md).

## When You Need This

- `TcxGroupBox`, `TdxPanel`, `TcxSplitter`

## TcxGroupBox (unit `cxGroupBox`)

| Member | Description |
|---|---|
| `Caption` | Frame caption (ignored as a frame title when `PanelStyle.Active = True`) |
| `Alignment` | Caption position (`TcxCaptionAlignment`): `alTopLeft` (default), `alTopCenter`, `alTopRight`, `alBottomLeft`, `alBottomCenter`, `alBottomRight`, `alLeftTop`, `alLeftCenter`, `alLeftBottom`, `alRightTop`, `alRightCenter`, `alRightBottom`, `alCenterCenter` |
| `PanelStyle.Active` | `True` = flat panel look (no caption frame) — use it as a `TPanel` replacement; also `PanelStyle.BorderWidth`, `.CaptionIndent` (2), `.WordWrap` |
| `Style.BorderStyle` | `ebsNone` removes the border; other `TcxEditBorderStyle` values: `ebsSingle`, `ebsThick`, `ebsFlat`, `ebs3D`, `ebsUltraFlat`, `ebsOffice11` |
| `Style.Color` + `ParentBackground = False` / `ParentColor = False` | Fixed background color (see the skin note below) |
| `Style.Font`, `Style.TextColor`, `Style.LookAndFeel`, `Style.StyleController` | Caption font/color, per-control look & feel, shared style |
| `Transparent` | Show the parent's background |
| `OnCustomDraw`, `OnCustomDrawCaption`, `OnCustomDrawContentBackground` | Owner draw |

Captioned frame and borderless panel in the `.dfm` (verified):

```dfm
object gbDetails: TcxGroupBox
  Left = 8
  Top = 8
  Alignment = alTopCenter
  Caption = 'Details'
  TabOrder = 0
  Height = 120
  Width = 280
end
object gbButtons: TcxGroupBox
  Left = 0
  Top = 580
  Align = alBottom
  PanelStyle.Active = True
  Style.BorderStyle = ebsNone
  TabOrder = 1
  Transparent = True
  Height = 120
  Width = 1000
end
```

**Fixed color under a skin.** A skin paints the group box and ignores `Style.Color`. To force a plain color on one
group box (a dark header strip, for example), switch only that control to the native look & feel —
`Style.LookAndFeel.NativeStyle = True` has priority over the skin for that control, and native panel painting uses
`Style.Color`. Child labels on it need `Style.TextColor` (see [labels.md](labels.md)) (verified):

```dfm
object gbTop: TcxGroupBox
  Left = 0
  Top = 0
  Align = alTop
  PanelStyle.Active = True
  ParentBackground = False
  ParentColor = False
  Style.BorderStyle = ebsNone
  Style.Color = 4144959
  Style.LookAndFeel.NativeStyle = True
  TabOrder = 0
  Height = 32
  Width = 1000
end
```

Code: `gbTop.Style.LookAndFeel.NativeStyle := True; gbTop.Style.Color := $3F3F3F;` (`Style.Color` stores the
`TColor` as a decimal number in the `.dfm`: `$3F3F3F` = `4144959`).

---

## TdxPanel (unit `dxPanel`)

General-purpose panel — the DevExpress `TPanel` counterpart. No caption; a thin frame whose borders can be hidden or
made draggable (resizable areas without a splitter). Container members: `Align`, `Color`/`ParentColor`
(`clDefault` = look & feel color), `ParentBackground`, `AutoSize`, `LookAndFeel`, `TabStop`.

| Member | Description |
|---|---|
| `Frame.Visible` (default `True`) | `False` hides the whole frame (borderless panel) |
| `Frame.Borders` (default all) | Visible borders: set of `bLeft`, `bTop`, `bRight`, `bBottom` (`[]` = none; `TcxBorders`, unit `cxGraphics`) |
| `Frame.Color` (`clDefault`), `Frame.Thickness` (1), `Frame.DrawInNonClientArea` (`True`) | Border look |
| `Frame.Drag.Enabled` (default `False`) | Let the user resize the panel by dragging a border |
| `Frame.Drag.AutoDetectBorders` (`True`) / `Frame.Drag.Borders` | Draggable borders from `Align` (`alLeft` → right border, `alTop` → bottom, `alRight` → left, `alBottom` → top, `alClient` → none) / extra draggable borders |
| `OnDragBorder(ASender: TdxFramedControl; ABorder: TcxBorder; var ADone: Boolean)` | Border drag notification (`TdxFramedControl` is in unit `dxFramedControl` — add it to `uses` for the handler) |

Verified `.dfm`:

```dfm
object pnlNavigation: TdxPanel
  Left = 0
  Top = 32
  Width = 300
  Height = 668
  Align = alLeft
  Frame.Borders = [bRight]
  Frame.Drag.Enabled = True
  TabOrder = 1
end
object pnlContent: TdxPanel
  Left = 300
  Top = 32
  Width = 700
  Height = 668
  Align = alClient
  Frame.Visible = False
  TabOrder = 2
end
```

Code: `pnlContent.Frame.Visible := False;` / `pnlNavigation.Frame.Borders := [bRight];` (uses `dxPanel`, `cxGraphics`).
`BorderStyle` is not published — use `Frame`.

---

## TcxSplitter (unit `cxSplitter`)

Place the splitter after an aligned control; with default settings it binds to the previously aligned control.
Otherwise set `Control` (the control it resizes) and `AlignSplitter`.

| Member | Description |
|---|---|
| `Control` | The resized control (must be aligned on the same side) |
| `AlignSplitter` | `salLeft` (default), `salRight`, `salTop`, `salBottom` — the splitter's own alignment |
| `MinSize` (default 30) | Smallest size of `Control` while dragging |
| `AutoSnap` (default `False`) | `True`: dragging below `MinSize` collapses `Control` to 0 (closes it); `False`: the size stops at `MinSize` |
| `ResizeUpdate` (default `False`) | `True` resizes `Control` live while dragging; `False` draws a drag line and resizes on release |
| `InvertDirection` | Collapse/expand toward the opposite side |
| `HotZoneClassName` (`.dfm`) / `HotZoneStyleClass` (code) | Click-to-collapse button on the splitter: `'TcxMediaPlayer8Style'`, `'TcxMediaPlayer9Style'`, `'TcxXPTaskBarStyle'`, `'TcxSimpleStyle'`; no line / `nil` = no hot zone. `HotZone` holds that style's settings |
| `AllowHotZoneDrag` (`True`), `PositionAfterOpen` (30), `DragThreshold` (3), `NativeBackground` (`True`) | Hot-zone dragging, size restored by `OpenSplitter`, drag start distance, background |
| `State` (`ssOpened`/`ssClosed`), `OpenSplitter`, `CloseSplitter` | Collapse state |
| `OnCanResize(Sender: TObject; var NewSize: Integer; var Accept: Boolean)` | Veto or correct a resize — `Accept := False` makes a **fixed (non-draggable) splitter** |
| `OnMoved`, `OnBeforeOpen`/`OnAfterOpen`, `OnBeforeClose(Sender; var AllowClose: Boolean)`/`OnAfterClose` | Notifications |

Verified `.dfm`:

```dfm
object splLeft: TcxSplitter
  Left = 300
  Top = 32
  Width = 8
  Height = 668
  HotZoneClassName = 'TcxMediaPlayer8Style'
  AlignSplitter = salLeft
  AutoSnap = True
  MinSize = 150
  ResizeUpdate = True
  Control = pnlLeft
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxSplitter;
cxSplitter1.Control := pnlLeft;            // pnlLeft.Align = alLeft
cxSplitter1.AlignSplitter := salLeft;
cxSplitter1.HotZoneStyleClass := nil;      // no collapse button
cxSplitter1.OnCanResize := cxSplitter1CanResize;

procedure TMyForm.cxSplitter1CanResize(Sender: TObject; var NewSize: Integer; var Accept: Boolean);
begin
  Accept := False;                         // the splitter cannot be dragged
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxSplitter.hpp"
#pragma link "cxSplitter"
cxSplitter1->Control = pnlLeft;
cxSplitter1->AlignSplitter = salLeft;
cxSplitter1->HotZoneStyleClass = NULL;
cxSplitter1->OnCanResize = cxSplitter1CanResize;

void __fastcall TMyForm::cxSplitter1CanResize(TObject *Sender, int &NewSize, bool &Accept)
{
  Accept = false;
}
```
***

Custom hot-zone styles → DevExpress Documentation MCP.

## Troubleshooting

- **Group box ignores `Style.Color`**: a skin paints it — add `Style.LookAndFeel.NativeStyle = True` (plus
  `ParentBackground = False`) on that group box.
- **`Error reading ...BorderStyle`** on `TdxPanel`: the property is not published — use `Frame.Visible`/`Frame.Borders`.
- **Splitter resizes the wrong control**: set `Control` and `AlignSplitter` explicitly; the control must be aligned
  on the same side as the splitter.
- **Splitter collapses the panel unexpectedly**: `AutoSnap = True` — set it to `False` to stop at `MinSize`.
