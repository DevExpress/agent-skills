# Workbooks: Create, Load, Save, Merge, and Document Properties

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Create a workbook, or open XLSX, XLS, XLSM, XLSB, XLTX, XLT, XLTM, XML Spreadsheet 2003, CSV, or TXT files
- Save a workbook to a stream or a byte array in a specific format
- Calculate formulas when a workbook loads or before it is saved
- Load or save CSV/TXT files with a custom delimiter, culture, or encoding, or import a CSV file into an existing worksheet
- Combine sheets of several workbooks, append sheets to a workbook, or split a workbook into one file per sheet
- Read or write document properties (title, author, custom properties)

## Concept

`Workbook` (namespace `DevExpress.Docs.Spreadsheet`) is the document. It implements `IDisposable`: always use `using`. A workbook loads from a `Stream` or a `byte[]` and saves to a `Stream` or returns a `byte[]`; there are no file-path overloads. `LoadOptions` and `SaveOptions` carry the format, formula calculation flags, and CSV/TXT settings (`CsvOptions`, `TextOptions`). `Workbook.Sheets` contains all sheets (worksheets and chart sheets), `Workbook.Worksheets` and `Workbook.ChartSheets` contain sheets of one type. A new workbook contains one worksheet (`Sheet1`), and a workbook must always keep at least one visible sheet.

Legacy members that do not exist in this API: `LoadDocument`, `SaveDocument`, `Workbook(string path)`, `BeginUpdate`/`EndUpdate`, `Options.Import`/`Options.Export`, document events (`DocumentLoaded`, `BeforeImport`, ...), `IWorkbook`, export to HTML, XPS, or images, and `Worksheet.CopyFrom` between workbooks (use `Append`/`Extract`).

## Create, Load, and Save

```csharp
using DevExpress.Docs.Spreadsheet;
using System.IO;

// Create a workbook and save it to a file stream
using (Workbook workbook = new Workbook()) {
    workbook.Worksheets[0].Cells["A1"].Value = "Hello";
    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}

// Load from a stream (the caller disposes the stream) and save to a byte array
using (FileStream input = File.OpenRead("result.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    workbook.Worksheets[0].Cells["A2"].Value = 42;
    byte[] xlsx = workbook.Save(DocumentFormat.Xlsx);
    File.WriteAllBytes("result_copy.xlsx", xlsx);
}

// Load from a byte array with an explicit format
byte[] buffer = File.ReadAllBytes("result.xlsx");
using (Workbook workbook = new Workbook(buffer, DocumentFormat.Xlsx)) {
    using (FileStream output = File.Create("result.xls"))
        workbook.Save(output, DocumentFormat.Xls);
}
```

| Load | Save |
|---|---|
| `new Workbook()` | `Save(Stream)` - format detected from the `FileStream` file extension, otherwise XLSX |
| `new Workbook(Stream)` / `new Workbook(byte[])` - format detected | `Save(Stream, DocumentFormat)` |
| `new Workbook(Stream, DocumentFormat)` / `new Workbook(byte[], DocumentFormat)` | `Save(Stream, SaveOptions)` |
| `new Workbook(Stream, LoadOptions)` / `new Workbook(byte[], LoadOptions)` | `byte[] Save()`, `byte[] Save(DocumentFormat)`, `byte[] Save(SaveOptions)` |

`DocumentFormat` values: `Undefined` (detect), `Xlsx`, `Xlsm`, `Xlsb`, `Xls`, `Xltx`, `Xltm`, `Xlt`, `XmlSpreadsheet2003`, `Csv`, `Text`.

Format detection: unencrypted XLSX, XLS, and other binary formats are detected from content. CSV/TXT and encrypted XLSX files are detected only from a `FileStream` file extension, so pass the format explicitly when you load them from a `byte[]` or a `MemoryStream`. A wrong or undetectable format throws `Exception` ("Cannot load the document") whose `InnerException` explains the reason.

## Calculate Formulas on Load and Save

The API does not calculate formulas on load or save by default (`LoadOptions.CalculateOnLoad` and `SaveOptions.CalculateBeforeSave` are `false`).

