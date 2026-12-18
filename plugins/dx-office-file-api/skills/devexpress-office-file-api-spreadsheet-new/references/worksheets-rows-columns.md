# Worksheets, Rows, and Columns

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- List, find, add, insert, rename, reorder, copy, replace, hide, or remove worksheets
- Set the active sheet that Excel shows on open
- Access rows and columns by index, heading, or range (`2:5`, `B:D`)
- Insert or delete rows and columns
- Hide or show rows and columns
- Set row heights and column widths, fit them to content, or change sheet defaults

## Concept

A `Workbook` has three synchronized sheet collections: `Sheets` (all sheets, in tab order, typed as `Sheet`), `Worksheets` (only `Worksheet`), and `ChartSheets` (only `ChartSheet`, see [Charts](charts.md)). A change in one collection is reflected in the others. You create a `Worksheet` object yourself and add it to a collection; there is no `Worksheets.Add("name")` that returns a new sheet. `Worksheet.Rows` and `Worksheet.Columns` return `Row`/`Column` objects by zero-based index and `RowRange`/`ColumnRange` objects for adjacent blocks. Insert and delete operations are methods of `Worksheet`, not of the row or column collections.

## Access and List Sheets

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using FileStream input = File.OpenRead("input.xlsx");
using Workbook workbook = new Workbook(input);

foreach (Sheet sheet in workbook.Sheets)
    Console.WriteLine($"{sheet.Name}: {sheet.Type}, {sheet.Visibility}");

Worksheet first = workbook.Worksheets[0];            // zero-based
Worksheet sales = workbook.Worksheets["Sales"];      // case-insensitive; null if not found
if (sales != null)
    workbook.ActiveSheet = sales;                    // the sheet Excel opens on

if (workbook.Worksheets.Contains("Costs"))
    Console.WriteLine("Costs exists");

// Sheets contains chart sheets too: filter by type
foreach (Sheet sheet in workbook.Sheets)
    if (sheet is Worksheet worksheet)
        Console.WriteLine($"{worksheet.Name}: data range {worksheet.GetDataRange()}");
```

## Add, Insert, Rename, Hide, and Remove Worksheets

```csharp
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();      // contains "Sheet1"
workbook.Worksheets[0].Name = "Data";

Worksheet auto = new Worksheet();              // gets an auto name such as "Sheet2" when added
workbook.Worksheets.Add(auto);

Worksheet lookup = new Worksheet("Lookup");
lookup.Cells["A1"].Value = "Tax Rate";
lookup.Cells["B1"].Value = 0.2;
workbook.Worksheets.Add(lookup);
lookup.Visibility = SheetVisibility.Hidden;    // or VeryHidden (cannot be unhidden in Excel UI)

workbook.Worksheets.Insert(0, new Worksheet("Summary"));   // first tab
workbook.Worksheets["Summary"].Cells["A1"].Formula = "=Lookup!B1*100";

workbook.Worksheets.Remove(auto);              // or RemoveAt(index)
workbook.ActiveSheet = workbook.Worksheets["Summary"];

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Sheet name rules (violations throw `InvalidOperationException`): unique in `Workbook.Sheets` (case-insensitive), 1-31 characters, none of `\ / ? : * [ ]`, must not start or end with `'`. The rules are checked when the sheet is added, inserted, or renamed, not in the `Worksheet` constructor. Renaming a sheet updates formulas that reference it (and adds quotes, for example `='My Data'!A1`). Removing a sheet turns references to it into `#REF!`.

## Reorder, Copy, and Replace Sheets

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using FileStream input = File.OpenRead("input.xlsx");
using Workbook workbook = new Workbook(input);

// Move: by index or by instance
workbook.Worksheets.Move(0, workbook.Worksheets.Count - 1);
workbook.Sheets.Move(workbook.Worksheets[workbook.Worksheets.Count - 1], 0);

// Copy within the workbook: Clone, rename, add
Worksheet backup = workbook.Worksheets[0].Clone();
backup.Name = "Backup";
workbook.Worksheets.Add(backup);

// Copy into another workbook: always Clone (see Gotchas)
using Workbook target = new Workbook();
Worksheet copy = workbook.Worksheets[0].Clone();
copy.Name = "Imported";
target.Worksheets.Add(copy);

// Reorder and drop sheets in one call: sort by name, remove "Draft"
List<Sheet> sheets = new List<Sheet>();
foreach (Sheet sheet in workbook.Sheets)
    if (sheet.Name != "Draft")
        sheets.Add(sheet);
sheets.Sort((x, y) => string.Compare(x.Name, y.Name, StringComparison.OrdinalIgnoreCase));
workbook.Sheets.ResetTo(sheets);

