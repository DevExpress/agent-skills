# Design Time: Writing the `.dfm` — DevExpress ExpressQuantumGrid (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressQuantumGrid in a `.dfm`

Views and Levels are separate components inside a `TcxGrid` (the IDE gives a new grid
`cxGrid1DBTableView1` + `cxGrid1Level1`). In the `.dfm`, every View block **and** every
root Level block is a direct child of the `TcxGrid` block (Views first); columns/bands/rows nest inside
their View; a Level points to its View with `GridView = <ViewName>`; detail Levels nest in the master Level.

### Minimal Form (verified)

The Quick Start at design time: a DB Table View bound to `DataSource1` with three columns.

```dfm
object Form1: TForm1
  Caption = 'Orders'
  ClientHeight = 300
  ClientWidth = 500
  OnCreate = FormCreate
  TextHeight = 15
  object cxGrid1: TcxGrid
    Left = 0
    Top = 0
    Width = 500
    Height = 300
    Align = alClient
    TabOrder = 0
    object cxGrid1DBTableView1: TcxGridDBTableView
      Navigator.Buttons.CustomButtons = <>
      ScrollbarAnnotations.CustomAnnotations = <>
      DataController.DataSource = DataSource1
      DataController.Summary.DefaultGroupSummaryItems = <>
      DataController.Summary.FooterSummaryItems = <>
      DataController.Summary.SummaryGroups = <>
      object cxGrid1DBTableView1CustomerName: TcxGridDBColumn
        Caption = 'Customer'
        DataBinding.FieldName = 'CustomerName'
      end
      object cxGrid1DBTableView1City: TcxGridDBColumn
        DataBinding.FieldName = 'City'
      end
      object cxGrid1DBTableView1OrderTotal: TcxGridDBColumn
        DataBinding.FieldName = 'OrderTotal'
      end
    end
    object cxGrid1Level1: TcxGridLevel
      GridView = cxGrid1DBTableView1
    end
  end
  object DataSource1: TDataSource
    Left = 40
    Top = 200
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.Classes, Vcl.Controls, Vcl.Forms, Data.DB,
  cxGridCustomView, cxGridCustomTableView, cxGridTableView, cxGridDBTableView, cxGridLevel, cxGrid;

type
  TForm1 = class(TForm)
    cxGrid1: TcxGrid;
    cxGrid1DBTableView1: TcxGridDBTableView;
    cxGrid1DBTableView1CustomerName: TcxGridDBColumn;
    cxGrid1DBTableView1City: TcxGridDBColumn;
    cxGrid1DBTableView1OrderTotal: TcxGridDBColumn;
    cxGrid1Level1: TcxGridLevel;
    DataSource1: TDataSource;
    procedure FormCreate(Sender: TObject);
  end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  // DataSource1.DataSet := <an active dataset>;  // or DataSet = <name> in the DFM
  cxGrid1DBTableView1.ApplyBestFit;  // A method call: code only
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include <System.Classes.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Forms.hpp>
#include <Data.DB.hpp>
#include "cxGridCustomView.hpp"
#include "cxGridCustomTableView.hpp"
#include "cxGridTableView.hpp"
#include "cxGridDBTableView.hpp"
#include "cxGridLevel.hpp"
#include "cxGrid.hpp"

class TForm1 : public TForm
{
__published:
  TcxGrid *cxGrid1;
  TcxGridDBTableView *cxGrid1DBTableView1;
  TcxGridDBColumn *cxGrid1DBTableView1CustomerName;
  TcxGridDBColumn *cxGrid1DBTableView1City;
  TcxGridDBColumn *cxGrid1DBTableView1OrderTotal;
  TcxGridLevel *cxGrid1Level1;
  TDataSource *DataSource1;
  void __fastcall FormCreate(TObject *Sender);
};

// Unit1.cpp
#pragma link "cxGridCustomView"
#pragma link "cxGridCustomTableView"
#pragma link "cxGridTableView"
#pragma link "cxGridDBTableView"
#pragma link "cxGridLevel"
#pragma link "cxGrid"
#pragma resource "*.dfm"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  cxGrid1DBTableView1->ApplyBestFit();  // A method call: code only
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
as the IDE does. Assign a style by name in the element's block: `Styles.Content = cxStyle1` in the View block, `Styles.Content = cxStyle2` in a column block (both verified). Per-row/per-cell colors: `Styles.OnGetContentStyle = <handler>` in the View block, with the handler returning repository styles.

### ExpressQuantumGrid DFM Rules

1. `TcxGrid` has no `Levels`/`Views` collection properties and a View has no `Columns` property: write each
   as an `object … end` block. Root Levels and **all** Views (detail Views too) go directly under `TcxGrid`,
   never under the form; a detail Level goes inside its master Level's block. A View block under the form
   loads and even displays (the Level's `GridView` still links it, `ViewCount = 0`), then raises an access
   violation when the application closes — `check-form-load.ps1` does not catch it (verified). Detail key fields go on the detail View:
   `DataController.DetailKeyFieldNames`/`MasterKeyFieldNames`/`KeyFieldNames`.
2. Item blocks go inside their View block; use the item class the IDE creates for that View:
   `TcxGridDBColumn` in `TcxGridDBTableView`, `TcxGridDBBandedColumn` in `TcxGridDBBandedTableView`,
   `TcxGridDBCardViewRow` in `TcxGridDBCardView`. IDE names: `<Grid>Level1`, `<Grid>DBTableView1`,
   `<View><FieldName>`.
3. DB Views bind with `DataController.DataSource` + item `DataBinding.FieldName`. Unbound
   `TcxGridTableView` has no `DataSource`; its columns use `DataBinding.ValueType = 'String'` (a string;
   `ValueTypeClass` is code-only). Rows of an unbound View are filled in code.
4. In-place editor: `PropertiesClassName = 'TcxCurrencyEditProperties'` (quoted), then `Properties.Xxx`
   lines **after** it. `PropertiesClass` is code-only. Add the editor's unit (`cxCurrencyEdit`,
   `cxProgressBar`, …) to `uses` / `#include` + `#pragma link`. Codes shown as text with a drop-down (0 → Open):
   `PropertiesClassName = 'TcxImageComboBoxProperties'` + `Properties.Items = < item Description = 'Open'
   Value = 0 end … >` (unit `cxImageComboBox`); the field keeps the code. It is already a fixed list:
   `DropDownListStyle` is not published on it, so never write it in the `.dfm` (verified).
