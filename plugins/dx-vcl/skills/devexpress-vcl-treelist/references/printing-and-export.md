# Printing and Data Export — DevExpress ExpressQuantumTreeList (VCL)

## When You Need This

- Print or preview (ExpressPrinting System)
- Export to XLSX/CSV/TXT/HTML/XML/XLS (`cxTLExportLink`)

## Print Preview and Printing (ExpressPrinting System)

Add a `TdxComponentPrinter` (unit `dxPSCore`) to the form (in the `.dfm` or code) and add `dxPScxTLLnk` to the project — it declares `TcxTreeListReportLink` and `TcxDBTreeListReportLink` (common ancestor `TcxTreeListCustomReportLink`), so `AddLink` picks the right one.

> Older docs name the unit `dxPScxTL5Lnk`; it does not exist in this version — use `dxPScxTLLnk`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxPSCore, dxPScxTLLnk;

var
  AReportLink: TBasedxReportLink;
begin
  AReportLink := dxComponentPrinter1.AddLink(cxTreeList1);
  dxComponentPrinter1.Preview(True, AReportLink);  // modal preview
  // or print directly: AReportLink.Print(False);   // False = no print dialog
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxPSCore.hpp"
#include "dxPScxTLLnk.hpp"
#pragma link "dxPScxTLLnk"

TBasedxReportLink *AReportLink = dxComponentPrinter1->AddLink(cxTreeList1);
dxComponentPrinter1->Preview(true, AReportLink);
// AReportLink->Print(false);
```

***

If `AddLink` returns `nil`/`NULL`, the project is missing `dxPScxTLLnk`. Report-link options (what to print, page setup, custom draw): ExpressPrinting System docs via MCP.

## Data Export (`cxTLExportLink`, built in)

| Format | File procedure | Stream procedure |
|---|---|---|
| XLSX/XLTX | `cxExportTLToXLSX` | `cxExportTLToXLSXStream` |
| XLS/XLT | `cxExportTLToExcel` | `cxExportTLToExcelStream` |
| CSV | `cxExportTLToCSV` | `cxExportTLToCSVStream` |
| TXT | `cxExportTLToText` | `cxExportTLToTextStream` |
| HTML | `cxExportTLToHTML` | `cxExportTLToHTMLStream` |
| XML | `cxExportTLToXML` | — |

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxTLExportLink;

cxExportTLToXLSX('Departments.xlsx', cxDBTreeList1);
cxExportTLToCSV('Departments.csv', cxDBTreeList1, True, True, ';');  // custom separator
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxTLExportLink.hpp"

cxExportTLToXLSX("Departments.xlsx", cxDBTreeList1);
cxExportTLToCSV("Departments.csv", cxDBTreeList1, true, true, L';');
```

***

Signatures (all take `ATreeList: TcxCustomTreeList`):

- `cxExportTLToXLSX(const AFileName: string; ATreeList; AExpand: Boolean = True; ASaveAll: Boolean = True; AUseNativeFormat: Boolean = True; const AFileExt: string = 'xlsx'; AHandler: TObject = nil)` — `cxExportTLToExcel` is identical with `'xls'`.
- `cxExportTLToCSV(const AFileName: string; ATreeList; AExpand = True; ASaveAll = True; const ASeparator: Char = ','; const AFileExt: string = 'csv'; AHandler: TObject = nil; AEncoding: TEncoding = nil)`.
- `cxExportTLToText(const AFileName: string; ATreeList; AExpand = True; ASaveAll = True; const ASeparator: string = ''; const ABeginString: string = ''; const AEndString: string = ''; const AFileExt: string = 'txt'; AHandler: TObject = nil; AEncoding: TEncoding = nil)`.
- `cxExportTLToHTML` / `cxExportTLToXML(const AFileName: string; ATreeList; AExpand = True; ASaveAll = True; const AFileExt: string = 'html'/'xml'; AHandler: TObject = nil)`.
- Stream variants take `AStream: TStream` first and have no `AFileExt`.

| Parameter | Meaning |
|---|---|
| `AExpand` | `True` = include rows inside collapsed nodes, `False` = visible rows only |
| `ASaveAll` | `True` = all nodes, `False` = selected nodes only |
| `AUseNativeFormat` | `True` = convert display text to underlying types (currency, date, numeric), `False` = export display text as strings |
| `AHandler` | Object implementing `IcxExportProgress` and/or `IcxExportBeforeSave` (unit `cxExport`) to track progress / adjust output before saving |

CSV/TXT keep data only; HTML/XML and XLSX/XLS preserve layout, styles, and look & feel.
