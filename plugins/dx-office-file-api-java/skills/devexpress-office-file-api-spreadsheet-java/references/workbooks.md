# Workbooks: Create, Load, Save, CSV, Merge, and Document Properties

## When you need to:
- Create a workbook, or open XLSX, XLSM, XLSB, XLS, XLTX, XLTM, XLT, XML Spreadsheet 2003, CSV, or text files from a stream, channel, or `byte[]`
- Save a workbook in a specific format, or calculate formulas on load or before save
- Load or save CSV/text files with a custom delimiter, culture, or encoding, import CSV data into an existing worksheet, or write CSV that is safe to open in Excel
- Merge workbooks, append sheets to a workbook, or split a workbook into one file per sheet
- Read or write document properties (title, author, custom properties), the active sheet, or the "read-only recommended" flag

## Concept

`Workbook` (`com.devexpress.docs.spreadsheet`) is the document and implements `AutoCloseable`. It loads from an `InputStream`, a `ReadableByteChannel`, or a `byte[]`, and saves to an `OutputStream`, a `WritableByteChannel`, or returns a `byte[]`. There are no file-path overloads. **`Workbook` does not close streams or channels you pass to it**: declare them in the same try-with-resources.

`workbook.getSheets()` contains all sheets in tab order (worksheets and chart sheets); `getWorksheets()` and `getChartSheets()` contain sheets of one type. A new workbook has one worksheet, `Sheet1`; a workbook must always keep at least one visible sheet.

Encryption, load passwords, load limits, and removing macros and external links from uploaded files: [security.md](security.md). Treat every loaded file as untrusted input.

## Load a Workbook

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.channels.*;
import java.nio.file.*;

public class LoadWorkbooks {
    public static void main(String[] args) throws Exception {
        // 1. Stream: the format is detected from the content
        try (InputStream input = Files.newInputStream(Path.of("Document.xlsx"));
             Workbook workbook = new Workbook(input)) {
            for (Sheet sheet : workbook.getSheets())
                System.out.println(sheet.getName() + " (" + sheet.getType() + ")");
        }

        // 2. Channel with an explicit format
        try (ReadableByteChannel channel = FileChannel.open(Path.of("Document.xlsx"), StandardOpenOption.READ);
             Workbook workbook = new Workbook(channel, DocumentFormat.XLSX)) {
            System.out.println("Worksheets: " + workbook.getWorksheets().getCount());
        }

        // 3. byte[] with LoadOptions: calculate formulas that have no stored result
        LoadOptions options = new LoadOptions();
        options.setDocumentFormat(DocumentFormat.XLSX);
        options.setCalculateOnLoad(true);
        try (Workbook workbook = new Workbook(Files.readAllBytes(Path.of("Document.xlsx")), options)) {
            Worksheet sales = workbook.getWorksheets().get("Sales");
            if (sales == null)
                throw new IllegalStateException("The workbook has no 'Sales' worksheet.");
            System.out.println("B2 = " + sales.getCells().get("B2").getValue());
        }
    }
}
```

| Constructor (each also takes `ReadableByteChannel` or `byte[]` instead of `InputStream`) | Notes |
|---|---|
| `Workbook()` | New workbook with `Sheet1` |
| `Workbook(InputStream)` | Detects XLSX, XLSM, XLSB, XLS, XLT*, XML Spreadsheet 2003 from the content |
| `Workbook(InputStream, DocumentFormat)` | Required for CSV, `TEXT`, and encrypted files |
| `Workbook(InputStream, LoadOptions)` | Format, `setCalculateOnLoad`, `setPassword`, CSV/text options, security limits |

`DocumentFormat` values: `UNDEFINED` (detect), `XLSX`, `XLSM`, `XLSB`, `XLS`, `XLTX`, `XLTM`, `XLT`, `XML_SPREADSHEET_2003`, `CSV`, `TEXT` (tab-delimited). Every value can be loaded and saved.

| `LoadOptions` member | Default | Notes |
|---|---|---|
| `setDocumentFormat(DocumentFormat)` | `UNDEFINED` | Detect from content |
| `setCalculateOnLoad(boolean)` | `false` | Calculates formulas without stored results and files marked "not calculated". Stored results are kept: call `workbook.calculateFull()` to recalculate everything |
| `getCsvOptions()` / `setCsvOptions(CsvLoadOptions)` | new object | Used when the format is `CSV` |
| `getTextOptions()` / `setTextOptions(TextLoadOptions)` | new object | Used when the format is `TEXT` |
| `setPassword`, `setSecurityLoadingLimits`, `setSecurityLoadingOptions`, `setSecurityLoadingHandler` | | [security.md](security.md) |

Load errors are `com.devexpress.system.JavaException` "Cannot load the document." (unchecked); `getCause()` holds the reason:
- CSV/text bytes without a format: `InvalidOperationException` "Cannot determine document format."
- XLSX bytes loaded as `DocumentFormat.XLS`: "The document is corrupted or does not match the specified format."
- A related format loads without an error (XLSX data as `XLSM`, XLS data as `XLT`). `CSV` and `TEXT` load **any** bytes as text (an XLSX file becomes a sheet of garbage text), so do not pass `CSV` for files of unknown type.

## Save a Workbook

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class SaveWorkbooks {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {
            ICellCollection cells = workbook.getWorksheets().get(0).getCells();
            cells.get("A1").setValue(CellValue.fromNumeric(10));
            cells.get("A2").setFormula("=A1*2");

            // Calculate formulas before save: otherwise A2 is saved without a value
            SaveOptions options = new SaveOptions();
            options.setDocumentFormat(DocumentFormat.XLSX);
            options.setCalculateBeforeSave(true);
            try (OutputStream output = Files.newOutputStream(Path.of("output", "Report.xlsx"))) {
                workbook.save(output, options);
            }

            // Other formats: pass the format explicitly
            try (OutputStream output = Files.newOutputStream(Path.of("output", "Report.xls"))) {
                workbook.save(output, DocumentFormat.XLS);
            }
            byte[] xlsb = workbook.save(DocumentFormat.XLSB);   // for example, for an HTTP response
            System.out.println("XLSB bytes: " + xlsb.length);
        }

        try (Workbook check = new Workbook(Files.readAllBytes(Path.of("output", "Report.xlsx")))) {
            System.out.println("A2 = " + check.getWorksheets().get(0).getCells().get("A2").getValue());   // 20
        }
    }
}
```

