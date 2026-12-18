# Core Editors — DevExpress ExpressEditors (VCL)

Everyday editors: text, combo box, spin, date, currency, and check box. `TcxButton` → [buttons.md](buttons.md).
`TcxImageComboBox`, `TcxCheckComboBox`, `TcxButtonEdit` → [editors-and-properties.md](editors-and-properties.md).

## When You Need This

- `TcxTextEdit`, `TcxSpinEdit`, `TcxDateEdit`, `TcxCurrencyEdit`, `TcxCheckBox`
- `TcxDB*` binding

## Data Binding

Most editors have a data-aware twin with a `DataBinding` (`TcxDBEditDataBinding`) property instead of a
directly set `EditValue`. Unit `cxDBEdit` declares `TcxDBTextEdit`, `TcxDBMaskEdit`, `TcxDBMemo`, `TcxDBComboBox`,
`TcxDBImageComboBox`, `TcxDBButtonEdit`, `TcxDBSpinEdit`, `TcxDBCalcEdit`, `TcxDBCurrencyEdit`, `TcxDBDateEdit`,
`TcxDBTimeEdit`, `TcxDBCheckBox`, `TcxDBRadioGroup`, `TcxDBBlobEdit`, `TcxDBImage`, `TcxDBHyperLinkEdit`,
`TcxDBMRUEdit`, `TcxDBPopupEdit`, `TcxDBListBox`. Others live in their own `*DB*` unit (`TcxDBLookupComboBox` in
`cxDBLookupComboBox`, `TcxDBCheckComboBox` in `cxDBCheckComboBox`, `TdxDBToggleSwitch` in `dxDBToggleSwitch`, ...).

To bind an editor to a database field:

1. Declare a dataset (e.g. `TTable`, `TFDQuery`) on the form and set it `Active`.
2. Declare a `TDataSource` and set its `DataSet` to the dataset.
3. Set the editor's `DataBinding.DataSource` to the data source, and `DataBinding.DataField` to the
   dataset field name.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxDBEdit;
FDBText := TcxDBTextEdit.Create(Self);
FDBText.Parent := Self;
FDBText.DataBinding.DataSource := DataSource1;
FDBText.DataBinding.DataField := 'CustomerName';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxDBEdit.hpp"
#pragma link "cxDBEdit"
FDBText = new TcxDBTextEdit(this);
FDBText->Parent = this;
FDBText->DataBinding->DataSource = DataSource1;
FDBText->DataBinding->DataField = "CustomerName";
```
***

To change a bound value in code, write the **field** (`DataSet.Edit; DataSet.FieldByName('Qty').Value := 9;
DataSet.Post;`; C++ `DataSet->FieldByName("Qty")->Value = 9;`) — the bound editors refresh themselves. Assigning `EditValue`/`Checked` on a `TcxDB*` editor is
not reliably written to the field (verified: a lookup combo's and a check box's new value were lost on `Post`).

---

## TcxTextEdit (unit `cxTextEdit`)

The simplest single-line text editor; `EditValue` is the entered string.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The entered text |
| `Properties.MaxLength` | `TcxCustomTextEditProperties` | Maximum number of characters a user can enter |
| `Properties.CharCase` | `TcxCustomTextEditProperties` | Forces the text to normal/upper/lower case |
| `Properties.PasswordChar` | `TcxCustomTextEditProperties` | Character displayed in place of the actual input |
| `Properties.EchoMode` | `TcxCustomTextEditProperties` | Text display mode (normal, password, no echo) |
| `Properties.ShowPasswordRevealButton` | `TcxCustomTextEditProperties` | Eye button that shows a password while pressed (with `EchoMode = eemPassword`) |
| `Properties.UseNullString` / `Properties.Nullstring` | `TcxCustomTextEditProperties` | Gray placeholder text shown while the value is `Null` (assign `EditValue := Null` when the text is cleared) |
| `Properties.LookupItems` (`TStrings`) | `TcxCustomTextEditProperties` | Autocomplete list (`.dfm`: `Properties.LookupItems.Strings = (...)`) |
| `Properties.Alignment.Horz` | `TcxCustomEditProperties` | `taLeftJustify`, `taRightJustify`, `taCenter` (same on every text-based editor) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxTextEdit;
FText := TcxTextEdit.Create(Self);
FText.Parent := Self;
FText.Properties.MaxLength := 40;
FText.EditValue := 'Jane Doe';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxTextEdit.hpp"
#pragma link "cxTextEdit"
FText = new TcxTextEdit(this);
FText->Parent = this;
FText->Properties->MaxLength = 40;
FText->EditValue = "Jane Doe";
```
***

A password field uses the same class with `EchoMode`/`PasswordChar`:

