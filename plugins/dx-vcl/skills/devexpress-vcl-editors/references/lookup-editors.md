# Lookup Editors — DevExpress ExpressEditors (VCL)

Data-driven lookup combo boxes: `TcxLookupComboBox`, `TcxDBLookupComboBox` (incl. dataset lookup fields), and `TcxExtLookupComboBox`.

## When You Need This

- `TcxLookupComboBox`/`TcxDBLookupComboBox`, `TcxExtLookupComboBox`

## TcxLookupComboBox (unit `cxDBLookupComboBox`)

Combo box populated from a data source; `EditValue` matches the key field value.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | Value of the selected record's key field |
| `Properties.ListSource` | `TcxLookupComboBoxProperties` | Data source feeding the list |
| `Properties.KeyFieldNames` | `TcxCustomDBLookupEditProperties` (unit `cxDBLookupEdit`) | Key field(s) matched against `EditValue` |
| `Properties.ListFieldNames` | `TcxCustomDBLookupEditProperties` (unit `cxDBLookupEdit`) | Semicolon-separated dataset field(s) shown as drop-down columns; adding a name here also adds a column to `Properties.ListColumns` |
| `Properties.ListFieldIndex` | `TcxCustomDBLookupEditProperties` (unit `cxDBLookupEdit`) | Index into `ListFieldNames`; identifies the field shown in the edit box (default `0`) |
| `Properties.ListColumns` | `TcxLookupComboBoxProperties` | Columns shown in the drop-down (populated automatically from `ListFieldNames`; edit directly for per-column `Caption`/`Width`/`RepositoryItem`) |
| `Properties.DropDownAutoSize` | `TcxCustomLookupEditProperties` (unit `cxLookupEdit`) | Resize the drop-down width to fit its columns |
| `Properties.IncrementalFiltering` | `TcxCustomLookupEditProperties` (unit `cxLookupEdit`) | Filter the drop-down list as the user types (default `True`) |
| `Properties.ListOptions` | `TcxLookupComboBoxProperties` | Drop-down list options: `ShowHeader` (default `True`), `GridLines` (`glBoth` default, `glNone`, `glVertical`, `glHorizontal`), `ColumnSorting` |
| `Properties.DropDownRows` / `DropDownSizeable` | drop-down properties | Visible rows / resizable drop-down |
| `Properties.IncrementalFilteringOptions` | `[ifoHighlightSearchText, ifoUseContainsOperator]` | Highlight the typed text / match it anywhere in the value |

In the `.dfm` (verified), `ListColumns` is a collection with a `FieldName` (and optional `Caption`, `Width`) per
column — it replaces `ListFieldNames`:

```dfm
object cxLookupComboBox1: TcxLookupComboBox
  Left = 16
  Top = 16
  Properties.DropDownAutoSize = True
  Properties.KeyFieldNames = 'ID'
  Properties.ListColumns = <
    item
      Caption = 'Full Name'
      FieldName = 'FullName'
    end
    item
      Caption = 'Department'
      FieldName = 'Department_Name'
    end>
  Properties.ListOptions.ShowHeader = False
  Properties.ListSource = dsEmployees
  TabOrder = 0
  Width = 250
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxDBLookupComboBox;
FLookup := TcxLookupComboBox.Create(Self);
FLookup.Parent := Self;
FLookup.Properties.ListSource := DataSource1;        // a TDataSource on the form
FLookup.Properties.ListFieldNames := 'Company;Addr1'; // columns shown in the drop-down and edit box
FLookup.Properties.KeyFieldNames := 'CustNo';         // field mapped to EditValue
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxDBLookupComboBox.hpp"
#pragma link "cxDBLookupComboBox"
FLookup = new TcxLookupComboBox(this);
FLookup->Parent = this;
FLookup->Properties->ListSource = DataSource1;        // a TDataSource on the form
FLookup->Properties->ListFieldNames = "Company;Addr1"; // columns shown in the drop-down and edit box
FLookup->Properties->KeyFieldNames = "CustNo";         // field mapped to EditValue
```
***

