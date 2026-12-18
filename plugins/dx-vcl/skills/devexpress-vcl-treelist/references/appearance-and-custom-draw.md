# Appearance and Custom Draw — DevExpress ExpressQuantumTreeList (VCL)

Three layers: **Look & Feel** (whole control), **Styles** (per-element colors/fonts), **Custom Draw** (hand-painting via events).

## When You Need This

- Look and feel, styles, style sheets, conditional styles and formatting rules, node images, hot-track cursors, `OnCustomDrawXxx`

## Look & Feel

`LookAndFeel.Kind` (unit `cxLookAndFeels`): `lfStandard`, `lfFlat`, `lfUltraFlat`, `lfOffice11` (Office 2003). `LookAndFeel.SkinName` applies a skin; `LookAndFeel.NativeStyle := True` mimics native Windows controls and overrides `Kind`/`SkinName`.

# [Delphi](#tab/tabid-delphi)
```delphi
cxTreeList1.LookAndFeel.Kind := lfFlat;
cxTreeList1.LookAndFeel.NativeStyle := False;
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->LookAndFeel->Kind = lfFlat;
cxTreeList1->LookAndFeel->NativeStyle = false;
```

***

Skins: set `LookAndFeel.NativeStyle := False` and `LookAndFeel.SkinName` to give this control its own skin (its `dxSkin<Name>` unit must be linked). The app-wide skin and palette (Project Settings files, `TdxSkinController` for run-time switching), skin units, and high DPI belong to the `devexpress-vcl-appearance` skill.

View options (`OptionsView`): [view-options.md](view-options.md).

## Styles

`TreeList.Styles` (`TcxTreeListStyles`) assigns `TcxStyle` objects (unit `cxStyles`; `Color`, `TextColor`, `Font`, `Bitmap`) to elements: `ContentEven`/`ContentOdd` (with `Styles.UseOddEvenStyles := bTrue` — a `TdxDefaultBoolean`, unit `dxCore`), `ColumnHeader`, `ColumnFooter`, `BandBackground`, `BandContent`, `BandHeader`, `Footer`, `HotTrack`, `IncSearch`, `Indicator`, `Preview`, plus inherited `Content`, `Selection`, `Inactive`, `FindPanel`, ...; `StyleSheet` applies a `TcxTreeListStyleSheet`. Per-column/band: `Column.Styles`, `Band.Styles`.

Conditional styles via events on `Styles`: `OnGetContentStyle`, `OnGetColumnHeaderStyle`, `OnGetColumnFooterStyle`, `OnGetBandHeaderStyle`, `OnGetBandContentStyle`, `OnGetNodeIndentStyle`, `OnGetPreviewStyle`, `OnGetHotTrackStyle`.

# [Delphi](#tab/tabid-delphi)
```delphi
// FormCreate: FStyleRepository := TcxStyleRepository.Create(Self);  // Or a repository from the .dfm
//             FStyleEven := FStyleRepository.CreateItem(TcxStyle) as TcxStyle; FStyleEven.Color := $0042D7FF;
//             FStyleOdd := FStyleRepository.CreateItem(TcxStyle) as TcxStyle;  FStyleOdd.Color := $0073E1FF;

procedure TForm1.cxTreeList1StylesGetContentStyle(Sender: TcxCustomTreeList;
  AColumn: TcxTreeListColumn; ANode: TcxTreeListNode; var AStyle: TcxStyle);
begin
  if ANode.AbsoluteIndex mod 2 = 0 then
    AStyle := FStyleEven
  else
    AStyle := FStyleOdd;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Constructor: FStyleRepository = new TcxStyleRepository(this);
//              FStyleEven = dynamic_cast<TcxStyle*>(FStyleRepository->CreateItem(__classid(TcxStyle)));
//              FStyleEven->Color = (TColor)0x0042D7FF;
//              FStyleOdd = dynamic_cast<TcxStyle*>(FStyleRepository->CreateItem(__classid(TcxStyle)));
//              FStyleOdd->Color = (TColor)0x0073E1FF;

void __fastcall TForm1::cxTreeList1StylesGetContentStyle(TcxCustomTreeList *Sender,
  TcxTreeListColumn *AColumn, TcxTreeListNode *ANode, TcxStyle *&AStyle)
{
  AStyle = (ANode->AbsoluteIndex % 2 == 0) ? FStyleEven : FStyleOdd;
}
```