```csharp
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

using (Workbook workbook = new Workbook()) {
    workbook.Worksheets[0].Cells["A1"].Value = 10;
    workbook.Worksheets[0].Cells["A2"].Formula = "=A1*2";

    // Calculate formulas with outdated results before saving
    SaveOptions saveOptions = new SaveOptions() {
        DocumentFormat = DocumentFormat.Xlsx,
        CalculateBeforeSave = true
    };
    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, saveOptions);
}

LoadOptions loadOptions = new LoadOptions() {
    DocumentFormat = DocumentFormat.Xlsx,
    CalculateOnLoad = true   // calculates formulas without stored results and documents marked "not calculated"
};
using (FileStream input = File.OpenRead("result.xlsx"))
using (Workbook workbook = new Workbook(input, loadOptions)) {
    workbook.CalculateFull();   // recalculate every formula, including stored results
    Console.WriteLine(workbook.Worksheets[0].Cells["A2"].Value.NumericValue);   // 20
}
```

If you skip calculation, XLSX/XLSM/XLTX/XLTM/XLSB files are marked as "not calculated" (Excel recalculates them on open). XLS, CSV, and TXT cannot store that mark and keep outdated results (in CSV/TXT, a formula that was never calculated is written as an empty value). See [formulas.md](formulas.md) for `Calculate`, `CalculateFull`, and `CalculationOptions`.

## Load CSV and Text Files

```csharp
using DevExpress.Docs.Spreadsheet;
using System;
using System.Globalization;
using System.IO;

File.WriteAllText("input.csv", "Product;Price\nChai;18,5\nChang;19\n");

LoadOptions loadOptions = new LoadOptions() {
    DocumentFormat = DocumentFormat.Csv,
    CsvOptions = new CsvLoadOptions() {
        Delimiter = ';',                         // null (default) = detect from content
        Culture = new CultureInfo("de-DE"),      // decimal comma
        TrimBlanks = true
    }
};
loadOptions.CsvOptions.ColumnTypes[0] = ColumnDataType.Text;   // keep column A as text (zero-based file column)

using (FileStream input = File.OpenRead("input.csv"))
using (Workbook workbook = new Workbook(input, loadOptions)) {
    Worksheet worksheet = workbook.Worksheets[0];
    Console.WriteLine(worksheet.Cells["B2"].Value.NumericValue);   // 18.5

    // Import another CSV file into an existing worksheet, starting at E1
    CsvLoadOptions importOptions = new CsvLoadOptions() { Delimiter = ';', Culture = new CultureInfo("de-DE"), StartRow = 1 };
    using (FileStream csv = File.OpenRead("input.csv")) {
        CellRange imported = worksheet.Import(csv, importOptions, "E1");
        Console.WriteLine($"Imported {imported.RowCount} rows into {imported}");   // skips the header row
    }

    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}
```

`CsvLoadOptions` and `TextLoadOptions` (both derive from `DelimitedTextLoadOptions`) have the same members:

| Property | Default | Notes |
|---|---|---|
| `Delimiter` (`char?`) | `null` | `null` detects the delimiter |
| `TextQualifier` | `'"'` | |
| `Encoding` / `AutoDetectEncoding` | `null` / `true` | `null` encoding = detect or UTF-8 |
| `Culture` | `CultureInfo.InvariantCulture` | Culture used to parse numbers and dates |
| `DetectValueTypes` | `true` | `false` loads every value as text |
| `ColumnTypes` (get-only dictionary) | empty | Column index to `ColumnDataType` (`General`, `Number`, `DateTime`, `Boolean`, `Text`) |
| `ImportFormulas` | `false` | `true` turns `=...` values into formulas. Never enable it for untrusted files |
| `StartRow` / `MaxRowCount` | `0` / `null` | Rows to skip / maximum rows to load |
| `TrimBlanks` | `false` | |

`Worksheet.Import(Stream or byte[], DelimitedTextLoadOptions, string topLeft)` returns the `CellRange` that received data.

## Save a Worksheet to CSV or Text

A CSV/TXT file stores one worksheet. If the workbook has several worksheets, set `Worksheet` or `Range`; otherwise `Save` throws `InvalidOperationException`.

