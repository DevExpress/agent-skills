# Dialogs & Alert Windows — DevExpress ExpressEditors (VCL)

Skinnable modal dialogs (input, message, file, color, camera); all pick up the global `TdxSkinController` skin.
Pop-up notifications (`TdxAlertWindowManager`: options, events, hit test) → [alert-windows.md](alert-windows.md).

## When You Need This

- `dxInputQuery`, `dxSelectQuery`, `dxMessageDlg`, `dxMessageBox`, file/color/camera dialogs

## Units

| Functions / components | Unit (`uses` / `#include "<unit>.hpp"` + `#pragma link "<unit>"`) |
|---|---|
| `dxInputBox`, `dxInputQuery`, `dxSelectQuery` | `dxInputDialogs` |
| `dxMessageDlg`, `dxMessageDlgPos`, `dxShowMessage`, `dxShowMessageFmt`, `dxMessageBox` | `dxMessageDialog` (singular — `dxMessageDialogs` does not exist) |
| `TdxColorDialog` | `dxColorDialog` |
| `TdxAlertWindowManager` ([alert-windows.md](alert-windows.md)) | `dxAlertWindow` |
| `mtConfirmation`, `mbOK`, `mbYesNoCancel`, … (unscoped `dxMessageDlg` arguments) | `Vcl.Dialogs` (Delphi) — `System.UITypes` alone declares them only as scoped enums (`TMsgDlgType.mtConfirmation`, `TMsgDlgBtn.mbOK`), so unscoped names fail with `E2003` |
| `mrYes`, `mrCancel`, … (results) / `IDYES`, `MB_YESNO`, … (`dxMessageBox`) | `System.UITypes` (also re-exported by `Vcl.Controls`) / `Winapi.Windows` |

A form that shows an input box and then a message dialog needs **both** `dxInputDialogs` and `dxMessageDialog`.

## Other Components

| Component / function | Unit | Purpose |
|---|---|---|
| `TdxOpenFileDialog`, `TdxSaveFileDialog`, `TdxOpenPictureDialog`, `TdxSavePictureDialog` | `dxShellDialogs` | Skinnable drop-in replacements for `TOpenDialog`/`TSaveDialog`/picture dialogs (same `Execute`/`FileName` API). `dxUseStandardShellDialogs := True` makes DevExpress controls use system dialogs |
| `TdxColorPicker` | `dxColorPicker` | Embedded color picker; `Color` (`TdxAlphaColor`), `OptionsView`, `OnColorChanged` |
| `dxShowCameraDialog(APicture)` / `TdxCameraControl` | `dxCameraDialog` / `dxCameraControl` | Camera preview/capture dialog; embedded camera feed (`Active`, `Play`, `Capture`, `CapturedBitmap`) |

## Input Dialog Boxes (unit `dxInputDialogs`)

Return `True` on OK/Enter, `False` on Cancel/Esc. Prefix a prompt with a char < `#32` (e.g. `#31`) to mask
that text box as a password field.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxInputDialogs;
var
  AName, AMonth: string;
  AMonths: TStringList;
