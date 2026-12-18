# Validating User Input — DevExpress ExpressEditors (VCL)

Rejecting invalid input with `Properties.OnValidate` and related options. Editor properties in general are in [editors-and-properties.md](editors-and-properties.md).

## When You Need This

- Reject invalid input and show an error message
- Choose when validation runs (`ValidationOptions`, `ValidateOnEnter`)
- Show the validation error icon or hint

## Validating User Input

Every editor's `Properties.OnValidate` event (`TcxEditValidateEvent`) fires before a changed display
value is converted to `EditValue`, letting you reject the input and supply an error message.
`Properties.ValidationOptions` (default `[evoRaiseException]`) controls how a rejected value is
handled: `evoRaiseException` raises an exception, `evoShowErrorIcon` shows an error icon with a hint,
and `evoAllowLoseFocus` lets the user leave the editor despite the error.

| Member | On | Description |
|---|---|---|
| `Properties.OnValidate` | `TcxCustomEditProperties` | Fires before the display value is converted to `EditValue`; set `Error := True` and `ErrorText` to reject the input |
| `Properties.ValidationOptions` | `TcxCustomEditProperties` | Flags controlling how validation errors are handled/displayed (`evoRaiseException`, `evoShowErrorIcon`, `evoAllowLoseFocus`) |
| `ValidateEdit(ARaiseExceptionOnError: Boolean): Boolean` | editor (`TcxCustomEdit`) | Runs `OnValidate` on the current value now (focused or not); returns `False` on error, or raises `EcxEditValidationError` (unit `cxEdit`, message = `ErrorText`) when passed `True` — use it to check every field on **Save**. The parameterless `ValidateEdit` follows `ValidationOptions` |
| `Properties.ValidateOnEnter` | `TcxCustomEditProperties` | Also validate when the user presses Enter (default `False`; `True` for mask editors) |
| `Properties.ValidationErrorIconAlignment` | `TcxCustomEditProperties` | Error icon side: `taLeftJustify` (default) or `taRightJustify` |
| `Properties.ErrorIcon` (`TdxSmartImage`) | `TcxCustomEditProperties` | Custom error icon; stock icons: `Properties.ErrorIcon.Assign(cxEditWarningIcon)` — `cxEditErrorIcon`, `cxEditWarningIcon`, `cxEditInfoIcon` are global functions in `cxEdit` |
| `IsTextValid(AText, ARegExpr)` / `IsTextFullValid(AText, ARegExpr)` | functions, unit `cxRegExpr` | `True` if `AText` is a valid **beginning** of / a **complete** match for a regular expression in the mask syntax ([text-and-label-editors.md](text-and-label-editors.md#regular-expression-masks-emkregexpr-emkregexprex)); raise `EcxRegExprError` on a bad pattern |

| `ValidationOptions` | Invalid input → result |
|---|---|
| `[evoRaiseException]` (default) | Error message box; focus stays; `EditValue` keeps the old value |
| `[evoShowErrorIcon]` | Error icon (hint = `ErrorText`) inside the editor; focus stays |
| `[evoShowErrorIcon, evoAllowLoseFocus]` | Error icon; the user can leave the editor and the invalid value is accepted — use it with a later `ValidateEdit` check (on Save). The same set works on container columns (`.dfm`: `Properties.ValidationOptions = [evoShowErrorIcon, evoAllowLoseFocus]`) |
| `[]` | No message: focus returns to the editor silently (`Properties.BeepOnError` adds a beep) |

- `OnValidate` runs automatically only for **user** edits — when the modified editor loses focus or the user
  presses Enter. Assigning `EditValue`/`Text` in code never validates; call `ValidateEdit`.
- After a rejected edit (no `evoAllowLoseFocus`) focus stays in the editor and `EditValue` keeps its old value.
- `DisplayValue` is the display **text** (a string `Variant`, e.g. `'500'`; a cleared spin editor gives `'0'`).
- A spin editor with `Properties.MinValue`/`MaxValue` set silently clamps typed text to the bound **before**
  `OnValidate` (typed `500` arrives as `100`), so a range check there never fails — use either the bounds or
  `OnValidate`, as in the sample below (no bounds).

Reject a spin editor value outside the 1..100 range:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxSpinEdit;

procedure TMyForm.cxSpinEdit1PropertiesValidate(Sender: TObject;
  var DisplayValue: Variant; var ErrorText: TCaption; var Error: Boolean);
begin
  if (DisplayValue < 1) or (DisplayValue > 100) then
  begin
    ErrorText := 'Value must be between 1 and 100';
    Error := True;
  end;
end;

// Assign the handler and show an error icon in addition to the default exception
cxSpinEdit1.Properties.OnValidate := cxSpinEdit1PropertiesValidate;
cxSpinEdit1.Properties.ValidationOptions := [evoRaiseException, evoShowErrorIcon];
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxSpinEdit.hpp"

void __fastcall TMyForm::cxSpinEdit1PropertiesValidate(TObject *Sender,
  Variant &DisplayValue, TCaption &ErrorText, bool &Error)
{
  if (DisplayValue < 1 || DisplayValue > 100)
  {
    ErrorText = "Value must be between 1 and 100";
    Error = true;
  }
}

// Assign the handler and show an error icon in addition to the default exception
cxSpinEdit1->Properties->OnValidate = cxSpinEdit1PropertiesValidate;
cxSpinEdit1->Properties->ValidationOptions = TcxEditValidationOptions() << evoRaiseException << evoShowErrorIcon;
```
***

Validate all fields when the user clicks **Save**:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.btnSaveClick(Sender: TObject);
begin
  if not cxTextEdit1.ValidateEdit(False) or not cxSpinEdit1.ValidateEdit(False) then
    Exit;  // OnValidate rejected a value
  // ... save ...
end;
```
# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::btnSaveClick(TObject *Sender)
{
  if (!cxTextEdit1->ValidateEdit(false) || !cxSpinEdit1->ValidateEdit(false))
    return;  // OnValidate rejected a value
  // ... save ...
}
```
***

Regular-expression check inside `OnValidate` (e-mail):

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxRegExpr;

procedure TMyForm.edEMailPropertiesValidate(Sender: TObject; var DisplayValue: Variant;
  var ErrorText: TCaption; var Error: Boolean);
begin
  Error := not IsTextFullValid(VarToStr(DisplayValue), '[A-z0-9_-]+@[A-z0-9_-]+\.[A-z0-9_-]+(\.[A-z]+)*');
  if Error then
    ErrorText := 'Please enter a valid email address';
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxRegExpr.hpp"
#pragma link "cxRegExpr"
void __fastcall TMyForm::edEMailPropertiesValidate(TObject *Sender, Variant &DisplayValue,
  TCaption &ErrorText, bool &Error)
{
  Error = !IsTextFullValid(VarToStr(DisplayValue), "[A-z0-9_-]+@[A-z0-9_-]+\.[A-z0-9_-]+(\.[A-z]+)*");
  if (Error)
    ErrorText = "Please enter a valid email address";
}
```
***

To mark invalid editors with a badge instead of (or besides) the built-in error icon, toggle a `TdxBadge`'s `Visible`
in `OnValidate`; to show the error text as a styled hint, link a screen tip to the editor — both in
[ui-adorners.md](ui-adorners.md#tdxuiadornermanager-unit-dxuiadorners).
