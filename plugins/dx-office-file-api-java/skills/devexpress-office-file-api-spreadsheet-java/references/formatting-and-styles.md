# Cell Formatting, Number Formats, Styles, and Themes

## When you need to:
- Set fonts, fills (solid, pattern, gradient), borders, alignment, wrap, rotation, or indent for cells and ranges
- Apply number, currency, percent, date, or time formats, or read the formatted display text
- Mix fonts inside one cell (rich text)
- Create, apply, copy, or remove cell styles, or use predefined styles (`Heading 1`, `Good`, `Total`)
- Build a custom table style or reuse cell formatting in it
- Use theme colors and fonts, change the workbook theme, or copy a theme from a template

## Concept

A cell's look comes from three sources, in priority order: **direct formatting** (`Cell.getFormat()`, a `CellFormat`), the **cell style** (`Cell.setStyleName`), and the **workbook theme** (theme colors and fonts that formats and styles refer to). `Cell.getEffectiveFormat()` returns the resolved result with every component filled in.

`CellFormat` is a mutable container with six components: `setFont`, `setFill`, `setBorders`, `setAlignment`, `setNumberFormat`, `setProtection`. A `null` component means "not set here, take it from the style". `Cell.getFormat()` never returns `null`; a cell without direct formatting returns an empty `CellFormat` (`getIsEmpty()` is `true`, `getFont()` is `null`).

The components `FontFormat`, `BorderFormat`, `BorderLine`, `AlignmentFormat`, `ProtectionFormat`, `NumberFormat`, and `CellColor` are **immutable**. Each `withX(...)` method returns a new object, so chain them and assign the result: `new FontFormat("Arial", 12).withBold(true).withColor(...)`. Fills (`SolidFillFormat`, `PatternFillFormat`, `GradientFillFormat`) are mutable classes with setters.

