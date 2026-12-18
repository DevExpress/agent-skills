# Cell Formatting, Number Formats, Styles, and Themes

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Make cells bold, change font, size, or color, fill a background, add borders, align or wrap text
- Format a header row or a whole data range in one call
- Apply number, currency, percent, date, or time formats
- Put mixed formatting (bold part, red part) into one cell (rich text)
- Read the formatting of a cell or range (direct or effective)
- Apply predefined cell styles (Heading 1, Good, Bad, Currency...) or create custom styles
- Use theme colors and theme fonts, or change the workbook theme

## Concept

Direct formatting lives in a `CellFormat` object: `Cell.Format` (get/set) for one cell, `CellRange.ApplyFormat` / `ApplyFont` / `ApplyFill` / `ApplyBorders` / `ApplyAlignment` / `ApplyNumberFormat` / `ApplyProtection` for a range. `CellFormat` holds nullable components: `Font` (`FontFormat?`), `Fill` (`FillFormat` class: `SolidFillFormat`, `PatternFillFormat`, `GradientFillFormat`), `Borders` (`BorderFormat?`), `Alignment` (`AlignmentFormat?`), `NumberFormat` (`NumberFormat?`), `Protection` (`ProtectionFormat?`). `null` means "not set here, inherit from the cell style".

`FontFormat`, `BorderFormat`, `BorderLine`, `AlignmentFormat`, `ProtectionFormat`, `NumberFormat`, and `CellColor` are **immutable structs**: their properties are read-only. Build a value with a constructor or with `With...` methods (each returns a new copy), then assign the whole value. Priority: direct format > cell style (`StyleName`) > theme (theme colors/fonts).

## The Legacy API Does Not Exist Here

Agents trained on `DevExpress.Spreadsheet` write code like `cell.Font.Bold = true`, `cell.Fill.BackgroundColor = Color.Red`, `range.BeginUpdateFormatting()`, `cell.Borders.SetAllBorders(...)`, `cell.NumberFormat = "0.00"`, or `cell.Alignment.Horizontal = ...`. **None of these members exist.** There is no `Cell.Font`, `Cell.Fill`, `Cell.Borders`, `Cell.Alignment`, `Cell.NumberFormat`, no `Formatting` object, no `BeginUpdateFormatting`/`EndUpdateFormatting`, and `cell.Format.Font.Value.Bold = true` does not compile (read-only struct property).

| Legacy (wrong here) | New API |
|---|---|
| `cell.Font.Bold = true` | `cell.Format.Font = cell.GetEffectiveFormat().Font.Value.WithBold(true);` |
| `cell.Font.Color = Color.Red` | `...Font.Value.WithColor(CellColor.FromRgb(255, 0, 0))` |
| `cell.Fill.BackgroundColor = c` | `cell.Format.Fill = new SolidFillFormat(CellColor.FromColor(c));` |
| `range.Borders.SetAllBorders(c, style)` | `range.ApplyBorders(new BorderFormat(new BorderLine(style, color)));` |
| `cell.NumberFormat = "0.00"` | `cell.Format.NumberFormat = new NumberFormat("0.00");` |
| `range.Alignment.Horizontal = ...` | `range.ApplyAlignment(new AlignmentFormat(h, v));` |
| `cell.Style = workbook.Styles["Good"]` | `cell.StyleName = PredefinedStyleNames.Good;` |
| `range.BeginUpdateFormatting()` | Not needed: build one `CellFormat` and call `ApplyFormat` |

No conditional formatting API exists (no `ConditionalFormattings` collection, no color scales, data bars, or icon sets). Conditional formats already present in a loaded file are not exposed. There is also no data validation API.

## Format a Single Cell

