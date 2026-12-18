# Java Conventions of the Presentation API

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Write code from a .NET `DevExpress.Docs.Presentation` sample or from memory of the .NET API
- Find the Java name of a property, enum value, preset, or color
- Find shapes of a type with a condition, or avoid name clashes with `java.awt`

The Java API is generated from the .NET API. Classes have the same names, but members follow Java conventions. When a name is not in this skill, check the class before you use it: the compiler error lists the candidates, and `javap -cp <classpath> com.devexpress.docs.presentation.<Class>` (or `com.devexpress.docs.office.<Class>`) prints every public member.

## Packages

| Package | Contains |
|---|---|
| `com.devexpress.docs.presentation` | `Presentation`, `Slide`, `SlideMaster`, `SlideLayout`, `Shape`, `PictureShape`, `Table`, `Chart`, `ChartEx`, options, enums |
| `com.devexpress.docs.presentation.exports` | `PdfExportOptions` |
| `com.devexpress.docs.office` | Shared Office model: `TextArea`, `TextParagraph`, `TextRun`, `ShapeType`, fills, outlines, effects, chart views, series, axes |
| `com.devexpress.docs` | `OfficeColor`, `SchemeColors`, `OfficeImage` |
| `com.devexpress.system.drawing` | `Color`, `RectangleF`, `PointF`, `SizeF` |
| `com.devexpress.drawing` | `DXImage`, `DXImageFormat`, `DXFontRepository` |

**Do not import `java.awt.*`**: `java.awt.Shape`, `java.awt.TextArea`, and `java.awt.Color` clash with `com.devexpress.docs.presentation.Shape`, `com.devexpress.docs.office.TextArea`, and `com.devexpress.system.drawing.Color` (`reference to Shape is ambiguous`). Import single AWT classes when you need them, or write the full name.

## Names

| .NET | Java |
|---|---|
| `presentation.Slides`, `slide.Shapes` | `presentation.getSlides()`, `slide.getShapes()` |
| `presentation.Slides.Count`, `presentation.Slides[0]` | `presentation.getSlides().size()`, `presentation.getSlides().get(0)` |
| `shape.TextArea.Text = "x"` | `shape.getTextArea().setText("x")` |
| `slide.Visible = false` | `slide.setVisible(false)` |
| `cell.IsMergedHorizontally` | `cell.getIsMergedHorizontally()` (not `isMergedHorizontally()`) |
| `slide.Clone()` | `slide.deepClone()` |
| `new Shape(ShapeType.Rectangle, x, y, w, h)` | `new Shape(ShapeType.getRectangle(), x, y, w, h)` |
| `UnderlineStyle.Automatic`, `TextBulletColor.UseTextSettings` | `UnderlineStyle.getAutomatic()`, `TextBulletColor.getUseTextSettings()` |
| `SlideLayoutType.TitleOnly` | `SlideLayoutType.TITLE_ONLY` |
| `PlaceholderType.CenteredTitle` | `PlaceholderType.CENTERED_TITLE` |
| `DocumentFormat.Pptx` | `DocumentFormat.PPTX` |
| `Color.Red`, `Color.FromArgb(0, 112, 192)` | `Color.getRed()`, `Color.fromArgb(0, 112, 192)` (`com.devexpress.system.drawing.Color`) |
| `new OfficeColor(Color.Red)`, `new OfficeColor(SchemeColors.Accent1)` | `new OfficeColor(Color.getRed())`, `new OfficeColor(SchemeColors.ACCENT_1)` |
| `new SolidFill(Color.Red)` | `new SolidFill(Color.getRed())` |
| `DXImage.FromStream(stream)` | `DXImage.fromStream(stream)` |
| `slide.Shapes.Find<Shape>(s => s.Name == "Logo")` | `slide.getShapes().find(Shape.class, s -> "Logo".equals(s.getName()))` |
| `using (var p = new Presentation())` | `try (Presentation p = new Presentation())` |
| `new TextArea { Text = "x" }` | `TextArea a = new TextArea(); a.setText("x");` or `new TextArea("x")` |

Enum constants are `UPPER_SNAKE_CASE`; `toString()` prints the .NET name (`TITLE_ONLY` prints `TitleOnly`). Presets and special values on struct-like types are usually static getters: `ShapeType.getRectangle()`, `UnderlineStyle.getAutomatic()`, `TextBulletColor.getUseTextSettings()`. Some are static fields: `TextBulletFont.AUTOMATIC`, `TextBulletSize.USE_TEXT_SETTINGS`. Check with `javap` when a name does not compile.

## Collections

Slide, shape, table row and column, and most other collections implement `java.util.List`. Use `add`, `add(index, item)`, `remove(item)`, `remove(index)`, `get`, `size`, `indexOf`, `clear`, and a for-each loop. For the first and last item use `get(0)` and `get(size() - 1)`: `getFirst()` and `getLast()` exist only on Java 21 and later.

Collection helpers:

| Collection | Helpers |
|---|---|
| `ISlideCollection` | `move(slide, index)`, `move(from, to)` |
| `IShapeCollection` | `find(Class<T>, Function<T, Boolean>)`, `findAll(Class<T>, Function<T, Boolean>)` (returns `Iterable<T>`), `move`, `bringToFront`, `sendToBack`, `bringForward`, `sendBackward` |
| `ISlideLayoutCollection` | `get(SlideLayoutType)`, `getOrCreate(SlideLayoutType)` |

```java
// Find a shape by name, and every picture on the slide
Shape title = slide.getShapes().find(Shape.class,
        s -> s.getPlaceholderSettings() != null
                && s.getPlaceholderSettings().getType() == PlaceholderType.CENTERED_TITLE);
for (PictureShape picture : slide.getShapes().findAll(PictureShape.class, p -> true))
    System.out.println(picture.getName());
System.out.println(title != null ? title.getTextArea().getText() : "no title");
```

`find` returns `null` when nothing matches. `getPlaceholderSettings()` is `null` for shapes that are not placeholders. To test the type of an element yourself, use `instanceof` with a pattern: `if (shapeBase instanceof Shape shape) { ... }` (Java 16+). Pattern matching in `switch` needs Java 21; use `if`/`else if` chains on Java 17.

## Streams, Channels, and Resources

- `Presentation` implements `AutoCloseable`. Use try-with-resources.
- Constructors, `save`, and `exportToPdf` accept `InputStream`/`OutputStream`, `ReadableByteChannel`/`WritableByteChannel`, and (to load) `byte[]`.
- **`Presentation` does not close the input stream or channel.** Close it yourself; on Windows an open stream keeps the file locked.
- Declare `throws Exception` (or handle `IOException`) in methods that open files.
- `DXImage` (pictures, exported images) also implements `AutoCloseable`.

## Common Compiler Errors

| Error | Fix |
|---|---|
| `reference to Shape is ambiguous` (or `TextArea`, `Color`) | Remove `import java.awt.*;` or use the full class name |
| `cannot find symbol: variable Rectangle` on `ShapeType` | `ShapeType.getRectangle()` |
| `cannot find symbol: variable AUTOMATIC` on `UnderlineStyle` | `UnderlineStyle.getAutomatic()` |
| `cannot find symbol: variable Title` on `SlideLayoutType` | `SlideLayoutType.TITLE` |
| `cannot find symbol: method getFirst()` | `get(0)` (Java 17) |
| `incompatible types: ... cannot be converted to Boolean` in `find` | The lambda must return a `boolean` expression for the class you pass: `find(Shape.class, s -> ...)` |
| `patterns in switch statements are a preview feature` | Use `instanceof` patterns in `if` statements on Java 17 |
