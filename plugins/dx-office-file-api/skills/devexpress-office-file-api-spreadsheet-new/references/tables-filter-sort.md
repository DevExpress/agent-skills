# Tables, Table Styles, AutoFilter, and Sorting

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Convert a cell range to an Excel table (ListObject) with headers, a style, and a total row
- Add a calculated column or refer to table columns in formulas (`Orders[Amount]`)
- Apply a predefined table style or build a custom one (header fill, banded rows, borders)
- Filter rows by value, condition, top/bottom N, date period, average, or color
- Sort a range or a table by one or more columns, by color, or with a custom comparer
- Remove a table or an AutoFilter

## Concept

`Worksheet.Tables` (`TableCollection`) holds `Table` objects. You create a `Table` with a position and size (`new Table(rowIndex, columnIndex, rowCount, columnCount, name)`, zero-based) and then add it with `Tables.Add(table, hasHeaders)`. Each table has `Columns` (`TableColumn`: `Name`, `Formula`, `TotalRowFunction`...), its own `AutoFilter` (`TableAutoFilter`), and a `StyleName` that refers to `Workbook.TableStyles`. A worksheet-level filter is a separate `AutoFilter` object assigned to `Worksheet.AutoFilter`. Sorting is a method call (`CellRange.Sort`, `Worksheet.Sort`, `Table.Sort`) that physically reorders rows; no sort state is kept.

Legacy members that do **not** exist: `worksheet.Tables.Add(range, true)` returning a table, `ListObject`, `table.ShowTotals`, `table.ShowHeaders`, `table.Style = ...`, `worksheet.AutoFilter.Apply(range)`, `AutoFilter.Filter(...)`, `AutoFilterColumn.ApplyFilterCriteria(...)`, `SortState`, `BeginUpdate`/`EndUpdate`. There is also **no data validation API**, **no pivot table API**, and **no conditional formatting API** in this library.

## Create a Table with a Style, a Calculated Column, and a Total Row

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Product";
worksheet.Cells["B1"].Value = "Qty";
worksheet.Cells["C1"].Value = "Price";
worksheet.Cells["D1"].Value = "Amount";
string[] products = { "Chai", "Tofu", "Chang", "Ikura" };
int[] qty = { 5, 2, 8, 1 };
double[] prices = { 18, 23.25, 19, 31 };
for (int i = 0; i < products.Length; i++) {
    worksheet.Cells[i + 1, 0].Value = products[i];
    worksheet.Cells[i + 1, 1].Value = qty[i];
    worksheet.Cells[i + 1, 2].Value = prices[i];
}

// Row 0, column 0, 5 rows (header + 4 data rows), 4 columns.
Table table = new Table(0, 0, 5, 4, "Orders");
worksheet.Tables.Add(table, true);       // true: the first row holds the column names
table.StyleName = PredefinedTableStyleNames.Medium2;

// Calculated column: one formula for every data row; refer to columns as [Name].
table.Columns[3].Formula = "=[Qty]*[Price]";

// Total row: the table grows by one row (A1:D6).
table.HasTotalRow = true;
table.Columns[0].TotalRowLabel = "Total";
table.Columns[1].TotalRowFunction = TotalRowFunction.Sum;      // =SUBTOTAL(109,Orders[Qty])
table.Columns[3].TotalRowFunction = TotalRowFunction.Custom;
table.Columns[3].TotalRowFormula = "=SUM([Amount])";

// Structured references work in ordinary formulas too.
worksheet.Cells["F1"].Formula = "=SUM(Orders[Amount])";
workbook.Calculate();
Console.WriteLine($"{table.Range}: total amount = {worksheet.Cells["D6"].Value}");   // A1:D6: total amount = 319.5

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`TotalRowFunction`: None, Sum, Min, Max, Average, Count, CountNums, StdDev, Var, Custom (use `TotalRowFormula` or `TotalRowArrayFormula`). Built-in functions produce `SUBTOTAL` formulas, so the total reflects only visible (filtered) rows.

Column names: with `hasHeaders: true`, names come from the header cells; with `false`, a header row is inserted using names you assigned to `table.Columns[i].Name` before `Add`, or `Column1`, `Column2`... Renaming `TableColumn.Name` rewrites the header cell, and editing the header cell renames the column (calculated column formulas are updated).

## Table Options, Lookup, and Removal

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using FileStream input = File.OpenRead("input.xlsx");
using Workbook workbook = new Workbook(input);
Worksheet worksheet = workbook.Worksheets[0];

