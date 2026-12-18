# Shapes, Pictures, Effects, and Shape Hyperlinks

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add a rectangle, star, arrow, callout, or another preset shape, or a shape with custom geometry
- Set position, size, rotation, flip, fill (solid, gradient, pattern, picture), and outline
- Insert a picture (natural size, crop), group shapes, connect shapes with a connector
- Add shadow, glow, blur, soft edge, reflection, or fill overlay effects
- Find shapes by name or type, change the z-order, remove shapes, lock shapes
- Make a shape clickable (web page, email, another slide, next slide, end show) and read existing shape hyperlinks

Shapes live in `slide.getShapes()` (`IShapeCollection`, a `java.util.List<ShapeBase>`). The same collection exists on `SlideMaster` and `SlideLayout`. Item types: `Shape` (preset or custom geometry, has text), `PictureShape`, `GroupShape`, `ConnectorShape`, `Table` ([tables.md](tables.md)), `Chart` / `ChartEx`, `UnknownShape`. Shape text is in [text.md](text.md).

## Units

| Value | Unit |
|---|---|
| `setX`, `setY`, `setWidth`, `setHeight`, outline width, effect distance and radius, text margins and indents | **document units: 1/300 inch** |
| Slide size (`presentation.getSlideSize()`) | document units; the default 16:9 slide is **4000 × 2250** |
| Rotation, shadow and gradient angles | degrees |
| Gradient stop position, crop, reflection opacity and position | percent, 0–100 |
| Font size (text) | points |

There is no unit converter in the API. Convert yourself: 1 inch = 300, 1 cm ≈ 118.11, 1 pt = 300/72 ≈ 4.167, 1 pixel at 96 DPI = 3.125, 1 document unit = 3048 EMU. `(0, 0)` is the slide's top-left corner.

**Placeholder shapes inherited from the layout report `getX()`, `getWidth()` and the others as `0`** until you set them on the slide. Call `presentation.getActualShapeBounds(slide, shape)` (returns `RectangleF`) to get the bounds that are really used.

