# Building Layouts in Code — ExpressLayoutControl

The basic group → item → auxiliary item pattern is the Quick Start in
[SKILL.md](../SKILL.md#quick-start--build-a-captioned-layout-in-code). This file covers the other creation
methods and how to manage existing elements.

## When You Need This

- Groups and items in code (`CreateGroup`, `CreateItem` + `Parent`)
- Nesting, `LayoutDirection`, captions, glyphs
- Find, move, hide, clone, rebuild

## Creation Methods

| Element | Group-level | Control-level (`TdxCustomLayoutControl`) |
|---|---|---|
| Group | `Group.CreateGroup` (returns `TdxLayoutGroup`) / `Group.CreateGroup(AGroupClass)` (returns `TdxCustomLayoutGroup`) | `CreateGroup(TdxLayoutGroup, AParent = nil)` / `CreateGroup` |
| Item for a control | `Group.CreateItemForControl(AControl)` | `CreateItemForControl(AControl, AParent = nil)` |
| Any item class | `Group.CreateItem(AClass)` | `CreateItem(AClass = nil, AParent = nil)` (nil class creates a `TdxLayoutItem`) |
| Copy of an element | — | `Container.CloneItem(AItem, AParent = nil)` |

`CreateItemForControl` sets the control's `Parent` to the layout control: fill handle-dependent controls
(for example, `TcxListBox.Items.Add`, `TcxMemo.Lines`) only after it. Elements created in code are auto-named in
creation order (`Group1`, `Item1`, `CheckBoxItem1`, …; verified); set `Name` yourself when you save/restore the
layout — and give a layout control created in code a `Name` too.

For each control created in code, keep this order (verified):

1. Create the control. It needs no `Name` (find it later through a field, a local variable, or
   `Item.Control`). If you assign one, do it **before** `Text`/`EditValue` and then set `Text` — also for an
   empty editor (`Text := ''`): assigning `Name` while `Text` is empty copies the name into `Text` (a
   `TcxTextEdit` then shows `edtCustomer`; verified).
2. `Group.CreateItemForControl(AControl)` — parents the control and adds the item, so `Group.Count` already counts
   it: a number derived from the count (a caption such as "Phone 2:") is `Group.Count` after this call, or
   `Group.Count + 1` read before it (verified). In Delphi, `X := ...CreateItemForControl(...)` on the left of `:=`
   runs before the right side, so `Group.CreateItemForControl(E).CaptionOptions.Text := Format(..., [Group.Count + 1])`
   is off by one.
3. Handle-dependent properties (`Lines`, list items), then the item's `Name` and caption.

# [Delphi](#tab/tabid-delphi)
```delphi
AMemo := TcxMemo.Create(Self);
AMemo.Name := 'memNotes';                                // 1. Name first
ALayoutItem := ALayoutGroup.CreateItemForControl(AMemo); // 2. Parents the memo
AMemo.Lines.Text := 'First line';                        // 3. Needs a window handle
ALayoutItem.Name := 'liNotes';                           //    Stable name for persistence
ALayoutItem.CaptionOptions.Text := 'Notes:';
```

# [C++](#tab/tabid-cpp)
```cpp
TcxMemo *AMemo = new TcxMemo(this);
AMemo->Name = "memNotes";
TdxLayoutItem *ALayoutItem = ALayoutGroup->CreateItemForControl(AMemo);
AMemo->Lines->Text = "First line";
ALayoutItem->Name = "liNotes";
ALayoutItem->CaptionOptions->Text = "Notes:";
```

***

Without a parent, a control-level call creates an **available** (hidden) element listed in
`AvailableItems[]`/`AvailableItemCount`. Assign `Parent` to show it. Classes for `CreateItem`:
`TdxLayoutItem`, `TdxLayoutEmptySpaceItem`, `TdxLayoutSeparatorItem`, `TdxLayoutSplitterItem`,
`TdxLayoutLabeledItem`, `TdxLayoutImageItem`, `TdxLayoutCheckBoxItem`, `TdxLayoutRadioButtonItem` (the last two
verified at run time; see [auxiliary-items.md](auxiliary-items.md#auxiliary-items-no-hosted-control)).

## Control-Level Creation and Late Parenting

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxLayoutControl, dxLayoutContainer;
var
  ALayoutGroup: TdxLayoutGroup;
  ALayoutItem: TdxLayoutItem;
begin
  dxLayoutControl1.BeginUpdate;
  try
    ALayoutGroup := TdxLayoutGroup(dxLayoutControl1.CreateGroup(nil, dxLayoutControl1.Items)); // Child of the root group
    ALayoutGroup.CaptionOptions.Text := 'Group';
    dxLayoutControl1.CreateItemForControl(cxTextEdit1, ALayoutGroup);
    ALayoutItem := TdxLayoutItem(dxLayoutControl1.CreateItem); // Available (hidden) item
    ALayoutItem.Control := cxTextEdit3;
    ALayoutItem.Parent := ALayoutGroup;                        // Now displayed in the group
  finally
    dxLayoutControl1.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxLayoutControl.hpp"
#include "dxLayoutContainer.hpp"
#pragma link "dxLayoutControl"
#pragma link "dxLayoutContainer"

  dxLayoutControl1->BeginUpdate();
  try
  {
    TdxLayoutGroup *ALayoutGroup = dynamic_cast<TdxLayoutGroup*>(
      dxLayoutControl1->CreateGroup(nullptr, dxLayoutControl1->Items)); // Child of the root group
    ALayoutGroup->CaptionOptions->Text = "Group";
    dxLayoutControl1->CreateItemForControl(cxTextEdit1, ALayoutGroup);
    TdxLayoutItem *ALayoutItem = dynamic_cast<TdxLayoutItem*>(dxLayoutControl1->CreateItem()); // Available (hidden) item
    ALayoutItem->Control = cxTextEdit3;
    ALayoutItem->Parent = ALayoutGroup;                                // Now displayed in the group
  }
  __finally
  {
    dxLayoutControl1->EndUpdate();
  }
```

***

## Nesting, Direction, Caption Position, Glyph

# [Delphi](#tab/tabid-delphi)
```delphi
ANestedGroup := ALayoutGroup.CreateGroup;          // Child of ALayoutGroup
ANestedGroup.LayoutDirection := ldHorizontal;      // Items left-to-right (default ldVertical)
dxLayoutControl1.LayoutDirection := ldHorizontal;  // Root group direction
dxLayoutControl1.Items.AlignHorz := ahClient;      // Root starts ahLeft/avTop in code: stretch it
dxLayoutControl1.Items.AlignVert := avClient;      //   when the control is Align = alClient
ALayoutItem.CaptionOptions.Layout := clTop;        // Caption above the control (default clLeft)
ALayoutItem.CaptionOptions.Glyph.LoadFromFile('Actions_Calendar.svg');
ALayoutItem.CaptionOptions.Glyph.SourceWidth := 16;
ALayoutItem.CaptionOptions.Glyph.SourceHeight := 16;
```

# [C++](#tab/tabid-cpp)
```cpp
ANestedGroup = ALayoutGroup->CreateGroup();
ANestedGroup->LayoutDirection = ldHorizontal;
dxLayoutControl1->LayoutDirection = ldHorizontal;
dxLayoutControl1->Items->AlignHorz = ahClient;
dxLayoutControl1->Items->AlignVert = avClient;
ALayoutItem->CaptionOptions->Layout = clTop;
ALayoutItem->CaptionOptions->Glyph->LoadFromFile("Actions_Calendar.svg");
ALayoutItem->CaptionOptions->Glyph->SourceWidth = 16;
ALayoutItem->CaptionOptions->Glyph->SourceHeight = 16;
```

***

To use image-list glyphs instead, set `LayoutControl.OptionsImage.Images` (and `.DisabledImages`) and
`CaptionOptions.ImageIndex` (groups too; a child group's image appears on its tab). `CaptionOptions.VisibleElements`
(`[cveImage, cveText]` by default) shows only the image (`[cveImage]`) or only the text. Finding an Icon Library SVG and writing glyph/image-list data into the `.dfm`:
`devexpress-vcl-icon-library` skill.

## Find, Move, Hide, Clear

| Member | Description |
|---|---|
| `LayoutControl.FindItem(AName)` / `FindItem(AControl)` / `FindItem(AControlHandle: THandle)` | Find an element by name, or the `TdxLayoutItem` hosting a control (by reference or by window handle) |
| `LayoutControl.AbsoluteItems[]` / `AbsoluteItemCount` | All items and groups |
| `Group.Items[]` / `Count` / `VisibleCount` | Direct children (`TdxCustomLayoutItem`) |
| `Element.Parent := AGroup` / `Element.Index := N` | Move to another group or reorder |
| `Element.Move(AParent, AIndex, APack = False)` / `MoveTo(AParent, AVisibleIndex, APack = False)` | Move in one call (returns `Boolean`); `APack = True` also runs `Pack` (removes hidden groups left empty) |
| `Element.Visible := False` | Hide (the element stays in its group; the layout reflows as if it were removed) |
| `Element.MakeVisible` | Bring the element into view (for example, activates the tab that contains it) |
| `LayoutControl.Clear` | Remove all items, groups, and their controls. For one group, see [Clear One Group](#clear-one-group) |
| `LayoutControl.Container.IsUpdateLocked` | `True` inside `BeginUpdate`/`EndUpdate` |

### Clear One Group

Use this to empty one group, for example, to rebuild it for another record (`LayoutControl.Clear` empties the
whole control). Two facts shape the code:

- Freeing an item does **not** free its control: the control stays on the layout control and floats over the
  layout. Free the control instead; that also frees its item.
- Freeing a group frees its nested elements but not their controls, so the procedure recurses into nested
  groups to free those controls first.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.ClearGroup(ALayoutControl: TdxLayoutControl; AGroup: TdxLayoutGroup);
var
  AElement: TdxCustomLayoutItem;
  I: Integer;
begin
  ALayoutControl.BeginUpdate;  // Nested calls are counted
  try
    for I := AGroup.Count - 1 downto 0 do  // Backwards: each Free removes the element from AGroup
    begin
      AElement := AGroup.Items[I];
      if AElement is TdxLayoutGroup then
        ClearGroup(ALayoutControl, TdxLayoutGroup(AElement));  // Free the controls in the nested group
      if (AElement is TdxLayoutItem) and (TdxLayoutItem(AElement).Control <> nil) then
        TdxLayoutItem(AElement).Control.Free  // Also frees its item
      else
        AElement.Free;  // Auxiliary item, item without a control, or the emptied nested group
    end;
  finally
    ALayoutControl.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::ClearGroup(TdxLayoutControl *ALayoutControl, TdxLayoutGroup *AGroup)
{
  ALayoutControl->BeginUpdate();  // Nested calls are counted
  try
  {
    for (int i = AGroup->Count - 1; i >= 0; i--)  // Backwards: each delete removes the element from AGroup
    {
      TdxCustomLayoutItem *AElement = AGroup->Items[i];
      if (TdxLayoutGroup *ANested = dynamic_cast<TdxLayoutGroup*>(AElement))
        ClearGroup(ALayoutControl, ANested);  // Free the controls in the nested group
      TdxLayoutItem *AItem = dynamic_cast<TdxLayoutItem*>(AElement);
      if ((AItem != nullptr) && (AItem->Control != nullptr))
        delete AItem->Control;  // Also frees its item
      else
        delete AElement;  // Auxiliary item, item without a control, or the emptied nested group
    }
  }
  __finally
  {
    ALayoutControl->EndUpdate();
  }
}
```

***

The group itself stays (empty). To remove it as well, free it after `ClearGroup`.
