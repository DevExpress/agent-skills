# Tables

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Create a table on a slide from data (rows, columns, header row)
- Set column widths and row heights, insert or remove rows and columns
- Format cells: fill, text font, color, alignment, margins, vertical anchor, borders
- Merge and split cells, apply a built-in table style and style options (header row, banded rows)
- Add a shadow or other effect to a table, clone or delete a table
- Read the text of every cell (including merged cells)

A `Table` (`com.devexpress.docs.presentation`) is a shape in `slide.getShapes()`. Cells hold text only (`CellTextArea`, with the same paragraph, run, find, and replace API as shape text: [text.md](text.md)). Sizes are in **document units (1/300 inch)**; the default slide is 4000 × 2250.

## Create a Table

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class CreateTable {
    public static void main(String[] args) throws Exception {
        String[] header = { "Product", "Category", "Price" };
        String[][] rows = { { "Laptop", "Electronics", "$1,200" }, { "Desk", "Furniture", "$350" }, { "Chair", "Furniture", "$120" } };

        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Slide slide = presentation.getSlides().get(2);           // Title Only layout

            // Table(rows, columns, x, y, width, height): columns and rows share the size equally
            Table table = new Table(rows.length + 1, header.length, 300, 700, 3400, 1000);
            table.setName("Prices");
            table.setStyle(new ThemedTableStyle(TableStyleType.MEDIUM_STYLE_2_ACCENT_1));
            table.setHasHeaderRow(true);
            table.setHasBandedRows(true);

            for (int c = 0; c < header.length; c++)
                table.get(0, c).getTextArea().setText(header[c]);
            for (int r = 0; r < rows.length; r++)
                for (int c = 0; c < header.length; c++)
                    table.get(r + 1, c).getTextArea().setText(rows[r][c]);

            table.getColumns().get(0).setWidth(1600);                // document units
            table.getColumns().get(1).setWidth(1000);
            table.getColumns().get(2).setWidth(800);

            // Right-align the price column
            for (int r = 0; r < table.getRows().size(); r++) {
                TableCell cell = table.get(r, 2);
                cell.getTextArea().getParagraphs().get(0).getProperties().setAlignment(TextParagraphAlignment.RIGHT);
            }

            slide.getShapes().add(table);

            try (OutputStream output = Files.newOutputStream(Path.of("table.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

- Constructors: `Table(rows, columns)`, `Table(rows, columns, x)`, `Table(rows, columns, x, y)`, `Table(rows, columns, x, y, width)`, `Table(rows, columns, x, y, width, height)`, `Table(Iterable<TableRow>, Iterable<TableColumn>, x, y)`. Without a size, columns are 500 wide and rows 122 high (3 × 3 → 1500 × 366).
- **A new table already has a style: `MEDIUM_STYLE_2_ACCENT_1` with header row and banded rows on.** Call `setHasHeaderRow(false)` / `setHasBandedRows(false)` or set another style if you do not want them.
- `table.get(row, column)` is zero-based and throws `ArgumentOutOfRangeException` outside the table. Every cell has a non-null `getTextArea()`.
- `table.setWidth(w)` scales the columns proportionally. Changing a column width or adding a column updates `getWidth()`.
- **`getHeight()` is not updated when you change row heights or add rows**; PowerPoint uses the row heights. Sum `table.getRows().get(i).getHeight()` for the real height. Rows also grow in PowerPoint to fit their text.

## Format Cells

```java
Table table = new Table(3, 3, 300, 700, 2400, 600);
for (int r = 0; r < 3; r++)
    for (int c = 0; c < 3; c++)
        table.get(r, c).getTextArea().setText("R" + r + "C" + c);

TableCell cell = table.get(2, 2);
cell.setFill(new SolidFill(Color.getRed()));                          // background
cell.setVerticalAnchorType(TextVerticalAnchorType.CENTER);            // TOP, CENTER, BOTTOM...
cell.setLeftMargin(20f);                                              // document units (Float)
cell.setRightMargin(20f);

// Text formatting: create the level 1 properties first - they are null in table cells
TextParagraphProperties props = new TextParagraphProperties();
props.setAlignment(TextParagraphAlignment.RIGHT);
props.getTextProperties().setFill(new SolidFill(Color.getWhite()));
props.getTextProperties().setBold(true);
props.getTextProperties().setFontSize(16f);                           // points
cell.getTextArea().setLevel1ParagraphProperties(props);

// Or format the paragraph / run directly
TableCell first = table.get(0, 0);
first.getTextArea().getParagraphs().get(0).getProperties().setAlignment(TextParagraphAlignment.CENTER);
first.getTextArea().getParagraphs().get(0).getRuns().get(0).getTextProperties().setItalic(true);

slide.getShapes().add(table);
```

- **`cell.getTextArea().getLevel1ParagraphProperties()` and `getParagraphProperties()` return `null` for table cells** (unlike shapes). Calling `.getTextProperties()` on them throws `NullPointerException`. Assign `new TextParagraphProperties()` first, as above.
- **PowerPoint ignores formatting set only through `CellTextArea.setParagraphProperties(...)`** (checked: size 30 and right alignment were shown as 18 pt, left). Use `setLevel1ParagraphProperties`, the paragraph's `getProperties()`, or the run's `getTextProperties()`.
- Other `TableCell` members: `setTopMargin`, `setBottomMargin`, `setTextVerticalType(TextOrientationType.UPWARD)`, `setHorizontalAnchorCenter`, `setTextArea(new CellTextArea("text"))`.

## Cell Borders

```java
Table table = new Table(3, 3, 300, 700, 2400, 600);
TableCell cell = table.get(1, 1);

LineStyle red = new LineStyle();
red.setWidth(4);                                     // document units
red.setFill(new SolidFill(Color.getRed()));
cell.setLeftBorder(red);
cell.setRightBorder(red);

LineStyle blue = new LineStyle();
blue.setWidth(4);
blue.setFill(new SolidFill(Color.getBlue()));
blue.setDashType(LineDashType.DASH);
cell.setTopBorder(blue);
cell.setBottomBorder(blue);

LineStyle diagonal = new LineStyle();
diagonal.setWidth(2);
diagonal.setFill(new SolidFill(Color.getGray()));
cell.setDiagonalDownBorder(diagonal);                // also setDiagonalUpBorder

// Remove a border
LineStyle none = new LineStyle();
none.setFill(new NoFill());
table.get(0, 0).setBottomBorder(none);

slide.getShapes().add(table);
```

Borders are per cell; adjacent cells share an edge, so set both sides (for example, the right border of one cell and the left border of the next) to be safe. The table style draws its own borders; viewers may show them differently.

## Insert and Remove Rows and Columns

```java
Table table = new Table(3, 3, 300, 700, 2400, 600);

table.getColumns().add(0, new TableColumn());       // insert at index 0 (TableColumn(width) sets the width)
table.getRows().add(0, new TableRow());             // TableRow(height) sets the height
table.getRows().add(new TableRow(150));             // append
table.get(0, 0).getTextArea().setText("Corner");

table.getColumns().remove(table.getColumns().size() - 1);   // by index
table.getRows().remove(table.getRows().get(1));             // by reference
System.out.println(table.getRows().size() + " x " + table.getColumns().size());

slide.getShapes().add(table);
```

`getRows()` / `getColumns()` are `java.util.List<TableRow>` / `List<TableColumn>`. `TableRow.get(i)` and `TableColumn.get(i)` return the cells of that row or column; `getCount()` returns the cell count.

## Merge and Split Cells

```java
Table table = new Table(3, 4, 300, 700, 3000, 600);
for (int r = 0; r < 3; r++)
    for (int c = 0; c < 4; c++)
        table.get(r, c).getTextArea().setText(r + "," + c);

// Merge a range: top-left cell, bottom-right cell
table.mergeCells(table.get(0, 0), table.get(0, 3));         // header across 4 columns
TableCell merged = table.get(0, 0);
System.out.println("Span " + merged.getRowSpan() + " x " + merged.getColumnSpan());       // 1 x 4
System.out.println(table.get(0, 1).getIsMergedHorizontally());                           // true: hidden cell

// Split a merged cell back
merged.split(1, 4);

// Split a normal cell into 2 columns: the table gets a new column,
// the other cells of that column span 2 columns
table.get(1, 1).split(1, 2);
System.out.println("Columns: " + table.getColumns().size());                            // 5

slide.getShapes().add(table);
```

- After `mergeCells`, the text of all merged cells moves into the first cell as separate paragraphs; the other cells become hidden (not deleted) and their text is cleared. `getRowSpan()` / `getColumnSpan()` of the first cell show the span; hidden cells return `true` from `getIsMergedHorizontally()` / `getIsMergedVertically()`.
- `split(rows, columns)` on a merged cell restores the cells (the text stays in the first cell). On a normal cell it inserts new rows or columns into the table.

## Read Table Text

```java
import com.devexpress.docs.presentation.*;

import java.nio.file.*;

public class ReadTables {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("table.pptx")))) {
            for (Slide slide : presentation.getSlides()) {
                for (Table table : slide.getShapes().findAll(Table.class, t -> true)) {
                    System.out.println("Table '" + table.getName() + "' " + table.getRows().size() + " x " + table.getColumns().size());
                    for (int r = 0; r < table.getRows().size(); r++) {
                        StringBuilder line = new StringBuilder();
                        for (int c = 0; c < table.getColumns().size(); c++) {
                            TableCell cell = table.get(r, c);
                            if (cell.getIsMergedHorizontally() || cell.getIsMergedVertically())
                                continue;                                    // hidden part of a merged cell
                            if (line.length() > 0)
                                line.append('\t');
                            line.append(cell.getTextArea().getText().replace('\r', ' '));
                        }
                        System.out.println(line);
                    }
                }
            }
        }
    }
}
```

- `getText()` joins cell paragraphs with `\r`.
- `table.getActiveCells(TableTraversalOrder.ROW_THEN_COLUMN)` (or `COLUMN_THEN_ROW`) returns only visible cells (merged cells count once) as an `Iterable<TableCell>`.
- `findAll(Table.class, ...)` does not look inside group shapes.

## Table Style and Style Options

```java
Table table = new Table(4, 3, 300, 700, 2400, 800);
table.setStyle(new ThemedTableStyle(TableStyleType.LIGHT_STYLE_1_ACCENT_4));
table.setHasHeaderRow(true);       // first row
table.setHasTotalRow(true);        // last row
table.setHasFirstColumn(true);
table.setHasLastColumn(false);
table.setHasBandedRows(true);      // alternate rows
table.setHasBandedColumns(false);
slide.getShapes().add(table);
```

- `TableStyleType` constants: `NO_STYLE_NO_GRID`, `NO_STYLE_TABLE_GRID`, `THEMED_STYLE_1_ACCENT_1..6`, `THEMED_STYLE_2_ACCENT_1..6`, `LIGHT_STYLE_1`, `LIGHT_STYLE_1_ACCENT_1..6` (also `LIGHT_STYLE_2*`, `LIGHT_STYLE_3*`), `MEDIUM_STYLE_1*` … `MEDIUM_STYLE_4*`, `DARK_STYLE_1`, `DARK_STYLE_1_ACCENT_1..6`, `DARK_STYLE_2`, `DARK_STYLE_2_ACCENT_1_ACCENT_2`, `DARK_STYLE_2_ACCENT_3_ACCENT_4`, `DARK_STYLE_2_ACCENT_5_ACCENT_6`. Colors come from the presentation theme.
- Custom table styles cannot be created (`CustomTableStyle` has no public constructor).
- `table.setFill(fill)` sets a background for the whole table; `setRightToLeft(true)` reverses column order.

## Table Effects, Clone, Delete

```java
Table table = new Table(3, 3, 300, 700, 2400, 600);

TableEffectProperties effects = new TableEffectProperties();
OuterShadowEffect shadow = new OuterShadowEffect();
shadow.setAngle(45);                              // degrees
shadow.setColor(new OfficeColor(Color.getGray()));
shadow.setBlurRadius(100);                        // document units
shadow.setDistance(10);
effects.setOuterShadow(shadow);                   // also setInnerShadow, setPresetShadow, setReflection
table.setEffects(effects);
slide.getShapes().add(table);

Table copy = table.deepClone();                   // independent copy
copy.setY(1500);
slide.getShapes().add(copy);

slide.getShapes().remove(table);                  // delete: remove from the shape collection (or remove(index))
```

`TableEffectProperties` supports only shadows and reflection (no glow, blur, or soft edge). A table can also have a hyperlink (`setHyperlink`, see [shapes.md](shapes.md#shape-hyperlinks)).

## API Reference

| Type | Key members |
|---|---|
| `Table` | constructors above, `get(row, col)`, `set(row, col, cell)`, `getRows()`, `getColumns()`, `mergeCells(first, last)`, `getActiveCells(order)`, `setStyle`, `setHasHeaderRow/TotalRow/FirstColumn/LastColumn/BandedRows/BandedColumns`, `setFill`, `setEffects`, `setRightToLeft`, `deepClone()`, `updateLayout()` |
| `TableCell` | `getTextArea()` / `setTextArea(CellTextArea)`, `setFill`, `setLeft/Right/Top/BottomBorder`, `setDiagonalUp/DownBorder`, `setLeft/Right/Top/BottomMargin(Float)`, `setVerticalAnchorType`, `setTextVerticalType`, `getRowSpan()`, `getColumnSpan()`, `getIsMergedHorizontally()`, `getIsMergedVertically()`, `split(rows, cols)` |
| `TableRow` | `TableRow()`, `TableRow(height)`, `get/setHeight`, `get(i)`, `getCount()` |
| `TableColumn` | `TableColumn()`, `TableColumn(width)`, `get/setWidth`, `get(i)`, `getCount()` |
| `ThemedTableStyle` | `ThemedTableStyle(TableStyleType)` |
| `CellTextArea` | `CellTextArea()`, `CellTextArea(text)`, `CellTextArea(text, props, levelProps...)` + `OfficeTextArea` members |
