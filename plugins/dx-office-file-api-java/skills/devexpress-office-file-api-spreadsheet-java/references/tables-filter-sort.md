# Tables, AutoFilter, and Sorting

## When you need to:
- Convert a cell range to an Excel table with a header row, a style, banded rows, and a total row
- Add a calculated column or refer to table columns in formulas (`SalesData[Units]`)
- Filter rows by value, date period, condition, top/bottom N, average, fill, or font color
- Find out which rows a filter hides
- Sort a range or a table by one or more columns, in a custom order, or by color
- Resize, rename, or remove a table or an AutoFilter

## Concept

`worksheet.getTables()` (`ITableCollection`, a `java.util.List<Table>`) holds tables. Create a `Table` with zero-based indexes and **counts** (`new Table(rowIndex, columnIndex, rowCount, columnCount, name)`), then add it with `getTables().add(table, hasHeaders)`. A table has columns (`TableColumn`), its own filter (`TableAutoFilter`), and a style name. A worksheet filter is a separate `AutoFilter` that you assign with `worksheet.setAutoFilter(...)`. Sorting is a method call that moves rows; no sort state is stored.

| Member | Notes |
|---|---|
| `Table(row, col, rowCount, colCount)`, `Table(..., name)` | `rowCount` includes the header row. Without a name the workbook generates `Table1`, `Table2`, ... |
| `ITableCollection.add(table, hasHeaders)`, `insert(index, table, hasHeaders)` | `true`: the first row holds column names. `false`: the API inserts a header row above the range (only under the table columns) and uses `Column1`, `Column2`, ... or names set with `TableColumn.setName` before `add` |
| `ITableCollection.get(name)` | Case-insensitive; `null` if missing |
| `remove(table, clearContent)`, `removeAt(index, clearContent)` | `false` converts the table to a range and keeps cells |
| `Table.getRange()`, `setRange(ICellRange)` | Move or resize; the range includes header and total rows |
| `getRowIndex()`, `getColumnIndex()`, `getRowCount()`, `getColumnCount()` | Position and size |
| `setStyleName(String)` | `PredefinedTableStyleNames.MEDIUM_2` = `"TableStyleMedium2"`; `LIGHT_1`..`LIGHT_21`, `MEDIUM_1`..`MEDIUM_28`, `DARK_1`..`DARK_11` |
| `setHasHeaderRow`, `setHasTotalRow`, `setHasBandedRows`, `setHasBandedColumns`, `setHasFirstColumn`, `setHasLastColumn` | Style options |
| `TableColumn.setName`, `setFormula`, `setArrayFormula` | Calculated column: one formula for all data rows |
| `TableColumn.setTotalRowFunction`, `setTotalRowLabel`, `setTotalRowFormula`, `setTotalRowArrayFormula` | One item per total cell; setting one clears the others |
| `Table.sort(...)`, `getAutoFilter()` | Sort and filter data rows only |

## Create a Table with a Style, a Calculated Column, and a Total Row

The `Sales` sheet holds `Product`, `Region`, `Units`, `Price`, `Date` in A1:E21.
```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class CreateSalesTable {
    public static void main(String[] args) throws Exception {
        Path output = Path.of("output", "sales-table.xlsx");
        Files.createDirectories(output.getParent());

        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input)) {
            Worksheet sheet = workbook.getWorksheets().get("Sales");
            if (sheet == null)
                throw new IllegalStateException("The workbook has no 'Sales' sheet.");

            // Header for the calculated column. The table covers A1:F21: 21 rows, 6 columns.
            sheet.getCells().get("F1").setValue(CellValue.fromText("Amount"));
            Table table = new Table(0, 0, 21, 6, "SalesData");
            sheet.getTables().add(table, true);

            // A new table has no style ("None"): set one explicitly.
            table.setStyleName(PredefinedTableStyleNames.MEDIUM_2);
            table.setHasBandedRows(true);

            // Calculated column: refer to columns of the same table as [Name].
            table.getColumns().get(5).setFormula("=[Units]*[Price]");

            // Total row: the table grows by one row (A1:F22).
            table.setHasTotalRow(true);
            table.getColumns().get(0).setTotalRowLabel("Total");
            table.getColumns().get(2).setTotalRowFunction(TotalRowFunction.SUM);   // =SUBTOTAL(109,SalesData[Units])
            table.getColumns().get(5).setTotalRowFormula("=SUM([Amount])");        // function becomes CUSTOM

            // Structured references also work in ordinary cells.
            sheet.getCells().get("H1").setFormula("=SUM(SalesData[Amount])");
            workbook.calculate();   // formulas are not calculated on assignment
            System.out.println(table.getRange() + " total units: " + sheet.getCells().get("C22").getValue()
                + ", amount: " + sheet.getCells().get("H1").getValue());

            try (OutputStream stream = Files.newOutputStream(output)) {
                workbook.save(stream, DocumentFormat.XLSX);
            }
        }

        try (InputStream input = Files.newInputStream(output);
             Workbook check = new Workbook(input)) {
            Table table = check.getWorksheets().get("Sales").getTables().get("SalesData");
            if (table == null)
                throw new IllegalStateException("Table 'SalesData' not found.");
            System.out.println(table.getName() + " " + table.getRange() + " " + table.getStyleName()
                + " totals=" + table.getHasTotalRow() + " F2=" + table.getColumns().get(5).getFormula());
        }
    }
}
```

