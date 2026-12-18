# Design Time: Writing the `.dfm` — DevExpress ExpressVerticalGrid (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressVerticalGrid in a `.dfm`

Every row is a component of the form, written as a flat `object` block directly inside the grid block
(categories are **not** containers).
The row tree is stored in each row's `ID`/`ParentID`/`Index` lines; row settings live under `Properties.`.

### Minimal Form (verified)

The Quick Start at design time: a "General" category with a string row and a spin-edit integer row.

```dfm
object Form1: TForm1
  Caption = 'Form1'
  ClientHeight = 300
  ClientWidth = 400
  Font.Name = 'Segoe UI'
  OnCreate = FormCreate
  TextHeight = 15
  object cxVerticalGrid1: TcxVerticalGrid
    Left = 0
    Top = 0
    Width = 400
    Height = 300
    Align = alClient
    OptionsView.RowHeaderWidth = 150
    TabOrder = 0
    Version = 1
    object cxVerticalGrid1CategoryGeneral: TcxCategoryRow
      Properties.Caption = 'General'
      ID = 0
      ParentID = -1
      Index = 0
      Version = 1
    end
    object cxVerticalGrid1Name: TcxEditorRow
      Properties.Caption = 'Name'
      Properties.DataBinding.ValueType = 'String'
      Properties.Value = 'Sample Car'
      ID = 1
      ParentID = 0
      Index = 0
      Version = 1
    end
    object cxVerticalGrid1HP: TcxEditorRow
      Properties.Caption = 'HP'
      Properties.EditPropertiesClassName = 'TcxSpinEditProperties'
      Properties.EditProperties.AssignedValues.MinValue = True
      Properties.EditProperties.MaxValue = 2000.000000000000000000
      Properties.DataBinding.ValueType = 'Integer'
      Properties.Value = 310
      ID = 2
      ParentID = 0
      Index = 1
      Version = 1
    end
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Winapi.Windows, System.SysUtils, System.Variants, System.Classes, Vcl.Controls, Vcl.Forms,
  cxGraphics, cxControls, cxLookAndFeels, cxLookAndFeelPainters, cxStyles, cxEdit,
  cxDataStorage, cxSpinEdit, cxInplaceContainer, cxVGrid, cxExportVGLink;

type
  TForm1 = class(TForm)
    cxVerticalGrid1: TcxVerticalGrid;
    cxVerticalGrid1CategoryGeneral: TcxCategoryRow;
    cxVerticalGrid1Name: TcxEditorRow;
    cxVerticalGrid1HP: TcxEditorRow;
    procedure FormCreate(Sender: TObject);
  end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  // Run-time work only: read/write cell values, export
  if cxVerticalGrid1HP.Properties.Value > 300 then
    cxVerticalGrid1Name.Properties.Value := cxVerticalGrid1Name.Properties.Value + ' (High Performance)';
  cxExportVGToXLSX('VerticalGridQuickStart.xlsx', cxVerticalGrid1);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include "cxGraphics.hpp"
#include "cxControls.hpp"
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"
#include "cxStyles.hpp"
#include "cxEdit.hpp"
#include "cxDataStorage.hpp"
#include "cxSpinEdit.hpp"
#include "cxInplaceContainer.hpp"
#include "cxVGrid.hpp"
#include "cxExportVGLink.hpp"

class TForm1 : public TForm
{
__published:
  TcxVerticalGrid *cxVerticalGrid1;
  TcxCategoryRow *cxVerticalGrid1CategoryGeneral;
  TcxEditorRow *cxVerticalGrid1Name;
  TcxEditorRow *cxVerticalGrid1HP;
  void __fastcall FormCreate(TObject *Sender);
public:
  __fastcall TForm1(TComponent *Owner);
};

// Unit1.cpp
#pragma link "cxGraphics"
#pragma link "cxControls"
#pragma link "cxLookAndFeels"
#pragma link "cxLookAndFeelPainters"
#pragma link "cxStyles"
#pragma link "cxEdit"
#pragma link "cxDataStorage"
#pragma link "cxSpinEdit"
#pragma link "cxInplaceContainer"
#pragma link "cxVGrid"
#pragma link "cxExportVGLink"
#pragma resource "*.dfm"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  if (int(cxVerticalGrid1HP->Properties->Value) > 300)
    cxVerticalGrid1Name->Properties->Value =
      VarToStr(cxVerticalGrid1Name->Properties->Value) + " (High Performance)";
  cxExportVGToXLSX("VerticalGridQuickStart.xlsx", cxVerticalGrid1);
}
```

