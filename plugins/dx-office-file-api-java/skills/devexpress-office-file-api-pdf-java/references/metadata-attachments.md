# Metadata, Attachments, and ZUGFeRD Invoices

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Read or change the title, author, subject, keywords, or dates of a PDF
- Read or write XMP metadata, including custom schemas
- Embed files in a PDF or extract embedded files
- Attach a ZUGFeRD / Factur-X invoice XML to a PDF invoice

## Document Properties

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;
import java.time.OffsetDateTime;

public class EditProperties {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            DocumentInfo info = document.getMetadata().getDocumentInfo();
            System.out.println("Title: " + info.getTitle() + ", author: " + info.getAuthor());

            info.setTitle("Annual Report 2026");
            info.setAuthor("Finance Department");
            info.setSubject("Results");
            info.setKeywords("report, 2026, finance");
            info.setCreatedAt(OffsetDateTime.now());
            info.getCustomProperties().put("Department", "Finance");

            try (OutputStream output = Files.newOutputStream(Path.of("properties.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

By default, `save` synchronizes document info and XMP metadata (`SaveOptions.setSyncMetadata`, `setMetadataSyncMode`) and updates the modification date (`setUpdateModifiedAt`).

## XMP Metadata

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class EditXmp {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            DocumentMetadata metadata = document.getMetadata();
            XmpMetadata xmp = metadata.getXmp();
            if (xmp == null) {
                xmp = new XmpMetadata();
                metadata.setXmp(xmp);
            }
            xmp.getXmpDublinCoreSchema().getTitle().add("en-US", "Annual Report 2026");
            xmp.getXmpDublinCoreSchema().getCreator().add("Finance Department");
            System.out.println(xmp.toXmlString());

            try (OutputStream output = Files.newOutputStream(Path.of("xmp.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

`XmpMetadata.fromStream(InputStream)` / `fromString(String)` load an XMP packet; `getCustomSchema(namespaceUri)` and `registerNamespace(prefix, uri)` add your own properties; `getXmpPdfASchema()` reads the declared PDF/A level.

## Attachments

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class Attachments {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Attachment attachment = new Attachment("data.csv", Files.readAllBytes(Path.of("data.csv")));
            attachment.setMimeType("text/csv");
            attachment.setDescription("Source data");
            attachment.setRelationship(AssociatedFileRelationship.SOURCE);
            document.getAttachments().add(attachment);

            for (Attachment existing : document.getAttachments())
                System.out.println(existing.getFileName() + " (" + existing.getData().length + " bytes)");

            try (OutputStream output = Files.newOutputStream(Path.of("with-attachment.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

To extract a file, write `attachment.getData()` to disk. To attach a file to a spot on a page, use a `FileAttachmentAnnotation` with a `FileSpecification` ([annotations.md](annotations.md)).

## ZUGFeRD / Factur-X Invoice

`attachZugferdInvoice` embeds the invoice XML as `factur-x.xml` (or the name required by the version), marks it as the alternative representation of the document, and writes the ZUGFeRD XMP schema.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class AttachZugferd {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("invoice.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            byte[] xml = Files.readAllBytes(Path.of("factur-x.xml"));
            document.attachZugferdInvoice(xml, ZugferdVersion.VERSION_2_3_2, ZugferdConformanceLevel.EN_16931);
            document.getMetadata().getDocumentInfo().setTitle("Invoice INV-1001");

            try (OutputStream output = Files.newOutputStream(Path.of("invoice-zugferd.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

| Parameter | Values |
|---|---|
| `ZugferdVersion` | `VERSION_1_0`, `VERSION_2_0_1`, `VERSION_2_1`, `VERSION_2_3_2` |
| `ZugferdConformanceLevel` | `MINIMUM`, `BASIC_WL`, `BASIC`, `EN_16931` (Comfort), `EXTENDED`, `X_RECHNUNG` |

Use the conformance level that matches the XML profile. A valid ZUGFeRD/Factur-X file is also PDF/A-3: call `convertToPdfA(PdfACompatibility.PDF_A3B)` after attaching if the input is not PDF/A-3 ([pdfa-pdfua.md](pdfa-pdfua.md)).
