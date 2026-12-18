# Columns and Bands — DevExpress ExpressQuantumTreeList (VCL)

Columns hold one logical data type across all nodes; bands group columns. Every column belongs to a band: if none exists when the first column is created, a band is created automatically, and new columns go to `Bands[0]` by default.

## When You Need This

- Create/delete columns
- In-place editors (`PropertiesClass`), lookup columns
- Read-only columns/nodes
- Calculated columns (`DataBinding.Expression`)
- Bands (nested, fixed, multi-row)
- End-user moving/sizing

## Creating, Enumerating, and Deleting Columns

`Columns` returns `TcxTreeListColumn` (unbound/virtual) or `TcxDBTreeListColumn` (data-aware; adds `DataBinding.FieldName`/`Field`).

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AColumn: TcxTreeListColumn;
  ADBColumn: TcxDBTreeListColumn;
  I: Integer;
begin
  AColumn := cxTreeList1.CreateColumn(cxTreeList1.Bands[0]);  // or CreateColumn + Position.BandIndex
  AColumn.Caption.Text := 'Name';
  AColumn.DataBinding.ValueTypeClass := TcxStringValueType;   // unbound: data type (cxDataStorage)

  ADBColumn := TcxDBTreeListColumn(cxDBTreeList1.CreateColumn);
  ADBColumn.DataBinding.FieldName := 'FirstName';             // data-aware: bound field

  for I := 0 to cxTreeList1.ColumnCount - 1 do                // VisibleColumns/VisibleColumnCount for visible only
    ListBox1.Items.Add(cxTreeList1.Columns[I].Caption.Text);

  cxTreeList1.Columns[0].Free;      // delete one column
  cxTreeList1.DeleteAllColumns;     // delete all columns
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxTreeListColumn *AColumn = cxTreeList1->CreateColumn(cxTreeList1->Bands->Items[0]);
AColumn->Caption->Text = "Name";
AColumn->DataBinding->ValueTypeClass = __classid(TcxStringValueType);

TcxDBTreeListColumn *ADBColumn = (TcxDBTreeListColumn*)cxDBTreeList1->CreateColumn();
ADBColumn->DataBinding->FieldName = "FirstName";

for (int I = 0; I < cxTreeList1->ColumnCount; I++)
  ListBox1->Items->Add(cxTreeList1->Columns[I]->Caption->Text);

delete cxTreeList1->Columns[0];
cxTreeList1->DeleteAllColumns();
```

***

Data-aware: `DataController.CreateAllItems` creates one bound column per field of the connected data source.

## In-Place Editors and Read-Only Columns

Assign any ExpressEditors editor to a column through `PropertiesClass`, then configure `Properties` (cast to the editor's properties class). Alternatively, assign a `TcxEditRepository` item to `RepositoryItem` (shared settings; `PropertiesClass`/`Properties` are then ignored). Add the editor's unit to `uses`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxSpinEdit;
// ...
tlcolBudget.PropertiesClass := TcxSpinEditProperties;
TcxSpinEditProperties(tlcolBudget.Properties).MaxValue := 1000000;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxSpinEdit.hpp"
// ...
tlcolBudget->PropertiesClass = __classid(TcxSpinEditProperties);
static_cast<TcxSpinEditProperties*>(tlcolBudget->Properties)->MaxValue = 1000000;
```

***

Common editor properties classes and units: `TcxTextEditProperties` — `cxTextEdit`, `TcxSpinEditProperties` — `cxSpinEdit`, `TcxCurrencyEditProperties` — `cxCurrencyEdit`, `TcxCalcEditProperties` — `cxCalc`, `TcxCheckBoxProperties` — `cxCheckBox`, `TcxComboBoxProperties` — `cxDropDownEdit`, `TcxImageComboBoxProperties` — `cxImageComboBox`, `TcxDateEditProperties` — `cxCalendar`, `TcxButtonEditProperties` — `cxButtonEdit`, `TcxMemoProperties` — `cxMemo`, `TcxImageProperties` — `cxImage`, `TcxLookupComboBoxProperties` — `cxDBLookupComboBox`. Other editors' settings: MCP.

