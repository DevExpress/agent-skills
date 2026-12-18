# Unbound Mode

The default mode for non-DB container views: no `TDataSet`, no custom data source. The
`TcxDataController` (unit `cxData`) stores the values itself. Set `RecordCount`, then read/write
`Values[RecordIndex, ItemIndex]`, where `ItemIndex` is the column's `Index`. Give each column a
`DataBinding.ValueTypeClass` ([value-types.md](value-types.md)) so values sort, filter, and edit
with the right type.

## When You Need This

- Fill `RecordCount`/`Values`
- `SaveToStream`/`LoadFromStream`

## Populate

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxCustomData;

procedure TForm1.FillGrid;
var
  I: Integer;
begin
  with tvOrders.DataController do
  begin
    BeginUpdate;
    try
      RecordCount := 3;
      for I := 0 to RecordCount - 1 do
      begin
        Values[I, tvOrdersDescription.Index] := Format('Item %d', [I]);
        Values[I, tvOrdersOnHand.Index] := I * 10;
      end;
    finally
      EndUpdate;
    end;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxCustomData.hpp"

void __fastcall TForm1::FillGrid()
{
  TcxCustomDataController *dc = tvOrders->DataController;
  dc->BeginUpdate();
  try {
    dc->RecordCount = 3;
    for (int i = 0; i < dc->RecordCount; i++) {
      dc->Values[i][tvOrdersDescription->Index] = Format("Item %d", ARRAYOFCONST((i)));
      dc->Values[i][tvOrdersOnHand->Index] = i * 10;
    }
  } __finally {
    dc->EndUpdate();
  }
}
```

***

## Save and Restore Data

`SaveToStream`/`LoadFromStream` persist the records of an unbound data controller.

# [Delphi](#tab/tabid-delphi)
```delphi
AStream := TFileStream.Create('data.bin', fmCreate); // fmOpenRead to load
try
  tvPlanets.DataController.SaveToStream(AStream);    // or LoadFromStream(AStream)
finally
  AStream.Free;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TStream *AStream = new TFileStream("data.bin", fmCreate); // fmOpenRead to load
try {
  tvPlanets->DataController->SaveToStream(AStream);       // or LoadFromStream(AStream)
} __finally {
  delete AStream;
}
```

***

## Troubleshooting

- **Range error writing `Values`**: increase `RecordCount` before writing a new record index.
- **Many repaints / slow fill**: wrap writes in `BeginUpdate`/`EndUpdate`.
- **Data lives in your own structure**: use [provider-mode.md](provider-mode.md) instead of copying it into `Values`.
- **Numbers sort like text ("9.5" above "105")**: the column has the default string value type. Set a numeric
  `ValueType`/`ValueTypeClass` and the sort order as in [value-types.md](value-types.md) (`soDescending` is in unit `dxCore`).