# [Delphi](#tab/tabid-delphi)
```delphi
FPassword := TcxTextEdit.Create(Self);
FPassword.Parent := Self;
FPassword.Properties.EchoMode := eemPassword;
FPassword.Properties.PasswordChar := '*';
```
# [C++](#tab/tabid-cpp)
```cpp
FPassword = new TcxTextEdit(this);
FPassword->Parent = this;
FPassword->Properties->EchoMode = eemPassword;
FPassword->Properties->PasswordChar = '*';
```
***

---

TcxComboBox (unit `cxDropDownEdit`): [combo-box.md](combo-box.md).

## TcxSpinEdit (unit `cxSpinEdit`)

General-purpose numeric spin editor; `EditValue` holds the number.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The numeric value |
| `Properties.ValueType` | `TcxCustomSpinEditProperties` | Value's data type (integer, float, currency) |
| `Properties.Increment` / `LargeIncrement` | `TcxCustomSpinEditProperties` | Step per click / per PgUp-PgDn and fast-button click (`SpinButtons.ShowFastButtons`) |
| `Properties.MinValue` / `MaxValue` | `TcxCustomTextEditProperties` | Value range (equal values = no limit); typed out-of-range text is silently clamped to the bound (before `OnValidate`); spin editors raise "out of bounds" only with `Properties.ExceptionOnInvalidInput` |
| `Properties.Circular` | `TcxCustomSpinEditProperties` | Wrap the value around at the min/max bound |
| `Properties.SpinButtons.Position` | `TcxSpinEditButtons` | `sbpVert` (default, stacked), `sbpHorzRight` (both at right), `sbpHorzLeftRight` (one at each side) |
| `Properties.SpinButtons.ShowFastButtons` / `.Visible` | `TcxSpinEditButtons` | Extra fast (`LargeIncrement`) buttons / hide the spin buttons |
| `Properties.ValueType` | `TcxCustomSpinEditProperties` | `vtInt` (default) or `vtFloat` (needed for fractional `Increment`) |
| `Properties.DisplayFormat` / `EditFormat` / `UseDisplayFormatWhenEditing` | numeric properties | Format strings such as `'#,###'` for the unfocused / focused editor |
| `Properties.ImmediatePost` | `TcxCustomEditProperties` | Post the value (fire `OnEditValueChanged`) on every spin click/keystroke instead of on exit |

In a `.dfm`, a limit equal to `0` is stored with an extra line: `Properties.AssignedValues.MinValue = True`
(and `.MaxValue = True`) — write it when you need `MinValue = 0`/`MaxValue = 0` as a real bound.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxSpinEdit;
FSpin := TcxSpinEdit.Create(Self);
FSpin.Parent := Self;
FSpin.Properties.Increment := 5;
FSpin.EditValue := 10;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxSpinEdit.hpp"
#pragma link "cxSpinEdit"
FSpin = new TcxSpinEdit(this);
FSpin->Parent = this;
FSpin->Properties->Increment = 5;
FSpin->EditValue = 10;
```
***

---

## TcxDateEdit (unit `cxCalendar`)

Single-line editor with a drop-down calendar; the value is `EditValue` (`TDateTime`).

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The date/time value |
| `Properties.Kind` | `TcxCustomDateEditProperties` | Edit mode: date only or date + time |
| `Properties.MinDate` / `Properties.MaxDate` | `TcxCustomDateEditProperties` | Allowed selection/input range |
| `Properties.InputKind` | `TcxCustomDateEditProperties` | How typed input is validated |
| `Properties.DateButtons` | `TcxCustomDateEditProperties` | Set of `TDateButton`: `btnClear`, `btnNow` (only with `Kind = ckDateTime`), `btnToday` |
| `Properties.View` | `TcxCustomDateEditProperties` | Drop-down calendar look: `cavDefault`, `cavClassic`, `cavModern`, `cavTouchUI` |
| `Properties.ShowTime` (default `True`) / `Properties.WeekNumbers` | `TcxCustomDateEditProperties` | Time part in the calendar for `ckDate`; week-number column |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCalendar;
FDate := TcxDateEdit.Create(Self);
FDate.Parent := Self;
FDate.Properties.Kind := ckDate;
FDate.EditValue := Date;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxCalendar.hpp"
#pragma link "cxCalendar"
FDate = new TcxDateEdit(this);
FDate->Parent = this;
FDate->Properties->Kind = ckDate;
FDate->EditValue = Date();
```
***

### Smart date input (`SmartTextToDate`)

