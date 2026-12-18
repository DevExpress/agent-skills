# Design Time: Writing the `.dfm` — DevExpress ExpressQuantumTreeList (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressQuantumTreeList in a `.dfm`

The form holds one control (`TcxTreeList`, `TcxDBTreeList`, or `TcxVirtualTreeList`); the IDE writes its
bands as items of the control's `Bands = < … >` collection and its columns as child `object` blocks of the
control. A column joins a band through `Position.BandIndex`, never by nesting. Nodes are not text: the IDE
stores them as binary `Data = { … }`, so in a hand-written `.dfm` nodes are added in code.

### Minimal Form (verified)

The design-time version of [examples/quickstart.pas](../examples/quickstart.pas): two bands, three columns,
a currency column with a footer sum; only the nodes are added in `FormCreate`.

```dfm
object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 300
  ClientWidth = 500
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 15
  object cxTreeList1: TcxTreeList
    Left = 0
    Top = 0
    Width = 500
    Height = 300
    Align = alClient
    Bands = <
      item
        Caption.Text = 'Info'
      end
      item
        Caption.Text = 'Finance'
      end>
    Navigator.Buttons.CustomButtons = <>
    OptionsView.Bands = True
    OptionsView.ColumnAutoWidth = True
    OptionsView.Footer = True
    ScrollbarAnnotations.CustomAnnotations = <>
    TabOrder = 0
    object cxTreeList1Department: TcxTreeListColumn
      Caption.Text = 'Department'
      Width = 200
      Position.ColIndex = 0
      Position.RowIndex = 0
      Position.BandIndex = 0
      Summary.FooterSummaryItems = <>
      Summary.GroupFooterSummaryItems = <>
    end
    object cxTreeList1Location: TcxTreeListColumn
      Caption.Text = 'Location'
      Width = 150
      Position.ColIndex = 1
      Position.RowIndex = 0
      Position.BandIndex = 0
      Summary.FooterSummaryItems = <>
      Summary.GroupFooterSummaryItems = <>
    end
    object cxTreeList1Budget: TcxTreeListColumn
      Caption.Text = 'Budget'
      DataBinding.ValueType = 'Currency'
      Width = 150
      Position.ColIndex = 0
      Position.RowIndex = 0
      Position.BandIndex = 1
      Summary.FooterSummaryItems = <
        item
          Format = 'SUM = $,0.00;-$,0.00'
          Kind = skSum
        end>
      Summary.GroupFooterSummaryItems = <>
    end
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  cxGraphics, cxControls, cxLookAndFeels, cxLookAndFeelPainters, cxStyles, cxCustomData,
  cxInplaceContainer, cxEdit, cxTextEdit, cxTL, cxTLdxBarBuiltInMenu;

type
  TForm1 = class(TForm)
    cxTreeList1: TcxTreeList;
    cxTreeList1Department: TcxTreeListColumn;
    cxTreeList1Location: TcxTreeListColumn;
    cxTreeList1Budget: TcxTreeListColumn;
    procedure FormCreate(Sender: TObject);
  end;

procedure TForm1.FormCreate(Sender: TObject);
var
  ARoot, AChild: TcxTreeListNode;
begin  // values in column ItemIndex order: Department, Location, Budget
  ARoot := cxTreeList1.AddChild(nil);
  ARoot.AssignValues(['Corporate Headquarters', 'Monterey', 1000000]);
  AChild := cxTreeList1.AddChild(ARoot);
  AChild.AssignValues(['Sales and Marketing', 'San Francisco', 22000]);
  AChild := cxTreeList1.AddChild(ARoot);
  AChild.AssignValues(['Engineering', 'Boston', 500000]);
  ARoot.Expand(True);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h (after the IDE's <System.Classes.hpp>, <Vcl.Controls.hpp>, <Vcl.Forms.hpp>)
#include "cxGraphics.hpp"
#include "cxControls.hpp"
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"
#include "cxStyles.hpp"
#include "cxCustomData.hpp"
#include "cxInplaceContainer.hpp"
#include "cxEdit.hpp"
#include "cxTextEdit.hpp"
#include "cxTL.hpp"
#include "cxTLdxBarBuiltInMenu.hpp"

class TForm1 : public TForm
{
__published:
  TcxTreeList *cxTreeList1;
  TcxTreeListColumn *cxTreeList1Department;
  TcxTreeListColumn *cxTreeList1Location;
  TcxTreeListColumn *cxTreeList1Budget;
  void __fastcall FormCreate(TObject *Sender);
public:
  __fastcall TForm1(TComponent *Owner);
};

// Unit1.cpp
#pragma package(smart_init)
#pragma link "cxGraphics"
#pragma link "cxControls"
#pragma link "cxLookAndFeels"
#pragma link "cxLookAndFeelPainters"
#pragma link "cxStyles"
#pragma link "cxCustomData"
#pragma link "cxInplaceContainer"
#pragma link "cxEdit"
#pragma link "cxTextEdit"
#pragma link "cxTL"
#pragma link "cxTLdxBarBuiltInMenu"
#pragma resource "*.dfm"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  TcxTreeListNode *ARoot = cxTreeList1->AddChild(NULL);
  Variant ARootValues[] = {"Corporate Headquarters", "Monterey", 1000000};
  ARoot->AssignValues(EXISTINGARRAY(ARootValues));
  TcxTreeListNode *AChild = cxTreeList1->AddChild(ARoot);
  Variant AChild1Values[] = {"Sales and Marketing", "San Francisco", 22000};
  AChild->AssignValues(EXISTINGARRAY(AChild1Values));
  AChild = cxTreeList1->AddChild(ARoot);
  Variant AChild2Values[] = {"Engineering", "Boston", 500000};
  AChild->AssignValues(EXISTINGARRAY(AChild2Values));
  ARoot->Expand(true);
}
```

