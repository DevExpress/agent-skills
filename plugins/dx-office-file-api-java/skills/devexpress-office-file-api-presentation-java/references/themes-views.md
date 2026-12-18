# Themes, Color Maps, and Presentation Views

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Find the theme a slide uses, or change theme colors, fonts, fills, line styles, or effects
- Build a corporate theme from scratch and assign it to a slide master
- Give one slide its own colors (theme override) or remap theme colors (color map)
- Make a shape take its fill from the theme (`ShapeStyle`)
- Save a theme to a `.thmx` file, or apply the theme of another `.thmx`/`.pptx` file
- Set the view PowerPoint opens in (normal, slide sorter, notes, outline, ...), grid spacing, pane sizes, drawing guides

A theme lives on each master: `SlideMaster.getTheme()` and `NotesMaster.getTheme()` (both from `MasterElement`). `Theme` and its parts are in `com.devexpress.docs.office`; `ColorMap`, `ThemeOverride`, `ViewProperties` are in `com.devexpress.docs.presentation`. Only objects that reference theme values (scheme colors, `+mj`/`+mn` fonts, `ShapeStyle` indexes) change when the theme changes; explicit RGB colors and font names stay as they are.

## Access the Theme of a Slide
A slide points to a layout; the layout belongs to one master. Find the master by layout identity.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import java.nio.file.*;

public class SlideTheme {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Slide slide = presentation.getSlides().get(1);
            SlideMaster master = findMaster(presentation, slide);
            Theme theme = master.getTheme();
            System.out.println("Theme: " + theme.getName());
            System.out.println("Major font: " + theme.getFontScheme().getMajorFont().getLatinFont().getName());
            System.out.println("Minor font: " + theme.getFontScheme().getMinorFont().getLatinFont().getName());
        }
    }

    static SlideMaster findMaster(Presentation presentation, Slide slide) {
        for (SlideMaster master : presentation.getSlideMasters())
            for (SlideLayout layout : master.getLayouts())
                if (layout == slide.getLayout()) return master;
        return null;
    }
}
```
**`getSlideMasters()`, `getLayouts()` and the format-scheme collections are not `java.util.List`**: they have `get(int)`, `set`, `add`, `insert`, `remove`, `removeAt`, `resetTo` and iteration, but no `size()` and no streams. Count with a for-each loop.

## Color Scheme
`ThemeColorScheme` holds 12 colors as `com.devexpress.docs.OfficeColor` (getters and setters for each):

| Colors | Role |
|---|---|
| `Dark1`, `Dark2` | Text and dark foreground |
| `Light1`, `Light2` | Backgrounds |
| `Accent1` ... `Accent6` | Accents: charts, shape styles, SmartArt-like shapes |
| `Hyperlink`, `FollowedHyperlink` | Link colors |

```java
SlideMaster slideMaster = presentation.getSlideMasters().get(0);
Theme theme = slideMaster.getTheme();
theme.getColorScheme().setAccent1(new OfficeColor(Color.getOrange()));
theme.getColorScheme().setAccent2(new OfficeColor(Color.getDarkOrange()));
theme.getColorScheme().setAccent3(new OfficeColor(Color.fromArgb(205, 92, 92)));
theme.getColorScheme().setDark2(new OfficeColor(Color.getRed()));
```
`Color` here is `com.devexpress.system.drawing.Color` (not `java.awt.Color`). `theme.setColorScheme(scheme)` replaces the whole scheme; a `new ThemeColorScheme()` already has all 12 colors set to Office defaults, so set only the ones you change.

## Font Scheme
The major font is for titles, the minor font for body text. `ThemeFont` constructors: `ThemeFont(latin)`, `ThemeFont(latin, eastAsian)`, `ThemeFont(latin, eastAsian, complexScript)`. Getters return `TextFont`; call `getName()` for the face name.
```java
Theme theme = presentation.getSlideMasters().get(0).getTheme();
theme.getFontScheme().setMajorFont(new ThemeFont("Tahoma"));
theme.getFontScheme().setMinorFont(new ThemeFont("Calibri", "MS Gothic", "Arial"));
System.out.println(theme.getFontScheme().getMajorFont().getLatinFont().getName()); // Tahoma
```

## Format Scheme
`ThemeFormatScheme` has four collections: `getFills()` (shape fills), `getBackgroundFills()` (slide backgrounds), `getLineStyles()` (outlines), `getEffects()` (`ShapeEffectProperties`). Replace a collection with `resetTo(java.util.List)`.
```java
Theme theme = presentation.getSlideMasters().get(0).getTheme();

