# Design Time: Writing the `.dfm` — DevExpress ExpressPivotGrid (VCL)

An agent cannot use the Form Designer, so "set it up at design time" means editing text: the component
blocks in the form's `.dfm` plus the matching declarations in the form unit. This file is a verified form for this suite. The `.dfm` format, the form-unit contract, and form-load errors shared
by all DevExpress VCL skills are in [dfm-format-rules.md](dfm-format-rules.md).

## ExpressPivotGrid in a `.dfm`

A bound grid is a `TcxDBPivotGrid` block plus a `TDataSource`; an unbound/provider/OLAP grid is a
`TcxPivotGrid` block. When the IDE binds a grid, it writes one field per dataset field. Each field is a
component (`TcxDBPivotGridField` / `TcxPivotGridField`): an `object` block nested directly inside the grid's block — no view or level in between — plus its own field in the form class.

### Minimal Form (verified)

The SKILL.md Quick Start at design time: PaymentType in the column area, CarName in the row area,
PaymentAmount summed in the data area (`stSum` is the default, so `SummaryType` is not written). The
dataset is not on this form: write `DataSet = <Module>.<DataSet>` in `DataSource1` or assign it in code.

```dfm
object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 300
  ClientWidth = 600
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object cxDBPivotGrid1: TcxDBPivotGrid
    Left = 0
    Top = 0
    Width = 600
    Height = 300
    Align = alClient
    DataSource = DataSource1
    Groups = <>
    TabOrder = 0
    object cxDBPivotGrid1PaymentType: TcxDBPivotGridField
      Area = faColumn
      AreaIndex = 0
      DataBinding.FieldName = 'PaymentType'
      Visible = True
      UniqueName = 'PaymentType'
    end
    object cxDBPivotGrid1CarName: TcxDBPivotGridField
      Area = faRow
      AreaIndex = 0
      DataBinding.FieldName = 'CarName'
      Visible = True
      UniqueName = 'CarName'
    end
    object cxDBPivotGrid1PaymentAmount: TcxDBPivotGridField
      Area = faData
      AreaIndex = 0
      DataBinding.FieldName = 'PaymentAmount'
      Visible = True
      UniqueName = 'PaymentAmount'
    end
  end
  object DataSource1: TDataSource
    Left = 528
    Top = 232
  end
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Data.DB,
  cxGraphics, cxControls, cxLookAndFeels, cxLookAndFeelPainters, cxClasses, cxCustomData,
  cxStyles, cxEdit, cxCustomPivotGrid, cxDBPivotGrid;

type
  TForm1 = class(TForm)
    cxDBPivotGrid1: TcxDBPivotGrid;
    cxDBPivotGrid1PaymentType: TcxDBPivotGridField;
    cxDBPivotGrid1CarName: TcxDBPivotGridField;
    cxDBPivotGrid1PaymentAmount: TcxDBPivotGridField;
    DataSource1: TDataSource;
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Unit1.h
#include <Vcl.Forms.hpp>
#include <Data.DB.hpp>
#include "cxGraphics.hpp"
#include "cxControls.hpp"
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"
#include "cxClasses.hpp"
#include "cxCustomData.hpp"
#include "cxStyles.hpp"
#include "cxEdit.hpp"
#include "cxCustomPivotGrid.hpp"
#include "cxDBPivotGrid.hpp"

class TForm1 : public TForm
{
__published:
  TcxDBPivotGrid *cxDBPivotGrid1;
  TcxDBPivotGridField *cxDBPivotGrid1PaymentType;
  TcxDBPivotGridField *cxDBPivotGrid1CarName;
  TcxDBPivotGridField *cxDBPivotGrid1PaymentAmount;
  TDataSource *DataSource1;
public:
  __fastcall TForm1(TComponent* Owner);
};

// Unit1.cpp
#pragma link "cxGraphics"
#pragma link "cxControls"
#pragma link "cxLookAndFeels"
#pragma link "cxLookAndFeelPainters"
#pragma link "cxClasses"
#pragma link "cxCustomData"
#pragma link "cxStyles"
#pragma link "cxEdit"
#pragma link "cxCustomPivotGrid"
#pragma link "cxDBPivotGrid"
#pragma resource "*.dfm"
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
as the IDE does. Assign a style by name in the element's block: `Styles.Background = cxStyle1` and `Styles.ColumnHeader = cxStyle2` in the pivot grid block (verified). Per-cell colors: `Styles.OnGetContentStyle = <handler>`, with the handler returning repository styles.

### ExpressPivotGrid DFM Rules

1. **Field = component.** Nest each field block directly in its grid's block and declare it in the form class
   (`cxDBPivotGrid1CarName: TcxDBPivotGridField;`). Field classes are registered only in the IDE, so a
   missing declaration fails at load. IDE names: grid name + dataset field name (`cxDBPivotGrid1CarName`).
2. **Write `Visible = True`** on every field to show, filter-area fields included: `Visible` defaults to
   `False`, and a field without it is silently dropped from the report. `Area` defaults to `faFilter`; write
   `Area` + `AreaIndex` (0-based position inside that area) for each field, as the IDE does.
3. **Field class follows the grid.** `TcxDBPivotGrid` → `TcxDBPivotGridField` + `DataBinding.FieldName`
   (leave `ValueType` out; it comes from the dataset field). `TcxPivotGrid` → `TcxPivotGridField` +
   `DataBinding.ValueType`, a type name string: `'String'`, `'Integer'`, `'Float'`, `'Currency'`,
   `'DateTime'`, `'Boolean'`. An unknown name loads without error and leaves the data cells blank.
4. **Captions.** The IDE writes `IsCaptionAssigned = True` before `Caption`. With no `Caption`, a bound field
   shows the dataset field's `DisplayLabel` (its `FieldName` while no dataset is linked) and an unbound field
   shows its component `Name`. `GetFieldByName` matches that text. `UniqueName` (the IDE writes it, = caption)
   is optional except for OLAP fields, where it names the cube element.
5. **`OptionsDataField.Area` takes `dfa*`** (`dfaNone`, `dfaColumn`, `dfaRow`); a field's `Area` takes `fa*`.
6. **Code only:** `DataController.RecordCount`, field `Values[]`, `CreateAllFields`, `BeginUpdate`,
   `CustomDataSource`, `ProviderClass`. Unbound: the `.dfm` fields already exist — in `OnCreate` set
   `RecordCount`, then fill `Values[]` inside `BeginUpdate`/`EndUpdate`. Field blocks are created in file
   order, so their order is `Fields[]`/`Index` order (the item index a provider-mode data source gets).
7. **OLAP.** A `TcxPivotGridOLAPDataSource` block at the form root with
   `ProviderClassName = 'TcxPivotGridOLAPADOMDProvider'` (or `'TcxPivotGridOLAPOLEDBProvider'`, exact
   spelling), `Provider.ConnectionString = '…'`, `Cube = '…'`; the grid gets `OLAPDataSource = <its Name>`.
   Set `Active := True` in code: `Active = True` in the `.dfm` connects while the form loads.

Unbound field block (verified in a `TcxPivotGrid`; `OnCreate` sets `RecordCount` and `Values[]`):

```dfm
    object cxPivotGrid1PaymentAmount: TcxPivotGridField
      Area = faData
      AreaIndex = 0
      IsCaptionAssigned = True
      Caption = 'Payment Amount'
      DataBinding.ValueType = 'Currency'
      DisplayFormat = '$,0.00'
      Visible = True
      UniqueName = 'Payment Amount'
    end
