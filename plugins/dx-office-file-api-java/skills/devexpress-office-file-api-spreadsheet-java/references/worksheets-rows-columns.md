# Worksheets, Rows, and Columns

## When you need to:
- List, find, add, insert, rename, reorder, copy, replace, hide, or remove worksheets
- Set the active sheet that Excel shows on open
- Access rows and columns by index, heading, or range (`2:5`, `B:D`)
- Insert or delete rows and columns
- Hide or show rows and columns
- Set row heights and column widths, fit them to content, or change sheet defaults

## Concept

A `Workbook` has three synchronized sheet collections: `getSheets()` (all sheets in tab order, typed `Sheet`), `getWorksheets()` (`Worksheet` only), and `getChartSheets()` (`ChartSheet` only, see [charts.md](charts.md)). A change in one is reflected in the others. You create a `Worksheet` object (`new Worksheet("Name")`) and add it; there is no `add(String)` that returns a new sheet. `worksheet.getRows()` and `getColumns()` return `Row`/`Column` objects by zero-based index and `IRowRange`/`IColumnRange` objects for adjacent blocks. Insert and delete are methods of `Worksheet`, not of the row or column collections. Exception classes: [java-conventions.md](java-conventions.md#exceptions).

## Access and List Sheets

```java
import com.devexpress.docs.spreadsheet.*;
import java.io.*;
import java.nio.file.*;

public class ListSheets {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input)) {
            for (Sheet sheet : workbook.getSheets())
                System.out.println(sheet.getName() + ": " + sheet.getType() + ", " + sheet.getVisibility());

            Worksheet first = workbook.getWorksheets().get(0);        // zero-based; out of range throws
            Worksheet sales = workbook.getWorksheets().get("sales");  // case-insensitive; null if missing
            if (sales == null)
                throw new IllegalStateException("The workbook has no 'Sales' worksheet.");
            workbook.setActiveSheet(sales);                           // the sheet Excel opens on

            if (workbook.getWorksheets().contains("Summary"))
                System.out.println("Summary exists, active: " + workbook.getActiveSheet().getName());

            // getSheets() also returns chart sheets: filter by type
            for (Sheet sheet : workbook.getSheets())
                if (sheet instanceof Worksheet worksheet)
                    System.out.println(worksheet.getName() + ": data range " + worksheet.getDataRange());
            System.out.println("First: " + first.getName());
        }
    }
}
```

`getActiveSheet()` returns a `Sheet`. `setActiveSheet` accepts a hidden sheet without an error; set a visible one. Hiding or removing the active sheet makes another visible sheet active.

## Add, Insert, Rename, Hide, and Remove Worksheets

```java
import com.devexpress.docs.spreadsheet.*;
import java.io.*;
import java.nio.file.*;

public class ManageSheets {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {           // contains "Sheet1"
            IWorksheetCollection worksheets = workbook.getWorksheets();
            worksheets.get(0).setName("Data");

            Worksheet scratch = new Worksheet();             // gets a generated name ("Sheet2") when added
            worksheets.add(scratch);

            Worksheet lookup = new Worksheet("Lookup");
            lookup.getCells().get("A1").setValue(CellValue.fromText("Tax Rate"));
            lookup.getCells().get("B1").setValue(CellValue.fromNumeric(0.2));
            worksheets.add(lookup);                          // appended after the last sheet
            lookup.setVisibility(SheetVisibility.HIDDEN);    // VERY_HIDDEN: Excel UI cannot unhide it

            worksheets.insert(0, new Worksheet("Summary"));  // first tab
            Worksheet summary = worksheets.get("Summary");
            summary.getCells().get("A1").setFormula("=Lookup!B1*100");

            try {
                worksheets.add(new Worksheet("data"));       // duplicate name (case-insensitive)
            } catch (com.devexpress.system.InvalidOperationException e) {
                System.out.println(e.getMessage());
            }

            worksheets.remove(scratch);                      // or removeAt(index); false if not in the collection
            workbook.setActiveSheet(summary);
            workbook.calculate();

            try (OutputStream output = Files.newOutputStream(Path.of("output", "sheets.xlsx"))) {
                workbook.save(output);
            }
        }
        try (InputStream input = Files.newInputStream(Path.of("output", "sheets.xlsx"));
             Workbook check = new Workbook(input)) {
            for (Sheet sheet : check.getSheets())
                System.out.println(sheet.getName() + " " + sheet.getVisibility());
        }
    }
}
```

Sheet name rules, checked by `add`, `insert`, and `setName` (not by the `Worksheet` constructor); a violation throws `InvalidOperationException`:

| Rule | Message |
|---|---|
| Unique in the workbook, case-insensitive (worksheets and chart sheets) | "Cannot rename a sheet to the same name as existing sheet." |
| At most 31 characters | "The worksheet name must not exceed 31 characters." |
| None of `\ / ? : * [ ]` | "The worksheet name must not contain the following symbols: ..." |
| Does not start or end with `'` | "The worksheet name must not start and end with a single quote (')." |

A sheet with an empty name gets a generated name when added. Renaming a sheet updates formulas that reference it and adds quotes when needed (`='Q1 Data'!A1`). Removing a sheet turns references to it into `#REF!`. `SheetVisibility`: `VISIBLE`, `HIDDEN`, `VERY_HIDDEN`.

A workbook must keep at least one visible sheet (worksheets and chart sheets count together): removing or hiding the last visible sheet throws `InvalidOperationException` "A workbook must contain at least one visible sheet." The same applies to `set(index, hiddenSheet)` at the position of that sheet.

## Reorder, Copy, and Replace Sheets

```java
import com.devexpress.docs.spreadsheet.*;
import java.io.*;
import java.nio.file.*;
import java.util.*;

public class ReorderSheets {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input);
             Workbook target = new Workbook()) {
            IWorksheetCollection worksheets = workbook.getWorksheets();

            // Move by index or by instance
            worksheets.move(0, worksheets.getCount() - 1);
            worksheets.move(worksheets.get(worksheets.getCount() - 1), 0);

            // Copy within the workbook: deepClone keeps the name, so rename before adding
            Worksheet backup = worksheets.get(0).deepClone();
            backup.setName("Backup");
            worksheets.add(backup);

            // Copy into another workbook: always deepClone (adding the same instance shares it)
            Worksheet copy = worksheets.get(0).deepClone();
            copy.setName("Imported");
            target.getWorksheets().add(copy);

            // Reorder and drop sheets in one call: sort by name, remove "Summary"
            List<Sheet> sheets = new ArrayList<>();
            for (Sheet sheet : workbook.getSheets())
                if (!sheet.getName().equalsIgnoreCase("Summary"))
                    sheets.add(sheet);
            sheets.sort(Comparator.comparing(Sheet::getName, String.CASE_INSENSITIVE_ORDER));
            workbook.getSheets().resetTo(sheets);

            // Replace a worksheet in place (the old one is removed)
            worksheets.set(0, new Worksheet("Fresh"));

            for (Sheet sheet : workbook.getSheets())
                System.out.print(sheet.getName() + " ");
            System.out.println("| target: " + target.getWorksheets().get(1).getName());

            try (OutputStream output = Files.newOutputStream(Path.of("output", "reordered.xlsx"))) {
                workbook.save(output);
            }
            try (OutputStream output = Files.newOutputStream(Path.of("output", "imported.xlsx"))) {
                target.save(output);
            }
        }
    }
}
```

`add` or `insert` with an instance that is already in the collection moves it instead of copying it. Adding a sheet that belongs to another workbook does not move or copy it: both workbooks share the same object, and edits appear in both. To merge workbooks or extract sheets into a new workbook, use `Workbook.merge`, `append`, and `extract` ([workbooks.md](workbooks.md)).

| Collection | Members |
|---|---|
| `IWorksheetCollection` (`getWorksheets()`) | `get(int)`, `get(String)` (null if missing), `set(int, Worksheet)`, `getCount()`, `add`, `insert(int, ...)`, `remove` (returns `boolean`), `removeAt`, `contains(Worksheet)`, `contains(String)`, `indexOf`, `move(item, newIndex)`, `move(oldIndex, newIndex)` |
| `ISheetCollection` (`getSheets()`) | Same members for `Sheet`, plus `resetTo(List<Sheet>)` |
| `Sheet` | `getName`/`setName`, `getType()` (`SheetType.WORKSHEET`, `CHART_SHEET`), `getVisibility`/`setVisibility`, `getIsProtected()`, `deepClone()` |

## Access Rows and Columns

```java
IRowCollection rows = worksheet.getRows();
IColumnCollection columns = worksheet.getColumns();

Row row5 = rows.get(4);                       // row "5"
Row sameRow = rows.get("5");                  // by heading (one-based text)
Column columnD = columns.get(3);              // column "D"
Column sameColumn = columns.get("D");
System.out.println(row5.getIndex() + " " + columnD.getIndex() + " " + columnD.getHeading() + " " + (row5 == sameRow));

IRowRange headerRows = rows.get(0, 1);        // first and last index, inclusive
IRowRange detailRows = rows.getRange("10:20");
IColumnRange dataColumns = columns.getRange("B:E");
IColumnRange rangeColumns = worksheet.get("B2:C9").getEntireColumns();

dataColumns.setWidth(15.0);
headerRows.setStyleName(PredefinedStyleNames.HEADING_1);
detailRows.setVisible(false);
ICellRange headerCells = headerRows.getCells(); // the 1:2 cell range
System.out.println(headerCells + " " + rangeColumns.getFirstIndex() + "-" + rangeColumns.getLastIndex()
    + " rows with settings: " + rows.getCount());
```

| Member | `Row` / `Column` | `IRowRange` / `IColumnRange` |
|---|---|---|
| Size | `getHeight`/`setHeight` / `getWidth`/`setWidth` (`Double`, `null` = default) | `setHeight(Double)` / `setWidth(Double)` |
| Effective size | `getEffectiveHeight()` / `getEffectiveWidth()` (`double`) | - |
| Visibility | `getVisible`/`setVisible` (`boolean`) | `getVisible`/`setVisible` (`Boolean`, `null` when mixed) |
| Style | `getStyleName`/`setStyleName` | `getStyleName`/`setStyleName` (`null` when mixed) |
| Fit to content | `autoFit()` | `autoFit()` |
| Clear | `clear()`, `clear(ClearContentType)` | `clear()`, `clear(ClearContentType)` |
| Other | `getIndex()`, `Column.getHeading()`, `getIsEmpty()`, `deepClone()` | `getFirstIndex()`, `getLastIndex()`, `getCount()`, `getCells()`, `getWorksheet()` |

`rows.getCount()` and `columns.getCount()` count only rows and columns with custom settings, and iterating the collections returns only those; the sheet always has 1,048,576 rows and 16,384 columns. An index outside the sheet throws `ArgumentException`; `get(first, last)` with `last < first` too. `getRange` accepts row references for rows (`"3"`, `"2:5"`) and column references for columns (`"B:D"`); others throw `ArgumentException`. Getting the same index twice returns the same object.

## Insert and Delete Rows and Columns

```java
for (int i = 0; i < 10; i++)
    cells.get(i + 1, 1).setValue(CellValue.fromNumeric(i + 1));   // B2:B11
cells.get("A1").setFormula("=SUM(B2:B11)");
cells.get("C1").setFormula("=E1*2");

worksheet.insertRows(2);                                   // one row at index 2, SAME_AS_PREVIOUS format
worksheet.insertRows(5, 3, InsertFormatMode.SAME_AS_NEXT); // three rows, format of the row below
worksheet.deleteRows(1);                                   // one row (row 2)
worksheet.insertColumns(0, 2, InsertFormatMode.NONE);      // two unformatted columns before A
worksheet.deleteColumns(6, 2);                             // two columns (G:H, the old E:F)

System.out.println(cells.get("C1").getFormula());          // =SUM(D2:D14): moved, then grew and shrank
System.out.println(cells.get("E1").getFormula());          // =#REF!*2: its target was deleted
```

Signatures: `insertRows(rowIndex[, count[, InsertFormatMode]])`, `insertColumns(columnIndex[, count[, InsertFormatMode]])`, `deleteRows(rowIndex[, count])`, `deleteColumns(columnIndex[, count])`. Defaults: `count` 1, `SAME_AS_PREVIOUS`. `count` below 1 or an index outside the sheet throws `ArgumentOutOfRangeException`. Inserting rows or columns that would push data past the end of the sheet throws `InvalidOperationException`. Formulas that point at deleted cells become `#REF!`. `Row`/`Column` objects keep their index, not their content: after `insertRows`, the `Row` object you held for index 4 reports the settings of the row that moved into index 4. To shift only part of a row or column, use `insertCells`/`deleteCells` ([cells-and-ranges.md](cells-and-ranges.md)).

## Hide and Show Rows and Columns

```java
worksheet.getRows().get(5).setVisible(false);
worksheet.getColumns().get("D").setVisible(false);
worksheet.getRows().getRange("10:20").setVisible(false);
worksheet.getColumns().getRange("F:H").setVisible(false);

Column columnD = worksheet.getColumns().get("D");
columnD.setVisible(true);                                    // show again with the previous width
worksheet.getRows().get(30).setHeight(0.0);                  // size 0 also hides; the previous size is kept
System.out.println(worksheet.getRows().get(30).getVisible() + " " + worksheet.getRows().get(5).getEffectiveHeight()); // false 0.0
```

Hidden rows and columns report an effective size of `0`. A hidden column also reports `getWidth()` = `0.0`, while a hidden row keeps reporting its height. `setVisible(true)` restores the previous size. `autoFit()` shows hidden rows and columns, except columns without content.

## Resize and AutoFit

Units: row height (`Row.setHeight`, `Worksheet.setDefaultRowHeight`) is in document units, 1/300 inch: 15 pt = 62.5, valid range 0 to 1706.25 (409.5 pt). Column width (`Column.setWidth`, `setDefaultColumnWidth`) is in characters of the Normal style font, valid range 0 to 255. Out-of-range values throw `ArgumentException`. To set points, multiply by 300/72 (`points * 25.0 / 6.0`).

```java
import com.devexpress.docs.spreadsheet.*;
import java.io.*;
import java.nio.file.*;

public class ResizeRowsColumns {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {
            Worksheet worksheet = workbook.getWorksheets().get(0);
            ICellCollection cells = worksheet.getCells();
            cells.get("A1").setValue(CellValue.fromText("Sales by Region for the First Quarter"));
            cells.get("A2").setValue(CellValue.fromText("Region"));
            cells.get("B2").setValue(CellValue.fromText("Revenue"));
            cells.get("A3").setValue(CellValue.fromText("North America"));
            cells.get("B3").setFormula("=125000*1.2");
            cells.get("C2").setValue(CellValue.fromText(
                "Dry mix for chocolate biscuits. Add butter and milk, and bake for 12 minutes."));
            worksheet.get("C2").applyAlignment(new AlignmentFormat(
                SpreadsheetHorizontalAlignment.LEFT, SpreadsheetVerticalAlignment.TOP).withWrapText(true));

            worksheet.getRows().get(0).setHeight(30 * 25.0 / 6.0);   // 30 pt = 125 document units
            worksheet.getColumns().get(2).setWidth(30.0);            // 30 characters
            worksheet.getRows().getRange("5:10").setHeight(100.0);
            worksheet.getColumns().getRange("E:F").setWidth(20.0);

            workbook.calculate();                          // autoFit does not calculate formulas
            worksheet.get("A2:B3").autoFitColumns();       // fit A:B to A2:B3 only (the long title in A1 is ignored)
            worksheet.getRows().get(1).autoFit();          // fit row 2 to the wrapped text in C2
            worksheet.getColumns().getRange("E:F").setWidth(null); // back to the default width

            worksheet.setDefaultRowHeight(62.5);           // null removes a custom default
            worksheet.setDefaultColumnWidth(12.0);

            System.out.printf("A: %.2f, row 2: %.2f, default: %.2f x %.2f%n",
                worksheet.getColumns().get(0).getEffectiveWidth(), worksheet.getRows().get(1).getEffectiveHeight(),
                worksheet.getEffectiveDefaultColumnWidth(), worksheet.getEffectiveDefaultRowHeight());

            try (OutputStream output = Files.newOutputStream(Path.of("output", "resized.xlsx"))) {
                workbook.save(output);
            }
        }
    }
}
```

| Fit method | Fits |
|---|---|
| `Row.autoFit()`, `Column.autoFit()` | One row or column to all its cells |
| `IRowRange.autoFit()`, `IColumnRange.autoFit()` | Every row or column in the block |
| `ICellRange.autoFitRows()` | Entire rows of the range; cells outside the range also count |
| `ICellRange.autoFitColumns()` | Columns to the cells inside the range only |

`getHeight()`, `getWidth()`, `getDefaultRowHeight()`, and `getDefaultColumnWidth()` return `null` when not customized; use `getEffectiveHeight()`, `getEffectiveWidth()`, `getEffectiveDefaultRowHeight()`, and `getEffectiveDefaultColumnWidth()` for the size in effect. A row without a set height grows to fit its content.

## Gotchas

- Column widths are rounded to whole pixels: after `setWidth(20.0)`, `getWidth()` returns about `20.04`. Compare widths with a tolerance.
- A rejected `Column.setWidth` (above 255) can leave the column hidden with width 0, and a later `setWidth(value)` or `setVisible(true)` does not show it again. Validate `0 <= width <= 255` before the call; to recover, call `setWidth(null)` and then `setWidth(value)`.
- `setDefaultColumnWidth` has a lower limit than 255 that depends on the Normal font; a larger value throws `ArgumentException`.
- `autoFit` does not calculate formulas: call `workbook.calculate()` first, or rows and columns fit stale (empty) results.
- A worksheet shared by two workbooks reports effective sizes for the workbook where it was last calculated; call `workbook.calculate()` on the workbook you read them for.
- `deepClone()` keeps the sheet name: rename the copy before adding it to the same workbook, or `add` throws `InvalidOperationException`.
- Not available in this API: freeze panes, row and column grouping (outlines), sheet tab color, zoom, gridline visibility, selection, and page setup or print options. If you need them, prepare them in a template workbook in Excel and check that the output keeps them.