5. Banded Views need `Bands = < item … end >` on the View and `Position.BandIndex`/`ColIndex`/`RowIndex`
   on each column; without bands, the columns are not displayed.
6. Footer summary: `DataController.Summary.FooterSummaryItems = < item Kind = skSum Column = <ColName> end >`
   plus `OptionsView.Footer = True`. Group-row summary: the same item (`Format = 'Sum = $,0.00'` optional)
   in `DataController.Summary.DefaultGroupSummaryItems`; group by a column with `GroupIndex = 0` on it,
   Group By box `OptionsView.GroupByBox = True` (all verified). The empty `… = <>` lines the IDE writes are optional.
7. Code only: `ApplyBestFit`, `DataController.CreateAllItems`, `ViewData.Expand`, unbound `Values[]`,
   `RecordCount`, assigning a dataset that lives elsewhere at run time.
8. Calculated column: `DataBinding.Expression = #1'<expression>'` + `DataBinding.ValueType = 'Currency'`. The
   `#1` prefix marks the invariant syntax the IDE writes — `,` between function arguments and `"…"` for string
   literals: `#1'CONCATENATE([First Name]," ",[Last Name])'`. Without `#1` the text is parsed with the current
   locale's separators. Columns are referenced by **caption** in brackets (verified: both forms load and compute).
