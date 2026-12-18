# Callout Popup, Screen Tips & Hint Styles — DevExpress ExpressEditors (VCL)

`TdxCalloutPopup` (a balloon or flyout panel anchored to a control or a rectangle), rich screen tips for controls
(`TcxHintStyleController` + `TdxScreenTipRepository`), and the simple `TcxHintStyle` hint look.

## When You Need This

- `TdxCalloutPopup`, screen tips, `TcxHintStyle`

## TdxCalloutPopup (unit `dxCalloutPopup`)

A non-visual component that pops up any `TWinControl` (`PopupControl`) in a balloon whose arrow points at a
control or a rectangle. The popup control is usually a hidden panel or group box (`Visible = False`) with child
controls. The unit file is `dxCallOutPopup.pas` (ExpressLibrary). Unit names are case-insensitive.

| Member | Description |
|---|---|
| `PopupControl` | The control to show |
| `Popup(AOwnerControl)` / `Popup(AOwnerControl, AOwnerBounds: TRect)` | Show next to a control, or next to a rectangle given in `AOwnerControl`'s client coordinates (a gallery item, a tile, a grid cell — any part of a control) |
| `Close`, `IsVisible` | Hide / check visibility |
| `Alignment` | Arrow side: `cpaBottomCenter` (default), `cpaTopLeft`, `cpaTopCenter`, `cpaTopRight`, `cpaLeftTop`..., `cpaRightTop`..., `cpaBottomLeft`, `cpaBottomRight` (`TdxCalloutPopupAlignment`) |
| `FlyoutPanel.Active` / `.Align` | Instead of a balloon, slide in a panel along a side of the target rectangle: `fpaTop` (default), `fpaBottom`, `fpaLeft`, `fpaRight` |
| `Rounded` / `RoundRadius`, `Color`, `BorderColor`, `HideCallout`, `AnimationOptions` (`FadeEffect`, `MoveEffect`, `ShowingAnimationTime`, `HidingAnimationTime`), `LookAndFeel` | Look and animation |
| `OnShow` / `OnHide` | `TNotifyEvent`s |

Verified `.dfm`:

```dfm
object dxCalloutPopup1: TdxCalloutPopup
  PopupControl = cxGroupBox1
  Alignment = cpaTopCenter
  Rounded = True
  Left = 304
  Top = 72
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxCalloutPopup;
procedure TMyForm.cxButton1Click(Sender: TObject);
begin
  if not dxCalloutPopup1.IsVisible then
    dxCalloutPopup1.Popup(cxButton1);           // balloon pointing at the button
end;

procedure TMyForm.btnCloseClick(Sender: TObject);   // a button inside cxGroupBox1
begin
  dxCalloutPopup1.Close;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxCalloutPopup.hpp"
#pragma link "dxCalloutPopup"
void __fastcall TMyForm::cxButton1Click(TObject *Sender)
{
  if (!dxCalloutPopup1->IsVisible())
    dxCalloutPopup1->Popup(cxButton1);
}

void __fastcall TMyForm::btnCloseClick(TObject *Sender)
{
  dxCalloutPopup1->Close();
}
```
***

Next to a gallery item: `if TdxGalleryControlAccess(GalleryControl1).ViewInfo.FindItemViewInfo(AItem, AViewInfo) then
dxCalloutPopup1.Popup(GalleryControl1, AViewInfo.Bounds)` (an access class `TdxGalleryControlAccess = class(TdxGalleryControl)`
is needed because `ViewInfo` is protected; `AViewInfo: TdxGalleryItemViewInfo`, same unit).

---

## Screen Tips for Editors (`TcxHintStyleController` + `TdxScreenTipRepository`)

Rich hints (header, description, footer, glyphs) for any control: a `TdxScreenTipRepository` (unit `dxScreenTip`)
holds `TdxScreenTip` items; a `TcxHintStyleController` (`cxHint`) with `HintStyleClassName = 'TdxScreenTipStyle'`
links them to controls through `HintStyle.ScreenTipLinks`. The controls need `ShowHint = True`. Put **both**
`cxHint` and `dxScreenTip` in `uses` (`dxScreenTip` registers the `'TdxScreenTipStyle'` class name). Screen tips of toolbar/Ribbon
items (`TdxBarScreenTipRepository`) are part of ExpressBars — DevExpress Documentation MCP.

