# Merge, Split, Extract Content, and Search Text

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Copy slides from one presentation into another, or merge several files into one
- Make copied slides use the target's master instead of their own
- Split a presentation into several files (by index, or one file per slide)
- Extract all text (shapes, tables, groups, speaker notes) in reading order, or one paragraph of a named shape
- Save all pictures of a presentation as image files
- Find, replace, remove, or highlight text across the whole presentation or one slide

## How Copying Slides Works
- `targetPresentation.getSlides().add(slide)` / `add(index, slide)` accepts a slide from another presentation. **The source slide master, its layouts, and its theme are copied with it**: the copied slide keeps its layout, look, notes, and pictures. A second master appears in `target.getSlideMasters()` (also when both files use an identical "Office Theme" master).
- The target slide size wins. Content of a bigger source slide keeps its coordinates and can extend past the slide edge (see `resizeSlides` in [slides.md](slides.md#slide-size-and-orientation)).
- **`add(sourceSlide)` without `deepClone()` puts the same `Slide` object into both presentations**: the source still lists it, and an edit to the added slide also changes the source. Adding the same object again moves it to the end instead of adding a copy. **Call `deepClone()`** when the source stays in use or you need the slide twice. Without `deepClone()` the target can still be saved after the source is closed.

## Copy a Slide from Another Presentation
```java
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;

public class CopySlide {
    public static void main(String[] args) throws Exception {
        try (Presentation source = new Presentation(Files.readAllBytes(Path.of("second.pptx")));
             Presentation target = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Slide copy = source.getSlides().get(1).deepClone();
            target.getSlides().add(0, copy);                 // insert as the first slide

            System.out.println("Layout of the copy: " + copy.getLayout().getName());
            try (OutputStream output = Files.newOutputStream(Path.of("target.pptx"))) {
                target.save(output);
            }
        }
    }
}
```

## Merge Several Presentations
```java
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;
import java.util.*;

public class MergePresentations {
    public static void main(String[] args) throws Exception {
        List<Path> files = List.of(Path.of("input.pptx"), Path.of("second.pptx"));
        try (Presentation merged = new Presentation()) {
            merged.getSlides().clear();                       // remove the default blank slide
            for (Path file : files) {
                try (Presentation source = new Presentation(Files.readAllBytes(file))) {
                    for (Slide slide : source.getSlides())
                        merged.getSlides().add(slide.deepClone());
                }
            }
            try (OutputStream output = Files.newOutputStream(Path.of("merged.pptx"))) {
                merged.save(output);
            }
            int masters = 0;
            for (SlideMaster m : merged.getSlideMasters()) masters++;
            System.out.println(merged.getSlides().size() + " slides, " + masters + " masters");
        }
    }
}
```
`new Presentation()` keeps its own default master even when no slide uses it; `getSlideMasters()` has no `size()`, count with a loop. To merge into the first file instead (keeping its master as the first one), open that file as the target.

## Use the Target Master for Copied Slides
To make copied slides look like the target ("use destination theme"), point each copy to the target layout of the same type, then remove the master that came with the copies.
```java
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;
import java.util.*;

public class MergeUseTargetMaster {
    public static void main(String[] args) throws Exception {
        try (Presentation target = new Presentation(Files.readAllBytes(Path.of("input.pptx")));
             Presentation source = new Presentation(Files.readAllBytes(Path.of("second.pptx")))) {
            SlideMaster targetMaster = target.getSlideMasters().get(0);
            for (Slide slide : source.getSlides()) {
                Slide copy = slide.deepClone();
                target.getSlides().add(copy);
                copy.setLayout(targetMaster.getLayouts().getOrCreate(copy.getLayout().getLayoutType()));
            }

            // Remove masters that no slide uses any more.
            Set<SlideLayout> used = Collections.newSetFromMap(new IdentityHashMap<>());
            for (Slide s : target.getSlides()) used.add(s.getLayout());
            List<SlideMaster> unused = new ArrayList<>();
            for (SlideMaster master : target.getSlideMasters()) {
                boolean inUse = false;
                for (SlideLayout layout : master.getLayouts()) inUse |= used.contains(layout);
                if (!inUse) unused.add(master);
            }
            for (SlideMaster master : unused) target.getSlideMasters().remove(master);

            try (OutputStream output = Files.newOutputStream(Path.of("merged-target-look.pptx"))) {
                target.save(output);
            }
        }
    }
}
```
Placeholders follow the new layout; shapes with explicit formatting keep it. Collect masters to remove first, then remove them: do not remove while iterating `getSlideMasters()`.

## Split a Presentation
Move slides from index `splitIndex` on into a new presentation. The moved slides bring their master; remove the new presentation's unused default master after the move.
```java
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;

public class SplitPresentation {
    public static void main(String[] args) throws Exception {
        try (Presentation source = new Presentation(Files.readAllBytes(Path.of("input.pptx")));
             Presentation secondPart = new Presentation()) {
            secondPart.getSlides().clear();
            SlideMaster defaultMaster = secondPart.getSlideMasters().get(0);
            int splitIndex = 2;
            while (source.getSlides().size() > splitIndex) {
                Slide slide = source.getSlides().get(splitIndex);
                secondPart.getSlides().add(slide);
                source.getSlides().remove(splitIndex);
            }
            secondPart.getSlideMasters().remove(defaultMaster);

            Files.createDirectories(Path.of("output"));
            try (OutputStream output = Files.newOutputStream(Path.of("output", "part1.pptx"))) { source.save(output); }
            try (OutputStream output = Files.newOutputStream(Path.of("output", "part2.pptx"))) { secondPart.save(output); }
        }
        try (Presentation check = new Presentation(Files.readAllBytes(Path.of("output", "part2.pptx")))) {
            System.out.println("part2 slides: " + check.getSlides().size() + ", layout: " + check.getSlides().get(0).getLayout().getName());
        }
    }
}
```
One file per slide:
```java
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;

public class SlidePerFile {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("slides"));
        try (Presentation source = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            for (int i = 0; i < source.getSlides().size(); i++) {
                try (Presentation single = new Presentation()) {
                    single.getSlides().clear();
                    SlideMaster defaultMaster = single.getSlideMasters().get(0);
                    single.getSlides().add(source.getSlides().get(i).deepClone());
                    single.getSlideMasters().remove(defaultMaster);
                    try (OutputStream output = Files.newOutputStream(Path.of("slides", "slide-" + (i + 1) + ".pptx"))) {
                        single.save(output);
                    }
                }
            }
        }
    }
}
```

## Extract All Text in Reading Order
`getShapes()` order is z-order, not reading order. **Placeholders that inherit their position from the layout report `getX()`/`getY()` as `0`**: sort by `presentation.getActualShapeBounds(slide, shape)` (takes `FilledShape`: `Shape`, `PictureShape`, ...) instead. Group shapes and tables are not `Shape`: handle them separately.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.RectangleF;
import java.nio.file.*;
import java.util.*;

public class ExtractText {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            StringBuilder out = new StringBuilder();
            int number = 1;
            for (Slide slide : presentation.getSlides()) {
                out.append("--- Slide ").append(number++).append(" ---\n");
                List<ShapeBase> shapes = new ArrayList<>(slide.getShapes());
                shapes.sort(Comparator.comparingDouble((ShapeBase s) -> top(presentation, slide, s))
                        .thenComparingDouble(s -> left(presentation, slide, s)));
                for (ShapeBase shape : shapes) appendText(shape, out);
                NotesSlide notes = slide.getNotes();
                if (notes != null && !notes.getTextArea().getText().isBlank())
                    out.append("[Notes] ").append(notes.getTextArea().getText().replace('\r', '\n')).append('\n');
            }
            System.out.print(out);
        }
    }

    static void appendText(ShapeBase shape, StringBuilder out) {
        if (shape instanceof Shape s && s.getTextArea() != null) {
            PlaceholderSettings ph = s.getPlaceholderSettings();
            if (ph != null && (ph.getType() == PlaceholderType.SLIDE_NUMBER || ph.getType() == PlaceholderType.DATE_AND_TIME)) return;
            String text = s.getTextArea().getText();
            if (!text.isBlank()) out.append(text.replace('\r', '\n')).append('\n');
        } else if (shape instanceof Table table) {
            for (TableRow row : table.getRows()) {
                List<String> cells = new ArrayList<>();
                for (int c = 0; c < row.getCount(); c++) cells.add(row.get(c).getTextArea().getText());
                out.append(String.join(" | ", cells)).append('\n');
            }
        } else if (shape instanceof GroupShape group) {
            for (ShapeBase child : group.getShapes()) appendText(child, out);
        }
    }

    static double top(Presentation p, Slide slide, ShapeBase s) {
        return s instanceof FilledShape f ? p.getActualShapeBounds(slide, f).getY() : s.getY();
    }

    static double left(Presentation p, Slide slide, ShapeBase s) {
        return s instanceof FilledShape f ? p.getActualShapeBounds(slide, f).getX() : s.getX();
    }
}
```
- `TextArea.getText()` joins paragraphs with `"\r"`; it returns `""` (not `null`) for an empty shape.
- `NotesSlide.getTextArea()` is the notes body. Iterating `notes.getShapes()` instead also returns the slide number placeholder text (for example `"1"`); skip `PlaceholderType.SLIDE_NUMBER` there.
- Charts and SmartArt-like graphics are not extracted by this code.

## Extract One Paragraph of a Named Shape
```java
Slide second = presentation.getSlides().get(1);
second.getShapes().get(1).setName("Content Placeholder 2");   // demo only: files saved by PowerPoint already have names
String shapeName = "Content Placeholder 2";
int paragraphIndex = 0;
Shape shape = second.getShapes().find(Shape.class, s -> shapeName.equals(s.getName()));
String paragraphText = "";
if (shape != null && shape.getTextArea() != null) {
    ITextParagraphCollection paragraphs = shape.getTextArea().getParagraphs();
    if (paragraphIndex < paragraphs.size()) paragraphText = paragraphs.get(paragraphIndex).getText();
}
System.out.println("[" + paragraphText + "]");
```
`find(Class<T>, Function<T, Boolean>)` returns the first match or `null`; `findAll` returns an `Iterable<T>`. Shapes you create have an empty name until you call `setName`.

## Extract Pictures
`PictureShape.getImage()` returns `OfficeImageBase`. Embedded images are `com.devexpress.docs.OfficeImage` (`getType()` = `OfficeImageType.IMAGE`); linked images (`OfficeImageType.URI`) have no pixels to save, so check with `instanceof` instead of casting.
```java
import com.devexpress.docs.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.drawing.DXImageFormat;
import java.nio.file.*;
import java.util.*;