```csharp
using DevExpress.Docs.Spreadsheet;
using System.IO;

using (Workbook workbook = new Workbook()) {
    Worksheet products = workbook.Worksheets[0];
    products.Name = "Products";
    products.Cells["A1"].Value = "Product";
    products.Cells["B1"].Value = "Price";
    products.Cells["A2"].Value = "Chai";
    products.Cells["B2"].Value = 18;
    products.Cells["C2"].Formula = "=B2*2";
    workbook.Worksheets.Add(new Worksheet("Notes"));

    SaveOptions saveOptions = new SaveOptions() {
        DocumentFormat = DocumentFormat.Csv,
        CalculateBeforeSave = true,              // otherwise C2 is written empty
        CsvOptions = new CsvSaveOptions() {
            Worksheet = products,                // required: the workbook has two worksheets
            Delimiter = ';',
            WritePreamble = true,                // UTF-8 BOM for Excel
            ExportFormattedValues = false        // raw values instead of displayed text
        }
    };
    using (FileStream output = File.Create("products.csv"))
        workbook.Save(output, saveOptions);

    // Tab-delimited text of a range
    SaveOptions textOptions = new SaveOptions() {
        DocumentFormat = DocumentFormat.Text,
        TextOptions = new TextSaveOptions() { Range = products["A1:B2"] }
    };
    File.WriteAllBytes("products.txt", workbook.Save(textOptions));
}
```

`CsvSaveOptions` / `TextSaveOptions` members: `Worksheet`, `Range`, `Delimiter` (`','` for CSV, tab for TXT), `TextQualifier`, `QuotationMode` (`TextQuotationMode.Auto`/`Always`/`Never`), `Encoding` (UTF-8), `WritePreamble` (`false`), `Culture`, `ExportFormulas` (`false`), `ExportFormattedValues` (`true`), `SkipHiddenRows`, `SkipHiddenColumns`, `RepeatMergedCellValues`, `TrimLeadingEmptyRowsAndColumns` (`true`), `NewlineAfterLastRow` (`false`).

## Merge, Append, and Extract Sheets

```csharp
using DevExpress.Docs.Spreadsheet;
using System.IO;

using (Workbook cover = new Workbook())
using (Workbook report = new Workbook()) {
    cover.Worksheets[0].Name = "Cover";
    cover.Worksheets[0].Cells["A1"].Value = "Annual Report";
    report.Worksheets[0].Cells["A1"].Value = 100;
    report.Worksheets.Add(new Worksheet("Summary"));
    report.Worksheets[1].Cells["A1"].Formula = "=Sheet1!A1*2";

    // New workbook with copies of all sheets, in argument order (params Workbook[])
    using (Workbook merged = Workbook.Merge(cover, report)) {
        merged.DocumentProperties.Title = "Annual Report";   // Merge does not copy document properties
        merged.Calculate();                                  // Merge marks all formulas as not calculated
        using (FileStream output = File.Create("merged.xlsx"))
            merged.Save(output, DocumentFormat.Xlsx);
    }

    // Copy sheets to the end of an existing workbook (keeps its properties, styles, names)
    cover.Append(report);
    cover.Calculate();

    // One file per sheet: Extract(params int[] sheetIndexes) indexes Workbook.Sheets
    for (int i = 0; i < report.Sheets.Count; i++) {
        using (Workbook part = report.Extract(i))
        using (FileStream output = File.Create(report.Sheets[i].Name + ".xlsx"))
            part.Save(output, DocumentFormat.Xlsx);
    }

    // Extract with options
    report.Calculate();   // Extract does not calculate the source
    WorkbookExtractionOptions options = new WorkbookExtractionOptions() {
        ReplaceExternalReferencesWithValues = true,   // =Sheet1!A1*2 becomes the value 200
        PreserveDocumentProperties = true,
        UnhideSheets = true
    };
    using (Workbook summary = report.Extract(options, 1))
    using (FileStream output = File.Create("summary_values.xlsx"))
        summary.Save(output, DocumentFormat.Xlsx);
}
```