## Format Cells and Ranges

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class FormatCells {
    public static void main(String[] args) throws Exception {
        Path output = Path.of("output", "formatted.xlsx");
        Files.createDirectories(output.getParent());
        try (Workbook workbook = new Workbook()) {
            Worksheet worksheet = workbook.getWorksheets().get(0);
            ICellCollection cells = worksheet.getCells();
            String[] headers = { "Product", "Units", "Price" };
            for (int i = 0; i < headers.length; i++)
                cells.get(0, i).setValue(CellValue.fromText(headers[i]));
            cells.get("A2").setValue(CellValue.fromText("Chai"));
            cells.get("B2").setValue(CellValue.fromNumeric(1250));
            cells.get("C2").setValue(CellValue.fromNumeric(18.5));

            // Header row: font, fill, borders, and alignment in one CellFormat
            CellFormat header = new CellFormat();
            header.setFont(new FontFormat("Arial", 12).withBold(true).withColor(CellColor.fromRgb(255, 255, 255)));
            header.setFill(new SolidFillFormat(CellColor.fromRgb(31, 78, 121)));
            header.setBorders(new BorderFormat(new BorderLine(BorderLineStyle.THIN, CellColor.fromRgb(128, 128, 128))));
            header.setAlignment(new AlignmentFormat(SpreadsheetHorizontalAlignment.CENTER, SpreadsheetVerticalAlignment.CENTER));
            worksheet.get("A1:C1").applyFormat(header);

            // Change one component and keep the others
            worksheet.get("B2").applyNumberFormat(new NumberFormat("#,##0"));
            worksheet.get("C2").applyNumberFormat(new NumberFormat("$#,##0.00"));
            // One cell: edit its own CellFormat
            cells.get("A2").getFormat().setFont(new FontFormat().withItalic(true));

            System.out.println(workbook.getCellDisplayText(cells.get("C2")));   // $18.50
            try (OutputStream stream = Files.newOutputStream(output)) {
                workbook.save(stream, DocumentFormat.XLSX);
            }
        }
        // Check the result in the saved file
        try (InputStream input = Files.newInputStream(output);
             Workbook check = new Workbook(input)) {
            FontFormat font = check.getWorksheets().get(0).getCells().get("B1").getEffectiveFormat().getFont();
            System.out.println(font.getName() + " " + font.getSize() + " bold=" + font.getBold());   // Arial 12.0 bold=true
        }
    }
}
```

| `ICellRange` member | Effect |
|---|---|
| `applyFormat(CellFormat)` | Replaces all direct formatting of every cell. `applyFormat(null)` clears it. |
| `applyFont`, `applyFill`, `applyBorders`, `applyAlignment`, `applyNumberFormat`, `applyProtection` | Replaces one component, keeps the others. Pass `null` to clear that component. |
| `getFormat()` | A copy of the formatting all cells share, or `null` if any component differs between cells |
| `setStyleName(String)` / `getStyleName()` | Applies a cell style; `getStyleName()` is `null` when cells use different styles |

`Cell.setFormat(CellFormat)` replaces a single cell's direct formatting. Multi-area ranges (`worksheet.get("A1:A10,C1:C10")`) work with all `apply...` methods.

### Range Size Limit and Speed

- One `apply...` call formats at most **1,048,576 cells** (one full column). A larger range throws `com.devexpress.system.InvalidOperationException` "Range write operations have a 1048576 cell limit. The current range contains 2097152 cells." and changes nothing. Split the work (for example, one column per call). Clearing calls (`applyFill(null)`, `applyFormat(null)`) have no limit.
- Formatting large ranges is slow. In tests, `applyFont` on a full column took about 28 s, and `applyFormat` grew faster than linearly (about 2.6 s for 20,000 cells and 11 s for 40,000). Format only the used data range (not `A:A`), prefer the component `apply...` methods over `applyFormat` for big ranges, and for whole columns or rows use a cell style: `worksheet.get("D:D").getEntireColumns().setStyleName("Price")` took about 0.1 s.
- Iterating an `ICellRange` (`for (Cell cell : range)`) visits only cells that already exist. To touch empty cells, use `cells.get(row, column)` in a loop or an `apply...` method.

### Trap: applyFormat and setFormat Share One Object

`applyFormat(format)` and `Cell.setFormat(format)` store the **same** `CellFormat` object in every target cell. Changing any of these cells through `getFormat().setX(...)`, calling an `apply...` method on part of the range, or changing your `format` variable afterwards changes all of them. Give a part its own copy with `deepClone()` first:

```java
CellFormat format = new CellFormat();
format.setFont(new FontFormat("Arial", 11).withBold(true));
worksheet.get("A1:C1").applyFormat(format);   // A1, B1, C1 now share this object

cells.get("B1").getFormat().setFill(new SolidFillFormat(CellColor.fromRgb(255, 0, 0)));
// A1 and C1 are red too

worksheet.get("C1").applyFormat(cells.get("C1").getFormat().deepClone());   // C1 gets its own copy
worksheet.get("C1").applyFill(new SolidFillFormat(CellColor.fromRgb(0, 176, 80)));