```csharp
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
Cell cell = worksheet.Cells["B2"];
cell.Value = "Quarterly Report";

// Cell.Format is never null; assign whole struct values to its components.
cell.Format.Font = new FontFormat("Arial", 14)
    .WithBold(true)
    .WithColor(CellColor.FromRgb(31, 78, 121));
cell.Format.Fill = new SolidFillFormat(CellColor.FromRgb(221, 235, 247));
cell.Format.Alignment = new AlignmentFormat(
    SpreadsheetHorizontalAlignment.Center,
    SpreadsheetVerticalAlignment.Center,
    wrapText: true, indent: 0, rotationAngle: 0);

// Change ONE setting and keep the rest: read the effective value, modify, assign back.
Cell other = worksheet.Cells["B3"];
other.Value = "Note";
other.Format.Font = other.GetEffectiveFormat().Font.Value.WithItalic(true);

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`GetEffectiveFormat()` returns the resolved formatting (direct + style), so every component has a value. `Cell.Format` returns only direct settings; its components are `null` when inherited.

## Format a Range

```csharp
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
string[] headers = { "Product", "Q1", "Q2", "Q3" };
for (int i = 0; i < headers.Length; i++)
    worksheet.Cells[0, i].Value = headers[i];
for (int r = 1; r <= 5; r++)
    for (int c = 1; c <= 3; c++)
        worksheet.Cells[r, c].Value = r * c * 1250.5;

// All settings at once: replaces ALL direct formatting of every cell in the range.
CellFormat headerFormat = new CellFormat {
    Font = new FontFormat("Calibri", 11).WithBold(true).WithColor(CellColor.FromRgb(255, 255, 255)),
    Fill = new SolidFillFormat(CellColor.FromRgb(68, 114, 196)),
    Alignment = new AlignmentFormat(SpreadsheetHorizontalAlignment.Center, SpreadsheetVerticalAlignment.Center),
    Borders = new BorderFormat(new BorderLine(BorderLineStyle.Thin, CellColor.FromRgb(128, 128, 128)))
};
worksheet["A1:D1"].ApplyFormat(headerFormat);

// One component at a time: other components of each cell stay unchanged.
CellRange data = worksheet["B2:D6"];
data.ApplyNumberFormat(new NumberFormat("#,##0.00"));
data.ApplyBorders(new BorderFormat(new BorderLine(BorderLineStyle.Thin)));
worksheet["A2:A6"].ApplyFont(new FontFormat("Calibri", 11).WithItalic(true));

// Clear: pass null to clear one component, or ApplyFormat(null) to clear all direct formatting.
worksheet["D2:D6"].ApplyFill(null);

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

| Method | Effect |
|---|---|
| `ApplyFormat(CellFormat)` | Replaces all direct formatting; `null` clears all |
| `ApplyFont(FontFormat?)`, `ApplyBorders(BorderFormat?)`, `ApplyAlignment(AlignmentFormat?)`, `ApplyNumberFormat(NumberFormat?)`, `ApplyProtection(ProtectionFormat?)` | Sets one component; `null` clears it |
| `ApplyFill(FillFormat)` | Sets fill; `null` clears it |
| `GetFormat()` | Returns a `CellFormat` copy of the settings shared by **all** cells, or `null` if **any** setting differs |

Borders apply to every cell in the range (a grid), not to the outer outline only. For an outline, apply `WithTop`/`WithBottom`/`WithLeft`/`WithRight` to the edge rows/columns separately.

## Fonts, Fills, Borders, Alignment, Protection

