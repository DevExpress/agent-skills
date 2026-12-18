# Data Binding, Navigator & Calculated Rows — DevExpress ExpressVerticalGrid (VCL)

| Mode | Control | Data source | Row classes |
|---|---|---|---|
| Bound | `TcxDBVerticalGrid` (`cxDBVGrid`) | `TDataSet` via `TDataSource`; managed by `TcxDBVerticalGridDataController` | `TcxDBEditorRow`, `TcxDBMultiEditorRow` (`DataBinding.FieldName`) |
| Provider | `TcxVirtualVerticalGrid` (`cxVGrid`) | `TcxCustomDataSource` descendant (`cxCustomData`) | `TcxEditorRow`, `TcxMultiEditorRow` (`DataBinding.ValueTypeClass`, unit `cxDataStorage`) |
| Unbound | `TcxVerticalGrid` | Values stored in rows (`Properties.Value`) | `TcxEditorRow`, `TcxMultiEditorRow` |

## When You Need This

- Bind `TcxDBVerticalGrid` (`CreateAllItems`, `FieldName`), Grid Mode
- A `TcxCustomDataSource` for `TcxVirtualVerticalGrid`
- Navigators
- Calculated rows (`DataBinding.Expression`)

## Bound Mode

In the `.dfm`: a dataset (for example `TADOTable`) with its connection and `Active = True`, a `TDataSource`
with `DataSet` set, and a `TcxDBVerticalGrid` with `DataController.DataSource` plus one `TcxDBEditorRow` per
field (`Properties.DataBinding.FieldName`) — see [design-time-dfm.md](design-time-dfm.md).

Runtime — all fields, or one row per field:

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxVGrid, cxDBVGrid, Data.DB;

// One TcxDBEditorRow per dataset field
cxDBVerticalGrid1.DataController.CreateAllItems;

// Or a single bound row
with cxDBVerticalGrid1.Add(TcxDBEditorRow) as TcxDBEditorRow do
begin
  Name := 'rowID';
  Properties.DataBinding.FieldName := 'ID';
  Properties.Caption := 'ID';
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxVGrid.hpp"
#include "cxDBVGrid.hpp"

// One TcxDBEditorRow per dataset field
cxDBVerticalGrid1->DataController->CreateAllItems();

// Or a single bound row
TcxDBEditorRow *ARow = static_cast<TcxDBEditorRow*>(cxDBVerticalGrid1->Add(__classid(TcxDBEditorRow)));
ARow->Name = "rowID";
ARow->Properties->DataBinding->FieldName = "ID";
ARow->Properties->Caption = "ID";
```

***

Rows get default editors by field type; assign specific ones as described in [inplace-editors.md](inplace-editors.md).

| `DataController` property | Default | Description |
|---|---|---|
| `GridMode` | `False` | Load only a buffer of records instead of the whole dataset (large datasets) |
| `GridModeBufferCount` | `0` (default buffer size) | Records per buffer in Grid Mode. Export procedures export only buffered records |

## Provider Mode

Derive from `TcxCustomDataSource` and override `GetRecordCount`, `GetValue`, and `SetValue`. The item
handle maps to a row through `GetDefaultItemID` — item IDs follow the order in which rows were created
(0, 1, 2, ...). `TCustomerList`/`TCustomer` stand for your own storage classes.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.Classes, System.Variants, cxCustomData;

type
  TCustomerDataSource = class(TcxCustomDataSource)
  private
    FCustomers: TCustomerList;
  protected
    function GetRecordCount: Integer; override;
    function GetValue(ARecordHandle: TcxDataRecordHandle;
      AItemHandle: TcxDataItemHandle): Variant; override;
    procedure SetValue(ARecordHandle: TcxDataRecordHandle;
      AItemHandle: TcxDataItemHandle; const AValue: Variant); override;
  public
    constructor Create(ACustomers: TCustomerList);
  end;

constructor TCustomerDataSource.Create(ACustomers: TCustomerList);
begin
  inherited Create;
  FCustomers := ACustomers;
end;

function TCustomerDataSource.GetRecordCount: Integer;
begin
  Result := FCustomers.Count;
end;

function TCustomerDataSource.GetValue(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle): Variant;
var
  ACustomer: TCustomer;
begin
  ACustomer := FCustomers[Integer(ARecordHandle)];
  case GetDefaultItemID(Integer(AItemHandle)) of
    0: Result := ACustomer.ID;
    1: Result := ACustomer.Name;
  end;
end;

procedure TCustomerDataSource.SetValue(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle; const AValue: Variant);
begin
  if GetDefaultItemID(Integer(AItemHandle)) = 1 then
    FCustomers[Integer(ARecordHandle)].Name := VarToStr(AValue);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxCustomData.hpp"

class TCustomerDataSource : public TcxCustomDataSource
{
private:
  TCustomerList *FCustomers;
protected:
  virtual int __fastcall GetRecordCount();
  virtual Variant __fastcall GetValue(TcxDataRecordHandle ARecordHandle, TcxDataItemHandle AItemHandle);
  virtual void __fastcall SetValue(TcxDataRecordHandle ARecordHandle, TcxDataItemHandle AItemHandle,
    const Variant &AValue);
public:
  __fastcall TCustomerDataSource(TCustomerList *ACustomers) : FCustomers(ACustomers) {}
};

int __fastcall TCustomerDataSource::GetRecordCount() { return FCustomers->Count; }

Variant __fastcall TCustomerDataSource::GetValue(TcxDataRecordHandle ARecordHandle, TcxDataItemHandle AItemHandle)
{
  TCustomer *ACustomer = FCustomers->Customers[(int)(NativeInt)ARecordHandle];
  switch (GetDefaultItemID((int)(NativeInt)AItemHandle))
  {
    case 0: return ACustomer->ID;
    case 1: return ACustomer->Name;
  }
  return Null();
}

void __fastcall TCustomerDataSource::SetValue(TcxDataRecordHandle ARecordHandle, TcxDataItemHandle AItemHandle,
  const Variant &AValue)
{
  if (GetDefaultItemID((int)(NativeInt)AItemHandle) == 1)
    FCustomers->Customers[(int)(NativeInt)ARecordHandle]->Name = VarToStr(AValue);
}
```

