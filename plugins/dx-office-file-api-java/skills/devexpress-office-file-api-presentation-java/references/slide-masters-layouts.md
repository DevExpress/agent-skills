# Slide Masters and Layouts

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Find the default slide master and its layouts
- Get a layout by type (`SlideLayoutType`), or create it if missing
- Create a custom layout and add your own placeholders to it
- Put a logo, background, or formatting on the master or a layout so that all slides change
- Add a second slide master, replace or remove a master

Hierarchy: slide master → slide layouts → slides. A presentation has at least one master; each master has at least one layout; every slide uses one layout. Masters and layouts hold shared shapes, placeholders (position and formatting), and backgrounds. Adding and filling slides: see [slides.md](slides.md).

## Default Master and Layouts

```java
SlideMaster master = presentation.getSlideMasters().get(0);
for (SlideLayout layout : master.getLayouts())
    System.out.println(layout.getLayoutType().name() + " - " + layout.getName());

SlideLayout titleOnly = master.getLayouts().get(SlideLayoutType.TITLE_ONLY);   // null if missing
SlideLayout table = master.getLayouts().getOrCreate(SlideLayoutType.TABLE);     // adds it if missing
if (titleOnly != null) presentation.getSlides().add(new Slide(titleOnly));
presentation.getSlides().add(new Slide(table));

int layoutCount = 0;
for (SlideLayout layout : master.getLayouts()) layoutCount++;
System.out.println("Layouts: " + layoutCount);
```

**Master and layout collections have no `size()`**: `ISlideMasterCollection` and `ISlideLayoutCollection` are `Iterable`, with `get(int)`, `set(int, T)`, `add(T)`, `insert(int, T)`, `remove(T)`, `removeAt(int)`, `resetTo(T)`, `resetTo(List<T>)`. The layout collection also has `get(SlideLayoutType)` and `getOrCreate(SlideLayoutType)`. Count with a loop.

### Default layouts

`new Presentation()` and `new SlideMaster()` both come with these 11 layouts (index order). Placeholder index in parentheses.

| `SlideLayoutType` | Name | Placeholders (besides `DATE_AND_TIME` (10), `FOOTER` (11), `SLIDE_NUMBER` (12)) |
|---|---|---|
| `TITLE` | Title Slide | `CENTERED_TITLE` (0), `SUBTITLE` (1) |
| `OBJECT` | Title and Content | `TITLE` (0), `BODY` (1) |
| `SECTION_HEADER` | Section Header | `TITLE` (0), `BODY` (1) |
| `TWO_OBJECTS` | Two Content | `TITLE` (0), `BODY` (1), `BODY` (2) |
| `TWO_TEXTS_AND_TWO_OBJECTS` | Comparison | `TITLE` (0), `BODY` (1–4) |
| `TITLE_ONLY` | Title Only | `TITLE` (0) |
| `BLANK` | Blank | none |
| `TITLE_OBJECT_AND_CAPTION` | Content with Caption | **none** (only date, footer, slide number) |
| `PICTURE_AND_CAPTION` | Picture with Caption | `TITLE` (0), `PICTURE` (1), `BODY` (2) |
| `VERTICAL_TEXT` | Title and Vertical Text | `TITLE` (0), `BODY` (1) |
| `VERTICAL_TITLE_AND_TEXT` | Vertical Title and Text | `TITLE` (0), `BODY` (1) |

The default master itself has `TITLE` (0), `BODY` (1), `DATE_AND_TIME` (2), `FOOTER` (3), `SLIDE_NUMBER` (4) placeholders.