| To prevent | Set |
|---|---|
| Editing in the whole control | `OptionsData.Editing := False` |
| Editing in one column | `Column.Options.Editing := False` |
| Focusing a column's cells | `Column.Options.Focusing := False` |
| Cell-level focus (whole-node focus instead) | `OptionsSelection.CellSelect := False` |
| Editing some nodes/cells only | `OnEditing(Sender: TcxCustomTreeList; AColumn: TcxTreeListColumn; var Allow: Boolean)` — check `Sender.FocusedNode` (C++: `bool &Allow`) |

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTreeList1Editing(Sender: TcxCustomTreeList;
  AColumn: TcxTreeListColumn; var Allow: Boolean);
begin
  Allow := Allow and (Sender.FocusedNode <> nil) and (Sender.FocusedNode.Level > 0);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTreeList1Editing(TcxCustomTreeList *Sender,
  TcxTreeListColumn *AColumn, bool &Allow)
{
  Allow = Allow && Sender->FocusedNode && Sender->FocusedNode->Level > 0;
}
```

***

## Calculated (Expression) Columns

A column whose `DataBinding.Expression` is set shows a value computed per node from other columns (works in
all three controls; set `DataBinding.ValueType` to the result type). Columns are referenced by caption in
square brackets; the syntax is the ExpressSpreadSheet formula syntax (`+ - * / %`, comparisons `= <> < >`,
`""` strings, functions such as `IF`). Calculated columns are read-only, sortable, filterable, and summable.
In the `.dfm` the IDE writes the expression with a leading `#1` (invariant-format flag) — write it the same way
(verified):

```dfm
    object cxTreeList1Total: TcxTreeListColumn
      PropertiesClassName = 'TcxCurrencyEditProperties'
      Properties.ValidationOptions = [evoShowErrorIcon, evoAllowLoseFocus]
      Caption.Text = 'Total'
      DataBinding.Expression = #1'[Unit Price]*[Quantity]'
      DataBinding.ValueType = 'Currency'
      Position.ColIndex = 2
      Position.RowIndex = 0
      Position.BandIndex = 0
      OnValidateDrawValue = cxTreeList1TotalValidateDrawValue
    end
```

In code: `cxTreeList1Total.DataBinding.Expression := '[Unit Price]*[Quantity]';` (no `#1`). Read a result with
`Column.Values[ANode]` (or `ANode.Values[Column.ItemIndex]`). Related members:

| Member | Description |
|---|---|
| `Column.ShowExpressionEditor` | Opens the end-user Expression Editor for the column |
| `Column.VisibleForExpressionEditor` | `TdxDefaultBoolean`; `bTrue` lists a hidden column (`Visible = False`) in the editor's field list |
| `Node.ErrorCodes[Column.ItemIndex]` | `0` = OK, `> 0` = formula error code (unit `dxSpreadSheetTypes`: `TdxSpreadSheetFormulaErrorCode`) |
| `Column.OnValidateDrawValue(Sender: TcxTreeListColumn; ANode: TcxTreeListNode; const AValue: Variant; AData: TcxEditValidateInfo)` | Show an error/warning icon in a cell: set `AData.ErrorType` (`eetError`, `eetWarning`, `eetInfo`; unit `cxEdit`) and `AData.ErrorText`; needs `Properties.ValidationOptions` with `evoShowErrorIcon` |

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTreeList1TotalValidateDrawValue(Sender: TcxTreeListColumn;
  ANode: TcxTreeListNode; const AValue: Variant; AData: TcxEditValidateInfo);
