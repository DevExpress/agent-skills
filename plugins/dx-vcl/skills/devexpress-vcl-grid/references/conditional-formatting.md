# Conditional Formatting and Scrollbar Annotations — DevExpress ExpressQuantumGrid (VCL)

When you need to: color cells by value rules (highlight, data bars, color scales, icon sets, expressions) in code or in
the `.dfm`, or mark rows on the vertical scrollbar (scrollbar annotations). Styles, custom draw, and menus:
[style-and-appearance.md](style-and-appearance.md).

## Conditional Formatting

End users manage rules in the Rules Manager (`View.ConditionalFormatting.ShowRulesManagerDialog`;
"Use a formula" rules use expression syntax). Add a rule in code (rule classes in unit
`dxSpreadSheetConditionalFormattingRules`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSpreadSheetConditionalFormattingRules;

var
  ARule: TdxSpreadSheetConditionalFormattingRuleDataBar;
begin
  tvOrders.ConditionalFormatting.Add(tvOrdersPaymentAmount.Caption,
    TdxSpreadSheetConditionalFormattingRuleDataBar, ARule);
  ARule.BeginUpdate;
  try
    ARule.Style.PositiveBarColor := clGreen;
    ARule.Style.NegativeBarColor := clRed;
  finally
    ARule.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSpreadSheetConditionalFormattingRules.hpp"
#pragma link "dxSpreadSheetConditionalFormattingRules"

TdxSpreadSheetConditionalFormattingRuleDataBar *ARule;
tvOrders->ConditionalFormatting->Add(tvOrdersPaymentAmount->Caption,
  __classid(TdxSpreadSheetConditionalFormattingRuleDataBar), &ARule);
ARule->BeginUpdate();
try {
  ARule->Style->PositiveBarColor = clGreen;
  ARule->Style->NegativeBarColor = clRed;
}
__finally { ARule->EndUpdate(); }
```

***

`Add` overloads take the column **caption** (`tvOrdersPaymentAmount.Caption`) or the item index (`Column.Index`).
Rules are stored in the View's binary `ConditionalFormatting = {…}` `.dfm` property — add them in code (for
example, in `FormCreate`), never by hand in the `.dfm`. Other rule classes (same unit; all verified):

# [Delphi](#tab/tabid-delphi)
```delphi
// uses dxSpreadSheetConditionalFormattingRules, dxSpreadSheetConditionalFormattingIconSet;
var
  AScale: TdxSpreadSheetConditionalFormattingRuleThreeColorScale;
  ATop: TdxSpreadSheetConditionalFormattingRuleTopBottomValues;
  AAvg: TdxSpreadSheetConditionalFormattingRuleAboveOrBelowAverage;
  AIcons: TdxSpreadSheetConditionalFormattingRuleIconSet;
  ACellIs: TdxSpreadSheetConditionalFormattingRuleCellIs;
  AExpr: TdxSpreadSheetConditionalFormattingRuleExpression;
begin
  with tvSales.ConditionalFormatting do
  begin
    BeginUpdate;
    try
      Add(tvSalesProfit.Caption, TdxSpreadSheetConditionalFormattingRuleThreeColorScale, AScale);
      AScale.MinValue.Color := $6B69F8;          // TwoColorScale: MinValue/MaxValue only
      AScale.MiddleValue.Color := $84EBFF;
      AScale.MiddleValue.ValueType := cssvtPercentile;
      AScale.MaxValue.Color := $7BBE63;
      Add(tvSalesSales.Caption, TdxSpreadSheetConditionalFormattingRuleTopBottomValues, ATop);
      ATop.Direction := tbvdTop;                 // tbvdBottom
      ATop.ValueType := tbvvtPercent;            // tbvvtRank
      ATop.Value := 10;
      ATop.Style.Brush.BackgroundColor := $9CFFFF;
      Add(tvSalesSales.Caption, TdxSpreadSheetConditionalFormattingRuleAboveOrBelowAverage, AAvg);
      AAvg.ComparisonOperator := abacoBelowAverage;  // abacoAboveAverage (default), abacoAboveOrEqualAverage, ...
      AAvg.Style.Font.Color := clRed;
      Add(tvSalesShare.Caption, TdxSpreadSheetConditionalFormattingRuleIconSet, AIcons);
      AIcons.PresetName := ConditionalFormattingIconSet.Presets[0].Name; // Presets[I].Description = UI name
      Add(tvSalesSales.Caption, TdxSpreadSheetConditionalFormattingRuleCellIs, ACellIs);
      ACellIs.ComparisonOperator := cicoGreaterThan; // cicoBetween (+Expression2), cicoEqual, cicoLessThan, ...
      ACellIs.Expression := '300';
      ACellIs.Style.Font.Style := [fsBold];
      Add(tvSalesState.Caption, TdxSpreadSheetConditionalFormattingRuleExpression, AExpr);
      AExpr.Expression := '=[Profit]<0';         // formula over column captions
      AExpr.Style.Brush.BackgroundColor := clYellow;
    finally
      EndUpdate;
    end;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// #include "dxSpreadSheetConditionalFormattingRules.hpp", "dxSpreadSheetConditionalFormattingIconSet.hpp"
TdxSpreadSheetConditionalFormattingRuleThreeColorScale *AScale;
TdxSpreadSheetConditionalFormattingRuleTopBottomValues *ATop;
TdxSpreadSheetConditionalFormattingRuleAboveOrBelowAverage *AAvg;
TdxSpreadSheetConditionalFormattingRuleIconSet *AIcons;
TdxSpreadSheetConditionalFormattingRuleCellIs *ACellIs;
TdxSpreadSheetConditionalFormattingRuleExpression *AExpr;
TcxDataControllerConditionalFormatting *ACF = tvSales->ConditionalFormatting;
ACF->BeginUpdate();
try {
  ACF->Add(tvSalesProfit->Caption, __classid(TdxSpreadSheetConditionalFormattingRuleThreeColorScale), &AScale);
  AScale->MinValue->Color = TColor(0x6B69F8);
  AScale->MiddleValue->Color = TColor(0x84EBFF);
  AScale->MiddleValue->ValueType = cssvtPercentile;
  AScale->MaxValue->Color = TColor(0x7BBE63);
  ACF->Add(tvSalesSales->Caption, __classid(TdxSpreadSheetConditionalFormattingRuleTopBottomValues), &ATop);
  ATop->Direction = tbvdTop;
  ATop->ValueType = tbvvtPercent;
  ATop->Value = 10;
  ATop->Style->Brush->BackgroundColor = TColor(0x9CFFFF);
  ACF->Add(tvSalesSales->Caption, __classid(TdxSpreadSheetConditionalFormattingRuleAboveOrBelowAverage), &AAvg);
  AAvg->ComparisonOperator = abacoBelowAverage;
  AAvg->Style->Font->Color = clRed;
  ACF->Add(tvSalesShare->Caption, __classid(TdxSpreadSheetConditionalFormattingRuleIconSet), &AIcons);
  AIcons->PresetName = ConditionalFormattingIconSet()->Presets->Items[0]->Name;
  ACF->Add(tvSalesSales->Caption, __classid(TdxSpreadSheetConditionalFormattingRuleCellIs), &ACellIs);
  ACellIs->ComparisonOperator = cicoGreaterThan;
  ACellIs->Expression = "300";
  ACellIs->Style->Font->Style = TFontStyles() << fsBold;
  ACF->Add(tvSalesState->Caption, __classid(TdxSpreadSheetConditionalFormattingRuleExpression), &AExpr);
  AExpr->Expression = "=[Profit]<0";
  AExpr->Style->Brush->BackgroundColor = clYellow;
}
__finally { ACF->EndUpdate(); }
```

***

Data bar extras: `Style.FillMode := dbfmSolid` (`dbfmGradient` default), `Style.PositiveBarBorderColor`/
`NegativeBarBorderColor`. Manage rules: `ConditionalFormatting.RuleCount`, `Rules[I]` (`.Area` — a `TRect` of
item/record indexes), `Rules[I].Free` removes one, `Clear` removes all.

## Scrollbar Annotations

Marks on the vertical scrollbar (Table/Banded Views). `.dfm` (View block, verified): `ScrollbarAnnotations.Active =
True`, `ScrollbarAnnotations.ShowErrors = True` (cells with `OnValidateDrawValue` errors —
[editing.md](editing.md#different-editors-per-row-validation-icons-expression-editor)), `ShowSearchResults` (Find
Panel matches, `FindPanel.Behavior = fcbSearch`), `ShowFocusedRow`, `ShowSelectedRows`. Hint text per mark:
`OnGetScrollbarAnnotationHint`; jump between marks: `tv.GoToNextScrollbarAnnotation([dxErrorScrollbarAnnotationID],
AGoForward)`. Annotation kind IDs (`dxSelectedRowScrollbarAnnotationID`, `dxFocusedRowScrollbarAnnotationID`,
`dxSearchResultScrollbarAnnotationID`, `dxErrorScrollbarAnnotationID`) are in unit `dxScrollbarAnnotations`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvTasksGetScrollbarAnnotationHint(Sender: TcxCustomGridTableView;
  AAnnotationRowIndexLists: TdxScrollbarAnnotationRowIndexLists; var AHint: string);
var
  AList: TdxScrollbarAnnotationRowIndexList;
  ARowIndex: Integer;
begin
  AHint := '';
  if AAnnotationRowIndexLists.TryGetValue(dxErrorScrollbarAnnotationID, AList) then
    for ARowIndex in AList do   // indexes into ViewData.Rows
      AHint := AHint + VarToStr(tvTasks.ViewData.Rows[ARowIndex].Values[tvTasksName.Index]) + ' is late' + sLineBreak;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvTasksGetScrollbarAnnotationHint(TcxCustomGridTableView *Sender,
  TdxScrollbarAnnotationRowIndexLists *AAnnotationRowIndexLists, UnicodeString &AHint)
{
  AHint = "";
  TdxScrollbarAnnotationRowIndexList *AList;
  if (AAnnotationRowIndexLists->TryGetValue(dxErrorScrollbarAnnotationID, AList))
    for (int I = 0; I < AList->Count; I++)
      AHint += VarToStr(tvTasks->ViewData->Rows[AList->Items[I]]->Values[tvTasksName->Index]) + " is late\r\n";
}
```

***
