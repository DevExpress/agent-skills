# Tagged PDF (Structure Tree)

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Create an accessible (tagged) PDF for screen readers or PDF/UA
- Tag headings, paragraphs, lists, tables, and figures with alternate text
- Mark page numbers, headers, and decorations as artifacts

A tagged PDF has a structure tree (`document.getStructureTree()`) whose elements reference page content in reading order. Add content through a structure element (`element.addFragment(page, fragment)`) instead of `page.addFragment(...)`: this adds the fragment to the page and tags it.

## Create a Tagged Document

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.DXImage;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.PointF;

import java.io.*;
import java.nio.file.*;
import java.util.Locale;

public class TaggedReport {
    public static void main(String[] args) throws Exception {
        try (PdfDocument document = new PdfDocument();
             InputStream logoStream = Files.newInputStream(Path.of("logo.png"));
             DXImage logo = DXImage.fromStream(logoStream)) {
            document.getMetadata().getDocumentInfo().setTitle("Annual Report");
            document.getMetadata().getXmp().getXmpDublinCoreSchema().getTitle().add("en-US", "Annual Report");
            document.setLanguageCulture(Locale.forLanguageTag("en-US"));
            document.getMetadata().setPdfUACompatibility(PdfUACompatibility.PDF_UA_1);

            MarkInfo markInfo = new MarkInfo();
            markInfo.setMarked(true);
            document.setMarkInfo(markInfo);
            ViewerPreferences preferences = new ViewerPreferences();
            preferences.setDisplayDocTitle(true);
            document.setViewerPreferences(preferences);

            Page page = document.getPages().add(DXPaperKind.A4);
            StructureElement root = document.getStructureTree().addChildElement(Pdf17StructureType.DOCUMENT);

            TextFragment heading = new TextFragment();
            heading.setText("Annual Report 2026");
            heading.setLocation(new PointF(50, 780));
            heading.setFont(new TextFont("Arial", TextFontStyle.BOLD));
            heading.setFontSize(24);
            root.addChildElement(Pdf17StructureType.H1).addFragment(page, heading);

            TextFragment body = new TextFragment();
            body.setText("Revenue grew by 12% in 2026.");
            body.setLocation(new PointF(50, 740));
            body.setFont(new TextFont("Arial"));
            root.addChildElement(Pdf17StructureType.P).addFragment(page, body);

            StructureElement figure = root.addChildElement(Pdf17StructureType.FIGURE);
            figure.setAlternateDescription("Company logo");
            ImageFragment image = new ImageFragment(logo);
            image.setLocation(new PointF(50, 600));
            figure.addFragment(page, image);

            // Page number: an artifact, not part of the reading order
            MarkedContentGroup artifact = new MarkedContentGroup("Artifact");
            artifact.setArtifactType("Pagination");
            TextFragment pageNumber = new TextFragment();
            pageNumber.setText("Page 1");
            pageNumber.setLocation(new PointF(280, 30));
            pageNumber.setFont(new TextFont("Arial"));
            artifact.getFragments().add(pageNumber);
            page.getFragments().add(artifact);

            try (OutputStream output = Files.newOutputStream(Path.of("tagged.pdf"))) {
                document.save(output);
            }
            ValidationResult result = document.validatePdfUA(PdfUACompatibility.PDF_UA_1);
            System.out.println("PDF/UA-1 valid: " + result.getIsValid());
            result.getIssues().forEach(i -> System.out.println(i.getSeverity() + ": " + i.getMessage()));
        }
    }
}
```

## Requirements for PDF/UA

- Document title in document info and XMP, `ViewerPreferences.setDisplayDocTitle(true)`, `MarkInfo.setMarked(true)`, document language.
- Every piece of page content is either tagged (added through a structure element) or an artifact.
- Figures have alternate text (`setAlternateDescription`). Headings follow a logical order (`H1` before `H2`).
- Fonts are embedded (use real fonts, for example `TextFont("Arial")`).

## Structure Types

`Pdf17StructureType` (PDF 1.7) and `Pdf20StructureType` (PDF 2.0): `DOCUMENT`, `SECT`, `DIV`, `H1`–`H6`, `P`, `L`, `LI`, `LBL`, `L_BODY`, `TABLE`, `TR`, `TH`, `TD`, `FIGURE`, `CAPTION`, `LINK`, `SPAN`, and more. Tables need `TABLE` → `TR` → `TH`/`TD`; lists need `L` → `LI` → `LBL` + `L_BODY`.

Annotations and form widgets are tagged with `element.addAnnotation(page, annotation)` and `element.addWidget(page, widget)`.

## Read the Structure of a Tagged File

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class PrintStructure {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("tagged.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (StructureItem item : document.getStructureTree().getElements())
                print(item, 0);
        }
    }

    static void print(StructureItem item, int level) {
        if (item instanceof StructureElement element) {
            System.out.println("  ".repeat(level) + element.getDescriptor().getValue());   // "Document", "H1", "P", ...
            for (StructureItem child : element.getElements())
                print(child, level + 1);
        }
    }
}
```