## Add a Preset Shape

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class AddShapes {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Slide slide = presentation.getSlides().get(0);

            // Shape(type, x, y, width, height) - document units (1/300 inch)
            Shape star = new Shape(ShapeType.getStar5(), 300, 900, 600, 600);
            star.setName("Star");
            star.setFill(new SolidFill(Color.getCoral()));
            LineStyle outline = new LineStyle();
            outline.setFill(new SolidFill(Color.getDarkRed()));
            outline.setWidth(6);                                   // document units
            outline.setDashType(LineDashType.DASH);
            star.setOutline(outline);
            star.setRotationAngle(15);                             // degrees, clockwise
            slide.getShapes().add(star);

            Shape arrow = new Shape(ShapeType.getRightArrow());    // size 0 x 0 until you set it
            arrow.setX(1100); arrow.setY(1050); arrow.setWidth(800); arrow.setHeight(300);
            arrow.setFill(new SolidFill(Color.fromArgb(255, 30, 90, 160)));
            arrow.setOutline(new LineStyle());                     // no explicit fill: see the note below
            arrow.getOutline().setFill(new NoFill());
            arrow.setFlipType(FlipType.HORIZONTAL);                // NONE, HORIZONTAL, VERTICAL, BOTH
            slide.getShapes().add(arrow);

            try (OutputStream output = Files.newOutputStream(Path.of("shapes.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

- **`ShapeType` is a class with static getters, not an enum**: `ShapeType.getRectangle()`, `getRoundedRectangle()`, `getOval()`, `getTriangle()`, `getDiamond()`, `getStar5()`, `getRightArrow()`, `getChevron()`, `getHeart()`, `getCloud()`, `getRectangularCallout()`, `getFlowChartProcess()`, `getFlowChartDecision()`, `getActionButtonForwardNext()`, `getActionButtonHome()`, `getPlus()`, and about 170 more. Compare types with `equals`, not `==`. There is no `getLine()`: draw lines with `ConnectorShape` or custom geometry.
- A new `Shape` without a fill and outline uses the theme style: accent 1 fill, darker outline, **white (light 1) text**. Set fill, outline, and text color explicitly when they matter.
- `getFill()` returns `null` when the shape inherits its fill (placeholders). Check for `null` before `getFill().getType()`.
- `Shape` constructors: `(type)`, `(type, x)`, `(type, x, y)`, `(type, x, y, width)`, `(type, x, y, width, height)`.

## Fills and Outlines

```java
import java.util.List;

Shape shape = new Shape(ShapeType.getRoundedRectangle(), 300, 300, 1200, 600);

// Solid: Color, OfficeColor, SchemeColors (theme color), or SystemColors
shape.setFill(new SolidFill(SchemeColors.ACCENT_2));

// Linear gradient: stop positions are percent (0-100), angle is degrees
GradientFill gradient = new GradientFill(GradientType.LINEAR, List.of(
        new GradientStop(Color.getCornsilk(), 10),
        new GradientStop(Color.getAliceBlue(), 30),
        new GradientStop(Color.getRoyalBlue(), 90)));
gradient.setAngle(90);
shape.setFill(gradient);

// Pattern: type, foreground, background
shape.setFill(new PatternFill(FillPatternType.DIVOT, Color.getBlack(), Color.getWhite()));

// No fill
shape.setFill(new NoFill());

LineStyle line = new LineStyle();
line.setFill(new SolidFill(Color.getBlack()));
line.setWidth(4);                                   // document units
line.setDashType(LineDashType.SYSTEM_DOT);
line.setCompoundType(LineCompoundType.DOUBLE);
shape.setOutline(line);
slide.getShapes().add(shape);
```

- Fill classes: `SolidFill`, `GradientFill` (`GradientType.LINEAR`, `RECTANGULAR`, `RADIAL`, `SHAPE`), `PatternFill` (`FillPatternType.CROSS`, `DIVOT`, `PERCENT_50`, `DIAGONAL_BRICK`, `ZIG_ZAG`...), `PictureFill(DXImage)`, `NoFill`, `GroupFill` (inherit from the parent group).
- **An outline (`LineStyle.setFill`) accepts only `OutlineFill`: `SolidFill`, `GradientFill`, `NoFill`.** `PatternFill` and `PictureFill` do not compile there.
- `LineStyle` also has `setStartArrowType` / `setEndArrowType` (`ArrowType.NONE`, `ARROW`, `DIAMOND`, `OVAL`, `STEALTH_ARROW`, `TRIANGLE_ARROW`), arrow sizes (`ArrowSize.SMALL`, `MEDIUM`, `LARGE`), `setCapType`, `setJoinType`.
- `LineDashType`: `SOLID`, `DOT`, `DASH`, `DASH_DOT`, `LONG_DASH`, `LONG_DASH_DOT`, `LONG_DASH_DOT_DOT`, `SYSTEM_DASH`, `SYSTEM_DOT`, `SYSTEM_DASH_DOT`, `SYSTEM_DASH_DOT_DOT`.

## Picture Shapes

```java
import com.devexpress.docs.OfficeImage;
import com.devexpress.docs.presentation.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.docs.office.*;

import java.io.*;
import java.nio.file.*;

public class AddPicture {
    public static void main(String[] args) throws Exception {
        // Keep the DXImage open until the presentation is saved
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")));
             InputStream stream = Files.newInputStream(Path.of("photo.jpg"));
             DXImage image = DXImage.fromStream(stream)) {
            Slide slide = presentation.getSlides().get(2);

            PictureShape picture = new PictureShape();
            picture.setWidth(1200);                     // set width only: height follows the aspect ratio
            picture.setImage(new OfficeImage(image));   // 640 x 480 px -> 1200 x 900
            picture.setX(300);
            picture.setY(700);
            picture.setName("Photo");
            picture.setAlternativeText("Sales chart photo");
            picture.setCropRight(20);                   // percent of the image; width shrinks to 960
            slide.getShapes().add(picture);

            // A picture as the fill of a preset shape
            Shape oval = new Shape(ShapeType.getOval(), 2000, 700, 900, 900);
            oval.setFill(new PictureFill(image));
            slide.getShapes().add(oval);

            try (OutputStream output = Files.newOutputStream(Path.of("pictures.pptx"))) {
                presentation.save(output);
            }
        }
    }
}
```

- **Close the `DXImage` only after `save()`/export.** Saving after the image is closed throws `JavaException: Cannot save the document` (`ObjectDisposedException: SKBitmap`). The input stream itself can be closed after `DXImage.fromStream`.
- **Natural size is applied by `setImage(...)` and by `new PictureShape(DXImage)`**, not on save: no size → natural size (pixels × 300 / DPI, so a 200 × 100 px image at 96 DPI becomes 625 × 312.5); only width or only height set → the other follows the aspect ratio. Constructors with explicit sizes (`PictureShape(image, x, y, w, h)`, `PictureShape(image, RectangleF)`) use the values as given, even `0`. Picture placeholders are not resized.
- Crop: `setCropLeft/Top/Right/Bottom(float)` in percent from `0` to `100`. Values outside this range are clamped when the presentation is saved or rendered. **Setting a crop value shrinks the shape at once by the cropped part** (the image keeps its scale): 1200 wide with `setCropRight(20)` becomes 960 wide. To get an exact frame size, crop first, then call `setWidth`/`setHeight`.
- `PictureShape.setType(ShapeType)` changes the picture's frame shape (for example, `ShapeType.getOval()`).
- Image sources: `DXImage.fromStream(InputStream)`, `fromChannel`, `fromBase64String`. `com.devexpress.docs.UriOfficeImage(uri)` links an external image.

## Custom Geometry

Build a `ShapeGeometry` from `ShapePath` objects, wrap it in `new ShapeType(geometry)`.

```java
// Path coordinate space 1000 x 1000; true = draw the outline (stroke)
ShapePath path = new ShapePath(1000, 1000, true);
path.getSegments().add(new PathMove(0, 0));
path.getSegments().add(new PathLine(0, 1000));
path.getSegments().add(new PathLine(1000, 1000));
path.getSegments().add(new PathClose());
path.setFillMode(FillMode.NORMAL);

ShapeGeometry geometry = new ShapeGeometry();
geometry.getPaths().add(path);

Shape triangle = new Shape(new ShapeType(geometry), 100, 100, 1000, 1000);   // path scales to the shape size
triangle.setFill(new SolidFill(Color.getLightSkyBlue()));
slide.getShapes().add(triangle);
```

Segments: `PathMove`, `PathLine` (both take `(float, float)` or `(AdjustCoordinate, AdjustCoordinate)`), `PathArc(widthRadius, heightRadius, startAngle, swingAngle)` with `AdjustCoordinate` / `AdjustAngle`, `PathCubicBezier(List<AdjustPoint>)`, `PathQuadraticBezier(List<AdjustPoint>)`, `PathClose`. `FillMode`: `NONE`, `NORMAL`, `LIGHTEN`, `LIGHTEN_LESS`, `DARKEN`, `DARKEN_LESS`. `ShapeGeometry` also has `getConnectionSites()`, `getGuides()`, `getAdjustValues()`, `getAdjustHandles()`, `setShapeTextRectangle(...)`.

## Group and Ungroup

```java
Shape star1 = new Shape(ShapeType.getStar12(), 200, 900, 600, 600);
star1.setFill(new SolidFill(Color.getYellow()));
Shape star2 = new Shape(ShapeType.getStar10(), 900, 900, 600, 600);
star2.setFill(new GroupFill());                      // take the fill of the parent group

GroupShape group = new GroupShape();
group.setName("stars");
group.setFill(new SolidFill(Color.getDarkMagenta()));
group.getShapes().add(star1);
group.getShapes().add(star2);
slide.getShapes().add(group);                         // group bounds = union of children (200, 900, 1300 x 600)

// Ungroup: copy the child list, empty the group, remove it, add the children to the slide
GroupShape target = slide.getShapes().find(GroupShape.class, g -> "stars".equals(g.getName()));
if (target != null) {
    List<ShapeBase> children = new ArrayList<>(target.getShapes());
    target.getShapes().clear();
    slide.getShapes().remove(target);
    for (ShapeBase child : children)
        slide.getShapes().add(child);
}
```

- Child coordinates are slide coordinates; the group calculates its bounds from the children.
- **Adding a shape to a second collection does not move or copy it**: the same object ends up in both collections (changes affect both). To copy a shape to another slide, add `shape.deepClone()`; to move it, remove it from the old collection first.
- `GroupShape` has `getShapes()`, `setFill`, `setEffects`, `setRotationAngle`, `setFlipType`, `getLockSettings()`.

## Connectors

```java
Shape box = new Shape(ShapeType.getRectangle(), 300, 700, 700, 500);
Shape diamond = new Shape(ShapeType.getDiamond(), 1800, 1300, 700, 500);
slide.getShapes().add(box);
slide.getShapes().add(diamond);

ConnectorShape connector = new ConnectorShape(box, diamond, ConnectorShapeType.ELBOW);
connector.setStartShapeSiteIndex(3);     // connection sites: 0 = top, then counterclockwise
connector.setEndShapeSiteIndex(0);
LineStyle line = new LineStyle();
line.setFill(new SolidFill(Color.getRed()));
line.setWidth(6);
line.setEndArrowType(ArrowType.TRIANGLE_ARROW);
connector.setOutline(line);
slide.getShapes().add(connector);        // bounds are calculated from the connected shapes
```

`ConnectorShapeType`: `LINE`, `ELBOW`, `ELBOW_WITH_HANDLE`, `ELBOW_WITH_2_HANDLES`, `ELBOW_WITH_3_HANDLES`, `CURVED`, `CURVED_WITH_HANDLE`, `CURVED_WITH_2_HANDLES`, `CURVED_WITH_3_HANDLES`. `setStartShape` / `setEndShape` take a `FilledShape` (`Shape` or `PictureShape`). Site indexes default to `0`. For preset shapes `ShapeType.getGeometry()` returns `null`, so `getConnectionSites()` works only with custom geometry; preset rectangles have sites 0–3 (top, left, bottom, right).

## Visual Effects

Effects are a `ShapeEffectProperties` object set with `setEffects(...)` on `Shape`, `PictureShape`, `GroupShape`, `ConnectorShape`. Tables use `TableEffectProperties` ([tables.md](tables.md)).

```java
Shape shape = new Shape(ShapeType.getRectangle(), 300, 300, 800, 600);
shape.setFill(new SolidFill(Color.getWhite()));
shape.setOutline(new LineStyle());
shape.getOutline().setFill(new SolidFill(Color.getRoyalBlue()));
shape.getOutline().setWidth(8);

ShapeEffectProperties effects = new ShapeEffectProperties();

OuterShadowEffect outer = new OuterShadowEffect();
outer.setColor(new OfficeColor(Color.getGray()));
outer.setAngle(135);            // degrees
outer.setDistance(50);          // document units
outer.setBlurRadius(50);        // document units
outer.setHorizontalScale(100);  // percent
outer.setVerticalScale(100);
outer.setRotateWithShape(true);
effects.setOuterShadow(outer);

GlowEffect glow = new GlowEffect(20);          // radius, document units
glow.setColor(new OfficeColor(Color.getGold()));
effects.setGlow(glow);

effects.setSoftEdge(new SoftEdgeEffect(15));   // radius, document units

ReflectionEffect reflection = new ReflectionEffect();
reflection.setStartOpacity(50);                // percent
reflection.setEndPosition(60);                 // percent
reflection.setDistance(10);
effects.setReflection(reflection);

shape.setEffects(effects);
slide.getShapes().add(shape);
```

Other effects on `ShapeEffectProperties`:

```java
ShapeEffectProperties more = new ShapeEffectProperties();

InnerShadowEffect inner = new InnerShadowEffect();
inner.setAngle(45);
inner.setBlurRadius(40);
inner.setDistance(50);
inner.setColor(new OfficeColor(Color.getGray()));
more.setInnerShadow(inner);

PresetShadowEffect preset = new PresetShadowEffect();
preset.setType(PresetShadowType.BOTTOM_LEFT_DROP);
preset.setColor(new OfficeColor(Color.getGray()));
preset.setAngle(45);                           // int, degrees
preset.setDistance(50);
more.setPresetShadow(preset);

more.setBlur(new BlurEffect(60, true));        // radius (document units), grow beyond the shape bounds

FillOverlayEffect overlay = new FillOverlayEffect();
overlay.setBlendMode(BlendMode.LIGHTEN);       // OVERLAY, MULTIPLY, SCREEN, DARKEN, LIGHTEN
overlay.setFill(new SolidFill(Color.getYellow()));
more.setFillOverlay(overlay);

Shape target = new Shape(ShapeType.getRectangle(), 1300, 300, 600, 600);
target.setFill(new SolidFill(Color.getDarkBlue()));
target.setEffects(more);
slide.getShapes().add(target);
```

| Effect | Class | Key setters |
|---|---|---|
| Outer shadow | `OuterShadowEffect` | color, angle, distance, blurRadius, horizontal/verticalScale, horizontal/verticalSkew, shadowAlignment (`RectangleAlignType`), rotateWithShape |
| Inner shadow | `InnerShadowEffect` | color, angle, distance, blurRadius |
| Preset shadow | `PresetShadowEffect` | type (`PresetShadowType.TOP_LEFT_DROP`, `BOTTOM_RIGHT_DROP`, `BACK_LEFT_PERSPECTIVE`, `OUTER_BOX_3D`...), color, angle (`int`), distance |
| Blur | `BlurEffect(radius, grow)` | radius, grow |
| Glow | `GlowEffect(radius)` | color, radius |
| Soft edge | `SoftEdgeEffect(radius)` | radius |
| Reflection | `ReflectionEffect` | start/endOpacity, start/endPosition, distance, blurRadius, fadeAngle, scale, skew |
| Fill overlay | `FillOverlayEffect` | blendMode, fill |
| 3D | `ShapeEffect3DProperties` (`setEffect3D`) | camera preset, light rig, bevels, material, extrusion, contour |

## Find, Iterate, Reorder, and Remove Shapes

```java
// Find the first shape of a type that matches a condition (null if none)
Shape title = slide.getShapes().find(Shape.class, s ->
        s.getPlaceholderSettings() != null
        && s.getPlaceholderSettings().getType() == PlaceholderType.CENTERED_TITLE);
System.out.println(title != null ? "Title: " + title.getTextArea().getText() : "No title");

// All shapes of a type
for (PictureShape picture : slide.getShapes().findAll(PictureShape.class, p -> true))
    System.out.println("Picture " + picture.getName());

// Iterate everything
for (ShapeBase shape : slide.getShapes())
    System.out.println(shape.getClass().getSimpleName() + " '" + shape.getName() + "'");

Shape marker = new Shape(ShapeType.getOval(), 100, 100, 200, 200);
marker.setName("Marker");
slide.getShapes().add(marker);

// Z-order: the collection order is the stacking order (index 0 is at the back)
slide.getShapes().sendToBack(marker);       // also bringToFront, bringForward, sendBackward (shape or index)
slide.getShapes().move(marker, 1);          // move(shape, newIndex) or move(oldIndex, newIndex)

// Remove
slide.getShapes().remove(marker);
```

- `find(Class<T>, Function<T, Boolean>)` / `findAll(...)` search only the collection itself, not shapes inside groups.
- Z-order methods throw `ArgumentException` when the shape is not in the collection and `ArgumentOutOfRangeException` for a bad index.
- `remove(index)`, `remove(shape)`, and `clear()` are the `java.util.List` methods.
- Shape names from a loaded file can be empty strings; placeholder shapes are better found by `getPlaceholderSettings().getType()` (`TITLE`, `CENTERED_TITLE`, `SUBTITLE`, `BODY`, `OBJECT`, `PICTURE`...).

## Lock Settings

```java
Shape locked = new Shape(ShapeType.getRectangle(), 100, 100, 400, 300);
locked.getLockSettings().setDisableTextEdit(true);
locked.getLockSettings().setDisableRotation(true);
locked.getLockSettings().setDisableMoving(true);
slide.getShapes().add(locked);
```

`getLockSettings()` returns `ShapeLockSettings` (`Shape`), `PictureLockSettings` (`setDisableCropping`), `GroupLockSettings` (`setDisableUngrouping`), `ConnectorLockSettings`. Common setters: `setDisableMoving`, `setDisableResize`, `setDisableRotation`, `setDisableSelection`, `setDisableGrouping`, `setDisableHandles`, `setDisableAspectRatioChange`. Presentation editors may ignore locks.

## Shape Hyperlinks

A hyperlink acts when a user clicks the shape in a slide show. Create the action with the `HyperlinkAction` factory, wrap it in `OfficeHyperlink`, and pass it to `ShapeBase.setHyperlink(...)` (any shape: `Shape`, picture, group, chart, table).

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class AddShapeHyperlinks {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Slide menu = presentation.getSlides().get(0);
            Slide summary = presentation.getSlides().get(2);

            OfficeHyperlink web = new OfficeHyperlink(
                    HyperlinkAction.createUri("https://www.devexpress.com", HyperlinkTargetFrame.BLANK));
            web.setToolTip("Visit the DevExpress website");
            addButton(menu, "Website", web, 1300);

            addButton(menu, "Contact us",
                    new OfficeHyperlink(HyperlinkAction.createEmail("info@example.com", "Product question")), 1600);
            addButton(menu, "Summary",
                    new OfficeHyperlink(HyperlinkAction.createSlideJump(summary)), 1900);

            // Navigation buttons on every slide
            for (Slide slide : presentation.getSlides()) {
                Shape next = new Shape(ShapeType.getActionButtonForwardNext(), 3600, 1900, 250, 250);
                next.setHyperlink(new OfficeHyperlink(HyperlinkAction.getNextSlide()));
                slide.getShapes().add(next);
            }

            try (OutputStream output = Files.newOutputStream(Path.of("hyperlinks.pptx"))) {
                presentation.save(output);
            }
        }
    }

    static void addButton(Slide slide, String text, OfficeHyperlink link, float y) {
        Shape shape = new Shape(ShapeType.getRectangle(), 2900, y, 900, 250);
        shape.setName(text);
        shape.getTextArea().setText(text);
        shape.setHyperlink(link);
        slide.getShapes().add(shape);
    }
}
```

| Factory member (`com.devexpress.docs.presentation.HyperlinkAction`) | Action |
|---|---|
| `createUri(uri)`, `createUri(uri, targetFrame)` | Open a URI; target frame strings: `HyperlinkTargetFrame.BLANK`, `SELF`, `PARENT`, `TOP` (`"_blank"`...) |
| `createEmail(address)`, `createEmail(address, subject)` | `mailto:` link; read back as a `UriHyperlinkAction` with `mailto:info@example.com?subject=Product%20question` (URL-encoded) and target frame `null` |
| `createSlideJump(slide)` | Go to a slide of the same presentation |
| `getNextSlide()`, `getPreviousSlide()`, `getFirstSlide()`, `getLastSlide()`, `getLastViewedSlide()`, `getEndShow()` | Slide show navigation |

- **These are static methods, not fields** (`HyperlinkAction.getNextSlide()`, not `HyperlinkAction.NextSlide`). The action classes have no public constructors.
- Remove a hyperlink with `shape.setHyperlink(null)`. Clicking does nothing in the editor; start the slide show to test.
- `OfficeHyperlink`, `HyperlinkTargetFrame`, `UriHyperlinkAction`, `UnsupportedHyperlinkAction` are in `com.devexpress.docs.office`; `HyperlinkAction`, `SlideHyperlinkAction`, `SlideShowHyperlinkAction` are in `com.devexpress.docs.presentation`.
- PDF export keeps `http`, `https`, `mailto` and slide links; last-viewed-slide and end-show links are dropped. Text run hyperlinks: [text.md](text.md#text-hyperlinks).

### Read Shape Hyperlinks

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class ReadShapeHyperlinks {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("hyperlinks.pptx")))) {
            for (Slide slide : presentation.getSlides()) {
                for (ShapeBase shape : slide.getShapes()) {
                    OfficeHyperlink link = shape.getHyperlink();
                    if (link == null)
                        continue;
                    OfficeHyperlinkAction action = link.getAction();
                    String text;
                    if (action instanceof UriHyperlinkAction uri)
                        text = "opens " + uri.getUri() + " (frame " + uri.getTargetFrame() + ")";
                    else if (action instanceof SlideHyperlinkAction jump)
                        text = "goes to slide " + (presentation.getSlides().indexOf(jump.getTargetSlide()) + 1);
                    else if (action instanceof SlideShowHyperlinkAction show)
                        text = "slide show action " + show.getJump();     // SlideShowJump.NEXT, PREVIOUS, FIRST, LAST, LAST_VIEWED, END_SHOW
                    else if (action instanceof UnsupportedHyperlinkAction other)
                        text = "unsupported " + other.getRawAction() + " " + other.getRawTarget();
                    else
                        text = "unknown";
                    System.out.println("Slide " + (presentation.getSlides().indexOf(slide) + 1)
                            + ", '" + shape.getName() + "': " + text + ", tooltip '" + link.getToolTip() + "'");
                }
            }
        }
    }
}
```

`getToolTip()` returns an empty string, not `null`, when no tooltip was set. `UnsupportedHyperlinkAction` (macros, programs) is kept on save. To strip restricted hyperlinks while loading untrusted files, use the security loading options (`setRestrictedHyperlinkRemovalMode`).

## API Reference

| Type | Key members |
|---|---|
| `ShapeBase` | `get/setName`, `get/setX/Y/Width/Height`, `get/setHyperlink`, `get/setAlternativeText`, `setDecorative`, `deepClone()` |
| `StyledShapeBase` | `get/setEffects`, `get/setRotationAngle`, `get/setFlipType`, `get/setStyle` (`ShapeStyle`) |
| `FilledShape` (`Shape`, `PictureShape`) | `get/setFill`, `get/setOutline`, `get/setPlaceholderSettings` |
| `Shape` | `Shape(ShapeType[, x, y, w, h])`, `get/setTextArea`, `get/setType`, `setUseBackgroundFill`, `getLockSettings` |
| `PictureShape` | `setImage(OfficeImageBase / DXImage)`, `getImage`, `setCrop*`, `setType`, constructors with `DXImage`, `RectangleF`, or `(OfficeImageBase, x, y, w, h)` |
| `GroupShape` | `getShapes()`, `setFill` |
| `ConnectorShape` | `ConnectorShape(start, end[, type])`, `setStartShape/EndShape`, `setStart/EndShapeSiteIndex`, `setType`, `setOutline` |
| `IShapeCollection` | `find`, `findAll`, `move`, `bringToFront`, `sendToBack`, `bringForward`, `sendBackward` + `List` methods |
| `Presentation` | `getActualShapeBounds(slide, filledShape)`, `getSlideSize()` |
