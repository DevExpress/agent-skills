# Groups — ExpressLayoutControl

All classes are in unit `dxLayoutContainer` unless noted otherwise.

## When You Need This

- Tabbed groups (`TabbedOptions`), hidden groups, group caption check box and action buttons

Label, image, check box, radio button, and separator items: [auxiliary-items.md](auxiliary-items.md).

## Tabbed Groups

A tabbed group is a regular `TdxLayoutGroup` with `LayoutDirection = ldTabbed`. Each direct child becomes a
tab captioned with the child's `CaptionOptions.Text`. `ItemIndex` selects the active tab.

# [Delphi](#tab/tabid-delphi)
```delphi
ALayoutGroup.LayoutDirection := ldTabbed; // Turns the group into a tabbed group
ALayoutGroup.ItemIndex := 0;              // Activates the first tab
ALayoutGroup.OnTabChanging := GroupTabChanging;
ALayoutGroup.OnTabChanged := GroupTabChanged;

procedure TMyForm.GroupTabChanging(Sender: TObject; ANewTabIndex: Integer; var Allow: Boolean);
begin
  // Compare the target item, not a fixed index: closing a tab shifts the indexes of later tabs
  Allow := (Sender as TdxLayoutGroup).Items[ANewTabIndex] <> lgAdmin;  // Users cannot open the lgAdmin tab
end;

procedure TMyForm.GroupTabChanged(Sender: TObject);  // TNotifyEvent
begin
  Caption := (Sender as TdxLayoutGroup).Items[(Sender as TdxLayoutGroup).ItemIndex].CaptionOptions.Text;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
ALayoutGroup->LayoutDirection = ldTabbed;
ALayoutGroup->ItemIndex = 0;
ALayoutGroup->OnTabChanging = GroupTabChanging;
ALayoutGroup->OnTabChanged = GroupTabChanged;

void __fastcall TMyForm::GroupTabChanging(TObject *Sender, int ANewTabIndex, bool &Allow)
{
  Allow = static_cast<TdxLayoutGroup*>(Sender)->Items[ANewTabIndex] != lgAdmin;
}

void __fastcall TMyForm::GroupTabChanged(TObject *Sender)
{
  TdxLayoutGroup *AGroup = static_cast<TdxLayoutGroup*>(Sender);
  Caption = AGroup->Items[AGroup->ItemIndex]->CaptionOptions->Text;
}
```

***

- `OnTabChanging` fires only when a user switches tabs, and never in customization mode; setting `ItemIndex` in
  code fires `OnTabChanged` only (assign the handler after the initial `ItemIndex` to skip that call).
  `ANewTabIndex` (like `ItemIndex`) indexes `Items`: children hidden with `Visible := False` count too. Tab caption font:
  [look-and-feel-and-captions.md](look-and-feel-and-captions.md). Ctrl+Tab / Ctrl+Shift+Tab switch tabs.
- Tab images: set the child group's `CaptionOptions.ImageIndex` (with `LayoutControl.OptionsImage.Images`).

Tab-strip settings are in `TabbedOptions` (all members: [look-and-feel-and-captions.md](look-and-feel-and-captions.md)).
The enums come from unit `cxPC`: `TabPosition` = `tpTop`/`tpBottom`/`tpLeft`/`tpRight`; `CloseButtonMode` =
`cbmNone`/`cbmActiveTab`/`cbmEveryTab`/`cbmActiveAndHoverTabs`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxPC;  // tpBottom, cbmEveryTab

ATabbedGroup.TabbedOptions.TabPosition := tpBottom;
ATabbedGroup.TabbedOptions.CloseButtonMode := cbmEveryTab;     // Close buttons on tabs
ATabbedGroup.TabbedOptions.CloseTabWithMiddleClick := True;
ATabbedGroup.TabbedOptions.MultiLine := True;                  // Wrap tabs instead of scrolling them
ATabbedGroup.TabbedOptions.HideTabs := True;                   // No tab headers: switch pages with ItemIndex
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxPC.hpp"