// Replace a worksheet in place (the old one is removed)
workbook.Worksheets[0] = new Worksheet("Fresh");

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
using (FileStream output2 = File.Create("imported.xlsx"))
    target.Save(output2, DocumentFormat.Xlsx);
```

`Add` or `Insert` with an instance that is already in the collection moves it instead of copying it. To merge whole workbooks or extract sheets into a new workbook, use `Workbook.Merge`, `Append`, and `Extract` ([Workbooks](workbooks.md)).

`SheetCollectionBase<T>` members (on `Sheets`, `Worksheets`, `ChartSheets`): `this[int]` (get/set), `this[string]` (get), `Count`, `Add`, `Insert`, `Remove`, `RemoveAt`, `Move(item, newIndex)`, `Move(oldIndex, newIndex)`, `Contains(name)`. `ResetTo` is only on `Workbook.Sheets`.

## Access Rows and Columns

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

Row row5 = worksheet.Rows[4];              // row "5"
Row sameRow = worksheet.Rows["5"];         // by heading
Column columnD = worksheet.Columns[3];     // column "D"
Column sameColumn = worksheet.Columns["D"];
Console.WriteLine($"{row5.Index} {columnD.Index} {columnD.Heading}");

RowRange headerRows = worksheet.Rows[0, 1];          // first and last index (inclusive)
RowRange detailRows = worksheet.Rows.GetRange("10:20");
ColumnRange dataColumns = worksheet.Columns.GetRange("B:E");
ColumnRange rangeColumns = worksheet["B2:C9"].EntireColumns;

dataColumns.SetWidth(15);
headerRows.StyleName = PredefinedStyleNames.Heading1;
detailRows.Visible = false;
CellRange headerCells = headerRows.Cells;  // the 1:2 cell range
Console.WriteLine($"{headerCells} {rangeColumns.FirstIndex}-{rangeColumns.LastIndex}");

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

| Member | `Row` / `Column` | `RowRange` / `ColumnRange` |
|---|---|---|
| Size | `Height` / `Width` (`double?`, `null` = default) | `SetHeight(double?)` / `SetWidth(double?)` |
| Effective size | `GetEffectiveHeight()` / `GetEffectiveWidth()` | - |
| Visibility | `Visible` (`bool`) | `Visible` (`bool?`, `null` when mixed) |
| Style | `StyleName` | `StyleName` |
| Fit to content | `AutoFit()` | `AutoFit()` |
| Clear | `Clear(ClearContentType)` | `Clear(ClearContentType)` |
| Other | `Index`, `Column.Heading`, `IsEmpty` | `FirstIndex`, `LastIndex`, `Count`, `Cells` |

`Rows.Count` and `Columns.Count` count only rows/columns with custom settings, not the sheet size (1,048,576 rows x 16,384 columns). Any index inside the sheet is valid; an index outside it throws `ArgumentException`.

## Insert and Delete Rows and Columns

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
for (int i = 0; i < 10; i++)
    worksheet.Cells[i + 1, 1].Value = i + 1;               // B2:B11
worksheet.Cells["A1"].Formula = "=SUM(B2:B11)";
worksheet.Cells["C1"].Formula = "=E1*2";

worksheet.InsertRows(2);                                   // one row at index 2, format SameAsPrevious
worksheet.InsertRows(5, 3, InsertFormatMode.SameAsNext);   // three rows, format of the row below
worksheet.DeleteRows(1);                                   // one row (row 2)
worksheet.InsertColumns(0, 2, InsertFormatMode.None);      // two unformatted columns before A
worksheet.DeleteColumns(6, 2);                             // two columns (G:H, the old E:F)

Console.WriteLine(worksheet.Cells["C1"].Formula);          // =SUM(D2:D14): the range shrank and grew
Console.WriteLine(worksheet.Cells["E1"].Formula);          // =#REF!*2: its target was deleted

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Signatures: `InsertRows(int rowIndex, int count = 1, InsertFormatMode format = SameAsPrevious)`, `InsertColumns(int columnIndex, int count = 1, InsertFormatMode format = SameAsPrevious)`, `DeleteRows(int rowIndex, int count = 1)`, `DeleteColumns(int columnIndex, int count = 1)`. Formulas that point at deleted cells become `#REF!`; ranges that span inserted rows grow. To shift only part of a row or column, use `InsertCells`/`DeleteCells` ([Cells and Ranges](cells-and-ranges.md)).

## Hide and Show Rows and Columns

