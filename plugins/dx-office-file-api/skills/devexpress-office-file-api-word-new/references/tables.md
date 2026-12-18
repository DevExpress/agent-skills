# Tables

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Create a table and fill its cells with text
- Read tables and cell text from an existing document
- Add, insert, or remove rows, cells, and columns
- Merge or split cells
- Set table and cell widths, row heights, borders, cell shading, and alignment
- Repeat a header row on each page
- Create a table style with conditional formatting (header row, banded rows)
- Put a table inside a table cell, or float a table with text wrapping around it
- Copy or remove a table

## Concept

A `Table` is a `Block`, like a `Paragraph`. You add it to a block container: `WordDocument.Body`, a `TableCell.Content` collection (nested table), a `Header`/`Footer`, comment content, or a text box.

```
Table
├── Properties (TableProperties)              alignment, indent, borders, cell margins, back color
├── PreferredWidth, Layout, Look, StyleName, Positioning, Title, Description
└── Rows (TableRowCollection): TableRow
    ├── Properties (TableRowProperties)       RepeatAsHeaderRow, BreakAcrossPages
    ├── Height (TableRowHeight)
    └── Cells (TableCellCollection): TableCell
        ├── Properties (TableCellProperties)  BackColor, Borders, Margins, VerticalAlignment
        ├── PreferredWidth, TextDirection, ColumnSpan, VerticalMerging
        └── Content (BlockCollection): Paragraph, Table
```

`new Table(rowCount, columnCount)` creates the grid. **New cells contain no blocks.** To put text in a cell, add `new Paragraph(text)` to `TableCell.Content`. The constructor applies the style named by the static `Table.DefaultStyleName` (`"Table Simple 1"`). A new document contains only two table styles: `Normal Table` and `Table Simple 1`.

Sizes (widths, heights, margins, indents, border thickness, offsets) are in document units: 1/300 of an inch. 1 pt = 300/72 ≈ 4.17 units.

## Create a Table

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.Body.AddParagraph("Quarterly Sales");

string[,] data = {
    { "Region", "Q1", "Q2" },
    { "North", "$12,000", "$15,500" },
    { "South", "$9,800", "$11,200" }
};
var table = new Table(data.GetLength(0), data.GetLength(1));
for (int r = 0; r < data.GetLength(0); r++)
    for (int c = 0; c < data.GetLength(1); c++)
        table.Rows[r].Cells[c].Content.Add(new Paragraph(data[r, c]));   // cells start empty
document.Body.Add(table);            // end of body; Body.Insert(index, table) for a position

document.Body.AddParagraph("Source: regional offices.");

using var output = File.Create("tables.docx");
document.Save(output, DocumentFormat.Docx);
```

You can fill the table before or after you add it to the body. An empty cell is valid: on save, the API writes the required empty paragraph into it.

## Read Tables and Cell Text

`foreach` over `Body` returns top-level blocks only. Nested tables are inside `TableCell.Content`. `TableCell.GetText()`, `TableRow.GetText()`, and `Table.GetText()` return text with a paragraph separator (`\r\n`) after each paragraph, so trim it.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var input = File.OpenRead("tables.docx");
using var document = new WordDocument(input);

foreach (Table table in AllTables(document.Body)) {
    Console.WriteLine($"Table {table.Rows.Count}x{table.Rows[0].Cells.Count}, style '{table.StyleName}'");
    foreach (TableRow row in table.Rows)
        Console.WriteLine(string.Join(" | ", row.Cells.Select(cell => cell.GetText().TrimEnd('\r', '\n'))));
}

// Top-level and nested tables, in document order.
static IEnumerable<Table> AllTables(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is not Table table)
            continue;
        yield return table;
        foreach (TableRow row in table.Rows)
            foreach (TableCell cell in row.Cells)
                foreach (Table nested in AllTables(cell.Content))
                    yield return nested;
    }
}
```

