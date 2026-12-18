# Java Conventions of the PDF Document API

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Write code from a .NET `DevExpress.Docs.Pdf` sample or from memory of the .NET API
- Find the Java name of a property, enum value, color, or collection method
- Call an overload that has an out parameter in .NET

The Java API is generated from the .NET API. Classes have the same names, but members follow Java conventions. When a name is not in this skill, check the class before you use it: the compiler error lists the candidates, and `javap -cp <classpath> com.devexpress.docs.pdf.<Class>` prints every public member.

## Packages

| Package | Contains |
|---|---|
| `com.devexpress.docs.pdf` | `PdfDocument`, `Page`, fragments, annotations, fields, options, enums |
| `com.devexpress.system.drawing` | `PointF`, `RectangleF`, `SizeF` |
| `com.devexpress.drawing` | `DXImage`, `DXImageFormat`, `DXStringFormat`, `DXStringAlignment`, `DXFontRepository` |
| `com.devexpress.drawing.printing` | `DXPaperKind` |
| `com.devexpress.pdf` | `PdfRenderingSettings`, `PdfIncorrectPasswordException` |

Do not use `java.awt.geom.Rectangle2D`, `java.awt.Point`, or `java.awt.Color` with this API.

## Names

| .NET | Java |
|---|---|
| `doc.Pages`, `page.Annotations`, `doc.Fields` | `doc.getPages()`, `page.getAnnotations()`, `doc.getFields()` |
| `fragment.Text = "x"` | `fragment.setText("x")` |
| `field.IsSigned`, `result.IsValid` | `field.getIsSigned()`, `result.getIsValid()` (not `isSigned()`) |
| `doc.Pages.Count`, `doc.Pages[0]` | `doc.getPages().size()`, `doc.getPages().get(0)` |
| `page.Clone()` | `page.deepClone()` |
| `new TextFragment { Text = "x", FontSize = 12 }` | `TextFragment t = new TextFragment(); t.setText("x"); t.setFontSize(12);` |
| `EncryptionAlgorithm.AES256` | `EncryptionAlgorithm.AES_256` |
| `DocumentPrintPermissions.NotAllowed` | `DocumentPrintPermissions.NOT_ALLOWED` |
| `PdfACompatibility.PdfA3b` | `PdfACompatibility.PDF_A3B` |
| `PageRotationAngle.Clockwise90` | `PageRotationAngle.CLOCKWISE_90` |
| `TextFontStyle.Bold` | `TextFontStyle.BOLD` |
| `PdfColor.Red`, `SolidFill.White` | `PdfColor.getRed()`, `SolidFill.getWhite()` |
| `DXImageFormat.Png` | `DXImageFormat.getPng()` |
| `RubberStampAnnotationIconName.Draft` | `RubberStampAnnotationIconName.Draft` (static field, not an enum) |
| `bookmark.ActionTarget` | `bookmark.getActionTarget()` / `setActionTarget(new ActionTarget(page, destination))` |
| `new UriAction { Uri = "..." }` | `UriAction a = new UriAction(); a.setUri("...");` |
| `IEnumerable<TextSearchInfo>` | `Iterable<TextSearchInfo>`: use a for-each loop |
| `Func<FormField, bool>` | `java.util.function.Function<FormField, Boolean>`: `f -> f.getReadOnly()` |
| `using (var doc = ...)` | `try (PdfDocument doc = ...)` |
| `FormField.FullName` | not available; use `getName()`, or `FormFieldNameCollision.getFullName()` |

Enum constants are `UPPER_SNAKE_CASE`; `toString()` prints the .NET name (`NOT_ALLOWED` prints `NotAllowed`).

## Collections

Page, field, annotation, fragment, bookmark, and attachment collections implement `java.util.List`. Use `add`, `add(index, item)`, `remove(item)`, `remove(index)`, `get`, `size`, `indexOf`, and `clear`. For the first and last item use `get(0)` and `get(size() - 1)`: `getFirst()` and `getLast()` exist only on Java 21 and later. Some collections add helpers: `getPages().add(DXPaperKind)`, `getFields().findByName(name)`, `getBookmarks().findByTitle(title)`, `toFlatIterable()`.

Methods that return several results return `java.util.List` (`getMatches()`, `getIssues()`) or `Iterable` (`findText`, `getRectangles()`, `toFlatIterable()`). To pass an `Iterable<OrientedRectangle>` where a list is needed, copy it:

```java
List<OrientedRectangle> rectangles = new ArrayList<>();
result.getRectangles().forEach(rectangles::add);
```

## Out Parameters

A .NET out parameter becomes a one-element array plus a `Runnable` callback. Pass a new array and `null`:

```java
// .NET: TextFragment[] parts = fragment.Split(group, out TextFragment[] matched, out TextFragment[] notMatched);
TextFragment[][] matched = new TextFragment[1][];
TextFragment[][] notMatched = new TextFragment[1][];
TextFragment[] parts = fragment.split(group, matched, null, notMatched, null);
for (TextFragment part : matched[0]) { /* ... */ }

// .NET: Bookmark b = doc.Bookmarks.FindByTitle("Setup", out Bookmark parent);
Bookmark[] parent = new Bookmark[1];
Bookmark setup = document.getBookmarks().findByTitle("Setup", parent, null);
// parent[0] is null for a top-level bookmark
```

Prefer the overloads without out parameters when you do not need the extra result.

## Streams, Channels, and Resources

- `PdfDocument` and `DXImage` implement `AutoCloseable`. Use try-with-resources.
- Constructors and `save` accept `InputStream`/`OutputStream` and `ReadableByteChannel`/`WritableByteChannel`.
- `PdfDocument` does not close the input stream or channel. Close it yourself; on Windows an open stream keeps the file locked.
- Declare `throws Exception` (or handle `IOException`) in methods that open files.

## Common Compiler Errors

| Error | Fix |
|---|---|
| `cannot find symbol: method getFullName()` on `FormField` | Use `getName()` |
| `cannot find symbol: method setAction(...)` on `Bookmark` | `setActionTarget(new ActionTarget(action))` |
| `constructor UriAction cannot be applied to given types` | `new UriAction()` then `setUri(...)` |
| `cannot find symbol: variable Red` on `PdfColor` | `PdfColor.getRed()` |
| `cannot find symbol: variable AES256` | `EncryptionAlgorithm.AES_256` |
| `incompatible types: Iterable<OrientedRectangle> cannot be converted to List<OrientedRectangle>` | Copy the `Iterable` into an `ArrayList`, or use an overload that takes an `Iterable` |
| `no suitable method found for split(TextMatchGroup)` with out arguments | Use the array + `Runnable` form above |
