# Printing and Export — DevExpress ExpressQuantumGrid (VCL)

Printing a grid through the ExpressPrinting System, exporting grid content to XLSX, XLS, CSV,
HTML, XML, or plain text — to a file or a stream, whole-grid or data-only — and exporting to PDF.

## When You Need This

- Print/preview (`TdxGridReportLink`)
- Export to XLSX/XLS/CSV/HTML/XML/TXT; which View is exported; open the file afterwards
- Add a title row or frozen header to the XLSX before it is saved (`IcxExportBeforeSave`)
- Export to PDF: orientation, fit to page width, report title, page numbers

## Printing

Requires the ExpressPrinting System: a `TdxComponentPrinter` (unit `dxPSCore`) plus the grid report link
`TdxGridReportLink` (unit `dxPScxGridLnk` — it must be in `uses`/`#include`, or `AddLink` returns `nil`).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxPSCore, dxPScxGridLnk;

var
  ALink: TBasedxReportLink;
begin
  ALink := dxComponentPrinter1.AddLink(cxGrid1);  // Creates a TdxGridReportLink
  try
    ALink.Preview;          // or ALink.Print(True, nil) to show the Print dialog
  finally
    dxComponentPrinter1.DeleteLink(ALink.Index);
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxPSCore.hpp"
#include "dxPScxGridLnk.hpp"
#pragma link "dxPSCore"
#pragma link "dxPScxGridLnk"

TBasedxReportLink *ALink = dxComponentPrinter1->AddLink(cxGrid1);
try {
  ALink->Preview();
}
__finally { dxComponentPrinter1->DeleteLink(ALink->Index); }
```

***

`TdxGridReportLink` option sets: `OptionsView`, `OptionsOnEveryPage`, `OptionsExpanding` (print
group/master rows expanded), `OptionsDetails` (print detail Views), `OptionsSelection`; custom-draw
events `OnCustomDrawBandCell`, `OnCustomDrawHeaderCell`, `OnCustomDrawCell`, `OnCustomDrawFooterCell`.
Print only the selected rows/cells: `TdxGridReportLink(ALink).OptionsSelection.ProcessSelection := True`; drop the
repeated headers/footers: `OptionsOnEveryPage.UnsetAll`; match custom row heights:
`OnGetCellHeight(Sender: TdxGridReportLink; AView: TcxCustomGridTableView; ARecord: TcxCustomGridRecord;
ATableItem: TcxCustomGridTableItem; var AHeight: Integer)`.
Alternative: export (below) and print the file — no print customization.

## Export

Unit `cxGridExportLink` implements global export procedures (not class methods) — add `cxGridExportLink`
(and, where used, `cxExport`) to `uses`. **`ExportGridTo*`** procedures preserve styles, look and
feel, layout, and headers/footers. **`ExportGridDataTo*`** procedures export only cell content in a
simplified layout and ignore styles/look and feel.

| Format | Whole-grid (file) | Whole-grid (stream) | Data-only (file) | Data-only (stream) |
|---|---|---|---|---|
| XLSX | `ExportGridToXLSX` | `ExportGridToXLSXStream` | `ExportGridDataToXLSX` | `ExportGridDataToXLSXStream` |
| XLS | `ExportGridToExcel` | `ExportGridToExcelStream` | `ExportGridDataToExcel` | `ExportGridDataToExcelStream` |
| CSV | `ExportGridToCSV` | `ExportGridToCSVStream` | `ExportGridDataToCSV` | `ExportGridDataToCSVStream` |
| HTML | `ExportGridToHTML` | `ExportGridToHTMLStream` | `ExportGridDataToHTML` | `ExportGridDataToHTMLStream` |
| XML | `ExportGridToXML` | `ExportGridToXMLStream` | `ExportGridDataToXML` | `ExportGridDataToXMLStream` |
| TXT | `ExportGridToText` | `ExportGridToTextStream` | `ExportGridDataToText` | `ExportGridDataToTextStream` |

Confirmed signature pattern (XLSX shown; CSV/XLS share the same shape, with format-specific extras):

```delphi
procedure ExportGridToXLSX(const AFileName: string; AGrid: TcxGrid; AExpand: Boolean = True;
  ASaveAll: Boolean = True; AUseNativeFormat: Boolean = True; const AFileExt: string = 'xlsx';
  AHandler: TObject = nil);
