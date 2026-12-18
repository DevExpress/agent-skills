# Columns and Cells — DevExpress ExpressQuantumGrid (VCL)

Table View columns; Banded Table columns add `Position.BandIndex` ([banded-and-card-views.md](banded-and-card-views.md)),
Card View rows use the equivalent `CreateRow` pattern.

## When You Need This

- Create columns
- `PropertiesClass`/`RepositoryItem`
- Image, calculated (`Expression`), and lookup columns
- Visibility, auto width

## Creating Columns

**Data-aware column** (unit `cxGridDBTableView`, class `TcxGridDBColumn`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxTextEdit, dxCore;

var
  AColumn: TcxGridDBColumn;
  ATextEditProperties: TcxTextEditProperties;
begin
  AColumn := cxGrid1DBTableView1.CreateColumn;
  AColumn.DataBinding.FieldName := 'ContactName';
  cxGrid1DBTableView1.DataController.ClearSorting(False);
  AColumn.SortOrder := soDescending;
  AColumn.PropertiesClass := TcxTextEditProperties;
  ATextEditProperties := AColumn.Properties as TcxTextEditProperties;
  ATextEditProperties.BeginUpdate;
  try
    ATextEditProperties.Nullstring := 'Add a contact name';
    ATextEditProperties.UseNullString := True;
    ATextEditProperties.MaxLength := 30;
    ATextEditProperties.Alignment.Horz := taCenter;
  finally
    ATextEditProperties.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxTextEdit.hpp"
#include "dxCore.hpp"
#pragma link "cxTextEdit"
#pragma link "dxCore"

TcxGridDBColumn *AColumn = cxGrid1DBTableView1->CreateColumn();
AColumn->DataBinding->FieldName = "ContactName";
cxGrid1DBTableView1->DataController->ClearSorting(false);
AColumn->SortOrder = soDescending;
AColumn->PropertiesClass = __classid(TcxTextEditProperties);
TcxTextEditProperties *ATextEditProperties = dynamic_cast<TcxTextEditProperties*>(AColumn->Properties);
ATextEditProperties->BeginUpdate();
try {
  ATextEditProperties->Nullstring = "Add a contact name";
  ATextEditProperties->UseNullString = true;
  ATextEditProperties->MaxLength = 30;
  ATextEditProperties->Alignment->Horz = taCenter;
}
__finally { ATextEditProperties->EndUpdate(); }
```

***

Alternatively, automatically populate columns for every field of a bound dataset with
`DataController.CreateAllItems`; find a generated column with `View.GetColumnByFieldName('Amount')`
(`nil` if none).

**Unbound column** (unit `cxGridTableView`, class `TcxGridColumn`) — type comes from
`DataBinding.ValueType`, not a dataset field:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxSpinEdit;

var
  AColumn: TcxGridColumn;
  ASpinEditProperties: TcxSpinEditProperties;
begin
  AColumn := cxGrid1TableView1.CreateColumn;
  AColumn.DataBinding.ValueType := 'Currency';
  AColumn.PropertiesClass := TcxSpinEditProperties;
  ASpinEditProperties := AColumn.Properties as TcxSpinEditProperties;
  ASpinEditProperties.MinValue := 0;
  ASpinEditProperties.MaxValue := 1000;
  ASpinEditProperties.Circular := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxSpinEdit.hpp"
#pragma link "cxSpinEdit"

TcxGridColumn *AColumn = cxGrid1TableView1->CreateColumn();
AColumn->DataBinding->ValueType = "Currency";
AColumn->PropertiesClass = __classid(TcxSpinEditProperties);
TcxSpinEditProperties *ASpinEditProperties = dynamic_cast<TcxSpinEditProperties*>(AColumn->Properties);
ASpinEditProperties->MinValue = 0;
ASpinEditProperties->MaxValue = 1000;
ASpinEditProperties->Circular = true;
```

***

Base class for all column/row/item types: `TcxCustomGridTableItem` (unit `cxGridCustomTableView`).
Data-aware items: `TcxGridDBColumn`, `TcxGridDBBandedColumn`, `TcxGridDBCardViewRow`,
`TcxGridDBLayoutViewItem`. Non-data-aware counterparts: `TcxGridColumn`, `TcxGridBandedColumn`,
`TcxGridCardViewRow`, `TcxGridLayoutViewItem`.

## Assigning an In-Place Editor

Two independent mechanisms:

- **`PropertiesClass`** — a class reference (for example, `TcxSpinEditProperties`); cast `Properties`
  to the specific class to configure it. Setting `PropertiesClass` updates `Properties` and
  `PropertiesClassName` automatically. Naming convention: editor class `TcxSpinEdit` maps to
  properties class `TcxSpinEditProperties` (same for `TcxTextEdit`/`TcxTextEditProperties`,
  `TcxLookupComboBox`/`TcxLookupComboBoxProperties`, and so on).
- **`RepositoryItem`** — a `TcxEditRepositoryItem` component; takes priority over
  `Properties`/`PropertiesClass`/`PropertiesClassName` when both are set. Useful for sharing settings
  across columns, and for changing editors safely inside `OnGetProperties`/`OnGetPropertiesForEdit`
  (mutating `PropertiesClass`/`Properties` directly inside those events can cause drawing errors or
  access violations).

**Shared settings through a repository item** (`TcxEditRepositoryMemoItem` — unit `cxEditRepositoryItems`; other repository item types: MCP):

# [Delphi](#tab/tabid-delphi)
```delphi
AColumn1 := cxGrid1TableView1.CreateColumn;
AColumn2 := cxGrid1TableView1.CreateColumn;
ARepositoryItem := cxEditRepository1.CreateItem(TcxEditRepositoryMemoItem) as TcxEditRepositoryMemoItem;
ARepositoryItem.Properties.ScrollBars := ssVertical;
ARepositoryItem.Properties.VisibleLineCount := 8;
AColumn1.RepositoryItem := ARepositoryItem;
AColumn2.RepositoryItem := ARepositoryItem;
```

# [C++](#tab/tabid-cpp)
```cpp
AColumn1 = cxGrid1TableView1->CreateColumn();
AColumn2 = cxGrid1TableView1->CreateColumn();
ARepositoryItem = dynamic_cast<TcxEditRepositoryMemoItem*>(cxEditRepository1->CreateItem(__classid(TcxEditRepositoryMemoItem)));
ARepositoryItem->Properties->ScrollBars = ssVertical;
ARepositoryItem->Properties->VisibleLineCount = 8;
AColumn1->RepositoryItem = ARepositoryItem;
AColumn2->RepositoryItem = ARepositoryItem;
```

***

## Default In-Place Editors

When `Properties`/`PropertiesClass`/`PropertiesClassName`/`RepositoryItem` are all unspecified, the
grid picks a default editor.

**Unbound (by `DataBinding.ValueType`/`ValueTypeClass`):**

`ValueType` takes a string (no extra unit); `ValueTypeClass` takes a class from unit **`cxDataStorage`**.

| ValueType | ValueTypeClass (unit `cxDataStorage`) | Default editor |
|---|---|---|
| `'Boolean'` | `TcxBooleanValueType` | `TcxCheckBox` |
| `'Currency'` | `TcxCurrencyValueType` | `TcxCurrencyEdit` |
| `'DateTime'` | `TcxDateTimeValueType` | `TcxDateEdit` |
| `'FMTBcd'` | `TcxFMTBcdValueType` | `TcxCurrencyEdit` |
| `'SQLTimeStamp'` | `TcxSQLTimeStampValueType` | `TcxDateEdit` |
| any other | any other | `TcxTextEdit` |

`TcxStringValueType`/`TcxIntegerValueType`/`TcxFloatValueType` (also `cxDataStorage`) fall through to `TcxTextEdit`.

**Bound (by dataset field type):**

| Field type | Default editor |
|---|---|
| `ftBoolean` | `TcxCheckBox` |
| `ftCurrency`, `ftBCD`, `ftFMTBcd` | `TcxCurrencyEdit` |
| `ftDate`, `ftDateTime` | `TcxDateEdit` |
| `ftTime` | `TcxTimeEdit` |
| `ftBytes`, `ftVarBytes`, `ftBlob`, `ftFmtMemo`, `ftParadoxOle`, `ftDBaseOle`, `ftTypedBinary` | `TcxBlobEdit` |
| `ftMemo` | `TcxMemo` |
| `ftGraphic` | `TcxImage` |
| all other types | `TcxMaskEdit` |

Image in a `ftBlob` column (verified `.dfm`): `PropertiesClassName = 'TcxImageProperties'`, `Properties.GraphicClassName =
'TdxSmartImage'` (PNG/JPEG/SVG…), `Properties.FitMode = ifmProportionalStretch` (`ifmNormal`/`ifmStretch`/`ifmFit`/`ifmFill`;
enum in `cxGraphics`). Row height for pictures: `OptionsView.DataRowHeight` or `OnGetCellHeight` ([events.md](events.md)).

## Column Layout, Appearance, Grouping, and Sorting

| Property | Description |
|---|---|
| `ApplyBestFit` / `BestFitMaxWidth` | Automatically fits column width to content; caps the max width |
| `Caption` / `AlternateCaption` | Header text; alternate caption used in customization dialogs/filter panels |
| `HeaderGlyph` / `HeaderImageIndex` | Header glyph |
| `OnGetDisplayText` / `OnGetFilterDisplayText` | Custom display text / filter-dropdown captions |
| `IsBottom` / `IsLeft` / `IsTop` / `IsRight` / `IsMostLeft` / `IsMostRight` / `IsMostBottom` | Position within the parent View |
| `FixedKind` | Docks the column to the left/right on horizontal scroll |
| `Index` / `IsFirst` / `IsLast` | Position among items |
| `MakeVisible` | Scrolls the View so the column is visible |
| `VisibleForEditForm` / `VisibleForRowLayout` | Visibility in an in-place Edit Form / custom row layout |
| `GroupIndex` | Group-by position; `-1` = not grouped |
| `SortIndex` / `SortOrder` | Multi-column sort position and direction (`soNone`/`soAscending`/`soDescending`) |
| `FooterAlignmentHorz` / `GroupSummaryAlignment` / `HeaderAlignmentHorz` / `HeaderAlignmentVert` | Footer/group-summary/header text alignment ([table-view-options.md](table-view-options.md)) |
| `HeaderGlyphAlignmentHorz` / `HeaderGlyphAlignmentVert` | Header glyph alignment |
| `LayoutItem` / `RowLayoutItem` | Configure the column within a custom row layout |
| `MinWidth` | Minimum column width in pixels |
| `HeaderHint` / `Options.ShowCaption` | Header tooltip / hide the header caption (icon-only header: `HeaderImageIndex` from the View's `Images` list + `HeaderGlyphAlignmentHorz = taCenter`) |
| `Options.HorzSizing` / `Options.AutoWidthSizable` / `Options.Moving` / `Options.Focusing` / `Options.Editing` | Per-column resize (also under `ColumnAutoWidth`), move, focus, and edit permissions |
| `OnGetCellHint` (+ View `OptionsBehavior.CellHints = True`) | Custom cell tooltip ([events.md](events.md)) |

Disabling end-user grouping/sorting (`Options.Grouping`/`Options.Sorting`, `OptionsCustomize.ColumnGrouping`/`ColumnSorting`): see [grouping-sorting-and-navigation.md](grouping-sorting-and-navigation.md#grouping).

## Calculated (Expression) Columns and Visibility

# [Delphi](#tab/tabid-delphi)
```delphi
AColumn := tvEmployees.CreateColumn;     // Unbound column inside a DB View
AColumn.Caption := 'Qualification';
AColumn.DataBinding.ValueType := 'String';
AColumn.DataBinding.Expression :=
  'CONCATENATE([Title],'', employed '',INT(YEARFRAC(TODAY(),[Hire Date])),'' years'')';
tvEmployeesTitle.Visible := False;                  // Hidden, but usable in expressions
tvEmployeesTitle.VisibleForCustomization := False;  // Not in Customization Form / quick customization
tvEmployeesTitle.VisibleForExpressionEditor := bTrue; // TdxDefaultBoolean (dxCore)
tvEmployees.OptionsView.ColumnAutoWidth := True;    // Fit all columns, no horizontal scrollbar
tvEmployeesEmail.RepositoryItem := erHyperLinkItem1; // TcxEditRepositoryHyperLinkItem
```

# [C++](#tab/tabid-cpp)
```cpp
TcxGridDBColumn *AColumn = tvEmployees->CreateColumn();
AColumn->Caption = "Qualification";
AColumn->DataBinding->ValueType = "String";
AColumn->DataBinding->Expression =
  "CONCATENATE([Title],', employed ',INT(YEARFRAC(TODAY(),[Hire Date])),' years')";
tvEmployeesTitle->Visible = false;
tvEmployeesTitle->VisibleForCustomization = false;
tvEmployeesTitle->VisibleForExpressionEditor = bTrue;
tvEmployees->OptionsView->ColumnAutoWidth = true;
tvEmployeesEmail->RepositoryItem = erHyperLinkItem1;
```

***

Expressions reference columns by caption in brackets (Expression Editor syntax, shared with conditional
formatting) and call spreadsheet functions: `IF([Area]>0,[Population]/[Area],0)`, not `IIF` (`#NAME?`); argument
separators follow the system locale. In the `.dfm`, write the invariant form with a `#1`
prefix: `DataBinding.Expression = #1'[Unit Price]*[Quantity]'` ([design-time-dfm.md](design-time-dfm.md) rule 8).
A calculated column can reference another calculated column by caption; formula errors per cell:
`DataController.ErrorCodes[RecordIndex, Column.Index]` ([editing.md](editing.md#different-editors-per-row-validation-icons-expression-editor)). Header glyphs: `HeaderGlyph`
(`TdxSmartGlyph`) or `HeaderImageIndex`.

## Lookup Columns

Editor: `TcxLookupComboBox` (unit `cxDBLookupComboBox`), properties class
`TcxLookupComboBoxProperties`.

# [Delphi](#tab/tabid-delphi)
```delphi
tvFilmsPersonsStaffPERSONID.PropertiesClass := TcxLookupComboBoxProperties;
with TcxLookupComboBoxProperties(tvFilmsPersonsStaffPERSONID.Properties) do
begin
  ListSource := MasterDetailTableDemoMainDM.dsPersons;
  ListFieldNames := 'NAME';
  KeyFieldNames := 'ID';
end;
tvFilmsPersonsStaffPERSONID.DataBinding.FieldName := 'PERSONID';
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxDBLookupComboBox.hpp"
#pragma link "cxDBLookupComboBox"

tvFilmsPersonsStaffPERSONID->PropertiesClass = __classid(TcxLookupComboBoxProperties);
TcxLookupComboBoxProperties *properties =
  (TcxLookupComboBoxProperties *)tvFilmsPersonsStaffPERSONID->Properties;
properties->ListSource = MasterDetailTableDemoMainDM->dsPersons;
properties->ListFieldNames = "NAME";
properties->KeyFieldNames = "ID";
tvFilmsPersonsStaffPERSONID->DataBinding->FieldName = "PERSONID";
```

***

`ListSource` is the lookup `TDataSource`; `ListFieldNames` lists displayed field(s) (`'FIRSTNAME;SECONDNAME'`;
`ListFieldIndex` picks the one shown in the edit box, `DropDownWidth` sizes the dropdown);
`KeyFieldNames` is matched against the column's `DataBinding.FieldName` value. In the `.dfm` (verified) the
displayed fields are a `Properties.ListColumns` collection; `Properties.DropDownRows` sets the list height, and the
column's `Options.ShowEditButtons = isebNever` hides the drop-down button in the cell:

```dfm
      object tvSalesEmpID: TcxGridDBColumn
        Caption = 'Employee'
        DataBinding.FieldName = 'EmpID'
        PropertiesClassName = 'TcxLookupComboBoxProperties'
        Properties.DropDownRows = 4
        Properties.KeyFieldNames = 'ID'
        Properties.ListColumns = <
          item
            FieldName = 'FullName'
          end>
        Properties.ListSource = dsEmp
        Options.ShowEditButtons = isebNever
      end
```

**Dataset lookup fields**: bind the lookup-combo column to the **key** field (`EmpID`), not to a dataset field with
`FieldKind = fkLookup`. On a `fkLookup` field the lookup is already defined by the field (`LookupDataSet`,
`LookupKeyFields`, `LookupResultField`), and setting `Properties.ListSource`/`KeyFieldNames`/`ListFieldIndex` raises
"Property already defined by lookup field" (at form load when the lines are in the `.dfm`). For a `fkLookup` field,
either leave those properties empty (the editor takes them from the field) or show it as a plain text column. Set
`Options.SortByDisplayText := isbtOn` to sort a lookup column by text instead of key. A related, distinct
class is `TcxExtLookupComboBox` (unit `cxDBExtLookupComboBox`), an extended lookup combo box you may
encounter when customizing an in-place editor through `OnInitEdit` — do not confuse the two; they
have different units and properties classes. Its dropdown is a whole grid View kept in a `TcxGridViewRepository`
(unit `cxGrid`; the View block nests inside the repository block like inside a grid) — `Properties.View =
<RepositoryView>`, `Properties.KeyFieldNames = 'ID'`, `Properties.ListFieldItem = <column of that View>`
(the `View` line must come before `ListFieldItem`), `Properties.DropDownSizeable = True`; properties class
`TcxExtLookupComboBoxProperties`, repository item `TcxEditRepositoryExtLookupComboBoxItem`.

For the in-place Edit Form and runtime cell/record editing, see [editing.md](editing.md).
