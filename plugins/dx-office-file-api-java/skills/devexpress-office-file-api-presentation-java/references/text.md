# Shape Text: Paragraphs, Runs, Formatting, Lists

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Put text into a shape or a placeholder (title, body), keep or override the layout formatting
- Format text: font, size, color, bold, italic, underline, strikethrough, caps, superscript, highlight
- Set paragraph alignment, indents, line and paragraph spacing
- Build bulleted, numbered, image, and multi-level lists
- Set text box margins, autofit, wrapping, vertical text, anchoring, columns
- Read, find, replace, remove, and highlight text; add hyperlinks to text

Text lives in `shape.getTextArea()` (`TextArea`) → `getParagraphs()` (`TextParagraph`) → `getRuns()` (`TextRun`, `TextLineBreak`, `TextField`). Table cells use `CellTextArea` with the same members ([tables.md](tables.md)). All text classes are in `com.devexpress.docs.office`.

## Units

| Value | Unit |
|---|---|
| `TextProperties.setFontSize` | points |
| `TextSpacing(TextSpacingType.POINT, n)` | points; `PERCENTAGE` is percent of the line (`150` = 1.5 lines) |
| `setLeftIndent`, `setRightIndent`, `setSpecialIndent`, text area margins, `TextProperties.setSpacing` (character spacing), tab stops | document units (1/300 inch) |
| `setOffsetFromBaseline` | percent of the font size (`30` = superscript, `-25` = subscript) |
| `TextBulletSize(PERCENTAGE, n)` / `(POINT, n)` | percent of the text / points |

