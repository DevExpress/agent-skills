# Provider Mode (Custom Data Sources)

Provider mode displays data from any non-`TDataSet` structure (array, `TList`, object graph). Derive
from `TcxCustomDataSource` (unit `cxCustomData`) and assign an instance to the container's
`DataController.CustomDataSource`. Complete unit (`TPriceList`, all read overrides,
`GenerateColumns`, form code): [examples/quickstart.pas](../examples/quickstart.pas) /
[examples/quickstart.cpp](../examples/quickstart.cpp).

## When You Need This

- A `TcxCustomDataSource` descendant: exact override signatures, handles, editing, native compare, matching columns

## Handles

- **Item handle** identifies a column regardless of column order. Default `GetItemHandle` returns
  the item index (the item's `Index`, not `VisibleIndex`) — wrong once items are re-indexed or removed. Override it to return the column's
  `DataBinding` and store a unique ID in `DataBinding.Data` when creating each column.
- **Record handle** identifies a record regardless of sort order. The data controller calls
  `GetRecordHandle` for each record before first reading data; default returns the record index.
  Override to return, for example, a pointer to your object.
- Handles are passed to `GetValue`, `SetValue`, `GetDisplayText`, and `GetInfoForCompare`.
- The data controller does not own the data source — free it yourself (e.g., in `FormDestroy`)
  before the data it reads; freeing it detaches it from the control.

## Overridable Members

`TcxDataRecordHandle`/`TcxDataItemHandle` are opaque pointers (`void*` in C++).

| Delphi declaration (all `override;`) | C++ declaration | Purpose |
|---|---|---|
| `function GetRecordCount: Integer;` | `int __fastcall GetRecordCount();` | Record count (required) |
| `function GetValue(ARecordHandle: TcxDataRecordHandle; AItemHandle: TcxDataItemHandle): Variant;` | `Variant __fastcall GetValue(void *ARecordHandle, void *AItemHandle);` | Read a cell (required) |
| `procedure SetValue(ARecordHandle: TcxDataRecordHandle; AItemHandle: TcxDataItemHandle; const AValue: Variant);` | `void __fastcall SetValue(void *ARecordHandle, void *AItemHandle, const Variant &AValue);` | Write a cell (editing) |
| `function GetItemHandle(AItemIndex: Integer): TcxDataItemHandle;` | `void* __fastcall GetItemHandle(int AItemIndex);` | Column identity |
| `function GetRecordHandle(ARecordIndex: Integer): TcxDataRecordHandle;` | `void* __fastcall GetRecordHandle(int ARecordIndex);` | Record identity |
| `function GetDisplayText(ARecordHandle: TcxDataRecordHandle; AItemHandle: TcxDataItemHandle): string;` | `String __fastcall GetDisplayText(void *ARecordHandle, void *AItemHandle);` | Custom display text |
| `function AppendRecord: TcxDataRecordHandle;` | `void* __fastcall AppendRecord();` | User appends a record |
| `function InsertRecord(ARecordHandle: TcxDataRecordHandle): TcxDataRecordHandle;` | `void* __fastcall InsertRecord(void *ARecordHandle);` | User inserts a record |
| `procedure DeleteRecord(ARecordHandle: TcxDataRecordHandle);` | `void __fastcall DeleteRecord(void *ARecordHandle);` | User deletes a record |
| `function GetInfoForCompare(ARecordHandle: TcxDataRecordHandle; AItemHandle: TcxDataItemHandle; var PValueBuffer: PAnsiChar): Boolean;` | `bool __fastcall GetInfoForCompare(void *ARecordHandle, void *AItemHandle, char* &PValueBuffer);` | Pointer to the raw field value for fast sorting; return `True` when set |
| `function IsNativeCompare: Boolean;` | `bool __fastcall IsNativeCompare();` | Return `True` when `GetInfoForCompare` is implemented |

Call `DataChanged` whenever the underlying data changes outside the control
(and inside `AppendRecord`/`InsertRecord`/`DeleteRecord`). The comparison type in
`GetInfoForCompare` comes from the column's `DataBinding.ValueTypeClass`.

## Columns for a Provider-Mode Grid View

Each column needs a value type ([value-types.md](value-types.md)) and a unique `DataBinding.Data`
the data source reads back (grid consumer units: `cxGridCustomTableView`, `cxGridTableView`).

# [Delphi](#tab/tabid-delphi)
```delphi
const
  DescriptionID = 0; OnHandID = 1; PriceID = 2;
// ...
with AGridTableView.CreateColumn as TcxGridColumn do
begin
  Caption := 'Description';
  DataBinding.ValueTypeClass := TcxStringValueType; // unit cxDataStorage
  DataBinding.Data := Pointer(DescriptionID);
end;
// repeat for OnHand (TcxIntegerValueType) and Price (TcxCurrencyValueType)
```

# [C++](#tab/tabid-cpp)
```cpp
static const int DescriptionID = 0, OnHandID = 1, PriceID = 2;
// ...
TcxGridColumn *AColumn = AGridTableView->CreateColumn();
AColumn->Caption = "Description";
AColumn->DataBinding->ValueTypeClass = __classid(TcxStringValueType); // cxDataStorage.hpp
AColumn->DataBinding->Data = (TObject*)(NativeInt)DescriptionID;
// repeat for OnHand (TcxIntegerValueType) and Price (TcxCurrencyValueType)
```

***

`GetItemHandle` then returns `TcxCustomGridTableItem(DataController.GetItem(AItemIndex)).DataBinding`,
and `GetValue` casts `AItemHandle` to `TcxGridItemDataBinding` and switches on
`Integer(ADataBinding.Data)` — full bodies in the example units.

## Writing Values

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TUserDataSource.SetValue(ARecordHandle: TcxDataRecordHandle;
  AItemHandle: TcxDataItemHandle; const AValue: Variant);
begin
  with PListEntry(FPriceList.Records[Integer(ARecordHandle)])^ do
    case Integer(TcxGridItemDataBinding(AItemHandle).Data) of
      DescriptionID: Description := AValue;
      OnHandID: OnHand := AValue;
      PriceID: Price := AValue;
    end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TUserDataSource::SetValue(void *ARecordHandle, void *AItemHandle,
  const Variant &AValue)
{
  PListEntry AEntry = (PListEntry)(*FPriceList->Records)[(int)(NativeInt)ARecordHandle];
  switch ((int)(NativeInt)((TcxGridItemDataBinding*)AItemHandle)->Data)
  {
    case DescriptionID: AEntry->Description = AValue; break;
    case OnHandID:      AEntry->OnHand = AValue;      break;
    case PriceID:       AEntry->Price = AValue;       break;
  }
}
```

***

## Appending and Inserting Records

Example over a `TStringList` (`FStringList`): return the new item's index as the record handle and
call `DataChanged`.

# [Delphi](#tab/tabid-delphi)
```delphi
function TUserDataSource.AppendRecord: TcxDataRecordHandle;
begin
  Result := TcxDataRecordHandle(FStringList.Add(''));
  DataChanged;
end;

function TUserDataSource.InsertRecord(ARecordHandle: TcxDataRecordHandle): TcxDataRecordHandle;
begin
  FStringList.Insert(Integer(ARecordHandle), '');
  Result := ARecordHandle;
  DataChanged;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void* __fastcall TUserDataSource::AppendRecord()
{
  int AIndex = FStringList->Add("");
  DataChanged();
  return (void*)(NativeInt)AIndex;
}

void* __fastcall TUserDataSource::InsertRecord(void *ARecordHandle)
{
  FStringList->Insert((int)(NativeInt)ARecordHandle, "");
  DataChanged();
  return ARecordHandle;
}
```

***

## Troubleshooting

- **No data**: a C++ declaration differs from the table above, so the virtual method is silently not overridden (in Delphi a mismatched `override` is compile error E2037); or `DataChanged` was not called after loading.
- **Wrong values after column re-indexing**: `GetItemHandle` still returns the item index.
- **Slow sorting/filtering**: implement `GetInfoForCompare` + `IsNativeCompare`.