```csharp
using System.Drawing;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

// Font: full constructor or With... chain. new FontFormat() starts from Calibri 11.
worksheet.Cells["A1"].Format.Font = new FontFormat("Arial", 12, CellColor.Automatic,
    bold: true, italic: false, strikeout: false, underline: UnderlineType.Double);

// Fills
worksheet.Cells["A2"].Format.Fill = new SolidFillFormat(CellColor.FromColor(Color.LightBlue));
worksheet.Cells["A3"].Format.Fill = new PatternFillFormat(PatternType.LightGray,
    CellColor.FromColor(Color.LightBlue), CellColor.FromColor(Color.White));
worksheet.Cells["A4"].Format.Fill = GradientFillFormat.Linear(
    CellColor.FromRgb(255, 255, 255), CellColor.FromRgb(68, 114, 196), 90);
GradientFillFormat gradient = new GradientFillFormat(GradientFillType.Linear, 45);
gradient.Stops.Add(new GradientFillStop(0, CellColor.FromColor(Color.LightBlue)));
gradient.Stops.Add(new GradientFillStop(100, CellColor.FromColor(Color.White)));
worksheet.Cells["A5"].Format.Fill = gradient;

// Borders: one line for all sides, then override a side; diagonal via WithDiagonal.
BorderLine thin = new BorderLine(BorderLineStyle.Thin, CellColor.FromColor(Color.Gray));
worksheet.Cells["B2"].Format.Borders = new BorderFormat(thin)
    .WithBottom(new BorderLine(BorderLineStyle.Double, CellColor.FromRgb(0, 0, 0)));
// The four-line constructor order is (left, top, right, bottom); WithTop/WithBottom/... set one side by name.
worksheet.Cells["B3"].Format.Borders = new BorderFormat(BorderLine.None, BorderLine.None, BorderLine.None, thin) // bottom only
    .WithDiagonal(DiagonalBorderType.Down, thin);
worksheet.Cells["B4"].Format.Borders = new BorderFormat(BorderLine.None).WithTop(thin);              // top only

// Alignment: rotation, indent, shrink-to-fit
worksheet.Cells["C1"].Format.Alignment = new AlignmentFormat(
    SpreadsheetHorizontalAlignment.Left, SpreadsheetVerticalAlignment.Top)
    .WithIndent(2).WithShrinkToFit(true);
worksheet.Cells["C2"].Format.Alignment = new AlignmentFormat(
    SpreadsheetHorizontalAlignment.Center, SpreadsheetVerticalAlignment.Bottom)
    .WithRotationAngle(45);

// Protection takes effect only when the worksheet is protected.
worksheet.Cells["D1"].Format.Protection = new ProtectionFormat(locked: false, hidden: false);

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Enums: `BorderLineStyle` (None, Thin, Medium, Dashed, Dotted, Thick, Double, Hair, MediumDashed, DashDot, MediumDashDot, DashDotDot, MediumDashDotDot, SlantDashDot), `SpreadsheetHorizontalAlignment` (General, Left, Center, Right, Fill, Justify, CenterContinuous, Distributed), `SpreadsheetVerticalAlignment` (Top, Center, Bottom, Justify, Distributed), `UnderlineType` (None, Single, Double, SingleAccounting, DoubleAccounting).

`CellColor` factories: `FromRgb(r, g, b)`, `FromColor(System.Drawing.Color)`, `FromTheme(ColorSchemeIndexType, tint)`, `FromPalette(index)`, `CellColor.Automatic`. Gradient stop positions are 0-100.

## Number, Date, and Time Formats

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

worksheet.Cells["A1"].Value = 1234.5;
worksheet.Cells["A1"].Format.NumberFormat = new NumberFormat("#,##0.00");   // 1,234.50
worksheet.Cells["A2"].Value = 0.256;
worksheet.Cells["A2"].Format.NumberFormat = new NumberFormat("0.00%");      // 25.60%
worksheet.Cells["A3"].Value = 99.9;
worksheet.Cells["A3"].Format.NumberFormat = new NumberFormat("$#,##0.00");  // $99.90
worksheet.Cells["A4"].Value = 42;
worksheet.Cells["A4"].Format.NumberFormat = NumberFormat.General;

// Dates are numbers (serial values) plus a date format. Pass the format explicitly.
worksheet.Cells["B1"].SetDateValue(new DateTime(2025, 12, 17), new NumberFormat("mmmm d, yyyy"));
worksheet.Cells["B2"].SetDateValue(new DateTime(2025, 7, 10, 14, 30, 45), new NumberFormat("m/d/yyyy h:mm:ss"));
worksheet.Cells["B3"].SetDateValue(new DateTime(2025, 7, 10, 14, 30, 0), new NumberFormat("h:mm AM/PM"));

// Text as displayed in Excel (applies the number format):
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["A1"]));   // 1,234.50
Console.WriteLine(workbook.GetCellDisplayText(worksheet.Cells["B1"]));   // December 17, 2025
DateTime date = worksheet.Cells["B1"].GetDateValue();

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Format codes are Excel invariant codes (`0`, `#`, `,`, `.`, `%`, `@`, `d`, `m`, `y`, `h`, `s`, `AM/PM`, `[Red]`, sections separated by `;`). `NumberFormat` is a struct with only `FormatCode`; there is no `NumberFormatId`. To convert to and from the workbook culture's local code, use `workbook.NumberFormatting.GetLocalCode(format)` / `ParseLocal(code)`. `SetDateValue(DateTime)` without a format applies a default short date code (`mm-dd-yy`).