SolidFillFormat a1Fill = (SolidFillFormat) cells.get("A1").getFormat().getFill();
SolidFillFormat c1Fill = (SolidFillFormat) cells.get("C1").getFormat().getFill();
System.out.println(workbook.resolveColor(a1Fill.getColor()));   // R=255, G=0, B=0
System.out.println(workbook.resolveColor(c1Fill.getColor()));   // R=0, G=176, B=80
```

Cells formatted with separate `cell.getFormat().setX(...)` calls, or only with the component `apply...` methods, are independent.

## Fonts, Fills, Borders, Alignment

| Type | Create | Modify / notes |
|---|---|---|
| `FontFormat` | `new FontFormat()` (Calibri 11), `new FontFormat(name, size)` | `withName`, `withSize` (1-409), `withColor(CellColor)`, `withBold`, `withItalic`, `withStrikeout`, `withUnderline(UnderlineType)`, `withScript(ScriptType)`, `withSchemeStyle(FontSchemeStyle)` |
| `SolidFillFormat` | `new SolidFillFormat(CellColor)` | `setColor` |
| `PatternFillFormat` | `new PatternFillFormat(PatternType, patternColor, backgroundColor)` | `PatternType.LIGHT_GRAY`, `DARK_GRID`, `GRAY_125`, ... |
| `GradientFillFormat` | `GradientFillFormat.linear(from, to, degree)`, `new GradientFillFormat(GradientFillType.LINEAR or PATH, degree)` + `getStops().add(position, color)` | `setRectangleLeft/Top/Right/Bottom` for `PATH` |
| `FillFormat.getNone()` | No fill | |
| `BorderLine` | `new BorderLine(BorderLineStyle)`, `new BorderLine(style, CellColor)` | `BorderLineStyle.THIN`, `MEDIUM`, `THICK`, `DOUBLE`, `DASHED`, `DOTTED`, `HAIR`, ...; `BorderLine.getNone()` |
| `BorderFormat` | `new BorderFormat(line)` (all four sides), `new BorderFormat(left, top, right, bottom)` | `withLeft`, `withTop`, `withRight`, `withBottom`, `withDiagonal(DiagonalBorderType.UP/DOWN/UP_AND_DOWN, line)` |
| `AlignmentFormat` | `new AlignmentFormat()`, `(horizontal, vertical)`, `(horizontal, vertical, wrapText, indent, rotationAngle)` | `withHorizontal`, `withVertical`, `withWrapText`, `withShrinkToFit`, `withIndent` (0-250), `withRotationAngle` (-90 to 90), `withVerticalText` |
| `ProtectionFormat` | `new ProtectionFormat(locked, hidden)` | `withLocked`, `withHidden`; takes effect only on a protected worksheet ([security.md](security.md)) |

Out-of-range values (font size 500, rotation 120, indent 300, tint 2) throw `com.devexpress.system.ArgumentOutOfRangeException` when you create the object.

```java
cells.get("A1").setValue(CellValue.fromText("Wrapped and centered text"));
cells.get("B1").setValue(CellValue.fromText("Rotated"));
cells.get("C1").setValue(CellValue.fromText("Indented"));

cells.get("A1").getFormat().setAlignment(new AlignmentFormat(
    SpreadsheetHorizontalAlignment.CENTER, SpreadsheetVerticalAlignment.CENTER, true, 0, 0));
cells.get("B1").getFormat().setAlignment(new AlignmentFormat().withRotationAngle(45));
cells.get("C1").getFormat().setAlignment(new AlignmentFormat()
    .withHorizontal(SpreadsheetHorizontalAlignment.LEFT).withIndent(2));

cells.get("A2").getFormat().setFill(new PatternFillFormat(
    PatternType.LIGHT_GRAY, CellColor.fromRgb(68, 114, 196), CellColor.fromRgb(255, 255, 255)));
GradientFillFormat gradient = new GradientFillFormat(GradientFillType.LINEAR, 90);
gradient.getStops().add(0, CellColor.fromRgb(173, 216, 230));
gradient.getStops().add(100, CellColor.fromRgb(255, 255, 255));
cells.get("B2").getFormat().setFill(gradient);

BorderLine thinGray = new BorderLine(BorderLineStyle.THIN, CellColor.fromRgb(128, 128, 128));
BorderLine mediumBlue = new BorderLine(BorderLineStyle.MEDIUM, CellColor.fromRgb(68, 114, 196));
worksheet.get("A4:C6").applyBorders(new BorderFormat(thinGray));
worksheet.get("A4:C4").applyBorders(new BorderFormat(thinGray).withBottom(mediumBlue));
cells.get("E4").getFormat().setBorders(new BorderFormat().withDiagonal(DiagonalBorderType.DOWN, thinGray));

