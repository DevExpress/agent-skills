# Numeric & Value Editors — DevExpress ExpressEditors (VCL)

Reference for ExpressEditors calc, time, rating, and wheel-picker editors, plus the `TdxActivityIndicator` busy
indicator. Track bars (`TcxTrackBar`, `TdxZoomTrackBar`, `TdxRangeTrackBar`, thumb size/custom thumb) and
`TcxProgressBar` (bar styles, peak/overload, skins) → [track-and-progress-bars.md](track-and-progress-bars.md).

## When You Need This

- `TcxCalcEdit`, `TcxTimeEdit`, `TdxRatingControl`, wheel pickers, `TdxActivityIndicator`

## TcxCalcEdit (unit `cxCalc`)

Single-line editor with a drop-down calculator; the calculated number is `EditValue`.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The value calculated by the calculator |
| `Properties.Precision` (`Byte`) / `Properties.ScientificFormat` | `TcxCalcEditProperties` | Significant digits shown / scientific notation for large and small values |
| `Properties.QuickClose` | `TcxCalcEditProperties` | Close the calculator when `=` is pressed |
| `Properties.ButtonGlyph` (`TdxSmartGlyph`) | drop-down editors | Custom image on the drop-down button (`ButtonGlyph.Clear` restores the default arrow) |
| `Properties.Alignment.Horz` / `Properties.UseLeftAlignmentOnEditing` | edit properties | Text alignment (`taLeftJustify`/`taRightJustify`/`taCenter`); keep (`False`) or drop the alignment while focused |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCalc;
FCalc := TcxCalcEdit.Create(Self);
FCalc.Parent := Self;
FCalc.EditValue := 123.45;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxCalc.hpp"
#pragma link "cxCalc"
FCalc = new TcxCalcEdit(this);
FCalc->Parent = this;
FCalc->EditValue = 123.45;
```
***

---

## TcxTimeEdit (unit `cxTimeEdit`)

Spin editor for time values; the value is the `Time` (`TDateTime`) property.

| Member | On | Description |
|---|---|---|
| `Time` | editor | The edited time value (`TDateTime`) |
| `Properties.TimeFormat` | `TcxTimeEditProperties` | `tfHourMinSec` (default), `tfHourMin`, `tfHour` |
| `Properties.Use24HourFormat` (default `True`) / `Properties.ShowDate` (default `False`) | `TcxTimeEditProperties` | 24-hour vs AM/PM; also show (and edit) the date part |
| `Properties.SpinButtons.Position` / `.ShowFastButtons` / `.Visible` | spin properties | Same as `TcxSpinEdit` ([core-editors.md](core-editors.md#tcxspinedit-unit-cxspinedit)) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxTimeEdit;
FTime := TcxTimeEdit.Create(Self);
FTime.Parent := Self;
FTime.Time := Now;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxTimeEdit.hpp"
#pragma link "cxTimeEdit"
FTime = new TcxTimeEdit(this);
FTime->Parent = this;
FTime->Time = Now();
```
***

---

## TdxRatingControl (unit `dxRatingControl`)

Star-rating control; the current rating is `Rating` (0..`Properties.ItemCount`).