***

### Styles in the `.dfm` (verified)

A `TcxStyle` (unit `cxStyles`) exists only **inside a `TcxStyleRepository`**: its block is nested in the
repository block, which sits directly under the form. A `TcxStyle` block anywhere else (for example, directly
under the form) compiles, then raises `Access violation … Read of address 00010004` when the form loads — at
run time and in the Form Designer. Declare a field for the repository and for every style.

```dfm
  object cxStyleRepository1: TcxStyleRepository
    Left = 400
    Top = 200
    PixelsPerInch = 96
    object cxStyle1: TcxStyle
      AssignedValues = [svColor]
      Color = 14155775
    end
    object cxStyle2: TcxStyle
      AssignedValues = [svColor, svTextColor, svFont]
      Color = 16777164
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      TextColor = clNavy
    end
  end
```

`AssignedValues` lists the attributes the style sets (`svColor`, `svTextColor`, `svFont`, `svBitmap`); write it
as the IDE does. Assign a style by name in the element's block: `Styles.Category = cxStyle1` in the vertical grid block; `Styles.Content = cxStyle2` and `Styles.Header = cxStyle2` in an editor row block (all verified).

Data-aware grid with filtering, search, and calculated rows (verified): [design-time-dfm-data-aware.md](design-time-dfm-data-aware.md).

### ExpressVerticalGrid DFM Rules

