# Navigation & List Controls — DevExpress ExpressEditors (VCL)

Record navigators, filter control, tree/list views, and the multi-column list box. Breadcrumb editors and shell (file
explorer) controls → [shell-and-breadcrumb-controls.md](shell-and-breadcrumb-controls.md); `TcxGroupBox`, `TdxPanel`,
`TcxSplitter` → [group-box-panel-splitter.md](group-box-panel-splitter.md).

## When You Need This

- `TcxDBNavigator`, `TcxFilterControl`, `TdxTreeViewControl`, `TdxListViewControl`, `TcxMCListBox`

## Other Components

| Component / function | Unit | Purpose |
|---|---|---|
| `TcxGroupBox` ([group-box-panel-splitter.md](group-box-panel-splitter.md)), `TcxListBox`, `TcxCheckListBox` (see [check-radio-and-toggle.md](check-radio-and-toggle.md#tcxchecklistbox-unit-cxchecklistbox)) | `cxGroupBox`, `cxListBox`, `cxCheckListBox` | Skinnable standard-control counterparts. `TcxTreeView`/`TcxListView`/`TcxShellTreeView`/`TcxShellListView` are deprecated → use `TdxTreeViewControl`/`TdxListViewControl` (`dxTreeView`/`dxListView`) and `TdxShellTreeView`/`TdxShellListView` (`dxShellControls`) |

## Navigators (`TcxDBNavigator` / `TcxNavigator`)

`TcxDBNavigator.DataSource` binds it to a dataset. `TcxNavigator.Control` binds it to any component
implementing `IcxNavigator` (e.g. a grid/tree list). Buttons: `Buttons.First/PriorPage/Prior/Next/NextPage/
Last/Insert/Append/Delete/Edit/Post/Cancel/Refresh/SaveBookmark/GotoBookmark/Filter` (each a `TcxNavigatorButton`
with `Visible`, `Enabled`, `Hint`, `ImageIndex`), `Buttons.CustomButtons`, `Buttons.ConfirmDelete`, `InfoPanel`.
`Buttons.OnButtonClick(Sender; AButtonIndex: Integer; var ADone: Boolean)` — `AButtonIndex` is an `NBDI_*`
constant (unit `cxNavigator`); set `ADone := True` to skip the default action.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxNavigator, cxDBNavigator, dxMessageDialog;
cxDBNavigator1.DataSource := DataSource1;
cxDBNavigator1.Buttons.Insert.Visible := False;

procedure TMyForm.cxDBNavigator1ButtonsButtonClick(Sender: TObject; AButtonIndex: Integer; var ADone: Boolean);
begin
  if AButtonIndex = NBDI_DELETE then
    ADone := dxMessageDlg('Delete record?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxNavigator.hpp"
#include "cxDBNavigator.hpp"
#include "dxMessageDialog.hpp"
cxDBNavigator1->DataSource = DataSource1;
cxDBNavigator1->Buttons->Insert->Visible = false;

void __fastcall TMyForm::cxDBNavigator1ButtonsButtonClick(TObject *Sender, int AButtonIndex, bool &ADone)
{
  if (AButtonIndex == NBDI_DELETE)
    ADone = dxMessageDlg("Delete record?", mtConfirmation, TMsgDlgButtons() << mbYes << mbNo, 0) != mrYes;
}
```
***
A standalone `TcxNavigator` bound to a container (`Control = cxGrid1`, any `IcxNavigator` control) or a
`TcxDBNavigator` (`DataSource = DataSource1`) in the `.dfm` (verified):

```dfm
object cxNavigator1: TcxNavigator
  Left = 16
  Top = 16
  Width = 270
  Height = 25
  Control = cxGrid1
  Buttons.ConfirmDelete = False
  Buttons.CustomButtons = <>
  Buttons.Insert.Visible = False
  InfoPanel.Visible = True
  InfoPanel.DisplayMask = '[RecordIndex] of [RecordCount]'
  ShowHint = True
  TabOrder = 0
end
```

`Buttons.Images` + button `ImageIndex` replace the glyphs; `Buttons.CustomButtons` items (`ImageIndex`, `Hint`, `Visible`,
`Enabled`) reach `OnButtonClick` with `AButtonIndex >= NavigatorButtonCount` (16) — `NBDI_*` are 0..15.

Data Grid, Tree List, and Vertical Grid have their own embedded navigators (configured on the container, not via `TcxNavigator`).

## TcxFilterControl (unit `cxFilterControl`)

A Filter Builder docked on the form instead of a dialog. It edits the filter of the component in
`LinkComponent` — a grid View, a tree list, a vertical grid, or any control that implements the filter-control
link (`.dfm` verified with all three):

```dfm
object cxFilterControl1: TcxFilterControl
  Left = 0
  Top = 350
  Width = 450
  Height = 250
  Align = alBottom
  LinkComponent = cxTreeList1
  TabOrder = 1
end
```

| Member | Description |
|---|---|
| `ApplyFilter` | Copy the edited criteria to the linked control (`OnApplyFilter: TNotifyEvent` fires) |
| `UpdateFilter` | Reload from the linked control's current filter — call after changing that filter in code |
| `SaveToFile(AFileName)` / `LoadFromFile(AFileName)` | Persist the criteria being edited (`.flt`) |
| `FilterText` | Read-only text of the edited criteria |
| `CriteriaDisplayStyle` | `fcdsText` / `fcdsTokens` |
| `ShowLevelLines` (default `True`), `SortItems` (default `False`), `Font*` (`FontBoolOperator`, `FontCondition`, `FontItem`, `FontValue`, `FontExpression`) | Look of the criteria tree |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxFilterControl;
// ...
cxFilterControl1.UpdateFilter;              // after building the control's filter in code
cxFilterControl1.ApplyFilter;               // "Apply" button
cxFilterControl1.SaveToFile(SaveDialog1.FileName);
cxFilterControl1.LoadFromFile(OpenDialog1.FileName);
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxFilterControl.hpp"
// ...
cxFilterControl1->UpdateFilter();
cxFilterControl1->ApplyFilter();
cxFilterControl1->SaveToFile(SaveDialog1->FileName);
cxFilterControl1->LoadFromFile(OpenDialog1->FileName);
```

***

---

## TdxTreeViewControl (unit `dxTreeView`)

Nodes: `Items` (`TdxTreeViewNodes`) — `Add(ASibling, S)`, `AddFirst`, `AddChild(AParent, S)`, `AddChildFirst`,
`Insert`, `AddObject*`(with data pointer), `Delete(ANode)`, `Clear`; node methods `AddChild(Caption)`, `Delete`,
`Expand`/`Collapse`, `AlphaSort`; node props `Caption`, `ImageIndex`/`SelectedImageIndex`/`ExpandedImageIndex`/
`StateImageIndex`, `Expanded`, `Selected`, `Checked`/`CheckState`, `HideCheckBox`, `Count`.
Control: `Images`/`StateImages`, `FullExpand`/`FullCollapse`, `ExpandTo`, `ClearSelection`, `Select`,
`OptionsSelection.MultiSelect`, `OptionsView.ShowCheckBoxes`, `OptionsBehavior.CaptionEditing`, `AbsoluteCount`,
`BeginUpdate`/`EndUpdate`, `SaveToFile`/`LoadFromFile` (captions + structure), `SaveDataToFile`/`LoadDataFromFile`
(state). Events: `OnEdited(Sender, ANode, var AText)`, `OnEditing`, `OnExpanding`/`OnExpanded`, `OnCollapsing`/
`OnCollapsed`, `OnSelectionChanged` (`TNotifyEvent`; read `Selected`), `OnCustomDrawNode`. Node: `Data` (`Pointer`),
`Level`, `HasChildren`, `Parent`. `Items.Clear` removes all nodes. `.dfm` options: `OptionsBehavior.ReadOnly`,
`OptionsSelection.HideSelection`/`RowSelect`, `OptionsView.ShowLines`/`UseImageIndexForExpanded`/`UseImageIndexForSelected`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxTreeView;
var ARoot: TdxTreeViewNode;
begin
  dxTreeViewControl1.BeginUpdate;
  try
    ARoot := dxTreeViewControl1.Items.Add(nil, 'Documents');
    ARoot.AddChild('Report.docx');
    dxTreeViewControl1.Items.AddChild(ARoot, 'Budget.xlsx');
    dxTreeViewControl1.FullExpand;
  finally
    dxTreeViewControl1.EndUpdate;
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxTreeView.hpp"
#pragma link "dxTreeView"
dxTreeViewControl1->BeginUpdate();
try
{
  TdxTreeViewNode *ARoot = dxTreeViewControl1->Items->Add(nullptr, "Documents");
  ARoot->AddChild("Report.docx");
  dxTreeViewControl1->Items->AddChild(ARoot, "Budget.xlsx");
  dxTreeViewControl1->FullExpand();
}
__finally
{
  dxTreeViewControl1->EndUpdate();
}
```
***

---

### Bold (custom-font) nodes in `OnCustomDrawNode`

`OnCustomDrawNode(Sender: TdxCustomTreeView; ACanvas: TcxCanvas; ANodeViewInfo: TdxTreeViewNodeViewInfo; var AHandled: Boolean)`
runs before each node is painted. Leave `AHandled = False` and change `ACanvas.Font`; the default painting then
uses that font. For a wider font (bold, larger), fit the caption rectangle to it with the protected
`AdjustTextRect(AFont)` through an access class (the pattern the DevExpress demos use), so the caption is not
shortened with `...`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxTreeView, cxGraphics;
type
  TdxTreeViewNodeViewInfoAccess = class(TdxTreeViewNodeViewInfo);

procedure TMyForm.dxTreeViewControl1CustomDrawNode(Sender: TdxCustomTreeView; ACanvas: TcxCanvas;
  ANodeViewInfo: TdxTreeViewNodeViewInfo; var AHandled: Boolean);
begin
  if ANodeViewInfo.Node.Level = 0 then   // any condition: Node.Data, Node.StateImageIndex, ...
  begin
    ACanvas.Font.Style := [fsBold];
    TdxTreeViewNodeViewInfoAccess(ANodeViewInfo).AdjustTextRect(ACanvas.Font);
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxTreeView.hpp"
class TdxTreeViewNodeViewInfoAccess : public TdxTreeViewNodeViewInfo
{
public:
  void AdjustTextRectPublic(TFont *AFont) { AdjustTextRect(AFont); }
};

void __fastcall TMyForm::dxTreeViewControl1CustomDrawNode(TdxCustomTreeView *Sender, TcxCanvas *ACanvas,
  TdxTreeViewNodeViewInfo *ANodeViewInfo, bool &AHandled)
{
  if (ANodeViewInfo->Node->Level == 0)
  {
    ACanvas->Font->Style = TFontStyles() << fsBold;
    static_cast<TdxTreeViewNodeViewInfoAccess*>(ANodeViewInfo)->AdjustTextRectPublic(ACanvas->Font);
  }
}
```
***

---

## TdxListViewControl (unit `dxListView`)

| Task | API |
|---|---|
| Add / delete items | `AddItem(Caption, AObject)`, `Items.Add`/`Insert`, `Items.Delete(I)`, `Item.Delete`, `Clear`, `DeleteSelected` |
| Item content | `Caption`, `SubItems` (`TStrings`, extra columns), `ImageIndex`, `StateIndex`, `SubItemImages`, `Checked`, `Selected`, `Enabled` |
| Display mode | `ViewStyle` — scoped enum: `TdxListViewStyle.Icon` (default) / `.SmallIcon` / `.List` / `.Report` (C++: `TdxListViewStyle::Report`); per-mode settings `ViewStyleIcon`/`ViewStyleReport`/... |
| Columns (Report mode) | `Columns.Add` (first column = captions, others = sub-items), `Column.Caption`/`Width`/`MinWidth`/`MaxWidth`, `ApplyBestFit(nil, False)` |
| Groups | `GroupView := True`, `Groups.Add`, `Item.Group` or `Item.GroupID` |
| Images | `ImageOptions.LargeImages` (Icon mode), `SmallImages`, `StateImages`, `ColumnHeaderImages`, `GroupHeaderImages` |
| Selection / check | `MultiSelect`, `SelectAll`, `ClearSelection`, `Checkboxes` |
| Sorting | `AlphaSort`, `CustomSort(Proc, Data)`, `OnCompare` |
| Virtual mode | `OwnerData := True`, `Items.Count := N`, fill items in `OnData(Sender, AItem)` (also `OnDataHint`, `OnDataFind`) |
| Look | `ExplorerStyle` (Windows Explorer look), `ViewStyleIcon.Arrangement`/`ViewStyleSmallIcon.Arrangement` (`TdxListIconsArrangement.Horizontal`/`.Vertical`), `ViewStyleIcon.TextLineCount` (default 2), `LookAndFeel.RenderMode` (`rmGDI`, `rmGDIPlus`, `rmDirectX`), `Fonts.Item`/`SubItem`/`ColumnHeader`/`GroupHeader` (with `Fonts.AssignedValues`) |
| Item tooltip | `OnInfoTip(Sender: TdxCustomListView; AItem: TdxListItem; var AInfoTip: string)` |
| Events | `OnSelectItem(Sender; AItem; ASelected: Boolean)`, `OnChange(Sender; AItem; AChange: TdxListItemChange)` |

In the `.dfm`, groups (`TdxListGroup`) and columns (`TdxListColumn`) are nested `object` blocks of the control.
Items are stored as binary (`Items.ItemData = {…}`), so add items in code:

Verified `.dfm`:

```dfm
object dxListViewControl1: TdxListViewControl
  Left = 16
  Top = 16
  Width = 400
  Height = 250
  GroupView = True
  ImageOptions.SmallImages = cxImageList1
  TabOrder = 0
  ViewStyle = Report
  OnInfoTip = dxListViewControl1InfoTip
  object dxListViewControl1Group1: TdxListGroup
    Header = 'Toyota'
    GroupID = 1
    Options = [Collapsible, Focusable, SelectItems]
  end
  object dxListViewControl1Column1: TdxListColumn
    Caption = 'Name'
    MinWidth = 150
  end
  object dxListViewControl1Column2: TdxListColumn
    Caption = 'Category'
  end
end
```

`TdxListGroup`: `Header`, `GroupID` (match `Item.GroupID`), `Subtitle`, `Footer`, `HeaderAlign`, `TitleImage`, `Options`
(`Collapsible`, `Focusable`, `Hidden`, `NoHeader`, `SelectItems`). Groups and columns need form fields like any component.

**Legacy `TcxListView` (unit `cxListView`)**: a skinned `TListView` wrapper that older forms still use. Its `.dfm`
uses the standard `TListView` format (`ViewStyle = vsReport`, `Columns = < item Caption = 'Name' Width = 100 end >`);
items are added in code (`Items.Add`, `Caption`, `SubItems.Add`). Keep it when you edit such forms; use `TdxListViewControl` for new ones.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxListView;
var AItem: TdxListItem;
begin
  dxListViewControl1.ViewStyle := TdxListViewStyle.Report;
  dxListViewControl1.Columns.Add.Caption := 'Name';
  dxListViewControl1.Columns.Add.Caption := 'Type';
  AItem := dxListViewControl1.Items.Add;
  AItem.Caption := 'readme.txt';
  AItem.SubItems.Add('Text Document');
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxListView.hpp"
#pragma link "dxListView"
dxListViewControl1->ViewStyle = TdxListViewStyle::Report;
dxListViewControl1->Columns->Add()->Caption = "Name";
dxListViewControl1->Columns->Add()->Caption = "Type";
TdxListItem *AItem = dxListViewControl1->Items->Add();
AItem->Caption = "readme.txt";
AItem->SubItems->Add("Text Document");
```
***

---

## TcxMCListBox (unit `cxMCListBox`)

A multi-column list box with a header. Each item is one string, and `Delimiter` (default `;`) separates its columns.

| Member | Description |
|---|---|
| `HeaderSections` (`TcxHeaderSections`) | Columns: `Text`, `Width` (default 50), `MinWidth`/`MaxWidth`, `Alignment`, `AllowClick`, `AllowResize`, `ImageIndex`, `SortOrder` (`soNone`/`soAscending`/`soDescending`, `TdxSortOrder` in `dxCore`) |
| `Items` (`TStrings`) / `Delimiter` | `Items.Add('John' + Delimiter + 'Doe')` |
| `ShowHeader`, `HeaderDragReorder`, `ShowColumnLines`, `ColumnLineColor`, `ShowEndEllipsis`, `MultiLines`, `OverflowEmptyColumn` | Layout |
| `Alignment`, `MultiSelect`, `Sorted`, `ItemIndex`, `Images` | Standard list box members |

Setting a section's `SortOrder` sorts the list by that column. Set the other sections to `soNone`.

Verified `.dfm`:

```dfm
object cxMCListBox1: TcxMCListBox
  Left = 16
  Top = 16
  Width = 400
  Height = 200
  HeaderSections = <
    item
      Text = 'First Name'
      Width = 100
    end
    item
      Text = 'Last Name'
      Width = 100
    end>
  TabOrder = 0
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxMCListBox, dxCore;
cxMCListBox1.Items.BeginUpdate;
try
  cxMCListBox1.Items.Add('John' + cxMCListBox1.Delimiter + 'Doe');
  cxMCListBox1.Items.Add('Anna' + cxMCListBox1.Delimiter + 'Smith');
finally
  cxMCListBox1.Items.EndUpdate;
end;
cxMCListBox1.HeaderSections[1].SortOrder := soAscending;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxMCListBox.hpp"
#pragma link "cxMCListBox"
cxMCListBox1->Items->BeginUpdate();
try
{
  cxMCListBox1->Items->Add(String("John") + cxMCListBox1->Delimiter + "Doe");
  cxMCListBox1->Items->Add(String("Anna") + cxMCListBox1->Delimiter + "Smith");
}
__finally
{
  cxMCListBox1->Items->EndUpdate();
}
cxMCListBox1->HeaderSections->Items[1]->SortOrder = soAscending;
```
***

---

## Troubleshooting

- **Navigator button does its default action despite a handler**: set `ADone := True` in `Buttons.OnButtonClick`.
