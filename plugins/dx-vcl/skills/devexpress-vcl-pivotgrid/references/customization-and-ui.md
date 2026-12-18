# Customization, Context Menus, Appearance & End-User UI — DevExpress ExpressPivotGrid (VCL)

All types are in unit `cxCustomPivotGrid`.

## When You Need This

- Context menus, summary type menu, customization form and advanced field list, compact layout, end-user restrictions
- Save/restore the layout: [save-restore-layout.md](save-restore-layout.md)

## Built-in context menus

| Menu (`PopupMenus.`) | Invoked on | Built-in items | Item availability |
|---|---|---|---|
| `FieldHeaderMenu` (`TcxPivotGridFieldHeaderMenu`) | Field header | Hide, Order, Show Field List, calculation options | `Items`; `OptionsCustomize.Hiding`/`Moving`/`QuickCustomization`, `OptionsDataField.Moving` |
| `HeaderAreaMenu` (`TcxPivotGridHeaderAreaMenu`) | Header area | Show Prefilter Dialog, Show/Hide Field List | `OptionsCustomize.QuickPrefiltering`/`QuickCustomization` |
| `GroupValueMenu` (`TcxPivotGridGroupValueMenu`) | Grouping value | Expand/Collapse, Expand All/Collapse All | `Items` |

To show your own `TPopupMenu` instead: set `PopupMenus.<Menu>.PopupMenu` and `UseBuiltInMenu := False`
(default `True`). To extend a built-in menu, handle `PopupMenus.OnPopup` (add items) and
`PopupMenus.OnClick` (handle clicks). The Order item is always hidden for field groups.

### Add a custom item to the field header menu

# [Delphi](#tab/tabid-delphi)
```delphi
type
  TcxPivotGridCustomPopupMenuAccess = class(TcxPivotGridCustomPopupMenu);
const
  customPopupMenuItem = 100; // Tag of the custom item

procedure TMyForm.DBPivotGridPopupMenusPopup(Sender: TcxCustomPivotGrid;
  ABuiltInMenu: TcxPivotGridCustomPopupMenu; var AHandled: Boolean);
begin
  if ABuiltInMenu is TcxPivotGridFieldHeaderMenu then
    with TcxPivotGridCustomPopupMenuAccess(ABuiltInMenu) do
    begin
      CreateSeparator(Root);
      CreateSubItem(Root, 'Custom Menu Item', customPopupMenuItem, True);
    end;
  // Leave AHandled unchanged so the modified built-in menu is shown
end;

procedure TMyForm.DBPivotGridPopupMenusClick(Sender: TcxCustomPivotGrid;
  AItem: TMenuItem; var AHandled: Boolean);
begin
  if Sender.HitTest.HitAtField and (AItem.Tag = customPopupMenuItem) then
    TcxPivotGridField(Sender.HitTest.Field).CollapseAll;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h — expose the protected helpers
class TcxPivotGridCustomPopupMenuAccess : public Cxcustompivotgrid::TcxPivotGridCustomPopupMenu
{
  typedef Cxcustompivotgrid::TcxPivotGridCustomPopupMenu inherited;
public:
  Menus::TMenuItem* __fastcall CreateSeparatorEx(Menus::TMenuItem* AOwner);
  Menus::TMenuItem* __fastcall CreateSubItemEx(Menus::TMenuItem* AOwner, const String ACaption, int ACommand, bool AEnabled = true);
  __property Root;
};
static const Shortint customPopupMenuItem = 0x64;

// Unit1.cpp
Menus::TMenuItem* __fastcall TcxPivotGridCustomPopupMenuAccess::CreateSeparatorEx(Menus::TMenuItem* AOwner)
{
  return CreateSeparator(AOwner);
}
Menus::TMenuItem* __fastcall TcxPivotGridCustomPopupMenuAccess::CreateSubItemEx(
  Menus::TMenuItem* AOwner, const String ACaption, int ACommand, bool AEnabled)
{
  return CreateSubItem(AOwner, ACaption, ACommand, AEnabled);
}
void __fastcall TMyForm::DBPivotGridPopupMenusPopup(TcxCustomPivotGrid *Sender,
  TcxPivotGridCustomPopupMenu *ABuiltInMenu, bool &AHandled)
{
  if (dynamic_cast<TcxPivotGridFieldHeaderMenu *>(ABuiltInMenu) != NULL) {
    TcxPivotGridCustomPopupMenuAccess *APopupMenu = (TcxPivotGridCustomPopupMenuAccess *)ABuiltInMenu;
    APopupMenu->CreateSeparatorEx(APopupMenu->Root);
    APopupMenu->CreateSubItemEx(APopupMenu->Root, "Custom Menu Item", customPopupMenuItem, true);
  }
}
void __fastcall TMyForm::DBPivotGridPopupMenusClick(TcxCustomPivotGrid *Sender,
  TMenuItem *AItem, bool &AHandled)
{
  if (Sender->HitTest->HitAtField && (AItem->Tag == customPopupMenuItem))
    ((TcxPivotGridField *)Sender->HitTest->Field)->CollapseAll();
}
```