System.out.println(cells.get("A1").getEffectiveFormat().getAlignment().getWrapText());   // true
```

## Colors

| `CellColor` factory | Meaning |
|---|---|
| `CellColor.fromRgb(r, g, b)` | RGB, each 0-255 (else `ArgumentException`) |
| `CellColor.fromTheme(ColorSchemeIndexType.ACCENT_1)`, `fromTheme(index, tint)` | Theme color (`com.devexpress.docs.office.ColorSchemeIndexType`: `DARK_1`, `LIGHT_1`, `DARK_2`, `LIGHT_2`, `ACCENT_1`..`ACCENT_6`, `HYPERLINK`, `FOLLOWED_HYPERLINK`). Tint -1..1: positive lightens, negative darkens. |
| `CellColor.fromPalette(index)` | Legacy indexed palette color |
| `CellColor.getAutomatic()` | Automatic (application default) |

`workbook.resolveColor(color)` returns the RGB value as `com.devexpress.system.drawing.Color` (tint applied; automatic gives an empty color). A theme color follows the theme: after the theme's Accent 1 changes, `resolveColor` returns the new RGB.

```java
CellColor lightAccent = CellColor.fromTheme(ColorSchemeIndexType.ACCENT_1, 0.8);
worksheet.get("A2:D2").applyFill(new SolidFillFormat(lightAccent));
System.out.println(workbook.resolveColor(lightAccent));   // Color [A=255, R=220, G=230, B=242]
```

## Rich Text (Several Fonts in One Cell)

```java
Cell cell = cells.get("A1");
RichText text = new RichText()
    .addRun("Total: ")                                    // uses the cell font
    .addRun("1,250", new FontFormat("Calibri", 11).withBold(true).withColor(CellColor.fromRgb(192, 0, 0)))
    .addRun(" USD", new FontFormat("Calibri", 11).withItalic(true));   // addRun returns a new RichText
cell.setRichText(text);

System.out.println(cell.getValue());                      // Total: 1,250 USD
if (cell.getHasRichText()) {
    for (RichTextRun run : cell.getRichText().getRuns()) {
        boolean bold = run.getFont() != null && run.getFont().getBold();
        System.out.println(run.getText() + " bold=" + bold);
    }
}
```

`getRichText()` returns `null` for plain cells. Assigning a value or formula removes rich text. A `RichText` with one unformatted run (`new RichText("plain")`, `getIsPlainText()` is `true`) is stored as plain text.

## Number, Date, and Time Formats

A `NumberFormat` holds an Excel format code in invariant notation (`.` decimal, `,` thousands). Apply it with `cell.getFormat().setNumberFormat(...)`, `range.applyNumberFormat(...)`, or together with a date via `cell.setDateValue(instant, format)`. `NumberFormat.GENERAL` is the default.

| Code | 1234.5 / 0.256 / 2026-12-17 14:30 |
|---|---|
| `0.00`, `#,##0`, `#,##0.00` | `1234.50`, `1,235`, `1,234.50` |
| `0.0%` | `25.6%` |
| `$#,##0.00` | `$1,234.50` |
| `#,##0.00;[Red](#,##0.00);"-"` | positive; negative in parentheses (red in Excel); zero as `-` |
| `"Code: "@` | text with a prefix |
| `yyyy-mm-dd`, `m/d/yyyy`, `mmmm d, yyyy`, `dddd` | `2026-12-17`, `12/17/2026`, `December 17, 2026`, `Thursday` |
| `h:mm`, `h:mm:ss AM/PM`, `yyyy-mm-dd hh:mm` | `14:30`, `2:30:00 PM`, `2026-12-17 14:30` |

