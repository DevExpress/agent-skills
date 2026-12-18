# Advanced Features — DevExpress Excel Export Library

This reference covers the advanced capabilities of the Excel Export Library beyond basic cell writing: tables, formulas, sparklines, pictures, printing, row/column grouping, AutoFilter, and data validation.

## When to Use This Reference

Use this when you need to:
- Create Excel tables (IXlTable) with built-in styles, banding, and calculated columns
- Write cell formulas using string parsing, expression objects, or low-level tokens
- Create shared formulas (applied across a range at once)
- Add SUBTOTAL aggregation rows
- Insert sparklines (line, column, win/loss charts) and customize their appearance
- Embed pictures in a worksheet and add hyperlinks to them
- Configure print settings: page orientation, margins, headers/footers, page breaks, print titles
- Group rows or columns with outline levels
- Enable AutoFilter on a data range with optional pre-configured filter criteria
- Add data validation rules to cell ranges

## Tables (IXlTable)

Excel tables provide built-in banding, sorting, and filtering UI. Tables are written with the rows: start the table on its header row (`BeginTable`), write the data rows, then end it with `EndTable`. With a total row, call `EndTable(table, true)` on a row of its own after the last data row.

### Key Classes

| Class/Interface | Purpose |
|----------------|---------|
| `IXlTable` | A table in a worksheet |
| `IXlTableColumn` | A column within a table |
| `XlBuiltInTableStyleId` | Built-in table style names (`Light1`–`Light21`, `Medium1`–`Medium28`, `Dark1`–`Dark11`) |

### Create a Table

```csharp
// Tables in Excel Export Library are row-based (streaming API).
// Call BeginTable on the header row. Call EndTable on the last data row,
// or, for a total row, on one more row of its own.

IXlTable table;

// 1. Write the header row and begin the table
using (IXlRow headerRow = sheet.CreateRow())
{
    table = headerRow.BeginTable(new[] { "Product", "Q1", "Q2", "Total" }, hasHeaderRow: true);
    table.Style.Name = XlBuiltInTableStyleId.Medium2;
    table.Columns[0].TotalRowLabel = "Total";
    table.Columns[3].TotalRowFunction = XlTotalRowFunction.Sum;
}

// 2. Write data rows
using (IXlRow row = sheet.CreateRow())
{
    using (IXlCell cell = row.CreateCell()) { cell.Value = "Widget A"; }
    using (IXlCell cell = row.CreateCell()) { cell.Value = 15000; }
    using (IXlCell cell = row.CreateCell()) { cell.Value = 18500; }
    using (IXlCell cell = row.CreateCell()) { cell.Value = 33500; }
}

using (IXlRow row = sheet.CreateRow())
{
    using (IXlCell cell = row.CreateCell()) { cell.Value = "Widget B"; }
    using (IXlCell cell = row.CreateCell()) { cell.Value = 22000; }
    using (IXlCell cell = row.CreateCell()) { cell.Value = 19800; }
    using (IXlCell cell = row.CreateCell()) { cell.Value = 41800; }
    // Without a total row: lastDataRow.EndTable(table, hasTotalRow: false);
}

// 3. The total row is a row of its own: EndTable on the last data row with
// hasTotalRow: true throws "Cannot create a total row in the current position".
// The row gets the labels and SUBTOTAL(109, Table1[Total]) formulas from the columns.
using (IXlRow totalRow = sheet.CreateRow())
{
    totalRow.EndTable(table, hasTotalRow: true);
}
```

### Calculated Columns

```csharp
// Column D gets a formula automatically applied to all data rows
// (for the string overload, create the exporter with a formula parser: .xls needs it, .xlsx uses it to validate the text)
table.Columns[3].SetFormula("=[Qty]*[Unit Price]");
// [ColumnName] syntax refers to other table columns by name
```

## Formulas

Three methods are available for writing formulas, ordered from simplest to most flexible.

### Method 1: String Formula (XlFormulaParser: required for .xls, validates .xlsx)

