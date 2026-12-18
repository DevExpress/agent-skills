# Track Bars & Progress Bar — DevExpress ExpressEditors (VCL)

`TcxTrackBar`, `TdxZoomTrackBar`, `TdxRangeTrackBar` (sliders) and `TcxProgressBar`. Calc/time/rating/wheel editors
→ [numeric-and-value-editors.md](numeric-and-value-editors.md).

## When You Need This

- `TcxTrackBar`, `TdxZoomTrackBar`, `TdxRangeTrackBar`, `TcxProgressBar`

## TcxTrackBar (unit `cxTrackBar`)

Track bar with one slider; the current thumb position is `Position`.

| Member | On | Description |
|---|---|---|
| `Position` | editor | Current thumb position (also drives `EditValue`) |
| `Properties.Min` / `Max` / `Frequency` / `Orientation` | `TcxCustomTrackBarProperties` | Range, tick frequency, orientation |
| `Properties.SelectionStart` / `SelectionEnd`, `ShowTicks`, `ShowPositionHint` | `TcxCustomTrackBarProperties` | Highlighted selection, ticks, position hint |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxTrackBar;
FTrack := TcxTrackBar.Create(Self);
FTrack.Parent := Self;
FTrack.Position := 50;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxTrackBar.hpp"
#pragma link "cxTrackBar"
FTrack = new TcxTrackBar(this);
FTrack->Parent = this;
FTrack->Position = 50;
```
***

### Track bar options (shared by `TcxTrackBar`, `TdxRangeTrackBar`, `TdxZoomTrackBar`)

All enums are in `cxTrackBar`.

| `Properties.*` | Values / default |
|---|---|
| `Orientation` | `tboHorizontal` (default), `tboVertical` — swap `Width`/`Height` when you switch it |
| `Frequency` | Tick interval |
| `LineSize` / `PageSize` | Step for arrow keys (default 1) / PgUp-PgDn and track clicks (default 2) |
| `ReverseDirection`, `ShowTrack` (default `True`), `ShowChangeButtons` (default `False`; +/- buttons) | Booleans |
| `ShowTicks`, `TickSize` (default 3) | Tick visibility and length |
| `TickMarks` | `cxtmBoth`, `cxtmTopLeft`, `cxtmBottomRight` (default) |
| `TickType` | `tbttTicks` (default), `tbttNumbers`, `tbttValueNumber` (number at the thumb), `tbttTicksAndNumbers` |
| `TextOrientation` | `tbtoHorizontal` (default), `tbtoVertical` |
| `ThumbStep` | `cxtsNormal` (default), `cxtsJump` (thumb snaps to ticks) |

### Thumb and track size, custom thumb

| `Properties.*` | Values / notes |
|---|---|
| `ThumbType` | `cxttRegular` (default; look & feel thumb), `cxttNone` (no thumb, e.g. a selection-only bar), `cxttCustom` (**you paint it** in `OnDrawThumb` — without that handler no thumb is drawn) |
| `ThumbWidth` / `ThumbHeight` / `TrackSize` | Thumb size and track thickness (defaults 6 / 11 / 5) |
| `AutoSize` | `True` sizes the thumb from the track; `ThumbWidth`/`ThumbHeight` are then ignored |
| `ThumbColor`, `ThumbHighlightColor`, `TrackColor`, `SelectionColor`, `TickColor` | Colors for the non-skinned look |
| `OnGetThumbRect(Sender: TObject; var ARect: TRect)` | `cxttCustom` only: return the thumb size (`Rect(0, 0, W, H)`) |
| `OnDrawThumb(Sender: TObject; ACanvas: TcxCanvas; const ARect: TRect)` | `cxttCustom` only: paint the thumb into `ARect` |

**Under a skin** (or with a global skin), `ThumbWidth`/`ThumbHeight`/`TrackSize` and the colors are ignored — the skin
defines the thumb and track. The only way to get a different thumb size or look under a skin is `cxttCustom` with both
handlers (it works with any skin). Verified `.dfm`:

```dfm
object tbComplete: TcxTrackBar
  Left = 8
  Top = 166
  Properties.Max = 100
  Properties.ShowPositionHint = True
  Properties.ThumbType = cxttCustom
  Properties.OnDrawThumb = tbCompletePropertiesDrawThumb
  Properties.OnGetThumbRect = tbCompletePropertiesGetThumbRect
  Style.HotTrack = False
  TabOrder = 2
  Transparent = True
  Height = 45
  Width = 280
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.tbCompletePropertiesGetThumbRect(Sender: TObject; var ARect: TRect);
begin
  ARect := Rect(0, 0, 9, 16);        // thumb width x height