procedure ExportGridToXLSXStream(AStream: TStream; AGrid: TcxGrid; AExpand: Boolean = True;
  ASaveAll: Boolean = True; AUseNativeFormat: Boolean = True; AHandler: TObject = nil);
```

Common parameters:

| Parameter | Description |
|---|---|
| `AExpand` | `True` also exports rows hidden inside collapsed group/master rows |
| `ASaveAll` (default `True`) | `True` exports all/visible rows (per `AExpand`); `False` exports only selected rows. Ignored in Grid Mode |
| `AUseNativeFormat` (default `True`, XLSX/XLS only) | `True` converts cell display text to native types (Currency/Date/Time/Numeric); `False` exports display text as strings |
| `AHandler` (optional) | An object implementing `IcxExportProgress` and/or `IcxExportBeforeSave` (unit `cxExport`) to track progress or act before save |
| `AEncoding` (CSV/TXT only, default `nil` → `TEncoding.Default`) | Text encoding |
| `AFileExt` (optional) | Overrides the file extension implied by `AFileName` |

**Export to an XLSX file:**

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGridExportLink;

ExportGridToXLSX('Employees.xlsx', cxGrid1, True);
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGridExportLink.hpp"
#pragma link "cxGridExportLink"

ExportGridToXLSX("Employees.xlsx", cxGrid1, true);
```

***

**Export to a stream:**

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGridExportLink;

var
  AStream: TMemoryStream;
begin
  AStream := TMemoryStream.Create;
  try
    ExportGridToXLSXStream(AStream, cxGrid1, False);
    AStream.SaveToFile('Employees.xlsx');
  finally
    AStream.Free;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGridExportLink.hpp"
#pragma link "cxGridExportLink"

TMemoryStream *AStream = new TMemoryStream();
try {
  ExportGridToXLSXStream(AStream, cxGrid1, false);
  AStream->SaveToFile("Employees.xlsx");
}
__finally {
  delete AStream;
}
```

***

**Which View is exported**: `ExportGrid*` always exports `AGrid.ActiveLevel.GridView`, the View on the active
**root** tab (with its details when `AExpand = True`). The focused detail View is not exported on its own. To export
another root View, set `cxGrid1.ActiveLevel := lvCards` first. Open the finished file in its associated application
with `ShellExecute(0, 'open', PChar(AFileName), nil, nil, SW_SHOWNORMAL)` (unit `Winapi.ShellAPI`; C++:
`ShellExecute(NULL, L"open", AFileName.c_str(), NULL, NULL, SW_SHOWNORMAL)`).

### Changing the XLSX Before It Is Saved (verified)

Pass an object that implements `IcxExportBeforeSave` (unit `cxExport`) as `AHandler`. Its only method,
`OnBeforeSave(Sender: TdxSpreadSheet)`, receives the generated workbook. The form itself can implement it. Below, a
bold title row is added above the exported header, and the title and header rows are frozen. Units: `dxSpreadSheet`
(`TdxSpreadSheet`) and `dxSpreadSheetCore` (`TdxSpreadSheetTableView`). `FreezeRows(ARow)` freezes rows `0..ARow`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxGridExportLink, cxExport, dxSpreadSheet, dxSpreadSheetCore;

type
  TForm1 = class(TForm, IcxExportBeforeSave)
  ...
    procedure OnBeforeSave(Sender: TdxSpreadSheet);  // IcxExportBeforeSave
  end;

procedure TForm1.OnBeforeSave(Sender: TdxSpreadSheet);
var
  ATable: TdxSpreadSheetTableView;
begin
  ATable := Sender.ActiveSheetAsTable;
  ATable.InsertRows(0, 1);                  // Exported header moves to row 1
  with ATable.CreateCell(0, 0) do           // (ARow, AColumn), zero-based
  begin
    AsString := 'US States - ' + DateToStr(Date);
    Style.Font.Style := [fsBold];
  end;
  ATable.FreezeRows(1);                     // Title + header stay visible
end;

// ExportGridToXLSX(AFileName, cxGrid1, True, True, True, 'xlsx', Self);  // AUseNativeFormat = True: real numbers
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxGridExportLink.hpp"
#include "cxExport.hpp"
#include "dxSpreadSheet.hpp"
#include "dxSpreadSheetCore.hpp"
#pragma link "cxGridExportLink"
#pragma link "cxExport"
#pragma link "dxSpreadSheet"
#pragma link "dxSpreadSheetCore"

// AHandler is a TObject: a TComponent descendant that implements the interface (owned by the form,
// so it is not freed by reference counting)
class TBeforeSaveHandler : public TComponent, public IcxExportBeforeSave
{
  INTFOBJECT_IMPL_IUNKNOWN(TComponent);
public:
  __fastcall TBeforeSaveHandler(TComponent *AOwner) : TComponent(AOwner) {}
  void __fastcall OnBeforeSave(TdxSpreadSheet *Sender)
  {
    TdxSpreadSheetTableView *ATable = Sender->ActiveSheetAsTable;
    ATable->InsertRows(0, 1);
    TdxSpreadSheetCell *ACell = ATable->CreateCell(0, 0);
    ACell->AsString = "US States - " + DateToStr(Date());
    ACell->Style->Font->Style = TFontStyles() << fsBold;
    ATable->FreezeRows(1);
  }
};

// TBeforeSaveHandler *AHandler = new TBeforeSaveHandler(this);
// ExportGridToXLSX(AFileName, cxGrid1, true, true, true, "xlsx", AHandler);
```

