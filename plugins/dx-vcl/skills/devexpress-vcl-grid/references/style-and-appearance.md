# Style and Appearance — DevExpress ExpressQuantumGrid (VCL)

Style sheets and per-column styles, look and feel, custom-drawing cells, and the grid's built-in
menus and customization tools. The app-wide skin and palette, skin registration, and high DPI belong to the
`devexpress-vcl-appearance` skill.

Event-parameter classes: `TcxCanvas` (`cxGraphics`); `TcxCustomGridTableView`, `TcxCustomGridTableItem`,
`TcxCustomGridRecord`, `TcxGridTableDataCellViewInfo` (`cxGridCustomTableView`); `TcxStyle` (`cxStyles`).

## When You Need This

- Styles, look and feel, custom draw, popup menus, navigator

## Style Repository and Style Sheets

`TcxStyleRepository` (unit `cxStyles`) houses a collection of `TcxStyle` objects (`Color`,
`TextColor`, `Font`). A single style is assignable to, for example, `Columns[0].Styles.Content`.
Create every style in a repository: `CreateItem(TcxStyle)` in code, or a nested block in the `.dfm`
([design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)). A `TcxStyle` block outside a
repository block raises an access violation when the form loads.

Style sheet classes: `TcxGridTableViewStyleSheet`, `TcxGridBandedTableViewStyleSheet`,
`TcxGridCardViewStyleSheet`, `TcxGridLayoutViewStyleSheet` (all descend from
`TcxCustomStyleSheet`). Apply through the View's `Styles.StyleSheet`:

# [Delphi](#tab/tabid-delphi)
```delphi
tvCustomers.Styles.StyleSheet := GridTableViewStyleSheetDevExpress;
```

# [C++](#tab/tabid-cpp)
```cpp
tvCustomers->Styles->StyleSheet = GridTableViewStyleSheetDevExpress;
```

***

## Setting Appearance in Code

Three mechanisms: Look And Feel, Styles, and Custom Draw.

**Look and feel:**

# [Delphi](#tab/tabid-delphi)
```delphi
cxGrid1.LookAndFeel.Kind := lfFlat; // lfStandard / lfFlat / lfUltraFlat / lfOffice11
```

# [C++](#tab/tabid-cpp)
```cpp
cxGrid1->LookAndFeel->Kind = lfFlat;
```

***

**Per-column style:**

# [Delphi](#tab/tabid-delphi)
```delphi
AFirstColumnStyle := cxStyleRepository1.CreateItem(TcxStyle) as TcxStyle;  // Repository from the .dfm or TcxStyleRepository.Create(Self)
AFirstColumnStyle.Color := clAqua;
AFirstColumnStyle.TextColor := clBlue;
tvItems.Columns[0].Styles.Content := AFirstColumnStyle;
```

# [C++](#tab/tabid-cpp)
```cpp
AFirstColumnStyle = dynamic_cast<TcxStyle*>(cxStyleRepository1->CreateItem(__classid(TcxStyle)));
AFirstColumnStyle->Color = clAqua;
AFirstColumnStyle->TextColor = clBlue;
tvItems->Columns[0]->Styles->Content = AFirstColumnStyle;
```

***

**Dynamic per-cell styling** through `Styles.OnGetContentStyle` (View level; also available at item
level) and `Styles.OnGetGroupStyle` for group rows:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvCountriesStylesGetContentStyle(Sender: TcxCustomGridTableView;
  ARecord: TcxCustomGridRecord; AItem: TcxCustomGridTableItem; var AStyle: TcxStyle);
begin
  if ARecord.Values[tvCountriesPopulation.Index] > 10000000 then
    AStyle := AYellowStyle;  // A TcxStyle created once (e.g., in FormCreate)
