# Slides: Add, Reorder, Size, Background, Footers

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add, insert, remove, reorder, clone, or hide slides
- Create a slide from a layout and fill its title/body placeholders
- Copy slides from another presentation
- Change the slide size or orientation (with or without scaling existing content)
- Set a slide background (solid, gradient, pattern, picture, theme) for one slide or for all slides
- Add footer text, slide numbers, and date/time to one slide or to all slides

Slides live in `presentation.getSlides()` (`ISlideCollection`, a `java.util.List<Slide>` with extra `move` methods). Masters and layouts: see [slide-masters-layouts.md](slide-masters-layouts.md). Shapes and text formatting: see the shapes and text references.

## What a New Presentation Contains

`new Presentation()` is not empty:

| Part | Content |
|---|---|
| Slide masters | 1 master with 11 layouts (see [slide-masters-layouts.md](slide-masters-layouts.md#default-layouts)) |
| Slides | **1 slide** with the `TITLE` layout ("Title Slide"): `CENTERED_TITLE` and `SUBTITLE` placeholders, both empty |
| Slide size | `WIDESCREEN`, 4000 × 2250 document units (13.333 × 7.5 in), `LANDSCAPE` |
| Background | Master: `ThemedSlideBackground` with fill index 1. Slides and layouts: `null` (inherited) |

**Call `presentation.getSlides().clear()` first** when you build a deck from scratch, or you get an extra empty title slide.

Empty placeholders are not rendered: PDF and image export show no "Click to add title" prompt text, and no box. You do not need to remove unused placeholders before export, but it is cleaner in the PPTX.

## Create Slides from Layouts and Fill Placeholders

```java
import com.devexpress.docs.*;
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class BuildDeck {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();                       // remove the default title slide
            SlideMaster master = presentation.getSlideMasters().get(0);

            // Title slide
            Slide title = new Slide(master.getLayouts().getOrCreate(SlideLayoutType.TITLE));
            findPlaceholder(title, PlaceholderType.CENTERED_TITLE).getTextArea().setText("Quarterly Report");
            findPlaceholder(title, PlaceholderType.SUBTITLE).getTextArea().setText("Q3 2026");
            presentation.getSlides().add(title);

            // Title and content slide with a bullet list (one TextParagraph per bullet)
            Slide content = new Slide(master.getLayouts().getOrCreate(SlideLayoutType.OBJECT));
            findPlaceholder(content, PlaceholderType.TITLE).getTextArea().setText("Highlights");
            TextArea bullets = new TextArea();
            for (String item : new String[] {"Revenue up 12%", "Two new markets", "Churn below 3%"})
                bullets.getParagraphs().add(new TextParagraph(item));
            findPlaceholder(content, PlaceholderType.BODY).setTextArea(bullets);
            presentation.getSlides().add(content);

            try (OutputStream output = Files.newOutputStream(Path.of("deck.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }
    }

    // Placeholders are Shape objects with non-null PlaceholderSettings. find returns null when nothing matches.
    static Shape findPlaceholder(SlideBase slide, PlaceholderType type) {
        Shape placeholder = slide.getShapes().find(Shape.class,
                s -> s.getPlaceholderSettings() != null && s.getPlaceholderSettings().getType() == type);
        if (placeholder == null)
            throw new IllegalStateException("The slide layout has no " + type + " placeholder");
        return placeholder;
    }
}
```

- `new Slide(layout)` copies the layout's content placeholders (title, body, subtitle, picture...) to the slide. Date/time, footer, and slide number placeholders are **not** copied; add them with `HeaderFooterManager` ([Footers](#headers-and-footers)).
- Title layout uses `PlaceholderType.CENTERED_TITLE` and `SUBTITLE`; all other layouts use `TITLE`. Body placeholders are `BODY` (several on `TWO_OBJECTS` and `TWO_TEXTS_AND_TWO_OBJECTS`; tell them apart with `getPlaceholderSettings().getIndex()`: 1, 2, 3...).
- **`getPlaceholderSettings()` returns `null` for ordinary shapes.** Check for `null` before `getType()`; a loop like `shape.getPlaceholderSettings().getType() == ...` throws `NullPointerException` as soon as the slide has a non-placeholder shape.
- `IShapeCollection.find(Class, Function)` returns the first match or `null`; `findAll(Class, Function)` returns an `Iterable`.
- `getTextArea()` of an empty placeholder is an empty, non-null text area: `getTextArea().setText(...)` works. `setText("a\nb")` creates **one** paragraph with a line break; use separate `TextParagraph` objects for separate bullets. `new TextArea()` has no paragraphs.
- Placeholder `getX()/getY()/getWidth()/getHeight()` return 0 when the position is inherited from the layout. Get the real position with `presentation.getActualShapeBounds(slide, shape)` (a `RectangleF` in document units), for example to put a table or picture where the body placeholder was, then remove the placeholder with `slide.getShapes().remove(shape)`.

**Prefer `new Slide(master.getLayouts().getOrCreate(type))` over `new Slide(SlideLayoutType.X)`.** The `Slide(SlideLayoutType)` constructor builds a new layout each time; when you add the slide, that layout is added to the first master as another copy (11 layouts become 12, 13, ...). Use `getOrCreate(type)`: it returns the existing layout or adds it once if missing. A loaded file may lack some layouts, so use `get(type)` only with a null check (it returns `null` if the master has no such layout).

Constructors: `Slide(SlideLayout)`, `Slide(SlideLayout, String name)`, `Slide(SlideLayoutType)`, `Slide(SlideLayoutType, String name)`. `slide.setName(...)` sets the internal slide name (saved, not shown on the slide).

## Iterate, Insert, Remove

```java
ISlideCollection slides = presentation.getSlides();
for (Slide s : slides)
    System.out.println(s.getLayout().getLayoutType().name() + ": " + s.getShapes().size() + " shapes");

SlideLayout blank = presentation.getSlideMasters().get(0).getLayouts().getOrCreate(SlideLayoutType.BLANK);
slides.add(new Slide(blank));          // append
slides.add(1, new Slide(blank));       // insert at index 1
slides.remove(slides.size() - 1);      // remove by index
slides.remove(slide);                  // remove a Slide object (List.remove(Object))
System.out.println("Slides: " + slides.size());
// slides.clear();                     // remove all slides
```

**Enum `toString()`/`getName()` return PascalCase** (`TitleOnly`); `name()` returns the constant name (`TITLE_ONLY`).

When you remove slides in a loop, go from the end:

```java
for (int i = presentation.getSlides().size() - 1; i >= 0; i--) {
    if (!presentation.getSlides().get(i).getVisible())
        presentation.getSlides().remove(i);           // remove hidden slides
}
```

## Reorder, Clone, Hide

```java
ISlideCollection slides = presentation.getSlides();
slides.move(2, 0);                        // move the slide at index 2 to index 0
slides.move(slides.get(2), 1);            // move a Slide object to index 1

Slide last = slides.get(slides.size() - 1);
slides.remove(last);                      // remove + add also moves a slide
slides.add(0, last);

Slide copy = slides.get(0).deepClone();   // copy with all shapes; uses the same layout
slides.add(1, copy);

slides.get(1).setVisible(false);          // hidden in the slide show
```

- Remove + `add`/`add(index, slide)` works for moving a slide. Calling `add(slide)` with a slide that is already in the collection moves it to the end (no duplicate).
- `deepClone()` is the way to duplicate a slide. The clone keeps the original layout.
- **Hidden slides are exported to PDF by default** (`PdfExportOptions.getExportHiddenSlides()` is `true`). To skip them: `PdfExportOptions options = new PdfExportOptions(); options.setExportHiddenSlides(false); presentation.exportToPdf(output, options);` (`com.devexpress.docs.presentation.exports.PdfExportOptions`). Printing has `PrintOptions.setPrintHiddenSlides(boolean)`.

## Copy Slides from Another Presentation

```java
try (Presentation source = new Presentation(Files.readAllBytes(Path.of("second.pptx")))) {
    for (Slide s : source.getSlides())
        presentation.getSlides().add(s.deepClone());
}
```

The target gets the slide with its layout and master: if the source master differs, the target ends up with an extra slide master. Adding the source `Slide` object directly (without `deepClone()`) also saves correctly, but the same object then stays in both collections and edits affect both; **clone when you keep using the source**. Merge/split scenarios: see the merge reference if present.

## Slide Size and Orientation

**Slide size is in document units: 1/300 inch** (300 units = 1 in). Shape coordinates on slides use the same units.

```java
SlideSize size = presentation.getSlideSize();
System.out.println(size.getWidth() + " x " + size.getHeight() + " " + size.getType().name() + " " + size.getOrientation().name());

presentation.setSlideSize(new SlideSize(SlideSizeType.A4_PAPER));                              // 3250 x 2250
presentation.setSlideSize(new SlideSize(SlideSizeType.A4_PAPER, SlideOrientation.PORTRAIT));  // 2250 x 3250
presentation.setSlideSize(new SlideSize(1600, 900));      // custom: type CUSTOM, orientation from width/height
```

| `SlideSizeType` | Width × height (units, landscape) | Inches |
|---|---|---|
| `WIDESCREEN` (default) | 4000 × 2250 | 13.333 × 7.5 |
| `ON_SCREEN` (4:3) | 3000 × 2250 | 10 × 7.5 |
| `ON_SCREEN_16X9` | 3000 × 1688 | 10 × 5.625 |
| `ON_SCREEN_16X10` | 3000 × 1875 | 10 × 6.25 |
| `LETTER_PAPER` | 3000 × 2250 | 10 × 7.5 |
| `LEDGER_PAPER` | 3996 × 2997 | 13.32 × 9.99 |
| `A3_PAPER` | 4200 × 3150 | 14 × 10.5 |
| `A4_PAPER` | 3250 × 2250 | 10.833 × 7.5 |
| `B4_ISO_PAPER` | 3552 × 2664 | 11.84 × 8.88 |
| `B5_ISO_PAPER` | 2352 × 1764 | 7.84 × 5.88 |
| `SLIDE_35MM` | 3375 × 2250 | 11.25 × 7.5 |
| `OVERHEAD` | 3000 × 2250 | 10 × 7.5 |
| `BANNER` | 2400 × 300 | 8 × 1 |
| `CUSTOM` | returned by `getType()` for `new SlideSize(w, h)` | |

- `SlideOrientation`: `LANDSCAPE`, `PORTRAIT` (portrait swaps width and height).
- Custom width and height must be **300–16800** (1–56 in); other values throw `ArgumentOutOfRangeException`.
- `SlideSize` is an immutable value: create a new one and call `setSlideSize`/`resizeSlides`. `SlideSize.DEFAULT` is widescreen. **Do not use `new SlideSize()`**: it is 0 × 0.

### Resize existing content

**`setSlideSize` changes only the slide size: shapes keep their coordinates** (content can end up off the slide). To move/scale content with the slide, use `resizeSlides`:

```java
presentation.resizeSlides(new SlideSize(SlideSizeType.ON_SCREEN), ResizeMode.ENSURE_FIT);
```

| `ResizeMode` | Effect |
|---|---|
| `CENTER` | Keeps shape sizes, centers content on the new slide (default of `resizeSlides(size)`) |
| `STRETCH` | Scales X and Y separately to fill the new slide (shapes are distorted) |
| `ENSURE_FIT` | Scales proportionally so all content fits inside the new slide |
| `ENSURE_FILL` | Scales proportionally so content fills the new slide (may crop) |

## Slide Background

Inheritance: theme → slide master → layout → slide. A background set on a slide overrides the layout and master; `getBackground()` returns `null` when the slide inherits. `setBackground(null)` returns a slide to the inherited background.

```java
import java.util.List;
import com.devexpress.drawing.DXImage;

SlideMaster master = presentation.getSlideMasters().get(0);
SlideLayout blank = master.getLayouts().getOrCreate(SlideLayoutType.BLANK);

// All slides: set it on the master. Only slides of one layout: set it on the layout.
master.setBackground(new CustomSlideBackground(new SolidFill(Color.fromArgb(194, 228, 249))));
blank.setBackground(new CustomSlideBackground(new SolidFill(Color.getWhite())));

// One slide: solid
slide.setBackground(new CustomSlideBackground(new SolidFill(Color.getLightCyan())));

// Gradient: stop positions are percent (0-100); angle in degrees (90 = top to bottom)
GradientFill gradient = new GradientFill(GradientType.LINEAR, List.of(
        new GradientStop(Color.getCornsilk(), 10),
        new GradientStop(Color.getAliceBlue(), 30),
        new GradientStop(Color.getRoyalBlue(), 90)));
gradient.setAngle(90);
presentation.getSlides().get(1).setBackground(new CustomSlideBackground(gradient));

// Pattern: type, foreground color, background color
PatternFill pattern = new PatternFill(FillPatternType.DIAGONAL_CROSS, Color.getWhite(), Color.getRoyalBlue());
presentation.getSlides().get(2).setBackground(new CustomSlideBackground(pattern));

// Picture: DXImage.fromStream does not close the stream
try (InputStream image = Files.newInputStream(Path.of("photo.jpg"))) {
    PictureFill picture = new PictureFill(DXImage.fromStream(image));
    picture.setStretch(true);                          // stretch to the whole slide
    Slide extra = new Slide(blank);
    extra.setBackground(new CustomSlideBackground(picture));
    presentation.getSlides().add(extra);
}

// Theme background fill (index 1 = first background fill of the theme) with a color
ThemedSlideBackground themed = new ThemedSlideBackground(2);
themed.setColor(new OfficeColor(Color.getRoyalBlue()));
presentation.getSlides().get(0).setBackground(themed);
```

| Class / member | Notes |
|---|---|
| `CustomSlideBackground(Fill)` | `setFill(Fill)`, `setShadeToTitle(boolean)` |
| `ThemedSlideBackground(int fillIndex)` | `setFillIndex(int)` (0–999; 1 = first theme background fill), `setColor(OfficeColor)` |
| `SolidFill` | `(Color)`, `(OfficeColor)`, `(SchemeColors)`, `(SystemColors)` |
| `GradientFill` | `(GradientType, List<GradientStop>)` or `(GradientType, OfficeColor, OfficeColor)`; `setAngle`, `setGradientType`, `setFillRect`, `setTileRect`, `setFlipType`, `setScaled`, `getGradientStops()` |
| `GradientType` | `LINEAR`, `RADIAL`, `RECTANGULAR`, `SHAPE` |
| `PatternFill` | `(FillPatternType, fg, bg)` with `Color`/`OfficeColor`/`SchemeColors`/`SystemColors`; `setPatternType`, `setForegroundColor`, `setBackgroundColor` |
| `FillPatternType` | `CROSS`, `DIAGONAL_CROSS`, `HORIZONTAL`, `VERTICAL`, `DOTTED_GRID`, `SMALL_GRID`, `LARGE_GRID`, `PERCENT_5` … `PERCENT_90`, `SMALL_CHECKER_BOARD`, `ZIG_ZAG`, `WAVE`, `PLAID`, `TRELLIS`, … |
| `PictureFill(DXImage)` | `setStretch`, `setAlignType(TileAlignType)`, `setFillRect`/`setSourceRect(RectangleOffset)`, `setOffsetX/Y`, `setScaleX/Y`, `setFlipType` |

`Color` is `com.devexpress.system.drawing.Color` (`Color.fromArgb(r, g, b)` or named getters such as `Color.getRoyalBlue()`). `DXImage` is `com.devexpress.drawing.DXImage` (`fromStream`, `fromChannel`, `fromBase64String`).

## Headers and Footers

Slides show footer text, date/time, and slide numbers only if the slide itself has those placeholders. Add them with `presentation.getHeaderFooterManager()`; the slide placeholder takes position and formatting from the layout and has its own text.

```java
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class AddFooters {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            HeaderFooterManager manager = presentation.getHeaderFooterManager();

            // All slides
            manager.addFooterPlaceholderSlides(presentation.getSlides(), "Company Confidential");
            manager.addSlideNumberPlaceholderSlides(presentation.getSlides());
            manager.addDateTimePlaceholderSlides(presentation.getSlides());   // date field, updates automatically

            // One slide: own footer text and a fixed date string
            Slide first = presentation.getSlides().get(0);
            manager.addFooterPlaceholder(first, "Quarterly Review");          // replaces the text set above
            manager.addDateTimePlaceholder(first, "December 2026");

            // No footer elements on the title slide
            Shape number = first.getActualSlideNumberPlaceholder();
            if (number != null)
                first.getShapes().remove(number);

            try (OutputStream output = Files.newOutputStream(Path.of("footers.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

| `HeaderFooterManager` method | Effect |
|---|---|
| `addFooterPlaceholder(Slide)` / `(Slide, String)` | Footer text placeholder (empty without the string) |
| `addSlideNumberPlaceholder(Slide)` | Slide number field |
| `addDateTimePlaceholder(Slide)` | Date field (current date, updates automatically) |
| `addDateTimePlaceholder(Slide, String)` | **Fixed text**, not a field |
| `add...PlaceholderSlides(Iterable<Slide>[, String])` | Same for many slides (pass `presentation.getSlides()`) |
| `NotesSlide` overloads, `addHeaderPlaceholder(NotesSlide...)` | Notes pages (headers exist only on notes) |

- Calling an `add...` method again on the same slide does not add a second placeholder; it sets the text.
- **Text on the master footer placeholder does not appear on slides.** `master.getActualFooterPlaceholder().getTextArea().setText(...)` changes only the master; slide footers added without a string stay empty. Pass the text to `addFooterPlaceholder(slide, text)` / `addFooterPlaceholderSlides(slides, text)`. Use the master/layout placeholder to change **position and formatting** for all slides.
- `slide.getActualFooterPlaceholder()`, `getActualSlideNumberPlaceholder()`, `getActualDateTimePlaceholder()` return the slide's placeholder `Shape`, or `null` if the slide has none. The same methods exist on masters and layouts.
- `presentation.setFirstSlideNumber(int)` sets the number of the first slide (default 1).

### Edit footer text and format

```java
HeaderFooterManager manager = presentation.getHeaderFooterManager();
manager.addFooterPlaceholder(slide);
manager.addDateTimePlaceholder(slide);

Shape footer = slide.getActualFooterPlaceholder();
footer.getTextArea().setText("Created with DevExpress Presentation API");
TextProperties red = new TextProperties();
red.setFill(new SolidFill(Color.getRed()));
footer.getTextArea().setLevel1ParagraphProperties(new TextParagraphProperties(red));

// Change the date format of the date field
Shape date = slide.getActualDateTimePlaceholder();
if (date.getTextArea().getParagraphs().get(0).getRuns().get(0) instanceof TextField field) {
    field.setFieldType(TextFieldType.DATE_TIME_2);
    TextProperties small = new TextProperties();
    small.setFontSize(12f);
    field.setTextProperties(small);
    date.getPlaceholderSettings().setSize(PlaceholderSize.FULL);
}
```

`TextFieldType` values for dates: `DATE_TIME`, `DATE_TIME_1` … `DATE_TIME_13` (PowerPoint date formats); `SLIDE_NUMBER` for numbers. Set fonts explicitly when the look matters: viewers may interpret default character formatting differently.

## API Reference

| Member | Description |
|---|---|
| `Presentation.getSlides()` | `ISlideCollection` (`List<Slide>` + `move(Slide, int)`, `move(int, int)`) |
| `Slide.getLayout()` / `setLayout(SlideLayout)` | Layout of the slide |
| `Slide.getVisible()` / `setVisible(boolean)` | Hide from the slide show |
| `Slide.deepClone()` | Copy of the slide with its shapes |
| `SlideBase.getShapes()` | `IShapeCollection` (`find`, `findAll`, `move`, `bringToFront`, ...) |
| `SlideBase.getBackground()` / `setBackground(SlideBackground)` | `null` = inherited |
| `FilledShape.getPlaceholderSettings()` | `PlaceholderSettings` or `null` (`getType()`, `getIndex()`, `getSize()`, `getOrientation()`) |
| `Presentation.getActualShapeBounds(Slide, FilledShape)` | Real bounds of a shape, including inherited placeholder position |
| `Presentation.getSlideSize()` / `setSlideSize(SlideSize)` | Size only, content is not moved |
| `Presentation.resizeSlides(SlideSize[, ResizeMode])` | Size and content |
| `Presentation.getHeaderFooterManager()` | Footer, date/time, slide number placeholders |
| `Presentation.setFirstSlideNumber(int)` | First slide number |
