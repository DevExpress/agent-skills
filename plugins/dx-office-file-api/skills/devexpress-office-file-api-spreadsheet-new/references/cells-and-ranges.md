# Cells and Cell Ranges

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Get a cell or a range by A1 reference, by zero-based indexes, or by a reference that includes a sheet name
- Read and write numbers, text, Boolean values, errors, and dates
- Get the formatted text that Excel would display in a cell
- Build references in A1 or R1C1 style, absolute or relative
- Combine, shift, resize, or intersect ranges; find the used or data range
- Iterate cells or search for a value
- Copy, move, or clear cells; insert or delete cells with a shift; merge and unmerge cells

## Concept

`Worksheet.Cells` returns a single `Cell` (`Cells["B2"]` or `Cells[rowIndex, columnIndex]`). The worksheet string indexer (`worksheet["B2:D5"]`) and `Worksheet.GetRange(...)` return a `CellRange`, which can contain several rectangular areas. All row and column indexes are zero-based. A cell value is a `CellValue` struct with a `Type` (`Empty`, `Numeric`, `Text`, `Boolean`, `Error`); dates are numeric serial numbers. Formatting is covered in [Formatting and Styles](formatting-and-styles.md), formulas in [Formulas](formulas.md).

## Access Cells and Ranges

```csharp
using System;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
workbook.Worksheets.Add(new Worksheet("Q1 Costs"));

Cell byReference = worksheet.Cells["B2"];       // A1 reference
Cell byIndex = worksheet.Cells[1, 1];            // row 1, column 1 = B2

CellRange range = worksheet["B2:D5"];            // A1 range reference
CellRange sameRange = worksheet.GetRange(1, 1, 4, 3); // top row, left column, row count, column count
CellRange columns = worksheet["B:D"];            // entire columns
CellRange multiArea = worksheet["A1:B2,D4"];     // two areas

// A reference with a sheet name needs Workbook.GetRange (the worksheet indexer throws ArgumentException)
CellRange costs = workbook.GetRange("'Q1 Costs'!C5:C7");
if (!workbook.TryGetRange("Sheet5!A1", out CellRange missing))
    Console.WriteLine("No such sheet");

// Validate user input without exceptions
if (worksheet.TryGetRange("A1:", out CellRange invalid) == false)
    Console.WriteLine("Invalid reference");

Console.WriteLine($"{range.TopRowIndex},{range.LeftColumnIndex} - {range.BottomRowIndex},{range.RightColumnIndex}; " +
    $"{range.RowCount}x{range.ColumnCount}, {range.CellCount} cells");
```

References accepted by `worksheet[...]` and `Worksheet.GetRange(string)`: a cell (`B5`), a rectangle (`B2:D5`), entire columns (`A:C`), entire rows (`1:3`), comma-separated areas (`A1:B2,D4`), a defined name (`Sales`), or a table reference (`Table1`, `Table1[Price]`, `Table1[#All]`, `Table1[#Headers]`, `Table1[#Data]`, `Table1[#Totals]`).

## Read and Write Values

`int`, `double`, `string`, `bool`, and `SpreadsheetError` convert implicitly to `CellValue`. There is no implicit conversion from `DateTime` or `decimal`: call `SetDateValue`, or cast a `decimal` to `double`.

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

worksheet.Cells["A1"].Value = 1250.5;                          // numeric
worksheet.Cells["A2"].Value = "Product";                       // text
worksheet.Cells["A3"].Value = true;                            // Boolean
worksheet.Cells["A4"].Value = CellValue.FromError(SpreadsheetError.NotAvailable); // #N/A
worksheet.Cells["A5"].Value = (double)19.99m;                  // decimal needs a cast
worksheet.Cells["A6"].SetDateValue(new DateTime(2026, 10, 19), new NumberFormat("yyyy-mm-dd"));
worksheet.Cells["A7"].Formula = "=10/0";
worksheet["B1:B3"].Value = "Pending";                          // same value to every cell

workbook.Calculate(); // formula cells stay Empty until calculated

for (int rowIndex = 0; rowIndex < 8; rowIndex++) {
    CellValue value = worksheet.Cells[rowIndex, 0].Value;
    switch (value.Type) {
        case CellValueType.Numeric: Console.WriteLine($"Number: {value.NumericValue}"); break;
        case CellValueType.Text: Console.WriteLine($"Text: {value.TextValue}"); break;
        case CellValueType.Boolean: Console.WriteLine($"Boolean: {value.BooleanValue}"); break;
        case CellValueType.Error: Console.WriteLine($"Error: {value.ErrorValue} ({value})"); break;
        default: Console.WriteLine("Empty"); break;
    }
}