9. Binary or generated blocks are never hand-written: `ConditionalFormatting = { … }` (add rules in code —
   [conditional-formatting.md](conditional-formatting.md#conditional-formatting)), `HeaderGlyph.Data`, and the
   custom row-layout / edit-form layout trees (`TcxGridTableRowLayoutSerializationOwner`, `….Owner` references) —
   keep `RowLayout.UseDefaultLayout`/`EditForm.UseDefaultLayout` at their default `True` and set only
   `VisibleForRowLayout`/`VisibleForEditForm = bTrue|bFalse` on columns.
10. Other View types and their blocks (all verified to load): Card View
    ([banded-and-card-views.md](banded-and-card-views.md#card-view-in-the-dfm-verified)), nested bands
    ([banded-and-card-views.md](banded-and-card-views.md#nested-and-fixed-bands-in-the-dfm-verified)), Chart and
    WinExplorer Views ([views-overview.md](views-overview.md)), Layout View ([layout-view.md](layout-view.md)), Table View options ([table-view-options.md](table-view-options.md)), Server Mode Views
    ([data-binding-modes.md](data-binding-modes.md#server-mode-view-in-the-dfm-verified)), master-detail levels
    ([master-detail-and-levels.md](master-detail-and-levels.md#master-detail-in-the-dfm-verified)), summary groups and
    group-footer summaries ([summaries.md](summaries.md#group-footer-summaries-and-summary-groups-in-the-dfm-verified)).
    Event lines (`OnXxx = Handler`) and the exact handler signatures: [events.md](events.md).

### ExpressQuantumGrid Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Error reading cxGrid1.Levels: Property Levels does not exist` | Levels as a collection | `TcxGridLevel` object block |
| `Error reading <Column>.FieldName: Property FieldName does not exist` | No `DataBinding.` prefix | `DataBinding.FieldName = 'City'` |
| `Error reading <View>.DataController.DataSource: Property DataSource does not exist` | Non-DB View | `TcxGridDBTableView` + `TcxGridDBColumn` |
| `Error reading <Column>.PropertiesClass: Property PropertiesClass does not exist` | Code-only property | `PropertiesClassName = '<Class>'` |
| `Error reading <Column>.Properties.DropDownListStyle: Property DropDownListStyle does not exist` | Written on an image combo column (not published there) | Delete the line; the list is already fixed |
| `Error reading <Column>.Properties.DisplayFormat: Invalid property path` | `Properties.*` above `PropertiesClassName`, or editor unit missing | Reorder; add the unit |
| `Error reading <Column>.DataBinding.ValueTypeClass: Property ValueTypeClass does not exist` | Code-only property | `DataBinding.ValueType = 'String'` |
| `Access violation … Read of address 00000000` at form load | Column block directly under `TcxGrid` or under the form | Move it into its View |
| Loads and works; `Access violation … Write of address 00000008` when the application closes | View block outside `TcxGrid` (under the form) | Move the View block into the grid, before the Levels |
| `Access violation … Read of address 0000001C` at form load | Level block outside `TcxGrid` | Move it into the grid |
| Loads; grid area empty (`ActiveView` is `nil`) | Level has no `GridView` line | `GridView = <ViewName>` |
| Loads; column shows the default editor | Editor unit missing, no `Properties.*` lines | Add the editor unit |
| Loads; Banded View shows no columns | No `Bands` collection | `Bands = <…>` + `Position.BandIndex` |
| `Access violation … Read of address 00010004` when the form loads (also in the Form Designer) | A `TcxStyle` block outside a `TcxStyleRepository` block | Nest the style blocks in a repository block ([Styles in the `.dfm`](#styles-in-the-dfm-verified)) |
| Loads; Layout View cards are empty | `TcxGridDBLayoutViewItem` blocks without `LayoutItem = …` (no `TcxGridLayoutItem` blocks) | Add the root group + layout item blocks ([layout-view.md](layout-view.md#layout-view-in-the-dfm-verified)) |
| `Error reading <layout item>.CaptionOptions.Text: Property Text does not exist` | Caption text written on a `TcxGridLayoutItem` | Put `Caption = '…'` on the View item (`TcxGridDBLayoutViewItem`) ([layout-view.md](layout-view.md#layout-view-in-the-dfm-verified)) |
| `Property already defined by lookup field` | Lookup-combo column with `Properties.ListSource`/`KeyFieldNames` bound to a dataset `fkLookup` field | Bind the column to the key field ([columns-and-cells.md](columns-and-cells.md#lookup-columns)) |
| `Class TdxLayoutGroup not found` / `TcxGridLayoutItem not found` | Layout View layout blocks without fields/units | Declare the fields; add `dxLayoutContainer`, `cxGridViewLayoutContainer`, `cxGridLayoutView` |