***

**Bound variant (verified).** For `TcxDBTreeList` (add `Data.DB`, `cxDBTL` to `uses`; fields
`TcxDBTreeListColumn`), the control block carries the binding, and each column names its field:

```dfm
    DataController.DataSource = DataSource1
    DataController.ParentField = 'ParentID'
    DataController.KeyField = 'ID'
    ...
    object cxDBTreeList1Name: TcxDBTreeListColumn
      Caption.Text = 'Department'
      DataBinding.FieldName = 'Name'
```

Move code-created columns into the `.dfm` (verified): [design-time-dfm-columns.md](design-time-dfm-columns.md).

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
as the IDE does. Assign a style by name in the element's block: `Styles.Content = cxStyle1` in the tree list block (verified). Per-row colors: `Styles.OnGetContentStyle = cxTreeList1StylesGetContentStyle` in the tree list block, with the handler returning repository styles (verified).

### ExpressQuantumTreeList DFM Rules

1. Column `object` blocks are children of the tree list block, after its property lines — never inside a
   `Bands` item (a nested `object` in a collection item breaks the build: `RLINK32: Error opening file`) and
   never outside the tree list block (an orphaned column: no load error, access violation on first use).
2. Write at least one `Bands` item and `Position.ColIndex`/`RowIndex`/`BandIndex` on every column (the IDE
   always writes all three). A column with no `Position` lines, or a `BandIndex` without a matching band,
   loads without an error but is **hidden** (`Position.Band = nil`), so the tree list shows no columns.
3. Column class follows the control: `TcxTreeListColumn` in `TcxTreeList`/`TcxVirtualTreeList`
   (`DataBinding.ValueType`), `TcxDBTreeListColumn` in `TcxDBTreeList` (`DataBinding.FieldName`).
   `DataController.*` lines exist only on `TcxDBTreeList`.
4. Unbound data type: `DataBinding.ValueType = '<name>'` with the registered short name (`Integer`,
   `Float`, `Currency`, `DateTime`, `Boolean`, `LargeInt`, `Variant`); `String` is the default and is not
   written. `ValueTypeClass` is code-only; a class name (`'TcxCurrencyValueType'`) silently falls back to
   `String`.
5. Captions are `Caption.Text = '…'` on columns and band items (`Caption` is an object, unlike `TcxGridColumn`).
6. Summaries live in the column: `Summary.FooterSummaryItems` / `Summary.GroupFooterSummaryItems`, plus
   `OptionsView.Footer = True` (or `GroupFooters`) on the control. Column `Options.Footer` is already `True`
   by default — do not write it.
7. In-place editor: `PropertiesClassName = 'TcxCurrencyEditProperties'` (the *Properties* class) before any
   `Properties.*` line, and its unit (`cxCurrencyEdit`) in `uses`/`#include`.