begin
  if ANode.ErrorCodes[Sender.ItemIndex] > 0 then
  begin
    AData.ErrorType := eetError;
    AData.ErrorText := 'Formula error';
  end
  else if not VarIsNull(AValue) and (AValue > 1000) then
  begin
    AData.ErrorType := eetWarning;
    AData.ErrorText := 'Large order';
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTreeList1TotalValidateDrawValue(TcxTreeListColumn *Sender,
  TcxTreeListNode *ANode, const Variant &AValue, TcxEditValidateInfo *AData)
{
  if (ANode->ErrorCodes[Sender->ItemIndex] > 0) {
    AData->ErrorType = eetError;
    AData->ErrorText = "Formula error";
  }
  else if (!VarIsNull(AValue) && double(AValue) > 1000) {
    AData->ErrorType = eetWarning;
    AData->ErrorText = "Large order";
  }
}
```

***

The same validation event works on ordinary columns (for example, flag overdue dates); errors also feed the
scrollbar's error annotations ([customization-and-visual-elements.md](customization-and-visual-elements.md#scrollbar-annotations)).

## Lookup Columns

A lookup column displays/edits values from a lookup dataset with the `TcxLookupComboBox` editor. Either bind `DataBinding.FieldName` to a persistent **lookup field** of the dataset, or configure the editor:

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxDBLookupComboBox;

TreeListUSERID.PropertiesClass := TcxLookupComboBoxProperties;
with TcxLookupComboBoxProperties(TreeListUSERID.Properties) do
begin
  ListSource := dsUsers;        // lookup TDataSource
  ListFieldNames := 'FULLNAME'; // displayed field(s)
  KeyFieldNames := 'ID';        // lookup key matching the bound field
end;
TreeListUSERID.DataBinding.FieldName := 'USERID';
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxDBLookupComboBox.hpp"

TreeListUSERID->PropertiesClass = __classid(TcxLookupComboBoxProperties);
TcxLookupComboBoxProperties *AProps = (TcxLookupComboBoxProperties*)TreeListUSERID->Properties;
AProps->ListSource = dsUsers;
AProps->ListFieldNames = "FULLNAME";
AProps->KeyFieldNames = "ID";
TreeListUSERID->DataBinding->FieldName = "USERID";
```

***

## Bands

Show band headers with `OptionsView.Bands := True`. Runtime-created tree list with two bands:

# [Delphi](#tab/tabid-delphi)
```delphi
var
  ATreeList: TcxTreeList;
begin
  ATreeList := TcxTreeList.Create(Self);
  ATreeList.Parent := Self;
  ATreeList.Align := alClient;
  ATreeList.OptionsView.Bands := True;
  ATreeList.OptionsView.BandLineHeight := 34;  // two-line band captions
  ATreeList.Bands.Add;
  ATreeList.Bands.Add;
  ATreeList.Bands[0].Caption.Text := 'Info';
  ATreeList.Bands[1].Caption.Text := 'Phones';
  ATreeList.CreateColumn(ATreeList.Bands[0]).Caption.Text := 'Department';
  ATreeList.CreateColumn(ATreeList.Bands[0]).Caption.Text := 'Budget';
  ATreeList.CreateColumn(ATreeList.Bands[1]).Caption.Text := 'Phone';
  ATreeList.OptionsView.ColumnAutoWidth := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxTreeList *ATreeList = new TcxTreeList(this);
ATreeList->Parent = this;
ATreeList->Align = alClient;
ATreeList->OptionsView->Bands = true;
ATreeList->OptionsView->BandLineHeight = 34;
ATreeList->Bands->Add();
ATreeList->Bands->Add();
ATreeList->Bands->Items[0]->Caption->Text = "Info";
ATreeList->Bands->Items[1]->Caption->Text = "Phones";
ATreeList->CreateColumn(ATreeList->Bands->Items[0])->Caption->Text = "Department";
ATreeList->CreateColumn(ATreeList->Bands->Items[0])->Caption->Text = "Budget";
ATreeList->CreateColumn(ATreeList->Bands->Items[1])->Caption->Text = "Phone";
ATreeList->OptionsView->ColumnAutoWidth = true;
```

***

