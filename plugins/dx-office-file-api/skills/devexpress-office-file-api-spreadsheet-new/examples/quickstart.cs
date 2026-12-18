// DevExpress.Docs.Spreadsheet - New Spreadsheet Document API (CTP) Quick Start Example
//
// NOTE: This is a Community Technology Preview. Do not use in mission-critical production applications.
//
// Creates a sales report: data, a formatted table with a total row, a calculated column,
// a column chart, calculated formulas, and XLSX + PDF output.
// Package: DevExpress.Docs.Spreadsheet. Compiles with C# 7.3 (.NET Framework 4.6.2+) and .NET 10+.

using System;
using System.IO;
using System.Linq;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;
using DevExpress.Docs.Spreadsheet.Export;

namespace SpreadsheetQuickStart {
    class Program {
        static void Main(string[] args) {
            using (Workbook workbook = new Workbook()) {
                Worksheet sheet = workbook.Worksheets[0];
                sheet.Name = "Sales";

                // 1. Title
                sheet.Cells["A1"].Value = "Quarterly Sales Report";
                sheet.Cells["A1"].Format.Font = new FontFormat("Calibri", 16).WithBold(true);
                sheet.Cells["A2"].SetDateValue(DateTime.Today, new NumberFormat("yyyy-mm-dd"));

                // 2. Data: header row 4 (index 3), five products
                string[] headers = { "Product", "Units", "Unit Price", "Amount" };
                for (int c = 0; c < headers.Length; c++)
                    sheet.Cells[3, c].Value = headers[c];

                string[] products = { "Laptop", "Monitor", "Keyboard", "Mouse", "Dock" };
                int[] units = { 12, 25, 40, 55, 18 };
                double[] prices = { 1250, 310, 45, 25, 190 };
                for (int i = 0; i < products.Length; i++) {
                    sheet.Cells[4 + i, 0].Value = products[i];
                    sheet.Cells[4 + i, 1].Value = units[i];
                    sheet.Cells[4 + i, 2].Value = prices[i];
                }

                // 3. Table over A4:D9 with a calculated column and a total row
                Table table = new Table(3, 0, 6, 4, "SalesTable");
                sheet.Tables.Add(table, true);
                table.StyleName = PredefinedTableStyleNames.Medium2;
                table.Columns[3].Formula = "=[Units]*[Unit Price]";
                table.HasTotalRow = true;
                table.Columns[0].TotalRowLabel = "Total";
                table.Columns[1].TotalRowFunction = TotalRowFunction.Sum;
                table.Columns[3].TotalRowFunction = TotalRowFunction.Sum;

                // 4. Number formats and column widths
                sheet["C5:D10"].ApplyNumberFormat(new NumberFormat("$#,##0.00"));
                sheet["A1:D10"].AutoFitColumns();
                sheet.Columns["A"].Width = 24;

                // 5. Column chart bound to the table data, placed in F4:M20
                Chart chart = new Chart();
                chart.Series.Add(new BarSeries {
                    TextReference = sheet["D4"].GetExpressionReference(),
                    Arguments = sheet["A5:A9"].GetExpressionReference(),
                    Values = sheet["D5:D9"].GetExpressionReference()
                });
                BarChartView view = chart.Views.OfType<BarChartView>().First();
                view.DataLabels.ShowValue = true;
                chart.Title = new ChartTitle(new TextArea("Sales by Product"));
                chart.Legend = null;
                chart.ShapeAnchor = new TwoCellAnchor(3, 5, 19, 12);
                sheet.Shapes.Add(chart);

                // 6. Formulas are not calculated automatically
                workbook.Calculate();
                Cell total = sheet.Cells["D10"];
                Console.WriteLine("Total amount: " + workbook.GetCellDisplayText(total));

                // 7. Save to XLSX and export to PDF
                using (FileStream xlsx = File.Create("SalesReport.xlsx"))
                    workbook.Save(xlsx, DocumentFormat.Xlsx);

                PdfExportOptions pdfOptions = new PdfExportOptions { ExportHiddenSheets = false };
                using (FileStream pdf = File.Create("SalesReport.pdf"))
                    workbook.ExportToPdf(pdf, pdfOptions);
            }

            // 8. Load the saved file and read values back
            using (FileStream input = File.OpenRead("SalesReport.xlsx"))
            using (Workbook loaded = new Workbook(input, DocumentFormat.Xlsx)) {
                Worksheet sheet = loaded.Worksheets["Sales"];
                for (int row = 4; row <= 8; row++) {
                    CellValue amount = sheet.Cells[row, 3].Value;
                    if (amount.Type == CellValueType.Numeric)
                        Console.WriteLine(sheet.Cells[row, 0].Value.TextValue + ": " + amount.NumericValue);
                }
            }
        }
    }
}
