# Custom Draw & Value Highlighting — DevExpress ExpressPivotGrid (VCL)

All types are in unit `cxCustomPivotGrid` unless noted. Styles are `TcxStyle` objects from a `TcxStyleRepository`
(`.dfm` rules: [design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)).
Static styles and style events: [appearance-and-editors.md](appearance-and-editors.md). Colors that stay readable in
dark palettes: [colors-and-palettes.md](colors-and-palettes.md).

## When You Need This

- Paint cells or headers yourself (`OnCustomDraw*`); recolor cells from custom draw
- Highlight values: max/min styles, rule-based colors, data bars and other custom cell visuals; rule colors in selected cells

## Custom draw

| Event (grid) | `AViewInfo` class |
|---|---|
| `OnCustomDrawCell` | `TcxPivotGridDataCellViewInfo` |
| `OnCustomDrawColumnHeader` / `OnCustomDrawRowHeader` | `TcxPivotGridHeaderCellViewInfo` |
| `OnCustomDrawFieldHeader` | `TcxPivotGridFieldHeaderCellViewInfo` |
| `OnCustomDrawPart` | `TcxPivotGridCustomCellViewInfo` — other elements; test `is TcxPivotGridHeaderBackgroundCellViewInfo` for header-area backgrounds |

All share `(Sender: TcxCustomPivotGrid; ACanvas: TcxCanvas; AViewInfo: <class>; var ADone: Boolean)`.
`AViewInfo.Bounds`, `ViewParams` (`Color`, `TextColor`, `Font`), `DisplayText`. Either paint everything and set
`ADone := True`, or paint a background and set `AViewInfo.Transparent := True` so the default painter draws
text/content on top:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.cxPivotGrid1CustomDrawCell(Sender: TcxCustomPivotGrid; ACanvas: TcxCanvas;
  AViewInfo: TcxPivotGridDataCellViewInfo; var ADone: Boolean);
begin
  if AViewInfo.IsGrandTotal then
  begin
    ACanvas.FillRect(AViewInfo.Bounds, clInfoBk);
    AViewInfo.Transparent := True; // default text painting follows
  end;
end;

procedure TMyForm.cxPivotGrid1CustomDrawPart(Sender: TcxCustomPivotGrid; ACanvas: TcxCanvas;
  AViewInfo: TcxPivotGridCustomCellViewInfo; var ADone: Boolean);
begin
  if AViewInfo is TcxPivotGridHeaderBackgroundCellViewInfo then
  begin
    ACanvas.FillRect(AViewInfo.Bounds, clSilver);
    AViewInfo.Transparent := True;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::cxPivotGrid1CustomDrawCell(TcxCustomPivotGrid *Sender, TcxCanvas *ACanvas,
  TcxPivotGridDataCellViewInfo *AViewInfo, bool &ADone)
{
  if (AViewInfo->IsGrandTotal) {
    ACanvas->FillRect(AViewInfo->Bounds, clInfoBk);
    AViewInfo->Transparent = true;
  }
}

void __fastcall TMyForm::cxPivotGrid1CustomDrawPart(TcxCustomPivotGrid *Sender, TcxCanvas *ACanvas,
  TcxPivotGridCustomCellViewInfo *AViewInfo, bool &ADone)
{
  if (dynamic_cast<TcxPivotGridHeaderBackgroundCellViewInfo*>(AViewInfo)) {
    ACanvas->FillRect(AViewInfo->Bounds, clSilver);
    AViewInfo->Transparent = true;
  }
}
```

***

**Recolor without painting**: set `ACanvas.Brush.Color` / `ACanvas.Font.Color` and keep `ADone = False`. The grid
loads the cell's `ViewParams` into the canvas before the event and copies the canvas brush and font colors back
into `AViewInfo.Color`/`TextColor` right after it (`AfterCustomDraw`), then paints the cell with them — so an
assignment to `AViewInfo.Color` or `AViewInfo.TextColor` inside the event is overwritten and has no effect:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.cxPivotGrid1CustomDrawCell(Sender: TcxCustomPivotGrid; ACanvas: TcxCanvas;
  AViewInfo: TcxPivotGridDataCellViewInfo; var ADone: Boolean);
begin
  if not AViewInfo.IsTotal and VarIsNumeric(AViewInfo.Value) and (AViewInfo.Value < 0) then
  begin
    ACanvas.Brush.Color := $00E0E0FF; // not AViewInfo.Color
    ACanvas.Font.Color := clMaroon;
  end; // ADone stays False: the grid paints the cell with these colors
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::cxPivotGrid1CustomDrawCell(TcxCustomPivotGrid *Sender, TcxCanvas *ACanvas,
  TcxPivotGridDataCellViewInfo *AViewInfo, bool &ADone)
{
  if (!AViewInfo->IsTotal && VarIsNumeric(AViewInfo->Value) && double(AViewInfo->Value) < 0) {
    ACanvas->Brush->Color = (TColor)0x00E0E0FF; // not AViewInfo->Color
    ACanvas->Font->Color = clMaroon;
  } // ADone stays false: the grid paints the cell with these colors
}
```

***

## Highlight values: max/min, rule colors, data bars

Value highlighting is built from styles and custom draw, so each visual is fully under your control:

| Need | Use |
|---|---|
| Highlight the largest/smallest value (overall, per column, per row) | `Styles.MaximumValue`/`MinimumValue`, `ColumnMaximumValue`/…, `RowMinimumValue` — grid-wide or per field (above); totals are not compared |
| Color cells by a value rule | `Styles.OnGetContentStyle` ([appearance-and-editors.md](appearance-and-editors.md#style-events-all-styles-return-a-tcxstyle-from-a-repository)) |
| Data bars, icons, gradients | `OnCustomDrawCell`: paint the background and the bar, then set `AViewInfo.Transparent := True` so the grid paints the text and the focus rectangle on top |

Assigning any max/min style or `OnGetContentStyle` makes the grid calculate each data field's largest and smallest
non-total value on every recalculation. The same values scale data bars: read them from `ViewData.LimitValues`
(calculated lazily; protected, so through an access class).

Do not paint the whole cell and set `ADone := True`: the grid's own cell painting (`TcxPivotGridDataCellViewInfo.DoDraw`)
draws the background, then the text, then the **focus rectangle** last, so `ADone := True` leaves the focused cell
without its dotted frame and a selected cell without the selection text color. Paint only what the grid cannot
(background and bar), keep `ADone = False`, and set `Transparent := True`. A selected cell's canvas brush already
holds the selection color (`AViewInfo.Selected`) — keep it; for other cells use the skin's content color, because
under a skin the canvas brush may not hold the cell background:

# [Delphi](#tab/tabid-delphi)
```delphi
type
  TcxPivotGridViewDataAccess = class(TcxPivotGridViewData); // opens protected LimitValues/CalculateLimitValues

procedure TMyForm.cxPivotGrid1CustomDrawCell(Sender: TcxCustomPivotGrid; ACanvas: TcxCanvas;
  AViewInfo: TcxPivotGridDataCellViewInfo; var ADone: Boolean);
var
  AViewData: TcxPivotGridViewDataAccess;
  AMax: Variant;
  R, ABar: TRect;
  ABackground: TColor;
begin
  if AViewInfo.IsTotal or AViewInfo.IsGrandTotal or not VarIsNumeric(AViewInfo.Value) then
    Exit; // the grid paints the cell
  AViewData := TcxPivotGridViewDataAccess(Sender.ViewData);
  AViewData.CalculateLimitValues; // no-op when already calculated
  AMax := AViewData.LimitValues.GetMaximumValue(AViewInfo.DataField); // MinInt when not calculated
  if not VarIsNumeric(AMax) or (AMax <= 0) then
    Exit;
  R := AViewInfo.Bounds;
  if AViewInfo.Selected then
    ABackground := ACanvas.Brush.Color // the selection color
  else
    ABackground := RootLookAndFeel.Painter.DefaultContentColor; // units cxLookAndFeels, cxLookAndFeelPainters
  ACanvas.Brush.Color := ABackground;
  Winapi.Windows.FillRect(ACanvas.Handle, R, ACanvas.Brush.Handle);
  ABar := R;
  InflateRect(ABar, -2, -3);
  ABar.Right := ABar.Left + Round(ABar.Width * EnsureRange(Double(AViewInfo.Value) / Double(AMax), 0.0, 1.0));
  ACanvas.Brush.Color := $00F5D4B4; // bar color; a fixed light color - see "Colors in light and dark palettes"
  Winapi.Windows.FillRect(ACanvas.Handle, ABar, ACanvas.Brush.Handle);
  ACanvas.FrameRect(R, AViewInfo.BorderColor, 1, AViewInfo.Borders);
  ACanvas.Brush.Color := ABackground;
  AViewInfo.Transparent := True; // ADone stays False: the grid paints the text and the focus rectangle on top
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here (C++Builder toolchain unavailable) - translated from the Delphi sample.
#include <algorithm> // std::min, std::max
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"

// Opens the protected LimitValues/CalculateLimitValues of the view data
class TcxPivotGridViewDataAccess : public TcxPivotGridViewData
{
public:
  using TcxPivotGridViewData::CalculateLimitValues;
  __property LimitValues;
};

void __fastcall TMyForm::cxPivotGrid1CustomDrawCell(TcxCustomPivotGrid *Sender, TcxCanvas *ACanvas,
  TcxPivotGridDataCellViewInfo *AViewInfo, bool &ADone)
{
  if (AViewInfo->IsTotal || AViewInfo->IsGrandTotal || !VarIsNumeric(AViewInfo->Value))
    return; // the grid paints the cell
  TcxPivotGridViewDataAccess *AViewData = static_cast<TcxPivotGridViewDataAccess*>(Sender->ViewData);
  AViewData->CalculateLimitValues(); // no-op when already calculated
  Variant AMax = AViewData->LimitValues->GetMaximumValue(AViewInfo->DataField); // MinInt when not calculated
  if (!VarIsNumeric(AMax) || double(AMax) <= 0)
    return;
  TRect R = AViewInfo->Bounds;
  TColor ABackground = AViewInfo->Selected
    ? ACanvas->Brush->Color                                   // the selection color
    : RootLookAndFeel()->Painter->DefaultContentColor();
  ACanvas->Brush->Color = ABackground;
  ::FillRect(ACanvas->Handle, &R, ACanvas->Brush->Handle);
  TRect ABar = R;
  InflateRect(&ABar, -2, -3);
  double ARatio = std::min(1.0, std::max(0.0, double(AViewInfo->Value) / double(AMax)));
  ABar.Right = ABar.Left + int(ABar.Width() * ARatio + 0.5);
  ACanvas->Brush->Color = (TColor)0x00F5D4B4; // bar color; a fixed light color - see "Colors in light and dark palettes"
  ::FillRect(ACanvas->Handle, &ABar, ACanvas->Brush->Handle);
  ACanvas->FrameRect(R, (TColor)AViewInfo->BorderColor, 1, AViewInfo->Borders);
  ACanvas->Brush->Color = ABackground;
  AViewInfo->Transparent = true; // ADone stays false: the grid paints the text and the focus rectangle on top
}
```

***

Export keeps style-based formatting (max/min styles, `OnGetContentStyle`) but not what `OnCustomDraw*` paints —
see [printing-and-export.md](printing-and-export.md#export-procedures-unit-cxexportpivotgridlink).