***

### Field header menu items and runtime summary change

`PopupMenus.FieldHeaderMenu.Items` (`TcxPivotGridFieldHeaderPopupMenuItems`) picks the built-in items:
`fpmiHide`, `fpmiOrder`, `fpmiFieldList` (default set) plus `fpmiSummaryType` — a summary-type submenu shown for
data fields, so end-users switch a data field's `SummaryType` at run time. `FieldHeaderMenu.SummaryItems`
(`TcxPivotGridSummaryTypes`, default `[stCount, stSum, stMin, stMax, stAverage]`) lists the offered types.
Grid-level `OnLayoutChanged` (`TNotifyEvent`) fires after such a change — e.g. rewrite the caption:

Verified `.dfm`:

```dfm
    PopupMenus.FieldHeaderMenu.Items = [fpmiHide, fpmiOrder, fpmiFieldList, fpmiSummaryType]
    PopupMenus.FieldHeaderMenu.SummaryItems = [stCount, stSum, stMin, stMax, stAverage, stCountDistinct]
    OnLayoutChanged = cxPivotGrid1LayoutChanged
```

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.cxPivotGrid1LayoutChanged(Sender: TObject);
const
  SummaryNames: array[TcxPivotGridSummaryType] of string = ('Count', 'Sum', 'Min', 'Max', 'Average',
    'StdDev', 'StdDevP', 'Variance', 'VarianceP', 'Custom', 'CountDistinct');
begin
  pgfAmount.Caption := 'Amount (' + SummaryNames[pgfAmount.SummaryType] + ')';
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::cxPivotGrid1LayoutChanged(TObject *Sender)
{
  static const char* SummaryNames[] = {"Count", "Sum", "Min", "Max", "Average",
    "StdDev", "StdDevP", "Variance", "VarianceP", "Custom", "CountDistinct"};
  pgfAmount->Caption = String("Amount (") + SummaryNames[pgfAmount->SummaryType] + ")";
}
```

***

To offer one switchable data field instead of several fixed ones, bind several fields to the same dataset
field with different `SummaryType`s and show/hide them (`Visible` + `Hidden`).

## End-user customization rights

| Property | Default | Effect when `False` |
|---|---|---|
| `OptionsCustomize.Hiding` | `True` | Fields cannot be hidden ("Hide" item disabled, drag-out ignored) |
| `OptionsCustomize.Moving` / `Field.Options.Moving` | `True` | Fields cannot be dragged/reordered |
| `OptionsCustomize.Sizing` / `Field.Options.Sizing` | `True` | Columns cannot be resized |
| `OptionsCustomize.Sorting` / `Filtering` (+ `Field.Options.*`) | `True` | See [grouping-sorting-filtering.md](grouping-sorting-filtering.md#end-user-filteringsorting-rights) |
| `Field.AllowedAreas` | all | Restricts drop areas |
| `Field.Hidden` | `False` | `True` removes a hidden field from the customization form |

`Customization.Visible := True` shows the customization form (field list); end-users drag hidden
fields from it, double-click them, or use its **Add To** button.

## Customization form (field list)

| `Customization.` member | Description |
|---|---|
| `Visible` (public) | Show/hide the form; the grid's `OnCustomization` (`TNotifyEvent`) fires on every change |
| `FormStyle` (published) | `cfsDefault` (hidden-field list) \| `cfsAdvanced` (Excel-style: field list with check boxes + Filter/Column/Row/Data area boxes) |
| `AvailableFieldsSorted` (published) | Default `False`; `True` sorts the field list alphabetically |
| `Site` (published, `TWinControl`) | Docks the form into a container (panel/group box) instead of a floating window; `nil` = floating |
| `Form` (public) | The form instance (exists after `Visible := True`); cast to `TcxPivotGridAdvancedCustomizationForm` (unit `cxPivotGridAdvancedCustomization`) for `Layout` |
| `FormBounds` (public `TRect`) | Screen bounds of the floating form; empty = automatic placement |

`TcxPivotGridAdvancedCustomizationForm.Layout`: `cflBottomPanelOnly1by4`, `cflBottomPanelOnly2by2`,
`cflStackedDefault`, `cflStackedSideBySide`, `cflTopPanelOnly`.

Docked advanced field list (an Excel-like side panel; `.dfm`: `Customization.FormStyle = cfsAdvanced`, `OnCustomization = cxPivotGrid1Customization`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxPivotGridAdvancedCustomization;

procedure TMyForm.FormShow(Sender: TObject);
begin
  cxPivotGrid1.Customization.FormStyle := cfsAdvanced;
  cxPivotGrid1.Customization.Site := grbFieldList; // e.g. a TcxGroupBox aligned to the right
  cxPivotGrid1.Customization.Visible := True;
  TcxPivotGridAdvancedCustomizationForm(cxPivotGrid1.Customization.Form).Layout := cflBottomPanelOnly2by2;
end;

procedure TMyForm.cxPivotGrid1Customization(Sender: TObject);
begin
  grbFieldList.Visible := cxPivotGrid1.Customization.Visible; // user closed/reopened the field list
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxPivotGridAdvancedCustomization.hpp"
#pragma link "cxPivotGridAdvancedCustomization"

void __fastcall TMyForm::FormShow(TObject *Sender)
{
  cxPivotGrid1->Customization->FormStyle = cfsAdvanced;
  cxPivotGrid1->Customization->Site = grbFieldList;
  cxPivotGrid1->Customization->Visible = true;
  static_cast<TcxPivotGridAdvancedCustomizationForm*>(cxPivotGrid1->Customization->Form)->Layout = cflBottomPanelOnly2by2;
}

void __fastcall TMyForm::cxPivotGrid1Customization(TObject *Sender)
{
  grbFieldList->Visible = cxPivotGrid1->Customization->Visible;
}
```