end;
// OnGetGroupStyle: (Sender: TcxGridTableView; ARecord: TcxCustomGridRecord; ALevel: Integer; var AStyle: TcxStyle)
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvCountriesStylesGetContentStyle(
      TcxCustomGridTableView *Sender, TcxCustomGridRecord *ARecord,
      TcxCustomGridTableItem *AItem, TcxStyle *&AStyle)
{
  if (ARecord->Values[tvCountriesPopulation->Index] > 10000000)
    AStyle = AYellowStyle;
}
// OnGetGroupStyle: (TcxGridTableView *Sender, TcxCustomGridRecord *ARecord, int ALevel, TcxStyle *&AStyle)
```

***

Skins layer underneath `LookAndFeel`/`Styles`: the grid follows the application skin
(`devexpress-vcl-appearance` skill), or `LookAndFeel.NativeStyle := False` + `LookAndFeel.SkinName` gives it its own.
For `ScrollbarMode`/`ScrollMode` (hybrid/smooth scrollbars), use the MCP.
`Styles.UseOddEvenStyles` toggles odd/even row styling; `LookAndFeel.NativeStyle := True` overrides `Kind`.

## Custom Draw

`OnCustomDrawCell` (owned by both `TcxCustomGridTableItem` and `TcxCustomGridTableView`; type
`TcxGridTableDataCellCustomDrawEvent`) and `OnCustomDrawGroupCell` (owned by `TcxGridTableView`;
type `TcxGridTableCellCustomDrawEvent`) both pass `Sender`, `ACanvas: TcxCanvas`, a View-info
parameter, and `var ADone: Boolean` (set `True` to suppress the built-in draw routine):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.cxGrid1TableView1CustomDrawCell(Sender: TcxCustomGridTableView;
  ACanvas: TcxCanvas; AViewInfo: TcxGridTableDataCellViewInfo; var ADone: Boolean);
var
  AString: string;
  ARect: TRect;
begin
  if AViewInfo.Item.Caption = 'Names' then
  begin
    AString := AViewInfo.Item.Caption + ', Row ' + IntToStr(AViewInfo.GridRecord.Index);
    ARect := AViewInfo.Bounds;
    ARect.Left := ARect.Left + 5;
    ARect.Right := ARect.Left + ACanvas.TextWidth(AString);
    if AViewInfo.GridRecord.Values[cxGrid1DBTableView1Groups.Index] = 'Group1' then
      ACanvas.FillRect(AViewInfo.Bounds, clRed)
    else
      ACanvas.FillRect(AViewInfo.Bounds, clGreen);
    ACanvas.DrawTexT(AString, ARect, 0, True);
    ADone := True; // Disables the built-in cell draw routine
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::cxGrid1TableView1CustomDrawCell(TcxCustomGridTableView *Sender,
  TcxCanvas *ACanvas, TcxGridTableDataCellViewInfo *AViewInfo, bool &ADone)
{
  UnicodeString AString;
  TRect ARect;

  if(AViewInfo->Item->Caption == "Names")
  {
    AString = AViewInfo->Item->Caption + ", Row " + IntToStr(AViewInfo->GridRecord->Index);
    ARect = AViewInfo->Bounds;
    ARect.Left = ARect.Left + 5;
    ARect.Right = ARect.Left + ACanvas->TextWidth(AString);
    if(AViewInfo->GridRecord->Values[cxGrid1DBTableView1Groups->Index] == "Group1")
      ACanvas->FillRect(AViewInfo->Bounds, clRed);
    else
      ACanvas->FillRect(AViewInfo->Bounds, clGreen);
    ACanvas->DrawTexT(AString, ARect, 0, true);
    ADone = true; // Disables built-in cell draw routines
  }
}
```

***

`DrawTexT` is the declared casing (it matters in C++). **Performance**: the custom-draw handler may fire very often. Avoid time-consuming calculations —
rely only on cached/pre-calculated values, not fresh dataset or data controller queries. Do not
perform dataset-level operations inside `OnCustomDrawCell` — they can move focus and trigger other
notifications, causing an infinite loop.

**Draw the default cell, then add to it** (for example, an icon or marker over the value) — paint the
background and the cell's editor view info yourself, then overlay; and **row numbers in the indicator**
(`OptionsView.Indicator = True`, `OptionsView.IndicatorWidth = 40`). Both verified:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.tvOrdersAmountCustomDrawCell(Sender: TcxCustomGridTableView; ACanvas: TcxCanvas;
  AViewInfo: TcxGridTableDataCellViewInfo; var ADone: Boolean);