***

Create styles in a `TcxStyleRepository` (`CreateItem` in code, or nested blocks in the `.dfm` —
[design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)) before the control paints (for example,
in `FormCreate`). A `TcxStyle` block outside a repository block raises an access violation when the form loads. Excel-style rules: [Conditional Formatting](#conditional-formatting).

**Style sheets** group a full set of element styles and switch them in one assignment
(`TreeList.Styles.StyleSheet := cxTreeListStyleSheet1`; `nil` = none). A `TcxTreeListStyleSheet` is nested in the
style repository like a style and references the repository's styles (verified):

```dfm
  object cxStyleRepository1: TcxStyleRepository
    PixelsPerInch = 96
    object cxStyleEven: TcxStyle
      AssignedValues = [svColor]
      Color = 15790320
    end
    object cxStyleHeader: TcxStyle
      AssignedValues = [svFont]
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
    end
    object cxTreeListStyleSheet1: TcxTreeListStyleSheet
      Caption = 'MySheet'
      Styles.ColumnHeader = cxStyleHeader
      Styles.ContentEven = cxStyleEven
    end
  end
```

In the tree list block: `Styles.StyleSheet = cxTreeListStyleSheet1` and `Styles.UseOddEvenStyles = bTrue`
(declare a `TcxTreeListStyleSheet` field). Enumerate a repository's sheets with `StyleSheetCount`/`StyleSheets[I]`
(`Caption` for a picker).

## Conditional Formatting

Excel-style rules color cells by value (`TreeList.ConditionalFormatting`). End users manage rules with
`cxTreeList1.ConditionalFormatting.ShowRulesManagerDialog`. In the `.dfm` the rules are binary
(`ConditionalFormatting = { … }`) — never hand-write them; add rules in code. Rule classes are in unit
`dxSpreadSheetConditionalFormattingRules`; `Add` takes the column caption (or `Column.ItemIndex`) and returns the
new rule in its `out` parameter (verified):

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxSpreadSheetConditionalFormattingRules;

var
  ACellIs: TdxSpreadSheetConditionalFormattingRuleCellIs;
  ADataBar: TdxSpreadSheetConditionalFormattingRuleDataBar;
begin
  cxTreeList1.ConditionalFormatting.Add(clnQty.Caption.Text,
    TdxSpreadSheetConditionalFormattingRuleCellIs, ACellIs);
  ACellIs.BeginUpdate;
  try
    ACellIs.ComparisonOperator := cicoGreaterThan;  // cicoBetween, cicoEqual, cicoLessThan, ...
    ACellIs.Expression := '50';                      // Expression2 = upper bound for cicoBetween
    ACellIs.Style.Brush.BackgroundColor := $C0C0FF;
    ACellIs.Style.Font.Color := clMaroon;
  finally
    ACellIs.EndUpdate;
  end;
  cxTreeList1.ConditionalFormatting.Add(clnTotal.ItemIndex,
    TdxSpreadSheetConditionalFormattingRuleDataBar, ADataBar);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSpreadSheetConditionalFormattingRules.hpp"
#pragma link "dxSpreadSheetConditionalFormattingRules"

TdxSpreadSheetConditionalFormattingRuleCellIs *ACellIs;
cxTreeList1->ConditionalFormatting->Add(clnQty->Caption->Text,
  __classid(TdxSpreadSheetConditionalFormattingRuleCellIs), &ACellIs);
ACellIs->BeginUpdate();
try {
  ACellIs->ComparisonOperator = cicoGreaterThan;
  ACellIs->Expression = "50";
  ACellIs->Style->Brush->BackgroundColor = (TColor)0xC0C0FF;
  ACellIs->Style->Font->Color = clMaroon;
}
__finally { ACellIs->EndUpdate(); }
TdxSpreadSheetConditionalFormattingRuleDataBar *ADataBar;
cxTreeList1->ConditionalFormatting->Add(clnTotal->ItemIndex,
  __classid(TdxSpreadSheetConditionalFormattingRuleDataBar), &ADataBar);
```

***

Other rule classes: `TdxSpreadSheetConditionalFormattingRuleTwoColorScale` / `...ThreeColorScale`,
`...RuleIconSet`, `...RuleTopBottomValues`, `...RuleAboveOrBelowAverage`, `...RuleDuplicateValues` /
`...RuleUniqueValues`, `...RuleExpression`. `ConditionalFormatting.RuleCount` / `Rules[I]`, `Remove(ARule)`,
`Clear`; `ExcludeFilteredOutRecords := True` ignores filtered-out nodes when computing ranges.

## Custom Draw

All `OnCustomDrawXxx` events (on `TcxCustomTreeList`) share the shape `(Sender: TcxCustomTreeList; ACanvas: TcxCanvas; AViewInfo: <ViewInfo>; var ADone: Boolean)`. `ACanvas` (unit `cxGraphics`) covers the whole control — paint inside `AViewInfo.BoundsRect`; `ACanvas.Canvas` is the VCL `TCanvas`; `AViewInfo.ViewParams` holds the style settings. Set `ADone := True` to skip default painting (leave it `False` to only change brush/font colors).

| Event | Paints | `AViewInfo` type — useful members |
|---|---|---|
| `OnCustomDrawDataCell` | Data cell | `TcxTreeListEditCellViewInfo` — `Node`, `Column`, `Selected`, `Focused`, `DisplayValue`, `ContentRect` |
| `OnCustomDrawPreviewCell` | Preview section | `TcxTreeListEditCellViewInfo` |
| `OnCustomDrawHeaderCell` | Column header | `TcxTreeListHeaderCellViewInfo` — `Text`, `TextBounds`, `SortOrder`, `SortMarkBounds` |
| `OnCustomDrawBandHeaderCell` | Band header | `TcxTreeListHeaderCellViewInfo` |
| `OnCustomDrawBandCell` | Band background areas | `TcxTreeListBandCellViewInfo` — `Band`, `Part` (`tlbpHeader`, `tlbpContent`, `tlbpGroupFooter`, `tlbpFooter`, `tlbpSeparator`) |
| `OnCustomDrawFooterCell` | Footer and group-footer cells | `TcxTreeListFooterCellViewInfo` — `Node` (`Node.Level = -1` → footer, otherwise group footer), `Column`, `Text` |
| `OnCustomDrawIndentCell` | Indent area (tree lines, expand button, images) | `TcxTreeListIndentCellViewInfo` — `Node`, `Kind`, `Button`, `IsExpanded` |
| `OnCustomDrawIndicatorCell` | Node indicator | `TcxTreeListIndicatorCellViewInfo` — `Node`, `Kind` |
| `OnCustomDrawBackgroundCell` | Empty background | `TcxTreeListCustomCellViewInfo` |

Example — draw a bitmap behind data cells:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTreeList1CustomDrawDataCell(Sender: TcxCustomTreeList; ACanvas: TcxCanvas;
  AViewInfo: TcxTreeListEditCellViewInfo; var ADone: Boolean);
begin
  ACanvas.Canvas.Brush.Bitmap := Image1.Picture.Bitmap;
  ACanvas.Canvas.FillRect(AViewInfo.BoundsRect);
  SetBkMode(ACanvas.Canvas.Handle, TRANSPARENT);
  ACanvas.DrawTexT(AViewInfo.DisplayValue, AViewInfo.ContentRect, 0);
  ADone := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTreeList1CustomDrawDataCell(TcxCustomTreeList *Sender, TcxCanvas *ACanvas,
  TcxTreeListEditCellViewInfo *AViewInfo, bool &ADone)
{
  ACanvas->Canvas->Brush->Bitmap = Image1->Picture->Bitmap;
  ACanvas->Canvas->FillRect(AViewInfo->BoundsRect);
  SetBkMode(ACanvas->Canvas->Handle, TRANSPARENT);
  ACanvas->DrawTexT(AViewInfo->DisplayValue, AViewInfo->ContentRect, 0);
  ADone = true;
}
```

***

Example — color footers and group footers differently (default painting continues):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTreeList1CustomDrawFooterCell(Sender: TcxCustomTreeList; ACanvas: TcxCanvas;
  AViewInfo: TcxTreeListFooterCellViewInfo; var ADone: Boolean);
begin
  if AViewInfo.Node.Level = -1 then
    ACanvas.Brush.Color := $9988FE   // footer
  else
    ACanvas.Brush.Color := $D0FFD0;  // group footer
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTreeList1CustomDrawFooterCell(TcxCustomTreeList *Sender, TcxCanvas *ACanvas,
  TcxTreeListFooterCellViewInfo *AViewInfo, bool &ADone)
{
  ACanvas->Brush->Color = (AViewInfo->Node->Level == -1) ? (TColor)0x9988FE : (TColor)0xD0FFD0;
}
```

***

To paint only a background and keep the default text/editor drawing, fill the rect, set
`AViewInfo.Transparent := True` (data, preview, and footer cells), and leave `ADone = False`.

Header cells: call `cxApplyViewParams(ACanvas, AViewInfo.ViewParams)`, fill `BoundsRect`, `ACanvas.DrawTexT(AViewInfo.Text, AViewInfo.TextBounds, 0, True)`, and redraw the sort mark with `TcxTreeList(Sender).LookAndFeel.Painter.DrawSortingMark(ACanvas, AViewInfo.SortMarkBounds, AViewInfo.SortOrder = soAscending)` when `SortOrder <> soNone` (`soAscending`/`soNone` need `dxCore` in `uses`).

## Node Images and Hot-Tracking Events

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTreeList1GetNodeImageIndex(Sender: TcxCustomTreeList; ANode: TcxTreeListNode;
  AIndexType: TcxTreeListImageIndexType; var AIndex: TImageIndex);
begin
  if AIndexType in [tlitStateIndex, tlitOverlayStateIndex] then Exit;  // only regular images
  if ANode.Level = 0 then
    AIndex := Ord(ANode.Expanded)   // 0 = closed folder, 1 = open folder
  else
    AIndex := 4;
  if ANode.HotTrack then
    if ANode.Level = 0 then Inc(AIndex, 2) else Inc(AIndex);  // hot-tracked variants
end;

procedure TForm1.cxTreeList1HotTrackNode(Sender: TcxCustomTreeList; ANode: TcxTreeListNode;
  AShift: TShiftState; var ACursor: TCursor);
begin
  if ANode.Level = 1 then ACursor := crHandPoint else ACursor := crDefault;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTreeList1GetNodeImageIndex(TcxCustomTreeList *Sender, TcxTreeListNode *ANode,
  TcxTreeListImageIndexType AIndexType, TImageIndex &AIndex)
{
  if (AIndexType == tlitStateIndex || AIndexType == tlitOverlayStateIndex) return;
  AIndex = (ANode->Level == 0) ? (ANode->Expanded ? 1 : 0) : 4;
  if (ANode->HotTrack) AIndex += (ANode->Level == 0) ? 2 : 1;
}

void __fastcall TForm1::cxTreeList1HotTrackNode(TcxCustomTreeList *Sender, TcxTreeListNode *ANode,
  TShiftState AShift, TCursor &ACursor)
{
  ACursor = (ANode->Level == 1) ? crHandPoint : crDefault;
}
```

***

`OptionsBehavior.HotTrack := True` (default `False`) highlights the node under the mouse (`Styles.HotTrack`). Other appearance events: `OnGetNodeHeight`, `OnGetNodePreviewHeight`, `OnGetCellHint`, `OnGetLevelImages`.