Conflict rules for `Merge`/`Append`:

| Content | Result |
|---|---|
| Sheet with the same name (case-insensitive) | Copy is renamed `Name (2)`; formulas follow the renamed sheet |
| Workbook-scoped defined name with the same name | Target name wins; the source name becomes worksheet-scoped on each copied sheet |
| Cell style with the same name | The source style is copied under a new name (`MyStyle 2`); copied cells keep the source formatting |
| Custom table style with the same name | `Append`: copied tables use the target style. `Merge` can keep the source style; do not rely on either when the styles differ |
| Table with the same name | Copied table gets a unique name |

`Extract` copies theme, culture, and calculation settings, but not document properties (unless `PreserveDocumentProperties`), workbook protection, or encryption. Worksheet protection is kept. References to sheets that are not extracted become external references to the source file unless `ReplaceExternalReferencesWithValues` is `true`.

## Document Properties

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;
using System;
using System.Collections.Generic;
using System.IO;

using (Workbook workbook = new Workbook()) {
    DocumentProperties properties = workbook.DocumentProperties;
    properties.Title = "Sales Report";
    properties.Author = "John Doe";
    properties.Subject = "Annual sales";
    properties.Keywords = "sales, 2026";
    properties.Company = "Contoso";
    properties.DocumentRevision = "3";   // string, but must be a non-negative whole number

    // Custom properties: string, bool, int, double, decimal, DateTime
    properties.CustomProperties.Add("Department", "Sales");
    properties.CustomProperties.Add("Reviewed", true);
    properties.CustomProperties["Due"] = new DateTime(2026, 12, 31);
    properties.CustomProperties.Remove("Reviewed");

    foreach (KeyValuePair<string, DocumentCustomProperty> item in properties.CustomProperties)
        Console.WriteLine($"{item.Key} ({item.Value.Type}) = {item.Value.Value}");

    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}
```

Built-in properties: `Title`, `Subject`, `Author`, `Keywords`, `Description`, `Category`, `LastModifiedBy`, `Created`, `Modified`, `Printed`, `ContentStatus`, `DocumentRevision`, `DocumentVersion`, `Application`, `Version` (`X.Y` format, else `FormatException`), `Manager`, `Company`, `Security` (read-only). `CustomProperties` is a dictionary of `string` to `DocumentCustomProperty` (namespace `DevExpress.Docs.Office`); values convert implicitly, read them with `Value`, `Type`, or `ToStringValue()`/`ToIntValue()`/...

## Other Workbook Settings

| Member | Purpose |
|---|---|
| `Workbook.Culture` | Culture for localized formulas (`SetCellFormulaLocal`) and `GetCellDisplayText` |
| `Workbook.CalculationOptions` | Calculation mode, iterations, 1904 date system ([formulas.md](formulas.md)) |
| `Workbook.CompressImages` | Allows Excel to compress images (`true` by default) |
| `Workbook.ReadOnlyRecommended` | Excel suggests read-only mode on open; not a protection ([security.md](security.md)) |
| `Workbook.ActiveSheet` | Sheet that is active when the file opens |

## Gotchas

- Dispose the `Workbook` and the streams you pass to it. The workbook does not close input or output streams.
- `Save(Stream)` without a format picks the format from a `FileStream` file name extension (`File.Create("a.csv")` writes CSV). For other streams it writes XLSX. Pass the format explicitly to avoid surprises.
- Encrypted XLSX files and CSV/TXT files loaded from a `byte[]` or `MemoryStream` throw `Exception` "Cannot load the document." (inner exception: "Cannot determine document format.") unless you set `DocumentFormat` (see [security.md](security.md)).
- `Worksheets.RemoveAt` on the last visible sheet throws `InvalidOperationException`. `Extract` requires at least one visible sheet among the indexes.
- `Merge`, `Append`, and `Extract` mark formulas as not calculated: formula cells are empty until you call `Calculate()`.
- `Merge()` with no workbooks throws `ArgumentException`. `Append` either copies everything or throws and leaves the target unchanged.
- To export to PDF, see [export-pdf.md](export-pdf.md). To encrypt or protect, see [security.md](security.md).
