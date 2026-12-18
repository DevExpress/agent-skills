# Printing & Data Export — DevExpress ExpressPivotGrid (VCL)

## When You Need This

- Export to XLSX/XLS/CSV/TXT/HTML/XML, export progress, printing (`TcxPivotGridReportLink`, verified `.dfm`)

## Export procedures (unit `cxExportPivotGridLink`)

| Procedure | Format | Signature (after `AFileName, APivotGrid`) |
|---|---|---|
| `cxExportPivotGridToXLSX` | XLSX/XLTX | `AExpand = True; AUseNativeFormat = True; AFileExt = 'xlsx'; AHandler = nil` |
| `cxExportPivotGridToExcel` | XLS/XLT | `AExpand = True; AUseNativeFormat = True; AFileExt = 'xls'; AHandler = nil` |
| `cxExportPivotGridDataToExcel` | XLSX/XLS unformatted data (format from file extension) | `AHandler = nil; AAutoBestFit, AHighlightTotals, ACellBorders = True; AFieldHeaders = False` |
| `cxExportPivotGridToCSV` | CSV | `AExpand = True; ASeparator: Char = ','; AFileExt = 'csv'; AHandler = nil; AEncoding = nil` |
| `cxExportPivotGridToText` | TXT | `AExpand = True; ASeparator, ABeginString, AEndString = ''; AFileExt = 'txt'; AHandler = nil; AEncoding = nil` |
| `cxExportPivotGridToHTML` / `cxExportPivotGridToXML` | HTML / XML | `AExpand = True; AFileExt = 'html'/'xml'; AHandler = nil` |
| `cxExportPivotGridToFile` | any | `AExportType: Integer; AExpand, AUseNativeFormat: Boolean; ASeparators: array of string; AFileExt: string; AHandler = nil; AEncoding = nil` |

- `AExpand = True` exports collapsed nested rows too; `False` exports only visible rows.
- `AUseNativeFormat = True` converts display text back to native types (Currency, Date, numbers) in XLSX/XLS.
- `AFileExt` always replaces the extension in `AFileName`. `AEncoding = nil`/`nullptr` → `TEncoding.Default`.
- `AExportType` constants (unit `cxExport`): `cxExportToXlsx`, `cxExportToExcel` (XLS), `cxExportToCSV`, `cxExportToText`, `cxExportToHtml`, `cxExportToXml`.
- HTML/XML/XLS(X) keep the layout and each cell's style — the same `ViewParams` the grid paints with:
  `Styles.*` (including `Total` and max/min styles) and styles returned by `Styles.OnGet*Style`. Whatever
  `OnCustomDraw*` paints (data bars, colors set on the canvas) is not exported (verified by comparing the
  files). CSV/TXT are plain values.
- `cxExportPivotGridToText` has a second overload `(AFileName, APivotGrid, AExpand: Boolean; AFileExt = 'txt';
  AHandler = nil; AEncoding = nil)`: calls with three or four arguments match both and fail with E2251 (ambiguous
  overloaded call) — a fourth string fits either `ASeparator` or `AFileExt`. Pass `ABeginString`/`AEndString` too
  (verified): `cxExportPivotGridToText(AFile, Grid, True, #9, '', '')`.
