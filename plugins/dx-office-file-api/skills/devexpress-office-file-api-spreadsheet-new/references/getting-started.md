# Getting Started with the New Spreadsheet Document API (.NET)

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add the new Spreadsheet Document API to a .NET project
- Create a first workbook, fill cells, add formulas, format, save to XLSX, and export to PDF
- Run on Linux, macOS, Docker, or in the cloud

For .NET Framework projects, see [getting-started-dotnet-fw.md](getting-started-dotnet-fw.md).

## System Requirements

- .NET 10 or later
- Windows, Linux, or macOS
- A DevExpress license that includes the Office File API

## Installation

```bash
dotnet add package DevExpress.Docs.Spreadsheet
```

The package pulls in its dependencies (`DevExpress.Docs.Core`, `DevExpress.Spreadsheet.Core`, `DevExpress.Office.Core`, `DevExpress.Drawing`, and others). All DevExpress packages in a project must have the same version.

Do not confuse it with `DevExpress.Document.Processor`, which contains the legacy `DevExpress.Spreadsheet` API.

### Non-Windows Platforms (Linux, macOS, Docker, Cloud)

The API draws text and images through `DevExpress.Drawing`. The SkiaSharp-based engine is selected automatically on non-Windows platforms; add its package:

```bash
dotnet add package DevExpress.Drawing.Skia
```

On Linux, the host or container image also needs the font libraries: `libc6`, `libicu-dev`, and `libfontconfig1` (Debian/Ubuntu) or `glibc-devel`, `libicu`, and `fontconfig` (RHEL/Fedora). Do not install system packages yourself: tell the developer which packages are missing, or add them to the project's Dockerfile if the app runs in a container. The fonts your workbooks use must be installed too; otherwise PDF export and AutoFit measure text with substitute fonts.

`DevExpress.Drawing.Skia` brings the Linux native assets with it. On macOS, if you get a `DllNotFoundException` for a SkiaSharp or HarfBuzz assembly, add `SkiaSharp.NativeAssets.macOS`.

## Key Namespaces

| Namespace | Contents |
|---|---|
| `DevExpress.Docs.Spreadsheet` | `Workbook`, `Worksheet`, `Cell`, `CellRange`, formatting, tables, filters, protection |
| `DevExpress.Docs.Spreadsheet.Export` | `PdfExportOptions` |
| `DevExpress.Docs.Office` | Types shared with other new Office APIs: chart views, series, and axes, `EncryptionOptions`, themes, sanitize enums (`Chart`, `ChartSheet`, and `WorkbookSanitizeOptions` are in `DevExpress.Docs.Spreadsheet`) |
| `DevExpress.Drawing` | `DXImage` for pictures |

## Create Your First Workbook

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

// A new workbook contains one worksheet.
using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Name = "Sales";

// Headers and data.
worksheet.Cells["A1"].Value = "Product";
worksheet.Cells["B1"].Value = "Units";
worksheet.Cells["C1"].Value = "Unit Price";
worksheet.Cells["D1"].Value = "Amount";

string[] products = { "Laptop", "Monitor", "Keyboard", "Mouse" };
int[] units = { 12, 25, 40, 55 };
double[] prices = { 1250, 310, 45, 25 };
for (int i = 0; i < products.Length; i++) {
    worksheet.Cells[i + 1, 0].Value = products[i];   // zero-based row, column
    worksheet.Cells[i + 1, 1].Value = units[i];
    worksheet.Cells[i + 1, 2].Value = prices[i];
}

// A formula set on a range is adjusted for each cell (D2 gets =B2*C2, D3 gets =B3*C3, ...).
worksheet["D2:D5"].Formula = "=B2*C2";
worksheet.Cells["A6"].Value = "Total";
worksheet.Cells["B6"].Formula = "=SUM(B2:B5)";
worksheet.Cells["D6"].Formula = "=SUM(D2:D5)";

// Formatting: build immutable format values and apply them to a range.
CellRange header = worksheet["A1:D1"];
header.ApplyFont(new FontFormat("Calibri", 11).WithBold(true).WithColor(CellColor.FromRgb(255, 255, 255)));
header.ApplyFill(new SolidFillFormat(CellColor.FromRgb(68, 114, 196)));
worksheet["C2:D6"].ApplyNumberFormat(new NumberFormat("$#,##0.00"));
worksheet["A6:D6"].ApplyFont(new FontFormat("Calibri", 11).WithBold(true));

// Column width is measured in characters.
worksheet.Columns["A"].Width = 14;
worksheet.Columns["C"].Width = 12;
worksheet.Columns["D"].Width = 12;

// Formulas are not calculated automatically. Calculate before reading results.
workbook.Calculate();
Console.WriteLine("Total amount: " + worksheet.Cells["D6"].Value.NumericValue);

using (FileStream xlsx = File.Create("Sales.xlsx"))
    workbook.Save(xlsx, DocumentFormat.Xlsx);

using (FileStream pdf = File.Create("Sales.pdf"))
    workbook.ExportToPdf(pdf);
```

## Load an Existing Workbook

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

// The caller owns the stream: keep it open while the workbook loads, then dispose it.
using FileStream input = File.OpenRead("Sales.xlsx");
using Workbook workbook = new Workbook(input, DocumentFormat.Xlsx);

Worksheet worksheet = workbook.Worksheets["Sales"];
CellRange used = worksheet.GetUsedRange();
Console.WriteLine($"Used range: {used}");

foreach (Cell cell in used) {
    if (!cell.Value.IsEmpty)
        Console.WriteLine($"{cell.RowIndex},{cell.ColumnIndex}: {workbook.GetCellDisplayText(cell)}");
}
```

To open an encrypted file, pass `new LoadOptions { Password = "..." }`. See [Workbooks](workbooks.md) for all load and save options and [Security](security.md) for loading untrusted files.

## Gotchas

- **Dispose the workbook.** `Workbook` is `IDisposable`; wrap it in `using`.
- **Formulas need `Calculate()`.** A formula cell's `Value` stays `Empty` until `Workbook.Calculate()` runs. `Save` does not calculate by default; `ExportToPdf` does.
- **Read values by type.** `CellValue.NumericValue` throws if the cell holds text, a Boolean, an error, or nothing. Check `cell.Value.Type` (`CellValueType`) or use `workbook.GetCellDisplayText(cell)` for formatted text.
- **No `LoadDocument` / `SaveDocument`.** Those are legacy API members. Use the `Workbook` constructor and `Workbook.Save`.

## What to Learn Next

- [Cells and Ranges](cells-and-ranges.md) - addresses, values, merge, insert and delete
- [Formatting and Styles](formatting-and-styles.md) - fonts, fills, borders, number formats, styles
- [Formulas](formulas.md) - calculation, array formulas, defined names
- [Export to PDF](export-pdf.md)
