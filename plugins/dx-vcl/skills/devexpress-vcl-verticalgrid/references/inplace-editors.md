# In-Place Editors & Cell Values — DevExpress ExpressVerticalGrid (VCL)

Editor rows and multi editor row items edit data through ExpressEditors in-place editors. Bound rows
get a default editor by field type (mapping in unit `cxEditDBRegisteredRepositoryItems`); override it
per row with `Properties.EditPropertiesClass`, or share settings through a `TcxEditRepository` item
assigned to `Properties.RepositoryItem`. Each editor properties class lives in its own unit (for example
`TcxImageProperties` — `cxImage`, `TcxSpinEditProperties` — `cxSpinEdit`).

Common editor properties classes and units: `TcxTextEditProperties` — `cxTextEdit`, `TcxSpinEditProperties` — `cxSpinEdit`, `TcxCurrencyEditProperties` — `cxCurrencyEdit`, `TcxCalcEditProperties` — `cxCalc`, `TcxCheckBoxProperties` — `cxCheckBox`, `TcxComboBoxProperties` — `cxDropDownEdit`, `TcxImageComboBoxProperties` — `cxImageComboBox`, `TcxDateEditProperties` — `cxCalendar`, `TcxButtonEditProperties` — `cxButtonEdit`, `TcxMemoProperties` — `cxMemo`, `TcxImageProperties` — `cxImage`, `TcxLookupComboBoxProperties` — `cxDBLookupComboBox`. Other editors' settings: MCP.

**In the `.dfm`**: `Properties.EditPropertiesClassName = '<T…Properties>'`, then the
`Properties.EditProperties.*` lines (multi editor rows: `EditPropertiesClassName` per item in
`Properties.Editors`) — see [design-time-dfm.md](design-time-dfm.md). A repository item is referenced by
name instead: `Properties.RepositoryItem = cxEditRepository1SpinItem1` (or `dmMain.EditRepositoryImage` on a
data module); the `TcxEditRepository` block with its item blocks sits directly under the form (verified).

## When You Need This

- Row editors (`.dfm`, code, `RepositoryItem`)
- Display vs. edit editors
- Cell values
- Editing
- Cell validation

## Assign an Editor at Runtime

Set `EditPropertiesClass` first — it creates the `EditProperties` object — then cast and configure:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxImage, cxSpinEdit;
// ...
rowPicture.Properties.EditPropertiesClass := TcxImageProperties;
with TcxImageProperties(rowPicture.Properties.EditProperties) do
begin
  GraphicClassName := 'TJPEGImage';
  Stretch := True;
end;

// Multi editor row items
rowMPG.Properties.Editors[0].EditPropertiesClass := TcxSpinEditProperties;
rowMPG.Properties.Editors[1].EditPropertiesClass := TcxSpinEditProperties;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxImage.hpp"
#include "cxSpinEdit.hpp"
// ...
rowPicture->Properties->EditPropertiesClass = __classid(TcxImageProperties);
TcxImageProperties *AProps = static_cast<TcxImageProperties*>(rowPicture->Properties->EditProperties);
AProps->GraphicClassName = "TJPEGImage";
AProps->Stretch = true;

// Multi editor row items
rowMPG->Properties->Editors->Items[0]->EditPropertiesClass = __classid(TcxSpinEditProperties);
rowMPG->Properties->Editors->Items[1]->EditPropertiesClass = __classid(TcxSpinEditProperties);
```

***

## Share Settings Through a Repository

Add an item to a `TcxEditRepository` on the form, configure it, and assign it to the row's
`Properties.RepositoryItem`. One item can serve many rows and other DevExpress controls.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxEdit, cxEditRepositoryItems;
// ...
var
  AItem: TcxEditRepositorySpinItem;
begin
  AItem := cxEditRepository1.CreateItem(TcxEditRepositorySpinItem) as TcxEditRepositorySpinItem;
  AItem.Properties.MaxValue := 2000;
  rowHP.Properties.RepositoryItem := AItem;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxEdit.hpp"
#include "cxEditRepositoryItems.hpp"
// ...
TcxEditRepositorySpinItem *AItem = static_cast<TcxEditRepositorySpinItem*>(
  cxEditRepository1->CreateItem(__classid(TcxEditRepositorySpinItem)));
AItem->Properties->MaxValue = 2000;
rowHP->Properties->RepositoryItem = AItem;
```