`TotalRowFunction`: `NONE`, `SUM`, `MIN`, `MAX`, `AVERAGE`, `COUNT`, `COUNT_NUMS`, `STD_DEV`, `VAR`, `CUSTOM`. Built-in functions write `SUBTOTAL(109, ...)`-style formulas, so totals count only visible (filtered) rows. Calculate the workbook before you read or save total values.

Custom table styles (elements, `DifferentialFormat`, stripe size) belong to cell formatting; this file only applies styles by name.

## Names, Resize, and Remove

```java
cells.get("A1").setValue(CellValue.fromText("Product"));
cells.get("B1").setValue(CellValue.fromText("Qty"));
for (int row = 1; row <= 4; row++) {
    cells.get(row, 0).setValue(CellValue.fromText("Item " + row));
    cells.get(row, 1).setValue(CellValue.fromNumeric(row * 10));
}
Table table = new Table(0, 0, 5, 2, "Orders");
worksheet.getTables().add(table, true);

// Resize to A1:C7: two more data rows and a new column with a generated name.
cells.get("C1").setValue(CellValue.fromText("Note"));
table.setRange(worksheet.get("A1:C7"));
System.out.println(table.getRange() + " columns=" + table.getColumns().size());

// Rename: formulas that refer to the table follow the new name.
cells.get("E1").setFormula("=SUM(Orders[Qty])");
table.setName("Orders2026");
System.out.println(cells.get("E1").getFormula());   // =SUM(Orders2026[Qty])

// Look up by name (case-insensitive) and remove; keep cell content.
Table found = worksheet.getTables().get("orders2026");
if (found == null)
    throw new IllegalStateException("Table 'Orders2026' not found.");
worksheet.getTables().remove(found, false);
System.out.println("tables=" + worksheet.getTables().size() + " E1=" + cells.get("E1").getFormula());   // =SUM(Sheet1!$B$2:$B$7)
```

Name rules (checked when you add or rename the table):

| Case | Result |
|---|---|
| Starts with a digit, contains a space, or reads as a cell reference (`T1`, `AB12`, `R`, `C`) | `add`: `InvalidOperationException`; `setName`: `ArgumentException` ("The table name is invalid...") |
| Same name as another table **or a defined name** (case-insensitive) | `InvalidOperationException` ("This table name or defined name already exists in the workbook...") |
| Range overlaps another table | `InvalidOperationException` ("The range overlaps another table or PivotTable...") |

`setHasHeaderRow(false)` removes the header row from the table range and clears it. `setHasTotalRow(true)` adds a row below the table under the table columns only.

## Filter a Range (AutoFilter)

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;
import java.time.*;
import java.util.*;