***

## Compact layout

Compact (tree) layout shows nested row values indented under their parent in one column:
`OptionsView.RowTotalsLocation := rtlTree` (`rtlFar`/`rtlNear` = full layout, one column per row field).
Combine it with the docked advanced field list above and hidden header areas
(`OptionsView.ColumnFields`/`RowFields`/`DataFields`/`FilterFields := False`) for a pivot driven entirely
from the side panel. `Field.ExpandAll` expands every value of a field.

## Cells: focus, selection, clipboard

| Member | Purpose |
|---|---|
| `ViewData.FocusedCell` (read/write `TPoint`, X = column, Y = row) | Focused cell; `ViewData.Cells[Row, Col]` / `CellsAsText[Row, Col]` read its summary — reading any cell/header: [getting-started.md](getting-started.md#read-computed-values-any-cell-headers-grand-totals) |
| `ViewData.Selection`, `OnSelectionChanged` | Selected regions; fires on focus/selection change |
| `ViewData.Selection.Add(Rect(ACol1, ARow1, ACol2, ARow2))` / `Clear` / `Count` / `Regions[I]`; `DataController.ClearSelection` | Select cells in code (`TRect`: Left/Right = column indexes, Top/Bottom = row indexes; `Rect(2, 0, 2, 3)` = column 2, rows 0-3) |
| `ViewData.MakeSelectionVisible` | Scrolls the focused cell into view |
| `OptionsSelection.MultiSelect` (default `False`) / `IncludeCells` (`osiCrossCells`, `osiTotalCells`, `osiGrandTotalCells`) / `HideFocusRect` / `HideSelection` (default `False`; hide when unfocused) | Selection behavior |
| `CopyToClipboard(ACopyAll = False, AIncludeHeaders = False, AIncludeAllRowHeaders = True, AIncludeAllColumnHeaders = True)` | Copies selected (or all) cells; Ctrl+C/Ctrl+Ins for users |
| `OptionsBehavior.FocusCellOnTab` / `FocusCellOnCycle` | Tab-key navigation |

Styles, style events, header images, custom draw, in-place editors (progress bars) in data cells, and the
locked-state image: [appearance-and-editors.md](appearance-and-editors.md); custom draw: [custom-draw-and-highlighting.md](custom-draw-and-highlighting.md).

## End-user interaction reference

| Area | Behavior |
|---|---|
| Reorder / hide | Drag headers between areas, "Order" submenu; drag out of areas (customization form open) or "Hide" to hide |
| Resize | Drag the right edge of an innermost column header; double-click to best-fit |
| Select | Shift+Arrow or drag (range), Ctrl+click (add range), click row/column header (whole row/column), Ctrl+A (all) |
| Navigate | Arrows, Page Up/Down, Home/End, Ctrl+Home/End, Tab/Shift+Tab |
| Expand/collapse | Expand buttons or grouping value menu |
| Sort / filter | Click a header to invert sort; filter button dropdown; prefilter panel |
