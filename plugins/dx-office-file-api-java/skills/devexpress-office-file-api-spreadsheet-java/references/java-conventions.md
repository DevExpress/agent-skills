# Java Conventions of the Spreadsheet Document API

## When you need to:
- Write code from a .NET `DevExpress.Docs.Spreadsheet` sample or from memory of the .NET API
- Find the Java name of a property, indexer, enum value, or flag combination
- Iterate sheets, cells, tables, and names; catch the API's exceptions
- Write dates and colors

The Java API is generated from the .NET `DevExpress.Docs.Spreadsheet` API. Classes have the same names, but members follow Java conventions. It is **not** the legacy `DevExpress.Spreadsheet` API (`IWorkbook`, `Range`, `LoadDocument`): code from that API does not compile. When a name is not in this skill, check the class before you use it: the compiler error lists the candidates, and `javap -cp <classpath> com.devexpress.docs.spreadsheet.<Class>` prints every public member.

## Packages

| Package | Contains |
|---|---|
| `com.devexpress.docs.spreadsheet` | `Workbook`, `Worksheet`, `ChartSheet`, `Cell`, `ICellRange`, `CellValue`, formats, styles, tables, filters, shapes, `Chart`, `ChartEx`, load/save/protection options |
| `com.devexpress.docs.spreadsheet.exports` | `PdfExportOptions` |
| `com.devexpress.docs.pdf` | PDF export types: `PdfACompatibility`, `PdfUACompatibility`, `EncryptionOptions` (PDF passwords; the `com.devexpress.docs.office` one encrypts the workbook file), `SignatureOptions` |
| `com.devexpress.docs.office` | Shared Office model: `EncryptionOptions`, `EncryptionType`, `HashAlgorithmType`, `Theme`, chart views, series, axes, `ChartDataReference`, security handler types |
| `com.devexpress.docs` | `SecurityLoadingLimitExceededException`, `OfficeImage` |
| `com.devexpress.drawing` | `DXImage` (pictures) |
| `com.devexpress.system` | `JavaException`, `InvalidOperationException`, `ArgumentException`, `ArgumentOutOfRangeException` |

Spreadsheet colors are `CellColor` (`CellColor.fromRgb(68, 114, 196)`), not `java.awt.Color`. Do not import `java.awt.*`: its `Color` and `Shape` clash with DevExpress types.

## Names

| .NET | Java |
|---|---|
| `workbook.Worksheets[0]`, `workbook.Worksheets["Sales"]` | `workbook.getWorksheets().get(0)`, `workbook.getWorksheets().get("Sales")` (`null` if missing) |
| `worksheet["A1:D5"]` | `worksheet.get("A1:D5")` |
| `worksheet.Cells["A1"]`, `worksheet.Cells[0, 1]` | `worksheet.getCells().get("A1")`, `worksheet.getCells().get(0, 1)` |
| `cell.Value = CellValue.FromNumeric(5)` | `cell.setValue(CellValue.fromNumeric(5))` |
| `cell.Value.NumericValue`, `cell.Value.Type` | `cell.getValue().getNumericValue()`, `cell.getValue().getType()` |
| `cell.Formula = "=A1*2"` | `cell.setFormula("=A1*2")` |
| `range.ApplyFont(font.WithBold(true))` | `range.applyFont(font.withBold(true))` |
| `worksheet.Columns["A"].Width = 14` | `worksheet.getColumns().get("A").setWidth(14.0)` (`Double`) |
| `worksheet.IsProtected` | `worksheet.getIsProtected()` (not `isProtected()`) |
| `workbook.Calculate()` | `workbook.calculate()` |
| `workbook.Save(stream, DocumentFormat.Xlsx)` | `workbook.save(stream, DocumentFormat.XLSX)` |
| `CellValueType.Numeric`, `SheetVisibility.VeryHidden` | `CellValueType.NUMERIC`, `SheetVisibility.VERY_HIDDEN` |
| `using (var workbook = new Workbook())` | `try (Workbook workbook = new Workbook())` |
| `new LoadOptions { Password = p }` | `LoadOptions o = new LoadOptions(); o.setPassword(p);` |