public class ExtractPictures {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Path outputDir = Files.createDirectories(Path.of("pictures"));
            int index = 0;
            for (Slide slide : presentation.getSlides()) {
                List<PictureShape> pictures = new ArrayList<>();
                collectPictures(slide.getShapes(), pictures);
                pictures.sort(Comparator.comparingDouble(PictureShape::getY).thenComparingDouble(PictureShape::getX));
                for (PictureShape picture : pictures) {
                    if (picture.getImage() instanceof OfficeImage image) {
                        image.getDXImage().save(outputDir.resolve("picture-" + index++ + ".png").toString(), DXImageFormat.getPng());
                    }
                }
            }
            System.out.println(index + " pictures saved");
        }
    }

    static void collectPictures(Iterable<ShapeBase> shapes, List<PictureShape> result) {
        for (ShapeBase shape : shapes) {
            if (shape instanceof PictureShape picture) result.add(picture);
            else if (shape instanceof GroupShape group) collectPictures(group.getShapes(), result);
        }
    }
}
```
`DXImage.save(String path, DXImageFormat)` and `save(OutputStream, DXImageFormat)` convert the format; `DXImageFormat.getPng()`, `getJpeg()`, `getBmp()`, ... `getDXImage().getImageFormat()` tells the stored format. To add pictures, see [shapes.md](shapes.md#picture-shapes).

## Search and Replace Text
`Presentation` and `Slide` have the same search methods. Search scope: text in shapes, table cells, custom text of chart titles and data labels, and speaker notes. **Shapes inside group shapes are not searched** (process `GroupShape.getShapes()` with the `TextArea` methods yourself).
```java
TextSearchOptions options = new TextSearchOptions();   // defaults: matchCase = false, wholeWordOnly = false
options.setMatchCase(true);
options.setWholeWordOnly(true);

