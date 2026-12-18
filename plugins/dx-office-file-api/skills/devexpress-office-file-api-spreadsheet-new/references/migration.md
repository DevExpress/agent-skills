# Migrate from the Legacy Spreadsheet API

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Port code from `DevExpress.Spreadsheet.Workbook` / `IWorkbook` (`DevExpress.Document.Processor` package) to the new `DevExpress.Docs.Spreadsheet.Workbook`
- Recognize legacy members that do not exist in the new API (and stop the agent from writing them)
- Decide whether a feature can be migrated at all

## Concept

The two APIs share concepts (workbook, worksheets, cells, ranges, formulas) but not code. The new API has its own package and namespace, loads and saves through constructors and streams, formats cells with immutable structs (`FontFormat`, `BorderFormat`, `AlignmentFormat`, `NumberFormat`) applied to a range, and adds objects (worksheets, tables, filters) by constructing them first. Several legacy features have no counterpart yet (see [Not Available in the New API](#not-available-in-the-new-api)).

Do not mix the two APIs in one file. If both packages are referenced, the type names collide (`Workbook`, `Worksheet`, `Cell`, `CellRange`, `DocumentFormat`, `Table`, and more); use namespace aliases.

## Member Map

| Task | Legacy (`DevExpress.Spreadsheet`) | New (`DevExpress.Docs.Spreadsheet`) |
|---|---|---|
| Package | `DevExpress.Document.Processor` | `DevExpress.Docs.Spreadsheet` |
| Load | `workbook.LoadDocument("in.xlsx", DocumentFormat.Xlsx)` | `new Workbook(stream, DocumentFormat.Xlsx)` or `new Workbook(stream, loadOptions)` |
| Save | `workbook.SaveDocument("out.xlsx", DocumentFormat.Xlsx)` | `workbook.Save(stream, DocumentFormat.Xlsx)` |
| Export to PDF | `workbook.ExportToPdf(stream)` | `workbook.ExportToPdf(stream)` (optional `PdfExportOptions`, sheet indexes) |
| Batch updates | `BeginUpdate()` / `EndUpdate()` | Not needed; there is no such method |
| Add a worksheet | `workbook.Worksheets.Add("Report")` | `workbook.Worksheets.Add(new Worksheet("Report"))` |
| Get a range | `worksheet.Range["A1:D1"]` | `worksheet["A1:D1"]` or `worksheet.GetRange("A1:D1")` |
| Read a number | `cell.Value.NumericValue` (0 if not numeric) | `cell.Value.NumericValue` (throws if the value is not numeric) |
| Check value type | `cell.Value.IsNumeric` | `cell.Value.Type == CellValueType.Numeric` |
| Display text | `cell.DisplayText` | `workbook.GetCellDisplayText(cell)` |
| Bold font | `range.Font.Bold = true` | `range.ApplyFont(font.WithBold(true))` |
| Fill color | `range.FillColor = Color.LightGray` | `range.ApplyFill(new SolidFillFormat(new CellColor(Color.LightGray)))` |
| Number format | `range.NumberFormat = "#,##0.00"` | `range.ApplyNumberFormat(new NumberFormat("#,##0.00"))` |
| Column width | `worksheet.Columns[0].Width = 120` (document units) | `worksheet.Columns[0].Width = 20` (characters, `double?`; snapped to pixels, reads back as about `20.04`) |
| AutoFit | `worksheet.Columns.AutoFit(0, 3)` | `worksheet["A1:D10"].AutoFitColumns()` or `column.AutoFit()` |
| Insert rows | `worksheet.Rows.Insert(2, 3)` | `worksheet.InsertRows(2, 3, InsertFormatMode.SameAsPrevious)` |
| Merge cells | `worksheet.MergeCells(range)` | `worksheet.MergeCells(range, MergeCellsMode.BoundingRange)` |
| Add a table | `worksheet.Tables.Add(range, true)` | `worksheet.Tables.Add(new Table(row, col, rowCount, colCount, "Name"), true)` |
| AutoFilter | `worksheet.AutoFilter.Apply(range)` | `worksheet.AutoFilter = new AutoFilter(range)` |
| Sort | `worksheet.Sort(range, 0, true)` | `worksheet.Sort(range, 0, true)` or `range.Sort(...)` |
| Defined name | `workbook.DefinedNames.Add(name, refersTo)` | Same signature; also `Add(name, CellRange)` |
| Picture | `worksheet.Pictures.AddPicture(...)` | `worksheet.Shapes.AddImage(DXImage, ShapeAnchorType)` |
| Chart | `worksheet.Charts.Add(ChartType..., range)` | `new Chart()` (`DevExpress.Docs.Spreadsheet`) with views and series from `DevExpress.Docs.Office`, added via `worksheet.Shapes.Add(chart)`; see [Charts](charts.md) |
| Calculate | `workbook.Calculate()` (the non-visual `Workbook` uses manual calculation by default) | `workbook.Calculate()` (or `CalculateFull()`) after setting formulas |
| Protect worksheet | `worksheet.Protect(password, permissions)` | `worksheet.Protect(new WorksheetProtectionOptions(password, hashAlgorithm) { Permissions = ... })` |
| Protect workbook | `workbook.Protect(password, true, false)` | `workbook.Protect(new WorkbookProtectionOptions(password, hashAlgorithm) { LockStructure = true })` |
| Encrypt | `SaveDocument(..., new EncryptionSettings { ... })` | `workbook.Encrypt(new EncryptionOptions(password, EncryptionType.Strong))`, then `Save` (read `password` from configuration, never a literal) |

## Ported Example

```csharp
using System;
using System.Drawing;
using System.IO;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using FileStream input = File.OpenRead("input.xlsx");
using Workbook workbook = new Workbook(input, DocumentFormat.Xlsx);

Worksheet worksheet = workbook.Worksheets[0];
workbook.Worksheets.Add(new Worksheet("Report"));

worksheet.Cells["A1"].Value = "Total";
worksheet.Cells["B1"].Value = 10;
worksheet.Cells["B2"].Value = 2.5;
worksheet.Cells["B3"].Formula = "=SUM(B1:B2)";

// Formula results are not available until the workbook is calculated.
workbook.Calculate();
Console.WriteLine(worksheet.Cells["B3"].Value.NumericValue);           // 12.5
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["B3"]));  // "12.5"

CellRange header = worksheet["A1:D1"];
header.ApplyFont(new FontFormat("Calibri", 11).WithBold(true));
header.ApplyFill(new SolidFillFormat(new CellColor(Color.LightGray)));
header.ApplyNumberFormat(new NumberFormat("#,##0.00"));
worksheet["A1:D10"].AutoFitColumns();

// Never hardcode passwords: read them from configuration, user secrets, or a vault
string password = Environment.GetEnvironmentVariable("WORKBOOK_PASSWORD")
    ?? throw new InvalidOperationException("WORKBOOK_PASSWORD is not set.");
workbook.Encrypt(new EncryptionOptions(password, EncryptionType.Strong));
using (FileStream output = File.Create("output.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

## Not Available in the New API

These legacy features have no public API in `DevExpress.Docs.Spreadsheet`. Do not write the legacy member names against the new `Workbook`; they will not compile.

| Legacy feature | Legacy member |
|---|---|
| Conditional formatting | `worksheet.ConditionalFormattings` |
| Data validation | `worksheet.DataValidations` |
| Comments | `worksheet.Comments` |
| Hyperlinks | `worksheet.Hyperlinks` |
| Pivot tables | `worksheet.PivotTables` |
| Sparklines | `worksheet.SparklineGroups` |
| Freeze panes | `worksheet.FreezeRows`, `FreezeColumns`, `FreezePanes` |
| Row/column grouping (outline) | `worksheet.Rows.Group`, `Columns.Group` |
| Page setup and printing | `worksheet.ActiveView`, `PrintOptions`, printing |
| Import from arrays, lists, `DataTable` | `worksheet.Import(object, ...)` (the new `Worksheet.Import` reads only CSV/text) |
| Data binding, mail merge | `worksheet.DataBindings`, mail merge |
| Search | `worksheet.Search`, `workbook.Search` |
| Export to HTML or images | `ExportToHtml`, image export |

The new API can still detect or remove comments, document metadata, hidden sheets, rows, and columns, macros, and similar items through `Workbook.Inspect` and `Workbook.Sanitize` (see [Security](security.md)), but it cannot create or edit them.

What to do when a task needs one of these features:

1. If the project already uses the legacy API, keep the legacy API for this task (use the `devexpress-office-file-api-spreadsheet` skill).
2. Otherwise, tell the developer the new API does not support the feature yet. Do not add the legacy package or mix both APIs without the developer's explicit agreement.
3. For import from objects, write a loop that sets `Cell.Value` (see [Cells and Ranges](cells-and-ranges.md)).

## Gotchas

- **Formulas are not calculated automatically.** A formula cell's `Value` is `Empty` until `Workbook.Calculate()` runs. Call it before reading results or saving, or set `SaveOptions.CalculateBeforeSave = true`. `ExportToPdf` calculates by default (`PdfExportOptions.CalculateBeforeExport = true`).
- **`CellValue` getters are strict.** `NumericValue`, `TextValue`, `BooleanValue`, and `ErrorValue` throw `InvalidOperationException` when the value has another type. Check `Value.Type` first.
- **Tables and defined names share one name scope.** Adding a defined name with the same name as a table throws `InvalidOperationException` ("Duplicate defined names are not allowed"); adding a table with the name of an existing defined name also throws `InvalidOperationException`. Names that look like cell references (`T1`, `N1`) are rejected for both.
- **Format parts are immutable.** `FontFormat`, `BorderFormat`, `AlignmentFormat`, and `NumberFormat` are structs: build a value with `With...` methods and pass it to `CellRange.Apply...` or assign it to `cell.Format.Font` and similar properties. `cell.Format.Font.Value.Bold = true` does not compile. See [Formatting and Styles](formatting-and-styles.md).
- **Sorting does not detect headers.** Pass only data rows to `Worksheet.Sort` / `CellRange.Sort`, or sort a `Table`.
- **`EncryptionOptions` comes from `DevExpress.Docs.Office`** and takes the password in its constructor; `Password` is read-only.
- **Size units differ.** New `Column.Width` is in characters (Excel column width); `Row.Height` is in document units (1/300 inch). Both are `double?`; `null` means the default size. See [Worksheets, Rows, and Columns](worksheets-rows-columns.md).
