# Alert Windows (TdxAlertWindowManager) — DevExpress ExpressEditors (VCL)

Pop-up notification windows ("toast" alerts) near the taskbar. Modal dialogs → [dialogs-and-alerts.md](dialogs-and-alerts.md).

## When You Need This

- `TdxAlertWindowManager`

## TdxAlertWindowManager (unit `dxAlertWindow`)

Declare the manager on the form (in the `.dfm` or code); each `Show` call creates a `TdxAlertWindow` initialized
from the manager's `Options*` settings (later changes to the manager do not affect windows already shown).

**Manager members**

| Member | Description |
|---|---|
| `Show(ACaption, AText, AImageIndex = -1): TdxAlertWindow` | Shows a window (caption/text support BBCode); the only `Show` overload |
| `Count`, `Items[I]` (default property: `awm[I]`), `IndexOf(AWindow)`, `Close(AWindow)`, `HotWindow` | Windows currently shown or queued |
| `WindowPosition` | `awpAuto` (default; next to the taskbar), `awpTopLeft`, `awpTopRight`, `awpBottomLeft`, `awpBottomRight` |
| `WindowMaxCount` (default 0 = unlimited) | Max windows on screen; extra ones queue |
| `LookAndFeel` | Skin/look of the windows |

**Options** (all also on each `TdxAlertWindow`)

| Option | Values / default |
|---|---|
| `OptionsAnimate.ShowingAnimation` / `HidingAnimation` | `awaNone`, `awaSlide`, `awaFade` (default for both), `awaMove` |
| `OptionsAnimate.ShowingAnimationDirection` / `HidingAnimationDirection` | `awmdAuto` (default), `awmdLeft`, `awmdRight`, `awmdUp`, `awmdDown` (slide/move) |
| `OptionsAnimate.ShowingAnimationTime` (100) / `HidingAnimationTime` (1000) | Milliseconds |
| `OptionsAnimate.AlphaBlendValue` (190), `HotTrack` (`True`), `HotTrackAlphaBlendValue` (250), `HotTrackFadeInTime`/`FadeOutTime`, `CollapseEmptySlots` | Transparency, opaque-on-hover effect, closing gaps between windows |
| `OptionsBehavior.DisplayTime` (7000 ms), `CloseOnRightClick` (`True`), `ScreenSnap` (`True`), `ScreenSnapBuffer` (20) | Auto-close delay (pinned windows stay), dragging behavior |
| `OptionsCaptionButtons.CaptionButtons` | Set of `awcbDropdown`, `awcbPin`, `awcbClose` (default: all); `PopupMenu` for the drop-down button |
| `OptionsButtons.Buttons` (collection: `ImageIndex`, `Hint`, `Enabled`, `Visible`), `.Images`, `.Width`/`.Height` (24) | Custom buttons at the bottom |
| `OptionsMessage.Caption` / `.Text` | `Font`, `AlignHorz` (`TAlignment`), `AlignVert` (`vaTop` default, `vaCenter`, `vaBottom`) |
| `OptionsMessage.Images` | Image list for `Show(..., AImageIndex)` |
| `OptionsNavigationPanel.Visibility` | `awnpvAuto` (default; when a window holds several messages), `awnpvAlways`, `awnpvNever`; `DisplayMask`, `Font`, `Width` |
| `OptionsSize.Width` (200) / `Height` (100), `MinWidth`/`MinHeight`, `MaxWidth`/`MaxHeight` (0 = none), `AutoWidth`/`AutoHeight` (`False`), `AutoSizeAdjustment` | Window size; `AutoHeight` fits the text |

**Events** (`Sender` is the manager)

