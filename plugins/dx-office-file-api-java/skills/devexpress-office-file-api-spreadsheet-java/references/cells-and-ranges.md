# Cells and Ranges

## When you need to:
- Get a cell or a range by A1 reference, by zero-based indexes, or by a reference that includes a sheet name
- Read and write numbers, text, Boolean values, errors, and dates; get the text Excel would display
- Read a block of rows into Java objects without type errors on empty or text cells
- Combine, shift, resize, or intersect ranges; find the data range; search cells
- Copy, move, clear, insert, delete, merge, or unmerge cells
- Create, look up, change, rename, or remove defined names (workbook or worksheet scope)

## Concept

`worksheet.getCells()` returns an `ICellCollection`: `get("B2")` or `get(rowIndex, columnIndex)` returns one `Cell`. `worksheet.get("B2:D5")` and `worksheet.getRange(...)` return an `ICellRange`, which can hold several rectangular areas and iterates as `Iterable<Cell>`. Every index is zero-based. A cell value is a `CellValue` with a `CellValueType` (`EMPTY`, `NUMERIC`, `TEXT`, `BOOLEAN`, `ERROR`); dates are numeric serial numbers. Formatting and rich text are in [formatting-and-styles.md](formatting-and-styles.md), formulas in [formulas.md](formulas.md), tables in [tables-filter-sort.md](tables-filter-sort.md).