ATabbedGroup->TabbedOptions->TabPosition = tpBottom;
ATabbedGroup->TabbedOptions->CloseButtonMode = cbmEveryTab;
ATabbedGroup->TabbedOptions->CloseTabWithMiddleClick = true;
ATabbedGroup->TabbedOptions->MultiLine = true;
ATabbedGroup->TabbedOptions->HideTabs = true;
```

***

- A tab's close button (`CloseButtonMode`, `CloseTabWithMiddleClick`) sets that child's `Parent := nil`: the tab
  moves to the Customization Form's Available Items and leaves `Items`, so the indexes of later tabs shift.
  `Visible := True` does not bring it back — re-parent it: `ATab.Move(ATabbedGroup, AIndex)` (or
  `ATab.Parent := ATabbedGroup`). Keep a reference to each closable tab (a field or `FindItem(AName)`).
  Close buttons do nothing in customization mode.
- In customization mode, users add, remove, and reorder tabs by drag and drop unless the group's `Locked` is `True`.
- Tab sheets follow the layout control's `Transparent` (see Skinning & Appearance in
  [look-and-feel-and-captions.md](look-and-feel-and-captions.md)).

## Hidden Groups (Automatic)

When a user drags an item into a position that does not fit the parent's `LayoutDirection` (for
example, under another item in a horizontal group), the control wraps the items in a
`TdxLayoutAutoCreatedGroup` (`Hidden = True`). It has no border or caption, and the control removes it
automatically (or through `Pack`) once it is no longer needed. Do not create hidden groups or set `Hidden` manually.

An IDE-written `.dfm` stores such groups either as `object dxLayoutAutoCreatedGroup1: TdxLayoutAutoCreatedGroup`
blocks (published: `Parent`, `Index`, `AlignHorz`, `AlignVert`, `LayoutDirection`; form field
`dxLayoutAutoCreatedGroup1: TdxLayoutAutoCreatedGroup;`, unit `dxLayoutContainer`; verified to load) or as
ordinary `TdxLayoutGroup` blocks with `Hidden = True` and `ShowBorder = False` (often
`CaptionOptions.Text = 'Hidden Group'`). Keep both kinds when you edit the `.dfm`.
For a new borderless row or column, write a normal group with `ShowBorder = False` (and `LayoutDirection`)
and no `Hidden` line.

Element options, caption and control areas, BBCode captions, and alignment constraints: [element-options-and-captions.md](element-options-and-captions.md).

## Group Caption Check Box

`ButtonOptions.CheckBox` puts a check box into the group caption. With the default `CheckAction =
cbaToggleChildrenEnabledState` (unit `dxCheckGroupBox`; the other value is `cbaNone`), clearing it disables
the group's children. `OnCheckBoxStateChanged` (`TNotifyEvent`) reports the change.

# [Delphi](#tab/tabid-delphi)
```delphi
lgShipping.ButtonOptions.CheckBox.Visible := True;
lgShipping.ButtonOptions.CheckBox.Checked := True;
lgShipping.OnCheckBoxStateChanged := lgShippingCheckBoxStateChanged;
```

# [C++](#tab/tabid-cpp)
```cpp
lgShipping->ButtonOptions->CheckBox->Visible = true;
lgShipping->ButtonOptions->CheckBox->Checked = true;
lgShipping->OnCheckBoxStateChanged = lgShippingCheckBoxStateChanged;
```

***

## Group Action Buttons

`ButtonOptions.Buttons` (`TdxLayoutGroupButtons`) is a collection of `TdxLayoutGroupButton` items shown in the
group caption next to the expand button. Each button has `Glyph` (`TdxSmartGlyph`), `Hint`, `Enabled`,
`Visible`, `Width`/`Height` (0 = `ButtonOptions.DefaultWidth`/`DefaultHeight`, default 16), `Tag`, and
`OnClick` (`TNotifyEvent`; `Sender` is the button). `ButtonOptions.Alignment`: `gbaRight` (default) / `gbaLeft`.
A button without a glyph is empty: load one in code (glyph data in a `.dfm` is binary — never hand-write it).

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.FormCreate(Sender: TObject);
var
  AButton: TdxLayoutGroupButton;
begin
  AButton := TdxLayoutGroupButton(lgCustomer.ButtonOptions.Buttons.Add);
  AButton.Glyph.LoadFromFile('Close.svg');
  AButton.Hint := 'Hide this group';
  AButton.OnClick := lgCustomerHideClick;
end;

procedure TMyForm.lgCustomerHideClick(Sender: TObject);
begin
  lgCustomer.Parent := nil;  // Moves the group to the Customization Form's Available Items
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  TdxLayoutGroupButton *AButton = static_cast<TdxLayoutGroupButton*>(lgCustomer->ButtonOptions->Buttons->Add());
  AButton->Glyph->LoadFromFile("Close.svg");
  AButton->Hint = "Hide this group";
  AButton->OnClick = lgCustomerHideClick;
}

void __fastcall TMyForm::lgCustomerHideClick(TObject *Sender)
{
  lgCustomer->Parent = nullptr;  // Moves the group to the Customization Form's Available Items
}
```

***

In a `.dfm` (verified), the collection is written at the **end** of the group block, after `Index` (button
`Hint`/`OnClick` there; the glyph in code via `lgCustomer.ButtonOptions.Buttons[0].Glyph`):

```dfm
    object lgCustomer: TdxLayoutGroup
      Parent = dxLayoutControl1Group_Root
      CaptionOptions.Text = 'Customer'
      ButtonOptions.ShowExpandButton = True
      Index = 1
      Buttons = <
        item
          Hint = 'Hide this group'
          OnClick = lgCustomerHideClick
        end>
    end
```

To show an element moved to Available Items again, assign `Parent` (and `Index`) in code, or let users drag it
back from the Customization Form.