end;

procedure TMyForm.tbCompletePropertiesDrawThumb(Sender: TObject; ACanvas: TcxCanvas; const ARect: TRect);
begin
  ACanvas.FillRect(ARect, clNavy);   // cxGraphics.TcxCanvas
end;
```
# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::tbCompletePropertiesGetThumbRect(TObject *Sender, TRect &ARect)
{
  ARect = Rect(0, 0, 9, 16);
}

void __fastcall TMyForm::tbCompletePropertiesDrawThumb(TObject *Sender, TcxCanvas *ACanvas, const TRect &ARect)
{
  ACanvas->FillRect(ARect, clNavy);
}
```
***

Verified `.dfm`:

```dfm
object cxTrackBar1: TcxTrackBar
  Left = 16
  Top = 16
  Position = 250
  Properties.Frequency = 50
  Properties.Max = 500
  Properties.ShowChangeButtons = True
  Properties.TickType = tbttValueNumber
  TabOrder = 0
  Height = 50
  Width = 300
end
```

### TdxZoomTrackBar (unit `dxZoomTrackBar`)

Office-style zoom slider with two scales: `Position`, `Properties.Min`/`Max`, `Properties.FirstRange` /
`SecondRange` (`TdxZoomTrackBarRangeOptions`: `Frequency`, `LineSize`, `PageSize`), `Properties.ShowChangeButtons`,
plus the shared track bar options above (e.g. `Properties.TickMarks = cxtmBoth`). `Properties.OnChange` (`TNotifyEvent`)
fires when `Position` changes — apply the zoom there. `.dfm`: `Properties.FirstRange.Frequency = 2`.
Typical status-bar zoom slider (verified):

```dfm
object ztbZoom: TdxZoomTrackBar
  Left = 8
  Top = 266
  Properties.ShowPositionHint = True
  Properties.TickSize = 1
  Properties.OnChange = ztbZoomPropertiesChange
  Style.HotTrack = False
  TabOrder = 4
  Width = 200
end
```

---

## TdxRangeTrackBar (unit `dxRangeTrackBar`)

Track bar with two sliders for selecting a value range via `Range.Min` / `Range.Max`.

