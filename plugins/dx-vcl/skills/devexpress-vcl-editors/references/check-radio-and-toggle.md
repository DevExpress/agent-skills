# Check Groups, Radio Groups & Toggle Switch — DevExpress ExpressEditors (VCL)

Multi-choice (`TcxCheckGroup`, `TcxCheckListBox`), single-choice (`TcxRadioGroup`, `TcxRadioButton`), on/off
(`TdxToggleSwitch`) editors, and the check-box group box `TdxCheckGroupBox`.

## When You Need This

- `TcxCheckGroup`, `TcxRadioGroup`, `TdxToggleSwitch`, `TcxCheckListBox`, `TdxCheckGroupBox`

## TcxCheckGroup (unit `cxCheckGroup`)

A group of check boxes; items are held in `Properties.Items` and states in `States`.

| Member | On | Description |
|---|---|---|
| `Properties.Items` | `TcxCustomCheckGroupProperties` | The check box collection (`TcxCheckGroupItems`) |
| `States` | editor | Check states of the items |
| `Properties.EditValueFormat` | `TcxCustomCheckGroupProperties` | How the edit value encodes states |
| `Properties.OnStatesToEditValue` | `TcxCustomCheckGroupProperties` | Custom state-to-value conversion |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCheckGroup, cxLookAndFeelPainters;
FCheckGroup := TcxCheckGroup.Create(Self);
FCheckGroup.Parent := Self;
FCheckGroup.Properties.Items.Add.Caption := 'Bold';
FCheckGroup.Properties.Items.Add.Caption := 'Italic';
FCheckGroup.States[0] := cbsChecked;  // TcxCheckBoxState, unit cxLookAndFeelPainters
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxCheckGroup.hpp"
#include "cxLookAndFeelPainters.hpp"
#pragma link "cxCheckGroup"
FCheckGroup = new TcxCheckGroup(this);
FCheckGroup->Parent = this;
FCheckGroup->Properties->Items->Add()->Caption = "Bold";
FCheckGroup->Properties->Items->Add()->Caption = "Italic";
FCheckGroup->States[0] = cbsChecked;
```
***

---

## TcxRadioGroup (unit `cxRadioGroup`)

A group of radio buttons; the selected item is `ItemIndex`, and its `Value` becomes `EditValue`.

| Member | On | Description |
|---|---|---|
| `ItemIndex` | editor | Index of the selected radio button |
| `Properties.Items` | `TcxCustomRadioGroupProperties` | Radio item collection (`TcxRadioGroupItems`) |
| `Properties.Columns` | `TcxCustomRadioGroupProperties` | Number of columns |
| `Properties.DefaultValue` | `TcxCustomRadioGroupProperties` | Value when nothing is selected |
| `Caption` / `Properties.OnChange` | editor / properties | Group caption / selection changed (`ItemIndex = -1` clears the selection) |

Verified `.dfm`:

```dfm
object cxRadioGroup1: TcxRadioGroup
  Left = 16
  Top = 16
  Caption = 'Shape'
  Properties.Columns = 2
  Properties.Items = <
    item
      Caption = 'Circle'
      Value = 0
    end
    item
      Caption = 'Square'
      Value = 1
    end>
  Properties.OnChange = cxRadioGroup1PropertiesChange
  ItemIndex = 0
  TabOrder = 0
  Height = 60
  Width = 200
end
```

A single radio button outside a group is `TcxRadioButton` (unit `cxRadioGroup`, a skinnable `TRadioButton`:
`Caption`, `Checked`, `GroupIndex` — buttons with the same `GroupIndex` on the same parent are mutually exclusive, `OnClick`).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxRadioGroup;
FRadio := TcxRadioGroup.Create(Self);
FRadio.Parent := Self;
with FRadio.Properties.Items.Add do begin Caption := 'Small'; Value := 1; end;
with FRadio.Properties.Items.Add do begin Caption := 'Large'; Value := 2; end;
FRadio.Properties.Columns := 2;
FRadio.ItemIndex := 0;  // EditValue = 1
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxRadioGroup.hpp"
#pragma link "cxRadioGroup"
FRadio = new TcxRadioGroup(this);
FRadio->Parent = this;
TcxRadioGroupItem *AItem = FRadio->Properties->Items->Add();
AItem->Caption = "Small"; AItem->Value = 1;
AItem = FRadio->Properties->Items->Add();
AItem->Caption = "Large"; AItem->Value = 2;
FRadio->Properties->Columns = 2;
FRadio->ItemIndex = 0;
```
***

---

## TdxToggleSwitch (unit `dxToggleSwitch`)

A two/three-state toggle switch mapped to check-box semantics (`Checked` / `State`).

| Member | On | Description |
|---|---|---|
| `Checked` | editor | On/off state |
| `State` | editor | Full state (checked / unchecked / grayed) |
| `Properties.AllowGrayed` | `TcxCustomCheckBoxProperties` (unit `cxCheckBox`; inherited — `TdxCustomToggleSwitchProperties` descends from it) | Enable the intermediate state |
| `Caption` / `Properties.Alignment` | editor / properties | Text and its side: `taLeftJustify`, `taRightJustify`, `taCenter` (`TAlignment`) |
| `Properties.StateIndicator.Kind` | `TdxToggleSwitchStateIndicator` | `sikNone` (default), `sikText`, `sikGlyph` |
| `Properties.StateIndicator.OnText` / `OffText` | same | Text for `sikText` (defaults "On"/"Off") |
| `Properties.StateIndicator.OnGlyph` / `OffGlyph` (`TdxSmartGlyph`) | same | Images for `sikGlyph` |
| `Properties.StateIndicator.Position` | same | `sipOutside` (default, next to the switch) or `sipInside` (on the thumb track) |
| `Properties.OnChange` | properties | State changed (read `Checked`/`State`) |