| Member | Description |
|---|---|
| `TdxScreenTip.Header` / `Description` / `Footer` | Bands: `Text`, `Glyph`, `PlainText` (default `True`; `False` = the text is RTF) |
| `TdxScreenTip.UseHintAsHeader` | Use the control's `Hint` (for an editor with a validation error: the error text) as the header |
| `TdxScreenTipRepository.HeaderFont` / `DescriptionFont` / `FooterFont` + `AssignedFonts` (`[stbHeader, stbDescription, stbFooter]`) | Fonts of all tips; a font is used only when its band is in `AssignedFonts` |
| `HintStyle.ScreenTipLinks` / `ScreenTipActionLinks` | `< item ScreenTip = <tip> Control = <control> end >`; the action variant maps an `Action` instead of a control |
| `Global` (default `True`) | The controller replaces standard VCL hints application-wide |
| `HintHidePause`, `OnShowHintEx(Sender; var Caption, HintStr: string; var CanShow: Boolean; var HintInfo: THintInfo)` | Display time; veto or change a hint before it is shown (`CanShow := HintInfo.HintStr > ' '` hides empty hints). Containers pass their cell object in `HintInfo.HintData` |

Verified `.dfm`:

```dfm
object dxScreenTipRepository1: TdxScreenTipRepository
  Left = 304
  Top = 128
  object stError: TdxScreenTip
    UseHintAsHeader = True
    Description.Text = 'Fix the value and press Enter.'
  end
end
object cxHintStyleController1: TcxHintStyleController
  HintStyleClassName = 'TdxScreenTipStyle'
  HintStyle.ScreenTipLinks = <
    item
      ScreenTip = stError
      Control = edName
    end>
  HintStyle.ScreenTipActionLinks = <>
  HintHidePause = 10000
  Left = 304
  Top = 184
end
```

Assign the error glyph per kind at run time: `stError.Header.Glyph.Assign(cxEditErrorIcon)` (unit `cxEdit`).

---

## Simple Hint Style (`TcxHintStyle`)

With the default `HintStyleClassName = 'TcxHintStyle'`, `HintStyle` is a `TcxHintStyle` (unit `cxHint`): `Font`,
`CaptionFont` (font of the hint caption — the part of a control's `Hint` before `|`), `Color`, `BorderColor`,
`Rounded`/`RoundRadius`, `CallOutPosition` (`cxbpNone` default, `cxbpAuto`, …), `IconType` (`cxhiNone`,
`cxhiInformation`, `cxhiWarning`, …) / `IconSize` / `Icon`, `Animate` (`cxhaAuto`, `cxhaNone`, …) / `AnimationDelay`,
`Standard`. In code, cast: `TcxHintStyle(cxHintStyleController1.HintStyle).CaptionFont.Style := [fsBold];`.

Verified `.dfm`:

```dfm
object cxHintStyleController1: TcxHintStyleController
  HintStyleClassName = 'TcxHintStyle'
  HintStyle.CaptionFont.Charset = DEFAULT_CHARSET
  HintStyle.CaptionFont.Color = clWindowText
  HintStyle.CaptionFont.Height = -12
  HintStyle.CaptionFont.Name = 'Segoe UI'
  HintStyle.CaptionFont.Style = [fsBold]
  HintStyle.Font.Charset = DEFAULT_CHARSET
  HintStyle.Font.Color = clWindowText
  HintStyle.Font.Height = -12
  HintStyle.Font.Name = 'Segoe UI'
  HintStyle.Font.Style = []
  HintStyle.Rounded = True
  Left = 800
  Top = 120
end
```

`HintStyle.*` lines must match `HintStyleClassName`: `CaptionFont`/`Rounded` exist only on `TcxHintStyle`,
`ScreenTipLinks` only on `TdxScreenTipStyle`. Controller-level members (`Global`, `HintPause`, `HintShortPause`,
`HintHidePause`, `OnShowHintEx`) apply to both.

## Troubleshooting

- **Callout shows nothing**: assign `PopupControl` (a hidden panel/group box with children).
- **`Error reading cxHintStyleController1.HintStyle.CaptionFont...`**: `HintStyleClassName` is `'TdxScreenTipStyle'` —
  that style has no `CaptionFont`; use `TdxScreenTipRepository` fonts instead.
- **Screen tips never show**: add `dxScreenTip` to `uses` and set `ShowHint = True` on the controls.
