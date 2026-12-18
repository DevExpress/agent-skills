# Auxiliary Items — ExpressLayoutControl

All classes are in unit `dxLayoutContainer` unless noted otherwise.

## When You Need This

- Empty space, separator, label, image, check box, or radio button items (no hosted control)

Groups: [groups.md](groups.md).

## Auxiliary Items (No Hosted Control)

| Item | Class | Create in code? | Key members |
|---|---|---|---|
| Empty space | `TdxLayoutEmptySpaceItem` | `CreateItem` | `SizeOptions.Width`/`.Height` (code also `Width`/`Height`; `.dfm`: `SizeOptions` only) |
| Separator | `TdxLayoutSeparatorItem` | `CreateItem` | Orientation follows its shape (wider than tall = horizontal). Caption on the line: `CaptionOptions.Visible := True` (default `False`, verified) + `CaptionOptions.Text`; `.VisibleElements` picks image/text |
| Splitter | `TdxLayoutSplitterItem` | `CreateItem` | See [splitters-and-options.md](splitters-and-options.md) |
| Label | `TdxLayoutLabeledItem` | `CreateItem` | `CaptionOptions.Text` is the label text (no `FocusControl` needed) |
| Image | `TdxLayoutImageItem` | `CreateItem` (verified; its help topic says design time only — that refers to the IDE, and the runtime Customization Form cannot add it) | `Image: TdxSmartGlyph` (`LoadFromFile`, or `Assign` any `TGraphic`); the item fits the image |
| Check box | `TdxLayoutCheckBoxItem` | `CreateItem` (verified), or the `.dfm` | `State: TcxCheckBoxState` (`cbsUnchecked`/`cbsChecked`/`cbsGrayed`, unit `cxLookAndFeelPainters`; `Checked` is a code shortcut, not stored); `CheckBoxOptions.AllowGrayed`/`.ReadOnly`; `OnClick`; `Action`; `TabStop` (default `True`) |
| Radio button | `TdxLayoutRadioButtonItem` | `CreateItem` (verified), or the `.dfm` | `Checked`; `GroupIndex` (default 0; checking one unchecks every radio item with the same index anywhere in the control, not just in its group — so all items left at 0 form one set: give each set its own index. Items in Available Items (`Parent = nil`) are skipped. Independent of `TcxRadioButton.GroupIndex`); `OnClick`; `Action`; `TabStop` (default `False`) |

Both are in `dxLayoutContainer`. React to them in `OnClick` (`TNotifyEvent`, `Sender` is the item): it fires on
user clicks and on code changes: a check box item on every `State`/`Checked` change in either direction
(`Checked := False` too); a radio item only when it becomes checked (the siblings it unchecks get no `OnClick`).
It does not fire while the `.dfm` loads, so apply the initial state yourself in `FormCreate`. To skip the handler
for that initial value, assign `OnClick` in code after setting it. One handler can serve a radio
set when each item's `Tag` carries its value. With `Action` (a `TAction` with `AutoCheck = True`), the
action supplies caption and checked state, and its `OnExecute` runs on a click — leave `OnClick` unassigned
(an assigned `OnClick` runs instead of the action).

Verified `.dfm`:

```dfm
    object rbCompact: TdxLayoutRadioButtonItem
      Tag = 2
      Parent = lgTools
      CaptionOptions.Text = 'Compact'
      Checked = True
      TabStop = True
      OnClick = rbLayoutClick
      Index = 1
    end
    object rbFull: TdxLayoutRadioButtonItem
      Parent = lgTools
      CaptionOptions.Text = 'Full'
      OnClick = rbLayoutClick
      Index = 2
    end
    object cbShowTotals: TdxLayoutCheckBoxItem
      Parent = lgTools
      CaptionOptions.Text = 'Show totals'
      State = cbsChecked
      OnClick = cbShowTotalsClick
      Index = 3
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.rbLayoutClick(Sender: TObject);  // Shared by rbCompact and rbFull
begin
  ApplyLayoutMode(TComponent(Sender).Tag);
end;

procedure TMyForm.cbShowTotalsClick(Sender: TObject);
begin
  ShowTotals(cbShowTotals.State = cbsChecked);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::rbLayoutClick(TObject *Sender)
{
  ApplyLayoutMode(static_cast<TComponent*>(Sender)->Tag);
}

void __fastcall TMyForm::cbShowTotalsClick(TObject *Sender)
{
  ShowTotals(cbShowTotals->State == cbsChecked);
}
```