```

Field blocks with grouping, summary type, and a custom summary (verified in a `TcxDBPivotGrid`; two fields may
bind the same dataset field). The handler is declared in the form class with the
[`OnCalculateCustomSummary` signature](summaries-and-totals.md#custom-summary):

```dfm
    object cxDBPivotGrid1Quarter: TcxDBPivotGridField
      Area = faColumn
      AreaIndex = 0
      IsCaptionAssigned = True
      Caption = 'Quarter'
      DataBinding.FieldName = 'OrderDate'
      GroupInterval = giDateQuarter
      Visible = True
      UniqueName = 'Quarter'
    end
    object cxDBPivotGrid1Orders: TcxDBPivotGridField
      Area = faData
      AreaIndex = 1
      IsCaptionAssigned = True
      Caption = 'Orders'
      DataBinding.FieldName = 'Quantity'
      SummaryType = stCount
      Visible = True
      UniqueName = 'Orders'
    end
    object cxDBPivotGrid1AvgPrice: TcxDBPivotGridField
      Area = faData
      AreaIndex = 2
      IsCaptionAssigned = True
      Caption = 'Avg Price'
      DataBinding.FieldName = 'Price'
      DisplayFormat = '0.00'
      SummaryType = stCustom
      Visible = True
      OnCalculateCustomSummary = cxDBPivotGrid1AvgPriceCalculateCustomSummary
      UniqueName = 'Avg Price'
    end