| Event | Parameters after `Sender: TObject;` |
|---|---|
| `OnClick`, `OnBeforeShow`, `OnShow`, `OnInitialize`, `OnClose`, `OnHide`, `OnMouseEnter`, `OnMouseLeave`, `OnDragEnd`, `OnDragMove` | `AAlertWindow: TdxAlertWindow` |
| `OnButtonClick` | `AAlertWindow: TdxAlertWindow; AButtonIndex: Integer` |
| `OnCaptionButtonClick` | `AAlertWindow: TdxAlertWindow; AButton: TdxAlertWindowCaptionButton; var AHandled: Boolean` |
| `OnMouseDown` / `OnMouseUp` | `AAlertWindow: TdxAlertWindow; AButton: TMouseButton; AShift: TShiftState; X, Y: Integer` |
| `OnMouseMove` | `AAlertWindow: TdxAlertWindow; AShift: TShiftState; X, Y: Integer` |
| `OnHyperlinkClick` | `const AURI: string; var AHandled: Boolean` (BBCode `[URL]` in the text) |
| `OnDragBegin` / `OnMeasureMessageText` | `AAlertWindow; var AAllow: Boolean` / `AAlertWindow; var AWidth, AHeight: Integer` |
| `OnCustomDrawBackground`, `OnCustomDrawMessageText`, … | `AAlertWindow; ACanvas: TcxCanvas; AViewInfo: <element view info>; var ADone: Boolean` |

**`TdxAlertWindow`**: `Pinned` (read/write), `Close`, `Tag` (store your record ID), `Cursor`, `MessageList`
(`Add(ACaption, AText, AImageIndex)`, `Items[I]`: `Caption`, `Text`, `ImageIndex`), `CurrentMessageIndex`,
`OptionsMessage` (per-window copy, change it in handlers), `RestartDisplayTimer`, and `HitTest`: set
`HitTest.HitPoint := Point(X, Y)` (window coordinates), then read `HitAtMessageText`, `HitAtMessageCaptionText`,
`HitAtMessageImage`, `HitAtButton`, `HitAtCaptionButtonClose`/`Pin`/`Dropdown`, `HitAtBackground`.

Verified `.dfm`:

```dfm
object dxAlertWindowManager1: TdxAlertWindowManager
  LookAndFeel.NativeStyle = False
  OptionsAnimate.ShowingAnimation = awaSlide
  OptionsAnimate.ShowingAnimationDirection = awmdLeft
  OptionsAnimate.ShowingAnimationTime = 1000
  OptionsBehavior.DisplayTime = 15000
  OptionsButtons.Buttons = <>
  OptionsCaptionButtons.CaptionButtons = [awcbPin, awcbClose]
  OptionsMessage.Caption.Font.Charset = DEFAULT_CHARSET
  OptionsMessage.Caption.Font.Color = clWindowText
  OptionsMessage.Caption.Font.Height = -12
  OptionsMessage.Caption.Font.Name = 'Segoe UI'
  OptionsMessage.Caption.Font.Style = [fsBold]
  OptionsMessage.Images = ilAlert
  OptionsMessage.Text.Font.Charset = DEFAULT_CHARSET
  OptionsMessage.Text.Font.Color = clWindowText
  OptionsMessage.Text.Font.Height = -12
  OptionsMessage.Text.Font.Name = 'Segoe UI'
  OptionsMessage.Text.Font.Style = []
  OptionsNavigationPanel.Visibility = awnpvNever
  OptionsSize.AutoHeight = True
  OptionsSize.MinHeight = 70
  OptionsSize.Height = 70
  OptionsSize.Width = 250
  WindowPosition = awpBottomRight
  WindowMaxCount = 3
  OnClick = dxAlertWindowManager1Click
  OnMouseLeave = dxAlertWindowManager1MouseLeave
  OnMouseMove = dxAlertWindowManager1MouseMove
  Left = 304
  Top = 64
end
```

Show a notification, remember which record it belongs to, and make the message text act like a link (hand cursor +
underline on hover):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxAlertWindow;

procedure TMyForm.NotifyNewMail(const AFrom, ASubject: string; AMailID: Integer);
begin
  dxAlertWindowManager1.Show(AFrom, ASubject, 0).Tag := AMailID;