***

Create matching rows, assign the data source, and free it yourself (the grid does not own it):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.FormCreate(Sender: TObject);
begin
  cxVirtualVerticalGrid1.ClearRows;
  with cxVirtualVerticalGrid1.Add(TcxEditorRow) as TcxEditorRow do
  begin
    Properties.Caption := 'ID';
    Properties.DataBinding.ValueTypeClass := TcxIntegerValueType;
  end;
  with cxVirtualVerticalGrid1.Add(TcxEditorRow) as TcxEditorRow do
  begin
    Properties.Caption := 'Name';
    Properties.DataBinding.ValueTypeClass := TcxStringValueType;
  end;
  cxVirtualVerticalGrid1.DataController.CustomDataSource := TCustomerDataSource.Create(FCustomers);
  cxVirtualVerticalGrid1.LayoutStyle := lsMultiRecordView;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  cxVirtualVerticalGrid1.DataController.CustomDataSource.Free;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::FormCreate(TObject *Sender)
{
  cxVirtualVerticalGrid1->ClearRows();
  TcxEditorRow *ARow = static_cast<TcxEditorRow*>(cxVirtualVerticalGrid1->Add(__classid(TcxEditorRow)));
  ARow->Properties->Caption = "ID";
  ARow->Properties->DataBinding->ValueTypeClass = __classid(TcxIntegerValueType);
  ARow = static_cast<TcxEditorRow*>(cxVirtualVerticalGrid1->Add(__classid(TcxEditorRow)));
  ARow->Properties->Caption = "Name";
  ARow->Properties->DataBinding->ValueTypeClass = __classid(TcxStringValueType);
  cxVirtualVerticalGrid1->DataController->CustomDataSource = new TCustomerDataSource(FCustomers);
  cxVirtualVerticalGrid1->LayoutStyle = lsMultiRecordView;
}