```java
cells.get("A1").setValue(CellValue.fromNumeric(1234.5));
worksheet.get("A1").applyNumberFormat(new NumberFormat("#,##0.00"));
Instant date = LocalDate.of(2026, 12, 17).atStartOfDay(ZoneOffset.UTC).toInstant();   // UTC: see java-conventions.md
cells.get("A2").setDateValue(date, new NumberFormat("yyyy-mm-dd"));

System.out.println(workbook.getCellDisplayText(cells.get("A1")));   // 1,234.50
System.out.println(workbook.getCellDisplayText(cells.get("A2")));   // 2026-12-17

workbook.setCulture(Locale.GERMANY);                                 // display text follows the workbook culture
System.out.println(workbook.getCellDisplayText(cells.get("A1")));   // 1.234,50

// Validate and convert format codes
NumberFormatting formatting = workbook.getNumberFormatting();
NumberFormat german = formatting.parseLocal("#.##0,00");             // German notation in
System.out.println(german.getFormatCode());                          // #,##0.00 (invariant)
System.out.println(formatting.getLocalCode(new NumberFormat("m/d/yyyy")));   // m.t.jjjj
NumberFormat[] parsed = new NumberFormat[1];
if (!formatting.tryParse("0.00.0\"x", parsed, null))
    System.out.println("Invalid format code");
```

- `getCellDisplayText(cell)` formats with the cell's effective number format and the workbook culture (default: invariant). It ignores column width (no `#####`). Error and Boolean texts stay English. Formula cells show an empty string until you calculate ([formulas.md](formulas.md)).
- `new NumberFormat(code)` does not validate. `NumberFormatting.parse(code)` throws `ArgumentException` for an invalid code; `tryParse(code, out, null)` returns `false` and puts the result into `out[0]` on success. `parseLocal`/`tryParseLocal` read the workbook culture's notation; `getLocalCode` converts back.
- `setDateValue(instant)` without a format applies a short date format; pass the format explicitly to control the display.

## Cell Styles

`workbook.getStyles()` holds 49 predefined styles (constants in `PredefinedStyleNames`: `NORMAL`, `TITLE`, `HEADING_1`..`HEADING_4`, `GOOD`, `BAD`, `NEUTRAL`, `TOTAL`, `CURRENCY`, `PERCENT`, `ACCENT_1`.., `ACCENT_1_20_PERCENT`.., `NOTE`, `WARNING_TEXT`, ...) plus custom styles. A `Style` has the same six components as `CellFormat` (`setFont`, `setFill`, ...). Changing a style changes every cell that uses it, predefined styles included. Direct formatting wins over the style and is kept when you apply a style.

```java
IStyleCollection styles = workbook.getStyles();

Style header = styles.add("Report Header");          // custom style
header.setFont(new FontFormat("Arial", 12).withBold(true));
header.setFill(new SolidFillFormat(CellColor.fromRgb(221, 235, 247)));
header.setAlignment(new AlignmentFormat(SpreadsheetHorizontalAlignment.CENTER, SpreadsheetVerticalAlignment.CENTER));
worksheet.get("A1:C1").setStyleName(header.getName());

// Copy a predefined style and change the copy
Style heading1 = styles.get(PredefinedStyleNames.HEADING_1);
if (heading1 == null)
    throw new IllegalStateException("Style not found: " + PredefinedStyleNames.HEADING_1);
Style title = heading1.clone("Report Title");        // not in the workbook yet
title.setFill(new SolidFillFormat(CellColor.fromRgb(242, 242, 242)));
styles.add(title);
cells.get("A3").setStyleName(title.getName());

// Look up a style by name before applying it
String wanted = "Report Total";
Style total = styles.get(wanted);                    // case-insensitive, null if missing
if (total == null) {
    total = styles.add(wanted);
    total.setFont(new FontFormat().withBold(true));
    total.setBorders(new BorderFormat().withTop(new BorderLine(BorderLineStyle.DOUBLE)));
}
worksheet.get("A5:C5").setStyleName(total.getName());

System.out.println(cells.get("B1").getEffectiveFormat().getFont().getBold());   // true
System.out.println(worksheet.get("A1:C1").getStyleName());                      // Report Header
```

- **`setStyleName` does not validate the name.** An unknown name is stored as is, the cell renders with default formatting, and it becomes `Normal` after save and reload. Always check `styles.get(name) != null` first.
- `add(name)` throws `ArgumentException` for an empty name and `InvalidOperationException` for a duplicate (names are case-insensitive: `Price` = `price`).
- `styles.remove(style)` / `removeAt(i)` remove a style; its cells fall back to `Normal`. Removing `Normal` throws `InvalidOperationException`. `styles.reset()` removes custom styles and restores the predefined set.
- Entire rows and columns take a style too: `worksheet.get("D:D").getEntireColumns().setStyleName(...)`, `worksheet.get("1:1").getEntireRows().setStyleName(...)`.

