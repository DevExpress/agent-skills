# Embedded Controls, Group Layout & Drag and Drop — DevExpress ExpressNavBar (VCL)

## When You Need This

- Controls inside a group
- Accordion filter panel
- Group order/size
- Drag and drop of links and groups

## Embed controls into a group

`Group.OptionsGroupControl.UseControl := True` creates `Group.Control` (`TdxNavBarGroupControl`, a
`TCustomPanel` descendant) that fills the group's client area (`Control` is `nil` while `UseControl` is
`False`). Setting `UseControl` also sets `ShowControl`; `ShowControl := False` hides the panel and keeps it.
- **`.dfm`**: set `OptionsGroupControl.UseControl = True` and `ShowControl = True` on the group and nest the
  controls in a `TdxNavBarGroupControl` block ([design-time-dfm.md](design-time-dfm.md), NavBar DFM Rules 7).
- **Runtime**: make `Group.Control` the `Parent` of your controls. Embedded controls are not saved by
  `SaveTo*`/`LoadFrom*`, and `Groups.Clear` (or deleting the group) destroys the group control **and** every
  control parented to it, even if the form owns them.
- **Height**: the group control starts ~41 px high, so anything below that is clipped. Set
  `Group.Control.Height` (same value as `Group.Control.OriginalHeight`, which the `.dfm` stores) to fit
  your controls; it persists across `View` changes.
- **Width**: the group control is narrower than the nav bar (verified `ClientWidth`: nav bar `Width` − 26 in
  Explorer Bar views 10/14, − 22 in 12, − 4 in 15/20, − 2 in 13, full in 21). Keep `Left + Width` of every
  control within it (220 px Explorer Bar, `Left = 8` → `Width` ≤ 186), or set the width at run time from
  `Group.Control.ClientWidth`. A wider control is cut off at the right edge.

Doc example — a "Customize" group whose check box shows/hides another group:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxNavBar, dxNavBarCollns, Vcl.StdCtrls;

procedure TForm1.FormCreate(Sender: TObject);
var
  AGroup: TdxNavBarGroup;
  ACheck: TCheckBox;
begin
  AGroup := dxNavBar1.Groups.Add;
  AGroup.Caption := 'Customize';
  AGroup.OptionsGroupControl.UseControl := True;
  ACheck := TCheckBox.Create(Self);
  ACheck.Parent := AGroup.Control;
  ACheck.Caption := 'Show Help Topics Group';
  ACheck.Checked := True;
  ACheck.OnClick := chbHelpClick;
  AGroup.Control.Height := ACheck.Top + ACheck.Height + 8; // default ~41 px
end;

procedure TForm1.chbHelpClick(Sender: TObject);
begin
  grHelpTopics.Visible := TCheckBox(Sender).Checked;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxNavBar.hpp"
#include "dxNavBarCollns.hpp"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  TdxNavBarGroup *AGroup = dxNavBar1->Groups->Add();
  AGroup->Caption = "Customize";
  AGroup->OptionsGroupControl->UseControl = true;
  TCheckBox *ACheck = new TCheckBox(this);
  ACheck->Parent = AGroup->Control;
  ACheck->Caption = "Show Help Topics Group";
  ACheck->Checked = true;
  ACheck->OnClick = chbHelpClick;
  AGroup->Control->Height = ACheck->Top + ACheck->Height + 8; // default ~41 px
}

void __fastcall TForm1::chbHelpClick(TObject *Sender)
{
  grHelpTopics->Visible = static_cast<TCheckBox*>(Sender)->Checked;
}
```

***

## Group layout

| Need | API |
|---|---|
| Reorder groups in code | `Group.Index` |
| Let users drag groups | `fAllowDragGroup` + `fAllowDropGroup` in `DragDropFlags` (below) |
| Splitter to resize a group with embedded controls (Explorer Bar) | `Group.OptionsGroupControl.AllowControlResizing := True` |
| Let the group's control fill the remaining height (Explorer Bar) | `Group.UseRestSpace := True` |
| Host a whole nav bar / tree / list in a group | Child control with `Align := alClient` in `Group.Control`; a hosted skin Explorer Bar: set its painter's `Embedded := True` ([view-specific-options.md](view-specific-options.md#explorer-bar-options)) |
| Dock a group to the bottom (Explorer Bar) | `Group.Align := TcxAlignmentVert.vaBottom` (unit `cxClasses`; type `TcxTopBottom`, default `vaTop`; qualify the value because `dxNavBarStyles` declares its own `vaBottom`). C++: `Group->Align = TcxAlignmentVert::vaBottom;` |
| End-user layout editing | Customization Form — [groups-items-and-views.md](groups-items-and-views.md#runtime-customization-form) |

## Drag and drop

`OptionsBehavior.Common.DragDropFlags` (`TdxNavBarDragDropFlags`) defaults to all four flags
`[fAllowDragLink, fAllowDropLink, fAllowDragGroup, fAllowDropGroup]` — internal moves of links and groups work
with no code. Holding **Ctrl** copies a dragged link instead of moving it. Remove flags to restrict:

# [Delphi](#tab/tabid-delphi)
```delphi
with nbMain.OptionsBehavior.Common do
  DragDropFlags := DragDropFlags - [fAllowDragGroup, fAllowDropLink];