With `Properties.InputKind` = `ikStandard` or `ikRegExpr`, users can type words such as "today", "yesterday",
"tomorrow", weekday names, "bom"/"eom", optionally with `+N`/`-N`. The editor uses the global
`SmartTextToDate(const AText: string; var ADate: TDateTime): Boolean` (unit `cxDateUtils`). To recognize extra
words, assign your own parser of the same signature to the global `SmartTextToDateFunc` (called when the built-in
conversion fails). To rename a keyword, call `cxSetResourceString(@cxSDateToday, 'current_day')` (`cxSetResourceString` is in unit `dxCore`;
`cxSDateToday` and the other smart-input strings are in `cxLibraryStrs` — add both to `uses`; C++:
`#include "cxLibraryStrs.hpp"` and `cxSetResourceString(&_cxSDateToday, "current_day")`), then `cxFormatController.GetFormats;
cxFormatController.NotifyListeners;` (unit `cxFormats`) so editors rebuild their masks. With `ikRegExpr`, custom
words must also be inserted into `cxFormatController.RegExprDateEditMask`.

---

## TcxCurrencyEdit (unit `cxCurrencyEdit`)

Numeric editor formatted for currency values; `EditValue` holds the amount.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The currency amount |
| `Properties.DecimalPlaces` | `TcxCustomCurrencyEditProperties` | Number of decimal places while focused |
| `Properties.UseThousandSeparator` | `TcxCustomCurrencyEditProperties` | Show thousand separators |
| `Properties.Nullable` | `TcxCustomCurrencyEditProperties` | Whether a Null edit value is allowed/displayed specially |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCurrencyEdit;
FCurrency := TcxCurrencyEdit.Create(Self);
FCurrency.Parent := Self;
FCurrency.Properties.DecimalPlaces := 2;
FCurrency.Properties.UseThousandSeparator := True;
FCurrency.EditValue := 1999.9;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxCurrencyEdit.hpp"
#pragma link "cxCurrencyEdit"
FCurrency = new TcxCurrencyEdit(this);
FCurrency->Parent = this;
FCurrency->Properties->DecimalPlaces = 2;
FCurrency->Properties->UseThousandSeparator = true;
FCurrency->EditValue = 1999.9;
```
***

---

## TcxCheckBox (unit `cxCheckBox`)

Check box editor with optional three-state (grayed) support; `Checked` mirrors `EditValue`.

| Member | On | Description |
|---|---|---|
| `Checked` | editor (from `TcxCustomCheckBox`) | Current on/off state |
| `State` | editor (from `TcxCustomCheckBox`) | Full state, including grayed |
| `Properties.AllowGrayed` | `TcxCustomCheckBoxProperties` | Enables the intermediate (grayed) state |
| `Caption` | editor (from `TControl`) | Text next to the check box (`Properties.Caption` is deprecated) |
| `Properties.ValueChecked` / `ValueUnchecked` / `ValueGrayed` | `TcxCustomCheckBoxProperties` | `EditValue` mapped to/from each state |
| `Properties.Alignment` | `TcxCustomCheckBoxProperties` | Check mark position: `taLeftJustify`, `taRightJustify`, `taCenter` (a `TAlignment`, no `.Horz`) |
| `Properties.Glyph` / `Properties.GlyphCount` | `TcxCustomCheckBoxProperties` | Custom check image strip (`Glyph.LoadFromFile`) and the number of state images it holds (default 6) |
| `Properties.NullStyle` | `TcxCustomCheckBoxProperties` | How a `Null` value is drawn (`nssGrayedChecked` default, `nssUnchecked`, `nssInactive`) |

`.dfm`: `State = cbsChecked` (or `Checked = True`), `Properties.AllowGrayed = True`, `Properties.Alignment = taLeftJustify`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxCheckBox;
FCheck := TcxCheckBox.Create(Self);
FCheck.Parent := Self;
FCheck.Caption := 'I agree to the terms';
FCheck.Checked := False;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxCheckBox.hpp"
#pragma link "cxCheckBox"
FCheck = new TcxCheckBox(this);
FCheck->Parent = this;
FCheck->Caption = "I agree to the terms";
FCheck->Checked = false;
```
***

---

## Troubleshooting

- **Spin value jumps from max to min (or back)**: `Properties.Circular` is enabled — the value wraps around
  at the bounds; set it to `False` to clamp at `MinValue`/`MaxValue` (the default).
- **Date typed but rejected**: relax `Properties.InputKind`, or confirm the date falls within
  `Properties.MinDate`/`Properties.MaxDate`.
- **Currency shows raw number, no separators**: set `Properties.UseThousandSeparator := True`.
- **Check box grayed state never appears**: set `Properties.AllowGrayed := True` before setting `State`.
- **Data-aware editor (`TcxDB*`) shows/updates nothing, no error raised**: set **both** `DataBinding.DataSource`
  and `DataBinding.DataField` (each is valid alone, so a hand-written `.dfm` that omits one still loads).