## Table Styles

`workbook.getTableStyles()` holds 60 predefined table styles (`PredefinedTableStyleNames.LIGHT_1`..`LIGHT_21`, `MEDIUM_1`..`MEDIUM_28`, `DARK_1`..`DARK_11`) and custom ones. Predefined table styles are read-only: changing one throws `com.devexpress.system.NotSupportedException`; `clone(name)` it instead. A table style element holds a `DifferentialFormat` that sets only the parts it changes; its components (`DifferentialFontFormat`, `DifferentialBorderFormat`, `DifferentialAlignmentFormat`, `DifferentialSolidFillFormat`, `DifferentialPatternFillFormat`, `DifferentialGradientFillFormat`) use nullable values and `with...` methods. `DifferentialBorderFormat` adds `withInsideHorizontal` and `withInsideVertical`.

```java
cells.get("A1").setValue(CellValue.fromText("Month"));
cells.get("B1").setValue(CellValue.fromText("Sales"));
String[] months = { "Jan", "Feb", "Mar", "Apr", "May", "Jun" };
for (int i = 0; i < months.length; i++) {
    cells.get(i + 1, 0).setValue(CellValue.fromText(months[i]));
    cells.get(i + 1, 1).setValue(CellValue.fromNumeric(100 + i * 10));
}
Table table = new Table(0, 0, 7, 2, "MonthlySales");   // row, column, row count, column count
worksheet.getTables().add(table, true);

ITableStyleCollection tableStyles = workbook.getTableStyles();
TableStyle style = tableStyles.get("Corporate");
if (style == null)
    style = tableStyles.add("Corporate");

BorderLine outer = new BorderLine(BorderLineStyle.MEDIUM, CellColor.fromRgb(31, 78, 121));
BorderLine inner = new BorderLine(BorderLineStyle.THIN, CellColor.fromRgb(191, 191, 191));
DifferentialFormat whole = new DifferentialFormat();
whole.setBorders(new DifferentialBorderFormat().withLeft(outer).withTop(outer).withRight(outer).withBottom(outer)
    .withInsideHorizontal(inner).withInsideVertical(inner));
style.getWholeTable().setFormat(whole);

// Reuse a regular cell format for the header row
CellFormat headerCells = new CellFormat();
headerCells.setFont(new FontFormat().withBold(true).withColor(CellColor.fromRgb(255, 255, 255)));
headerCells.setFill(new SolidFillFormat(CellColor.fromRgb(31, 78, 121)));
style.getHeaderRow().setFormat(DifferentialFormat.from(headerCells));

DifferentialFormat stripe = new DifferentialFormat();
stripe.setFill(new DifferentialSolidFillFormat(CellColor.fromTheme(ColorSchemeIndexType.ACCENT_1, 0.8)));
style.getFirstRowStripe().setFormat(stripe);
style.getFirstRowStripe().setStripeSize(2);           // 1-9 rows per stripe
style.getSecondRowStripe().setStripeSize(2);

table.setStyleName(style.getName());
table.setHasBandedRows(true);
System.out.println(table.getStyleName());             // Corporate
```

- Elements: `getWholeTable`, `getHeaderRow`, `getTotalRow`, `getFirstColumn`, `getLastColumn`, `getFirstRowStripe`, `getSecondRowStripe`, `getFirstColumnStripe`, `getSecondColumnStripe`, `getFirstHeaderCell`, `getLastHeaderCell`, `getFirstTotalCell`, `getLastTotalCell`. Each shows only when the matching `Table.setHasHeaderRow/TotalRow/FirstColumn/LastColumn/BandedRows/BandedColumns` flag is on.
- A new table has no style (`getStyleName()` is `None`); `setStyleName(null)` or `"None"` removes it. Names `None`, empty, or duplicates throw on `add`.
- `remove`, `removeAt`, `reset()` remove custom table styles. Tables keep the removed name and lose the formatting until a style with that name is added again.