```

# [C++](#tab/tabid-cpp)
```cpp
TdxNavBarCommonBehaviorOptions *ACommon = nbMain->OptionsBehavior->Common;
ACommon->DragDropFlags = ACommon->DragDropFlags >> fAllowDragGroup >> fAllowDropLink;
```

***

**Drop NavBar links onto another control**: during a NavBar drag, the global `dxNavBarDragObject`
(`TdxNavBarDragObject`, unit `dxNavBar`; `nil` otherwise) exposes `SourceLink`, `SourceGroup`, `SourceItem`.
Doc example for a `TListView` sharing the NavBar's image list:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ListView1DragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
begin
  Accept := dxNavBarDragObject <> nil;
end;

procedure TForm1.ListView1DragDrop(Sender, Source: TObject; X, Y: Integer);
var
  AListItem: TListItem;
begin
  if (dxNavBarDragObject <> nil) and (dxNavBarDragObject.SourceLink <> nil) then
  begin
    AListItem := ListView1.Items.Add;
    AListItem.Caption := dxNavBarDragObject.SourceLink.Item.Caption;
    AListItem.ImageIndex := dxNavBarDragObject.SourceLink.Item.SmallImageIndex;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::ListView1DragOver(TObject *Sender, TObject *Source, int X, int Y,
  TDragState State, bool &Accept)
{
  Accept = dxNavBarDragObject != nullptr;
}

void __fastcall TForm1::ListView1DragDrop(TObject *Sender, TObject *Source, int X, int Y)
{
  if (dxNavBarDragObject != nullptr && dxNavBarDragObject->SourceLink != nullptr)
  {
    TListItem *AListItem = ListView1->Items->Add();
    AListItem->Caption = dxNavBarDragObject->SourceLink->Item->Caption;
    AListItem->ImageIndex = dxNavBarDragObject->SourceLink->Item->SmallImageIndex;
  }
}
```

***

The drag object is created and destroyed automatically for NavBar-initiated drags.

**Delete links/groups by dropping them on a "recycle bin"** — accept the drag in the target's `OnDragOver`
(as above, also for `dxNavBarDragObject.SourceGroup <> nil`; `State = dsDragEnter`/`dsDragLeave` to swap a
picture), then remove the element in the **NavBar's** `OnEndDrag` (`Target` = the drop control):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.nbMainEndDrag(Sender, Target: TObject; X, Y: Integer);
begin
  if (Target = imRecycleBin) and (dxNavBarDragObject <> nil) then
  begin
    if dxNavBarDragObject.SourceGroup <> nil then
      nbMain.Groups.Delete(dxNavBarDragObject.SourceGroup.Index)
    else if dxNavBarDragObject.SourceLink <> nil then
      dxNavBarDragObject.SourceLink.Group.RemoveLink(dxNavBarDragObject.SourceLink.Index);
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::nbMainEndDrag(TObject *Sender, TObject *Target, int X, int Y)
{
  if (Target == imRecycleBin && dxNavBarDragObject != nullptr)
  {
    if (dxNavBarDragObject->SourceGroup != nullptr)
      nbMain->Groups->Delete(dxNavBarDragObject->SourceGroup->Index);
    else if (dxNavBarDragObject->SourceLink != nullptr)
      dxNavBarDragObject->SourceLink->Group->RemoveLink(dxNavBarDragObject->SourceLink->Index);
  }
}
```

***

**Drag from another control into the NavBar** (creates a new link to an existing item at the drop point): in
the source control's `OnStartDrag` create the drag object yourself —
`TdxNavBarDragObject.Create(ANavBar, var DragObject, ASourceGroup, ASourceLink, ASourceItem)` with only the
item set — and free it in its `OnEndDrag`. The source needs `DragMode = dmAutomatic`; the NavBar needs
`fAllowDropLink` in `DragDropFlags`. Example: a `TListView` whose `Items[I].Data` holds the `TdxNavBarItem`:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ListView1StartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  if ListView1.Selected <> nil then
    dxNavBarDragObject := TdxNavBarDragObject.Create(nbMain, DragObject, nil, nil,
      TdxNavBarItem(ListView1.Selected.Data));
end;

procedure TForm1.ListView1EndDrag(Sender, Target: TObject; X, Y: Integer);
begin
  FreeAndNil(dxNavBarDragObject);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::ListView1StartDrag(TObject *Sender, TDragObject *&DragObject)
{
  if (ListView1->Selected != nullptr)
    dxNavBarDragObject = new TdxNavBarDragObject(nbMain, DragObject, nullptr, nullptr,
      static_cast<TdxNavBarItem*>(ListView1->Selected->Data));
}

void __fastcall TForm1::ListView1EndDrag(TObject *Sender, TObject *Target, int X, int Y)
{
  delete dxNavBarDragObject;
  dxNavBarDragObject = nullptr;
}
```

***

## Filter panel pattern (Accordion with editors)

An Accordion (`View = 20`) with child groups that each host one editor (`TcxCheckGroup`, `TcxRadioGroup`,
range track bar …) in a group control makes a collapsible filter panel next to a grid: root groups =
categories ("Main Parameters", "Engine"), child groups = one filter each, `OptionsBehavior.Common.AllowExpandAnimation = True`,
`Group.OptionsExpansion.Expanded = False` for filters that start collapsed. Each editor's change event updates
the grid filter (grid/data-controller API, not NavBar). `.dfm` shape: [design-time-dfm.md](design-time-dfm.md) rules 7 and 9.