List<TextSearchInfo> results = presentation.findText("Revenue", options);
for (TextSearchInfo result : results) {
    OfficeTextArea area = result.getTextArea();         // TextArea, CellTextArea, ...
    for (TextRange range : result.getTextRanges())
        System.out.println(area.getText().substring(range.getStart(), range.getStart() + range.getLength()));
}

TextProperties highlight = new TextProperties();
highlight.setBold(true);
highlight.setFill(new SolidFill(Color.getOrange()));
presentation.modifyTextProperties(results, highlight);  // format all matches

presentation.replaceText("Quarterly", "Annual", options); // all slides
slide.replaceText("Review", "Report");                    // one slide, default options
presentation.removeText(presentation.findText("Draft"));  // delete matches
```
| Method (on `Presentation` and `Slide`) | Result |
|---|---|
| `findText(String)`, `findText(String, TextSearchOptions)` | `List<TextSearchInfo>`: one entry per text area with `getTextArea()` and `getTextRanges()` (`TextRange.getStart()`, `getLength()`, in characters of `getText()`) |
| `replaceText(String old, String new)`, `replaceText(old, new, TextSearchOptions)` | Replaces all matches; **`old` null or empty throws `ArgumentException`** |
| `replaceText(List<TextSearchInfo>, String)` | Replaces found ranges |
| `removeText(List<TextSearchInfo>)` | Deletes found ranges |
| `modifyTextProperties(List<TextSearchInfo>, TextProperties)` | Formats found ranges |

Matches that span runs with different formatting are found and replaced; the new text takes the format of the first run. Search results are positions: run `findText` again after you change the text. For one shape, `shape.getTextArea()` has `findText`/`replaceText`/`removeText`/`modifyTextProperties` with `TextRange` lists.

### Trap: a match at the end of a paragraph merges the next paragraph
**When a match ends a paragraph that is not the last one, `replaceText` and `removeText` join the next paragraph into it** (`"Alpha END" + "Beta"` becomes one paragraph `"Alpha XBeta"`, saved that way). This happens with every overload on `Presentation`, `Slide`, and `TextArea`, with or without options, and with `replaceText(List, ...)`. Matches in the middle or at the start of a paragraph, and matches at the end of the last paragraph, are safe. Workaround: put an invisible marker at the end of each non-last paragraph, replace, then remove the markers.
```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import java.io.*;
import java.nio.file.*;
import java.util.*;