## Rich Text (Mixed Formatting in One Cell)

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

FontFormat red = new FontFormat("Calibri", 11).WithBold(true).WithColor(CellColor.FromRgb(192, 0, 0));
RichText text = new RichText()
    .AddRun("Total: ")                 // no font: uses the cell font
    .AddRun("1,250", red)
    .AddRun(" USD", new FontFormat("Calibri", 11).WithItalic(true));
worksheet.Cells["A1"].SetRichText(text);

Cell cell = worksheet.Cells["A1"];
if (cell.HasRichText) {
    foreach (RichTextRun run in cell.GetRichText().Runs)
        Console.WriteLine($"{run.Text} bold={run.Font.HasValue && run.Font.Value.Bold}");
}

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

Assigning `Cell.Value` or `Cell.Formula` removes rich text. `Cell.Value` of a rich-text cell returns the plain text of all runs.

## Cell Styles

`Workbook.Styles` contains 49 predefined styles. Use `PredefinedStyleNames` constants (`Normal`, `Heading1`..`Heading4`, `Title`, `Total`, `Good`, `Bad`, `Neutral`, `Input`, `Output`, `Calculation`, `CheckCell`, `LinkedCell`, `Note`, `WarningText`, `Explanatory`, `Hyperlink`, `FollowedHyperlink`, `Comma`, `Comma0`, `Currency`, `Currency0`, `Percent`, `Accent1`..`Accent6`, `Accent1_20Percent`/`_40Percent`/`_60Percent`...). The constant value is the display name (`PredefinedStyleNames.Heading1` is `"Heading 1"`).

```csharp
using System;
using System.IO;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];
worksheet.Cells["A1"].Value = "Sales Report";
worksheet.Cells["A2"].Value = "Region";
worksheet.Cells["B2"].Value = "Amount";

// Apply a predefined style to a cell or a range.
worksheet.Cells["A1"].StyleName = PredefinedStyleNames.Title;
worksheet["A2:B2"].StyleName = PredefinedStyleNames.Heading3;

// Modify a style: affects every cell that uses it.
Style title = workbook.Styles[PredefinedStyleNames.Title];
title.Font = title.Font.Value.WithColor(CellColor.FromRgb(31, 78, 121));

// Create a custom style. Names are case-insensitive and must be unique.
Style highlight = workbook.Styles["Highlight"] ?? workbook.Styles.Add("Highlight");
highlight.Font = new FontFormat("Arial", 11).WithBold(true);
highlight.Fill = new SolidFillFormat(CellColor.FromRgb(255, 242, 204));
highlight.NumberFormat = new NumberFormat("#,##0");
worksheet.Cells["B3"].Value = 15000;
worksheet.Cells["B3"].StyleName = highlight.Name;

// Remove a custom style (Normal cannot be removed), or reset to the built-in set.
// workbook.Styles.Remove(highlight);
// workbook.Styles.Reset();

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`Styles.Add(name)` throws `InvalidOperationException` if the name exists; the string indexer returns `null` for an unknown name. Assigning `StyleName` does not reset direct formatting; direct settings still win over the style.

## Theme Colors and Fonts

```csharp
using System;
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;