```csharp
// Create the exporter with a formula parser: .xls throws "Formula parser required for this operation." without one;
// .xlsx writes the text as is without one, and with one a formula it cannot parse throws InvalidOperationException.
// XlFormulaParser lives in DevExpress.Spreadsheet (DevExpress.Document.Processor package).
IXlExporter exporter = XlExport.CreateExporter(XlDocumentFormat.Xlsx, new DevExpress.Spreadsheet.XlFormulaParser());

// Then in a cell:
cell.SetFormula("=IF(B2>100, B2*0.9, B2)");
cell.SetFormula("=SUM(C2:C20)");
cell.SetFormula("=VLOOKUP(A2, Sheet2!A:B, 2, FALSE)");
```

Always use **invariant (English) function names** — they are locale-independent.

### Method 2: Expression Objects (no parser needed)

Build formulas from `XlFunc` (functions), `XlOper` (operators), and `XlFunc.Param` (constants):

```csharp
// =SUM($D$2:$D$10) + 100
IXlFormulaParameter sumRange = XlFunc.Sum(
    XlCellRange.FromLTRB(3, 1, 3, 9).AsAbsolute()); // $D$2:$D$10
IXlFormulaParameter fee = XlFunc.Param(100);
cell.SetFormula(XlOper.Add(sumRange, fee));

// =IF(B2>15, C2*B2*0.8, C2*B2)
// Cell references: XlCellRange is itself a formula parameter
IXlFormulaParameter qty = new XlCellRange(new XlCellPosition(1, row.RowIndex));   // B (col=1)
IXlFormulaParameter price = new XlCellRange(new XlCellPosition(2, row.RowIndex)); // C (col=2)
cell.SetFormula(XlFunc.If(
    XlOper.Greater(qty, XlFunc.Param(15)),
    XlOper.Multiply(XlOper.Multiply(price, qty), XlFunc.Param(0.8)),
    XlOper.Multiply(price, qty)));
```

### Method 3: SUBTOTAL (no parser needed)

```csharp
// SUBTOTAL(109, C2:C10) — SUM that skips hidden rows (rows of collapsed groups too).
// For group and grand totals use ignoreHidden: false, which writes SUBTOTAL(9, ...)
// (see Row and Column Grouping).
cell.SetFormula(XlFunc.Subtotal(
    XlCellRange.FromLTRB(2, 1, 2, 9),  // C2:C10 (0-based column 2)
    XlSummary.Sum,
    ignoreHidden: true));
```

### Shared Formulas

Apply the same formula pattern to a range of cells (efficient storage):

```csharp
// The formula in the first cell serves as the template
// Excel adjusts relative references for each subsequent cell automatically
using (IXlCell cell = row.CreateCell())
{
    cell.SetSharedFormula("=B2*C2", XlCellRange.FromLTRB(3, 1, 3, 10));
}
// Subsequent cells in the range reference the shared formula
// by calling SetSharedFormula with only the range (no formula string)
```

## Sparklines

Sparklines are small in-cell charts placed in a single column alongside data rows.

```csharp
// Data in columns A-D (rows 1-5), sparklines in column E
XlSparklineGroup sparklineGroup = new XlSparklineGroup(
    XlCellRange.FromLTRB(0, 1, 3, 5),  // data range (A2:D6)
    XlCellRange.FromLTRB(4, 1, 4, 5)); // sparkline location (E2:E6)

// Type: Line, Column, or WinLoss
sparklineGroup.SparklineType = XlSparklineType.Line;

// Customize appearance
sparklineGroup.DisplayMarkers = true;
sparklineGroup.HighlightHighest = true;
sparklineGroup.HighlightLowest = true;
sparklineGroup.ColorSeries = XlColor.FromTheme(XlThemeColor.Accent1, 0.0);
sparklineGroup.ColorHigh = XlColor.FromArgb(0x00, 0xB0, 0x50);  // green for high
sparklineGroup.ColorLow = XlColor.FromArgb(0xFF, 0x00, 0x00);   // red for low

// Axis settings
sparklineGroup.MinScaling = XlSparklineAxisScaling.Custom;    // fixed minimum
sparklineGroup.ManualMin = 0;
sparklineGroup.MaxScaling = XlSparklineAxisScaling.Group;     // same scale for all

sheet.SparklineGroups.Add(sparklineGroup);
```