Enum constants are `UPPER_SNAKE_CASE`; `toString()` prints the .NET name (`CellValueType.NUMERIC` prints `Numeric`).

## Flag Enums

.NET `[Flags]` enums (`WorksheetProtectionPermissions`, `WorkbookProtectionMode`, `WorkbookInspectOptions`, `CopyContentType`, `ClearContentType`, `CellReferenceOptions`) are Java enums with an integer value. Combine values with `|` on `getValue()` (or on the `_NAME` integer constants) and convert back with `fromValue`. Test a flag with `&`.

```java
WorksheetProtectionPermissions permissions = WorksheetProtectionPermissions.fromValue(
        WorksheetProtectionPermissions.DEFAULT.getValue() | WorksheetProtectionPermissions.SORT.getValue());
boolean canSort = (permissions.getValue() & WorksheetProtectionPermissions._SORT) != 0;

WorkbookInspectOptions inspect = WorkbookInspectOptions.fromValue(
        WorkbookInspectOptions._ALL_METADATA | WorkbookInspectOptions._ALL_HIDDEN_CONTENT);
System.out.println(canSort + " " + inspect.getValue());
```

## Collections

Most collections are `Iterable` with `getCount()`, `get(index)`, `get(name)`, `contains`, `indexOf`, `add`, `insert`, `remove`, `removeAt`, and `move`: `getSheets()`, `getWorksheets()`, `getChartSheets()`, `getDefinedNames()`, `getStyles()`, `getTableStyles()`, `getProtectedRanges()`, `getCells()`. A few are `java.util.List` and use `size()`: `getTables()`, table columns, `getShapes()`. Use a for-each loop for both kinds. Iterating a range skips empty cells: to visit every position, loop over row and column indexes with `cells.get(row, column)`.

```java
for (Sheet sheet : workbook.getSheets())                      // worksheets and chart sheets, in tab order
    System.out.println(sheet.getName() + " " + sheet.getVisibility());
System.out.println("Worksheets: " + workbook.getWorksheets().getCount()
        + ", tables on the first sheet: " + worksheet.getTables().size());

for (Cell cell : worksheet.get("A1:B2"))                      // only cells that exist (have content or formatting), row by row
    System.out.println(cell.getRowIndex() + "," + cell.getColumnIndex() + " " + cell.getValue());
```

Lookups by name return `null` when nothing matches: `getWorksheets().get(name)`, `getTables().get(name)`, `getStyles().get(name)`. Check the result and throw a clear exception. **`getDefinedNames().get(name)` throws** `KeyNotFoundException` (`com.devexpress.system.collections.generic`) instead: call `contains(name)` first.

For the first and last item use `get(0)` and `get(getCount() - 1)` (`size() - 1` for lists): `getFirst()` and `getLast()` exist only on Java 21 and later.

## Dates

`cell.setDateValue(Instant)` stores the instant as a UTC date and time. Build the instant in UTC, or a local midnight becomes the previous day in time zones east of UTC:

```java
cells.get("A1").setDateValue(LocalDate.of(2026, 3, 1).atStartOfDay(ZoneOffset.UTC).toInstant());
cells.get("A1").getFormat().setNumberFormat(new NumberFormat("yyyy-mm-dd"));
Instant stored = cells.get("A1").getDateValue();
LocalDate date = LocalDate.ofInstant(stored, ZoneOffset.UTC);   // read it back in UTC too
System.out.println(date);                                        // 2026-03-01
```

A date cell holds a number (the serial date): `getValue().getType()` is `NUMERIC`. When the cell has the General format, `setDateValue` applies a short date format (`mm-dd-yy`); set your own format for any other display.

## Exceptions

