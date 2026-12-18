# Annotations, Watermarks, Links, and Actions

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add sticky notes, free text, highlights, stamps, shapes, links, or file attachments to pages
- Add a watermark (DRAFT, CONFIDENTIAL) to every page
- Read, remove, or flatten annotations (for example, before sending a reviewed document)
- Run an action when the document or a page opens

Annotations live in `page.getAnnotations()` (a `java.util.List<BaseAnnotation>`). Annotation rectangles use page coordinates (bottom-left origin). For highlights over found text, see [search-replace-redact.md](search-replace-redact.md#highlight-matches).

## Review Annotations

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.system.drawing.PointF;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class AddReviewAnnotations {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Page page = document.getPages().get(0);

            TextAnnotation note = new TextAnnotation(new PointF(520, 760));     // sticky note icon
            note.setTitle("Reviewer");
            note.setContent("Check the totals.");
            page.getAnnotations().add(note);

            FreeTextAnnotation comment = new FreeTextAnnotation(new RectangleF(300, 600, 220, 60));
            comment.setTitle("Reviewer");
            comment.setContent("Update this section.");
            comment.setTextJustification(TextJustification.LEFT_JUSTIFIED);
            page.getAnnotations().add(comment);

            RubberStampAnnotation stamp = new RubberStampAnnotation(
                    new RectangleF(350, 700, 180, 50), RubberStampAnnotationIconName.Approved);
            page.getAnnotations().add(stamp);

            try (OutputStream output = Files.newOutputStream(Path.of("reviewed.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

Stamp icons are static fields of `RubberStampAnnotationIconName`: `Approved`, `Draft`, `Confidential`, `Final`, `NotApproved`, `ForComment`, `TopSecret`, `Expired`, and more. Other annotation types: `SquareAnnotation`, `CircleAnnotation`, `LineAnnotation`, `PolygonAnnotation`, `InkAnnotation`, `CaretAnnotation`, `FileAttachmentAnnotation`, `SoundAnnotation`.

## Watermark on Every Page

Three options, from the simplest:

| Option | Result |
|---|---|
| `TextFragment` with transparency and rotation ([add-content.md](add-content.md#text)) | Part of the page content; found by `findText` |
| `RubberStampAnnotation` with `RubberStampAnnotationIconName.Draft` | Standard stamp; reviewers can delete it |
| `WatermarkAnnotation` with your own appearance | Watermark annotation; prints on every page, viewers can hide it |

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.system.drawing.PointF;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class AddWatermark {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (Page page : document.getPages()) {
                RectangleF bounds = page.getMediaBox();

                FormTemplate template = new FormTemplate();
                template.setBounds(bounds);
                TextFragment text = new TextFragment();
                text.setText("CONFIDENTIAL");
                text.setLocation(new PointF(100, 200));
                text.setRotationAngle(45);                     // counterclockwise: diagonal from bottom-left to top-right
                text.setFont(new TextFont("Arial", TextFontStyle.BOLD));
                text.setFontSize(72);
                text.setForegroundFill(Fill.createSolid(PdfColor.getRed(), 0.3));
                template.getFragments().add(text);

                AnnotationAppearances appearances = new AnnotationAppearances();
                appearances.setNormal(new AnnotationAppearance(template));
                WatermarkAnnotation watermark = new WatermarkAnnotation(bounds);
                watermark.setAppearance(appearances);
                page.getAnnotations().add(watermark);
            }
            try (OutputStream output = Files.newOutputStream(Path.of("watermarked.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Links

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class AddLinks {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Page first = document.getPages().get(0);

            // Link to a web page
            UriAction web = new UriAction();
            web.setUri("https://www.devexpress.com");
            LinkAnnotation webLink = new LinkAnnotation(new RectangleF(50, 50, 200, 20));
            webLink.setActionTarget(new ActionTarget(web));
            first.getAnnotations().add(webLink);

            // Link to the last page
            LinkAnnotation pageLink = new LinkAnnotation(new RectangleF(300, 50, 200, 20));
            pageLink.setActionTarget(new ActionTarget(document.getPages().get(document.getPages().size() - 1), new FitDestination()));
            first.getAnnotations().add(pageLink);

            try (OutputStream output = Files.newOutputStream(Path.of("links.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

Use `textFragment.measure().getSize()` to size a link rectangle around text you added.

## Read, Remove, and Flatten Annotations

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class FlattenReview {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("reviewed.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (int i = 0; i < document.getPages().size(); i++)
                for (BaseAnnotation annotation : document.getPages().get(i).getAnnotations())
                    System.out.println("Page " + (i + 1) + ": " + annotation.getClass().getSimpleName()
                            + " \"" + annotation.getContent() + "\"");

            // Burn stamps, highlights, and comments into the pages; keep form fields interactive
            document.flattenAnnotations(annotation -> !(annotation instanceof WidgetAnnotation));

            try (OutputStream output = Files.newOutputStream(Path.of("final.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

| Method | Flattens |
|---|---|
| `flattenAnnotations()` | All annotations, including form field widgets |
| `flattenAnnotations(int pageIndex)` | Annotations on one page |
| `flattenAnnotations(BaseAnnotation...)` | The listed annotations |
| `flattenAnnotations(Function<BaseAnnotation, Boolean>)` | Annotations that match the predicate |
| `flatten()` | All annotations and form fields |

Flattening draws the annotation appearance into the page content and removes the annotation (free text becomes page text that `findText` finds). Markup annotations (highlights, notes, stamps, free text) come with a `PopupAnnotation` in the list; it is removed with its parent. To delete annotations without drawing them, remove them from `page.getAnnotations()`.

## Document and Page Actions

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class OpenActions {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            // Open the document on the second page
            document.setOpenAction(new ActionTarget(document.getPages().get(1), new FitDestination()));

            // JavaScript when the last page opens
            JavaScriptAction script = new JavaScriptAction();
            script.setJavaScript("app.alert('You reached the last page.');");
            PageActions pageActions = new PageActions();
            pageActions.setOpened(script);
            document.getPages().get(document.getPages().size() - 1).setActions(pageActions);

            try (OutputStream output = Files.newOutputStream(Path.of("actions.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

`DocumentActions` sets JavaScript for closing, saving, and printing. PDF/A forbids JavaScript: `convertToPdfA` removes it.
