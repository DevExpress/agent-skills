# Styles & Custom Painting — DevExpress ExpressVerticalGrid (VCL)

Precedence: conditional style events and per-row `Styles` override grid-level `Styles`; custom-paint
events override everything for the element they paint.

## When You Need This

- Styles and style sheets, per-row styles, conditional styles and formatting rules, custom painting

## Grid Styles

`TcxStyle` (unit `cxStyles`) settings: `Color`, `TextColor`, `Font`, `Bitmap`. Create styles in a
`TcxStyleRepository` (nested blocks in the `.dfm` — [design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified) —
or `CreateItem` in code; never a standalone `TcxStyle`), and assign them to the grid's `Styles` slots:

| Slot (`TcxVerticalGridStyles`) | Element |
|---|---|
| `Background` | Empty area |
| `Category` | Category rows |
| `Content` (`ContentEven`/`ContentOdd` with `UseOddEvenStyles`) | Value cells |
| `Header` / `Selection` / `Inactive` | Row headers / selected row's header / inactive row headers |
| `IncSearch` | Incremental search text |
| `Navigator`, `NavigatorInfoPanel` | Navigator area (DB/virtual grids) |
| `FindPanel`, `SearchResultHighlight` | Find Panel and highlighted matches |
| `StyleSheet` | A `TcxVerticalGridStyleSheet` that sets all slots at once |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxStyles;
// ...
var
  AStyle: TcxStyle;
begin
  AStyle := cxStyleRepository1.CreateItem(TcxStyle) as TcxStyle;  // Repository from the .dfm or TcxStyleRepository.Create(Self)
  AStyle.Color := clSkyBlue;
  AStyle.TextColor := clWhite;
  AStyle.Font.Style := [fsBold];
  cxVerticalGrid1.Styles.Category := AStyle;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxStyles.hpp"
// ...
TcxStyle *AStyle = dynamic_cast<TcxStyle*>(cxStyleRepository1->CreateItem(__classid(TcxStyle)));
AStyle->Color = clSkyBlue;
AStyle->TextColor = clWhite;
AStyle->Font->Style = TFontStyles() << fsBold;
cxVerticalGrid1->Styles->Category = AStyle;
```

***

**Style sheets**: a `TcxVerticalGridStyleSheet` lives in a `TcxStyleRepository`; assign it to
`Styles.StyleSheet`. At run time (unit `cxStyles`): `LoadStyleSheetsFromIniFile(AFileName, AStyleRepository,
TcxVerticalGridStyleSheet)` loads predefined sheets (then `AStyleRepository.StyleSheets[I]`,
`StyleSheetCount`, each sheet's `Caption`); `SaveStyleSheetsToIniFile(AFileName, AList)` saves them;
`AStyleRepository.CreateStyleSheet(TcxVerticalGridStyleSheet)` creates one; `ASheet.CopyFrom(AOther)` copies.
End users edit a sheet in the style sheet editor dialog: `ShowcxStyleSheetEditor(ASheet, nil)` (unit
`cxStyleSheetEditor`, returns `True` on OK); add unit `cxVGridStyleSheetPreview` to `uses` so the dialog
previews a vertical grid.

## Per-Row Styles

Each row's `Styles` has `Header` (all rows) and `Content` (editor and multi editor rows). Assign in
the `.dfm` (the row's `Styles.*` lines) or in code: `rowCar.Styles.Header := CategoryStyle;`
`rowHP.Styles.Content := EditorRowStyle;`.

## Conditional Styles

Handle `Styles.OnGetCategoryStyle`, `Styles.OnGetHeaderStyle` (`TcxvgOnGetItemStyleEvent`) and
`Styles.OnGetContentStyle` (`TcxvgOnGetContentStyleEvent`); assign a prepared style to `AStyle`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxDBVerticalGrid1StylesGetHeaderStyle(Sender: TObject;
  ARow: TcxCustomRow; var AStyle: TcxStyle);
begin
  if (ARow is TcxEditorRow) and (TcxEditorRow(ARow).Properties.Caption = 'HP') then
    AStyle := FHeaderStyle;  // OnGetCategoryStyle has the same signature
end;

procedure TForm1.cxDBVerticalGrid1StylesGetContentStyle(Sender: TObject;
  AEditProp: TcxCustomEditorRowProperties; AFocused: Boolean;
  ARecordIndex: Integer; var AStyle: TcxStyle);
begin
  if (ARecordIndex <> -1) and (AEditProp.Caption = 'HP') and
     (AEditProp.Values[ARecordIndex] > 300) then
    AStyle := FContentStyle;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxDBVerticalGrid1StylesGetHeaderStyle(TObject *Sender,
  TcxCustomRow *ARow, TcxStyle *&AStyle)
{
  if (ARow->InheritsFrom(__classid(TcxEditorRow)) &&
      static_cast<TcxEditorRow*>(ARow)->Properties->Caption == "HP")
    AStyle = FHeaderStyle;  // OnGetCategoryStyle has the same signature
}

void __fastcall TForm1::cxDBVerticalGrid1StylesGetContentStyle(TObject *Sender,
  TcxCustomEditorRowProperties *AEditProp, bool AFocused, int ARecordIndex, TcxStyle *&AStyle)
{
  if (ARecordIndex != -1 && AEditProp->Caption == "HP" && AEditProp->Values[ARecordIndex] > 300)
    AStyle = FContentStyle;
}
```