To get a cell's text through the body, `document.Body.GetText(document.Body.GetRange(cell))` also works.

## Add and Remove Rows, Cells, and Columns

| Method | Position | Copies cells and formatting from |
|---|---|---|
| `Rows.Append()` | End of table | Row above |
| `Rows.InsertBefore(index)` | Before row `index` | Row below the new row |
| `Rows.InsertAfter(index)` | After row `index` | Row below; the row above when inserting after the last row |
| `Cells.Append()` | End of row | Cell to the left |
| `Cells.InsertBefore(index)` | Before cell `index` | Cell to the right |
| `Cells.InsertAfter(index)` | After cell `index` | Cell to the left |

All methods return the new `TableRow`/`TableCell`, which is empty. Remove with `Rows.Remove(row)`, `Rows.RemoveAt(index)`, `Cells.Remove(cell)`, `Cells.RemoveAt(index)`. `Rows.First`/`Rows.Last` and `Cells.First`/`Cells.Last` return the ends.

There is no column object. To add a column, add a cell to every row. To remove a column, remove the cell at the same index from every row.

```csharp
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var input = File.OpenRead("tables.docx");
using var document = new WordDocument(input);
Table table = document.Body.OfType<Table>().First();     // Region / North / South

TableRow west = table.Rows.InsertAfter(1);                // after North
west.Cells[0].Content.Add(new Paragraph("West"));

TableRow total = table.Rows.Append();                     // last row
total.Cells[0].Content.Add(new Paragraph("Total"));

table.Rows.RemoveAt(3);                                   // South

// Column edits: switch to fixed layout while you add or remove cells (see Gotchas).
TableLayoutType? layout = table.Layout;
table.Layout = TableLayoutType.Fixed;

// Add a column: one new cell per row.
foreach (TableRow row in table.Rows)
    row.Cells.Append();
table.Rows.First.Cells.Last.Content.Add(new Paragraph("Q3"));

// Remove the second column (Q1).
foreach (TableRow row in table.Rows)
    row.Cells.RemoveAt(1);

table.Layout = layout;      // restore the previous layout

using var output = File.Create("tables-edited.docx");
document.Save(output, DocumentFormat.Docx);
```

