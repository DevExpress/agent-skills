// Spreadsheet Document API for Java (CTP): import a CSV file into a formatted sales table,
// add a summary sheet with formulas, calculate, save as XLSX, and export to PDF.
// Input: sales.csv with the header Product,Region,Units,Price,Date (dates as yyyy-mm-dd).
// Output: output/SalesReport.xlsx and output/SalesReport.pdf.

import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class QuickStart {
    public static void main(String[] args) throws Exception {
        Path csvFile = Path.of(args.length > 0 ? args[0] : "sales.csv");
        Path outputFolder = Path.of("output");
        Files.createDirectories(outputFolder);

        try (Workbook workbook = new Workbook()) {
            Worksheet sales = workbook.getWorksheets().get(0);
            sales.setName("Sales");

            // 1. Import the CSV file. Formulas in the file are not imported (the safe default).
            CsvLoadOptions csv = new CsvLoadOptions();
            csv.setDelimiter(',');
            ICellRange data;
            try (InputStream input = Files.newInputStream(csvFile)) {
                data = sales.importData(input, csv, "A1");
            }
            int rowCount = data.getRowCount();                       // header + data rows
            if (rowCount < 2)
                throw new IllegalStateException(csvFile + " has no data rows.");

            // 2. Add a calculated column and turn the data into a table with a total row.
            sales.getCells().get(0, 5).setValue(CellValue.fromText("Amount"));
            Table table = new Table(0, 0, rowCount, 6, "SalesData");  // counts, not end indexes
            sales.getTables().add(table, true);
            table.setStyleName(PredefinedTableStyleNames.MEDIUM_2);
            table.setHasBandedRows(true);
            table.getColumns().get(5).setFormula("=[Units]*[Price]");
            table.setHasTotalRow(true);
            table.getColumns().get(0).setTotalRowLabel("Total");
            table.getColumns().get(2).setTotalRowFunction(TotalRowFunction.SUM);
            table.getColumns().get(5).setTotalRowFunction(TotalRowFunction.SUM);

            // 3. Number formats and column widths (only the used range: formatting whole columns is slow).
            int lastRow = rowCount;                                  // zero-based index of the total row
            sales.getRange(1, 3, lastRow, 1).applyNumberFormat(new NumberFormat("$#,##0.00"));   // D2:D(total)
            sales.getRange(1, 4, lastRow - 1, 1).applyNumberFormat(new NumberFormat("yyyy-mm-dd"));
            sales.getRange(1, 5, lastRow, 1).applyNumberFormat(new NumberFormat("$#,##0.00"));
            String[] widths = {"A", "B", "C", "D", "E", "F"};
            double[] sizes = {14, 10, 8, 12, 12, 14};
            for (int i = 0; i < widths.length; i++)
                sales.getColumns().get(widths[i]).setWidth(sizes[i]);   // in characters

            // 4. A summary sheet with formulas that refer to the table.
            Worksheet summary = new Worksheet("Summary");
            workbook.getWorksheets().add(summary);
            ICellCollection cells = summary.getCells();
            cells.get("A1").setValue(CellValue.fromText("Sales Summary"));
            cells.get("A1").getFormat().setFont(new FontFormat("Calibri", 16).withBold(true));
            String[] regions = {"North", "South", "East", "West"};
            cells.get("A3").setValue(CellValue.fromText("Region"));
            cells.get("B3").setValue(CellValue.fromText("Amount"));
            for (int i = 0; i < regions.length; i++) {
                int row = 3 + i;
                cells.get(row, 0).setValue(CellValue.fromText(regions[i]));
                cells.get(row, 1).setFormula(
                        "=SUMIFS(SalesData[Amount],SalesData[Region],A" + (row + 1) + ")");   // invariant syntax: commas
            }
            cells.get("A8").setValue(CellValue.fromText("Total"));
            cells.get("B8").setFormula("=SUM(B4:B7)");
            summary.get("A3:B3").applyFont(new FontFormat("Calibri", 11).withBold(true));
            summary.get("A8:B8").applyFont(new FontFormat("Calibri", 11).withBold(true));
            summary.get("B4:B8").applyNumberFormat(new NumberFormat("$#,##0.00"));
            summary.getColumns().get("A").setWidth(14.0);
            summary.getColumns().get("B").setWidth(14.0);

            // 5. Calculate: neither setFormula nor save calculates formulas.
            workbook.calculate();
            CellValue total = cells.get("B8").getValue();
            if (total.getType() != CellValueType.NUMERIC)
                throw new IllegalStateException("The total did not calculate: " + total);
            System.out.printf("Rows: %d, total amount: %.2f%n", rowCount - 1, total.getNumericValue());

            // 6. Save and export. Show the summary first when the file opens.
            workbook.setActiveSheet(summary);
            Path xlsxFile = outputFolder.resolve("SalesReport.xlsx");
            try (OutputStream xlsx = Files.newOutputStream(xlsxFile)) {
                workbook.save(xlsx, DocumentFormat.XLSX);
            }
            try (OutputStream pdf = Files.newOutputStream(outputFolder.resolve("SalesReport.pdf"))) {
                workbook.exportToPdf(pdf);
            }

            // 7. Check the result: reopen the saved file and read the stored total.
            try (InputStream input = Files.newInputStream(xlsxFile);
                 Workbook check = new Workbook(input)) {
                Worksheet saved = check.getWorksheets().get("Summary");
                if (saved == null)
                    throw new IllegalStateException("The saved file has no 'Summary' sheet.");
                System.out.println("Saved total: " + saved.getCells().get("B8").getValue());
            }
        }
    }
}