Other `SlideLayoutType` values (`TEXT`, `TWO_COLUMN_TEXT`, `TABLE`, `CHART`, `TEXT_AND_CHART`, `CHART_AND_TEXT`, `DIAGRAM`, `TEXT_AND_CLIP_ART`, `CLIP_ART_AND_TEXT`, `TEXT_AND_OBJECT`, `OBJECT_AND_TEXT`, `TITLE_AND_OBJECT`, `TEXT_AND_MEDIA`, `MEDIA_AND_TEXT`, `OBJECT_OVER_TEXT`, `TEXT_OVER_OBJECT`, `TEXT_AND_TWO_OBJECTS`, `TWO_OBJECTS_AND_TEXT`, `TWO_OBJECTS_OVER_TEXT`, `FOUR_OBJECTS`, `CLIP_ART_AND_VERTICAL_TEXT`, `VERTICAL_TITLE_AND_TEXT_OVER_CHART`, `OBJECT_AND_TWO_OBJECTS`, `TWO_OBJECTS_AND_OBJECT`, `CUSTOM`) are not in the default set. `getOrCreate` and `new SlideLayout(type)` create them **with only date, footer, and slide number placeholders**; add content placeholders yourself ([below](#add-placeholders-to-a-layout)).

Files opened from disk keep their own masters and layouts; do not assume the default names or that every type exists: use `get(type)` and check for `null`, or `getOrCreate(type)`.

`PlaceholderType` values: `TITLE`, `CENTERED_TITLE`, `SUBTITLE`, `BODY`, `OBJECT`, `PICTURE`, `CHART`, `TABLE`, `DIAGRAM`, `MEDIA`, `CLIP_ART`, `SLIDE_IMAGE`, `DATE_AND_TIME`, `FOOTER`, `SLIDE_NUMBER`, `HEADER`.

## Change All Slides via the Master or a Layout

Shapes, placeholder formatting, and backgrounds on the master show on every slide of that master. On a layout, they show on slides of that layout only. Slides can override (own background, own text formatting).

```java
import com.devexpress.docs.*;
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class BrandAllSlides {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            SlideMaster master = presentation.getSlideMasters().get(0);

            // Background for all slides
            master.setBackground(new CustomSlideBackground(new SolidFill(Color.fromArgb(240, 245, 250))));

            // Logo on all slides: a rectangle with a picture fill on the master (document units, 1/300 in)
            try (InputStream image = Files.newInputStream(Path.of("logo.png"))) {
                Shape logo = new Shape(ShapeType.getRectangle());
                logo.setX(3600); logo.setY(60); logo.setWidth(340); logo.setHeight(170);
                logo.setFill(new PictureFill(DXImage.fromStream(image)));
                master.getShapes().add(logo);
            }

            // Red titles on all slides: format the master's title placeholder
            Shape title = master.getShapes().find(Shape.class,
                    s -> s.getPlaceholderSettings() != null && s.getPlaceholderSettings().getType() == PlaceholderType.TITLE);
            if (title != null) {
                TextProperties red = new TextProperties();
                red.setFill(new SolidFill(Color.getDarkRed()));
                title.getTextArea().setLevel1ParagraphProperties(new TextParagraphProperties(red));
            }

            // A band only on "Title Only" slides: a shape on that layout
            SlideLayout titleOnly = master.getLayouts().get(SlideLayoutType.TITLE_ONLY);
            if (titleOnly != null) {
                Shape band = new Shape(ShapeType.getRectangle());
                band.setX(0); band.setY(2150); band.setWidth(4000); band.setHeight(100);
                band.setFill(new SolidFill(Color.getSteelBlue()));
                titleOnly.getShapes().add(band);
            }

            try (OutputStream output = Files.newOutputStream(Path.of("branded.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

- Master and layout shapes are not in `slide.getShapes()`; slides only show them.
- The master `TITLE` placeholder formats titles of all layouts that do not override it. The master `BODY` placeholder formats body text. Changing **text** of master/layout placeholders does not put that text on slides (placeholder text is per slide; see footers in [slides.md](slides.md#headers-and-footers)).
- To give one slide a different background, set it on the slide: `slide.setBackground(...)`; `setBackground(null)` returns to inherited.
- **`setShowMasterShapes(false)` (on `Slide` or `SlideLayout`) has no effect**: master shapes are still rendered in PDF/image export and the flag is not saved (it reads `true` after reopening). To keep master shapes off some slides, put those shapes on the layouts that need them instead of on the master, and use another layout for the slides without them.

## Custom Layouts

```java
// Background only on slides of one layout
SlideLayout objectLayout = presentation.getSlideMasters().get(0).getLayouts().getOrCreate(SlideLayoutType.OBJECT);
objectLayout.setBackground(new CustomSlideBackground(new SolidFill(Color.getLightBlue())));

// A new layout of a predefined type gets that type's placeholders
SlideLayout section = new SlideLayout(SlideLayoutType.SECTION_HEADER, "Chapter");
presentation.getSlideMasters().get(0).getLayouts().add(section);
presentation.getSlides().add(new Slide(section));
```

| Constructor | Placeholders created |
|---|---|
| `new SlideLayout(type)` / `(type, name)` | Default layout types (table above): that type's placeholders; other types: date, footer, slide number only |
| `new SlideLayout()` | Type `CUSTOM`; date, footer, slide number only |

- Add the layout to a master with `master.getLayouts().add(layout)` or `insert(index, layout)`. A layout used by a slide but never added to a master is added to the **first** master when the slide is added.
- `master.getLayouts().resetTo(layout)` replaces **all** layouts of the master with one layout (or `resetTo(List<SlideLayout>)`). Existing slides are moved to a layout of the same type, so keep the types you use.
- A master must keep at least one layout: removing the last one throws `InvalidOperationException` (`com.devexpress.system.InvalidOperationException`).
- `getLayoutType()`, `getName()`/`setName()` (optional, not unique), `getBackground()`/`setBackground()`, `getShapes()`.

## Add Placeholders to a Layout

A placeholder is a `Shape` with `PlaceholderSettings`. Slides created from the layout get a matching placeholder (linked by type and index) that you fill on the slide.

```java
import com.devexpress.docs.*;
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class CustomPlaceholderLayout {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();
            SlideLayout layout = new SlideLayout(SlideLayoutType.CUSTOM, "Quote");
            presentation.getSlideMasters().get(0).getLayouts().add(layout);

            // Title placeholder at the top
            Shape title = new Shape(ShapeType.getRectangle());
            title.setX(250); title.setY(150); title.setWidth(3500); title.setHeight(400);
            title.setPlaceholderSettings(new PlaceholderSettings(PlaceholderType.TITLE, PlaceholderSize.FULL, Direction.HORIZONTAL, false, 0));
            layout.getShapes().add(title);

            // Framed content placeholder
            PlaceholderSettings settings = new PlaceholderSettings();
            settings.setType(PlaceholderType.OBJECT);
            settings.setSize(PlaceholderSize.FULL);
            settings.setIndex(1);
            Shape quote = new Shape(ShapeType.getRectangle());
            quote.setName("Quote placeholder");
            quote.setX(500); quote.setY(700); quote.setWidth(3000); quote.setHeight(1200);
            LineStyle frame = new LineStyle();
            frame.setFill(new SolidFill(Color.getDarkRed()));
            frame.setWidth(10);
            quote.setOutline(frame);
            quote.setFill(new SolidFill(Color.getWhite()));
            quote.setPlaceholderSettings(settings);
            quote.getTextArea().getProperties().setHorizontalAnchorCenter(true);
            quote.getTextArea().getLevel1ParagraphProperties().setListBullet(ListBullet.NONE);
            layout.getShapes().add(quote);

            // Slides from the layout get both placeholders; fill them per slide
            Slide slide = new Slide(layout);
            presentation.getSlides().add(slide);
            for (ShapeBase item : slide.getShapes()) {
                if (item instanceof Shape shape && shape.getPlaceholderSettings() != null) {
                    PlaceholderType type = shape.getPlaceholderSettings().getType();
                    if (type == PlaceholderType.TITLE) shape.getTextArea().setText("Customer voice");
                    if (type == PlaceholderType.OBJECT) shape.getTextArea().setText("The new API saved us a week.");
                }
            }
            System.out.println("Slide shapes: " + slide.getShapes().size());

            try (OutputStream output = Files.newOutputStream(Path.of("custom-layout.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

| `PlaceholderSettings` member | Values |
|---|---|
| `setType(PlaceholderType)` | See `PlaceholderType` above |
| `setIndex(long)` | Links slide and layout placeholders; use unique indexes per layout (layout date/footer/number use 10–12) |
| `setSize(PlaceholderSize)` | `FULL`, `HALF`, `QUARTER` |
| `setOrientation(Direction)` | `HORIZONTAL`, `VERTICAL` |
| `setHasCustomPrompt(boolean)` | Custom prompt flag (prompt text is never rendered in export) |
| Constructor | `PlaceholderSettings(type, size, orientation, hasCustomPrompt, index)` or `PlaceholderSettings()` |

The slide copies of layout placeholders inherit position and formatting from the layout: their own `getX()`/`getWidth()` return 0; use `presentation.getActualShapeBounds(slide, shape)` for real bounds. Formatting that you set on the slide placeholder overrides the layout.

## Slide Masters

```java
// Replace the default master with a new one (existing slides move to the new master's layouts)
SlideMaster corporate = new SlideMaster("Corporate");
corporate.setBackground(new CustomSlideBackground(new SolidFill(Color.getWhite())));
presentation.getSlideMasters().resetTo(corporate);

// Add a second master and a slide that uses it
SlideMaster dark = new SlideMaster("Dark");
dark.setBackground(new CustomSlideBackground(new SolidFill(Color.fromArgb(30, 30, 40))));
presentation.getSlideMasters().add(dark);
presentation.getSlides().add(new Slide(dark.getLayouts().getOrCreate(SlideLayoutType.TITLE_ONLY)));

// Remove a master (its slides move to an equivalent layout of the remaining master)
presentation.getSlideMasters().remove(dark);
```

- `new SlideMaster()` / `new SlideMaster(name)` comes with the 11 default layouts, 5 master placeholders, and a theme, but **no background** (`getBackground()` is `null`; the master of `new Presentation()` has `ThemedSlideBackground(1)`). Set a background if slides must not be plain white.
- The last remaining master cannot be removed: `remove`/`removeAt` throw `InvalidOperationException`. Use `resetTo(newMaster)` to replace it.
- Masters: `getLayouts()`, `getShapes()`, `getBackground()`/`setBackground()`, `getName()`/`setName()`, `getTheme()`/`setTheme(Theme)`, `getColorMap()`, `getTitleTextStyle()`/`getBodyTextStyle()`/`getOtherTextStyle()` (default text styles), `deepClone()`. Themes: see the theme reference if present.
- Slides copied from another presentation bring their master along: the target can end up with several masters.

## API Reference

| Member | Description |
|---|---|
| `Presentation.getSlideMasters()` | `ISlideMasterCollection` (no `size()`; iterate) |
| `SlideMaster.getLayouts()` | `ISlideLayoutCollection` |
| `ISlideLayoutCollection.get(SlideLayoutType)` | Layout or `null` |
| `ISlideLayoutCollection.getOrCreate(SlideLayoutType)` | Existing layout, or a new one added to the master |
| `ILimitedPresentationObjectCollection.resetTo(T)` | Replace all items with one |
| `SlideBase.getShapes()` | Shared shapes on a master/layout |
| `SlideBase.getActualFooterPlaceholder()` etc. | Footer, date/time, slide number placeholder of a master/layout/slide |
| `SlideElement.setShowMasterShapes(boolean)` | No effect (see above) |
| `FilledShape.setPlaceholderSettings(PlaceholderSettings)` | Makes a shape a placeholder |
| `Slide.getLayout()` / `setLayout(SlideLayout)` | Layout of a slide |