| Member | On | Description |
|---|---|---|
| `Rating` (`Double`) | editor | Current rating value (0..`ItemCount`; also `EditValue`) |
| `Properties.ItemCount` | `TdxCustomRatingControlProperties` | Number of rating elements (stars) |
| `Properties.Step` (`Double`) / `Properties.FillPrecision` | same | Value change per click step (e.g. `0.1`); how partial values are drawn: `rcfpFull`, `rcfpHalf`, `rcfpExact` |
| `Properties.Orientation` / `Properties.ReverseDirection` | same | `orHorizontal`/`orVertical` (`TdxOrientation`, unit `dxCore`); right-to-left / bottom-to-top fill |
| `Properties.AllowHover` (default `True`) | same | Preview the rating under the mouse pointer; `False` for a display-only look (e.g. in a grid row) — use `Properties.ReadOnly` to block changes |
| `Properties.Glyph` / `HoverGlyph` / `CheckedGlyph` (`TdxSmartImage`) | same | Custom images for empty / hot / filled items (`.Assign(Graphic)`, `.Clear` restores stars); wrap changes in `Properties.BeginUpdate`/`EndUpdate` |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRatingControl;
FRating := TdxRatingControl.Create(Self);
FRating.Parent := Self;
FRating.Properties.ItemCount := 5;
FRating.Rating := 3;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxRatingControl.hpp"
#pragma link "dxRatingControl"
FRating = new TdxRatingControl(this);
FRating->Parent = this;
FRating->Properties->ItemCount = 5;
FRating->Rating = 3;
```
***

---

## TdxNumericWheelPicker (unit `dxNumericWheelPicker`)

Numeric wheel picker; the value is `EditValue`, constrained by `Properties.Min`/`Max`.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The numeric value |
| `Properties.Min` / `Properties.Max` | `TdxNumericWheelPickerProperties` | Value range |
| `Properties.Cyclic` | `TdxNumericWheelPickerProperties` | Whether the wheel cycles |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNumericWheelPicker;
FWheel := TdxNumericWheelPicker.Create(Self);
FWheel.Parent := Self;
FWheel.Properties.Min := 0;
FWheel.Properties.Max := 100;
FWheel.EditValue := 50;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxNumericWheelPicker.hpp"
#pragma link "dxNumericWheelPicker"
FWheel = new TdxNumericWheelPicker(this);
FWheel->Parent = this;
FWheel->Properties->Min = 0;
FWheel->Properties->Max = 100;
FWheel->EditValue = 50;
```
***

---

## TdxDateTimeWheelPicker (unit `dxDateTimeWheelPicker`)

Date/time wheel picker; the value is the `DateTime` (`TDateTime`) property.