List<Fill> backgroundFills = new ArrayList<>();
backgroundFills.add(new SolidFill(Color.getPurple()));
backgroundFills.add(new SolidFill(Color.getYellow()));
backgroundFills.add(new SolidFill(Color.getDarkGoldenrod()));
theme.getFormatScheme().getBackgroundFills().resetTo(backgroundFills);

List<Fill> fills = new ArrayList<>();
fills.add(new SolidFill(Color.getRed()));
fills.add(new SolidFill(Color.getMagenta()));
fills.add(new SolidFill(Color.getLime()));
theme.getFormatScheme().getFills().resetTo(fills);

List<LineStyle> lineStyles = new ArrayList<>();
float[] widths = { 50f, 20f, 5f };
LineDashType[] dashes = { LineDashType.DOT, LineDashType.DASH_DOT, LineDashType.SOLID };
for (int i = 0; i < 3; i++) {
    LineStyle line = new LineStyle();
    line.setWidth(widths[i]);
    line.setDashType(dashes[i]);
    line.setFill(new SolidFill(Color.getRed()));
    lineStyles.add(line);
}
theme.getFormatScheme().getLineStyles().resetTo(lineStyles);

List<ShapeEffectProperties> effects = new ArrayList<>();
ShapeEffectProperties blur = new ShapeEffectProperties();
blur.setBlur(new BlurEffect(100f, true));
effects.add(blur);
ShapeEffectProperties softEdge = new ShapeEffectProperties();
softEdge.setSoftEdge(new SoftEdgeEffect(8f));
effects.add(softEdge);
ShapeEffectProperties glow = new ShapeEffectProperties();
glow.setGlow(new GlowEffect(15f));
effects.add(glow);
theme.getFormatScheme().getEffects().resetTo(effects);
```
**Each format-scheme collection must keep at least 3 items.** `resetTo` with fewer throws `ArgumentException` ("The collection must contain at least 3 items"); `removeAt`/`remove` that would leave fewer than 3 throws `InvalidOperationException`. `add` beyond 3 is allowed. A `new ThemeFormatScheme()` starts with 3 default items in each collection.

**Do not reference theme colors inside the format scheme** (for example `new OfficeColor(SchemeColors.ACCENT_1)`): use RGB colors or `SchemeColors.STYLE` (the placeholder color that the shape's `ShapeStyle` color fills in). The API does not check this; it saves whatever you put there.

## Create a Custom Theme
```java
import com.devexpress.docs.*;
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;
import java.io.*;
import java.nio.file.*;
import java.util.*;

public class CorporateTheme {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Theme theme = new Theme();
            theme.setName("Corporate Blue");

            ThemeColorScheme colors = new ThemeColorScheme();   // starts with Office colors
            colors.setName("Corporate Blue");
            colors.setDark2(new OfficeColor(Color.fromArgb(0x1F, 0x3A, 0x5F)));
            colors.setAccent1(new OfficeColor(Color.fromArgb(0x00, 0x5B, 0xAC)));
            colors.setAccent2(new OfficeColor(Color.fromArgb(0xF2, 0x8C, 0x28)));
            colors.setHyperlink(new OfficeColor(Color.fromArgb(0x00, 0x5B, 0xAC)));

