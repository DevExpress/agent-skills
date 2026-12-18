# Data Export — DevExpress ExpressVerticalGrid (VCL)

Global procedures in unit `cxExportVGLink`. The first two parameters are always the file name and the
source grid (`TcxCustomVerticalGrid` — any vertical grid control); all others are optional.

| Procedure | Format | Optional parameters (defaults) |
|---|---|---|
| `cxExportVGToXLSX` | Office Open XML | `AExpand = True; AUseNativeFormat = True; ARecordPerBand = 8; AFileExt = 'xlsx'; AHandler = nil` |
| `cxExportVGToExcel` | Excel binary (XLS/XLT) | same as XLSX, `AFileExt = 'xls'` |
| `cxExportVGToCSV` | CSV | `AExpand = True; ASeparator: Char = ','; ARecordPerBand = 8; AFileExt = 'csv'; AHandler = nil; AEncoding: TEncoding = nil` |
| `cxExportVGToText` | Plain text | Overload 1: `AExpand` (required); `ARecordPerBand = 8; AFileExt = 'txt'; AHandler = nil; AEncoding = nil`. Overload 2: `AExpand = True; ASeparator, ABeginString, AEndString: string = ''; ARecordPerBand = 8; ...` |
| `cxExportVGToHTML` | HTML | `AExpand = True; ARecordPerBand = 8; AFileExt = 'html'; AHandler = nil` |
| `cxExportVGToXML` | XML (+ matching `.xsl` file, needed to render in a browser) | `AExpand = True; ARecordPerBand = 8; AFileExt = 'xml'; AHandler = nil` |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxExportVGLink;
// ...
cxExportVGToXLSX('Orders.xlsx', cxDBVerticalGrid1);
cxExportVGToCSV('Orders.csv', cxDBVerticalGrid1, True, ';');
cxExportVGToText('Orders.txt', cxDBVerticalGrid1, True, 8);
cxExportVGToHTML('Orders.html', cxDBVerticalGrid1);
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxExportVGLink.hpp"
// ...
cxExportVGToXLSX("Orders.xlsx", cxDBVerticalGrid1);
cxExportVGToCSV("Orders.csv", cxDBVerticalGrid1, true, L';');
cxExportVGToText("Orders.txt", cxDBVerticalGrid1, true, 8);
cxExportVGToHTML("Orders.html", cxDBVerticalGrid1);
```

***

| Parameter | Meaning |
|---|---|
| `AExpand` | `True` exports rows inside collapsed parents too; `False` — only expanded (visible) rows |
| `AUseNativeFormat` | XLSX/XLS: `True` stores values in native cell formats based on the row editor — `TcxCurrencyEdit` → Currency, `TcxDateEdit` → Date, `TcxTimeEdit` → Time, `TcxSpinEdit` → Number, `TcxMaskEdit`/`TcxCalcEdit` → Currency if the field is currency-formatted, otherwise Number; other editors export display text |
| `ARecordPerBand` | Records per band (data column group) in the output |
| `AHandler` | Object implementing `IcxExportProgress`/`IcxExportBeforeSave` (unit `cxExport`) for progress/pre-save actions |

Format notes: CSV/TXT are lean but lose layout and styles (TXT is more readable); HTML/XML keep the
layout plus `Styles`/look-and-feel and write cell images as separate image files; XLSX/XLS keep layout and styles.

**Limitation**: in Grid Mode (`DataController.GridMode = True`) only the currently buffered records
(`GridModeBufferCount`) are exported.

## When You Need This

- `cxExportVGTo*` procedures and parameters
- Grid Mode limitation