1. **Row tree = `ID`/`ParentID`, not nesting.** Write every row block flat inside the grid block, each with
   a unique `ID` (0, 1, 2… in block order), `ParentID` (`-1` = top level, else the parent row's `ID`),
   `Index` (position among siblings), and `Version = 1`; the grid block also gets `Version = 1`. A row
   without `ID`/`ParentID`, or with a `ParentID` that matches no `ID`, silently loads at the top level.
   There is no `Parent` property on rows. A row block outside the grid block (for example, directly under
   the form) crashes the form load (verified).
2. **Row settings are under `Properties.`** — `Properties.Caption`, `Properties.ImageIndex`,
   `Properties.Value`, `Properties.Options.Editing`. Only `Height`, `Visible`, `Expanded`, `Options.*`, and
   `Styles.*` sit on the row itself.
3. **Unbound value type is a string name**: `Properties.DataBinding.ValueType = 'Integer'` (`'String'`,
   `'Boolean'`, `'Float'`, `'Currency'`, `'DateTime'`, `'Variant'`). `ValueTypeClass` is public-only, and a
   class name (`'TcxIntegerValueType'`) silently falls back to `String`. Write `ValueType` **before**
   `Properties.Value` — a `ValueType` line after the value silently clears it.
4. **Editors**: `Properties.EditPropertiesClassName = 'TcxSpinEditProperties'` (`EditPropertiesClass` is
   public-only), followed by its `Properties.EditProperties.*` lines — never before it. A misspelled class
   name silently gives the default text editor. The IDE writes a zero minimum as
   `EditProperties.AssignedValues.MinValue = True` and floats as `2000.000000000000000000`.
5. **Multi editor rows** (`TcxMultiEditorRow`) keep their cells in the `Properties.Editors = < item … end>`
   collection; item lines have **no** `Properties.` prefix (`Caption`, `Width`, `EditPropertiesClassName`,
   `DataBinding.ValueType` or `DataBinding.FieldName`, `Value`), then `Properties.SeparatorString`, then the
   `ID`/`ParentID`/`Index`/`Version` lines.
6. **Row classes must match the grid.** `TcxDBVerticalGrid`: `TcxDBEditorRow`/`TcxDBMultiEditorRow` with
   `Properties.DataBinding.FieldName` (items: `DataBinding.FieldName`), grid line
   `DataController.DataSource = DataSource1`; the IDE also writes `Navigator.Buttons.CustomButtons = <>` and
   `ScrollbarAnnotations.CustomAnnotations = <>`. `TcxVerticalGrid`/`TcxVirtualVerticalGrid`: `TcxEditorRow`/
   `TcxMultiEditorRow` with `DataBinding.ValueType`.
7. **`LayoutStyle` values differ by class**: `TcxVerticalGrid` accepts only `ulsSingleRecordView`/
   `ulsBandsView`; `lsSingleRecordView`/`lsBandsView`/`lsMultiRecordView` are for DB/virtual grids.

### ExpressVerticalGrid Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Error reading cxVerticalGrid1Name.Parent: Property Parent does not exist.` | Row parented like a control | `ParentID = <category ID>` |
| `Access violation … Write of address 00000490` when the form loads | A row block (category or editor row) outside the grid block | Move every row block inside the grid block |
| `Error reading cxVerticalGrid1CategoryGeneral.Caption: Property Caption does not exist.` | Row setting without `Properties.` | `Properties.Caption = '…'` |
| `Error reading cxVerticalGrid1Name.Properties.DataBinding.ValueTypeClass: Property ValueTypeClass does not exist.` | Public-only property | `Properties.DataBinding.ValueType = 'String'` |
| `Error reading cxVerticalGrid1HP.Properties.EditPropertiesClass: Property EditPropertiesClass does not exist.` | Public-only property | `Properties.EditPropertiesClassName = 'T…Properties'` |
| `Error reading cxVerticalGrid1HP.Properties.EditProperties.MaxValue: Invalid property path.` | `EditProperties.*` before `EditPropertiesClassName`, or class name misspelled | Put `EditPropertiesClassName` first; fix the name |
| `Error reading cxVerticalGrid1HP.Properties.Value: Could not convert variant of type (UnicodeString) into type (Integer).` | `Value` does not match `ValueType` | Write a value of the declared type |
| `Error reading cxVerticalGrid1Size.Properties.Editors: Error reading TcxEditorRowItemProperties.Properties.Caption: Property Properties.Caption does not exist.` | `Properties.` prefix inside an `Editors` item | `Caption = '…'` in the item |
| `Error reading cxDBVerticalGrid1Name.Properties.DataBinding.FieldName: Property FieldName does not exist.` | `TcxEditorRow` in a `TcxDBVerticalGrid` | `TcxDBEditorRow` (field type too) |
| `Error reading cxVerticalGrid1.LayoutStyle: Invalid property value.` | `lsMultiRecordView` on `TcxVerticalGrid` | `ulsSingleRecordView`/`ulsBandsView`, or a DB/virtual grid |
| Loads, but child rows appear at the top level | `ID`/`ParentID` missing, or `ParentID` matches no `ID` | Add both lines (rule 1) |
| Loads, but a cell is empty | `ValueType` line after `Properties.Value` | Move `ValueType` above `Value` |
| Loads, but numbers/dates edit as text | `ValueType = 'TcxIntegerValueType'` or misspelled `EditPropertiesClassName` | `ValueType = 'Integer'`; exact `T…Properties` name |
| `Access violation … Read of address 00010004` when the form loads (also in the Form Designer) | A `TcxStyle` block outside a `TcxStyleRepository` block | Nest the style blocks in a repository block ([Styles in the `.dfm`](#styles-in-the-dfm-verified)) |