***

## Export to PDF

The `ExportGrid*` procedures have no PDF format: PDF goes through the printing system's report link (units
`dxPSCore`, `dxPScxGridLnk`, `dxPrnPg`, and `dxPrintUtils` for `poLandscape`). Page setup is in
`PrinterPage`: `Orientation`, `ScaleMode` (`smAdjust`/`smFit` + `FitToPagesHorizontally`/`FitToPagesVertically`),
`PageHeader`/`PageFooter` with `LeftTitle`/`CenterTitle`/`RightTitle`. Title text accepts the macros `[Page #]`,
`[Total Pages]`, `[Page # of Pages #]`, `[Date Printed]`, `[Time Printed]`, `[User Name]`. Verified: the file is created
without a dialog:

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxPSCore, dxPScxGridLnk, dxPrnPg, dxPrintUtils;

var
  ALink: TdxGridReportLink;
begin
  ALink := TdxGridReportLink(dxComponentPrinter1.AddLink(cxGrid1));
  try
    ALink.PrinterPage.Orientation := poLandscape;
    ALink.ShrinkToPageWidth := True;                 // Fit the width to one page
    ALink.ReportTitleText := 'US States Report';     // ReportTitle.Mode: tmOnEveryTopPage (default)
    ALink.PrinterPage.PageFooter.RightTitle.Text := '[Page # of Pages #]';
    ALink.PDFExportOptions.OpenDocumentAfterExport := True;
    ALink.ExportToPDF('States.pdf', False);          // False: no options dialog
  finally
    dxComponentPrinter1.DeleteLink(ALink.Index);
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxPSCore.hpp"
#include "dxPScxGridLnk.hpp"
#include "dxPrnPg.hpp"
#include "dxPrintUtils.hpp"
#pragma link "dxPSCore"
#pragma link "dxPScxGridLnk"
#pragma link "dxPrnPg"
#pragma link "dxPrintUtils"

TdxGridReportLink *ALink = (TdxGridReportLink *)dxComponentPrinter1->AddLink(cxGrid1);
try {
  ALink->PrinterPage->Orientation = poLandscape;
  ALink->ShrinkToPageWidth = true;
  ALink->ReportTitleText = "US States Report";
  ALink->PrinterPage->PageFooter->RightTitle->Text = "[Page # of Pages #]";
  ALink->PDFExportOptions->OpenDocumentAfterExport = true;
  ALink->ExportToPDF("States.pdf", false);
}
__finally { dxComponentPrinter1->DeleteLink(ALink->Index); }
```

***

`ExportToPDF` without parameters shows the PDF options dialog. Other `PDFExportOptions`: `Author`, `Title`,
`Subject`, `Keywords`, `CompressStreams`, `SecurityOptions`, `DefaultFileName`.