```

Also published (write only non-default values): `SortOrder` (`soAscending`/`soDescending`), `TopValueCount`,
`TopValueShowOthers`, `GroupIntervalRange`, `TotalsVisibility`, `SummaryVariation`; grid-level
`OptionsView.ColumnGrandTotals`/`RowGrandTotals`/`ColumnTotals`/`RowTotals` = `False`.

Further lines verified to load (field block unless noted): `SortBySummaryInfo.Field = pgfAmount` (a field of the
same grid), `AllowedAreas = [faRow, faColumn]`, `Hidden = True`, `Width = 150`, `ImageIndex = 0`,
`PropertiesClassName = 'TcxProgressBarProperties'` (unit `cxProgressBar` in `uses`) followed by `Properties.<member>` lines
([appearance-and-editors.md](appearance-and-editors.md#in-place-editors-in-data-cells)), `Styles.MaximumValue = <style>`,
`OnGetGroupImageIndex = <handler>`, `GroupIndex`/`GroupExpanded` with the grid's `Groups` collection
([fields-and-data-binding.md](fields-and-data-binding.md#field-groups)), `CustomTotals = < … >`
([summaries-and-totals.md](summaries-and-totals.md#totals)). Grid block: `FieldHeaderImages`/`GroupHeaderImages =
<image list>`, `Customization.FormStyle = cfsAdvanced`, `Customization.AvailableFieldsSorted = True`,
`PopupMenus.FieldHeaderMenu.Items = [fpmiHide, fpmiOrder, fpmiFieldList, fpmiSummaryType]`,
`PopupMenus.FieldHeaderMenu.SummaryItems = [stCount, stSum, …]`, `OptionsLockedStateImage.Mode = lsimPending`,
`OptionsLockedStateImage.Effect = lsieDark`, `OptionsBehavior.SortBySummaryDefaultOrder = soDescending`,
`OptionsView.RowTotalsLocation = rtlTree`, `OptionsView.FilterSeparator = False`, `OptionsView.ColumnGrandTotalWidth = 120`,
`OptionsView.RowGrandTotalWidth = 20`, `OptionsView.ColumnGrandTotals = False`, `OptionsView.HeaderFilterButtonShowMode = pgfbmSmartTag`,
`OptionsView.ShowHeaderFilterButtons = pgsfbWhenSelected`,
`Styles.HeaderBackground = <style>`, `Styles.OnGetColumnHeaderStyle`/`OnGetRowHeaderStyle`/`OnGetFieldHeaderStyle`/`OnGetContentStyle`,
`OnCustomDrawCell`/`OnCustomDrawColumnHeader`/`OnCustomDrawRowHeader`/`OnCustomDrawFieldHeader`/`OnCustomDrawPart`,
`OnCustomization`, `OnFilterChanged`, `OnLayoutChanged` (handler signatures:
[customization-and-ui.md](customization-and-ui.md), style events: [appearance-and-editors.md](appearance-and-editors.md), custom-draw events: [custom-draw-and-highlighting.md](custom-draw-and-highlighting.md)).
Styles on a data module: `Styles.Content = DM.cxStyle1`. Datasets/chart connection blocks:
[drilldown-and-datasets.md](drilldown-and-datasets.md#datasets-and-chart-connection-in-the-dfm-verified); printer + report link:
[printing-and-export.md](printing-and-export.md#printer-and-link-in-the-dfm-verified).

### ExpressPivotGrid Load Errors

| Error / symptom | Cause | Fix |
|---|---|---|
| `Access violation at address … in module 'Project1.exe'` at startup | A field block outside the grid block (e.g. under the form) | Move the `object` block inside the grid's block |
| `Class TcxDBPivotGridField not found` | Field blocks present, but no form-class fields for them | Declare every field component in the form class |
| `Error reading cxPivotGrid1CarName.DataBinding.FieldName: Property FieldName does not exist` | `FieldName` on a `TcxPivotGridField` (unbound grid, or non-DB field class in a `TcxDBPivotGrid`) | Use `TcxDBPivotGridField` in a `TcxDBPivotGrid`; unbound: `DataBinding.ValueType` |
| `Error reading cxPivotGrid1.DataSource: Property DataSource does not exist` | `DataSource` on `TcxPivotGrid` | Use `TcxDBPivotGrid` for dataset binding |
| `Error reading cxPivotGrid1.DataController.RecordCount: Property DataController.RecordCount does not exist` | Run-time property written in the `.dfm` | Set `RecordCount` in `OnCreate` |
| `Error reading cxDBPivotGrid1.OptionsDataField.Area: Invalid property value` | `faColumn`/`faRow` used for the data field anchor | `dfaColumn`/`dfaRow`/`dfaNone` |
| `Error reading cxPivotGridOLAPDataSource1.ProviderClassName: Invalid provider` | Misspelled provider class name | `'TcxPivotGridOLAPADOMDProvider'` or `'TcxPivotGridOLAPOLEDBProvider'` |
| `Error reading cxPivotGridOLAPDataSource1.ProviderClass: Property ProviderClass does not exist` | Code-only class-reference property in the `.dfm` | Write `ProviderClassName = '<class>'` |
| `Error reading cxPivotGridOLAPDataSource1.Active: Provider cannot be found. It may not be properly installed.` | `Active = True` in the `.dfm`; the OLAP provider/server is not available at load | Remove the line; set `Active := True` in code with error handling |
| Form loads; a field is missing, the report shows only grand totals | `Visible = True` missing on that field | Add `Visible = True` |
| Form loads; data cells are empty | `DataBinding.ValueType` is not a registered type name | Use `'String'`, `'Integer'`, `'Float'`, `'Currency'`, `'DateTime'`, … |
| `Access violation … Read of address 00010004` when the form loads (also in the Form Designer) | A `TcxStyle` block outside a `TcxStyleRepository` block | Nest the style blocks in a repository block ([Styles in the `.dfm`](#styles-in-the-dfm-verified)) |