- Move a column to another band: `Column.Position.BandIndex := 1` (`.dfm`: `Position.BandIndex = 1`).
- Reset a band: `Band.RestoreDefaults` (default settings) / `Band.RestoreWidths` (default width).
- Band caption glyph: `Caption.Glyph`, `Caption.GlyphAlignHorz`/`GlyphAlignVert`.
- **Fixed bands**: `Band.FixedKind := tlbfLeft` / `tlbfRight` (default `tlbfNone`) excludes the band from horizontal scrolling; no effect when `OptionsView.ColumnAutoWidth = True`.
- Expand buttons and tree lines sit in the leftmost band; move them with `Band.Expandable` (`TcxTreeListBandExpandable`: `tlbeDefault`, `tlbeExpandable`, `tlbeNotExpandable`) — set `tlbeExpandable` on one band, `tlbeDefault` on the rest.
- Delete a band: `Bands.Delete(I)` (move its columns first with `Position.BandIndex`). `Band.ID` is stable; `Band.Index` changes with reordering.

### Nested Bands and Multi-Row Columns

A band becomes a child band through its own `Position.BandIndex` (index of the parent band item; `-1` = top
level) and `Position.ColIndex` (order among siblings). Columns go into the innermost bands. Inside one band,
columns can be stacked: `Position.RowIndex` selects the row, `Position.ColIndex` the order in that row, and
`Position.LineCount` makes a column span several text lines. In the `.dfm` (verified):

```dfm
    Bands = <
      item
        Caption.Text = 'Product'
        Expandable = tlbeExpandable
      end
      item
        Caption.Text = 'Order'
      end
      item
        Caption.Text = 'Amounts'
        Position.BandIndex = 1
        Position.ColIndex = 0
      end>
    OptionsView.Bands = True
    object cxTreeList1Name: TcxTreeListColumn
      Caption.Text = 'Name'
      Position.ColIndex = 0
      Position.RowIndex = 0
      Position.BandIndex = 0
    end
    object cxTreeList1Notes: TcxTreeListColumn
      Caption.Text = 'Notes'
      Position.ColIndex = 0
      Position.RowIndex = 1
      Position.LineCount = 2
      Position.BandIndex = 0
    end
    object cxTreeList1Price: TcxTreeListColumn
      Caption.Text = 'Unit Price'
      Position.ColIndex = 0
      Position.RowIndex = 0
      Position.BandIndex = 2
    end
```

Here band 2 (`Amounts`) is nested in band 1 (`Order`), and `Notes` sits under `Name` in a second, two-line row.
In code: `cxTreeList1.Bands[2].Position.BandIndex := 1;` and `Column.Position.RowIndex := 1;`. Flatten nested
bands with `Bands[I].Position.BandIndex := -1`. End users may nest bands by dragging when
`OptionsCustomizing.NestedBands = True` (default).

## End-User Layout Customization

`OptionsCustomizing` (control-wide) and `Column.Options` / `Band.Options` (per item):

| Property | Default | Allows end-users to |
|---|---|---|
| `BandMoving` / `ColumnMoving` | `True` | Drag bands/columns to new positions (per item: `Options.Moving`) |
| `BandHiding` / `ColumnHiding` | `False` | Hide by dropping the header outside the header panel |
| `BandCustomizing` / `ColumnCustomizing` | `True` | Use the customization form (per item: `Options.Customizing`) |
| `BandHorzSizing` / `BandVertSizing`, `ColumnHorzSizing` / `ColumnVertSizing` | `True` | Resize (per item: `Options.Sizing` / `VertSizing`) |
| `NestedBands` / `StackedColumns` | `True` | Nest bands / stack columns in rows |
| `RowSizing` / `NodeSizing` | `False` | Resize all nodes / an individual node |
| `BandsQuickCustomization` / `ColumnsQuickCustomization` | `False` | Show a dropdown that toggles band/column visibility |

Best fit in code: `Column.ApplyBestFit`, `Band.ApplyBestFit`, `TreeList.ApplyBestFit`. Events: `OnColumnPosChanged`, `OnBandPosChanged`, `OnColumnSizeChanged`. Customization form: [customization-and-visual-elements.md](customization-and-visual-elements.md#customization-form).
