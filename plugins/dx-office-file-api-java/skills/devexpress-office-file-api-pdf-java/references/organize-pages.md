# Organize Pages and Merge Documents

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add, insert, copy, reorder, or remove pages
- Copy pages from another document; merge whole documents
- Resolve or merge form fields with the same name after a merge
- Rotate or resize pages; rotate, scale, or offset page content

`document.getPages()` is a `java.util.List<Page>` with extra `add` overloads.

## Add, Insert, Remove

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.printing.DXPaperKind;

import java.io.*;
import java.nio.file.*;

public class AddRemovePages {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            document.getPages().add(DXPaperKind.A4);                 // blank A4 page at the end
            document.getPages().add(1, new Page(DXPaperKind.LETTER)); // insert at index 1
            document.getPages().add(595, 842);                       // width, height in points
            document.getPages().remove(0);                           // remove the first page

            try (OutputStream output = Files.newOutputStream(Path.of("output.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Reorder Pages

Adding a page that is already in the document moves it. **Do not use this for pages with check boxes or radio buttons**: `save` then throws `NullPointerException` (`PdfButtonFormField.getWidget() is null`). Copy such a page instead (next section). Text boxes are not affected.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class MovePage {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Page first = document.getPages().get(0);
            document.getPages().add(first);          // moves the first page to the end (no check boxes or radio buttons)

            try (OutputStream output = Files.newOutputStream(Path.of("reordered.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Move a Page with Form Fields (works for every page)

`deepClone()` copies the page with its content, annotations, and form fields. Remove the original page and the fields whose widgets are only on that page; otherwise the copied fields are renamed (`Field0`, `Field1`, ...) on save.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class MovePageWithFields {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("form.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Page page = document.getPages().get(0);

            Set<FormField> fields = new LinkedHashSet<>();
            for (BaseAnnotation annotation : page.getAnnotations())
                if (annotation instanceof WidgetAnnotation widget)
                    fields.add(widget.getFormField());

            Page copy = page.deepClone();
            document.getPages().remove(page);
            for (FormField field : fields)
                document.getFields().remove(field);       // only fields whose widgets are all on this page
            document.getPages().add(copy);                 // or add(index, copy)

            try (OutputStream output = Files.newOutputStream(Path.of("reordered.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

For a field that also has widgets on other pages, keep the field and merge the copied field into it after `add(copy)`: `document.mergeFormFields(original, copiedField)`.

To build a new page order, clone the pages in the new order into a new list, clear the collection, and add the clones; or copy them into a new `PdfDocument`.

## Copy Pages from Another Document

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class CopyPages {
    public static void main(String[] args) throws Exception {
        try (InputStream sourceInput = Files.newInputStream(Path.of("source.pdf"));
             PdfDocument source = new PdfDocument(sourceInput);
             InputStream targetInput = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument target = new PdfDocument(targetInput)) {
            target.getPages().add(1, source.getPages().get(0).deepClone());   // page 1 of source becomes page 2
            try (OutputStream output = Files.newOutputStream(Path.of("combined.pdf"))) {
                target.save(output);
            }
        }
    }
}
```

## Merge Documents

`appendDocument` appends all pages of another document (a `PdfDocument`, `InputStream`, or `ReadableByteChannel`), including form fields, annotations, and bookmarks.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class MergeFolder {
    public static void main(String[] args) throws Exception {
        List<Path> files;
        try (var stream = Files.list(Path.of("in"))) {
            files = stream.filter(p -> p.toString().toLowerCase().endsWith(".pdf")).sorted().toList();
        }
        try (PdfDocument merged = new PdfDocument()) {
            for (Path file : files) {
                try (InputStream input = Files.newInputStream(file)) {
                    merged.appendDocument(input);
                }
            }
            Files.createDirectories(Path.of("out"));
            try (OutputStream output = Files.newOutputStream(Path.of("out", "merged.pdf"))) {
                merged.save(output);
            }
        }
    }
}
```

- `new PdfDocument()` starts without pages, so the result contains only the appended pages.
- Sort file names explicitly: `Files.list` returns them in no particular order.

## Form Fields with the Same Name

A PDF field name must be unique; fields with the same name share one value. When you merge two forms that both have a `Name` field:

- `appendDocument` renames appended fields whose names already exist and lists them in `AppendDocumentResult.getResolvedFieldNameConflicts()` (`getTargetField()` is the existing field, `getRenamedField()` the appended one).
- Pages copied with `deepClone()` keep their names; `save` resolves duplicates according to `SaveOptions.setFieldNameConflictResolution(...)` and returns them in `SaveResult.getResolvedFieldNameConflicts()`.

In both cases each copy keeps its own value.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class MergeForms {
    public static void main(String[] args) throws Exception {
        try (InputStream firstInput = Files.newInputStream(Path.of("formA.pdf"));
             PdfDocument merged = new PdfDocument(firstInput);
             InputStream secondInput = Files.newInputStream(Path.of("formB.pdf"))) {
            AppendDocumentResult result = merged.appendDocument(secondInput);
            for (FormFieldNameConflict conflict : result.getResolvedFieldNameConflicts())
                System.out.println(conflict.getTargetField().getName() + " exists; appended field renamed to "
                        + conflict.getRenamedField().getName());

            try (OutputStream output = Files.newOutputStream(Path.of("merged-forms.pdf"))) {
                merged.save(output);
            }
        }
    }
}
```

To decide yourself, find duplicates with `getFieldNameCollisions()` and rename fields (`field.setName(...)`) or merge them with `mergeFormFields(target, sources...)`. Merging keeps the target field and its value and moves the source widgets to it, so every copy shows the same value.

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class ResolveCollisions {
    public static void main(String[] args) throws Exception {
        try (InputStream firstInput = Files.newInputStream(Path.of("formA.pdf"));
             PdfDocument main = new PdfDocument(firstInput);
             InputStream secondInput = Files.newInputStream(Path.of("formB.pdf"));
             PdfDocument other = new PdfDocument(secondInput)) {
            for (Page page : other.getPages())
                main.getPages().add(page.deepClone());

            List<FormFieldNameCollision> collisions = new ArrayList<>();
            main.getFieldNameCollisions().forEach(collisions::add);
            for (FormFieldNameCollision collision : collisions) {
                List<FormField> fields = collision.getFields();
                if (collision.getFullName().equals("CustomerName"))
                    main.mergeFormFields(fields.get(0), fields.subList(1, fields.size()).toArray(new FormField[0]));
                else
                    for (int i = 1; i < fields.size(); i++)
                        fields.get(i).setName(fields.get(i).getName() + "_" + i);
            }

            SaveOptions options = new SaveOptions();
            options.setFieldNameConflictResolution(FieldNameConflictResolution.THROW_ON_NEW_CONFLICTS);
            try (OutputStream output = Files.newOutputStream(Path.of("merged-forms.pdf"))) {
                main.save(output, options);
            }
        }
    }
}
```

| `FieldNameConflictResolution` | On `save` |
|---|---|
| `RENAME_NEW_CONFLICTS` (default) | Renames fields to resolve conflicts created after loading |
| `RENAME_ALL_CONFLICTS` | Also resolves conflicts the loaded file already had |
| `THROW_ON_NEW_CONFLICTS` | Throws if new conflicts exist |
| `THROW_ON_ALL_CONFLICTS` | Throws if any conflict exists |

## Rotate and Resize Pages

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class RotateResize {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Page page = document.getPages().get(0);
            page.setRotation(PageRotationAngle.CLOCKWISE_90);      // NONE, CLOCKWISE_90, CLOCKWISE_180, CLOCKWISE_270
            page.resize(new RectangleF(0, 0, 595, 842),
                    PageContentHorizontalAlignment.CENTER, PageContentVerticalAlignment.CENTER);

            Page second = document.getPages().get(1);
            second.scaleContent(0.5, 0.5);           // 50 %
            second.offsetContent(50, 50);            // move right and up
            second.rotateContent(300, 400, 90);      // around (300, 400), degrees

            try (OutputStream output = Files.newOutputStream(Path.of("rotated.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Split a Document

Copy pages into new documents:

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class SplitPages {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument source = new PdfDocument(input)) {
            for (int i = 0; i < source.getPages().size(); i++) {
                try (PdfDocument part = new PdfDocument()) {
                    part.getPages().add(source.getPages().get(i).deepClone());
                    try (OutputStream output = Files.newOutputStream(Path.of("page-" + (i + 1) + ".pdf"))) {
                        part.save(output);
                    }
                }
            }
        }
    }
}
```