## Add Text to Shapes and Placeholders

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class AddText {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Slide slide = presentation.getSlides().get(1);     // Title and Content layout

            // Placeholders: find by type, then replace the text; layout formatting (font, bullets) is inherited
            Shape title = slide.getShapes().find(Shape.class, s -> s.getPlaceholderSettings() != null
                    && s.getPlaceholderSettings().getType() == PlaceholderType.TITLE);
            if (title != null)                                  // find returns null when nothing matches
                title.getTextArea().setText("Results for Q3");

            Shape body = slide.getShapes().find(Shape.class, s -> s.getPlaceholderSettings() != null
                    && s.getPlaceholderSettings().getType() == PlaceholderType.BODY);
            if (body != null) {
                body.getTextArea().getParagraphs().clear();
                for (String item : new String[] { "Revenue grew 12%", "Two new markets", "Costs down 4%" })
                    body.getTextArea().getParagraphs().add(new TextParagraph(item));
            }

            // A new text box: set fill, outline, and text color yourself (the default text color is white)
            Shape note = new Shape(ShapeType.getRectangle(), 300, 1800, 3400, 300);
            note.setFill(new NoFill());
            note.getTextArea().setText("Source: internal finance report");
            TextProperties noteFont = note.getTextArea().getParagraphs().get(0).getProperties().getTextProperties();
            noteFont.setFontSize(14f);                                   // points
            noteFont.setItalic(true);
            noteFont.setFill(new SolidFill(Color.getDimGray()));
            slide.getShapes().add(note);

            try (OutputStream output = Files.newOutputStream(Path.of("text.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

- `shape.getTextArea()` is never `null` for a `Shape`; a new shape has a text area with **0 paragraphs**. `TextParagraph.getProperties()` and `TextRun.getTextProperties()` are never `null` on new objects.
- **`getTextArea().setText(...)` keeps the text area properties (margins, autofit) but drops run formatting** (a bold run becomes plain). **`setTextArea(new TextArea("..."))` replaces everything**: slide-level body properties (autofit, margins) are removed. In both cases the shape stays a placeholder and still inherits fonts, sizes, colors, and bullets from the layout and master.
- To change the text but keep a run's formatting, set `TextRun.setText(...)` on the existing run, or use `replaceText` (below).
- Default formatting of a new shape is interpreted differently by viewers. Set font, size, and color explicitly when the look matters.

## Paragraph Separators — Trap

| Call | Result |
|---|---|
| `setText("a\rb")` or `new TextArea("a\rb")` | 2 clean paragraphs |
| `setText("a\r\nb")` | 2 paragraphs, but **the second run starts with a stray `\n`** that is saved into the file |
| `setText("a\nb")` | 1 paragraph that contains a literal `\n` |
| `"a\u000bb"` (vertical tab) in `setText` or `new TextParagraph(...)` | line break (`TextLineBreak`) inside one paragraph |
| `new TextParagraph("a\r\nb")` | **1 paragraph** `"a\nb"` (`\r` dropped) |

**Use `"\r"` as the paragraph separator in `setText`, or add one `TextParagraph` per paragraph.** `getText()` returns paragraphs joined with `\r` and line breaks as `\u000b`; split with `text.split("\r")` or read `paragraph.getText()` one by one.

```java
Shape shape = new Shape(ShapeType.getRectangle(), 300, 300, 2000, 600);
shape.getTextArea().setText("First paragraph\rSecond paragraph\rLine one\u000bLine two");
slide.getShapes().add(shape);

for (TextParagraph paragraph : shape.getTextArea().getParagraphs())
    System.out.println("[" + paragraph.getText().replace("\u000b", " / ") + "]");
```

## Runs: Mixed Formatting in One Paragraph

```java
Shape shape = new Shape(ShapeType.getRoundedRectangle(), 300, 300, 3000, 500);
TextParagraph paragraph = new TextParagraph();

paragraph.getRuns().add(new TextRun("The "));

TextRun bold = new TextRun("DevExpress Presentation API");
bold.getTextProperties().setBold(true);
bold.getTextProperties().setLatinFont(new TextFont("Arial"));
bold.getTextProperties().setFill(new SolidFill(Color.getNavy()));     // text color
paragraph.getRuns().add(bold);

TextRun underlined = new TextRun(" creates slides");
underlined.getTextProperties().setUnderlineType(TextUnderlineType.SINGLE);
underlined.getTextProperties().setUnderlineFill(new UnderlineFill(new SolidFill(Color.getRed())));
paragraph.getRuns().add(underlined);

TextRun sup = new TextRun("TM");
sup.getTextProperties().setOffsetFromBaseline(30f);                     // superscript
paragraph.getRuns().add(sup);

paragraph.getRuns().add(new TextLineBreak());                           // soft line break

TextProperties shared = new TextProperties();                           // one object for several runs
shared.setFontSize(20f);
shared.setHighlightColor(new OfficeColor(Color.getYellow()));
paragraph.getRuns().add(new TextRun("and formats text.", shared));

shape.getTextArea().getParagraphs().add(paragraph);
slide.getShapes().add(shape);
```

`TextProperties` members (all nullable wrappers: `null` = inherit):

| Setter | Type / values |
|---|---|
| `setBold`, `setItalic` | `Boolean` |
| `setFontSize` | `Float`, points |
| `setFill` | `Fill` (text color: `SolidFill`, `GradientFill`...) |
| `setLatinFont`, `setEastAsianFont`, `setComplexScriptFont`, `setSymbolFont` | `new TextFont("Arial")` |
| `setUnderlineType` | `TextUnderlineType.NONE`, `SINGLE`, `DOUBLE`, `HEAVY`, `DOTTED`, `DASHED`, `WAVY`, `DOUBLE_WAVY`, `WORDS`... |
| `setUnderlineFill` | `new UnderlineFill(fill)`, or static `UnderlineFill.getUseTextSettings()` / `UnderlineFill.getAutomatic()` |
| `setUnderlineStyle` | `new UnderlineStyle(outlineStyle)` (line width, dash), or static `UnderlineStyle.getUseTextSettings()` / `getAutomatic()` |
| `setStrikethroughType` | `TextStrikethroughType.NONE`, `SINGLE`, `DOUBLE` |
| `setCaps` | `TextCapType.NONE`, `SMALL`, `ALL` |
| `setOffsetFromBaseline` | `Float`, percent |
| `setSpacing` | `Float`, character spacing in document units |
| `setHighlightColor` | `OfficeColor` |
| `setOutlineStyle`, `setEffects` | text outline, text effects (`EffectProperties`) |
| `setLanguage` | `java.util.Locale` |
| `setHyperlink` | `OfficeHyperlink` (see [Text Hyperlinks](#text-hyperlinks)) |

**`UnderlineStyle` and `UnderlineFill` are classes with static getters** (`UnderlineStyle.getAutomatic()`), not enum constants.

## Paragraph Formatting

```java
Shape shape = new Shape(ShapeType.getRectangle(), 300, 300, 3000, 1200);
shape.setFill(new NoFill());

TextParagraphProperties props = new TextParagraphProperties();
props.setAlignment(TextParagraphAlignment.JUSTIFIED);
props.setLeftIndent(150f);                                            // document units
props.setSpecialIndent(-60f);                                         // first line: negative = hanging
props.setSpacingBefore(new TextSpacing(TextSpacingType.POINT, 6));    // points
props.setSpacingAfter(new TextSpacing(TextSpacingType.POINT, 12));
props.setLineSpacing(new TextSpacing(TextSpacingType.PERCENTAGE, 120));
props.getTextProperties().setFontSize(16f);                           // default run formatting of the paragraph
props.getTextProperties().setFill(new SolidFill(Color.getBlack()));

for (String text : new String[] { "First paragraph.", "Second paragraph." }) {
    TextParagraph paragraph = new TextParagraph(text);
    paragraph.setProperties(props);
    shape.getTextArea().getParagraphs().add(paragraph);
}
slide.getShapes().add(shape);
```

- `TextParagraphAlignment`: `LEFT`, `CENTER`, `RIGHT`, `JUSTIFIED`, `JUSTIFIED_LOW`, `DISTRIBUTED`, `THAI_DISTRIBUTED`.
- `TextSpacingType`: `AUTOMATIC`, `PERCENTAGE`, `POINT`.
- Other members: `setRightIndent`, `setDefaultTabSize`, `getTabStops().add(new TextTabStop(TextTabAlignmentType.LEFT, 600))`, `setRightToLeft`, `setFontAlignment`, `setListIndentLevel`.

### Text-Area-Wide Settings and Levels

```java
// Option 1: the constructor writes the properties as both "all paragraphs" and "level 1"
TextParagraphProperties centered = new TextParagraphProperties();
centered.setAlignment(TextParagraphAlignment.CENTER);
centered.getTextProperties().setBold(true);
TextArea shared = new TextArea("Centered bold text", centered);

// Option 2: set the level 1 properties (top-level paragraphs, list indent level 0)
shared.getLevel1ParagraphProperties().getTextProperties().setFontSize(24f);

Shape shape1 = new Shape(ShapeType.getRectangle(), 300, 300, 1200, 400);
Shape shape2 = new Shape(ShapeType.getRectangle(), 1800, 300, 1200, 400);
shape1.setTextArea(shared);
shape2.setTextArea(shared);
slide.getShapes().add(shape1);
slide.getShapes().add(shape2);
```

- **PowerPoint ignores settings made only through `textArea.getParagraphProperties()`** (saved as `a:defPPr`). Checked in PowerPoint: a shape with `getParagraphProperties()` size 40 / right alignment showed 18 pt, left-aligned; the same via `getLevel1ParagraphProperties()`, via `new TextArea(text, props)`, via `paragraph.getProperties()`, or on the run showed 40 pt, right-aligned. Use one of those instead.
- `getLevel1ParagraphProperties()` … `getLevel9ParagraphProperties()` apply to list indent levels 0–8.
- Precedence: run properties → paragraph properties → text area level properties → placeholder layout and master → theme.

## Text Box Properties: Margins, Autofit, Wrapping, Vertical Text

```java
Shape box = new Shape(ShapeType.getRectangle(), 300, 300, 1500, 900);
box.getTextArea().setText("Quarterly results summary with a long line of text");
TextAreaProperties area = box.getTextArea().getProperties();
area.setLeftMargin(30f);                                     // document units
area.setRightMargin(30f);
area.setTopMargin(15f);
area.setBottomMargin(15f);
area.setVerticalAnchorType(TextVerticalAnchorType.CENTER);   // TOP, CENTER, BOTTOM, JUSTIFIED, DISTRIBUTED
area.setTextWrapping(TextWrappingType.SQUARE);               // SQUARE = wrap, NONE = one line
area.setAutoFit(TextAutoSize.SHAPE);                         // resize the shape to fit the text
area.setColumnCount(2);
area.setColumnSpacing(60f);
slide.getShapes().add(box);

Shape side = new Shape(ShapeType.getRectangle(), 2000, 300, 300, 1500);
side.getTextArea().setText("Rotated");
side.getTextArea().getProperties().setTextVerticalType(TextOrientationType.DOWNWARD);
side.getTextArea().getProperties().setAutoFit(new NormalTextAutoSize(80, 10));  // shrink text: font 80%, line spacing -10%
slide.getShapes().add(side);
```

- Autofit: static fields `TextAutoSize.NONE` (no autofit), `TextAutoSize.SHAPE` (resize shape), `TextAutoSize.NORMAL` (shrink text on overflow), or `new NormalTextAutoSize(fontScalePercent, lineSpacingReductionPercent)`.
- **`TextOrientationType.VERTICAL` is stacked letters** (`wordArtVert`). For text rotated 90° clockwise use `DOWNWARD`; for 270° use `UPWARD`. Others: `HORIZONTAL`, `VERTICAL_FAR_EAST`, `HORIZONTAL_ROTATED_FAR_EAST`, `VERTICAL_RIGHT_TO_LEFT`.
- Also: `setHorizontalAnchorCenter`, `setRotationAngle` (text only), `setPresetTextWarp(PresetTextWarp...)`, `setRightToLeftColumns`, `setText3D`.

## Bulleted, Numbered, and Image Lists

```java
Shape shape = new Shape(ShapeType.getRectangle(), 300, 300, 2500, 1200);
shape.setFill(new NoFill());

TextParagraphProperties bulleted = new TextParagraphProperties();
bulleted.setListBullet(new CharListBullet('•'));                                // •
bulleted.setLeftIndent(70f);
bulleted.setSpecialIndent(-70f);                                                      // hanging indent for the bullet
bulleted.setListBulletColor(new TextBulletColor(new OfficeColor(Color.getOrange())));
bulleted.setListBulletSize(new TextBulletSize(TextBulletSizeType.PERCENTAGE, 120));
bulleted.setListBulletFont(new TextBulletFont("Arial"));
bulleted.getTextProperties().setFill(new SolidFill(Color.getBlack()));

TextParagraphProperties numbered = new TextParagraphProperties();
numbered.setListBullet(new NumberingListBullet(NumberingListBulletFormat.NUMBER_WITH_PERIOD, (short) 1));
numbered.setLeftIndent(70f);
numbered.setSpecialIndent(-70f);
numbered.setListBulletColor(TextBulletColor.getUseTextSettings());                   // static getter
numbered.getTextProperties().setFill(new SolidFill(Color.getBlack()));

for (String item : new String[] { "Plan", "Build" }) {
    TextParagraph paragraph = new TextParagraph(item);
    paragraph.setProperties(bulleted);
    shape.getTextArea().getParagraphs().add(paragraph);
}
for (String step : new String[] { "Test", "Ship" }) {
    TextParagraph paragraph = new TextParagraph(step);
    paragraph.setProperties(numbered);
    shape.getTextArea().getParagraphs().add(paragraph);
}

TextParagraph plain = new TextParagraph("No bullet here");
plain.getProperties().setListBullet(ListBullet.NONE);        // switch off an inherited bullet (body placeholders)
shape.getTextArea().getParagraphs().add(plain);
slide.getShapes().add(shape);
```

- Bullet types: `CharListBullet(char)`, `NumberingListBullet(NumberingListBulletFormat, short startNumber)`, `ImageListBullet`, `ListBullet.NONE`.
- `NumberingListBulletFormat`: `NUMBER_WITH_PERIOD`, `NUMBER_PLAIN`, `NUMBER_IN_PARENTHESES`, `NUMBER_WITH_RIGHT_PARENTHESIS`, `LOWERCASE_LETTER_WITH_PERIOD`, `UPPERCASE_LETTER_WITH_PERIOD`, `LOWERCASE_LETTER_IN_PARENTHESES`, `LOWERCASE_ROMAN_WITH_PERIOD`, `UPPERCASE_ROMAN_WITH_PERIOD`, `DOUBLE_BYTE_CIRCLED_NUMBER`, and East Asian, Thai, Hindi, Hebrew formats. PDF export does not support some exotic formats and prints `1.` instead.
- **`TextBulletColor`, `TextBulletFont`, `TextBulletSize` are not enums**: color uses static `TextBulletColor.getAutomatic()` / `getUseTextSettings()` or `new TextBulletColor(OfficeColor)`; font and size use static fields `TextBulletFont.AUTOMATIC` / `USE_TEXT_SETTINGS` or constructors (`new TextBulletFont("Wingdings")`, `new TextBulletSize(TextBulletSizeType.POINT, 20)`).
- Body placeholders already have bullets from the layout; plain `new Shape(...)` text has none.

### Image Bullets

```java
import com.devexpress.docs.OfficeImage;
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.drawing.DXImage;

import java.io.*;
import java.nio.file.*;

public class ImageBullets {
    public static void main(String[] args) throws Exception {
        // Keep the DXImage open until the presentation is saved
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")));
             InputStream stream = Files.newInputStream(Path.of("logo.png"));
             DXImage image = DXImage.fromStream(stream)) {
            ImageListBullet imageBullet = new ImageListBullet();
            imageBullet.setImage(new OfficeImage(image));

            TextParagraphProperties props = new TextParagraphProperties();
            props.setListBullet(imageBullet);
            props.setLeftIndent(100f);
            props.setSpecialIndent(-100f);

            Shape shape = new Shape(ShapeType.getRectangle(), 300, 900, 2000, 800);
            for (String item : new String[] { "Item 1", "Item 2" }) {
                TextParagraph paragraph = new TextParagraph(item);
                paragraph.setProperties(props);
                shape.getTextArea().getParagraphs().add(paragraph);
            }
            presentation.getSlides().get(2).getShapes().add(shape);

            try (OutputStream output = Files.newOutputStream(Path.of("image-bullets.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

### Multi-Level Lists

```java
Shape shape = new Shape(ShapeType.getRectangle(), 300, 300, 2500, 1200);

TextParagraphProperties level2 = new TextParagraphProperties();
level2.setListBullet(new CharListBullet('–'));      // –
level2.setLeftIndent(170f);
level2.setSpecialIndent(-70f);
level2.getTextProperties().setFill(new SolidFill(Color.getBlue()));
shape.getTextArea().setLevel2ParagraphProperties(level2); // formatting of list indent level 1

TextParagraphProperties level1 = new TextParagraphProperties();
level1.setListBullet(new CharListBullet('•'));
level1.setLeftIndent(70f);
level1.setSpecialIndent(-70f);
shape.getTextArea().setLevel1ParagraphProperties(level1); // formatting of list indent level 0

String[][] items = { { "Issue 1", "0" }, { "Subissue 1.1", "1" }, { "Subissue 1.2", "1" }, { "Issue 2", "0" } };
for (String[] item : items) {
    TextParagraph paragraph = new TextParagraph(item[0]);
    paragraph.getProperties().setListIndentLevel(Integer.parseInt(item[1]));   // 0..8
    shape.getTextArea().getParagraphs().add(paragraph);
}
slide.getShapes().add(shape);
```

Indent level `n` uses `getLevel{n+1}ParagraphProperties()`. One `TextParagraph` per list item: a `"\r\n"` inside `new TextParagraph(...)` does not create a second item.

## Read Text

```java
for (Slide current : presentation.getSlides()) {
    for (ShapeBase item : current.getShapes()) {
        if (!(item instanceof Shape shape))
            continue;
        for (TextParagraph paragraph : shape.getTextArea().getParagraphs()) {
            if (paragraph.getText().isEmpty())
                continue;
            Integer level = paragraph.getProperties().getListIndentLevel();
            System.out.println("Slide " + (presentation.getSlides().indexOf(current) + 1)
                    + " level " + (level == null ? 0 : level) + ": " + paragraph.getText());
        }
    }
}
```

`getText()` returns the slide's own text only; inherited placeholder prompt text is not returned. Shapes inside a `GroupShape` and table cells need their own loops (`group.getShapes()`, `table.get(r, c).getTextArea()`). Run-level text: iterate `paragraph.getRuns()` (`OfficeTextRun`; cast to `TextRun` for `getText()`).

## Find, Replace, Remove, and Highlight Text

```java
Shape shape = new Shape(ShapeType.getRectangle(), 300, 300, 3000, 500);
shape.getTextArea().setText("Visit https://example.com to learn about PowerPoint and powerpoint files.");
slide.getShapes().add(shape);
TextArea text = shape.getTextArea();

TextSearchOptions options = new TextSearchOptions();
options.setMatchCase(false);
options.setWholeWordOnly(true);

// Highlight every match
List<TextRange> matches = text.findText("PowerPoint", options);    // TextRange: getStart(), getLength()
TextProperties highlight = new TextProperties();
highlight.setFill(new SolidFill(Color.getRed()));
highlight.setBold(true);
text.modifyTextProperties(matches, highlight);

// Replace
text.replaceText("learn about", "read about", options);
text.replaceText(new TextRange(0, 5), "Open");                     // replace by position

// Remove
TextSearchOptions exact = new TextSearchOptions();
exact.setMatchCase(true);
text.removeText(text.findText("https://", exact));
System.out.println(text.getText());
```

- `OfficeTextArea` methods: `findText(text[, options])`, `replaceText(old, new[, options])`, `replaceText(TextRange or List<TextRange>, new)`, `removeText(TextRange or List<TextRange>)`, `modifyTextProperties(TextRange or List<TextRange>, TextProperties)`. `modifyTextProperties` applies only the properties you set; the rest stay.
- Presentation-wide: `presentation.findText(...)` returns `List<TextSearchInfo>` (`getTextArea()`, `getTextRanges()`), plus `presentation.replaceText(...)`, `removeText(...)`, `modifyTextProperties(...)`. They search shapes, table cells, chart title and data label text, and speaker notes, but not shapes inside groups.

## Text Hyperlinks

Set an `OfficeHyperlink` on the run's `TextProperties`. Other runs stay plain.

```java
Slide summary = presentation.getSlides().get(2);

TextParagraph paragraph = new TextParagraph();
paragraph.getRuns().add(new TextRun("Read the "));

TextProperties web = new TextProperties();
OfficeHyperlink docs = new OfficeHyperlink(HyperlinkAction.createUri("https://docs.devexpress.com/"));
docs.setToolTip("Open the documentation");
web.setHyperlink(docs);
paragraph.getRuns().add(new TextRun("documentation", web));

paragraph.getRuns().add(new TextRun(" or jump to the "));
TextProperties jump = new TextProperties();
jump.setHyperlink(new OfficeHyperlink(HyperlinkAction.createSlideJump(summary)));
paragraph.getRuns().add(new TextRun("summary", jump));

Shape shape = new Shape(ShapeType.getRectangle(), 300, 1700, 3400, 300);
shape.getTextArea().getParagraphs().add(paragraph);
slide.getShapes().add(shape);

// Read text hyperlinks back
for (TextParagraph p : shape.getTextArea().getParagraphs())
    for (OfficeTextRun run : p.getRuns()) {
        OfficeHyperlink link = run.getTextProperties() == null ? null : run.getTextProperties().getHyperlink();
        if (link != null && link.getAction() instanceof UriHyperlinkAction uri)
            System.out.println(((TextRun) run).getText() + " -> " + uri.getUri());
    }
```

The actions are the same as for shapes (`HyperlinkAction.createUri`, `createEmail`, `createSlideJump`, `getNextSlide()`...); see [shapes.md](shapes.md#shape-hyperlinks). Remove with `run.getTextProperties().setHyperlink(null)`. The run takes the theme hyperlink color unless you set a fill.

## API Reference

| Type | Key members |
|---|---|
| `TextArea` (`OfficeTextArea`) | `TextArea()`, `TextArea(text)`, `TextArea(text, TextParagraphProperties)`, `get/setText`, `getParagraphs()`, `get/setParagraphProperties`, `get/setLevel1..9ParagraphProperties`, `getProperties()` (`TextAreaProperties`), find/replace/remove/modify |
| `TextParagraph` | `TextParagraph()`, `TextParagraph(text)`, `get/setText`, `get/setProperties`, `getRuns()` |
| `TextRun` | `TextRun(text)`, `TextRun(text, TextProperties)`, `get/setText`, `get/setTextProperties` |
| `TextLineBreak`, `TextField` | soft line break; field run (`TextFieldType.SLIDE_NUMBER`, `DATE_TIME`...) |
| `TextParagraphProperties` | alignment, indents, spacing, `setListBullet`, `setListBulletColor/Size/Font`, `setListIndentLevel`, `getTextProperties()` |
| `TextAreaProperties` | margins, `setAutoFit`, `setTextWrapping`, `setTextVerticalType`, `setVerticalAnchorType`, `setColumnCount` |