## Pictures

Embed images in a worksheet by specifying a cell anchor.

```csharp
using DevExpress.Drawing; // DXImage, DXImageFormat

// Load image data
using (FileStream imageStream = File.OpenRead("logo.png"))
using (IXlPicture picture = sheet.CreatePicture())
{
    picture.SetImage(DXImage.FromStream(imageStream), DXImageFormat.Png);

    // Anchor to cells B2:D5
    picture.SetTwoCellAnchor(
        new XlAnchorPoint(1, 1, 0, 0),   // top-left: column B (1), row 2 (1), zero offsets
        new XlAnchorPoint(3, 4, 0, 0),   // bottom-right: column D (3), row 5 (4)
        XlAnchorType.TwoCell);           // move and resize with cells

    // Optional: add a hyperlink to the picture (HyperlinkClick is read-only; set its properties)
    picture.HyperlinkClick.TargetUri = "https://www.devexpress.com";
}
```

## Printing

Configure page layout and print settings through `IXlSheet` properties.

```csharp
// Page orientation and paper size
sheet.PageSetup = new XlPageSetup();
sheet.PageSetup.PaperKind = DevExpress.Drawing.Printing.DXPaperKind.A4;
sheet.PageSetup.PageOrientation = XlPageOrientation.Landscape;
sheet.PageSetup.FitToPage = true;
sheet.PageSetup.FitToWidth = 1;  // fit all columns to 1 page wide
sheet.PageSetup.FitToHeight = 0; // unlimited pages tall
// FitToWidth/FitToHeight take effect only with FitToPage = true. Manual page breaks
// (RowPageBreaks) are written as well: when asked for both, set both; do not replace
// fit-to-width with a fixed Scale.

// Page margins (in inches)
sheet.PageMargins = new XlPageMargins();
sheet.PageMargins.Left = 0.5;
sheet.PageMargins.Right = 0.5;
sheet.PageMargins.Top = 0.75;
sheet.PageMargins.Bottom = 0.75;
sheet.PageMargins.Header = 0.3;
sheet.PageMargins.Footer = 0.3;

// Print options
sheet.PrintOptions = new XlPrintOptions();
sheet.PrintOptions.GridLines = false;
sheet.PrintOptions.HorizontalCentered = true;
sheet.PageSetup.BlackAndWhite = false;

// Headers and footers (HeaderFooter is read-only; set its properties)
sheet.HeaderFooter.OddHeader = "&CMonthly Sales Report";   // centered header
sheet.HeaderFooter.OddFooter = "&LConfidential&RPage &P of &N"; // left + right footer
// &L=left, &C=center, &R=right, &P=page number, &N=total pages, &D=date, &T=time

// Print titles (repeat rows/columns on each page; PrintTitles is read-only)
sheet.PrintTitles.SetRows(0, 0);     // repeat row 1 (index 0) on every page
sheet.PrintTitles.SetColumns(0, 0);  // repeat column A (index 0) on every page

// Manual page breaks (0-based row/column indices)
sheet.RowPageBreaks.Add(24);    // insert a horizontal break before row 25 (0-based index 24)
sheet.ColumnPageBreaks.Add(5);  // insert a vertical break before column F (0-based index 5)
```

## Row and Column Grouping

Group rows or columns to create a collapsible outline.