foreach (Table t in worksheet.Tables)
    Console.WriteLine($"{t.Name} {t.Range} style={t.StyleName} columns={t.Columns.Count}");

Table table = worksheet.Tables["Orders"];        // null if not found
if (table != null) {
    table.HasBandedRows = true;
    table.HasFirstColumn = true;                  // first-column style element
    table.HasLastColumn = false;
    table.HasBandedColumns = false;
    table.StyleName = PredefinedTableStyleNames.Light9;

    // Convert back to a plain range (keep data) or delete the table with its cells:
    worksheet.Tables.Remove(table, clearContent: false);
}

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`PredefinedTableStyleNames` has `Light1`-`Light21`, `Medium1`-`Medium28`, `Dark1`-`Dark11` (values are `"TableStyleLight1"`, ...). Set `StyleName = "None"` (or empty) to remove the style.

## Custom Table Styles

A `TableStyle` has elements (`WholeTable`, `HeaderRow`, `TotalRow`, `FirstColumn`, `LastColumn`, `FirstRowStripe`, `SecondRowStripe`, `FirstColumnStripe`, `SecondColumnStripe`, `FirstHeaderCell`, `LastHeaderCell`, `FirstTotalCell`, `LastTotalCell`). Each element's `Format` is a `DifferentialFormat`: like `CellFormat`, but every setting is optional (`DifferentialFontFormat`, `DifferentialSolidFillFormat`, `DifferentialBorderFormat` with `InsideHorizontal`/`InsideVertical`, `DifferentialAlignmentFormat`, `DifferentialProtectionFormat`, `NumberFormat`).

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Region";
worksheet.Cells["B1"].Value = "Sales";
for (int i = 1; i <= 6; i++) {
    worksheet.Cells[i, 0].Value = "Region " + i;
    worksheet.Cells[i, 1].Value = i * 1000;
}
Table table = new Table(0, 0, 7, 2, "Sales");
worksheet.Tables.Add(table, true);

// New style from scratch. Names are case-insensitive and unique; Add throws if the name exists.
TableStyle style = workbook.TableStyles["Corporate"] ?? workbook.TableStyles.Add("Corporate");
BorderLine outer = new BorderLine(BorderLineStyle.Medium, CellColor.FromRgb(31, 78, 121));
BorderLine inner = new BorderLine(BorderLineStyle.Thin, CellColor.FromRgb(189, 215, 238));
style.WholeTable.Format = new DifferentialFormat {
    Font = new DifferentialFontFormat().WithName("Segoe UI").WithSize(10),
    Borders = new DifferentialBorderFormat()
        .WithTop(outer).WithBottom(outer).WithLeft(outer).WithRight(outer)
        .WithInsideHorizontal(inner).WithInsideVertical(inner)
};
style.HeaderRow.Format = new DifferentialFormat {
    Font = new DifferentialFontFormat().WithBold(true).WithColor(CellColor.FromRgb(255, 255, 255)),
    Fill = new DifferentialSolidFillFormat(CellColor.FromRgb(31, 78, 121)),
    Alignment = new DifferentialAlignmentFormat().WithHorizontal(SpreadsheetHorizontalAlignment.Center)
};
style.FirstRowStripe.Format = new DifferentialFormat {
    Fill = new DifferentialSolidFillFormat(CellColor.FromColor(Color.AliceBlue))
};
style.FirstRowStripe.StripeSize = 2;      // 1-9 rows per stripe
style.SecondRowStripe.StripeSize = 2;

table.StyleName = style.Name;
table.HasBandedRows = true;

// Start from a predefined style: predefined styles are read-only, so clone them.
TableStyle copy = workbook.TableStyles[PredefinedTableStyleNames.Medium9].Clone("Medium9 Bold Total");
copy.TotalRow.Format = new DifferentialFormat {
    Font = DifferentialFontFormat.From(new FontFormat("Calibri", 11).WithBold(true))
};
workbook.TableStyles.Add(copy);

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Convert regular formatting with `DifferentialFormat.From(CellFormat)`, `DifferentialFontFormat.From(FontFormat)`, `DifferentialFillFormat.From(FillFormat)`, `DifferentialBorderFormat.From(BorderFormat)`, `DifferentialAlignmentFormat.From(AlignmentFormat)`, `DifferentialProtectionFormat.From(ProtectionFormat)`. Remove custom styles with `TableStyles.Remove(style)` / `RemoveAt(i)` / `Reset()`; tables that used a removed style keep the style name but lose its formatting.

## Filter a Worksheet Range (AutoFilter)