            ThemeFontScheme fonts = new ThemeFontScheme();
            fonts.setName("Corporate Fonts");
            fonts.setMajorFont(new ThemeFont("Segoe UI", "Arial", "Arial"));
            fonts.setMinorFont(new ThemeFont("Calibri", "Times New Roman", "Times New Roman"));

            ThemeFormatScheme formats = new ThemeFormatScheme(); // 3 default items per collection
            formats.getFills().resetTo(List.of(
                    new SolidFill(Color.fromArgb(0x00, 0x5B, 0xAC)),
                    new SolidFill(Color.fromArgb(0x4A, 0x8F, 0xD0)),
                    new SolidFill(Color.fromArgb(0x1F, 0x3A, 0x5F))));

            theme.setColorScheme(colors);
            theme.setFontScheme(fonts);
            theme.setFormatScheme(formats);
            presentation.getSlideMasters().get(0).setTheme(theme);

            try (OutputStream output = Files.newOutputStream(Path.of("corporate.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

## Theme Override for One Slide
`SlideElement.setThemeOverride(ThemeOverride)` works on `Slide`, `SlideLayout`, and `NotesSlide`. Set only the schemes you want to override; a format-scheme override also needs at least 3 items per collection.
```java
ThemeOverride themeOverride = new ThemeOverride();

ThemeColorScheme colorScheme = new ThemeColorScheme();
colorScheme.setAccent1(new OfficeColor(Color.getRed()));
colorScheme.setAccent2(new OfficeColor(Color.getRed()));
themeOverride.setColorScheme(colorScheme);

ThemeFormatScheme formatScheme = new ThemeFormatScheme();
formatScheme.getFills().resetTo(List.of(
        new SolidFill(Color.getRed()), new SolidFill(Color.getMagenta()), new SolidFill(Color.getLime())));
themeOverride.setFormatScheme(formatScheme);

slide.setThemeOverride(themeOverride);     // slide.getThemeOverride() is null until you set one
```

## Theme-Based Shape Style
`ShapeStyle` makes a shape take its fill, outline, effect, and font from the theme. Fill index: `0` = no fill, `1`..`n` = `getFills()` item (1-based), `1001`..`1000+n` = `getBackgroundFills()` item. Outline and effect indexes are 1-based into `getLineStyles()` / `getEffects()`. `setFillColor`/`setOutlineColor`/`setFontColor` pick the color used by the style.
```java
Theme theme = presentation.getSlideMasters().get(0).getTheme();
theme.getFormatScheme().getBackgroundFills().resetTo(List.of(
        new SolidFill(Color.fromArgb(148, 198, 56)), new SolidFill(Color.getBlack()), new SolidFill(Color.getBlue())));

Shape shape = (Shape) slide.getShapes().get(1);
ShapeStyle style = new ShapeStyle();
style.setFillThemeIndex(1001);             // first background fill
style.setOutlineThemeIndex(1);             // first line style
style.setFontStyle(FontSchemeStyle.MINOR); // NONE, MINOR, MAJOR
shape.setStyle(style);
```
An explicit `shape.setFill(...)`/`setOutline(...)` wins over the style.

## Color Map
`ColorMap` maps the 12 logical slots (`Background1/2`, `Text1/2`, `Accent1`..`6`, `Hyperlink`, `FollowedHyperlink`) to `ColorSchemeIndexType` values (`DARK_1`, `DARK_2`, `LIGHT_1`, `LIGHT_2`, `ACCENT_1`..`ACCENT_6`, `HYPERLINK`, `FOLLOWED_HYPERLINK`). A `new ColorMap()` has the standard mapping (`Text1`→`DARK_1`, `Background1`→`LIGHT_1`, `Accent1`→`ACCENT_1`, ...).
```java
SlideMaster slideMaster = presentation.getSlideMasters().get(0);
ColorMap masterMap = new ColorMap();
masterMap.setAccent1(ColorSchemeIndexType.ACCENT_3);   // everything that uses Accent1 now shows Accent3
masterMap.setAccent2(ColorSchemeIndexType.ACCENT_4);
masterMap.setText1(ColorSchemeIndexType.DARK_2);
masterMap.setBackground1(ColorSchemeIndexType.LIGHT_2);
slideMaster.setColorMap(masterMap);

ColorMap slideMap = new ColorMap();                    // override for one slide
slideMap.setAccent1(ColorSchemeIndexType.ACCENT_6);
slideMap.setHyperlink(ColorSchemeIndexType.ACCENT_5);
slide.setColorMapOverride(slideMap);                    // null = use the master map
```
Masters (`SlideMaster`, `NotesMaster`) use `setColorMap`; `Slide`, `SlideLayout`, `NotesSlide` use `setColorMapOverride`.

## Export and Import Themes
`exportTheme(OutputStream | WritableByteChannel)` writes a `.thmx` file with the slide masters, layouts, and themes. `importTheme(InputStream | ReadableByteChannel)` applies one.
```java
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;

public class ReuseTheme {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("themes"));
        try (Presentation source = new Presentation(Files.readAllBytes(Path.of("input.pptx")));
             OutputStream output = Files.newOutputStream(Path.of("themes", "corporate.thmx"))) {
            source.exportTheme(output);
        }

        try (Presentation target = new Presentation(Files.readAllBytes(Path.of("second.pptx")))) {
            try (InputStream input = Files.newInputStream(Path.of("themes", "corporate.thmx"))) {
                target.importTheme(input);
            }
            try (OutputStream output = Files.newOutputStream(Path.of("rethemed.pptx"))) {
                target.save(output);
            }
        }
    }
}
```
- **A file with a slide master (any `.thmx` from `exportTheme`, or a `.pptx` stream) replaces all slide masters and layouts** of the target. Slides are re-linked to imported layouts with the same type and name; slide content stays.
- A file that contains only a theme applies its color, font, and format schemes to every slide master.
- To copy only the theme objects without touching masters and layouts: `target.getSlideMasters().get(0).setTheme(source.getSlideMasters().get(0).getTheme().deepClone());`

## Presentation Views
`presentation.getViewProperties()` returns `ViewProperties`. These settings tell PowerPoint how to show the file when it opens; they do not change slides. Viewers can ignore any of them.
```java
ViewProperties view = presentation.getViewProperties();
view.setActiveViewType(ViewType.SLIDE_SORTER_VIEW);
view.setGridSpacing(50);                               // document units (1/300 inch); default 25
```

| `ViewType` | View |
|---|---|
| `NORMAL_SLIDE_VIEW` | Default: thumbnails, slide, notes pane |
| `SLIDE_THUMBNAIL_VIEW` | Thumbnails and slide (most apps show it as normal view) |
| `SLIDE_SORTER_VIEW` | All slides as thumbnails |
| `OUTLINE_VIEW` | Text outline |
| `NOTES_VIEW` | Notes page, one slide per page |
| `SLIDE_MASTER_VIEW` | Slide master and layouts |
| `NOTES_MASTER_VIEW` | Notes master |
| `HANDOUT_VIEW` | Handout master |

Other `ViewProperties` members: `get/setShowComments(boolean)` (apps may ignore it), `get/setNormalViewProperties`, `get/setSlideViewProperties`, `get/setNotesViewProperties`.

### Normal view panes
```java
NormalViewProperties normal = presentation.getViewProperties().getNormalViewProperties();
normal.setVerticalBarState(SplitterBarState.MINIMIZED);           // collapse thumbnails pane
normal.setRestoredLeft(new NormalViewRestoredProperties(0, false)); // width %, autoAdjust
normal.setRestoredTop(new NormalViewRestoredProperties(80, true)); // slide area height %, autoAdjust
normal.setShowOutlineIcons(true);
// normal.setUseSingleView(true);   // show only the slide area (no thumbnails, no notes pane)
```

| `NormalViewProperties` member | Meaning |
|---|---|
| `setRestoredLeft(NormalViewRestoredProperties)` | Thumbnails pane width in percent of the window when restored |
| `setRestoredTop(NormalViewRestoredProperties)` | Slide area height in percent when restored |
| `setVerticalBarState` / `setHorizontalBarState(SplitterBarState)` | `MINIMIZED`, `RESTORED`, `MAXIMIZED` (vertical bar: thumbnails; horizontal bar: notes pane) |
| `setUseSingleView(boolean)` | Only the slide area |
| `setShowOutlineIcons(boolean)`, `setSnapVerticalSplitter(boolean)` | Apps may ignore |

`NormalViewRestoredProperties(double size, boolean autoAdjust)` is immutable; `getSize()` is a percentage (a file with `sz="18011"` reads as `18.011`).

### Slide and notes view: scale and drawing guides
```java
ViewProperties view = presentation.getViewProperties();
if (view.getSlideViewProperties() == null)
    view.setSlideViewProperties(new CommonSlideViewProperties());
CommonSlideViewProperties slideView = view.getSlideViewProperties();
slideView.getDrawingGuides().add(new DrawingGuide(Direction.VERTICAL, 150));   // 150 document units from the left
slideView.getDrawingGuides().add(new DrawingGuide(Direction.HORIZONTAL, 600)); // 600 document units from the top
slideView.setScale(66);             // percent; apps may ignore
slideView.setVariableScale(false);  // fit to window; apps may ignore
```
- **`getSlideViewProperties()` and `getNotesViewProperties()` return `null` for a loaded file that has no such section** (the documented one-liner `getSlideViewProperties().getDrawingGuides().add(...)` throws `NullPointerException` there). Create a `CommonSlideViewProperties` first. A `new Presentation()` has a slide view object.
- `DrawingGuide(Direction, float position)`: position in document units; `Direction.VERTICAL` or `HORIZONTAL`. Guides are written to the file, but **guides already in a loaded file are not listed by `getDrawingGuides()`** (the list is empty) and are kept on save.

## API Reference
| Type | Key members |
|---|---|
| `MasterElement` (`SlideMaster`, `NotesMaster`) | `getTheme`, `setTheme(Theme)`, `getColorMap`, `setColorMap(ColorMap)` |
| `SlideElement` (`Slide`, `SlideLayout`, `NotesSlide`) | `get/setThemeOverride(ThemeOverride)`, `get/setColorMapOverride(ColorMap)` |
| `Theme` / `ThemeOverride` (`ThemeBase`) | `get/setName` (Theme only), `get/setColorScheme`, `get/setFontScheme`, `get/setFormatScheme`, `deepClone` |
| `ThemeColorScheme` | `get/setName`, `get/setDark1`..`Light2`, `Accent1`..`Accent6`, `Hyperlink`, `FollowedHyperlink` |
| `ThemeFontScheme` / `ThemeFont` | `get/setMajorFont`, `get/setMinorFont`; `getLatinFont`, `getEastAsianFont`, `getComplexScriptFont`, `ThemeFont.OFFICE` |
| `ThemeFormatScheme` | `getFills`, `getBackgroundFills`, `getLineStyles`, `getEffects` (min 3 items each) |
| `ShapeStyle` | `set/getFillThemeIndex`, `OutlineThemeIndex`, `EffectThemeIndex`, `FillColor`, `OutlineColor`, `EffectColor`, `FontColor`, `FontStyle` |
| `Presentation` | `exportTheme(...)`, `importTheme(...)`, `getViewProperties()` |
| `ViewProperties` | `get/setActiveViewType`, `get/setGridSpacing`, `get/setShowComments`, `get/setNormalViewProperties`, `get/setSlideViewProperties`, `get/setNotesViewProperties` |
| `CommonSlideViewProperties` | `getDrawingGuides`, `get/setScale`, `get/setVariableScale` |