8. IDE names: `<TreeList>Column<N>`, or `<TreeList><FieldName>` for columns created per dataset field. Empty collections
   (`Summary.FooterSummaryItems = <>`, `Navigator.Buttons.CustomButtons = <>`, …) are written by the IDE but
   optional.

### ExpressQuantumTreeList Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| Build: `E2161 Error: RLINK32: Error opening file "…\Unit1.dfm"` | Column `object` nested inside a `Bands` item | Move it under the tree list block; set `Position.BandIndex` |
| Form loads, tree list shows no columns | No `Bands` item, `BandIndex` past the last band, or `Position.*` lines omitted | Add the band items and all three `Position.*` lines |
| Form loads, no columns, `ColumnCount = 0`; `Access violation … Read of address 000003E4` when code uses a column | Column block outside the tree list block (under the form, or in a cxGrid-style View/Level block) | Move the column blocks inside the tree list block ([Column outside the tree list block](design-time-dfm-columns.md#move-code-created-columns-into-the-dfm-verified)) |
| `Access violation … Read of address 0000…` at startup after moving columns to the `.dfm` | Startup code still runs `DeleteAllColumns`/`CreateColumn`, freeing the `.dfm` columns behind the form's fields | Remove the column-building code ([Move Code-Created Columns](design-time-dfm-columns.md#move-code-created-columns-into-the-dfm-verified)) |
| `Error reading cxTreeList1Budget.Caption: Invalid property value` | `Caption = 'Budget'` | `Caption.Text = 'Budget'` |
| `Error reading cxTreeList1Budget.DataBinding.ValueTypeClass: Property ValueTypeClass does not exist` | Code-only property in the `.dfm` | `DataBinding.ValueType = 'Currency'` |
| Numbers sort/sum as text; no error | `DataBinding.ValueType = 'TcxCurrencyValueType'` | Use the short name `'Currency'` |
| `Error reading cxTreeList1.DataController.Summary.FooterSummaryItems: Property DataController.Summary.FooterSummaryItems does not exist` | Grid-style summary on the tree list | Column's `Summary.FooterSummaryItems` |
| `Error reading cxTreeList1.DataController.KeyField: Property DataController.KeyField does not exist` | Bound-mode property on unbound `TcxTreeList` | Use `TcxDBTreeList` (`cxDBTL`) |
| `Error reading cxDBTreeList1Budget.DataBinding.FieldName: Property FieldName does not exist` | `TcxTreeListColumn` inside `TcxDBTreeList` | `TcxDBTreeListColumn` in the `.dfm` and the field declaration |
| `Error reading cxTreeList1.Items: Property Items does not exist` | Nodes written as a collection | Add nodes in code (`AddChild`, `AssignValues`) |
| `Error reading cxTreeList1Budget.Properties.Precision: Invalid property path` | `PropertiesClassName` names the editor (`'TcxCurrencyEdit'`) or an unknown class | Use the `…Properties` class name; add its unit |
| `Error reading cxTreeList1.OptionsCustomizing.ColumnFiltering: Invalid property value` | `ColumnFiltering = True` — it is a `TdxDefaultBoolean` (same for `Styles.UseOddEvenStyles`, `Column.VisibleForExpressionEditor`) | `bTrue` / `bFalse` / `bDefault` |
| Calculated column is empty, `Node.ErrorCodes[Column.ItemIndex] > 0`; no load error | `DataBinding.Expression` references a column by field or component name (verified) | Reference columns by caption: `DataBinding.Expression = #1'[Unit Price]*[Quantity]'` ([columns-and-bands.md](columns-and-bands.md#calculated-expression-columns)) |
| `Access violation … Read of address 00010004` when the form loads (also in the Form Designer) | A `TcxStyle` block outside a `TcxStyleRepository` block | Nest the style blocks in a repository block ([Styles in the `.dfm`](#styles-in-the-dfm-verified)) |

### Orphaned Column Blocks (verified)

A column block **outside** the tree list block (under the form, or in an invented cxGrid-style View/Level) builds
and loads without error, but the column is orphaned (`TreeList = nil`) and its first use raises an access violation
(verified) — fix the nesting, not the code. Declare a published field per column and remove
`CreateColumn`/`DeleteAllColumns` from the startup code. Moving columns from code:
[design-time-dfm-columns.md](design-time-dfm-columns.md).