## Themes

`workbook.getTheme()` returns a `com.devexpress.docs.office.Theme`. A new workbook uses "Office Theme" (major font Cambria, minor font Calibri, Accent 1 = RGB 79, 129, 189); a loaded workbook keeps its own theme. Cells refer to theme colors with `CellColor.fromTheme(...)` and to theme fonts with `FontFormat.withSchemeStyle(FontSchemeStyle.MAJOR or MINOR)`; both follow later theme changes.

```java
import com.devexpress.docs.OfficeColor;
import com.devexpress.system.drawing.Color;

Theme theme = workbook.getTheme();
String majorFont = theme.getFontScheme().getMajorFont().getLatinFont().getName();

Cell title = cells.get("A1");
title.setValue(CellValue.fromText("Sales Report"));
// withName resets the scheme style to NONE: call withSchemeStyle last
title.getFormat().setFont(new FontFormat(majorFont, 16)
    .withSchemeStyle(FontSchemeStyle.MAJOR)
    .withColor(CellColor.fromTheme(ColorSchemeIndexType.ACCENT_1)));

// Change the theme: theme colors need a real color (RGB), not a scheme color
theme.setName("Corporate");
ThemeColorScheme colors = theme.getColorScheme();
colors.setAccent1(new OfficeColor(Color.fromArgb(0x1F, 0x4E, 0x79)));
theme.getFontScheme().setMajorFont(new ThemeFont("Georgia"));
theme.getFontScheme().setMinorFont(new ThemeFont("Segoe UI"));

System.out.println(workbook.resolveColor(CellColor.fromTheme(ColorSchemeIndexType.ACCENT_1)));   // R=31, G=78, B=121
System.out.println(title.getEffectiveFormat().getFont().getSchemeStyle());                         // Major
```

Copy a theme from a template workbook (all three schemes; the template is untrusted input if it comes from outside, see [security.md](security.md)):

```java
try (InputStream input = Files.newInputStream(Path.of("template.xlsx"));
     Workbook template = new Workbook(input)) {
    Theme source = template.getTheme();
    Theme target = workbook.getTheme();
    target.setName(source.getName());
    target.setColorScheme(source.getColorScheme().deepClone());
    target.setFontScheme(source.getFontScheme().deepClone());
    target.setFormatScheme(source.getFormatScheme().deepClone());
}
System.out.println(workbook.getTheme().getName());
```

- `ThemeColorScheme` has a getter/setter per color (`setDark1`, `setLight1`, `setDark2`, `setLight2`, `setAccent1`..`setAccent6`, `setHyperlink`, `setFollowedHyperlink`). Passing an `OfficeColor` that refers to a scheme color throws `ArgumentException`.
- `new ThemeFont(latin, eastAsian, complexScript)` sets typefaces for other scripts.
- `getFormatScheme()` (fills, line styles, effects) is used by shapes only; each of its collections must keep at least three items.

## Gotchas

- **Shared format objects.** `applyFormat` and `setFormat` share one `CellFormat` among the target cells: later edits to any of them, or to your variable, reach all of them. `deepClone()` before customizing part of the range.
- **`withX` returns a new object.** `font.withBold(true);` alone does nothing; assign or pass the result. The same is true for `BorderFormat`, `AlignmentFormat`, `CellColor.withTint`.
- **`FontFormat.withName` resets the scheme style** to `NONE`. Call `withSchemeStyle` after `withName`.
- **1,048,576 cells per `apply...` call**, and large ranges are slow. Format the used range, or use styles for whole columns and rows.
- **Unknown style names are accepted silently** by `setStyleName`. Look the style up first.
- **`getFormat()` of a cell shows direct formatting only.** Use `getEffectiveFormat()` to read what the cell displays (style and theme resolved).
- **Dates need a date format.** A date serial with the General format displays as a number (`46373`).