```csharp
using System;
using System.Drawing;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Region";
worksheet.Cells["B1"].Value = "Amount";
worksheet.Cells["C1"].Value = "OrderDate";
string[] regions = { "North", "West", "South", "North", "East", "West" };
int[] amounts = { 300, 800, 150, 900, 600, 50 };
for (int i = 0; i < regions.Length; i++) {
    worksheet.Cells[i + 1, 0].Value = regions[i];
    worksheet.Cells[i + 1, 1].Value = amounts[i];
    worksheet.Cells[i + 1, 2].SetDateValue(new DateTime(2024, 2 + i % 3, 10), new NumberFormat("m/d/yyyy"));
}

// The range includes the header row. Column indexes are offsets inside the range.
worksheet.AutoFilter = new AutoFilter(worksheet["A1:C7"]);
AutoFilter filter = worksheet.AutoFilter;

// Each assignment re-filters immediately; criteria on several columns combine with AND.
filter.Columns[0].Criteria = new ValueFilterCriteria("North", "West");
filter.Columns[1].Criteria = new ComparisonFilterCriteria(
    100, FilterComparisonOperator.GreaterThan,
    850, FilterComparisonOperator.LessThan, matchAll: true);   // 100 < x < 850

for (int row = 1; row <= 6; row++)
    if (worksheet.Rows[row].Visible)
        Console.WriteLine($"{worksheet.Cells[row, 0].Value} {worksheet.Cells[row, 1].Value}");   // North 300, West 800

// After you change data in the range, re-apply the criteria.
worksheet.Cells["B7"].Value = 500;
filter.Update();                                                    // West 500 is now visible

// Other criteria types:
filter.ClearCriteria();                                             // all rows visible again
filter.Columns[1].Criteria = new TopBottomFilterCriteria(3);        // top 3 values
filter.Columns[1].Criteria = new TopBottomFilterCriteria(10, bottom: true, percent: true);
filter.Columns[1].Criteria = new DynamicFilterCriteria(DynamicFilterType.AboveAverage);
filter.Columns[1].Clear();                                          // remove one column's criteria
filter.Columns[2].Criteria = new ValueFilterCriteria(Array.Empty<FilterValue>(),
    new[] { new DateGroup(new DateTime(2024, 3, 1), DateTimeGroupingType.Month) });   // March 2024
filter.Columns[2].Clear();
filter.Columns[0].Criteria = new FontColorFilterCriteria(CellColor.FromRgb(255, 0, 0));
worksheet["A3"].ApplyFill(new SolidFillFormat(CellColor.FromColor(Color.LightBlue)));
filter.Columns[0].Criteria = new FillFilterCriteria(CellColor.FromColor(Color.LightBlue));   // only row 3 visible

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);

// To remove the filter and show all rows: worksheet.AutoFilter = null;
```

| Criteria | Constructor |
|---|---|
| `ValueFilterCriteria` | `(params FilterValue[] values)`, `(IEnumerable<FilterValue> values, IEnumerable<DateGroup> dateGroups)`; include `FilterValue.Blank` to show empty cells |
| `ComparisonFilterCriteria` | `(value, op)` or `(value1, op1, value2, op2, matchAll)`; `FilterComparisonOperator`: Equal, NotEqual, LessThan, LessThanOrEqual, GreaterThan, GreaterThanOrEqual |
| `TopBottomFilterCriteria` | `(int value)` or `(int value, bool bottom, bool percent)` |
| `DynamicFilterCriteria` | `(DynamicFilterType)`: AboveAverage, BelowAverage, Today, Yesterday, Tomorrow, This/Last/NextWeek, This/Last/NextMonth, This/Last/NextQuarter, This/Last/NextYear, YearToDate, Quarter1-Quarter4, January-December |
| `FillFilterCriteria` | `(CellColor)` or `(FillFormat)` |
| `FontColorFilterCriteria` | `(CellColor)` |

`FilterValue` converts implicitly from `string`, `int`, `double`, `bool`, `DateTime`, and `CellValue`; `DateTimeGroupingType` is Year, Month, Day, Hour, Minute, Second. Other members: `AutoFilterColumn.ButtonHidden`, `AutoFilter.ExpandRange`, `AutoFilter.RowIndex`/`ColumnIndex`/`RowCount`/`ColumnCount`. The filter and its criteria are saved to XLSX and restored on load.