public class FilterSales {
    public static void main(String[] args) throws Exception {
        Path output = Path.of("output", "sales-filtered.xlsx");
        Files.createDirectories(output.getParent());

        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input)) {
            Worksheet sheet = workbook.getWorksheets().get("Sales");
            if (sheet == null)
                throw new IllegalStateException("The workbook has no 'Sales' sheet.");

            // The range includes the header row. Column indexes are offsets inside the range.
            sheet.setAutoFilter(new AutoFilter(sheet.get("A1:E21")));
            AutoFilter filter = sheet.getAutoFilter();

            // Region is North or West AND Units >= 15 (criteria in several columns combine with AND).
            filter.getColumns().get(1).setCriteria(new ValueFilterCriteria(
                new FilterValue(CellValue.fromText("North")),
                new FilterValue(CellValue.fromText("West"))));
            filter.getColumns().get(2).setCriteria(new ComparisonFilterCriteria(
                new FilterValue(CellValue.fromNumeric(15)), FilterComparisonOperator.GREATER_THAN_OR_EQUAL));
            printVisible(sheet, filter, "North/West, Units >= 15");

            // Dates in February 2026: a MONTH group ignores the day.
            filter.clearCriteria();
            DateGroup february = new DateGroup(Instant.parse("2026-02-01T00:00:00Z"), DateTimeGroupingType.MONTH);
            filter.getColumns().get(4).setCriteria(new ValueFilterCriteria(List.of(), List.of(february)));
            printVisible(sheet, filter, "February 2026");

            try (OutputStream stream = Files.newOutputStream(output)) {
                workbook.save(stream, DocumentFormat.XLSX);   // the filter and its criteria are saved
            }
        }
    }

    // A filter only hides rows: read the result through row visibility.
    static void printVisible(Worksheet sheet, AutoFilter filter, String label) {
        List<String> visible = new ArrayList<>();
        int first = filter.getRowIndex() + 1;                       // skip the header row
        int last = filter.getRowIndex() + filter.getRowCount() - 1;
        for (int row = first; row <= last; row++) {
            if (sheet.getRows().get(row).getVisible())
                visible.add(row + 1 + ":" + sheet.getCells().get(row, 0).getValue().getTextValue());
        }
        System.out.println(label + " -> " + visible);
    }
}
```

| Criteria | Constructors |
|---|---|
| `ValueFilterCriteria` | `(FilterValue...)`, `(Iterable<FilterValue>)`, `(Iterable<FilterValue> values, Iterable<DateGroup> dateGroups)`; add `FilterValue.BLANK` to show empty cells. Values match the **displayed text** (`$10.00` matches 10 with format `$0.00`) |
| `ComparisonFilterCriteria` | `(value, op)`, `(value1, op1, value2, op2)`, `(value1, op1, value2, op2, matchAll)`; `matchAll = true` is AND. Text `EQUAL`/`NOT_EQUAL` support `*` and `?` wildcards (`~` escapes) |
| `TopBottomFilterCriteria` | `(count)` = top N; `(value, bottom, percent)`; value 1-500 (`0` throws `ArgumentException`); numeric cells only |
| `DynamicFilterCriteria` | `(DynamicFilterType)`: `ABOVE_AVERAGE`, `BELOW_AVERAGE`, `TODAY`, `YESTERDAY`, `TOMORROW`, `THIS_`/`LAST_`/`NEXT_` + `WEEK`/`MONTH`/`QUARTER`/`YEAR`, `YEAR_TO_DATE`, `QUARTER_1`..`QUARTER_4`, `JANUARY`..`DECEMBER` |
| `FillFilterCriteria` | `(CellColor)` solid fill, `(FillFormat)` any fill |
| `FontColorFilterCriteria` | `(CellColor)` |

- `FilterValue`: `new FilterValue(CellValue)`, `FilterValue.fromDateTime(Instant)`, `FilterValue.BLANK`. `FilterComparisonOperator`: `EQUAL`, `NOT_EQUAL`, `LESS_THAN`, `LESS_THAN_OR_EQUAL`, `GREATER_THAN`, `GREATER_THAN_OR_EQUAL`. `DateTimeGroupingType`: `YEAR`, `MONTH`, `DAY`, `HOUR`, `MINUTE`, `SECOND`.
- Pass `DateGroup` instants in UTC (`LocalDate.atStartOfDay(ZoneOffset.UTC).toInstant()`), like cell dates.
- `setCriteria` applies at once. After you change cell values or the date, call `filter.update()`; editing cells does not re-filter.
- `new AutoFilter(range)` expands to adjacent data rows by default (`setExpandRange(false)` limits it to the used range); `A1` alone becomes `A1:A<last data row>`. The setting is not saved to XLSX.

More criteria on the same range:
```java
cells.get("A1").setValue(CellValue.fromText("Task"));
cells.get("B1").setValue(CellValue.fromText("Hours"));
String[] tasks = { "Design", "Review", "Testing", "Deploy", "Docs" };
double[] hours = { 12, 3, 20, 5, 8 };
for (int row = 0; row < tasks.length; row++) {
    cells.get(row + 1, 0).setValue(CellValue.fromText(tasks[row]));
    cells.get(row + 1, 1).setValue(CellValue.fromNumeric(hours[row]));
}
CellColor yellow = CellColor.fromRgb(255, 255, 0);
worksheet.get("A3").applyFill(new SolidFillFormat(yellow));
worksheet.get("B5").applyFont(new FontFormat().withColor(CellColor.fromRgb(255, 0, 0)));