public class SafeReplace {
    static final String MARK = "⁣";   // INVISIBLE SEPARATOR, not expected in real text

    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            Slide slide = presentation.getSlides().get(1);
            Shape body = (Shape) slide.getShapes().get(1);
            body.getTextArea().setText("Revenue grew 12% in Q3\rCosts fell in Q3\rOutlook for Q3");

            TextSearchOptions options = new TextSearchOptions();
            options.setWholeWordOnly(true);
            replaceKeepingParagraphs(presentation, "Q3", "Q4", options);

            System.out.println(body.getTextArea().getParagraphs().size() + " paragraphs: "
                    + body.getTextArea().getText().replace("\r", " | "));
            try (OutputStream output = Files.newOutputStream(Path.of("replaced.pptx"))) {
                presentation.save(output);
            }
        }
    }

    static void replaceKeepingParagraphs(Presentation presentation, String oldText, String newText, TextSearchOptions options) {
        Set<OfficeTextArea> areas = Collections.newSetFromMap(new IdentityHashMap<>());
        for (TextSearchInfo info : presentation.findText(oldText, options)) areas.add(info.getTextArea());
        for (OfficeTextArea area : areas) {
            ITextParagraphCollection paragraphs = area.getParagraphs();
            for (int i = 0; i < paragraphs.size() - 1; i++) paragraphs.get(i).getRuns().add(new TextRun(MARK));
        }
        presentation.replaceText(oldText, newText, options);
        for (OfficeTextArea area : areas) {
            for (TextParagraph paragraph : area.getParagraphs()) {
                ITextRunCollection runs = paragraph.getRuns();
                for (int i = runs.size() - 1; i >= 0; i--) {
                    if (runs.get(i) instanceof TextRun run && run.getText().contains(MARK)) {
                        String rest = run.getText().replace(MARK, "");
                        if (rest.isEmpty()) runs.remove(i); else run.setText(rest);
                    }
                }
            }
        }
    }
}
```
Prints `3 paragraphs: Revenue grew 12% in Q4 | Costs fell in Q4 | Outlook for Q4`. Without the helper, the same call leaves 1 paragraph. For a single run you can also edit the run text directly: `run.setText(run.getText().replace(old, new))` (keeps the run format, does not find matches split across runs).

## API Reference
| Type | Key members |
|---|---|
| `ISlideCollection` (`getSlides()`) | `add(Slide)`, `add(int, Slide)`, `remove(int)`, `clear()`, `move(int, int)`, `size()` |
| `Slide` | `deepClone()`, `getLayout()`, `setLayout(SlideLayout)`, `getNotes()`, `findText`, `replaceText`, `removeText`, `modifyTextProperties` |
| `ISlideMasterCollection` (`getSlideMasters()`) | `get(int)`, `remove(SlideMaster)`, `removeAt(int)`, iteration (no `size()`) |
| `Presentation` | `getActualShapeBounds(Slide, FilledShape)`, `findText`, `replaceText`, `removeText`, `modifyTextProperties` |
| `TextSearchOptions` | `setMatchCase(boolean)`, `setWholeWordOnly(boolean)` |
| `TextSearchInfo` | `getTextArea()`, `getTextRanges()` |
| `PictureShape` | `getImage()` → `OfficeImageBase` (`OfficeImage.getDXImage()`) |
