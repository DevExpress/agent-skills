# Customization Form, Context Menus, and Visual Elements — DevExpress ExpressQuantumTreeList (VCL)

## When You Need This

- Customization form, built-in context menus, hints, scrollbar annotations, visual-element API

## Customization Form

End users drag band/column headers onto this form to hide them (`Visible` becomes `False`) and back to show them. `Options.Hidden := True` removes an item from the customization form. Opened from the column header context menu or in code:

# [Delphi](#tab/tabid-delphi)
```delphi
cxTreeList1.OptionsView.SimpleCustomizeBox := False;  // True = single list instead of Bands/Columns tabs
cxTreeList1.Customizing.MakeColumnPageVisible;        // or MakeBandPageVisible
cxTreeList1.Customizing.Visible := True;
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->OptionsView->SimpleCustomizeBox = false;
cxTreeList1->Customizing->MakeColumnPageVisible();
cxTreeList1->Customizing->Visible = true;
```

***

Also: `Customizing.RowCount` (form height in rows, default 10), `OnCustomizationFormVisibleChanged`. Permissions: [columns-and-bands.md](columns-and-bands.md#end-user-layout-customization).

## Context Menus

`TreeList.PopupMenus` exposes `ColumnHeaderMenu` (sorting, best fit, footer/group-footer visibility, customization form, remove column), `FooterMenu`, and `GroupFooterMenu` (summary kind per column). Each has `UseBuiltInMenu` (**default `False`** — set `True` to enable the built-in menu), `PopupMenu` (your own menu instead), `Items` (header/footer menus: which commands to show), `OnPopup`, and `OnClick`. Footer menus appear only when the corresponding footer is visible.

# [Delphi](#tab/tabid-delphi)
```delphi
cxTreeList1.PopupMenus.ColumnHeaderMenu.UseBuiltInMenu := True;
cxTreeList1.PopupMenus.FooterMenu.UseBuiltInMenu := True;
cxTreeList1.PopupMenus.GroupFooterMenu.UseBuiltInMenu := True;
```

# [C++](#tab/tabid-cpp)
```cpp
cxTreeList1->PopupMenus->ColumnHeaderMenu->UseBuiltInMenu = true;
cxTreeList1->PopupMenus->FooterMenu->UseBuiltInMenu = true;
cxTreeList1->PopupMenus->GroupFooterMenu->UseBuiltInMenu = true;
```

***

## Hints

`OptionsBehavior.CellHints := True` shows truncated cell text in a hint; `OptionsBehavior.HeaderHints := True`
does the same for headers (`HintHidePause` = display time in ms). Supply custom hint text with
`OnGetCellHint(Sender: TcxCustomTreeList; ACell: TObject; var AText: string; var ANeedShow: Boolean)`; `ACell` is
a view info — `TcxTreeListColumnHeaderCellViewInfo` (`Column`) or `TcxTreeListEditCellViewInfo` (`Node`,
`Column`) (verified):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTreeList1GetCellHint(Sender: TcxCustomTreeList; ACell: TObject;
  var AText: string; var ANeedShow: Boolean);
begin
  if ACell is TcxTreeListColumnHeaderCellViewInfo then
  begin
    AText := 'Sort or filter by ' + TcxTreeListColumnHeaderCellViewInfo(ACell).Column.Caption.Text;
    ANeedShow := True;
  end
  else if (ACell is TcxTreeListEditCellViewInfo) and
    (TcxTreeListEditCellViewInfo(ACell).Column = clnIcon) then
  begin
    AText := TcxTreeListEditCellViewInfo(ACell).Node.Texts[clnDescription.ItemIndex];
    ANeedShow := AText <> '';
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTreeList1GetCellHint(TcxCustomTreeList *Sender, TObject *ACell,
  String &AText, bool &ANeedShow)
{
  if (TcxTreeListColumnHeaderCellViewInfo *AHeader = dynamic_cast<TcxTreeListColumnHeaderCellViewInfo*>(ACell)) {
    AText = "Sort or filter by " + AHeader->Column->Caption->Text;
    ANeedShow = true;
  }
  else if (TcxTreeListEditCellViewInfo *ACellInfo = dynamic_cast<TcxTreeListEditCellViewInfo*>(ACell)) {
    if (ACellInfo->Column == clnIcon) {
      AText = ACellInfo->Node->Texts[clnDescription->ItemIndex];
      ANeedShow = !AText.IsEmpty();
    }
  }
}
```

***

## Scrollbar Annotations

Marks on the vertical scrollbar for the focused node, selected nodes, find-panel matches, and cells with
validation errors (`OnValidateDrawValue`, [columns-and-bands.md](columns-and-bands.md#calculated-expression-columns)).
`TreeList.ScrollbarAnnotations`: `Active` (default `False`), `ShowFocusedRow`, `ShowSelectedRows`,
`ShowSearchResults`, `ShowErrors` (all default `True`), `CustomAnnotations` (collection). Search-result marks need
`FindPanel.Behavior = fcbSearch` (filter mode hides non-matches). In the `.dfm` (verified):

```dfm
    FindPanel.Behavior = fcbSearch
    FindPanel.DisplayMode = fpdmAlways
    ScrollbarAnnotations.Active = True
    ScrollbarAnnotations.ShowSelectedRows = False
    ScrollbarAnnotations.CustomAnnotations = <
      item
        Color = -65536
      end>
    OnGetScrollbarAnnotationHint = cxTreeList1GetScrollbarAnnotationHint
    OnPopulateCustomScrollbarAnnotationRowIndexList = cxTreeList1PopulateCustomScrollbarAnnotationRowIndexList
```

Unit `dxScrollbarAnnotations` declares the kind IDs (`dxFocusedRowScrollbarAnnotationID`,
`dxSelectedRowScrollbarAnnotationID`, `dxSearchResultScrollbarAnnotationID`, `dxErrorScrollbarAnnotationID`;
custom annotations use their collection index) and the list types. Row indexes are indexes into
`TreeList.AbsoluteVisibleItems`. Custom annotation items: `Color` (`TdxAlphaColor`, ARGB: `-65536` =
`$FFFF0000` = opaque red), `Alignment` (`saaNear`, `saaCenter`, `saaFar`, `saaClient`), `Width`,
`MinHeight`/`MaxHeight`, `Offset`, `Visible`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxScrollbarAnnotations;

// Custom annotation 0: mark nodes with Quantity = 0
procedure TForm1.cxTreeList1PopulateCustomScrollbarAnnotationRowIndexList(Sender: TObject;
  AAnnotationIndex: Integer; ARowIndexList: TdxScrollbarAnnotationRowIndexList);
var
  I: Integer;
begin
  for I := 0 to cxTreeList1.AbsoluteVisibleCount - 1 do
    if cxTreeList1.AbsoluteVisibleItems[I].Values[clnQty.ItemIndex] = 0 then
      ARowIndexList.Add(I);
end;

// Hint over annotation marks
procedure TForm1.cxTreeList1GetScrollbarAnnotationHint(Sender: TObject;
  AAnnotationRowIndexLists: TdxScrollbarAnnotationRowIndexLists; var AHint: string);
var
  AList: TdxScrollbarAnnotationRowIndexList;
  AIndex: Integer;
begin
  AHint := '';
  if AAnnotationRowIndexLists.TryGetValue(dxErrorScrollbarAnnotationID, AList) then
    for AIndex in AList do
      AHint := AHint + cxTreeList1.AbsoluteVisibleItems[AIndex].Texts[clnName.ItemIndex] + sLineBreak;
end;

// F2 / Shift+F2: jump to the next/previous error
procedure TForm1.cxTreeList1KeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_F2 then
    cxTreeList1.GoToNextScrollbarAnnotation([dxErrorScrollbarAnnotationID], not (ssShift in Shift));
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxScrollbarAnnotations.hpp"

void __fastcall TForm1::cxTreeList1PopulateCustomScrollbarAnnotationRowIndexList(TObject *Sender,
  int AAnnotationIndex, TdxScrollbarAnnotationRowIndexList *ARowIndexList)
{
  for (int I = 0; I < cxTreeList1->AbsoluteVisibleCount; I++)
    if (cxTreeList1->AbsoluteVisibleItems[I]->Values[clnQty->ItemIndex] == 0)
      ARowIndexList->Add(I);
}

void __fastcall TForm1::cxTreeList1GetScrollbarAnnotationHint(TObject *Sender,
  TdxScrollbarAnnotationRowIndexLists *AAnnotationRowIndexLists, String &AHint)
{
  AHint = "";
  TdxScrollbarAnnotationRowIndexList *AList;
  if (AAnnotationRowIndexLists->TryGetValue(dxErrorScrollbarAnnotationID, AList))
    for (int I = 0; I < AList->Count; I++)
      AHint += cxTreeList1->AbsoluteVisibleItems[AList->Items[I]]->Texts[clnName->ItemIndex] + sLineBreak;
}

void __fastcall TForm1::cxTreeList1KeyDown(TObject *Sender, WORD &Key, TShiftState Shift)
{
  if (Key == VK_F2) {
    TdxScrollbarAnnotationKinds AKinds;
    AKinds << dxErrorScrollbarAnnotationID;
    cxTreeList1->GoToNextScrollbarAnnotation(AKinds, !Shift.Contains(ssShift));
  }
}
```

***

`GoToNextScrollbarAnnotation(AKinds: TdxScrollbarAnnotationKinds = all; AGoForward: Boolean = True;
AGoOnCycle: Boolean = False): Boolean` focuses the next marked node.

## Visual Elements Catalog

| Element | Key API |
|---|---|
| Band / Band Header | `TcxTreeListBand` (`Caption`, `Position`, `FixedKind`, `Options`, `Styles.Header`), `OptionsView.Bands`, `OnCustomDrawBandHeaderCell` |
| Column Header | `Column.Caption`, `Column.Position`, `OptionsView.Headers`, `Styles.ColumnHeader`, `OnCustomDrawHeaderCell` |
| Data Cell | `Node.Values`/`Texts`, `Column.Properties`, `Column.OnGetDisplayText`, `OnCustomDrawDataCell` |
| Node | `TcxTreeListNode` — [nodes-values-and-selection.md](nodes-values-and-selection.md) |
| Node Indicator | Focus arrow / selection marks; `OptionsView.Indicator`, `Styles.Indicator`, `OnCustomDrawIndicatorCell` |
| Expand Button / Indent Cell | `OptionsView.ShowRoot`/`Buttons`, `Band.Expandable`, `Styles.OnGetNodeIndentStyle`, `OnCustomDrawIndentCell` |
| Footer / Group Footer (cells) | `OptionsView.Footer`/`GroupFooters`, `Column.Options.Footer`/`GroupFooter`, `Styles.Footer`/`ColumnFooter`, `OnCustomDrawFooterCell` |
| Preview | `TreeList.Preview` (`Column`, `Visible`), `Styles.Preview`, `OnCustomDrawPreviewCell` |
| Navigator | `Navigator.Visible`, `Navigator.Buttons` (incl. `Filter`), `Navigator.InfoPanel`, `OptionsView.NavigatorOffset`, `Styles.Navigator` |
| Find Panel | `FindPanel` — [sorting-filtering-and-search.md](sorting-filtering-and-search.md#find-panel) |
| Scrollbar Annotations | `ScrollbarAnnotations` — [Scrollbar Annotations](#scrollbar-annotations) |
| Quick Band/Column Customization Button | `OptionsCustomizing.BandsQuickCustomization` / `ColumnsQuickCustomization` (default `False`) |

Hit testing: `TreeList.HitTest` (`HitNode`, `HitColumn`, `HitBand`, `HitAtNode`, `HitAtButton`, `HitAtColumnHeader`, `HitAtFooter`, ...).