Exception classes are listed in [java-conventions.md](java-conventions.md#exceptions); this file names the ones each operation throws. Defined-name lookups also throw `com.devexpress.system.collections.generic.KeyNotFoundException` (unchecked).

## Access Cells and Ranges

```java
Worksheet costs = new Worksheet("Q1 Costs");
workbook.getWorksheets().add(costs);

Cell byReference = cells.get("B2");                  // A1 reference
Cell byIndex = cells.get(1, 1);                      // row 1, column 1 = B2

ICellRange range = worksheet.get("B2:D5");           // same as worksheet.getRange("B2:D5")
ICellRange sameRange = worksheet.getRange(1, 1, 4, 3); // top row, left column, ROW COUNT, COLUMN COUNT
ICellRange columns = worksheet.get("B:D");           // entire columns
ICellRange multiArea = worksheet.get("A1:B2,D4");    // two areas

// A reference with a sheet name needs Workbook.getRange (Worksheet.get throws ArgumentException)
ICellRange costCells = workbook.getRange("'Q1 Costs'!C5:C7");

try {
    worksheet.get("A1:");                            // invalid reference
} catch (com.devexpress.system.ArgumentException e) {
    System.out.println("Invalid reference: " + e.getMessage());
}

System.out.println(range + " = " + sameRange);       // toString() returns the A1 reference: B2:D5
System.out.printf("%d,%d - %d,%d; %dx%d; %d cells%n", range.getTopRowIndex(), range.getLeftColumnIndex(),
    range.getBottomRowIndex(), range.getRightColumnIndex(), range.getRowCount(), range.getColumnCount(),
    multiArea.getCellCount());
System.out.println(costCells.toString(CellReferenceOptions.INCLUDE_SHEET_NAME)); // 'Q1 Costs'!C5:C7
```

`Worksheet.get(reference)` and `getRange(reference)` accept a cell (`B5`), a rectangle (`B2:D5`), entire columns (`A:C`), entire rows (`1:3`), comma-separated areas (`A1:B2,D4`), a defined name that refers to a range on this sheet (`Sales`), or a table reference (`Table1`, `Table1[Price]`, `Table1[#All]`, `Table1[#Headers]`, `Table1[#Data]`, `Table1[#Totals]`). `cells.get(...)` accepts only a single cell. An index outside the sheet (1,048,576 rows x 16,384 columns) throws `ArgumentOutOfRangeException`. There is no `tryGetRange`: catch `ArgumentException` when the reference comes from user input. `workbook.getRange("Sheet9!A1")` for a missing sheet also throws `ArgumentException`.

## Read and Write Values

```java
cells.get("A1").setValue(CellValue.fromNumeric(1250.5));
cells.get("A2").setValue(CellValue.fromText("Product"));
cells.get("A3").setValue(CellValue.fromBoolean(true));
cells.get("A4").setValue(CellValue.fromError(SpreadsheetError.NOT_AVAILABLE)); // #N/A
cells.get("A5").setFormula("=A1*2");
worksheet.get("B1:B3").setValue(CellValue.fromText("Pending"));   // same value in every cell

workbook.calculate(); // formula cells are EMPTY until calculated

for (int rowIndex = 0; rowIndex < 6; rowIndex++) {
    CellValue value = cells.get(rowIndex, 0).getValue();
    switch (value.getType()) {
        case NUMERIC -> System.out.println("Number: " + value.getNumericValue());
        case TEXT -> System.out.println("Text: " + value.getTextValue());
        case BOOLEAN -> System.out.println("Boolean: " + value.getBooleanValue());
        case ERROR -> System.out.println("Error: " + value.getErrorValue() + " (" + value + ")");
        default -> System.out.println("Empty");
    }
}

// ICellRange.getValue(): the common value, CellValue.EMPTY if all cells are empty, null if cells differ
CellValue common = worksheet.get("B1:B3").getValue();
System.out.println(common != null ? common.getTextValue() : "mixed");

cells.get("A3").setValue(CellValue.EMPTY);          // clear the value, keep formatting
```

| Member | Purpose |
|---|---|
| `CellValue.fromNumeric(double)`, `fromText(String)`, `fromBoolean(boolean)`, `fromError(SpreadsheetError)` | Create a typed value (there are no implicit conversions) |
| `CellValue.EMPTY`, `getIsEmpty()`, `getType()` | Empty value, checks |
| `getNumericValue()`, `getTextValue()`, `getBooleanValue()`, `getErrorValue()` | Typed read. A type mismatch throws `InvalidOperationException` ("The cell value type is Text, but Numeric is expected.") |
| `CellValue.toString()` | Value as text: the number, the text, `TRUE`, or the error code (`#N/A`); `""` for empty |
| `Cell.setFormula(String)`, `getFormula()` | Formula in invariant syntax; `getFormula()` returns `null` for a cell without a formula. See [formulas.md](formulas.md) |
| `ICellRange.setValue(CellValue)`, `setFormula(String)` | Fill a range; `setFormula` adjusts relative references per cell (`=K1*2` in P1:P3 gives `=K2*2` in P2) |
| `Cell.getIsEmpty()` | `true` only without value, formula, and formatting |
| `Cell.getHasRichText()`, `getRichText()`, `setRichText(RichText)` | Rich text runs, see [formatting-and-styles.md](formatting-and-styles.md) |

`setValue` removes the cell formula; `setFormula` replaces the value. `cell.setValue(null)` throws `NullPointerException`; use `CellValue.EMPTY` (`range.setValue(null)` clears a range). `CellValue.equals` checks type and value: `fromText("")` is not `EMPTY`, `fromNumeric(1)` is not `fromBoolean(true)`. Text longer than 32,767 characters throws `ArgumentException`. `Double.NaN` or infinity becomes `#NUM!`.

## Dates and Times

A date is a numeric serial number plus a date number format. `Cell.setDateValue(Instant)` treats the `Instant` as UTC; build it from a `LocalDate` at UTC midnight, never from the local time zone, or the date can shift by a day. `getDateValue()` returns a UTC `Instant`.

```java
LocalDate orderDate = LocalDate.of(2026, 10, 19);
cells.get("A1").setDateValue(orderDate.atStartOfDay(ZoneOffset.UTC).toInstant());   // mm-dd-yy if format is General
cells.get("A2").setDateValue(LocalDateTime.of(2026, 10, 19, 14, 30).toInstant(ZoneOffset.UTC),
    new NumberFormat("yyyy-mm-dd hh:mm"));
cells.get("A3").setDateValue(Instant.parse("0001-01-01T14:30:00Z"), new NumberFormat("hh:mm")); // time only
cells.get("A4").setFormula("=EDATE(A1,1)");

workbook.calculate(); // getDateValue on an uncalculated formula throws InvalidOperationException
LocalDate nextMonth = LocalDate.ofInstant(cells.get("A4").getDateValue(), ZoneOffset.UTC);
System.out.println(cells.get("A1").getValue().getNumericValue() + " " + nextMonth); // 46314.0 2026-11-19
```

`getDateValue()` throws `InvalidOperationException` for a non-numeric or empty cell and does not check the number format: any number converts. Dates before 1900-01-01 (or 1904-01-01 with `workbook.getCalculationOptions().setUse1904DateSystem(true)`) throw `ArgumentOutOfRangeException`.

## Display Text

`workbook.getCellDisplayText(cell)` returns the text Excel shows: it applies the effective number format and `workbook.getCulture()` (default: invariant). There is no `Cell.getDisplayText()`.

```java
cells.get("A1").setValue(CellValue.fromNumeric(1234.5));
worksheet.get("A1").applyNumberFormat(new NumberFormat("#,##0.00"));
cells.get("A2").setDateValue(LocalDate.of(2026, 10, 19).atStartOfDay(ZoneOffset.UTC).toInstant(),
    new NumberFormat("d mmmm yyyy"));
cells.get("A3").setFormula("=A1*2");
cells.get("A4").setFormula("=1/0");

workbook.calculate(); // without it, formula cells return ""
System.out.println(workbook.getCellDisplayText(cells.get("A1"))); // 1,234.50
System.out.println(workbook.getCellDisplayText(cells.get("A3"))); // 2469
System.out.println(workbook.getCellDisplayText(cells.get("A4"))); // #DIV/0!

workbook.setCulture(Locale.GERMANY);
System.out.println(workbook.getCellDisplayText(cells.get("A1"))); // 1.234,50
System.out.println(workbook.getCellDisplayText(cells.get("A2"))); // 19 Oktober 2026
```

The text does not depend on column width (no `#####`).

## Error Values

| `SpreadsheetError` | Code | Typical cause |
|---|---|---|
| `DIVISION_BY_ZERO` | `#DIV/0!` | `=10/0` |
| `NAME` | `#NAME?` | Unknown function or defined name (`=FALS`) |
| `NOT_AVAILABLE` | `#N/A` | `=NA()`, a lookup found nothing |
| `NULL` | `#NULL!` | Ranges that do not intersect (`=SUM(C1:C5 E6:E8)`) |
| `NUMBER` | `#NUM!` | Invalid numeric argument (`=SQRT(-16)`) |
| `REFERENCE` | `#REF!` | Reference to a deleted cell or removed sheet |
| `VALUE` | `#VALUE!` | Wrong argument type (`=SUM("text",6)`) |

Check `value.getType() == CellValueType.ERROR` before `getErrorValue()`. For the Excel code, use `value.toString()` (`#N/A`); `getErrorValue().toString()` returns the member name (`NotAvailable`). Assign an error with `CellValue.fromError(...)` or a formula such as `=#DIV/0!`.

## Read a Data Table into Java Objects

Treat every cell as possibly empty or of the wrong type. Check the type before each typed getter, and calculate first if the sheet has formulas (a loaded workbook keeps cached results, but cells you changed are stale).

```java
import com.devexpress.docs.spreadsheet.*;
import java.io.*;
import java.nio.file.*;
import java.time.*;
import java.util.*;

public class ReadSales {
    record Sale(String product, String region, int units, double price, LocalDate date) { }

    static String text(Cell cell) {
        CellValue value = cell.getValue();
        return value.getType() == CellValueType.TEXT ? value.getTextValue().trim() : null;
    }

    static Double number(Cell cell) {
        CellValue value = cell.getValue();
        return value.getType() == CellValueType.NUMERIC ? value.getNumericValue() : null;
    }

    public static void main(String[] args) throws Exception {
        List<Sale> sales = new ArrayList<>();
        List<String> problems = new ArrayList<>();
        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input)) {
            Worksheet worksheet = workbook.getWorksheets().get("Sales");
            if (worksheet == null)
                throw new IllegalStateException("The workbook has no 'Sales' worksheet.");
            workbook.calculate();

            ICellRange data = worksheet.getDataRange();
            ICellCollection cells = worksheet.getCells();
            // Row 0 is the header; read until the last row with data.
            for (int row = data.getTopRowIndex() + 1; row <= data.getBottomRowIndex(); row++) {
                String product = text(cells.get(row, 0));
                String region = text(cells.get(row, 1));
                Double units = number(cells.get(row, 2));
                Double price = number(cells.get(row, 3));
                Double serial = number(cells.get(row, 4));
                if (product == null && units == null)
                    continue; // blank row
                if (product == null || units == null || price == null || serial == null) {
                    problems.add("Row " + (row + 1) + " is incomplete or has wrong value types");
                    continue;
                }
                LocalDate date = LocalDate.ofInstant(cells.get(row, 4).getDateValue(), ZoneOffset.UTC);
                sales.add(new Sale(product, region, (int) Math.round(units), price, date));
            }
        }
        System.out.println(sales.size() + " rows, first: " + sales.get(0) + ", problems: " + problems);
    }
}
```

Use `cells.get(row, column)` for random access (it returns empty cells too). Iterating a range (`for (Cell cell : range)`) returns only stored cells, row by row, and skips empty ones, so column positions are not guaranteed.

## Build References as Strings

```java
worksheet.setName("Sales");
ICellRange range = worksheet.get("B2:D5");

System.out.println(range.toString(CellReferenceOptions.DEFAULT));        // B2:D5
System.out.println(range.toString(CellReferenceOptions.fromValue(
    CellReferenceOptions._ABSOLUTE | CellReferenceOptions._INCLUDE_SHEET_NAME))); // Sales!$B$2:$D$5
System.out.println(range.toR1C1String());                                // R2C2:R5C4
System.out.println(range.toR1C1String(cells.get("A1")));                 // R[1]C[1]:R[4]C[3]

ICellRange parsed = worksheet.getRange("R2C2:R5C4", ReferenceStyle.R1_C1);                    // B2:D5
ICellRange relative = worksheet.getRange("R[1]C[1]", ReferenceStyle.R1_C1, cells.get("B2"));  // C3
System.out.println(parsed + " " + relative);
```

`CellReferenceOptions`: `DEFAULT`, `ROW_ABSOLUTE`, `COLUMN_ABSOLUTE`, `ABSOLUTE`, `INCLUDE_SHEET_NAME`; combine the `_` int constants with `|` and `fromValue`. A relative R1C1 reference without a base cell throws `ArgumentException`. `workbook.setUseR1C1ReferenceStyle(true)` switches formulas only; `get`/`getRange` keep A1 references. Sheet names with spaces or special characters need quotes (`'Q1 Costs'!C5`); renaming a sheet updates formulas.

## Combine, Shift, and Inspect Ranges

These methods return new ranges and do not change cell content.

```java
ICellRange a = worksheet.get("A1:C3");

ICellRange union = worksheet.get("A1:B2").union(worksheet.get("D4:E6")); // A1:B2,D4:E6
ICellRange cover = union.getMinimumCover();                               // A1:E6
ICellRange common = a.intersect(worksheet.get("B2:D4"));                  // B2:C3 (null if no overlap)
ICellRange rest = a.exclude(worksheet.get("B2:D4"));                      // A1:C1,A2:A3 (null if nothing is left)
ICellRange shifted = worksheet.get("B2:C3").offset(1, 2);                 // D3:E4
ICellRange resized = worksheet.get("B2:C3").resize(3, 4);                 // B2:E4

for (ICellRange area : union.getAreas())
    System.out.println("Area " + area);

boolean overlaps = a.isIntersecting(worksheet.get("B2:D4"));
boolean containsB2 = a.contains(1, 1);
IRowRange rows = worksheet.get("B2:C3").getEntireRows();          // rows 2:3
IColumnRange columns = worksheet.get("B2:C3").getEntireColumns(); // columns B:C
System.out.println(common + " " + rest + " " + shifted + " " + resized + " " + cover + " "
    + overlaps + " " + containsB2 + " " + rows.getCount() + " " + columns.getCount());
```

For a multi-area range, the bounds and `getRowCount()`/`getColumnCount()` describe the bounding rectangle; `getCellCount()` (a `long`) counts cells in all areas. `resize`, `copyFrom`, `moveTo`, `getEntireRows`, and `getEntireColumns` throw `InvalidOperationException` on a multi-area range. `offset` past the sheet edge throws `ArgumentOutOfRangeException`. `A1` union `A2` is not `equals` to `A1:A2` (different areas).

## Data Range, Used Range, and Search

There is no Find/Search API. Iterate the data range and compare values.

```java
try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
     Workbook book = new Workbook(input)) {
    Worksheet sales = book.getWorksheets().get("Sales");
    if (sales == null)
        throw new IllegalStateException("The workbook has no 'Sales' worksheet.");

    ICellRange data = sales.getDataRange(); // cells with values or formulas
    ICellRange used = sales.getUsedRange(); // also formatted cells
    System.out.println("Data: " + data + ", used: " + used + ", F has data: " + sales.get("F:F").getHasData());

    book.calculate(); // so formula results are current
    for (Cell cell : data) {
        CellValue value = cell.getValue();
        if (value.getType() == CellValueType.TEXT && value.getTextValue().equalsIgnoreCase("mouse"))
            System.out.println("Found at " + sales.getRange(cell.getRowIndex(), cell.getColumnIndex(), 1, 1));
    }
}
```

On an empty sheet, `getDataRange()` and `getUsedRange()` return `A1`, not `null`: check `getHasData()`. Range iteration also returns formatted cells without a value (check `getValue().getIsEmpty()`). `cells.getCount()` is the number of stored cells, not the sheet size.

## Copy, Move, and Clear

```java
cells.get("A1").setValue(CellValue.fromNumeric(10));
cells.get("A2").setValue(CellValue.fromNumeric(20));
cells.get("B1").setFormula("=A1*2");
cells.get("B2").setFormula("=A2*2");
worksheet.getColumns().get("A").setWidth(30.0);

// Copy everything; formulas adjust relative references. The target can be the top-left cell.
worksheet.get("D1").copyFrom(worksheet.get("A1:B2"));
// Values only (formula results). Calculate first: uncalculated formula cells paste as EMPTY.
workbook.calculate();
worksheet.get("G1").copyFrom(worksheet.get("A1:B2"), CopyContentType.VALUES);
// ALL does not include column widths: add the flag
worksheet.get("J1").copyFrom(worksheet.get("A1:B2"),
    CopyContentType.fromValue(CopyContentType._ALL | CopyContentType._COLUMN_WIDTHS));

// Move; formulas that point at moved cells follow them
cells.get("M1").setFormula("=B1+1");
worksheet.get("A1:B2").moveTo(worksheet.get("A10"));
System.out.println(cells.get("M1").getFormula() + " " + cells.get("H1").getValue()); // =B10+1 20

worksheet.get("D1:E2").clear(ClearContentType.VALUES);  // values and formulas; formatting stays
worksheet.get("G1:H2").clear(ClearContentType.fromValue(ClearContentType._VALUES | ClearContentType._FORMATS));
worksheet.get("J1:K2").clear();                          // ALL
```

`CopyContentType`: `FORMULAS`, `VALUES`, `NUMBER_FORMATS`, `BORDERS`, `FORMATS`, `COMMENTS`, `COLUMN_WIDTHS`, `DATA_VALIDATIONS`, `HYPERLINKS`, `ALL`. `ClearContentType`: `VALUES`, `FORMATS`, `COMMENTS`, `HYPERLINKS`, `DATA_VALIDATIONS`, `ALL`. The `copyFrom` source can be on another sheet or in another workbook; a target that is a multiple of the source size is filled by repeating the source. `clear` splits merged cells in the range and throws `InvalidOperationException` if the range covers only part of a merged range: unmerge first.

## Insert and Delete Cells

```java
for (int row = 0; row < 3; row++)
    for (int column = 0; column < 3; column++)
        cells.get(row, column).setValue(CellValue.fromNumeric(row * 3 + column + 1));
cells.get("E1").setFormula("=B2");

// Insert empty B2:C2 and shift cells down (rowIndex, columnIndex, rowCount, columnCount, mode, format)
worksheet.insertCells(1, 1, 1, 2, InsertCellsMode.SHIFT_CELLS_DOWN, InsertFormatMode.SAME_AS_PREVIOUS);
System.out.println(cells.get("E1").getFormula());     // =B3: references follow shifted cells
// Delete A1 and shift the rest of row 1 to the left
worksheet.deleteCells(0, 0, 1, 1, DeleteCellsMode.SHIFT_CELLS_LEFT);
System.out.println(cells.get("D1").getFormula());     // =B3 (E1 moved to D1)
```

Overloads without `mode` shift cells down (insert) or up (delete); overloads without `format` use `SAME_AS_PREVIOUS`. `InsertFormatMode`: `SAME_AS_PREVIOUS`, `SAME_AS_NEXT`, `NONE`. Formulas that point at deleted cells become `#REF!`. Inserting cells that would push data past the last row or column throws `InvalidOperationException`. `Cell` and `ICellRange` objects keep their position, not their content: after an insert, the `Cell` object for B2 shows whatever moved into B2. Whole rows and columns: [worksheets-rows-columns.md](worksheets-rows-columns.md).

## Merge and Unmerge Cells

```java
cells.get("A1").setValue(CellValue.fromText("Quarterly Sales"));

worksheet.mergeCells(worksheet.get("A1:D1"));                         // MergeCellsMode.BOUNDING_RANGE
worksheet.mergeCells(worksheet.get("A3:D4"), MergeCellsMode.BY_ROWS); // A3:D3 and A4:D4
worksheet.unmergeCells(worksheet.get("A4"));                          // splits every merge that intersects A4

for (ICellRange merged : worksheet.getMergedCells())
    System.out.println(merged);
ICellRange owner = worksheet.getMergedCells().getMergedRange(0, 2);   // A1:D1 (contains C1); null if not merged
boolean isMerged = cells.get("B1").getIsMerged();
System.out.println(owner + " " + isMerged + " " + worksheet.get("A1:D4").getMergedRanges());
```

Merging keeps the top-left value and clears the other cells. A target that intersects merged ranges is expanded to include them (B2:C3 merged, then merging C3:D4 gives B2:D4). Merging a single cell does nothing. `getMergedCells()` is read-only: use `mergeCells`/`unmergeCells`.

## Defined Names

`workbook.getDefinedNames()` holds workbook-scoped names; `worksheet.getDefinedNames()` holds names scoped to that sheet. They are separate collections: the workbook collection does not list sheet-scoped names. The same name may exist in both; formulas on that sheet use the sheet-scoped one, other sheets use the workbook one or qualify it (`=Sheet1!TaxRate`).

```java
cells.get("A2").setValue(CellValue.fromNumeric(120));
cells.get("A3").setValue(CellValue.fromNumeric(80));
cells.get("D1").setValue(CellValue.fromNumeric(0.2));

IDefinedNameCollection names = workbook.getDefinedNames();
names.add("Prices", worksheet.get("A2:A4"));                     // RefersTo: =Sheet1!$A$2:$A$4
worksheet.getDefinedNames().add("TaxRate", worksheet.get("D1")); // sheet scope
names.add("Discount", "=0.05");                                  // a constant (text RefersTo)
names.add(new DefinedName("Archive", "=Sheet1!$F$1:$F$10", "Old rows", false)); // comment, hidden

cells.get("E1").setFormula("=SUM(Prices)*TaxRate*(1-Discount)");
workbook.calculate();
System.out.println(cells.get("E1").getValue()); // 38

// Look up defensively: get(name) throws KeyNotFoundException for an unknown name
if (!names.contains("Prices"))
    throw new IllegalStateException("Defined name 'Prices' is missing.");
ICellRange prices = names.getRange("Prices"); // null when the name is a constant or formula
if (prices != null)
    prices.applyFont(new FontFormat().withBold(true));

// DefinedName is immutable: change a copy and put it back
DefinedName current = names.get("Prices");
names.set("Prices", current.withRefersTo("=Sheet1!$A$2:$A$10").withComment("Unit prices"));
names.rename("Prices", "UnitPrices");                // formulas that use the name are updated
System.out.println(cells.get("E1").getFormula());    // =SUM(UnitPrices)*TaxRate*(1-Discount)

try {
    names.add("unitprices", "=Sheet1!$B$1");          // names are case-insensitive
} catch (com.devexpress.system.InvalidOperationException e) {
    System.out.println(e.getMessage());               // Duplicate defined names are not allowed.
}

for (DefinedName name : names)
    System.out.println(name.getName() + " = " + name.getRefersTo() + " visible=" + name.getVisible());
names.remove("Archive");                              // false if the name does not exist
```

| Situation | Result |
|---|---|
| `add`/`rename` to a name that exists in the same collection (any case) or matches a table name | `InvalidOperationException` "Duplicate defined names are not allowed." |
| Name that reads as a reference (`A1`, `R1C1`, `R`, `C`) or starts with a digit; spaces or punctuation | `ArgumentException` (name rules: 1-255 characters, starts with a letter, `_`, or `\`, then letters, digits, `.`, `_`; no `_xlnm.` prefix) |
| RefersTo `null`, `""`, or `"="`; comment over 255 characters | `ArgumentException` |
| `get(name)`, `getRange(name)`, `set(name, ...)`, `rename(name, ...)` with an unknown name | `KeyNotFoundException` |
| `remove(name)` with an unknown name | returns `false` |
| Formula that uses a removed or unknown name | `#NAME?` after `calculate()` |

Other members: `get(int)`, `getCount()`, `indexOf(name)`, `removeAt(int)`, `clear()`. A multi-area name (`add("Sales", r1.union(r2))`) has `RefersTo` like `=Sheet1!$B$2:$B$5,Sheet1!$D$2:$D$5`; `getRange` returns all areas (`getAreas()`). `worksheet.get("Name")` resolves names that refer to a range on that sheet; for other names it throws `ArgumentException`.

## Gotchas

- `getRange(row, column, rowCount, columnCount)` takes counts, not end indexes: `getRange(0, 0, 2, 3)` is `A1:C2`.
- `Worksheet.get("Sheet1!A1")` throws `ArgumentException`; use `workbook.getRange(...)`.
- Formula results, `getCellDisplayText`, and `getDateValue` on formula cells need `workbook.calculate()` first.
- Typed getters throw `InvalidOperationException` on a type mismatch, including on empty cells: check `getType()` first.
- `ICellRange.getValue()` returns `null` for mixed values and `CellValue.EMPTY` when all cells are empty.
- `setDateValue(Instant)` is UTC: use `LocalDate.atStartOfDay(ZoneOffset.UTC)`.
- Hyperlinks, cell comments, data validation, and conditional formatting have no API; only the `CopyContentType`/`ClearContentType` flags copy or remove them.