worksheet.setAutoFilter(new AutoFilter(worksheet.get("A1:B6")));
IAutoFilterColumnCollection columns = worksheet.getAutoFilter().getColumns();
Runnable print = () -> {
    StringBuilder visible = new StringBuilder();
    for (int row = 1; row <= 5; row++)
        if (worksheet.getRows().get(row).getVisible())
            visible.append(cells.get(row, 0).getValue()).append(' ');
    System.out.println(visible);
};

columns.get(1).setCriteria(new TopBottomFilterCriteria(2));                          print.run();   // Design Testing
columns.get(1).setCriteria(new TopBottomFilterCriteria(40, true, true));             print.run();   // Review Deploy
columns.get(1).setCriteria(new DynamicFilterCriteria(DynamicFilterType.ABOVE_AVERAGE)); print.run(); // Design Testing
columns.get(1).clear();                                                              // one column only
columns.get(0).setCriteria(new ComparisonFilterCriteria(
    new FilterValue(CellValue.fromText("D*")), FilterComparisonOperator.EQUAL));     print.run();   // Design Deploy Docs
columns.get(0).setCriteria(new FillFilterCriteria(yellow));                          print.run();   // Review
columns.get(0).clear();
columns.get(1).setCriteria(new FontColorFilterCriteria(CellColor.fromRgb(255, 0, 0))); print.run(); // Deploy

worksheet.getAutoFilter().clearCriteria();   // all rows visible, filter buttons stay
worksheet.setAutoFilter(null);               // remove the filter
```

## Filter a Table

A table with a header row has its own filter; `worksheet.setAutoFilter` on a range that contains a table throws `InvalidOperationException` ("The range holds a table with its own filter...").
```java
cells.get("A1").setValue(CellValue.fromText("Product"));
cells.get("B1").setValue(CellValue.fromText("Qty"));
String[] products = { "Chai", "Tofu", "Konbu", "Ikura" };
double[] quantities = { 10, 4, 25, 7 };
for (int row = 0; row < products.length; row++) {
    cells.get(row + 1, 0).setValue(CellValue.fromText(products[row]));
    cells.get(row + 1, 1).setValue(CellValue.fromNumeric(quantities[row]));
}
Table table = new Table(0, 0, 5, 2, "Stock");
worksheet.getTables().add(table, true);
table.setHasTotalRow(true);
table.getColumns().get(1).setTotalRowFunction(TotalRowFunction.SUM);

TableAutoFilter filter = table.getAutoFilter();   // enabled while the table has a header row
filter.getColumns().get(1).setCriteria(new ComparisonFilterCriteria(
    new FilterValue(CellValue.fromNumeric(8)), FilterComparisonOperator.GREATER_THAN));
workbook.calculate();
System.out.println("Tofu visible=" + worksheet.getRows().get(2).getVisible()
    + ", visible total=" + cells.get("B6").getValue());   // false, 35 (the total row stays visible)

