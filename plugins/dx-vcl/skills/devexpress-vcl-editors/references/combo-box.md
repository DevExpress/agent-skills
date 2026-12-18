# TcxComboBox — DevExpress ExpressEditors (VCL)

The general-purpose combo box (unit `cxDropDownEdit`). The other core editors are in [core-editors.md](core-editors.md).

## When You Need This

- Populate a `TcxComboBox` and read the selected item
- Make the combo box list-only or editable (`DropDownListStyle`)
- Select an item by index (`ItemIndex`)

## TcxComboBox (unit `cxDropDownEdit`)

General-purpose combo box; the drop-down list is `Properties.Items` (plain `TStrings`), and `EditValue`
is the selected text.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The selected/entered text |
| `ItemIndex` | `TcxCustomComboBox` | Index of the selected item in `Properties.Items` (`-1` if none selected); settable in code |
| `Properties.Items` | `TcxCustomComboBoxProperties` | Drop-down list values (`TStrings`) |
| `Properties.Sorted` | `TcxCustomComboBoxProperties` | Sort items alphabetically |
| `Properties.DropDownListStyle` | `TcxCustomComboBoxProperties` | Active input mode (editable vs. list-only) — see below |
| `Properties.DropDownRows` | `TcxCustomComboBoxProperties` | Number of visible rows in the drop-down |
| `Properties.DropDownSizeable` / `Properties.PopupAlignment` | drop-down properties | Resizable drop-down (then `DropDownRows` is ignored); drop-down alignment relative to the editor (`TAlignment`) |
| `Properties.CharCase` | text properties | `ecNormal`, `ecUpperCase`, `ecLowerCase` |
| `Properties.ButtonGlyph` (`TdxSmartGlyph`) | drop-down properties | Custom drop-down button image (`ButtonGlyph.Assign(AGraphic)`; `Clear` restores the arrow) |
| `Properties.Items.AddObject(S, AObject)` / `ItemObject` | `TStrings` / `TcxCustomComboBox` | Attach an object to an item; `ItemObject` returns the selected item's object (`nil` if none) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxDropDownEdit;
FCombo := TcxComboBox.Create(Self);
FCombo.Parent := Self;
FCombo.Properties.Items.Add('Small');
FCombo.Properties.Items.Add('Medium');
FCombo.Properties.Items.Add('Large');
FCombo.Properties.Sorted := True;
FCombo.EditValue := 'Medium';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxDropDownEdit.hpp"
#pragma link "cxDropDownEdit"
FCombo = new TcxComboBox(this);
FCombo->Parent = this;
FCombo->Properties->Items->Add("Small");
FCombo->Properties->Items->Add("Medium");
FCombo->Properties->Items->Add("Large");
FCombo->Properties->Sorted = true;
FCombo->EditValue = "Medium";
```
***

> Need per-item images or check boxes instead of plain strings? Use `TcxImageComboBox` or
> `TcxCheckComboBox` — see [editors-and-properties.md](editors-and-properties.md).

`Properties.DropDownListStyle` is a `TcxEditDropDownListStyle` (unit `cxDropDownEdit`) — **not** the
standard VCL `TComboBox.Style`/`csDropDownList`. Its members:

| Value | Behavior |
|---|---|
| `lsEditList` | (default) Users can type a value not in the list; partial matches autocomplete |
| `lsEditFixedList` | Typed input autocompletes against the list, but users cannot add new values |
| `lsFixedList` | Typing is disabled; users can only pick from the drop-down |

# [Delphi](#tab/tabid-delphi)
```delphi
FCombo.Properties.DropDownListStyle := lsFixedList; // read-only selection, no free typing
```

# [C++](#tab/tabid-cpp)
```cpp
FCombo->Properties->DropDownListStyle = lsFixedList; // read-only selection, no free typing
```

***

Map the selected item back to your data with `ItemIndex`, not by re-searching `EditValue`:

```delphi
ACity := Cities[FCombo.ItemIndex]; // FCombo.ItemIndex is -1 if nothing is selected
```

Or store the object with the item and read `ItemObject` in `Properties.OnChange`:

# [Delphi](#tab/tabid-delphi)
```delphi
FCombo.Properties.Items.AddObject(AComponent.Name, AComponent);
// ...
procedure TMyForm.FComboPropertiesChange(Sender: TObject);
begin
  if FCombo.ItemObject is TComponent then
    Caption := TComponent(FCombo.ItemObject).ClassName;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
FCombo->Properties->Items->AddObject(AComponent->Name, AComponent);
// ...
void __fastcall TMyForm::FComboPropertiesChange(TObject *Sender)
{
  TComponent *AComponent = dynamic_cast<TComponent*>(FCombo->ItemObject);
  if (AComponent) Caption = AComponent->ClassName();
}
```
***

---