| Member | On | Description |
|---|---|---|
| `DateTime` | editor | Selected date-time value (`TDateTime` form of `EditValue`) |
| `Properties.MinDate` / `Properties.MaxDate` | `TdxDateTimeWheelPickerProperties` | Allowed date range |
| `Properties.Use24HourFormat` | `TdxDateTimeWheelPickerProperties` | 24-hour vs 12-hour time |
| `Properties.Wheels` | `TdxDateTimeWheelPickerProperties` | Which wheels are shown |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxDateTimeWheelPicker;
FDTWheel := TdxDateTimeWheelPicker.Create(Self);
FDTWheel.Parent := Self;
FDTWheel.Properties.Use24HourFormat := True;
FDTWheel.DateTime := Now;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxDateTimeWheelPicker.hpp"
#pragma link "dxDateTimeWheelPicker"
FDTWheel = new TdxDateTimeWheelPicker(this);
FDTWheel->Parent = this;
FDTWheel->Properties->Use24HourFormat = true;
FDTWheel->DateTime = Now();
```
***

## TdxWheelPicker (unit `dxWheelPicker`)

Generic wheel picker: any number of wheels (`Properties.Wheels`), each with its own items (text and/or image).
The selection is `ItemIndexes[AWheelIndex]` (one index per wheel); `EditValue` is an internal encoding of
those indexes — read and write `ItemIndexes`, not `EditValue`.

| Member | Description |
|---|---|
| `Properties.Wheels` (`TdxWheelPickerWheels`) | Collection; each `TdxWheelPickerWheel` has `Items`, `Cyclic` (default `False`), `Width` (default 75), `Tag` |
| `Wheel.Items` (`TdxWheelPickerItems`) | Items with `Text`, `ImageIndex`, `Glyph`, `Tag`; `Items.Layout` (`TButtonLayout`, default `blGlyphTop`) places the image relative to the text |
| `Properties.Images` | Image list for item `ImageIndex` |
| `Properties.LineCount` (0 = fit) / `LineHeight` (default 20) / `LineAutoHeight` | Visible rows and row height |
| `Properties.WheelAutoWidth` | Stretch wheels to the control width |
| `ItemIndexes[AIndex]` | Selected item of a wheel (read/write, public only) |
| `Properties.OnChange` / `OnEditValueChanged` | Selection changed |

Verified `.dfm`:

```dfm
object dxWheelPicker1: TdxWheelPicker
  Left = 16
  Top = 16
  Properties.LineCount = 3
  Properties.WheelAutoWidth = True
  Properties.Wheels = <
    item
      Cyclic = True
      Items = <
        item
          Text = 'Red'
        end
        item
          Text = 'Green'
        end
        item
          Text = 'Blue'
        end>
    end
    item
      Items = <
        item
          Text = 'Small'
        end
        item
          Text = 'Large'
        end>
    end>
  TabOrder = 0
  Height = 90
  Width = 250
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxWheelPicker;
dxWheelPicker1.ItemIndexes[0] := 2;                       // select 'Blue' on the first wheel
dxWheelPicker1.Properties.Wheels[1].Items.Add.Text := 'Medium';
Caption := dxWheelPicker1.Properties.Wheels[0].Items[dxWheelPicker1.ItemIndexes[0]].Text;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxWheelPicker.hpp"
#pragma link "dxWheelPicker"
dxWheelPicker1->ItemIndexes[0] = 2;
dxWheelPicker1->Properties->Wheels->Items[1]->Items->Add()->Text = "Medium";
Caption = dxWheelPicker1->Properties->Wheels->Items[0]->Items->Items[dxWheelPicker1->ItemIndexes[0]]->Text;
```
***

---

## TdxActivityIndicator (unit `dxActivityIndicator`)

An animated "busy" indicator (not an editor: no `EditValue`, no `TabOrder` in the `.dfm`). `Active` starts and
stops the animation. The animation type is the properties class, selected by name:

| `PropertiesClassName` | Properties class (group) | Type-specific `Properties.*` |
|---|---|---|
| `'TdxActivityIndicatorHorizontalDotsProperties'` (default) | dot-based | `DotColor` (`TdxAlphaColor`), `DotCount` (1..10, default 5), `DotSize` (2..50, default 6) |
| `'TdxActivityIndicatorCircularDotsProperties'` | dot-based | same |
| `'TdxActivityIndicatorGravityDotsProperties'` | dot-based | same |
| `'TdxActivityIndicatorElasticCircleProperties'` | arc-based (`TdxActivityIndicatorArcBasedProperties`) | `ArcColor` (`TdxAlphaColor`), `ArcThickness` (default 3) |

All kinds: `Properties.AnimationTime` (ms per cycle, default 2000). Colors are `TdxAlphaColor`: convert with
`dxColorToAlphaColor(clRed)` (unit `dxCoreGraphics`). `GetRegisteredActivityIndicatorProperties` lists the
registered classes (`Count`, `Items[I].ClassName`, `Descriptions[I]`).

Verified `.dfm`:

```dfm
object dxActivityIndicator1: TdxActivityIndicator
  Left = 16
  Top = 16
  Width = 120
  Height = 120
  PropertiesClassName = 'TdxActivityIndicatorElasticCircleProperties'
  Properties.ArcThickness = 5
  Active = True
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxActivityIndicator, dxCoreGraphics;
dxActivityIndicator1.PropertiesClassName := 'TdxActivityIndicatorCircularDotsProperties';
if dxActivityIndicator1.Properties is TdxActivityIndicatorDotBasedProperties then
  TdxActivityIndicatorDotBasedProperties(dxActivityIndicator1.Properties).DotColor := dxColorToAlphaColor(clNavy);
dxActivityIndicator1.Active := True;   // False stops the animation
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxActivityIndicator.hpp"
#include "dxCoreGraphics.hpp"
#pragma link "dxActivityIndicator"
dxActivityIndicator1->PropertiesClassName = "TdxActivityIndicatorCircularDotsProperties";
TdxActivityIndicatorDotBasedProperties *AProps =
  dynamic_cast<TdxActivityIndicatorDotBasedProperties*>(dxActivityIndicator1->Properties);
if (AProps) AProps->DotColor = dxColorToAlphaColor(clNavy);
dxActivityIndicator1->Active = true;
```
***

## Troubleshooting

- **`Error reading dxActivityIndicator1.TabOrder`**: `TdxActivityIndicator` does not publish `TabOrder` — remove the line.
- **Rating capped**: `Rating` cannot exceed `Properties.ItemCount`.
- **Wheel picker shows wrong fields**: adjust `Properties.Wheels` (date/time) or `Properties.Cyclic` (numeric).