```csharp
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

worksheet.Rows[5].Visible = false;
worksheet.Columns[3].Visible = false;
worksheet.Rows.GetRange("10:20").Visible = false;
worksheet.Columns.GetRange("F:H").Visible = false;

worksheet.Columns[3].Visible = true;   // show again
worksheet.Rows[30].Height = 0;         // height or width 0 also hides (Height then returns null, Visible false)

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

## Resize and AutoFit

Units: `Row.Height` and `Worksheet.DefaultRowHeight` are in document units (1/300 inch; 15 pt = 62.5). Valid row height is 0 to 1706.25 (409.5 pt). `Column.Width` and `DefaultColumnWidth` are in characters of the Normal style font. Out-of-range values throw `ArgumentException`.

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Sales by Region for the First Quarter";
worksheet.Cells["A2"].Value = "Region";
worksheet.Cells["B2"].Value = "Revenue";
worksheet.Cells["A3"].Value = "North America";
worksheet.Cells["B3"].Value = 125000;
worksheet.Cells["C2"].Value = "Dry mix for chocolate biscuits. Add butter and milk, and bake for 12 minutes.";
worksheet["C2"].ApplyAlignment(new AlignmentFormat(SpreadsheetHorizontalAlignment.Left, SpreadsheetVerticalAlignment.Top).WithWrapText(true));

worksheet.Rows[0].Height = 62.5 * 2;               // 30 pt
worksheet.Columns[2].Width = 30;                   // 30 characters
worksheet.Rows.GetRange("5:10").SetHeight(100);
worksheet.Columns.GetRange("E:F").SetWidth(20);

workbook.Calculate(); // AutoFit does not calculate formulas
worksheet["A2:B3"].AutoFitColumns();  // fit A:B to A2:B3 only (the long title in A1 is ignored)
worksheet.Rows[1].AutoFit();          // fit row 2 to the wrapped text in C2
worksheet.Columns.GetRange("E:F").SetWidth(null); // back to the default width

Console.WriteLine($"A: {worksheet.Columns[0].GetEffectiveWidth()}, row 2: {worksheet.Rows[1].GetEffectiveHeight()}");

worksheet.Columns[4].Width = null;    // back to the default
worksheet.DefaultRowHeight = 62.5;    // null removes a custom default
worksheet.DefaultColumnWidth = 12;
Console.WriteLine($"{worksheet.GetEffectiveDefaultRowHeight()} {worksheet.GetEffectiveDefaultColumnWidth()}");

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

AutoFit members: `Row.AutoFit()`, `Column.AutoFit()`, `RowRange.AutoFit()`, `ColumnRange.AutoFit()`, `CellRange.AutoFitRows()` (fits entire rows; cells outside the range also count), `CellRange.AutoFitColumns()` (fits columns to the cells in the range only).

## Gotchas

- A workbook must keep at least one visible sheet (worksheets and chart sheets count together). Removing or hiding the last visible sheet throws `InvalidOperationException`.
- Adding the same `Worksheet` instance to a second workbook does not copy it: the sheet is shared, and edits appear in both workbooks. Use `Clone()` to copy. A shared sheet's effective sizes (`GetEffective*`) reflect the workbook where `Calculate(sheet)` or `CalculateFull()` last ran.
- `Height`, `Width`, `DefaultRowHeight`, and `DefaultColumnWidth` return `null` when not customized; use the `GetEffective*` methods for real values. Hidden rows and columns return an effective size of `0`.
- Setting `Visible = true` on a column hidden with `Width = 0` resets the width to the default.
- Column widths are rounded to whole pixels: after `Width = 20` or `DefaultColumnWidth = 20`, the property and `GetEffective*` can report `20.04`.
- AutoFit does not calculate formulas; call `Workbook.Calculate()` first if formulas changed.
- Legacy members that do NOT exist: `Worksheets.Add(string)`, `Worksheets.Insert(int, string)`, `Worksheets.ActiveWorksheet`, `Worksheet.Move`, `Worksheet.CopyFrom`, `Worksheet.Visible`/`VisibilityType`, `Worksheet.Delete`, `Rows.Insert`/`Rows.Remove`, `Row.Delete`/`Column.Delete`, `Columns.AutoFit(first, last)`, `ColumnWidthInCharacters`, `Workbook.Unit`.
- Not available in this API: freeze panes (`FreezeRows`/`FreezePanes`), row/column grouping and outlines (`Rows.Group`), page setup and print options (`ActiveView`, `PrintOptions`, margins, print area, page breaks), sheet tab color, zoom, gridline visibility, selection. There is no API to read or change them; if you need them, prepare them in a template workbook in Excel and check that the output keeps them.
