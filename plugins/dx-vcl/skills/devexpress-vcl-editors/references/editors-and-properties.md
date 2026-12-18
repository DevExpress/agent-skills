# Editors & Editor Properties — DevExpress ExpressEditors (VCL)

## When You Need This

- The `Properties` object and shared options
- `TcxImageComboBox`, `TcxCheckComboBox`, `TcxButtonEdit`
- `OnChange`

## The Properties Object

- Every editor's settings and editor-specific events live in `Properties` (base class `TcxCustomEditProperties`,
  unit `cxEdit`). A standalone editor, its data-aware `TcxDB*` twin, and the in-place editor of a grid column
  all use the **same** properties class (e.g. `TcxComboBoxProperties`).
- Assigning `Editor.RepositoryItem` makes the editor use the repository item's `Properties`; its own settings are
  restored when `RepositoryItem` is cleared (see [repository-and-styles.md](repository-and-styles.md)).
- **Autocomplete**: text editors complete typed text from `Properties.LookupItems` (`TStrings`); editors with a
  drop-down list also use it for incremental search.
- **Data-aware defaults**: `ReadOnly` (from `TField.CanModify` — a read-only field stays read-only even with
  `ReadOnly := False`), `Alignment` (`TField.Alignment`), `MaxLength` (`TField.Size`), `MinValue`/`MaxValue`
  (integer/float/BCD field limits), `EditMask` (`TField.EditMask`), spin `ValueType` (`vtFloat` for float/currency/BCD),
  `DisplayFormat` (`TNumericField.DisplayFormat`). Revert overrides with `Properties.RestoreDefaults`.

### Options shared by many editors