| Save overload (`OutputStream` or `WritableByteChannel`) | Returns `byte[]` |
|---|---|
| `save(OutputStream)`: always XLSX | `save()`: XLSX |
| `save(OutputStream, DocumentFormat)` | `save(DocumentFormat)` |
| `save(OutputStream, SaveOptions)` | `save(SaveOptions)` |

- `save(OutputStream)` does **not** look at the file name: `Files.newOutputStream(Path.of("a.csv"))` still receives XLSX. Pass the format.
- `SaveOptions`: `setDocumentFormat` (`UNDEFINED` = XLSX), `setCalculateBeforeSave` (`false`), `setCsvOptions`/`getCsvOptions`, `setTextOptions`/`getTextOptions`.
- `setCalculateBeforeSave(true)` calculates formulas with outdated results. To recalculate all formulas, call `workbook.calculateFull()` before save.
- Without calculation, XLSX, XLSM, XLTX, XLTM, and XLSB files are marked "not calculated" (Excel recalculates on open). XLS, XML Spreadsheet 2003, CSV, and text cannot store the mark: a formula that was never calculated is written as an empty value.
- Save to a new file, not over the file you loaded.

## Load CSV and Text Files

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;
import java.util.Locale;

public class LoadCsv {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));

        // prices-de.csv: "Code;Product;Price;Updated" / "007;Chai;18,5;31.12.2026" ...
        CsvLoadOptions csv = new CsvLoadOptions();
        csv.setDelimiter(';');
        csv.setCulture(Locale.GERMANY);                       // decimal comma, dd.MM.yyyy dates
        csv.getColumnTypes().put(0, ColumnDataType.TEXT);     // keep "007" as text (zero-based file column)

        LoadOptions options = new LoadOptions();
        options.setDocumentFormat(DocumentFormat.CSV);        // required: CSV is never detected
        options.setCsvOptions(csv);

        try (InputStream input = Files.newInputStream(Path.of("prices-de.csv"));
             Workbook workbook = new Workbook(input, options)) {
            Worksheet worksheet = workbook.getWorksheets().get(0);
            ICellCollection cells = worksheet.getCells();
            System.out.println(cells.get("A2").getValue() + " " + cells.get("A2").getValue().getType());   // 007 Text
            System.out.println(cells.get("C2").getValue().getNumericValue());                              // 18.5
            System.out.println(cells.get("D2").getDateValue());                                            // 2026-12-31T00:00:00Z

            // Import the same file again into this worksheet at F1, without the header row
            csv.setStartRow(1);
            try (InputStream more = Files.newInputStream(Path.of("prices-de.csv"))) {
                ICellRange imported = worksheet.importData(more, csv, "F1");
                System.out.println("Imported " + imported + ", rows: " + imported.getRowCount());   // F1:I3, rows: 3
            }

            try (OutputStream output = Files.newOutputStream(Path.of("output", "prices.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }
    }
}
```

`CsvLoadOptions` and `TextLoadOptions` extend `DelimitedTextLoadOptions` and have the same members and defaults:

| Member | Default | Notes |
|---|---|---|
| `setDelimiter(Character)` | `null` | `null` detects the delimiter from the content |
| `setTextQualifier(char)` | `'"'` | |
| `setEncoding(Charset)` / `setAutoDetectEncoding(boolean)` | `null` / `true` | |
| `setCulture(Locale)` | invariant (`Locale.ROOT`) | Parses numbers and dates. With the invariant culture, `18,5` stays text |
| `setDetectValueTypes(boolean)` | `true` | `false` loads every value as text |
| `getColumnTypes()` | empty `Map<Integer, ColumnDataType>` | `GENERAL`, `NUMBER`, `DATE_TIME`, `BOOLEAN`, `TEXT` per zero-based column |
| `setImportFormulas(boolean)` | `false` | `true` turns values that start with `=` into formulas. Keep `false` for files you did not create |
| `setStartRow(int)` / `setMaxRowCount(Integer)` | `0` / `null` | Rows to skip / maximum rows to load |
| `setTrimBlanks(boolean)` | `false` | Trim leading and trailing spaces |

- `Worksheet.importData(InputStream | ReadableByteChannel | byte[], DelimitedTextLoadOptions[, String topLeft])` returns the range that received data. Without `topLeft`, data goes to A1.
- A loaded CSV/text file becomes one worksheet named `Sheet1`.

## Save a Worksheet to CSV or Text

A CSV/text file stores one worksheet. If the workbook has more than one worksheet, set `setWorksheet` or `setRange`; otherwise `save` throws `InvalidOperationException` "The workbook contains 2 worksheets. A delimited text file can store a single worksheet...".

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

public class SaveCsv {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {
            Worksheet products = workbook.getWorksheets().get(0);
            products.setName("Products");
            ICellCollection cells = products.getCells();
            cells.get("A1").setValue(CellValue.fromText("Product"));
            cells.get("B1").setValue(CellValue.fromText("Price"));
            cells.get("C1").setValue(CellValue.fromText("Price x2"));
            cells.get("A2").setValue(CellValue.fromText("Chai"));
            cells.get("B2").setValue(CellValue.fromNumeric(18.5));
            cells.get("C2").setFormula("=B2*2");
            workbook.getWorksheets().add(new Worksheet("Notes"));

            CsvSaveOptions csv = new CsvSaveOptions();
            csv.setWorksheet(products);        // required: the workbook has two worksheets
            csv.setDelimiter(';');
            csv.setWritePreamble(true);        // UTF-8 BOM, so Excel detects the encoding

            SaveOptions options = new SaveOptions();
            options.setDocumentFormat(DocumentFormat.CSV);
            options.setCalculateBeforeSave(true);   // otherwise C2 is written empty
            options.setCsvOptions(csv);
            try (OutputStream output = Files.newOutputStream(Path.of("output", "products.csv"))) {
                workbook.save(output, options);
            }

            // Tab-delimited text of one range
            SaveOptions text = new SaveOptions();
            text.setDocumentFormat(DocumentFormat.TEXT);
            text.getTextOptions().setRange(products.get("A1:B2"));
            Files.write(Path.of("output", "products.txt"), workbook.save(text));
        }
        System.out.println(Files.readString(Path.of("output", "products.csv"), StandardCharsets.UTF_8).strip());
    }
}
```

`CsvSaveOptions` and `TextSaveOptions` extend `DelimitedTextSaveOptions`:

| Member | Default | Notes |
|---|---|---|
| `setWorksheet(Worksheet)` / `setRange(ICellRange)` | `null` | Required when the workbook has several worksheets |
| `setDelimiter(char)` | `','` (CSV), tab (text) | |
| `setTextQualifier(char)` / `setQuotationMode(TextQuotationMode)` | `'"'` / `AUTO` | `AUTO`, `ALWAYS`, `NEVER` |
| `setEncoding(Charset)` / `setWritePreamble(boolean)` | UTF-8 / `false` | |
| `setCulture(Locale)` | invariant | `Locale.GERMANY` writes `1234,5` |
| `setExportFormulas(boolean)` | `false` | `true` writes `=A1*2` instead of the result |
| `setExportFormattedValues(boolean)` | `true` | Writes the displayed text (number formats applied) |
| `setSkipHiddenRows` / `setSkipHiddenColumns` | `false` | |
| `setRepeatMergedCellValues(boolean)` | `false` | Write the merged value into every cell of a merged range |
| `setTrimLeadingEmptyRowsAndColumns(boolean)` | `true` | |
| `setNewlineAfterLastRow(boolean)` | `false` | |

### CSV from Untrusted Data

When the CSV will be opened in Excel, text that starts with `=`, `+`, `-`, or `@` can run as a formula there (CSV or formula injection). The API writes such text as is: a cell with the text `=1+2` becomes the CSV field `=1+2`. If cells contain user-entered text, neutralize it before you save:

```java
import com.devexpress.docs.spreadsheet.*;

import java.nio.charset.StandardCharsets;

public class SafeCsv {
    public static void main(String[] args) throws Exception {
        try (Workbook workbook = new Workbook()) {
            Worksheet worksheet = workbook.getWorksheets().get(0);
            worksheet.getCells().get("A1").setValue(CellValue.fromText("=1+2"));       // user input
            worksheet.getCells().get("A2").setValue(CellValue.fromText("@SUM(A1)"));
            worksheet.getCells().get("A3").setValue(CellValue.fromNumeric(-5));

            neutralizeCsvFormulas(worksheet);
            String csv = new String(workbook.save(DocumentFormat.CSV), StandardCharsets.UTF_8);
            System.out.println(csv);                         // '=1+2, '@SUM(A1), -5 (one per line)
            if (!csv.startsWith("'=1+2"))
                throw new IllegalStateException("The text was not neutralized.");
        }
    }

    // Prefixes risky text with an apostrophe, so Excel shows it as text.
    // CellValue.fromText removes ONE leading apostrophe (as Excel does when you type 'text),
    // so pass two to keep one in the cell and in the CSV.
    static void neutralizeCsvFormulas(Worksheet worksheet) {
        for (Cell cell : worksheet.getUsedRange()) {
            CellValue value = cell.getValue();
            if (value.getType() != CellValueType.TEXT)
                continue;                                    // numbers such as -5 stay numbers
            String text = value.getTextValue();
            if (!text.isEmpty() && "=+-@\t\r".indexOf(text.charAt(0)) >= 0)
                cell.setValue(CellValue.fromText("''" + text));
        }
    }
}
```

- Run it on the workbook you only use for the export: the apostrophe stays in the cell values. Formula cells whose result is risky text become plain text; call `workbook.calculate()` first.
- `CellValue.fromText("'=1+2")` stores `=1+2` (the single apostrophe is removed), so a one-apostrophe prefix does not protect anything.
- When you load CSV, formulas are not imported by default (`getImportFormulas()` is `false`): `=1+2` stays text.

## Merge, Append, and Extract Sheets

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class CombineWorkbooks {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (InputStream firstInput = Files.newInputStream(Path.of("first.xlsx"));
             InputStream secondInput = Files.newInputStream(Path.of("second.xlsx"));
             Workbook first = new Workbook(firstInput);
             Workbook second = new Workbook(secondInput)) {

            // New workbook with copies of all sheets, in argument order
            try (Workbook merged = Workbook.merge(first, second)) {
                for (Sheet sheet : merged.getSheets())
                    System.out.print(sheet.getName() + "; ");       // Sales; Summary; Sales (2); Summary (2);
                System.out.println();
                merged.getDocumentProperties().setTitle("Combined Report");   // merge does not copy properties
                merged.calculate();                                            // merge marks formulas as not calculated
                try (OutputStream output = Files.newOutputStream(Path.of("output", "merged.xlsx"))) {
                    merged.save(output, DocumentFormat.XLSX);
                }
            }

            // One file per sheet: indexes refer to getSheets() (worksheets and chart sheets)
            for (int i = 0; i < first.getSheets().getCount(); i++) {
                Path file = Path.of("output", "part-" + (i + 1) + ".xlsx");   // do not build paths from sheet names you did not create
                try (Workbook part = first.extract(i);
                     OutputStream output = Files.newOutputStream(file)) {
                    part.calculate();
                    part.save(output, DocumentFormat.XLSX);
                }
            }

            // Extract with options: values instead of references to sheets that are not copied
            first.calculate();                                   // extract does not calculate the source
            WorkbookExtractionOptions options = new WorkbookExtractionOptions();
            options.setReplaceExternalReferencesWithValues(true);
            options.setPreserveDocumentProperties(true);
            options.setUnhideSheets(true);
            try (Workbook summary = first.extract(options, first.getSheets().getCount() - 1);
                 OutputStream output = Files.newOutputStream(Path.of("output", "summary.xlsx"))) {
                summary.save(output, DocumentFormat.XLSX);
            }

            // Copy sheets to the end of an existing workbook
            first.append(second);
            first.calculate();
            System.out.println("Sheets after append: " + first.getSheets().getCount());   // 4
        }
    }
}
```

| Method | Result |
|---|---|
| `static Workbook.merge(Workbook...)` | New workbook. No document properties. `merge()` with no arguments throws `ArgumentException` |
| `append(Workbook...)` | Copies sheets to the end. The target keeps its sheets, styles, workbook-scoped names, and document properties. On failure it throws `JavaException` and leaves the target unchanged |
| `extract(int...)` / `extract(WorkbookExtractionOptions, int...)` | New workbook with the sheets in index order. Gets theme, culture, and calculation settings; not workbook protection or encryption. Worksheet protection is kept |

| `WorkbookExtractionOptions` | Default | Effect |
|---|---|---|
| `setUnhideSheets(boolean)` | `false` | Make copied hidden sheets visible |
| `setReplaceExternalReferencesWithValues(boolean)` | `false` | Formulas that refer to sheets not copied become their current values (calculate the source first). Otherwise they become external references to the source file |
| `setPreserveDocumentProperties(boolean)` | `false` | Copy document properties |

Name conflicts in `merge`/`append`:
- Sheet names (case-insensitive): the copy is renamed `Sheet1 (2)`, shortened to 31 characters; formulas follow the renamed sheet (`='Sheet1 (2)'!A1*2`).
- Workbook-scoped defined name with a different definition: the target keeps its name; the source name becomes worksheet-scoped on each copied sheet.
- Cell style with the same name: the source style is added under a unique name (`Header 2`); copied cells keep their formatting.
- Custom table style with the same name: copied tables use the target style. Table with the same name: the copy gets a unique name.

Traps:
- `merge`, `append`, and `extract` mark all formulas in the result as not calculated (including the target's existing sheets after `append`): formula cells are empty until `calculate()`.
- `extract` of only hidden sheets throws `InvalidOperationException` "A workbook must contain at least one visible sheet." unless `setUnhideSheets(true)`. A wrong index throws `ArgumentOutOfRangeException` "The sheet index 9 is out of allowed range (0 to 2).".

## Document Properties

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.math.BigDecimal;
import java.nio.file.*;
import java.util.Map;

public class DocumentPropertiesSample {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {
            DocumentProperties properties = workbook.getDocumentProperties();
            properties.setTitle("Sales Report");
            properties.setAuthor("Finance Team");
            properties.setSubject("Annual sales");
            properties.setKeywords("sales; 2026");
            properties.setCompany("Contoso");
            properties.setDocumentRevision("3");   // must be a non-negative whole number
            properties.setVersion("16.0300");     // must be XX.YYYY digits

            // Custom properties: String, boolean, int, double, BigDecimal, Instant
            IDocumentCustomPropertyDictionary custom = properties.getCustomProperties();
            custom.put("Department", new DocumentCustomProperty("Sales"));
            custom.put("Reviewed", new DocumentCustomProperty(true));
            custom.put("Budget", new DocumentCustomProperty(new BigDecimal("1250.75")));   // saved as double
            custom.put("Release", new DocumentCustomProperty("2026-12-31"));              // dates: see the trap below
            custom.remove("Reviewed");

            try (OutputStream output = Files.newOutputStream(Path.of("output", "properties.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }

        try (InputStream input = Files.newInputStream(Path.of("output", "properties.xlsx"));
             Workbook workbook = new Workbook(input)) {
            DocumentProperties properties = workbook.getDocumentProperties();
            System.out.println(properties.getTitle() + " by " + properties.getAuthor() + ", modified " + properties.getModified());
            for (Map.Entry<String, DocumentCustomProperty> entry : properties.getCustomProperties().entrySet())
                System.out.println(entry.getKey() + " (" + entry.getValue().getType() + ") = " + entry.getValue().getValue());
            DocumentCustomProperty department = properties.getCustomProperties().get("department");   // names are case-insensitive
            if (department == null)
                throw new IllegalStateException("The Department property is missing.");
            System.out.println(department.toStringValue());
        }
    }
}
```

Built-in getters/setters: `Title`, `Subject`, `Author`, `Keywords`, `Description`, `LastModifiedBy`, `Category`, `Created`, `Modified`, `Printed` (`Instant`), `ContentStatus`, `DocumentRevision`, `DocumentVersion`, `Application`, `Version`, `Manager`, `Company`, and read-only `getSecurity()` (`DocumentSecurityType`). Strings default to `""`.

- `getCustomProperties()` returns `IDocumentCustomPropertyDictionary` (a `Map<String, DocumentCustomProperty>`, package `com.devexpress.docs.office`). `get` returns `null` for a missing name.
- `DocumentCustomProperty`: `getType()` (`DocumentCustomPropertyValueType`: `STRING`, `BOOLEAN`, `INTEGER`, `DOUBLE`, `DECIMAL`, `DATE_TIME`), `getValue()` (`Object`), and `toStringValue()`, `toBooleanValue()`, `toIntValue()`, `toDoubleValue()`, `toDecimalValue()`, `toDateTimeValue()`. A typed getter for another type throws `InvalidOperationException` "Invalid property type.".
- `setVersion("abc")` throws `FormatException`; `setDocumentRevision("x")` throws `ArgumentException`.
- New workbooks get the current time as `Created` and `Modified`. **`save` overwrites `Modified` with the current time**, even after `setModified`. `Created` keeps the value you set.
- **Trap: `Instant` custom properties are shifted by the JVM's UTC offset when saved** (on a JVM in UTC+4, `2026-12-31T12:00:00Z` reloads as `08:00:00Z`). The built-in date properties are not affected. Store dates as ISO strings, or run the JVM in UTC (`-Duser.timezone=UTC`).
- `PdfExportOptions.setMetadataExportMode` decides whether title, author, subject, and keywords go to PDF metadata ([export-pdf.md](export-pdf.md)).

## Other Workbook Settings

| Member | Default | Notes |
|---|---|---|
| `setActiveSheet(Sheet)` / `getActiveSheet()` | first sheet | The sheet Excel shows on open; saved in the file |
| `setReadOnlyRecommended(boolean)` | `false` | Excel suggests read-only mode on open. Not a protection ([security.md](security.md)) |
| `setCompressImages(boolean)` | `true` | Allows Excel to compress images in the file |
| `setCulture(Locale)` | invariant | Culture for `setCellFormulaLocal` and `getCellDisplayText`. Does not affect PDF export or CSV |
| `getCalculationOptions()` | | Calculation mode and iterations ([formulas.md](formulas.md)) |

```java
worksheet.setName("Data");
Worksheet summary = new Worksheet("Summary");
workbook.getWorksheets().add(summary);
summary.getCells().get("A1").setValue(CellValue.fromText("Open me first"));
workbook.setActiveSheet(summary);
workbook.setReadOnlyRecommended(true);

try (Workbook reloaded = new Workbook(workbook.save(DocumentFormat.XLSX))) {
    System.out.println(reloaded.getActiveSheet().getName() + ", read-only recommended: " + reloaded.getReadOnlyRecommended());   // Summary, true
}
```

## Gotchas

- Formulas are not calculated on load, on assignment, or on save by default. Call `workbook.calculate()` (or set `setCalculateBeforeSave(true)`) before you read results or save CSV.
- `getWorksheets().get("Name")` returns `null` for a missing sheet: check it before use.
- A workbook must keep one visible sheet: removing or hiding the last visible sheet throws `InvalidOperationException`.
- PDF export: [export-pdf.md](export-pdf.md). Encryption and protection: [security.md](security.md).
