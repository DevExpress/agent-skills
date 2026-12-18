# Value Types

Unbound- and provider-mode items need a `TcxValueType` descendant (unit `cxDataStorage`) so the data
controller stores, compares, and displays values correctly. Set either
`DataBinding.ValueTypeClass` (class) or `DataBinding.ValueType` (string) — each setter updates the
other. Never use `TcxValueType` itself.

| `ValueType` | `ValueTypeClass` | `TFieldType` | Values | Default in-place editor (unbound) |
|---|---|---|---|---|
| `'String'` | `TcxStringValueType` | `ftString` | Unicode strings | `TcxTextEdit` |
| `'WideString'` | `TcxWideStringValueType` | `ftWideString` | Wide strings | `TcxTextEdit` |
| `'Smallint'` | `TcxSmallintValueType` | `ftSmallint` | 16-bit signed | `TcxTextEdit` |
| `'Integer'` | `TcxIntegerValueType` | `ftInteger` | 32-bit signed | `TcxTextEdit` |
| `'Word'` | `TcxWordValueType` | `ftWord` | 16-bit unsigned | `TcxTextEdit` |
| `'LargeInt'` | `TcxLargeIntValueType` | `ftLargeInt` | 64-bit signed | `TcxTextEdit` |
| `'Boolean'` | `TcxBooleanValueType` | `ftBoolean` | Boolean | `TcxCheckBox` |
| `'Single'` | `TcxSingleValueType` | `ftSingle` | Single float | `TcxTextEdit` |
| `'Float'` | `TcxFloatValueType` | `ftFloat` | Double float | `TcxTextEdit` |
| `'Currency'` | `TcxCurrencyValueType` | `ftCurrency` | Money | `TcxCurrencyEdit` |
| `'FMTBcd'` | `TcxFMTBcdValueType` | `ftFMTBcd` | BCD, converts to Currency losslessly | `TcxCurrencyEdit` |
| `'DateTime'` | `TcxDateTimeValueType` | `ftDateTime` | Date/time | `TcxDateEdit` |
| `'SQLTimeStamp'` | `TcxSQLTimeStampValueType` | `ftTimeStamp` | High-precision date/time (`TSQLTimeStamp`) | `TcxDateEdit` |
| `'Variant'` | `TcxVariantValueType` | `ftVariant` | Any type | `TcxTextEdit` |
| `'BLOB'` | `TcxBLOBValueType` | `ftBlob` | Binary data/files; only with BLOB-capable editors | `TcxTextEdit` |
| `'Object'` | `TcxObjectValueType` | `ftObject` | `TObject` instances; only for custom/inherited components (standard controls cannot interpret them) | `TcxTextEdit` |

Code (grid column example): see "Columns for a Provider-Mode Grid View" in
[provider-mode.md](provider-mode.md#columns-for-a-provider-mode-grid-view). C++: `__classid(TcxCurrencyValueType)`.

**Symptom**: a numeric/date column sorts like text → its `ValueTypeClass` is the default or
`TcxStringValueType`; assign the matching class.

**Sorted unbound/provider column** (for example, highest value first): give the column a numeric value type, then
set its sort order. In the `.dfm`: `DataBinding.ValueType = 'Float'`, `SortIndex = 0`,
`SortOrder = soDescending` on the column block. In code, `soAscending`/`soDescending` (`TdxSortOrder`) come from
unit **`dxCore`**: add it to `uses` (C++: `#include "dxCore.hpp"`), or the code fails with
`E2003 Undeclared identifier: 'soDescending'`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxCore, cxDataStorage; // TdxSortOrder, TcxFloatValueType
// ...
tvPlanetsMass.DataBinding.ValueTypeClass := TcxFloatValueType;
tvPlanetsMass.SortOrder := soDescending;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxCore.hpp"        // TdxSortOrder
#include "cxDataStorage.hpp" // TcxFloatValueType
// ...
tvPlanetsMass->DataBinding->ValueTypeClass = __classid(TcxFloatValueType);
tvPlanetsMass->SortOrder = soDescending;
```

***

## When You Need This

- `ValueTypeClass` for unbound/provider columns, `TFieldType` mapping, default editors