void __fastcall TForm1::FormDestroy(TObject *Sender)
{
  delete cxVirtualVerticalGrid1->DataController->CustomDataSource;
}
```

***

Multi-threaded data processing: override `IsMultiThreadingSupported` to return `True` in a thread-safe data source.

## Navigator

`TcxVirtualVerticalGrid`/`TcxDBVerticalGrid` only. Lets users move between records, add/delete records, and post/cancel edits.

| Aspect | Member |
|---|---|
| Visibility | `Navigator.Visible := True` |
| Position | `OptionsView.NavigatorOffset` |
| Buttons / info panel | `Navigator.Buttons`, `Navigator.InfoPanel` (`Visible`) |
| Appearance | `Styles.Navigator`, `Styles.NavigatorInfoPanel` |
| Enabled buttons | Depend on the focused record and `OptionsData` (`Editing`, `Appending`, `Inserting`, `Deleting`) |
| Hints | `OptionsBehavior.NavigatorHints`; each button's `Hint` |

**Standalone navigator**: a `TcxNavigator` (unit `cxNavigator`) placed anywhere on the form drives the grid
through `Control` — in the `.dfm`: `Control = cxDBVerticalGrid1` and `Buttons.CustomButtons = <>`
(verified); its buttons and info panel: the DevExpress Documentation MCP. Record-related behavior: `OptionsBehavior.AllowChangeRecord` (default `True`),
`OptionsBehavior.RecordScrollMode` (`rsmDefault`, `rsmByRecord`, `rsmByPixel`), `OptionsData.DeletingConfirmation`.

## Calculated (Expression) Rows

An editor row without a field computes its value from other rows: `Properties.DataBinding.Expression`
(rows referenced by **caption** in brackets, Excel-like functions, argument separators from the system
locale) plus `Properties.DataBinding.ValueType` (`'Currency'`, `'Boolean'`, ...). Works in
`TcxDBVerticalGrid` (a `TcxDBEditorRow` with no `FieldName`) and `TcxVirtualVerticalGrid`. In the `.dfm`
(verified, [design-time-dfm-data-aware.md](design-time-dfm-data-aware.md#data-aware-grid-with-filtering-search-and-calculated-rows-verified)):

```dfm
    object rowTotal: TcxDBEditorRow
      Properties.Caption = 'Total'
      Properties.EditPropertiesClassName = 'TcxCurrencyEditProperties'
      Properties.EditProperties.ValidationOptions = [evoShowErrorIcon, evoAllowLoseFocus]
      Properties.DataBinding.Expression = '[Unit Price] * [Quantity] - [Discount Amount]'
      Properties.DataBinding.ValueType = 'Currency'
      Properties.Options.Editing = False
      Properties.OnValidateDrawValue = rowTotalPropertiesValidateDrawValue
      ID = 4
      ParentID = 0
      Index = 3
      Version = 1
    end
```

The IDE writes the expression in invariant form with a `#1` prefix (`Expression = #1'[Status]=100'`); a
plain quoted string (current-locale syntax) also loads. Rows hidden with `Visible = False` can still be
referenced; `Properties.VisibleForExpressionEditor` (`bTrue`/`bFalse`/`bDefault`) controls whether a row
is offered in the Expression Editor. End users edit an expression in the Expression Editor dialog:
`rowTotal.Properties.ShowExpressionEditor` (C++: `rowTotal->Properties->ShowExpressionEditor()`).

Detect a calculation error (division by zero, bad reference) and show it as an error icon with
`OnValidateDrawValue` and `DataController.ErrorCodes[ARecordIndex, ItemIndex]` (> 0 = error):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.rowTotalPropertiesValidateDrawValue(Sender: TcxCustomEditorRowProperties;
  ARecordIndex: Integer; const AValue: Variant; AData: TcxEditValidateInfo);
begin
  if cxDBVerticalGrid1.DataController.ErrorCodes[ARecordIndex, Sender.ItemIndex] > 0 then
  begin
    AData.ErrorType := eetError;      // unit cxEdit
    AData.ErrorText := 'Cannot calculate the value';
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::rowTotalPropertiesValidateDrawValue(TcxCustomEditorRowProperties *Sender,
  int ARecordIndex, const Variant &AValue, TcxEditValidateInfo *AData)
{
  if (cxDBVerticalGrid1->DataController->ErrorCodes[ARecordIndex][Sender->ItemIndex] > 0)
  {
    AData->ErrorType = eetError;      // cxEdit.hpp
    AData->ErrorText = "Cannot calculate the value";
  }
}
```

***

The error code is a `TdxSpreadSheetFormulaErrorCode`; `dxSpreadSheetErrorCodeToString(TdxSpreadSheetFormulaErrorCode(ACode))`
(units `dxSpreadSheetTypes`, `dxSpreadSheetUtils`) gives Excel-style text (`#DIV/0!`, ...).

## Find Panel, Filtering & Search

Find Panel, row filter popups, Filter Builder/`TcxFilterControl`, filtering in code, incremental search, and
scrollbar annotations: [filtering-and-search.md](filtering-and-search.md).

## Troubleshooting

- **Provider Mode grid is empty**: `DataController.CustomDataSource` not assigned, or `GetRecordCount`/`GetValue` not overridden; create rows before assigning the source.
- **Edits are lost**: check `OptionsData.Editing` and, in Bound Mode, that the dataset is not read-only.