| Member | On | Description |
|---|---|---|
| `Range` | editor | Selected range; use `Range.Min` and `Range.Max` |
| `AutoSize` | editor | Auto-size the control |
| `Properties` | editor | `TdxRangeTrackBarProperties` — `Min`/`Max` plus the [shared track bar options](#track-bar-options-shared-by-tcxtrackbar-tdxrangetrackbar-tdxzoomtrackbar) |
| `Properties.OnChange` | `TNotifyEvent` | Fires when either slider moves (read `Range.Min`/`Range.Max`) |

`.dfm`: `Properties.Max = 100`, `Properties.Frequency = 10`, `Range.Min = 20`, `Range.Max = 80`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRangeTrackBar;
FRange := TdxRangeTrackBar.Create(Self);
FRange.Parent := Self;
FRange.Range.Min := 10;
FRange.Range.Max := 80;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxRangeTrackBar.hpp"
#pragma link "dxRangeTrackBar"
FRange = new TdxRangeTrackBar(this);
FRange->Parent = this;
FRange->Range->Min = 10;
FRange->Range->Max = 80;
```
***

---

## TcxProgressBar (unit `cxProgressBar`)

Progress bar; `Position` varies within `Properties.Min`..`Properties.Max`.

| Member | On | Description |
|---|---|---|
| `Position` | editor | Current progress position |
| `PercentDone` | editor | Progress as a percentage |
| `Properties.Min` / `Properties.Max` | `TcxCustomProgressBarProperties` | Position range |
| `Properties.Orientation` / `TextOrientation` | same | `cxorHorizontal`, `cxorVertical` (swap `Width`/`Height` when you switch the bar) |
| `Properties.ShowText` / `ShowTextStyle` / `Text` | same | Text on the bar: `cxtsPercent`, `cxtsPosition`, or `cxtsText` (shows `Properties.Text`, e.g. `'Executing...'`) |
| `Properties.Marquee` / `AnimationSpeed` | same | Indeterminate (endless animation) mode, ignores `Position`; animation speed |
| `Properties.BarStyle` | same | `cxbsSolid` (default), `cxbsLEDs`, `cxbsGradient`, `cxbsGradientLEDs`, `cxbsBitmap`, `cxbsBitmapLEDs` (`ForegroundImage` bitmap), `cxbsAnimation`, `cxbsAnimationLEDs` |
| `Properties.BeginColor` / `EndColor` | same | Bar colors (`clNavy` / `clWhite`); gradient from begin to end with `cxbsGradient*` |
| `Properties.ShowPeak` / `PeakValue` / `PeakColor` (`clRed`) / `PeakSize` (2) | same | Peak marker line at `PeakValue` |
| `Properties.ShowOverload` / `OverloadValue` / `OverloadBeginColor` / `OverloadEndColor` | same | The part of the bar above `OverloadValue` is drawn in the overload colors |
| `Properties.SolidTextColor`, `BarBevelOuter` (`cxbvNone`, `cxbvLowered`, `cxbvRaised`), `BorderWidth` | same | Text color mode, bar bevel, border |

**Skins:** with `BarStyle = cxbsSolid` a skin paints the bar and ignores `BeginColor`/`EndColor`; any other `BarStyle`
(for example `cxbsGradient`) is painted with your colors also under a skin. Grid column / `.dfm` form (verified):

```dfm
object pbTask: TcxProgressBar
  Left = 8
  Top = 136
  Position = 60.000000000000000000
  Properties.BarStyle = cxbsGradient
  Properties.BeginColor = 10258176
  Properties.EndColor = clNavy
  Properties.PeakValue = 70.000000000000000000
  Properties.ShowPeak = True
  Properties.PeakSize = 3
  Properties.OverloadValue = 80.000000000000000000
  Properties.ShowOverload = True
  Properties.OverloadBeginColor = clWhite
  Properties.OverloadEndColor = clWhite
  TabOrder = 1
  Width = 280
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxProgressBar;
FProgress := TcxProgressBar.Create(Self);
FProgress.Parent := Self;
FProgress.Properties.Min := 0;
FProgress.Properties.Max := 100;
FProgress.Position := 40;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxProgressBar.hpp"
#pragma link "cxProgressBar"
FProgress = new TcxProgressBar(this);
FProgress->Parent = this;
FProgress->Properties->Min = 0;
FProgress->Properties->Max = 100;
FProgress->Position = 40;
```
***

---

## Troubleshooting

- **`ThumbWidth`/`ThumbHeight`/`TrackSize` have no effect**: a skin is active (it defines the thumb), or
  `Properties.AutoSize = True`. Use `ThumbType = cxttCustom` + `OnGetThumbRect` + `OnDrawThumb`.
- **No thumb at all**: `ThumbType = cxttCustom` without an `OnDrawThumb` handler (or `cxttNone`).
- **Progress bar ignores `BeginColor`/`EndColor`**: `BarStyle = cxbsSolid` under a skin — use `cxbsGradient`.
- **Value out of range**: set `Properties.Min`/`Max` (or `Range.Min`/`Range.Max`) before assigning the value.