```csharp
// Summary rows (subtotals) under their details: put the outline button on the summary row.
// The default writes summaryBelow="0" (summary above the group). Set it right after
// CreateSheet(), before any column or row (the header row too): later it is ignored.
sheet.OutlineProperties.SummaryBelow = true;

// Rows (or columns) created between BeginGroup and EndGroup form one outline group
sheet.BeginGroup(false); // false = expanded, true = collapsed
for (int i = 0; i < 5; i++)
{
    using (IXlRow row = sheet.CreateRow())
    {
        // ... write cells (rows 2-6, amounts in column C)
    }
}
sheet.EndGroup();

// Group total under the group, outside it. Use SUBTOTAL(9, ...) for every group total, not SUM:
// a grand total SUBTOTAL(9, C2:C<last>) over all rows then skips the group totals and
// does not count them twice. ignoreHidden: false (9, not 109) keeps collapsed rows in the sum.
using (IXlRow row = sheet.CreateRow())
using (IXlCell cell = row.CreateCell(2))
    cell.SetFormula(XlFunc.Subtotal(XlCellRange.FromLTRB(2, 1, 2, 5), XlSummary.Sum, false)); // SUBTOTAL(9,C2:C6)

// Group columns B-D the same way (create columns before any rows)
sheet.BeginGroup(false);
using (IXlColumn col = sheet.CreateColumn(1)) { }
using (IXlColumn col = sheet.CreateColumn(2)) { }
using (IXlColumn col = sheet.CreateColumn(3)) { }
sheet.EndGroup();
```

## AutoFilter

Enable the AutoFilter dropdown buttons on a data range:

```csharp
// Enable on all data written so far
sheet.AutoFilterRange = sheet.DataRange;

// Or specify a fixed range
sheet.AutoFilterRange = XlCellRange.FromLTRB(0, 0, 3, 0); // header row only — Excel infers the data range
```

Pre-configure a filter criterion programmatically:

```csharp
// Filter column B (index 1) to show only values > 1000
XlCustomFilters customFilter = new XlCustomFilters(
    new XlCustomFilterCriteria(XlFilterOperator.GreaterThan, 1000));
// Column id: 0-based, relative to AutoFilterRange start
XlFilterColumn filterCol = new XlFilterColumn(1, customFilter);
sheet.AutoFilterColumns.Add(filterCol);
```

## Data Validation

Restrict cell input to a defined set of values or a range.

```csharp
// Drop-down list validation on C2:C100
XlDataValidation validation = new XlDataValidation();
validation.Ranges.Add(XlCellRange.FromLTRB(2, 1, 2, 99)); // column C, rows 2-100

validation.Type = XlDataValidationType.List;
validation.ListValues.Add("Pending");
validation.ListValues.Add("Approved");
validation.ListValues.Add("Rejected");
// Or use cells as the source (see "List from another sheet" below)

validation.ShowDropDown = true; // default: true shows the in-cell arrow; false hides it
validation.ShowErrorMessage = true;
validation.ErrorStyle = XlDataValidationErrorStyle.Stop;
validation.ErrorTitle = "Invalid Input";
validation.ErrorMessage = "Please select a value from the list.";

validation.ShowInputMessage = true;
validation.PromptTitle = "Status";
validation.InputPrompt = "Choose the approval status.";

sheet.DataValidations.Add(validation);
```

### List from Another Sheet

```csharp
// Order sheet: dropdown in A2:A51 from the products on a hidden sheet written later
XlDataValidation productList = new XlDataValidation();
productList.Ranges.Add(XlCellRange.FromLTRB(0, 1, 0, 50));
productList.Type = XlDataValidationType.List;
productList.ListRange = XlCellRange.Parse("Products!$A$2:$A$9");
productList.ShowErrorMessage = true;
productList.ErrorStyle = XlDataValidationErrorStyle.Stop;
sheet.DataValidations.Add(productList);

// ... after the Order sheet is disposed:
using (IXlSheet products = document.CreateSheet())
{
    products.Name = "Products";
    products.VisibleState = XlSheetVisibleState.Hidden; // IXlSheet has no Visible property
    // ... write the header and the product rows
}
```

A list whose source is on another sheet is written to the x14 extension list of the sheet (`<extLst>` → `<x14:dataValidation>` with `<xm:f>Products!$A$2:$A$9</xm:f>`), not to `<dataValidations>`. Excel reads it there; do not patch the file to move it.

### Numeric Range Validation