- `AHandler`: an object implementing `IcxExportProgress` and/or `IcxExportBeforeSave` (unit `cxExport`) to track
  progress or act before saving — see [Export progress](#export-progress).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxExportPivotGridLink, cxExport;
// ...
cxExportPivotGridToXLSX('Payments.xlsx', UnboundPivotGrid);
cxExportPivotGridToCSV('Payments.csv', UnboundPivotGrid, True, ';');
cxExportPivotGridToFile('Payments.xlsx', UnboundPivotGrid, cxExportToXlsx, True, True, [], 'xlsx');
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxExportPivotGridLink.hpp"
#include "cxExport.hpp"
// ...
cxExportPivotGridToXLSX("Payments.xlsx", UnboundPivotGrid);
cxExportPivotGridToCSV("Payments.csv", UnboundPivotGrid, true, ';');
// Empty Delphi open array -> (NULL, -1)
cxExportPivotGridToFile("Payments.xlsx", UnboundPivotGrid, cxExportToXlsx, true, true, NULL, -1, "xlsx");
```

***

### Export progress

`IcxExportProgress` (unit `cxExport`) adds nothing to `IcxProgress` (unit `cxClasses`):
`procedure OnProgress(Sender: TObject; Percent: Integer)`. Implement it on the form (a `TComponent` needs no
reference counting) and pass the form as `AHandler`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxExportPivotGridLink, cxExport, cxControls; // cxControls: lsimImmediate

type
  TMyForm = class(TForm, IcxExportProgress)
  ...
  private
    procedure OnProgress(Sender: TObject; Percent: Integer); // IcxExportProgress
  end;

procedure TMyForm.OnProgress(Sender: TObject; Percent: Integer);
begin
  cxProgressBar1.Position := Percent;
  Application.ProcessMessages; // only together with the locked-state paint below
end;

procedure TMyForm.ExportXLSX(const AFileName: string);
begin
  cxPivotGrid1.BeginLockedStatePaint(lsimImmediate); // paint a snapshot while the export walks the grid
  pnlControls.Enabled := False;                      // no re-entrant clicks while messages are pumped
  try
    cxExportPivotGridToXLSX(AFileName, cxPivotGrid1, True, True, 'xlsx', Self);
  finally
    pnlControls.Enabled := True;
    cxPivotGrid1.EndLockedStatePaint;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxExportPivotGridLink.hpp"
#include "cxExport.hpp"
#include "cxControls.hpp" // lsimImmediate

// A separate handler object: a C++ class implements the Delphi interface through TCppInterfacedObject.
class TExportProgress : public TCppInterfacedObject<IcxExportProgress>
{
  TcxProgressBar *FBar;
public:
  __fastcall TExportProgress(TcxProgressBar *ABar) : FBar(ABar) {}
  void __fastcall OnProgress(TObject *Sender, int Percent)
  {
    FBar->Position = Percent;
    Application->ProcessMessages(); // only together with the locked-state paint below
  }
};

void __fastcall TMyForm::ExportXLSX(const String AFileName)
{
  TExportProgress *AHandler = new TExportProgress(cxProgressBar1);
  _di_IcxExportProgress AIntf = AHandler; // owns the object through its reference count
  cxPivotGrid1->BeginLockedStatePaint(lsimImmediate); // paint a snapshot while the export walks the grid
  pnlControls->Enabled = false;                       // no re-entrant clicks while messages are pumped
  try {
    cxExportPivotGridToXLSX(AFileName, cxPivotGrid1, true, true, "xlsx", AHandler);
  }
  __finally {
    pnlControls->Enabled = true;
    cxPivotGrid1->EndLockedStatePaint();
  }
}
```

***

What the percentages mean (verified):

- The export runs synchronously in the main thread. Without `Application.ProcessMessages` the window does not
  repaint until it ends; with it, wrap the export in `BeginLockedStatePaint`/`EndLockedStatePaint`, or the grid
  repaints mid-export in an intermediate (black) state, and disable the UI.
- The scale is three equal stages: headers (fast — the first report jumps to about 33%), data cells (row by row),
  and writing the file. Before the first stage the export expands all rows/columns (`AExpand = True`) and lays the
  grid out without reporting: show an indeterminate indicator until the first `Percent > 0`.

## Print preview and print

Requires the separately installed ExpressPrintingSystem: a `TdxComponentPrinter` (unit `dxPSCore`)
and the pivot grid print link `TcxPivotGridReportLink` (unit `dxPScxPivotGridLnk` — must be in `uses`/`#include`
+ `#pragma link "dxPScxPivotGridLnk"`, otherwise `AddLink` returns `nil`).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxPSCore, dxPScxPivotGridLnk;
// ...
var
  APivotGridReportLink: TBasedxReportLink;
begin
  APivotGridReportLink := dxComponentPrinter1.AddLink(PivotGridControl);
  dxComponentPrinter1.Preview(True, APivotGridReportLink);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxPSCore.hpp"
#include "dxPScxPivotGridLnk.hpp"
#pragma link "dxPScxPivotGridLnk"

TBasedxReportLink *APivotGridReportLink = dxComponentPrinter1->AddLink(PivotGridControl);
dxComponentPrinter1->Preview(true, APivotGridReportLink);
```

***

Other report link calls (`TBasedxReportLink`, unit `dxPSCore`): `Print(AShowDialog: Boolean): Boolean`,
`PageSetup: Boolean` (page setup dialog), `Preview(Modal = True)`. PDF: `dxPSExportToPDF(AReportLink)` (shows
the PDF options and save dialog) or `dxPSExportToPDFFile(AFileName, AReportLink, AShowSettingsDialog = True)`, unit `dxPSPDFExport`.

### Printer and link in the `.dfm` (verified)

The link block nests inside the `TdxComponentPrinter` block; `Component` names the pivot grid. Declare both in
the form class; `uses dxPSCore, dxPScxPivotGridLnk`. The `PrinterPage.*` lines are optional (defaults) — the
IDE writes them like this:

```dfm
  object dxComponentPrinter1: TdxComponentPrinter
    CurrentLink = dxComponentPrinter1Link1
    Version = 0
    PixelsPerInch = 96
    Left = 400
    Top = 240
    object dxComponentPrinter1Link1: TcxPivotGridReportLink
      Component = cxPivotGrid1
      PrinterPage.DMPaper = 1
      PrinterPage.Footer = 5080
      PrinterPage.Header = 5080
      PrinterPage.Margins.Bottom = 12700
      PrinterPage.Margins.Left = 12700
      PrinterPage.Margins.Right = 12700
      PrinterPage.Margins.Top = 12700
      PrinterPage.PageSize.X = 215900
      PrinterPage.PageSize.Y = 279400
      PrinterPage._dxMeasurementUnits_ = 0
      PrinterPage._dxLastMU_ = 2
      PixelsPerInch = 96
      BuiltInReportLink = True
    end
  end
```

Then `dxComponentPrinter1Link1.Preview;` / `dxComponentPrinter1Link1.Print(True);` (C++: `->Preview()`, `->Print(true)`).