***

## Different Editors for Display and Edit Modes

Handle the row's (or multi editor item's) `Properties.OnGetEditProperties` (display) and
`OnGetEditingProperties` (edit mode). Never modify `AProperties`; assign the `Properties` of a
preconfigured repository item instead:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.rowCarImagePropertiesGetEditProperties(Sender: TcxCustomEditorRowProperties;
  ARecordIndex: Integer; var AProperties: TcxCustomEditProperties);
begin
  AProperties := erepCarPictView.Properties;     // TcxEditRepositoryImageItem
end;

procedure TForm1.rowCarImagePropertiesGetEditingProperties(Sender: TcxCustomEditorRowProperties;
  ARecordIndex: Integer; var AProperties: TcxCustomEditProperties);
begin
  AProperties := erepCarPictEditing.Properties;  // TcxEditRepositoryBlobItem
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::rowCarImagePropertiesGetEditProperties(TcxCustomEditorRowProperties *Sender,
  int ARecordIndex, TcxCustomEditProperties *&AProperties)
{
  AProperties = erepCarPictView->Properties;     // TcxEditRepositoryImageItem
}

void __fastcall TForm1::rowCarImagePropertiesGetEditingProperties(TcxCustomEditorRowProperties *Sender,
  int ARecordIndex, TcxCustomEditProperties *&AProperties)
{
  AProperties = erepCarPictEditing->Properties;  // TcxEditRepositoryBlobItem
}
```

***

## Read and Write Cell Values

Bound Mode — through the dataset field of the focused row:

# [Delphi](#tab/tabid-delphi)
```delphi
if Assigned(cxDBVerticalGrid1.FocusedRow) then
  with cxDBVerticalGrid1.DataController do
  begin
    Edit;
    DataSource.DataSet.FindField(TcxDBVerticalGridItemDataBinding(
      TcxDBEditorRow(cxDBVerticalGrid1.FocusedRow).Properties.DataBinding).FieldName).AsString := 'New Value';
    Post;
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
if (cxDBVerticalGrid1->FocusedRow != NULL)
{
  TcxDBVerticalGridDataController *ADC = cxDBVerticalGrid1->DataController;
  ADC->Edit();
  ADC->DataSource->DataSet->FindField(static_cast<TcxDBVerticalGridItemDataBinding*>(
    static_cast<TcxDBEditorRow*>(cxDBVerticalGrid1->FocusedRow)->Properties->DataBinding)->FieldName)->AsString = "New Value";
  ADC->Post();
}
```

***

Unbound Mode — `Properties.Value` (current record); any mode — `Properties.Values[ARecordIndex]` (read):

# [Delphi](#tab/tabid-delphi)
```delphi
if cxVerticalGrid1.FocusedRow is TcxEditorRow then
  TcxEditorRow(cxVerticalGrid1.FocusedRow).Properties.Value := Edit1.Text;
```

# [C++](#tab/tabid-cpp)
```cpp
if (cxVerticalGrid1->FocusedRow && cxVerticalGrid1->FocusedRow->InheritsFrom(__classid(TcxEditorRow)))
  static_cast<TcxEditorRow*>(cxVerticalGrid1->FocusedRow)->Properties->Value = Edit1->Text;