`Cells.Append()` on one row adds a cell to that row only; rows can have different cell counts. Check the grid with `TableCell.ColumnSpan` and `TableRow.GridBefore`/`GridAfter` (grid columns skipped before/after the row's cells). The API never removes the last row of a table or the last cell of a row: `RemoveAt`/`Remove`/`Clear` leave one. To delete the whole table, remove the table block (see [Copy and Remove Tables](#copy-and-remove-tables)).

## Merge and Split Cells

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
var table = new Table(4, 4);
document.Body.Add(table);
table.PreferredWidth = TableWidth.Percent(100);
for (int r = 0; r < 4; r++)
    for (int c = 0; c < 4; c++)
        table.Rows[r].Cells[c].Content.Add(new Paragraph($"R{r}C{c}"));

// Horizontal merge: row 0 now has 3 cells; the first has ColumnSpan = 2.
table.MergeCells(table.Rows[0].Cells[0], table.Rows[0].Cells[1]);

// Vertical merge: both rows keep their cell; VerticalMerging is Restart, then Continue.
table.MergeCells(table.Rows[1].Cells[0], table.Rows[2].Cells[0]);

// Split the last cell into 2 rows x 2 columns (inserts a table row).
table.SplitCell(table.Rows[3].Cells[3], 2, 2);

using var output = File.Create("merge-split.docx");
document.Save(output, DocumentFormat.Docx);
```

- `MergeCells(from, to)`: the two cells are opposite corners of a rectangle, in any order. The area grows to include any merged cell it touches. The top-left cell gets the paragraphs of all merged cells.
- `SplitCell(cell, rowCount, columnCount)`: the source cell keeps its content as the top-left part. New cells are empty. A split into rows inserts table rows and vertically merges the other cells of the source row.
- `TableCell.ColumnSpan` shows a horizontal merge. `TableCell.VerticalMerging` (`None`, `Restart`, `Continue`) shows a vertical merge. `Continue` cells stay in their rows and have no content.

## Format Tables, Rows, and Cells

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;

using var document = new WordDocument();
var table = new Table(40, 3);
document.Body.Add(table);
for (int r = 0; r < table.Rows.Count; r++)
    for (int c = 0; c < 3; c++)
        table.Rows[r].Cells[c].Content.Add(new Paragraph(r == 0 ? $"Header {c + 1}" : $"Item {r}.{c + 1}"));

// Table: 80% of the text width, centered, fixed layout (widths do not change with content).
table.PreferredWidth = TableWidth.Percent(80);
table.Properties.Alignment = TableAlignment.Center;
table.Layout = TableLayoutType.Fixed;

// Borders: 0.75 pt single line (1 pt = 300/72 units) on all edges and inner lines.
var border = new TableBorder(BorderLineStyle.Single, 3.125f, new OfficeColor(Color.SteelBlue));
TableBorders borders = table.Properties.Borders;
borders.Left = border;
borders.Top = border;
borders.Right = border;
borders.Bottom = border;
borders.InsideHorizontal = border;
borders.InsideVertical = border;
table.Properties.CellMargins.Left = 30;      // 0.1 inch
table.Properties.CellMargins.Right = 30;

// Column widths: set the same cell width in every row (percent of the table width).
foreach (TableRow row in table.Rows) {
    row.Cells[0].PreferredWidth = TableWidth.Percent(50);
    row.Cells[1].PreferredWidth = TableWidth.Percent(25);
    row.Cells[2].PreferredWidth = TableWidth.Percent(25);
}

// Header row: repeats at the top of each page, shaded, at least 0.3 inch high.
TableRow header = table.Rows[0];
header.Properties.RepeatAsHeaderRow = true;
header.Properties.BreakAcrossPages = false;
header.Height = TableRowHeight.AtLeast(90);
foreach (TableCell cell in header.Cells) {
    cell.Properties.BackColor = new OfficeColor(Color.AliceBlue);
    cell.Properties.VerticalAlignment = TableCellVerticalAlignment.Center;
    cell.Properties.Borders.Bottom = new TableBorder(BorderLineStyle.Double, 6.25f, new OfficeColor(Color.SteelBlue));
}

// Alternative text for accessibility.
table.Title = "Inventory";
table.Description = "Items with three attributes.";

using var output = File.Create("formatted-table.docx");
document.Save(output, DocumentFormat.Docx);
```

| Object | Members |
|---|---|
| `Table` | `PreferredWidth` (`TableWidth`), `Layout` (`TableLayoutType.AutoFit`/`Fixed`), `RightToLeft`, `StyleName`, `Look`, `Positioning`, `Title`, `Description` |
| `Table.Properties` (`TableProperties`) | `Alignment` (`TableAlignment.Left`/`Center`/`Right`), `Indent`, `CellSpacing`, `CellMargins` (`Left`/`Top`/`Right`/`Bottom`), `Borders` (`TableBorders`), `BackColor` |
| `TableRow` | `Height` (`TableRowHeight.AtLeast(v)`, `TableRowHeight.Exactly(v)`, `TableRowHeight.Auto`), `GridBefore`, `GridAfter` |
| `TableRow.Properties` (`TableRowProperties`) | `RepeatAsHeaderRow`, `BreakAcrossPages`, `Alignment` |
| `TableCell` | `PreferredWidth`, `TextDirection` (`TableCellTextDirection.Upward`, ...) |
| `TableCell.Properties` (`TableCellProperties`) | `BackColor` (shading), `Borders` (`TableCellBorders`: `Left`/`Top`/`Right`/`Bottom`), `Margins`, `VerticalAlignment` (`Top`/`Center`/`Bottom`), `WordWrap` |

- `TableWidth.Fixed(units)`, `TableWidth.Percent(50)` (50%), `TableWidth.Auto`. A table percent is relative to the width available to the table; a cell percent is relative to the table width.
- `new TableBorder(BorderLineStyle style, float thickness, OfficeColor color)`; `BorderLineStyle.None` hides a border. `TableBorders.Reset()` and `TableCellBorders.Reset()` clear all borders.
- A `null` formatting property means "take it from the table style". Direct formatting wins over the style. `Table.Properties = null` (also for rows and cells) clears direct formatting; the property then returns a new empty object, never `null`.
- Horizontal cell text alignment is a paragraph property: `paragraph.Properties.Alignment = ParagraphAlignment.Center` (see [Text and Paragraphs](text-and-paragraphs.md)).

## Table Styles and Conditional Formatting

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;

using var document = new WordDocument();

TableStyle style = document.TableStyles.Add("Price List");     // throws if the name exists
style.ParentName = "Table Simple 1";
style.CharacterProperties.FontSize = 10;

var headerStyle = new TableConditionalStyle();
headerStyle.CharacterProperties.Bold = true;
headerStyle.CharacterProperties.ForeColor = new OfficeColor(Color.White);
headerStyle.TableCellProperties.BackColor = new OfficeColor(Color.SteelBlue);
style.ConditionalStyles.Add(TableConditionalStyleType.FirstRow, headerStyle);

var banding = new TableConditionalStyle();
banding.TableCellProperties.BackColor = new OfficeColor(Color.AliceBlue);
style.ConditionalStyles.Add(TableConditionalStyleType.OddRowBanding, banding);

string[,] data = { { "Product", "Price" }, { "Chai", "18.00" }, { "Chang", "19.00" }, { "Konbu", "6.00" } };
var table = new Table(4, 2) {
    StyleName = style.Name,
    Look = TableLookTypes.ApplyFirstRow          // combine flags with |
};
for (int r = 0; r < 4; r++)
    for (int c = 0; c < 2; c++)
        table.Rows[r].Cells[c].Content.Add(new Paragraph(data[r, c]));
document.Body.Add(table);

using var output = File.Create("table-style.docx");
document.Save(output, DocumentFormat.Docx);
```

- `TableStyle` sections: `TableProperties`, `TableRowProperties`, `TableCellProperties`, `ParagraphProperties`, `CharacterProperties`, `ConditionalStyles`.
- `TableConditionalStyleType`: `FirstRow`, `LastRow`, `FirstColumn`, `LastColumn`, `OddRowBanding`, `EvenRowBanding`, `OddColumnBanding`, `EvenColumnBanding`, `TopLeftCell`, `TopRightCell`, `BottomLeftCell`, `BottomRightCell`.
- `Table.Look` (`TableLookTypes` flags) selects which conditional styles apply: `ApplyFirstRow`, `ApplyLastRow`, `ApplyFirstColumn`, `ApplyLastColumn`, `DoNotApplyRowBanding`, `DoNotApplyColumnBanding`, `None`.
- To make every new table use your style, set `Table.DefaultStyleName = "Price List"` (static, process-wide) after you add the style.
- Style management (copy, remove, inheritance): [Formatting and Styles](formatting-and-styles.md).

## Nested Tables

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
var outer = new Table(1, 2);
outer.PreferredWidth = TableWidth.Percent(100);
outer.Rows[0].Cells[0].Content.Add(new Paragraph("Contact details"));

var inner = new Table(2, 2);
inner.Rows[0].Cells[0].Content.Add(new Paragraph("Phone"));
inner.Rows[0].Cells[1].Content.Add(new Paragraph("555-0100"));
inner.Rows[1].Cells[0].Content.Add(new Paragraph("Email"));
inner.Rows[1].Cells[1].Content.Add(new Paragraph("info@example.com"));
outer.Rows[0].Cells[1].Content.Add(inner);          // nested table

document.Body.Add(outer);

using var output = File.Create("nested-table.docx");
document.Save(output, DocumentFormat.Docx);
```

A cell can hold only a table. On save, the API adds the empty paragraph that Word requires after it, so a reloaded cell contains `Table, Paragraph`.

## Floating Tables

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
var table = new Table(3, 2);
table.PreferredWidth = TableWidth.Fixed(900);                 // 3 inches
table.Rows[0].Cells[0].Content.Add(new Paragraph("Key figures"));
document.Body.Add(table);
document.Body.AddParagraph("This paragraph wraps around the table on the right margin.");

TablePositioning positioning = table.Positioning;
positioning.TextWrapping = TableTextWrapping.Around;          // required: other settings work only with Around
positioning.HorizontalPosition = new TableAlignedHorizontalPosition(
    TableHorizontalAlignment.Right, TableRelativeHorizontalPosition.Margin);
positioning.VerticalPosition = new TableOffsetVerticalPosition(0, TableRelativeVerticalPosition.Paragraph);
positioning.DistanceFromText.Left = 60;                       // 0.2 inch gap to the text
positioning.AllowOverlap = false;

using var output = File.Create("floating-table.docx");
document.Save(output, DocumentFormat.Docx);
```

Horizontal position: `TableAlignedHorizontalPosition(alignment, relativeTo)` or `TableOffsetHorizontalPosition(offset, relativeTo)`, relative to `Page`, `Margin`, or `Column`. Vertical position: `TableAlignedVerticalPosition` or `TableOffsetVerticalPosition`, relative to `Page`, `Margin`, or `Paragraph`. Nested tables do not float: they keep their positioning settings but render inline.

## Copy and Remove Tables

```csharp
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var input = File.OpenRead("tables.docx");
using var document = new WordDocument(input);
Table source = document.Body.OfType<Table>().First();

var copy = (Table)source.Clone();      // rows, cells, content, formatting, style, positioning
document.Body.Add(copy);

document.Body.Remove(source);          // or Body.RemoveAt(index); nested: cell.Content.Remove(table)

using var output = File.Create("tables-copy.docx");
document.Save(output, DocumentFormat.Docx);
```

## Gotchas

- **New cells are empty.** `Cells[i].Content` of a new table, a new row, or a new cell has `Count == 0`. Add `new Paragraph(text)`; there is no `cell.Text` setter.
- **One element, one place.** Adding a table that is already in the body again throws `InvalidOperationException` ("A document element can occur only once in a document fragment"). Use `Clone()` to repeat it.
- **`Rows.Clear()` and `Cells.Clear()` keep one row/cell.** The last row and the last cell are never removed. Remove the `Table` block to delete the table.
- **Column edits can stagger the grid.** When the cells contain paragraphs and the table uses auto-fit layout (the default), adding or removing one cell per row can leave the grid misaligned: new or neighbor cells get growing `ColumnSpan` values (1, 2, 3, ...) and rows get `GridAfter` gaps. Set `table.Layout = TableLayoutType.Fixed` before you add or remove cells and restore the old value after all cell edits, or create the table with the final column count. Check the result with `ColumnSpan`/`GridAfter`.
- **`new Table(0, n)` throws `ArgumentException`.** Both counts must be at least 1.
- **Unknown style names are accepted.** `Table.StyleName = "Table Grid"` compiles and runs, but a new document has no such style (only `Normal Table` and `Table Simple 1`). Add the style with `document.TableStyles.Add(...)` first. Adding a duplicate name throws `InvalidOperationException`.
- **`foreach (var block in document.Body)` skips nested tables** and tables in headers, footers, and comments. Recurse into `TableCell.Content` and other containers.
- **Cell text ends with `\r\n`.** Trim `TableCell.GetText()` before comparing.
- **Units are 1/300 inch, not points.** `TableBorder` thickness `6.25f` is 1.5 pt.