var
  R: TRect;
begin
  ACanvas.FillRect(AViewInfo.Bounds, AViewInfo.Params.Color);
  AViewInfo.EditViewInfo.Paint(ACanvas);     // default text/editor content
  R := AViewInfo.Bounds;
  R.Left := R.Right - 6;
  if AViewInfo.Value > 1000 then
    ACanvas.FillRect(R, clRed);              // overlay marker
  ADone := True;
end;

procedure TForm1.tvOrdersCustomDrawIndicatorCell(Sender: TcxGridTableView; ACanvas: TcxCanvas;
  AViewInfo: TcxCustomGridIndicatorItemViewInfo; var ADone: Boolean);
begin
  if AViewInfo is TcxGridIndicatorRowItemViewInfo then
  begin
    ACanvas.FillRect(AViewInfo.Bounds, clBtnFace);
    ACanvas.DrawTexT(IntToStr(TcxGridIndicatorRowItemViewInfo(AViewInfo).GridRecord.Index + 1),
      AViewInfo.ContentBounds, cxAlignCenter);
    ADone := True;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::tvOrdersAmountCustomDrawCell(TcxCustomGridTableView *Sender, TcxCanvas *ACanvas,
  TcxGridTableDataCellViewInfo *AViewInfo, bool &ADone)
{
  ACanvas->FillRect(AViewInfo->Bounds, AViewInfo->Params.Color);
  AViewInfo->EditViewInfo->Paint(ACanvas);
  TRect R = AViewInfo->Bounds;
  R.Left = R.Right - 6;
  if (AViewInfo->Value > 1000)
    ACanvas->FillRect(R, clRed);
  ADone = true;
}

void __fastcall TForm1::tvOrdersCustomDrawIndicatorCell(TcxGridTableView *Sender, TcxCanvas *ACanvas,
  TcxCustomGridIndicatorItemViewInfo *AViewInfo, bool &ADone)
{
  if (TcxGridIndicatorRowItemViewInfo *ARowInfo = dynamic_cast<TcxGridIndicatorRowItemViewInfo*>(AViewInfo)) {
    ACanvas->FillRect(AViewInfo->Bounds, clBtnFace);
    ACanvas->DrawTexT(IntToStr(ARowInfo->GridRecord->Index + 1), AViewInfo->ContentBounds, cxAlignCenter);
    ADone = true;
  }
}
```

***

Useful view-info members in cell handlers: `AViewInfo.Value`, `AViewInfo.Item`, `AViewInfo.GridRecord`,
`AViewInfo.RecordViewInfo.HotTracked`, `AViewInfo.Params` (resolved style: `Color`, `TextColor`, `Font`).
Repaint one cell after external state changes with `View.ViewData.Records[I].Invalidate(AColumn)`.
Header styling per column: `Styles.OnGetHeaderStyle` (`AColumn` may be `nil`) — signatures in [events.md](events.md).

Other named custom-draw events: `OnCustomDrawBandHeader`, `OnCustomDrawFooterCell`,
`OnCustomDrawHeader`/`OnCustomDrawColumnHeader`, `OnCustomDrawPartBackground`,
`OnCustomDrawGroupSummaryCell`, `OnCustomDrawIndicatorCell`, and Chart-View-specific
`OnCustomDrawLegend`/`OnCustomDrawPlot` — signatures and a footer-alignment sample in
[events.md](events.md#custom-draw-events).

### Custom painters

For elements with no dedicated custom-draw event, override the ViewInfo/painter classes directly.
Naming convention: `GetXXXViewInfoClass` methods return ViewInfo classes; a ViewInfo class's
`GetPainterClass` returns the painter class. Example: derive `TcxGridMasterDataRowViewInfo` and
`TcxGridMasterDataRowPainter` (overriding `DrawExpandButtonCell`) to custom-paint a master row's
expand button, wiring them in through overridden `TcxGridMasterDataRow.GetViewInfoClass`,
`TcxGridViewData.GetRecordClass`, and `TcxGridTableView.GetViewDataClass`.

## Grid Menus and Customization

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGridPopupMenu;

tvEmployees.OptionsCustomize.ColumnsQuickCustomization := True; // Column checklist button
tvEmployees.Navigator.Visible := True;                          // View Navigator
tvEmployees.Navigator.InfoPanel.Visible := True;                // "Record N of M"
cxGridPopupMenu1.Grid := cxGrid1;  // TcxGridPopupMenu: built-in header/footer/group menus
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGridPopupMenu.hpp"
#pragma link "cxGridPopupMenu"

tvEmployees->OptionsCustomize->ColumnsQuickCustomization = true;
tvEmployees->Navigator->Visible = true;
tvEmployees->Navigator->InfoPanel->Visible = true;
cxGridPopupMenu1->Grid = cxGrid1;
```