For the data-aware `TcxDBLookupComboBox`, set up the drop-down list exactly as above, then additionally
bind the editor itself to the field being edited via `DataBinding.DataSource`/`DataBinding.DataField`
(that field must contain the same values as `Properties.KeyFieldNames`, though the field names may differ):

# [Delphi](#tab/tabid-delphi)
```delphi
cxDBLookupComboBox1.DataBinding.DataSource := DataSource2; // the dataset being edited
cxDBLookupComboBox1.DataBinding.DataField := 'CustNo';
```
# [C++](#tab/tabid-cpp)
```cpp
cxDBLookupComboBox1->DataBinding->DataSource = DataSource2; // the dataset being edited
cxDBLookupComboBox1->DataBinding->DataField = "CustNo";
```
***

**Dataset lookup field alternative**: if the edited dataset has a `TField` lookup field (`FieldKind = fkLookup` with
`LookupDataSet`, `KeyFields`, `LookupKeyFields`, and `LookupResultField` set), bind `DataBinding.DataSource`/`DataField` to that lookup
field and leave `Properties.ListSource` empty — `ListFieldNames`/`KeyFieldNames` are taken from the field definition.

> **Lookup warning**: see [in-place-editor-catalog.md](in-place-editor-catalog.md#repository-items-shared-settings) — do not share one repository item between lookup editors.

---

## TcxExtLookupComboBox (unit `cxDBExtLookupComboBox`)

Shows a Data Grid (banded) table View in its drop-down instead of `TcxLookupComboBox`'s plain lookup list. It
depends on the Data Grid engine, so its API reference is filed under ExpressQuantumGrid (same unit/class names).

| Member | On | Description |
|---|---|---|
| `Properties.View` | `TcxExtLookupComboBoxProperties` | The data-aware Data Grid Table or Banded Table View shown in the drop-down; determines visible columns, grouping, etc. |
| `Properties.ListFieldItem` | `TcxExtLookupComboBoxProperties` | The view column shown in the edit box and used for incremental search/filtering |
| `Properties.KeyFieldNames` | `TcxCustomDBLookupEditProperties` (unit `cxDBLookupEdit`) | Key field(s) matched against `EditValue` (same property as `TcxLookupComboBox`) |
| `Properties.FocusPopup` | `TcxExtLookupComboBoxProperties` | `True`: focus moves into the drop-down view, which allows editing/filtering there (`IncrementalFiltering` is turned off); `False` (default): focus stays in the edit box, no editing/filtering in the view, Up/Down still navigate records |

The View lives in a Data Grid that is never shown: either a hidden `TcxGrid` (`Visible = False`) on the form or,
better, a `TcxGridViewRepository` (non-visual, unit `cxGrid`) that holds the View. The View, its columns, and the
repository are Data Grid objects; for their setup, see the Data Grid skill. The editor side in the `.dfm` (verified):

```dfm
object cxExtLookupComboBox1: TcxExtLookupComboBox
  Left = 16
  Top = 16
  Properties.DropDownAutoSize = True
  Properties.DropDownSizeable = True
  Properties.View = GridViewRepositoryDBTableView
  Properties.KeyFieldNames = 'ID'
  Properties.ListFieldItem = GridViewRepositoryDBTableViewLASTNAME
  TabOrder = 0
  Width = 250
end
```

Keep the IDE order (`Properties.View` before `KeyFieldNames` and `ListFieldItem`). Both `Properties.View` and
`ListFieldItem` name components of the grid/repository block, which must be in the same `.dfm`.

Assign the drop-down `View` (a Data Grid Table/Banded Table View), then set `KeyFieldNames`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxDBExtLookupComboBox;
// Properties.View is normally declared in the .dfm (a Data Grid View).
cxExtLookupComboBox1.Properties.KeyFieldNames := 'CustNo';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxDBExtLookupComboBox.hpp"
#pragma link "cxDBExtLookupComboBox"
// Properties->View is normally declared in the .dfm (a Data Grid View).
cxExtLookupComboBox1->Properties->KeyFieldNames = "CustNo";
```
***

## Troubleshooting

- **Lookup shows blanks**: assign `Properties.ListSource`, `Properties.KeyFieldNames`, and `Properties.ListFieldNames` (it creates the `ListColumns`; verified `'Company;City'` → 2 columns), and open the list dataset.