***

For a caption, check box, or radio button, prefer these items to a `TLabel`/`TcxLabel`, `TCheckBox`/`TcxCheckBox`, or
`TRadioButton`/`TcxRadioButton` hosted in a `TdxLayoutItem`: they render faster and need no control. They keep
only the common API (caption, enabled, checked, hint, `OnClick`, and similar members).

Users can add groups and empty space, label, separator, and splitter items from the runtime Customization Form
(not check box, radio button, or image items: `dxLayoutCustomizeForm` enables those commands but makes them
visible only in the IDE designer). Create them in code or in the `.dfm`.

Created in code (verified: `OnClick` fires for `Checked := True`, and the second radio item unchecks the first):

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ACheck: TdxLayoutCheckBoxItem;
  ARadio: TdxLayoutRadioButtonItem;
  ASeparator: TdxLayoutSeparatorItem;
begin
  ACheck := ALayoutGroup.CreateItem(TdxLayoutCheckBoxItem) as TdxLayoutCheckBoxItem;
  ACheck.Name := 'cbNotify';
  ACheck.CaptionOptions.Text := 'Notify me by e-mail';
  ACheck.OnClick := cbNotifyClick;  // Assign before Checked if the handler must run for the initial state
  ACheck.Checked := True;

  ARadio := ALayoutGroup.CreateItem(TdxLayoutRadioButtonItem) as TdxLayoutRadioButtonItem;
  ARadio.Name := 'rbExpress';
  ARadio.CaptionOptions.Text := 'Express delivery';
  ARadio.GroupIndex := 1;           // Same GroupIndex = mutually exclusive
  ARadio.Checked := True;

  ASeparator := ALayoutGroup.CreateItem(TdxLayoutSeparatorItem) as TdxLayoutSeparatorItem;
  ASeparator.CaptionOptions.Text := 'Delivery';
  ASeparator.CaptionOptions.Visible := True;  // Hidden by default
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TdxLayoutCheckBoxItem *ACheck = static_cast<TdxLayoutCheckBoxItem*>(
  ALayoutGroup->CreateItem(__classid(TdxLayoutCheckBoxItem)));
ACheck->Name = "cbNotify";
ACheck->CaptionOptions->Text = "Notify me by e-mail";
ACheck->OnClick = cbNotifyClick;
ACheck->Checked = true;

TdxLayoutRadioButtonItem *ARadio = static_cast<TdxLayoutRadioButtonItem*>(
  ALayoutGroup->CreateItem(__classid(TdxLayoutRadioButtonItem)));
ARadio->Name = "rbExpress";
ARadio->CaptionOptions->Text = "Express delivery";
ARadio->GroupIndex = 1;
ARadio->Checked = true;

TdxLayoutSeparatorItem *ASeparator = static_cast<TdxLayoutSeparatorItem*>(
  ALayoutGroup->CreateItem(__classid(TdxLayoutSeparatorItem)));
ASeparator->CaptionOptions->Text = "Delivery";
ASeparator->CaptionOptions->Visible = true;
```

***

Configuring items declared in the `.dfm` (or created in code) by name:

# [Delphi](#tab/tabid-delphi)
```delphi
// Items declared in the .dfm
dxLayoutCheckBoxItem1.State := cbsChecked;
dxLayoutImageItem1.Image.LoadFromFile('Logo.svg');
dxLayoutRadioButtonItem1.GroupIndex := 1;
dxLayoutRadioButtonItem2.GroupIndex := 1;  // Mutually exclusive with item 1
dxLayoutRadioButtonItem1.Checked := True;
// Label created in code
(ALayoutGroup.CreateItem(TdxLayoutLabeledItem) as TdxLayoutLabeledItem).CaptionOptions.Text := 'Read the terms below.';
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxLookAndFeelPainters.hpp"  // cbsChecked
dxLayoutCheckBoxItem1->State = cbsChecked;
dxLayoutImageItem1->Image->LoadFromFile("Logo.svg");
dxLayoutRadioButtonItem1->GroupIndex = 1;
dxLayoutRadioButtonItem2->GroupIndex = 1;
dxLayoutRadioButtonItem1->Checked = true;
dynamic_cast<TdxLayoutLabeledItem*>(
  ALayoutGroup->CreateItem(__classid(TdxLayoutLabeledItem)))->CaptionOptions->Text = "Read the terms below.";
```

***