DateTime date = worksheet.Cells["A6"].GetDateValue();
if (worksheet.Cells["A2"].TryGetDateValue(out DateTime notADate) == false)
    Console.WriteLine("A2 is not numeric");

// CellRange.Value is CellValue? : null when cells differ
CellValue? common = worksheet["B1:B3"].Value;
Console.WriteLine(common.HasValue ? common.Value.TextValue : "mixed");

// Clear a value (keeps formatting)
worksheet.Cells["A3"].Value = CellValue.Empty;

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

| Member | Purpose |
|---|---|
| `CellValue.FromNumeric/FromText/FromBoolean/FromError` | Create a typed value explicitly |
| `CellValue.Empty`, `CellValue.IsEmpty` | Empty value / check |
| `NumericValue`, `TextValue`, `BooleanValue`, `ErrorValue` | Typed read; throws `InvalidOperationException` if `Type` differs |
| `Cell.SetDateValue(DateTime[, NumberFormat])` | Store a date as a serial number (respects `CalculationOptions.Use1904DateSystem`) |
| `Cell.GetDateValue()` / `TryGetDateValue(out DateTime)` | Read a numeric value as `DateTime`; `GetDateValue` throws for non-numeric cells |
| `Cell.IsEmpty` | `true` only if the cell has no value, formula, or formatting |
| `Cell.HasRichText`, `GetRichText()`, `SetRichText(RichText)` | Rich text runs ([Formatting and Styles](formatting-and-styles.md)) |

Assigning `Value` removes the cell's formula. Assigning `Formula` replaces the value; the result appears only after `Workbook.Calculate()`.

## Get Display Text

`Workbook.GetCellDisplayText(cell)` applies the cell's effective number format and `Workbook.Culture`. There is no `Cell.DisplayText` property.

```csharp
using System;
using System.Globalization;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = 1234.5;
worksheet["A1"].ApplyNumberFormat(new NumberFormat("#,##0.00"));
worksheet.Cells["A2"].SetDateValue(new DateTime(2026, 10, 19), new NumberFormat("d mmmm yyyy"));
worksheet.Cells["A3"].Formula = "=A1*2";

workbook.Calculate(); // required for formula cells
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["A1"])); // 1,234.50
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["A3"])); // 2469

workbook.Culture = new CultureInfo("de-DE");
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["A1"])); // 1.234,50
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["A2"])); // 19 Oktober 2026
```

The text does not depend on column width (no `#####`). Errors return their names (`#DIV/0!`).

## Error Values

| `SpreadsheetError` | Excel text | Typical cause |
|---|---|---|
| `DivisionByZero` | `#DIV/0!` | `=10/0`, division by a blank cell |
| `Name` | `#NAME?` | Unknown function or name |
| `NotAvailable` | `#N/A` | `=NA()`, lookup did not find a value |
| `Null` | `#NULL!` | Intersection of ranges that do not intersect (`=SUM(A1:A5 E6:E8)`) |
| `Number` | `#NUM!` | Invalid numeric argument (`=SQRT(-16)`) |
| `Reference` | `#REF!` | Reference to a deleted cell or removed sheet |
| `Value` | `#VALUE!` | Wrong argument type (`="a"+1`) |

## Build References as Strings

```csharp
using System;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Name = "Sales";
CellRange range = worksheet["B2:D5"];

Console.WriteLine(range.ToString());                                       // B2:D5
Console.WriteLine(range.ToString(CellReferenceOptions.Absolute | CellReferenceOptions.IncludeSheetName)); // Sales!$B$2:$D$5
Console.WriteLine(range.ToString(CellReferenceOptions.RowAbsolute));       // B$2:D$5
Console.WriteLine(range.ToR1C1String());                                   // R2C2:R5C4
Console.WriteLine(range.ToR1C1String(worksheet.Cells["A1"]));              // R[1]C[1]:R[4]C[3]

// Parse R1C1 references
CellRange parsed = worksheet.GetRange("R2C2:R5C4", ReferenceStyle.R1C1);  // B2:D5
CellRange relative = worksheet.GetRange("R[1]C[1]", ReferenceStyle.R1C1, worksheet.Cells["B2"]); // C3

// Formulas in R1C1 style (API references such as Cells["A1"] stay A1)
workbook.UseR1C1ReferenceStyle = true;
worksheet.Cells["E2"].Formula = "=RC[-1]*2";
```