begin
  AName := dxInputBox('Add a New User', 'User name:', 'User1');  // returns the entered string
  if dxInputQuery('Enter Password', #31'Password:', AName) then
    { ... };
  AMonths := TStringList.Create;
  try
    AMonths.Add('January'); AMonths.Add('February');
    dxSelectQuery('Choose Month', 'Month:', AMonths, AMonth);  // combo box choice
  finally
    AMonths.Free;
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxInputDialogs.hpp"
#pragma link "dxInputDialogs"
UnicodeString AName, AMonth;
AName = dxInputBox("Add a New User", "User name:", "User1");
if (dxInputQuery("Enter Password", "\x1F" "Password:", AName)) { /* ... */ }
TStringList *AMonths = new TStringList();
try
{
  AMonths->Add("January"); AMonths->Add("February");
  dxSelectQuery("Choose Month", "Month:", AMonths, AMonth);
}
__finally
{
  delete AMonths;
}
```
***

Multiple text boxes + validation (`TdxInputQueryValidationProc = reference to procedure(ValueIndex: Integer;
const Value: string; var IsValid: Boolean)`; while any value is invalid, OK and Enter are disabled):

```delphi
procedure TMyForm.ValidateNotEmpty(ValueIndex: Integer; const Value: string; var IsValid: Boolean);
begin
  if Value = '' then IsValid := False;
end;
// ...
var APrompts, AValues: array of string;
begin
  SetLength(APrompts, 2); SetLength(AValues, 2);
  APrompts[0] := 'First Name:'; APrompts[1] := 'Last Name:';
  if dxInputQuery('New User', APrompts, AValues, ValidateNotEmpty) then { use AValues };
end;
```
C++Builder: open arrays become pointer + **last index** (count − 1) pairs:

```cpp
UnicodeString APrompts[2] = {"First Name:", "Last Name:"};
UnicodeString AValues[2];
if (dxInputQuery("New User", APrompts, 1, AValues, 1)) { /* use AValues */ }
```

The validation overload takes a `_di_TdxInputQueryValidationProc` (Delphi anonymous-method interface) —
confirm how to implement it via the DevExpress Docs MCP.

---

## Message Dialogs (unit `dxMessageDialog`)

Skinnable drop-in replacements for `MessageDlg`/`ShowMessage`/`Application.MessageBox`; the text supports BBCode
tags (`[B]`, `[URL=...]`). Results are modal results (`mrYes` = `IDYES` = 6, …).

| Function | Description |
|---|---|
| `dxMessageDlg(AMessage, ADialogType, AButtons, AHelpContext [, ADefaultButton])` | `MessageDlg` replacement; the caption is the dialog type ("Confirm", "Warning", …) |
| `dxMessageDlg(AMessage, ATitle, ADialogType = mtInformation, AButtons = [mbOK], AHelpContext = 0, ADefaultButton)` | Same with your own title |
| `dxMessageDlgPos(..., X, Y, ...)` | At a screen position |
| `dxMessageBox(AMessage, ATitle, AFlags): Integer` / `dxMessageBox(AOwnerWnd, AMessage, ATitle, AFlags)` | `Application.MessageBox` replacement: `MB_*` flags (`MB_YESNO or MB_ICONQUESTION`, `MB_DEFBUTTON2`, …), returns `IDYES`/`IDNO`/`IDOK`/… |
| `dxShowMessage(AMessage)` / `dxShowMessageFmt(AMessage, AArgs)` | `ShowMessage` replacement |

`dxUseStandardMessageDialogs := True` (same unit) makes these functions show the standard system dialogs.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxMessageDialog, Vcl.Dialogs, Winapi.Windows;  // Vcl.Dialogs: unscoped mtConfirmation/mbYesNoCancel
dxShowMessage('Saved [B]successfully[/B].');
case dxMessageDlg('Save changes?', mtConfirmation, mbYesNoCancel, 0, mbCancel) of  // last arg: default button
  mrYes: Save;
  mrCancel: Exit;
end;
if dxMessageDlg('Delete the record?', 'Confirm Delete', mtConfirmation, [mbYes, mbNo]) = mrYes then
  DeleteRecord;
if dxMessageBox('Do you want to open this file?', 'Export', MB_YESNO or MB_ICONQUESTION) = IDYES then
  OpenFile;
// Only System.UITypes in uses? Use scoped names:
// dxMessageDlg('Overwrite?', TMsgDlgType.mtWarning, [TMsgDlgBtn.mbYes, TMsgDlgBtn.mbNo], 0)
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxMessageDialog.hpp"
#pragma link "dxMessageDialog"
dxShowMessage("Saved [B]successfully[/B].");
switch (dxMessageDlg("Save changes?", mtConfirmation, mbYesNoCancel, 0, mbCancel))
{
  case mrYes: Save(); break;
  case mrCancel: return;
}
if (dxMessageDlg("Delete the record?", "Confirm Delete", mtConfirmation,
    TMsgDlgButtons() << mbYes << mbNo) == mrYes)
  DeleteRecord();
if (dxMessageBox("Do you want to open this file?", "Export", MB_YESNO | MB_ICONQUESTION) == IDYES)
  OpenFile();
```
***

---

## Color Dialog & Camera Dialog

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxColorDialog, dxCoreGraphics, dxCameraDialog;
if dxColorDialog1.Execute then
  Panel1.Color := dxAlphaColorToColor(dxColorDialog1.Color);  // TdxAlphaColor -> TColor
dxShowCameraDialog(cxImage1.Picture);  // True if a frame was captured into the picture
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxColorDialog.hpp"
#include "dxCoreGraphics.hpp"
#include "dxCameraDialog.hpp"
if (dxColorDialog1->Execute())
  Panel1->Color = dxAlphaColorToColor(dxColorDialog1->Color);
dxShowCameraDialog(cxImage1->Picture);
```
***
Reverse conversion: `dxColorToAlphaColor(AColor, AAlpha = 255)` — preselect the current color with
`dxColorDialog1.Color := dxColorToAlphaColor(Editor.SelAttributes.Color)` before `Execute`.

`TdxColorDialog` options (`.dfm` or code): `Options.ColorPicker.DefaultVisible` (open with the advanced picker
expanded, default `False`), `Options.ColorPicker.AllowEditAlpha` (default `True`; `False` hides alpha editing),
`ShowPreview`, `ShowRGBEditors`, `ShowHSLEditors`, `ShowRGBHexEditor`, `RGBHexNotation`, `Style`
(`cpsGamutAndLightnessSlider` default, `cpsGamutAndHueSlider`).

Verified `.dfm`:

```dfm
object dxColorDialog1: TdxColorDialog
  Options.ColorPicker.AllowEditAlpha = False
  Options.ColorPicker.DefaultVisible = True
  Left = 304
  Top = 16
end
```

---

## Troubleshooting

- **`dxInputQuery` password prompt shows bullets vs. asterisks**: depends on `NativeStyle` of the global look & feel.
- **`E2003 Undeclared identifier: 'mtConfirmation'` / `'mbOK'`**: add `Vcl.Dialogs` to `uses` (or write
  `TMsgDlgType.mtConfirmation`, `TMsgDlgBtn.mbOK`).