| `Properties.*` | Applies to | Values / notes |
|---|---|---|
| `Alignment.Horz` / `Alignment.Vert` | text-based editors, labels | `taLeftJustify`, `taRightJustify`, `taCenter` / `taTopJustify`, `taBottomJustify`, `taVCenter` (`TcxEditVertAlignment`). `TcxMemo`, `TcxCheckBox`, `TdxToggleSwitch` use a plain `Alignment: TAlignment` instead |
| `CharCase` | text-based editors | `ecNormal`, `ecUpperCase`, `ecLowerCase` |
| `ImmediatePost` | all | Post the value on every change (`OnEditValueChanged` fires immediately) instead of on exit |
| `ReadOnly` | all | Block user input |
| `DropDownRows` / `DropDownSizeable` / `PopupAlignment` / `ButtonGlyph` | drop-down editors | Visible rows / resizable drop-down / drop-down alignment / custom drop-down button image |
| `IncrementalFiltering` + `IncrementalFilteringOptions` | combo, lookup, color/font combos | Filter the list as the user types; options set: `ifoHighlightSearchText`, `ifoUseContainsOperator` (match anywhere, not only at the start) |
| `ValidationOptions` / `ValidateOnEnter` / `OnValidate` | all | See [Validating User Input](input-validation.md#validating-user-input) |

Verified `.dfm`:

```dfm
Properties.Alignment.Horz = taRightJustify
Properties.ImmediatePost = True
Properties.IncrementalFiltering = True
Properties.IncrementalFilteringOptions = [ifoHighlightSearchText, ifoUseContainsOperator]
```

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TcxComboBox`, `TcxComboBoxProperties` | `cxDropDownEdit` | Drop-down combo editor and its settings (see [core-editors.md](core-editors.md)) |
| `TcxImageComboBox`, `TcxImageComboBoxItem`, `TcxImageComboBoxProperties` | `cxImageComboBox` | Combo with per-item image/description/value |
| `TcxCheckComboBox`, `TcxCheckComboBoxProperties` | `cxCheckComboBox` | Multi-check drop-down |
| `TcxCheckStates`, `CalculateCheckStates` | `cxCheckBox` | Check-states array type + helper function |
| `cbsChecked` (and other `TcxCheckBoxState` values) | `cxLookAndFeelPainters` | State constant used with `TcxCheckStates` |
| `TcxButtonEdit` | `cxButtonEdit` | Editor with embedded buttons |
| `TcxEditButton`, `TcxEditButtonKind` (`bkGlyph`) | `cxEdit` | Editor button object and its content-type value |

---

## TcxImageComboBox (unit `cxImageComboBox`)

A combo box whose items each carry an image, a description, and an arbitrary `Value`; `EditValue`
holds the selected item's `Value`. It is always pick-only (no typing): it has no `DropDownListStyle`.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | Value of the selected item |
| `ItemIndex` | editor (inherited from `TcxCustomComboBox`) | Index of the selected item in `Properties.Items`; `-1` if none is selected — use this to map the selection back to an index into your own data |
| `Properties.Items` | `TcxCustomImageComboBoxProperties` | Item collection (`TcxImageComboBoxItems`) |
| `TcxImageComboBoxItem.ImageIndex` / `.Description` / `.Value` | `TcxImageComboBoxItem` | Per-item image index, display text, stored value |
| `Properties.Images` / `Properties.LargeImages` | `TcxCustomImageComboBoxProperties` | Image list(s) supplying item glyphs |
| `Properties.ShowDescriptions` | `TcxCustomImageComboBoxProperties` | Show/hide the description text next to the image |
| `Properties.DefaultImageIndex` / `Properties.DefaultDescription` | `TcxCustomImageComboBoxProperties` | Fallback image/text when no item matches `EditValue` |
| `Properties.ImageAlign` | `TcxCustomImageComboBoxProperties` | Image position: `iaLeft` (default), `iaRight` |

See the [SKILL.md](../SKILL.md) Quick Start Example for the population example (add items inside
`BeginUpdate`/`EndUpdate`, then set `EditValue`).

---

## TcxCheckComboBox (unit `cxCheckComboBox`)

A combo box whose drop-down lists items with check boxes; `EditValue` encodes the set of checked items
(format controlled by `Properties.EditValueFormat`).

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | Encoded checked-items value |
| `Properties.Items` | `TcxCustomCheckComboBoxProperties` | Item collection (`TcxCheckComboBoxItems`) |
| `TcxCheckComboBoxItem.Description` / `.ShortDescription` | `TcxCheckComboBoxItem` | Full and abbreviated item text |
| `Properties.AllowGrayed` | `TcxCustomCheckComboBoxProperties` | Deprecated (not stored, no effect) — do not use |
| `Properties.Delimiter` | `TcxCustomCheckComboBoxProperties` | Separator used when joining checked item text |
| `Properties.EditValueFormat` | `TcxCheckStatesValueFormat` (unit `cxCheckBox`) | How `EditValue` encodes the checked states (verified, items Mon..Fri with Tue+Thu checked): `cvfInteger` (default) bitmask `10`; `cvfIndices` `';1,3'`; `cvfCaptions` `';7:Tuesday8:Thursday'` (`;` + `<length>:<Description>` per checked item); `cvfStatesString` `'01010'` (one `Ord(TcxCheckBoxState)` digit per item). A plain `'Tuesday;Thursday'` checks nothing; switching the format converts the current value |
| `Properties.ShowEmptyText` / `Properties.EmptySelectionText` | `TcxCustomCheckComboBoxProperties` | Placeholder text shown when nothing is checked |

### Populate a check combo box

Add items with `Items.Add` (set `Description`/`ShortDescription`) or the `AddCheckItem` shortcut, then
check items by setting `EditValue` — with the default `EditValueFormat` (`cvfInteger`), `EditValue` is a
bitmask where bit *N* corresponds to item *N*.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCheckComboBox;
FCheckCombo := TcxCheckComboBox.Create(Self);
FCheckCombo.Parent := Self;
FCheckCombo.Properties.Items.AddCheckItem('Sunday', 'Sun');
FCheckCombo.Properties.Items.AddCheckItem('Monday', 'Mon');
FCheckCombo.Properties.Items.AddCheckItem('Tuesday', 'Tue');
FCheckCombo.EditValue := 5; // bits 0 and 2 -> checks "Sunday" and "Tuesday"
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxCheckComboBox.hpp"
#pragma link "cxCheckComboBox"
FCheckCombo = new TcxCheckComboBox(this);
FCheckCombo->Parent = this;
FCheckCombo->Properties->Items->AddCheckItem("Sunday", "Sun");
FCheckCombo->Properties->Items->AddCheckItem("Monday", "Mon");
FCheckCombo->Properties->Items->AddCheckItem("Tuesday", "Tue");
FCheckCombo->EditValue = 5; // bits 0 and 2 -> checks "Sunday" and "Tuesday"
```
***

`.dfm` items (check with `EditValue`, not per item; `EditValue` goes **after** `Properties.Items`, as the IDE
writes it — before the items it loads with nothing checked) (verified):

```dfm
object cxCheckComboBox1: TcxCheckComboBox
  Left = 16
  Top = 16
  Properties.EmptySelectionText = 'None selected'
  Properties.Items = <
    item
      Description = 'Circle'
    end
    item
      Description = 'Rectangle'
    end
    item
      Description = 'Ellipse'
    end>
  EditValue = 5
  TabOrder = 0
  Width = 200
end
```

See [Read check combo box states](#read-check-combo-box-states) below to inspect which items are checked.

---

## TcxButtonEdit (unit `cxButtonEdit`)

A single-line text editor (with mask support) that hosts one or more embedded buttons.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The entered text |
| `Properties.Buttons` (`TcxEditButtons`) | `TcxButtonEditProperties` | Button collection: `Buttons[I]` (C++ `Buttons->Items[I]`), `Buttons.Add`. Published only by button-based editors — `TcxTextEdit` has none: to add a button to a text box, change its class to `TcxButtonEdit` (`.dfm` + form field; `Properties.OnChange` and text settings carry over) |
| `Properties.ViewStyle` | `TcxCustomTextEditProperties` | How text and buttons are shown (`vsNormal`, `vsHideCursor`, `vsButtonsOnly`, `vsButtonsAutoWidth`) |
| `Properties.OnButtonClick(Sender; AButtonIndex: Integer)` | `TcxCustomEditProperties` | Fires when a button is clicked |
| `TcxEditButton.Kind` / `.Glyph` (unit `cxEdit`) | `TcxEditButton` | Content type: `bkEllipsis`, `bkDown` (arrow), `bkGlyph` (`Glyph` or `ImageIndex`), `bkText` (`Caption`) / custom glyph |
| `TcxEditButton.Caption` / `ImageIndex` / `Hint` / `Width` | `TcxEditButton` | Text for `bkText`; image from `Properties.Images` for `bkGlyph`; tooltip; width (0 = default) |
| `TcxEditButton.LeftAlignment` / `Visible` / `Enabled` / `Default` / `Action` | `TcxEditButton` | Put the button at the left edge; hide/disable it; `Default` = the button activated by Ctrl+Enter; an `Action` runs on click |
| `Properties.Images` | `TcxButtonEditProperties` | Image list for button `ImageIndex` |

`.dfm` — one button of each kind; `Properties.OnButtonClick` receives the button's index (verified):

```dfm
object cxButtonEdit1: TcxButtonEdit
  Left = 16
  Top = 16
  Properties.Buttons = <
    item
      Default = True
      Kind = bkEllipsis
    end
    item
      Kind = bkDown
    end
    item
      Caption = '$'
      Kind = bkText
      LeftAlignment = True
    end
    item
      ImageIndex = 0
      Kind = bkGlyph
    end>
  Properties.Images = cxImageList1
  Properties.OnButtonClick = cxButtonEdit1PropertiesButtonClick
  TabOrder = 0
  Width = 250
end
```

Replace the default ellipsis with a custom (SVG) glyph and handle clicks:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxEdit, cxButtonEdit;
var
  AEditButton: TcxEditButton;
begin
  AEditButton := cxButtonEdit1.Properties.Buttons[0];
  AEditButton.Kind := bkGlyph;                   // content type "Glyph"
  AEditButton.Glyph.LoadFromFile('Search.svg');
end;

procedure TMyForm.cxButtonEdit1PropertiesButtonClick(Sender: TObject; AButtonIndex: Integer);
begin
  if AButtonIndex = 0 then
    { open a search dialog, etc. };
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxEdit.hpp"
#include "cxButtonEdit.hpp"
#pragma link "cxButtonEdit"
TcxEditButton *AEditButton = cxButtonEdit1->Properties->Buttons->Items[0];
AEditButton->Kind = bkGlyph;
AEditButton->Glyph->LoadFromFile("Search.svg");

void __fastcall TMyForm::cxButtonEdit1PropertiesButtonClick(TObject *Sender, int AButtonIndex)
{
  if (AButtonIndex == 0) { /* open a search dialog, etc. */ }
}
```
***

## Common Scenarios

To assign an editor as a grid in-place editor (`PropertiesClass`), see [in-place-editor-catalog.md](in-place-editor-catalog.md#how-to-assign-an-in-place-editor).

### Read check combo box states

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxCheckBox,       // Declares the CalculateCheckStates global function
  cxCheckComboBox;  // Declares the TcxCheckComboBox class and related types

procedure TMyForm.cxButton1Click(Sender: TObject);
var
  AProperties: TcxCheckComboBoxProperties;
  AValue: Variant;
  ACheckStates: TcxCheckStates;
  I: Integer;
begin
  AValue := cxCheckComboBox1.EditValue;
  AProperties := cxCheckComboBox1.Properties;
  CalculateCheckStates(AValue, AProperties.Items, AProperties.EditValueFormat, ACheckStates);
  cxMemo1.Clear;
  for I := 0 to Length(ACheckStates) - 1 do
    if ACheckStates[I] = cbsChecked then
      cxMemo1.Lines.Add('Checked')
    else
      cxMemo1.Lines.Add('Unchecked');
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxCheckBox.hpp"
#include "cxCheckComboBox.hpp"
#pragma link "cxCheckBox"
#pragma link "cxCheckComboBox"

void __fastcall TMyForm::cxButton1Click(TObject *Sender)
{
  TcxCheckComboBoxProperties *AProperties;
  TcxCheckStates ACheckStates;
  Variant AValue = cxCheckComboBox1->EditValue;
  AProperties = cxCheckComboBox1->Properties;
  CalculateCheckStates(AValue, interface_cast<IcxCheckItems>(AProperties->Items),
    AProperties->EditValueFormat, ACheckStates);
  cxMemo1->Clear();
  for (int i = 0; i < ACheckStates.Length; i++)
    if (ACheckStates[i] == cbsChecked)
      cxMemo1->Lines->Add("Checked");
    else
      cxMemo1->Lines->Add("Unchecked");
}
```

***

Validating user input (`Properties.OnValidate`): [input-validation.md](input-validation.md).

## Reacting to Value Changes (OnChange)

`Properties.OnChange` (`TNotifyEvent`) occurs when the value within an editor changes. Text editors
fire it when the display value provided by `TcxCustomEdit.Text` changes. Image editors fire it when
the image changes. Check box controls fire it when the checked state changes. The editor's
`DoOnChange` virtual method fires this event.

| Member | On | Description |
|---|---|---|
| `Properties.OnChange` | `TcxCustomEditProperties` | `TNotifyEvent`; fires when the editor's value changes |

Mirror a text editor's value into a label as the user types:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxTextEdit;

procedure TMyForm.cxTextEdit1PropertiesChange(Sender: TObject);
begin
  cxLabel1.Caption := cxTextEdit1.Text;
end;

// Assign the handler
cxTextEdit1.Properties.OnChange := cxTextEdit1PropertiesChange;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxTextEdit.hpp"

void __fastcall TMyForm::cxTextEdit1PropertiesChange(TObject *Sender)
{
  cxLabel1->Caption = cxTextEdit1->Text;
}

// Assign the handler
cxTextEdit1->Properties->OnChange = cxTextEdit1PropertiesChange;
```
***

## Troubleshooting

- **`CalculateCheckStates` undeclared**: add `cxCheckBox` to `uses` (Delphi) / `#include "cxCheckBox.hpp"` + `#pragma link "cxCheckBox"` (C++).