`CellReferenceOptions` flags: `Default`, `RowAbsolute`, `ColumnAbsolute`, `Absolute`, `IncludeSheetName`. Sheet names with spaces or special characters need single quotes in references (`'Q1 Costs'!C5`); renaming a sheet updates formulas automatically.

## Combine, Shift, and Inspect Ranges

None of these methods change cell content; they return new `CellRange` objects.

```csharp
using System;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
CellRange a = worksheet["A1:C3"];

CellRange union = worksheet["A1:B2"].Union(worksheet["D4:E6"]);    // A1:B2,D4:E6
CellRange cover = union.GetMinimumCover();                          // A1:E6
CellRange common = a.Intersect(worksheet["B2:D4"]);                 // B2:C3 (null if no overlap)
CellRange rest = a.Exclude(worksheet["B2:D4"]);                     // A1:C1,A2:A3
CellRange shifted = worksheet["B2:C3"].Offset(1, 2);                // D3:E4
CellRange resized = worksheet["B2:C3"].Resize(3, 4);                // B2:E4

foreach (CellRange area in union.Areas)
    Console.WriteLine($"Area {area}");

bool overlaps = a.IsIntersecting(worksheet["B2:D4"]);
bool containsCell = a.Contains(1, 1);
RowRange rows = worksheet["B2:C3"].EntireRows;          // rows 2:3
ColumnRange cols = worksheet["B2:C3"].EntireColumns;    // columns B:C
Console.WriteLine($"{common} {rest} {shifted} {resized} {cover} {overlaps} {containsCell} {rows.Count} {cols.Count}");
```

For a multi-area range, `TopRowIndex`, `RowCount`, and other bounds describe the bounding rectangle; `CellCount` counts the cells in all areas. Two ranges are equal (`Equals`) only if they have the same areas: `A1` union `A2` is not equal to `A1:A2`.

## Used Range, Data Range, and Iteration

There is no Find/Search API (no `Worksheet.Search`, no `CellRange.Find`). Iterate the range instead: enumerating a `CellRange` returns only cells that have a value or formatting, row by row, so enumerating a whole sheet is cheap. Formatted cells without a value are included; check `cell.Value.IsEmpty` when you search values.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using FileStream input = File.OpenRead("input.xlsx");
using Workbook workbook = new Workbook(input);
Worksheet worksheet = workbook.Worksheets[0];

CellRange data = worksheet.GetDataRange();  // cells with values or formulas
CellRange used = worksheet.GetUsedRange();  // also includes formatted cells
Console.WriteLine($"Data: {data}, used: {used}, column F has data: {worksheet["F:F"].HasData}");

workbook.Calculate(); // so formula results are searchable

// Find all cells whose text contains "total" (case-insensitive)
List<Cell> found = new List<Cell>();
foreach (Cell cell in data) {
    CellValue value = cell.Value;
    if (value.Type == CellValueType.Text && value.TextValue.IndexOf("total", StringComparison.OrdinalIgnoreCase) >= 0)
        found.Add(cell);
}
foreach (Cell cell in found)
    Console.WriteLine($"{worksheet.GetRange(cell.RowIndex, cell.ColumnIndex, 1, 1)}: {cell.Value}");

// Search by displayed text, for example a formatted number
foreach (Cell cell in data)
    if (workbook.GetCellDisplayText(cell) == "1,234.50")
        Console.WriteLine($"Match at row {cell.RowIndex}, column {cell.ColumnIndex}");