***

| Element | Description |
|---|---|
| **Built-in popup menus** (`TcxGridPopupMenu`, `UseBuiltInPopupMenus`) | Column header (sort, group, best fit, field chooser, expression editor…), footer (summary kind), Group By box, group row menus; attach your own `TPopupMenu`s per grid element through `PopupMenus` |
| **Quick Column / Band Customization** | `OptionsCustomize.ColumnsQuickCustomization` / `BandsQuickCustomization` |
| **Customization Form** | Drag columns/bands/rows (Chart: series/data groups) to hide/show; `Controller.Customization := True`; form object `Controller.CustomizationForm` |
| **View Navigator** (`TcxGridViewNavigator`) | Navigate/insert/delete/filter buttons; `Navigator.Visible`, `Navigator.InfoPanel.Visible` |

**Navigator in the `.dfm`** (View block, verified): `Navigator.Visible = True`, `Navigator.InfoPanel.Visible = True`,
`Navigator.Buttons.Insert.Visible = False` (one line per button: `First`, `PriorPage`, `Prior`, `Next`, `NextPage`,
`Last`, `Insert`, `Append`, `Delete`, `Edit`, `Post`, `Cancel`, `Refresh`, `SaveBookmark`, `GotoBookmark`, `Filter`),
`OptionsBehavior.NavigatorHints = True`, `OptionsView.NavigatorOffset = 100` (gap to the horizontal scrollbar); custom
buttons and `OnButtonClick`: [find-panel-and-navigation.md](find-panel-and-navigation.md#view-navigator-and-custom-buttons). An
**external** navigator bound to the grid's focused View: `TcxNavigator` (unit `cxNavigator`) with `Control = cxGrid1`
(its buttons, info panel, and custom buttons: the DevExpress Documentation MCP).

**Built-in popup menu control**: `TcxGridPopupMenu.OnPopup(ASenderMenu: TComponent; AHitTest: TcxCustomGridHitTest;
X, Y: Integer; var AllowPopup: Boolean)` fires before any menu; `ASenderMenu` is the menu about to show (a
`TPopupMenu` for built-in menus — find and hide an item there), `AHitTest.HitTestCode` tells the element
(`htColumnHeader`, `htGroupByBox`, `htRecord`…). Replace the menu of one element with your own:
`cxGridPopupMenu1.RegisterPopupMenu(MyHeaderMenu, [gvhtColumnHeader], TcxGridOnPopupProc(nil), tvOrders)` (any
`TPopupMenu`/`TdxBarPopupMenu`; unit `cxGridCustomPopupMenu` for `gvht*`); in its handler, the clicked column is
`TcxGridColumnHeaderHitTest(AHitTest).Column`.

Managing built-in menus in depth (adding custom items): define a `TcxGridHeaderPopupMenuOperation`
descendant, extend a `TcxGridHeaderPopupMenuOperations` descendant, wrap it in a
`TcxGridStdHeaderMenu` descendant overriding `GetOperationsClass`, and register it with
`RegisterPopupMenuClass` in the unit's `initialization` section.

## Conditional Formatting and Scrollbar Annotations

Conditional formatting rules (all rule types, code and `.dfm`) and scrollbar annotations:
[conditional-formatting.md](conditional-formatting.md).

## Options Hierarchy

The View option sets (`OptionsView`, `OptionsSelection`, `OptionsCustomize`, …) and an option catalog with values:
[table-view-options.md](table-view-options.md).