using Workbook workbook = new Workbook();
Worksheet worksheet = workbook.Worksheets[0];

// Theme colors follow the theme; tint > 0 lightens, < 0 darkens.
CellColor accent = CellColor.FromTheme(ColorSchemeIndexType.Accent1);
string majorFont = workbook.Theme.FontScheme.MajorFont.LatinFont.Name;   // Cambria in a new workbook
worksheet.Cells["A1"].Value = "Header";
worksheet.Cells["A1"].Format.Font = new FontFormat(majorFont, 16)
    .WithSchemeStyle(FontSchemeStyle.Major)      // call after WithName: WithName resets the scheme style
    .WithColor(accent);
worksheet["A2:D2"].ApplyFill(new SolidFillFormat(CellColor.FromTheme(ColorSchemeIndexType.Accent1, 0.8)));

// Change the theme: all theme-colored cells change.
workbook.Theme.ColorScheme.Accent1 = new OfficeColor(Color.FromArgb(0x1F, 0x4E, 0x79));
workbook.Theme.FontScheme.MajorFont = new ThemeFont("Georgia");

// Get the actual RGB of any CellColor (theme + tint resolved).
Color rgb = workbook.ResolveColor(accent);
Console.WriteLine(rgb);   // R=31, G=78, B=121

using (FileStream output = File.Create("result.xlsx"))
    workbook.Save(output, DocumentFormat.Xlsx);
```

`ColorSchemeIndexType`: Dark1, Light1, Dark2, Light2, Accent1-Accent6, Hyperlink, FollowedHyperlink. To copy a theme from a template workbook, assign `target.Theme.ColorScheme = source.Theme.ColorScheme.Clone()` (same for `FontScheme`, `FormatScheme`). `ThemeColorScheme` setters reject an `OfficeColor` that refers to a scheme color (`ArgumentException`).

## Gotchas

- **Shared format objects.** `ApplyFormat(format)`, `ApplyFill(fill)`, and `cell.Format.Fill = fill` store the same `CellFormat` / `FillFormat` instance in the cells. Mutating that object later (for example `format.Font = ...` or `solidFill.Color = ...`) changes all those cells. Create a new object (or `Clone()`) for different formatting.
- `Cell.Format` is a live object: `cell.Format.Fill = ...` changes the cell immediately. It is never `null`; check components (`cell.Format.Font.HasValue`) or `cell.Format.IsEmpty`.
- `GetFormat()` returns `null` when any one component differs between cells, even if others match. Read single cells with `cell.Format` / `cell.GetEffectiveFormat()` instead.
- `ApplyFormat` and the `Apply...` methods throw `InvalidOperationException` for more than 1,048,576 cells per call (clearing with `null` has no limit). Do not format `A:XFD`; format the used range.
- `FontFormat.WithName(...)` resets `SchemeStyle` to `None`. Call `WithSchemeStyle` after `WithName`.
- `workbook.ResolveColor(CellColor.Automatic)` returns `Color.Empty`.
- Removing a custom style removes its formatting from cells; `Cell.StyleName` still reports the removed name until the workbook is saved (the file stores Normal). Assigning an unknown `StyleName` does not throw; the cell renders with Normal.
- Predefined cell styles can be modified (including Normal, which changes the default font of the workbook). Any style except Normal can be removed, including predefined ones such as Good; `Styles.Reset()` restores the predefined set.
- Row/column formatting: there is no `Row.Format`. Use `worksheet.Rows[i].StyleName` / `Column.StyleName`, or format the needed cell range.