```

On an empty sheet, `GetDataRange()` and `GetUsedRange()` return `A1` (not `null`); check `HasData`. `worksheet.Cells` can also be enumerated (all non-empty cells on the sheet); `Cells.Count` is the number of stored cells, not 1,048,576 x 16,384.

## Copy, Move, and Clear

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = 10;
worksheet.Cells["A2"].Value = 20;
worksheet.Cells["B1"].Formula = "=A1*2";
worksheet.Cells["B2"].Formula = "=A2*2";
worksheet["A1:B2"].ApplyFont(new FontFormat("Calibri", 11).WithBold(true));

// Copy everything (formulas get adjusted relative references); the target is the top-left cell
worksheet["D1"].CopyFrom(worksheet["A1:B2"]);
// Copy calculated values only (Values without Formulas pastes results).
// Calculate first: uncalculated formula cells paste as empty.
workbook.Calculate();
worksheet["G1"].CopyFrom(worksheet["A1:B2"], CopyContentType.Values);
// Combine flags; All does not include column widths
worksheet["J1"].CopyFrom(worksheet["A1:B2"], CopyContentType.All | CopyContentType.ColumnWidths);

// Move content; formulas that point to moved cells follow them
worksheet.Cells["M1"].Formula = "=B1+1";
worksheet["A1:B2"].MoveTo(worksheet["A10"]);
Console.WriteLine(worksheet.Cells["M1"].Formula); // =B10+1

// Clear values only, keep formatting; All also unmerges
worksheet["D1:E2"].Clear(ClearContentType.Values);
worksheet["G1:H2"].Clear(ClearContentType.Values | ClearContentType.Formats);

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`CopyContentType`: `Formulas`, `Values`, `NumberFormats`, `Borders`, `Formats`, `Comments`, `ColumnWidths`, `DataValidations`, `Hyperlinks`, `All`. `ClearContentType`: `Values`, `Formats`, `Comments`, `Hyperlinks`, `DataValidations`, `All` (default). The source range of `CopyFrom`/`MoveTo` can be on another sheet or in another workbook. If the target range is a multiple of the source size, `CopyFrom` tiles the source.

## Insert and Delete Cells

```csharp
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
for (int row = 0; row < 3; row++)
    for (int column = 0; column < 3; column++)
        worksheet.Cells[row, column].Value = row * 3 + column + 1;

// Insert empty B2:C2 and shift existing cells down (rowIndex, columnIndex, rowCount, columnCount, mode, format)
worksheet.InsertCells(1, 1, 1, 2, InsertCellsMode.ShiftCellsDown, InsertFormatMode.SameAsPrevious);
// Delete A1 and shift cells on the right to the left
worksheet.DeleteCells(0, 0, 1, 1, DeleteCellsMode.ShiftCellsLeft);

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Defaults: `InsertCells(rowIndex, columnIndex)` inserts one cell with `ShiftCellsDown` and `SameAsPrevious`; `DeleteCells(rowIndex, columnIndex)` deletes one cell with `ShiftCellsUp`. For whole rows and columns, see [Worksheets, Rows, and Columns](worksheets-rows-columns.md).

## Merge and Unmerge Cells

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Quarterly Sales";

worksheet.MergeCells(worksheet["A1:D1"]);                        // MergeCellsMode.BoundingRange by default
worksheet.MergeCells(worksheet["A3:D4"], MergeCellsMode.ByRows);  // A3:D3 and A4:D4
worksheet.UnmergeCells(worksheet["A4"]);                          // removes every merge that intersects A4

foreach (CellRange merged in worksheet.MergedCells)
    Console.WriteLine(merged);
CellRange owner = worksheet.MergedCells.GetMergedRange(0, 2);     // A1:D1 (contains C1)
bool isMerged = worksheet.Cells["B1"].IsMerged;
Console.WriteLine($"{owner} {isMerged} {worksheet["A1:D4"].GetMergedRanges().Count}");

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Merging keeps the top-left value and clears the other cells. A target that intersects existing merged ranges is expanded to include them. `MergedCells` is read-only: use `MergeCells`/`UnmergeCells`.

## Gotchas

- Indexes are zero-based everywhere (`Cells[1, 1]` is B2, `GetRange(row, column, rowCount, columnCount)` takes counts, not end indexes).
- `worksheet["Sheet1!A1"]` and `Worksheet.GetRange("Sheet1!A1")` throw `ArgumentException`; use `Workbook.GetRange`/`TryGetRange`. Invalid references also throw `ArgumentException`.
- `CellRange.Value` is `CellValue?`: `null` means "cells differ", `CellValue.Empty` means "all empty".
- Formula results (and `GetCellDisplayText`, `GetDateValue` on formula cells) need `Workbook.Calculate()` first.
- Typed getters throw on a type mismatch; check `Value.Type` first.
- `CellValue` equality is type-sensitive and case-sensitive: `FromNumeric(1) != FromBoolean(true)`, `FromText("") != CellValue.Empty`.
- Legacy members that do NOT exist: `Cell.DisplayText`, `Cell.SetValue(object)`, `CellValue.IsNumeric`/`IsText`/`DateTimeValue`, `worksheet.Range["A1:B2"]`, `Range.FromLTRB`, `Worksheet.Search`, `CopyFrom(..., PasteSpecial)`, `Workbook.BeginUpdate/EndUpdate`. Hyperlinks, cell comments/notes, data validation, and conditional formatting have no API (only the `CopyContentType`/`ClearContentType` flags preserve or remove them).