```

***

## Editing Options

| Option | Scope |
|---|---|
| `Row.Options.Focusing` | Row cells can be focused (required for editing) |
| `Row.Properties.Options.Editing` | Editing in one row |
| `Grid.OptionsData.Editing` | Editing in all rows |
| `Grid.OptionsBehavior.AlwaysShowEditor` | Editor shown immediately on focus |

Code can change values even when user editing is disabled.

## Validation

Two levels, usually combined:

| Level | Where | Fires |
|---|---|---|
| Editor | `Properties.EditProperties.OnValidate` (`TcxEditValidateEvent`: `Sender: TObject; var DisplayValue: Variant; var ErrorText: TCaption; var Error: Boolean`) + `EditProperties.ValidationOptions` (`evoRaiseException`, `evoShowErrorIcon`, `evoAllowLoseFocus`) | When the user posts a value from the in-place editor |
| Cell display | Row `Properties.OnValidateDrawValue` (`Sender: TcxCustomEditorRowProperties; ARecordIndex: Integer; const AValue: Variant; AData: TcxEditValidateInfo`) | For every painted cell (all records, also values that came from the dataset); the cell draws the icon when the editor's `ValidationOptions` include `evoShowErrorIcon` |

`TcxEditValidateInfo` (unit `cxEdit`): `ErrorType` (`eetNone`, `eetError`, `eetWarning`, `eetInfo`,
`eetCustom`), `ErrorText` (cell hint), `ErrorIcon` (`TdxSmartGlyph`, for `eetCustom`). Cells with an error
type are also marked on the scrollbar when `ScrollbarAnnotations.ShowErrors` is on
([filtering-and-search.md](filtering-and-search.md#scrollbar-annotations)). In the `.dfm` (verified):

```dfm
    object rowEmail: TcxDBEditorRow
      Properties.EditPropertiesClassName = 'TcxTextEditProperties'
      Properties.EditProperties.ValidationOptions = [evoShowErrorIcon, evoAllowLoseFocus]
      Properties.EditProperties.OnValidate = rowEmailEditPropertiesValidate
      Properties.DataBinding.FieldName = 'Email'
      Properties.OnValidateDrawValue = rowEmailPropertiesValidateDrawValue
      ID = 7
      ParentID = -1
      Index = 2
      Version = 1
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxEdit, cxRegExpr;

function IsBadEmail(const AValue: Variant): Boolean;
var
  S: string;
begin
  S := VarToStr(AValue);
  Result := (S <> '') and not IsTextFullValid(S, '[A-z0-9_-]+@[A-z0-9_-]+\.[A-z0-9_-]+(\.[A-z]+)*');
end;

procedure TForm1.rowEmailEditPropertiesValidate(Sender: TObject; var DisplayValue: Variant;
  var ErrorText: TCaption; var Error: Boolean);
begin
  Error := IsBadEmail(DisplayValue);
  if Error then
    ErrorText := 'Please enter a valid email address';
end;

procedure TForm1.rowEmailPropertiesValidateDrawValue(Sender: TcxCustomEditorRowProperties;
  ARecordIndex: Integer; const AValue: Variant; AData: TcxEditValidateInfo);
begin
  if IsBadEmail(AValue) then
  begin
    AData.ErrorType := eetWarning;
    AData.ErrorText := 'Invalid email for ' + VarToStr(rowName.Properties.Values[ARecordIndex]);
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxEdit.hpp"
#include "cxRegExpr.hpp"

static bool IsBadEmail(const Variant &AValue)
{
  String S = VarToStr(AValue);
  return !S.IsEmpty() && !IsTextFullValid(S, "[A-z0-9_-]+@[A-z0-9_-]+\.[A-z0-9_-]+(\.[A-z]+)*");
}

void __fastcall TForm1::rowEmailEditPropertiesValidate(TObject *Sender, Variant &DisplayValue,
  TCaption &ErrorText, bool &Error)
{
  Error = IsBadEmail(DisplayValue);
  if (Error)
    ErrorText = "Please enter a valid email address";
}

void __fastcall TForm1::rowEmailPropertiesValidateDrawValue(TcxCustomEditorRowProperties *Sender,
  int ARecordIndex, const Variant &AValue, TcxEditValidateInfo *AData)
{
  if (IsBadEmail(AValue))
  {
    AData->ErrorType = eetWarning;
    AData->ErrorText = "Invalid email for " + VarToStr(rowName->Properties->Values[ARecordIndex]);
  }
}
```

***

`eetCustom`: also assign `AData.ErrorIcon.Assign(<TGraphic>)`. Stock icons for a hint or screen tip:
`cxEditErrorIcon`, `cxEditWarningIcon`, `cxEditInfoIcon` (unit `cxEdit`). Change `ValidationOptions` at
run time through `rowEmail.Properties.EditProperties.ValidationOptions := [...]`.