| Situation | Exception |
|---|---|
| A file cannot be loaded (corrupt, wrong password, unknown format) | `com.devexpress.system.JavaException` "Cannot load the document."; `getCause()` holds the reason |
| A formula has a syntax error | `com.devexpress.system.ArgumentException` "Formula is incorrect..." |
| A duplicate or invalid name, an operation the current state does not allow | `com.devexpress.system.InvalidOperationException` |
| A load limit is exceeded | `com.devexpress.docs.SecurityLoadingLimitExceededException` |
| `getDefinedNames().get(name)` / `getRange(name)` with an unknown name | `com.devexpress.system.collections.generic.KeyNotFoundException` |
| A typed getter on a value of another type (`getNumericValue()` on text or an empty cell) | `InvalidOperationException` "The cell value type is Text, but Numeric is expected." |

All are unchecked (`RuntimeException`). Catch them where you can report a useful message, for example around loading files that users upload.

## Streams, Channels, and Resources

- `Workbook` implements `AutoCloseable`. Use try-with-resources.
- Constructors, `save`, and `exportToPdf` accept `InputStream`/`OutputStream`, `ReadableByteChannel`/`WritableByteChannel`, and `byte[]` (`save()` and `exportToPdf()` without a stream return `byte[]`).
- **`Workbook` does not close the input stream or channel.** Close it yourself; on Windows an open stream keeps the file locked.
- Declare `throws Exception` (or handle `IOException`) in methods that open files.

## Threads

Use each `Workbook` from one thread at a time. To process files in parallel, give each task its own `Workbook` and streams. Shut the executor down in `finally` so a failed task does not leave work running:

```java
static void convertAll(List<Path> files, Path outputFolder) throws Exception {
    Files.createDirectories(outputFolder);
    ExecutorService pool = Executors.newFixedThreadPool(Math.min(4, Runtime.getRuntime().availableProcessors()));
    try {
        List<Future<?>> tasks = new ArrayList<>();
        for (Path file : files) {
            tasks.add(pool.submit(() -> {
                String name = file.getFileName().toString().replaceFirst("(?i)\\.xlsx$", "") + ".pdf";
                try (InputStream input = Files.newInputStream(file);
                     Workbook workbook = new Workbook(input);
                     OutputStream pdf = Files.newOutputStream(outputFolder.resolve(name))) {
                    workbook.exportToPdf(pdf);
                }
                return null;
            }));
        }
        for (Future<?> task : tasks)
            task.get();                                   // rethrows the first failure
    } finally {
        pool.shutdownNow();                               // cancel queued tasks after a failure
        if (!pool.awaitTermination(1, TimeUnit.MINUTES))
            System.err.println("Some conversions did not stop in time.");
    }
}
```

Requires `import java.util.concurrent.*;`. A failed export can leave a partial PDF: write to a temporary name and rename it after success if other systems read the folder.

## Common Compiler Errors

| Error | Fix |
|---|---|
| `cannot find symbol: method Cells()` / `Range` / `LoadDocument` | Legacy or .NET names: `getCells()`, `get("A1:B2")`, `new Workbook(stream)` |
| `incompatible types: String cannot be converted to Worksheet` on `getWorksheets().add("Name")` | `getWorksheets().add(new Worksheet("Name"))` |
| `incompatible types: int cannot be converted to Double` on `setWidth` | Pass a `double`: `setWidth(14.0)` |
| `cannot find symbol: method fromDateTime` on `CellValue` | `cell.setDateValue(instant)` |
| `cannot find symbol: variable ONE_CELL` on `ShapeAnchorType` | `ABSOLUTE`, `TOP_LEFT_CELL`, or `TWO_CELLS` |
| `bad operand types for binary operator '|'` on flag enums | Combine `getValue()` integers, then `fromValue(...)` |
| `cannot find symbol: method getFirst()` | `get(0)` (Java 17) |
| `reference to Color is ambiguous` | Remove `import java.awt.*;`; use `CellColor` |