Verified `.dfm`:

```dfm
object dxToggleSwitch1: TdxToggleSwitch
  Left = 16
  Top = 16
  Caption = 'Wi-Fi'
  Checked = True
  Properties.StateIndicator.Kind = sikText
  Properties.StateIndicator.OffText = 'Line'
  Properties.StateIndicator.OnText = 'Area'
  Properties.OnChange = dxToggleSwitch1PropertiesChange
  TabOrder = 0
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxToggleSwitch;
FToggle := TdxToggleSwitch.Create(Self);
FToggle.Parent := Self;
FToggle.Checked := True;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxToggleSwitch.hpp"
#pragma link "dxToggleSwitch"
FToggle = new TdxToggleSwitch(this);
FToggle->Parent = this;
FToggle->Checked = true;
```
***

---

## TcxCheckListBox (unit `cxCheckListBox`)

A list box with a check box per item; skinnable counterpart of `TCheckListBox`.

| Member | Description |
|---|---|
| `Items.Add` → `TcxCheckListBoxItem` | `Text`, `State` (`TcxCheckBoxState`), `Enabled`, `ImageIndex`; public only: `Checked`, `ItemObject`. In the `.dfm` write `State = cbsChecked` (an item `Checked` line fails to load) |
| `Items.BeginUpdate` / `EndUpdate`, `ItemIndex`, `Sorted`, `Columns` (0 = single column) | List handling |
| `EditValue` / `EditValueFormat` | All check states encoded like `TcxCheckComboBox` (`cvfInteger` default, `cvfIndices`, `cvfCaptions`, `cvfStatesString`) |
| `ShowChecks` (default `True`), `AllowGrayed` | Hide check boxes / allow the third state |
| `Images` + `ImageLayout` | Item images: `ilBeforeChecks` (default), `ilAfterChecks` |
| `OnClickCheck(Sender; AIndex: Integer; APrevState, ANewState: TcxCheckBoxState)` / `OnEditValueChanged` | A check box was toggled / `EditValue` changed |
| `MoveSelection(ADest)` | Move selected items to another list (drag-and-drop) |

Verified `.dfm`:

```dfm
object cxCheckListBox1: TcxCheckListBox
  Left = 16
  Top = 16
  Width = 200
  Height = 120
  Columns = 2
  Images = cxImageList1
  Items = <
    item
      ImageIndex = 0
      Text = 'Alpha'
    end
    item
      State = cbsChecked
      Text = 'Beta'
    end>
  TabOrder = 0
  OnEditValueChanged = cxCheckListBox1EditValueChanged
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCheckListBox;
var AItem: TcxCheckListBoxItem;
begin
  cxCheckListBox1.Items.BeginUpdate;
  try
    AItem := cxCheckListBox1.Items.Add;
    AItem.Text := 'Gamma';
    AItem.Checked := True;
    cxCheckListBox1.Items[0].Enabled := False;  // grayed-out, cannot be toggled
  finally
    cxCheckListBox1.Items.EndUpdate;
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxCheckListBox.hpp"
#pragma link "cxCheckListBox"
cxCheckListBox1->Items->BeginUpdate();
try
{
  TcxCheckListBoxItem *AItem = cxCheckListBox1->Items->Add();
  AItem->Text = "Gamma";
  AItem->Checked = true;
  cxCheckListBox1->Items->Items[0]->Enabled = false;
}
__finally
{
  cxCheckListBox1->Items->EndUpdate();
}
```
***

---

## TdxCheckGroupBox (unit `dxCheckGroupBox`)

A group box whose caption has a check box. With the default `CheckBox.CheckAction = cbaToggleChildrenEnabledState`,
unchecking it disables every child control (`cbaNone` only toggles the check box). Data-aware twin:
`TdxDBCheckGroupBox` (`dxDBCheckGroupBox`).

| Member | Description |
|---|---|
| `CheckBox.Checked` (default `True`) / `CheckBox.Visible` / `CheckBox.CheckAction` | Caption check box state, visibility, effect on children |
| `Alignment` (`TcxCaptionAlignment`, unit `cxGroupBox`) | Caption position: `alTopLeft` (default), `alTopCenter`, `alTopRight`, `alBottomLeft`..., `alLeftTop`..., `alRightTop`..., `alCenterCenter` |
| `PanelStyle.Active` / `PanelStyle.CaptionIndent` | Panel look (no frame) / caption indent (default 2) |
| `Properties.OnChange` / `OnEditValueChanged` | Check box toggled |
| `Focusable` | Whether the caption check box takes focus |

Child controls are nested `object` blocks inside the group box block (verified):

```dfm
object dxCheckGroupBox1: TdxCheckGroupBox
  Left = 16
  Top = 16
  Caption = 'Proxy'
  Properties.OnChange = dxCheckGroupBox1PropertiesChange
  TabOrder = 0
  Height = 80
  Width = 250
  object cxTextEdit1: TcxTextEdit
    Left = 12
    Top = 28
    TabOrder = 0
    Width = 200
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxCheckGroupBox, cxGroupBox;
dxCheckGroupBox1.CheckBox.Checked := False;   // disables cxTextEdit1
dxCheckGroupBox1.Alignment := alTopCenter;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxCheckGroupBox.hpp"
#pragma link "dxCheckGroupBox"
dxCheckGroupBox1->CheckBox->Checked = false;
dxCheckGroupBox1->Alignment = alTopCenter;
```
***

## Troubleshooting

- **Check/radio group empty**: define `Properties.Items` (in the `.dfm` or code).
- **Toggle intermediate state ignored**: set `Properties.AllowGrayed := True`.