cells.get("B3").setValue(CellValue.fromNumeric(50));   // data changed in a hidden row
filter.update();                                       // re-apply criteria: Tofu is visible again
filter.clearCriteria();
filter.setEnabled(false);                              // removes filter buttons and criteria
```

## Sort

`ICellRange.sort(...)`, `Worksheet.sort(range, ...)`, and `Table.sort(...)` move whole rows inside the range; formats and formulas move with them. Overloads: `sort()` (first column, ascending), `sort(columnOffset)`, `sort(columnOffset, ascending)`, `sort(Iterable<SortField>)`.

**Header trap:** a range sort does not detect a header row. `worksheet.get("A1:B5").sort(1, true)` sorts the header text as data (text goes after numbers). Pass the data rows only (`A2:B5`), or use `Table.sort`, which keeps the header and total rows in place.

```java
cells.get("A1").setValue(CellValue.fromText("Category"));
cells.get("B1").setValue(CellValue.fromText("Size"));
cells.get("C1").setValue(CellValue.fromText("Price"));
String[][] rows = { { "Tea", "XL" }, { "Coffee", "S" }, { "Tea", "M" }, { "Coffee", "L" }, { "Tea", "S" } };
double[] prices = { 18, 23.25, 19, 6, 12 };
for (int row = 0; row < rows.length; row++) {
    cells.get(row + 1, 0).setValue(CellValue.fromText(rows[row][0]));
    cells.get(row + 1, 1).setValue(CellValue.fromText(rows[row][1]));
    cells.get(row + 1, 2).setValue(CellValue.fromNumeric(prices[row]));
}
ICellRange data = worksheet.get("A2:C6");   // data rows only

// One column: Price, descending.
data.sort(2, false);

// Several keys: Category A-Z, then Price Z-A. Offsets are relative to the range.
data.sort(List.of(new ValueSortField(0), new ValueSortField(2, true)));

// Custom order: S, M, L, XL. Blank cells are not passed to the comparator and go last.
List<String> order = List.of("S", "M", "L", "XL");
ValueSortField bySize = new ValueSortField(1);
bySize.setComparer(Comparator.comparingInt(value -> order.indexOf(value.getTextValue())));
data.sort(List.of(bySize));

// By color: rows whose Category cell has a yellow fill go first,
// then rows with a red font. setDescending(true) moves matching rows to the bottom.
SolidFillFormat yellow = new SolidFillFormat(CellColor.fromRgb(255, 255, 0));
worksheet.get("A5").applyFill(yellow);
worksheet.get("A3").applyFont(new FontFormat().withColor(CellColor.fromRgb(255, 0, 0)));
data.sort(List.of(new FillSortField(0, yellow), new FontColorSortField(0, CellColor.fromRgb(255, 0, 0))));

for (int row = 0; row <= 5; row++)
    System.out.println(cells.get(row, 0).getValue() + " " + cells.get(row, 1).getValue() + " " + cells.get(row, 2).getValue());

// Table: only data rows move.
Table table = new Table(0, 0, 6, 3, "Menu");
worksheet.getTables().add(table, true);
table.sort(2, true);
table.sort(List.of(new ValueSortField(0, true), new ValueSortField(2)));
System.out.println("header after table sort: " + cells.get("A1").getValue());
```

- Ascending value order: numbers, text (case-insensitive), `FALSE`, `TRUE`, errors; blanks always last; equal rows keep their order (stable). This matches Excel.
- Sort compares current values and does not calculate: call `workbook.calculate()` before sorting by formula results and again after the sort.
- Fill and font colors are compared as RGB (theme and palette colors are converted).

## Gotchas

- `new Table(...)` and `new AutoFilter(row, col, rowCount, colCount)` take **counts**, not end indexes. There is no `getTables().add(ICellRange, ...)`.
- A new table has style `"None"`. `setStyleName` does not check the name: a misspelled style is stored silently and the table shows no style. Use `PredefinedTableStyleNames` constants.
- Table and defined names share one namespace: adding a table named like an existing defined name throws `InvalidOperationException`.
- `TableColumn.setName` does not reject a duplicate column name (it accepts `"amount"` next to `"Amount"`); keep column names unique yourself. Editing a header cell to a duplicate name makes the API rename the other column (`Amount2`).
- `getTables().remove(table, false)` rewrites structured references in formulas to absolute ranges (`=SUM(Sheet1!$B$2:$B$7)`).
- `worksheet.setAutoFilter(...)` throws `InvalidOperationException` when the worksheet has no data ("The range to filter contains no data...") or the range holds a table.
- Applying a filter makes rows in the filter range follow the criteria: rows you hid by hand in that range become visible.
- To replace a worksheet filter, call `worksheet.setAutoFilter(null)` first, then set the new one. Replacing a filter directly after `update()` can leave rows hidden that the new filter does not hide.
- Filtering hides rows and never deletes them; totals with `SUBTOTAL` follow the filter, plain `SUM` does not.
- Loaded workbooks are untrusted input: see [security.md](security.md) before you filter or sort user files.
