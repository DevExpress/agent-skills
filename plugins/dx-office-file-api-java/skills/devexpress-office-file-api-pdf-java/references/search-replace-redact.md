# Find, Highlight, Remove, and Redact Text

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Find text on all pages or in a page range, case-sensitive or whole-word
- Highlight matches or change their font and color
- Permanently redact matches (remove the text and draw a box)
- Remove matched text, or clear text, images, and graphics in rectangular regions

## Search Results

`findText` returns `Iterable<TextSearchInfo>`, one item per page that has matches:

| `TextSearchInfo` member | Use for |
|---|---|
| `getPageIndex()` | Zero-based page index |
| `getRectangles()` | `Iterable<OrientedRectangle>` of all matches on the page: highlights, redaction |
| `getMatches()` | `List<TextMatchInfo>`, one per match; each has `getRectangles()` and `getMatchFragments()` (`getText()`, `getRectangle()`) |
| `getGroups()` | `List<TextMatchGroup>`, one per text fragment that contains matches: formatting |

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class FindText {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            TextSearchOptions options = new TextSearchOptions(true, true);   // matchCase, wholeWordOnly
            int last = document.getPages().size() - 1;
            for (TextSearchInfo result : document.findText("DevExpress", options, 0, last))
                System.out.println("Page " + (result.getPageIndex() + 1) + ": " + result.getMatches().size() + " match(es)");
        }
    }
}
```

`findText(text)` searches all pages, case-insensitive. The search reads the text that a viewer can copy; text drawn as images (scans) is not found.

## Highlight Matches

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class HighlightText {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (TextSearchInfo result : document.findText("invoice")) {
                for (TextMatchInfo match : result.getMatches()) {
                    TextMarkupAnnotation highlight = new TextMarkupAnnotation(match.getRectangles());
                    highlight.setType(TextMarkupAnnotationType.HIGHLIGHT);   // UNDERLINE, SQUIGGLY, STRIKE_OUT
                    highlight.setColor(PdfColor.getYellow());
                    document.getPages().get(result.getPageIndex()).getAnnotations().add(highlight);
                }
            }
            try (OutputStream output = Files.newOutputStream(Path.of("highlighted.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

One annotation per match lets reviewers delete highlights individually; `new TextMarkupAnnotation(result.getRectangles())` creates one annotation for all matches on the page.

## Change the Formatting of Matches

Split each fragment at the match boundaries, format the matched parts, and replace the fragment:

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class FormatMatches {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (TextSearchInfo result : document.findText("DevExpress", new TextSearchOptions(true, true))) {
                Page page = document.getPages().get(result.getPageIndex());
                for (TextMatchGroup group : result.getGroups()) {
                    TextFragment[][] matched = new TextFragment[1][];
                    TextFragment[][] notMatched = new TextFragment[1][];
                    TextFragment[] parts = group.getFragment().split(group, matched, null, notMatched, null);
                    for (TextFragment part : matched[0]) {
                        part.setFont(new TextFont("Arial", TextFontStyle.BOLD));
                        part.setForegroundFill(Fill.createSolid(PdfColor.getRed()));
                    }
                    page.getFragments().replace(group.getFragment(), parts);
                }
            }
            try (OutputStream output = Files.newOutputStream(Path.of("formatted.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Redact Text

`applyRedaction` permanently removes the text, images, and graphics under the redaction area and draws the fill. It cannot be undone; save to a new file. Call `PdfRenderingSettings.setUseExternalDctDecoder(false)` first: on a page with a JPEG image, redaction otherwise throws `libturbojpeg native library is not available` ([getting-started.md](getting-started.md#jpeg-images-inside-pdf-files)).

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfRenderingSettings;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class RedactAccounts {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (TextSearchInfo result : document.findText("DE89 3704 0044 0532 0130 00")) {
                List<RedactionAnnotation> redactions = new ArrayList<>();
                for (TextMatchInfo match : result.getMatches()) {
                    RedactionAnnotation redaction = new RedactionAnnotation(match.getRectangles());
                    redaction.setFillColor(PdfColor.getBlack());
                    redaction.setOverlayText("REDACTED");
                    TextAppearance appearance = new TextAppearance();
                    appearance.setFill(SolidFill.getWhite());
                    appearance.setFontSize(0);                 // 0 = fit the box
                    redaction.setTextAppearance(appearance);
                    redactions.add(redaction);
                }
                document.applyRedaction(result.getPageIndex(), redactions.toArray(new RedactionAnnotation[0]));
            }
            SaveOptions saveOptions = new SaveOptions();
            saveOptions.setSaveMode(SaveMode.REWRITE);   // see "Signed input files" below
            try (OutputStream output = Files.newOutputStream(Path.of("redacted.pdf"))) {
                document.save(output, saveOptions);
            }
        }
    }
}
```

**Signed input files**: the default `SaveMode.AUTO` silently drops redaction and `removeText` on a signed file, so the text stays in the output. Save with `SaveMode.REWRITE`, as above: it removes the existing signatures, which no longer match the content anyway. Sign the redacted file again if it must stay signed ([digital-signatures.md](digital-signatures.md#save-signed-documents)).

**Wrong ways** (the text stays in the file and can still be copied or found):
- a black `PathFragment` rectangle over the text;
- a `RedactionAnnotation` added to `page.getAnnotations()` without `applyRedaction` (this only marks the area for review; apply it later with `applyRedaction(pageIndex, annotation)`).

To find text by pattern (account numbers, e-mails), extract candidates first: search for a fixed prefix, or read the page text from `findText` results and the fragments, then redact each exact match.

## Remove Text

`removeText` deletes matched text without drawing anything:

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class RemoveText {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            document.removeText("INTERNAL USE ONLY");                                   // all pages
            document.removeText(document.findText("Draft", new TextSearchOptions(true, true)));
            SaveOptions saveOptions = new SaveOptions();
            saveOptions.setSaveMode(SaveMode.REWRITE);   // a signed input would otherwise keep the text
            try (OutputStream output = Files.newOutputStream(Path.of("cleaned.pdf"))) {
                document.save(output, saveOptions);
            }
        }
    }
}
```

## Clear Rectangular Regions

`clearContent(pageIndex, regions, clearText, clearImages, clearGraphics)` removes content inside rectangles, for example a logo or a signature image:

```java
List<OrientedRectangle> regions = List.of(new OrientedRectangle(400, 750, 150, 60, 0));   // x, y, width, height, angle
document.clearContent(0, regions, true, true, true);
```

## API Reference

| Member | Description |
|---|---|
| `findText(String[, TextSearchOptions][, startPage[, endPage]])` | Find text; returns `Iterable<TextSearchInfo>` |
| `new TextSearchOptions(matchCase, wholeWordOnly)` | Search options |
| `new RedactionAnnotation(Iterable<OrientedRectangle> | OrientedRectangle... | RectangleF)` | Redaction area |
| `setFillColor`, `setOverlayText`, `setRepeatText`, `setTextJustification`, `setTextAppearance` | Redaction look |
| `applyRedaction(pageIndex, RedactionAnnotation...)` | Apply permanently |
| `removeText(String | Iterable<TextSearchInfo>)` | Remove text |
| `clearContent(pageIndex, List<OrientedRectangle>, text, images, graphics)` | Clear regions |
| `TextFragment.split(group, matched, null, notMatched, null)`, `getFragments().replace(old, parts...)` | Format matches |