***

## Conditional Formatting

Excel-style rules (highlight cells, data bars, color scales, icon sets, "use a formula" expressions) on
any vertical grid through `ConditionalFormatting` (`TcxDataControllerConditionalFormatting`, public). Rules are
stored in the `.dfm` as a binary `ConditionalFormatting = { ... }` blob — never hand-write it; add rules in code.
Users manage rules at run time in the Rules Manager dialog: `cxDBVerticalGrid1.ConditionalFormatting.ShowRulesManagerDialog`.
`Add` identifies the row by its **caption** (or by `Properties.ItemIndex`); rule classes are in unit
`dxSpreadSheetConditionalFormattingRules` (`TdxSpreadSheetConditionalFormattingRuleDataBar`,
`...RuleTwoColorScale`, `...RuleThreeColorScale`, `...RuleIconSet`, `...RuleExpression`, `...RuleCellIs`, ...).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSpreadSheetConditionalFormattingRules;
// ...
var
  ARule: TdxSpreadSheetConditionalFormattingRuleDataBar;
begin
  cxDBVerticalGrid1.ConditionalFormatting.Add(rowHP.Properties.Caption,
    TdxSpreadSheetConditionalFormattingRuleDataBar, ARule);
  ARule.BeginUpdate;
  try
    ARule.Style.PositiveBarColor := clGreen;
  finally
    ARule.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSpreadSheetConditionalFormattingRules.hpp"
#pragma link "dxSpreadSheetConditionalFormattingRules"
// ...
TdxSpreadSheetConditionalFormattingRuleDataBar *ARule;
cxDBVerticalGrid1->ConditionalFormatting->Add(rowHP->Properties->Caption,
  __classid(TdxSpreadSheetConditionalFormattingRuleDataBar), &ARule);
ARule->BeginUpdate();
try
{
  ARule->Style->PositiveBarColor = clGreen;
}
__finally
{
  ARule->EndUpdate();
}
```

***

Rule settings beyond this (expression rules, icon sets, color scales): use the MCP. Combine with
`OptionsView.CellAutoHeight` when icon or bar rules need room.

## Custom Painting

| Event (grid) | Parameters after `Sender, ACanvas: TcxCanvas` | Paints |
|---|---|---|
| `OnDrawBackground` | `const R: TRect; const AViewParams: TcxViewParams; var Done: Boolean` | Background |
| `OnDrawRowHeader` | `APainter: TcxvgPainter; AHeaderViewInfo: TcxCustomRowHeaderInfo; var Done: Boolean` | Row headers (`Row`, `ButtonRect`, `HeaderRect`, ...) |
| `OnDrawValue` | `APainter: TcxvgPainter; AValueInfo: TcxRowValueInfo; var Done: Boolean` | Value cells (`Row`, `RecordIndex`, `BoundsRect`, `Transparent`) |

`Done := True` suppresses default painting; leave it `False` to let default painting run after your
handler (the `OnDrawValue` sample relies on this to draw the text over its fill). `TcxCanvas`/`TcxViewParams`
are in unit `cxGraphics`.

# [Delphi](#tab/tabid-delphi)
```delphi
// Expand buttons: white when expanded, yellow when collapsed
procedure TForm1.cxDBVerticalGrid1DrawRowHeader(Sender: TObject; ACanvas: TcxCanvas;
  APainter: TcxvgPainter; AHeaderViewInfo: TcxCustomRowHeaderInfo; var Done: Boolean);
const
  AColors: array[Boolean] of TColor = (clYellow, clWhite);
begin
  APainter.Painter.DrawExpandButton(ACanvas, AHeaderViewInfo.ButtonRect,
    AHeaderViewInfo.Row.Expanded, AColors[AHeaderViewInfo.Row.Expanded]);
end;

// HP values over 300 in red
procedure TForm1.cxDBVerticalGrid1DrawValue(Sender: TObject; ACanvas: TcxCanvas;
  APainter: TcxvgPainter; AValueInfo: TcxRowValueInfo; var Done: Boolean);