```csharp
XlDataValidation numValidation = new XlDataValidation();
numValidation.Ranges.Add(XlCellRange.FromLTRB(1, 1, 1, 99)); // column B, rows 2-100
numValidation.Type = XlDataValidationType.Decimal;
numValidation.Operator = XlDataValidationOperator.Between;
numValidation.Criteria1 = XlValueObject.FromObject(0);
numValidation.Criteria2 = XlValueObject.FromObject(100);
numValidation.ShowErrorMessage = true;
numValidation.ErrorStyle = XlDataValidationErrorStyle.Warning;
numValidation.ErrorMessage = "Value must be between 0 and 100.";
sheet.DataValidations.Add(numValidation);
```

## Configuration Summary

| Feature | Key property / method | Notes |
|---------|----------------------|-------|
| Table | `headerRow.BeginTable(string[], bool)` / `row.EndTable(IXlTable, bool)` | Row-based streaming API |
| Table style | `table.Style.Name = XlBuiltInTableStyleId.*` | 60+ built-in styles available |
| Totals row | `totalRow.EndTable(table, hasTotalRow: true)` | On a new row after the last data row; set `table.Columns[n].TotalRowFunction` / `TotalRowLabel` before |
| String formula | `cell.SetFormula(string)` | Pass an `XlFormulaParser` to the exporter (required for .xls, validates .xlsx) |
| Expression formula | `cell.SetFormula(IXlFormulaParameter)` | Use `XlFunc` and `XlOper` |
| Sparkline type | `sparklineGroup.SparklineType` | `Line`, `Column`, `WinLoss` |
| Picture format | `picture.SetImage(DXImage.FromStream(stream), DXImageFormat.Png)` | Also supports Jpeg, Bmp |
| Page orientation | `sheet.PageSetup.PageOrientation` | `Portrait` or `Landscape` |
| Page break (row) | `sheet.RowPageBreaks.Add(rowIndex)` | 0-based row index before which the break is inserted |
| Page break (column) | `sheet.ColumnPageBreaks.Add(colIndex)` | 0-based column index before which the break is inserted |
| Row/column group | `sheet.BeginGroup(collapsed)` / `sheet.EndGroup()` | Wrap the rows or columns of the group; nest for levels 1–7 |
| AutoFilter | `sheet.AutoFilterRange` | Assign `sheet.DataRange` or a fixed range |
| Data validation type | `validation.Type` | `List`, `Decimal`, `Whole`, `Date`, `Time`, `TextLength`, `Custom` |

## Troubleshooting

- **Table creation fails or produces corrupt file**: Ensure the table range includes the header row and all data rows. The range must not overlap another table.
- **Calculated column formula not applied**: The formula uses structured reference syntax `=[ColumnName]`. Column names match the header cell values exactly.
- **Sparklines not visible**: Call `sheet.SparklineGroups.Add(sparklineGroup)` after fully configuring the group. The data range and location range must have the same number of rows.
- **Picture anchor out of bounds**: `XlAnchorPoint(column, row, colOffset, rowOffset)` uses 0-based column and row indices. The columns/rows must have been defined (via `CreateColumn`) or exist by default.
- **Print titles cause corrupt output**: Set `sheet.PrintTitles` before creating any rows (or at least before finalizing the sheet). Row and column indices are 0-based.
- **Data validation arrow missing**: `ShowDropDown = false` writes `showDropDown="1"`, which hides the arrow. Leave the default (`true`).
- **Table total row throws `InvalidOperationException`**: call `EndTable(table, true)` on a new row after the last data row, not on the last data row.
- **Group buttons on the wrong row**: set `sheet.OutlineProperties.SummaryBelow = true` when the summary rows are under the details, before the first column or row; after it, the setting is ignored.
- **Grand total counts the group totals twice**: write the group totals with `SUBTOTAL(9, ...)` too. A `SUBTOTAL` skips only cells that hold `SUBTOTAL`, not `SUM`.
- **AutoFilter filter criterion ignored on open**: Some pre-configured filter types may not be honored by all Excel versions. Test with the target Excel version.