end;

procedure TMyForm.dxAlertWindowManager1Click(Sender: TObject; AAlertWindow: TdxAlertWindow);
begin
  FocusMail(AAlertWindow.Tag);
  AAlertWindow.Close;
end;

procedure TMyForm.dxAlertWindowManager1MouseMove(Sender: TObject; AAlertWindow: TdxAlertWindow;
  AShift: TShiftState; X, Y: Integer);
var
  AFontStyles: TFontStyles;
begin
  AAlertWindow.HitTest.HitPoint := Point(X, Y);
  AFontStyles := AAlertWindow.OptionsMessage.Text.Font.Style;
  if AAlertWindow.HitTest.HitAtMessageText then
  begin
    AAlertWindow.Cursor := crHandPoint;
    Include(AFontStyles, fsUnderline);
  end
  else
  begin
    AAlertWindow.Cursor := crDefault;
    Exclude(AFontStyles, fsUnderline);
  end;
  AAlertWindow.OptionsMessage.Text.Font.Style := AFontStyles;
end;

procedure TMyForm.dxAlertWindowManager1MouseLeave(Sender: TObject; AAlertWindow: TdxAlertWindow);
begin
  AAlertWindow.OptionsMessage.Text.Font.Style := AAlertWindow.OptionsMessage.Text.Font.Style - [fsUnderline];
  AAlertWindow.Cursor := crDefault;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxAlertWindow.hpp"
#pragma link "dxAlertWindow"

void TMyForm::NotifyNewMail(const UnicodeString AFrom, const UnicodeString ASubject, int AMailID)
{
  dxAlertWindowManager1->Show(AFrom, ASubject, 0)->Tag = AMailID;
}

void __fastcall TMyForm::dxAlertWindowManager1Click(TObject *Sender, TdxAlertWindow *AAlertWindow)
{
  FocusMail(AAlertWindow->Tag);
  AAlertWindow->Close();
}

void __fastcall TMyForm::dxAlertWindowManager1MouseMove(TObject *Sender, TdxAlertWindow *AAlertWindow,
  TShiftState AShift, int X, int Y)
{
  AAlertWindow->HitTest->HitPoint = Point(X, Y);
  TFontStyles AFontStyles = AAlertWindow->OptionsMessage->Text->Font->Style;
  if (AAlertWindow->HitTest->HitAtMessageText)
  {
    AAlertWindow->Cursor = crHandPoint;
    AFontStyles << fsUnderline;
  }
  else
  {
    AAlertWindow->Cursor = crDefault;
    AFontStyles >> fsUnderline;
  }
  AAlertWindow->OptionsMessage->Text->Font->Style = AFontStyles;
}

void __fastcall TMyForm::dxAlertWindowManager1MouseLeave(TObject *Sender, TdxAlertWindow *AAlertWindow)
{
  AAlertWindow->OptionsMessage->Text->Font->Style = AAlertWindow->OptionsMessage->Text->Font->Style >> fsUnderline;
  AAlertWindow->Cursor = crDefault;
}
```
***

To react only to clicks on the message text (not the whole window), handle `OnMouseDown` instead of `OnClick` and
check `AButton = mbLeft` and `HitTest.HitAtMessageText` the same way. Pin all open windows:
`for I := 0 to dxAlertWindowManager1.Count - 1 do dxAlertWindowManager1[I].Pinned := True;`. Per-message photos:
add each picture to the `OptionsMessage.Images` list at run time and pass its index to `Show`.

## Troubleshooting

- **Alert window settings changed in code have no effect**: they apply to windows shown afterwards; change an open
  window through its own `TdxAlertWindow.Options*` (e.g. in `OnBeforeShow`).
- **Window closes although the user is reading it**: raise `OptionsBehavior.DisplayTime`, or set `Pinned := True`.
- **`HitAtMessageText` is always `False`**: assign `HitTest.HitPoint := Point(X, Y)` first (window coordinates from the mouse event).
