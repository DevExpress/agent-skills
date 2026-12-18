# Getting Started with the New Spreadsheet Document API (.NET Framework)

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add the new Spreadsheet Document API to a .NET Framework project (console, WinForms, WPF, ASP.NET Web Forms/MVC, Windows service)
- Reference the assemblies directly instead of NuGet
- Write code that compiles with the default C# 7.3 compiler of .NET Framework projects

For .NET 10+ projects, see [getting-started.md](getting-started.md).

## System Requirements

- .NET Framework 4.6.2 or later
- Windows
- A DevExpress license that includes the Office File API

## Installation

### NuGet (recommended)

```
Install-Package DevExpress.Docs.Spreadsheet
```

All DevExpress packages in a project must have the same version.

### Assembly References (alternative)

If DevExpress components are installed with the Unified Component Installer, you can reference these assemblies instead of the package (`vXX.X` is the installed version):

- `DevExpress.Data.vXX.X.dll`
- `DevExpress.Docs.Core.vXX.X.dll`
- `DevExpress.Docs.Spreadsheet.vXX.X.dll`
- `DevExpress.Drawing.vXX.X.dll`
- `DevExpress.Pdf.vXX.X.Core.dll`
- `DevExpress.Printing.vXX.X.Core.dll`
- `DevExpress.Spreadsheet.vXX.X.Core.dll`
- `DevExpress.Office.vXX.X.Core.dll`
- `DevExpress.Charts.vXX.X.Core.dll`
- `DevExpress.XtraCharts.vXX.X.dll`
- `DevExpress.DataVisualization.vXX.X.Core.dll`
- `DevExpress.XtraTreeMap.vXX.X.dll`

Do not add `DevExpress.Docs.vXX.X.dll` for this API: it contains the legacy `DevExpress.Spreadsheet.Workbook`.

## C# Language Version

.NET Framework projects default to C# 7.3. Do not use `using var` declarations, file-scoped namespaces, top-level statements, or target-typed `new()` unless the project sets a newer `<LangVersion>`. Use `using (...) { }` blocks.

## Create Your First Workbook

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

namespace SpreadsheetDemo {
    class Program {
        static void Main(string[] args) {
            using (Workbook workbook = new Workbook()) {
                Worksheet worksheet = workbook.Worksheets[0];
                worksheet.Name = "Sales";

                worksheet.Cells["A1"].Value = "Product";
                worksheet.Cells["B1"].Value = "Units";
                worksheet.Cells["C1"].Value = "Unit Price";
                worksheet.Cells["D1"].Value = "Amount";

                string[] products = { "Laptop", "Monitor", "Keyboard", "Mouse" };
                int[] units = { 12, 25, 40, 55 };
                double[] prices = { 1250, 310, 45, 25 };
                for (int i = 0; i < products.Length; i++) {
                    worksheet.Cells[i + 1, 0].Value = products[i];
                    worksheet.Cells[i + 1, 1].Value = units[i];
                    worksheet.Cells[i + 1, 2].Value = prices[i];
                }

                worksheet["D2:D5"].Formula = "=B2*C2";
                worksheet.Cells["A6"].Value = "Total";
                worksheet.Cells["D6"].Formula = "=SUM(D2:D5)";

                worksheet["A1:D1"].ApplyFont(new FontFormat("Calibri", 11).WithBold(true));
                worksheet["C2:D6"].ApplyNumberFormat(new NumberFormat("$#,##0.00"));
                worksheet["A1:D6"].AutoFitColumns();

                // Formulas are not calculated automatically.
                workbook.Calculate();
                Console.WriteLine("Total amount: " + worksheet.Cells["D6"].Value.NumericValue);

                using (FileStream xlsx = File.Create("Sales.xlsx"))
                    workbook.Save(xlsx, DocumentFormat.Xlsx);
                using (FileStream pdf = File.Create("Sales.pdf"))
                    workbook.ExportToPdf(pdf);
            }
        }
    }
}
```

## Load an Existing Workbook

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

namespace SpreadsheetDemo {
    class Program {
        static void Main(string[] args) {
            using (FileStream input = File.OpenRead("Sales.xlsx"))
            using (Workbook workbook = new Workbook(input, DocumentFormat.Xlsx)) {
                Worksheet worksheet = workbook.Worksheets[0];
                foreach (Cell cell in worksheet.GetUsedRange()) {
                    if (!cell.Value.IsEmpty)
                        Console.WriteLine(cell.RowIndex + "," + cell.ColumnIndex + ": " + workbook.GetCellDisplayText(cell));
                }
            }
        }
    }
}
```

## Gotchas

- **ASP.NET (System.Web)**: create a `Workbook` per request; do not share one instance between threads.
- **Assembly binding**: when you upgrade DevExpress, update every DevExpress reference to the same version.
- The API is the same as on .NET; see [Workbooks](workbooks.md) and the other references for features.