begin
  if (AValueInfo.Row = rowHP) and (rowHP.Properties.Values[AValueInfo.RecordIndex] > 300) then
  begin
    ACanvas.FillRect(AValueInfo.BoundsRect);
    ACanvas.Font.Color := clRed;
    AValueInfo.Transparent := True;
  end;
end;

// Bitmap background
procedure TForm1.cxDBVerticalGrid1DrawBackground(Sender: TObject; ACanvas: TcxCanvas;
  const R: TRect; const AViewParams: TcxViewParams; var Done: Boolean);
begin
  ACanvas.FillRect(R, FBackgroundBitmap);  // a TBitmap loaded once, e.g. in FormCreate
  Done := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Expand buttons: white when expanded, yellow when collapsed
void __fastcall TForm1::cxDBVerticalGrid1DrawRowHeader(TObject *Sender, TcxCanvas *ACanvas,
  TcxvgPainter *APainter, TcxCustomRowHeaderInfo *AHeaderViewInfo, bool &Done)
{
  bool AExpanded = AHeaderViewInfo->Row->Expanded;
  APainter->Painter->DrawExpandButton(ACanvas, AHeaderViewInfo->ButtonRect, AExpanded,
    AExpanded ? clWhite : clYellow);
}

// HP values over 300 in red
void __fastcall TForm1::cxDBVerticalGrid1DrawValue(TObject *Sender, TcxCanvas *ACanvas,
  TcxvgPainter *APainter, TcxRowValueInfo *AValueInfo, bool &Done)
{
  if (AValueInfo->Row == rowHP && rowHP->Properties->Values[AValueInfo->RecordIndex] > 300)
  {
    ACanvas->FillRect(AValueInfo->BoundsRect);
    ACanvas->Font->Color = clRed;
    AValueInfo->Transparent = true;
  }
}

// Bitmap background
void __fastcall TForm1::cxDBVerticalGrid1DrawBackground(TObject *Sender, TcxCanvas *ACanvas,
  const TRect &R, const TcxViewParams &AViewParams, bool &Done)
{
  ACanvas->FillRect(R, FBackgroundBitmap);  // a TBitmap* loaded once, e.g. in FormCreate
  Done = true;
}
```

***

### Painting Header and Value Parts

To repaint a header completely (`Done := True`), draw its parts from `AHeaderViewInfo`
(`TcxCustomRowHeaderInfo`; descendants in unit `cxVGridViewInfo`: `TcxCategoryRowHeaderInfo`,
`TcxEditorRowHeaderInfo`, `TcxMultiEditorRowHeaderInfo` — test with `is` to treat categories differently):

| Member | Part |
|---|---|
| `HeaderRect`, `ViewParams` (`Color`, `TextColor`, `Font`), `Transparent`, `Focused`, `FocusRect` | Whole header cell area, its style, focus rectangle (`ACanvas.DrawFocusRect`) |
| `CategoryIndents[I]^.Bounds`, `RowIndents[I]^.Bounds` (`Count`) | Tree indent areas left of the caption |
| `ButtonRect`, `ShowButton` | Expand button — draw with `APainter.DrawButton(AHeaderViewInfo)` |
| `CaptionsInfo[I]` (`TcxRowCaptionInfo`; one per multi editor item) | `CaptionRect`, `CaptionTextRect`, `Caption`, `TextFlags`, `ViewParams`, `ImageRect`/`ImageIndex` — image via `APainter.DrawImage(CaptionsInfo[I])` |
| `LinesInfo` | Grid lines — `APainter.DrawLines(LinesInfo, cxNullRect)` |

`APainter.ViewInfo.UseCategoryExplorerStyle` tells whether categories use the Explorer style. In
`OnDrawValue`, `AValueInfo.VisibleRect`/`BoundsRect` is the cell, and `AValueInfo.EditViewInfo.TextColor` /
`EditViewInfo.Transparent := True` let the default text painting run over your fill (`Done := False`):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxDBVerticalGrid1DrawValue(Sender: TObject; ACanvas: TcxCanvas;
  APainter: TcxvgPainter; AValueInfo: TcxRowValueInfo; var Done: Boolean);
begin
  ACanvas.FillRect(AValueInfo.VisibleRect, clCream);
  AValueInfo.EditViewInfo.TextColor := clNavy;
  AValueInfo.EditViewInfo.Transparent := True;
  Done := False;  // default painting draws the value over the fill
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxDBVerticalGrid1DrawValue(TObject *Sender, TcxCanvas *ACanvas,
  TcxvgPainter *APainter, TcxRowValueInfo *AValueInfo, bool &Done)
{
  ACanvas->FillRect(AValueInfo->VisibleRect, clCream);
  AValueInfo->EditViewInfo->TextColor = clNavy;
  AValueInfo->EditViewInfo->Transparent = true;
  Done = false;
}
```

***