## Filter a Table

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Product";
worksheet.Cells["B1"].Value = "Amount";
worksheet.Cells["A2"].Value = "Apple";
worksheet.Cells["B2"].Value = 10;
worksheet.Cells["A3"].Value = "Pear";
worksheet.Cells["B3"].Value = 20;
worksheet.Cells["A4"].Value = "Plum";
worksheet.Cells["B4"].Value = 30;
Table table = new Table(0, 0, 4, 2, "Fruit");
worksheet.Tables.Add(table, true);

// A table with a header row has its own filter; do not assign Worksheet.AutoFilter over it.
table.AutoFilter.Columns[1].Criteria = new ComparisonFilterCriteria(15, FilterComparisonOperator.GreaterThan);
Console.WriteLine(worksheet.Rows[1].Visible);   // False (Apple hidden)

worksheet.Cells["B2"].Value = 50;               // data changed in a hidden row
table.AutoFilter.Update();                      // Apple is visible again

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`TableAutoFilter` members: `Columns`, `Update()`, `ClearCriteria()`, `Enabled` (setting it to `false` removes the filter buttons and all criteria). The table filter excludes the total row.

## Sort

```csharp
using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Region";
worksheet.Cells["B1"].Value = "Amount";
string[] regions = { "North", "West", "South", "North", "East", "West" };
int[] amounts = { 300, 800, 150, 900, 600, 50 };
for (int i = 0; i < regions.Length; i++) {
    worksheet.Cells[i + 1, 0].Value = regions[i];
    worksheet.Cells[i + 1, 1].Value = amounts[i];
}

// Sort DATA rows only (A2:B7): the header is not detected and would be sorted too.
CellRange data = worksheet["A2:B7"];
data.Sort(columnOffset: 1, ascending: false);                // by Amount, descending
worksheet.Sort(data, 1, true);                               // same, via Worksheet

// Several keys: Region A-Z, then Amount Z-A. ColumnOffset is relative to the range.
data.Sort(new SortField[] {
    new ValueSortField(columnOffset: 0, descending: false),
    new ValueSortField(columnOffset: 1, descending: true)
});

// Rows whose column-A cell has a yellow fill go first (Descending = true moves them last).
worksheet["A4"].ApplyFill(new SolidFillFormat(CellColor.FromColor(Color.Yellow)));
data.Sort(new SortField[] {
    new FillSortField(0, new SolidFillFormat(CellColor.FromColor(Color.Yellow))),
    new FontColorSortField(0, CellColor.FromRgb(255, 0, 0))
});

// Custom comparison (case-sensitive ordinal text order).
ValueSortField byName = new ValueSortField(0);
byName.Comparer = Comparer<CellValue>.Create((x, y) => string.CompareOrdinal(x.TextValue, y.TextValue));
data.Sort(new SortField[] { byName });

for (int row = 1; row <= 6; row++)
    Console.WriteLine($"{worksheet.Cells[row, 0].Value} {worksheet.Cells[row, 1].Value}");

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`Table.Sort(columnOffset, ascending)` and `Table.Sort(IEnumerable<SortField>)` sort only the table's data rows; the header and total rows stay in place.

## Gotchas

- `new Table(...)` takes zero-based indexes and a row **count** that includes the header row. There is no `Tables.Add(CellRange, bool)` overload: create the `Table`, then `Add` it.
- Table names must start with a letter or underscore, contain no spaces, and not look like a cell reference (`T1`, `AB12`, `R1C1`, `R`, `C`); otherwise `InvalidOperationException` ("The table name is invalid"). Tables cannot overlap other tables (`InvalidOperationException`).
- `HasTotalRow = true` adds a row below the table: it inserts cells under the table columns only and shifts the content below them down (cells outside the table columns do not move, so rows can become misaligned). `HasHeaderRow = false` removes the header row from the table range and clears it.
- Assigning `Worksheet.AutoFilter` to a range that contains a table throws `InvalidOperationException`; use `table.AutoFilter`.
- Setting `Criteria` (and `ClearCriteria()`) applies immediately. Call `Update()` after you change cell values, add rows, or want to re-evaluate dynamic (date) criteria.
- Read filter results through `worksheet.Rows[i].Visible`; filtering only hides rows, it never deletes them.
- `CellRange.Sort` has no header detection. Pass the range without the header row, or use `Table.Sort`.
- `Tables.Remove(table, false)` keeps data, but structured references (`Orders[Amount]`) in formulas are rewritten to absolute ranges (`Sheet1!$D$2:$D$5`).
- Predefined table styles are read-only (modifying them throws `NotSupportedException`); clone them with `TableStyle.Clone(newName)` and `TableStyles.Add(copy)`.
