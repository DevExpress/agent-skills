# Organize Pages in PDF Documents

## When you need to:
- Add new pages (at end or at a specific position)
- Clone, reorder, or copy pages within a document
- Copy pages from one document to another
- Merge PDF documents by appending pages
- Resolve form field name conflicts after a merge
- Rotate or resize pages
- Rotate, scale, or offset page content
- Remove pages

## Add Pages

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Drawing.Printing;
using System.IO;

using (FileStream input = File.OpenRead("Document.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    // Add a page at the end
    pdfDocument.Pages.Add(DXPaperKind.A4);
    // Insert a page at index 1
    pdfDocument.Pages.Insert(1, new Page(DXPaperKind.Letter));

    using (FileStream output = File.Create("Document_upd.pdf"))
        pdfDocument.Save(output);
}
```

```vb
Imports DevExpress.Docs.Pdf
Imports DevExpress.Drawing.Printing
Imports System.IO

Using input As FileStream = File.OpenRead("Document.pdf"), pdfDocument As New PdfDocument(input)
    pdfDocument.Pages.Add(DXPaperKind.A4)
    pdfDocument.Pages.Insert(1, New Page(DXPaperKind.Letter))
    Using output As FileStream = File.Create("Document_upd.pdf")
        pdfDocument.Save(output)
    End Using
End Using
```

## Clone and Reorder Pages

### Clone a Page

```csharp
using (FileStream input = File.OpenRead("Document.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    // Clone page 0 and append the copy
    Page extracted = pdfDocument.Pages[0].Clone();
    pdfDocument.Pages.Add(extracted);
    using (FileStream output = File.Create("Result.pdf"))
        pdfDocument.Save(output);
}
```

### Reorder — Move First Page to End

```csharp
using (FileStream input = File.OpenRead("Document.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    Page firstPage = pdfDocument.Pages[0];
    pdfDocument.Pages.Add(firstPage);    // moves it (removes from old position)
    using (FileStream output = File.Create("Result.pdf"))
        pdfDocument.Save(output);
}
```

## Copy Pages from Another Document

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

using (FileStream sourceInput = File.OpenRead("Source.pdf"))
using (PdfDocument source = new PdfDocument(sourceInput)) {
    using (FileStream targetInput = File.OpenRead("Target.pdf"))
    using (PdfDocument target = new PdfDocument(targetInput)) {
        // Copy page 0 from source into target at index 3
        target.Pages.Insert(3, source.Pages[0].Clone());
        using (FileStream output = File.Create("Result.pdf"))
            target.Save(output);
    }
}
```

```vb
Imports DevExpress.Docs.Pdf
Imports System.IO

Using sourceInput As FileStream = File.OpenRead("Source.pdf"), source As New PdfDocument(sourceInput)
    Using targetInput As FileStream = File.OpenRead("Target.pdf"), target As New PdfDocument(targetInput)
        target.Pages.Insert(3, source.Pages(0).Clone())
        Using output As FileStream = File.Create("Result.pdf")
            target.Save(output)
        End Using
    End Using
End Using
```

## Merge Documents

Use `PdfDocument.AppendDocument` to append all pages from another document. It accepts a `PdfDocument` or a `Stream` (optionally with `LoadOptions`) and returns `AppendDocumentResult`.

```csharp
using (FileStream mainInput = File.OpenRead("main.pdf"))
using (PdfDocument main = new PdfDocument(mainInput))
using (FileStream appendageInput = File.OpenRead("appendage.pdf"))
using (PdfDocument appendage = new PdfDocument(appendageInput)) {
    main.AppendDocument(appendage);
    using (FileStream output = File.Create("merged.pdf"))
        main.Save(output);
}
```

## Resolve Form Field Name Conflicts When Merging

Two forms often contain fields with the same name (for example, `Name` or `Date`). A PDF field name must be unique: fields with the same name share one value.

- `AppendDocument` renames appended fields whose names already exist and lists them in `AppendDocumentResult.ResolvedFieldNameConflicts` (`TargetField` is the existing field, `RenamedField` is the appended field with its new name).
- Pages copied with `Pages.Add(page.Clone())` keep their field names. `Save` resolves duplicates according to `SaveOptions.FieldNameConflictResolution` and lists renamed fields in `SaveResult.ResolvedFieldNameConflicts`.

```csharp
using DevExpress.Docs.Pdf;
using System;
using System.IO;

using (FileStream input = File.OpenRead("FormA.pdf"))
using (PdfDocument main = new PdfDocument(input)) {
    AppendDocumentResult result = main.AppendDocument(File.OpenRead("FormB.pdf"));
    foreach (FormFieldNameConflict conflict in result.ResolvedFieldNameConflicts)
        Console.WriteLine($"'{conflict.TargetField.Name}' already exists; appended field renamed to '{conflict.RenamedField.Name}'");

    using (FileStream output = File.Create("Merged.pdf"))
        main.Save(output);
}
```

To decide yourself, find the duplicates with `GetFieldNameCollisions()` and either rename fields (`FormField.Name`) or merge them with `MergeFormFields(target, sources)`. Merging keeps one field (the target and its value) and moves the source fields' widgets to it, so all copies show the same value.

```csharp
using DevExpress.Docs.Pdf;
using System.IO;
using System.Linq;

using (FileStream mainInput = File.OpenRead("FormA.pdf"))
using (PdfDocument main = new PdfDocument(mainInput))
using (FileStream otherInput = File.OpenRead("FormB.pdf"))
using (PdfDocument other = new PdfDocument(otherInput)) {
    foreach (Page page in other.Pages)
        main.Pages.Add(page.Clone());

    foreach (FormFieldNameCollision collision in main.GetFieldNameCollisions().ToList()) {
        if (collision.FullName == "CustomerName")
            main.MergeFormFields(collision.Fields[0], collision.Fields.Skip(1).ToArray());   // one shared value
        else
            for (int i = 1; i < collision.Fields.Count; i++)
                collision.Fields[i].Name += "_" + i;                                         // independent fields
    }

    using (FileStream output = File.Create("Merged.pdf"))
        main.Save(output, new SaveOptions {
            FieldNameConflictResolution = FieldNameConflictResolution.ThrowOnNewConflicts
        });
}
```

`FormFieldNameCollision.FullName` is the colliding field name; a `FormField` itself has only `Name`.

| `FieldNameConflictResolution` | On `Save` |
|---|---|
| `RenameNewConflicts` (default) | Renames fields to resolve conflicts created after loading; conflicts that the loaded file already had stay |
| `RenameAllConflicts` | Renames fields to resolve all conflicts, including those in the loaded file |
| `ThrowOnNewConflicts` | Throws `InvalidOperationException` if new conflicts exist |
| `ThrowOnAllConflicts` | Throws `InvalidOperationException` if any conflict exists |

## Rotate and Resize Pages

```csharp
using DevExpress.Docs.Pdf;
using System.Drawing;
using System.IO;

using (FileStream input = File.OpenRead("Document.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    Page page = pdfDocument.Pages[0];
    // Rotate page 90° clockwise
    page.Rotation = PageRotationAngle.Clockwise90;
    // Resize to A4
    page.Resize(
        new RectangleF(0, 0, 595.28f, 841.89f),
        PageContentHorizontalAlignment.Center,
        PageContentVerticalAlignment.Center);
    using (FileStream output = File.Create("Result.pdf"))
        pdfDocument.Save(output);
}
```

```vb
Imports DevExpress.Docs.Pdf
Imports System.Drawing
Imports System.IO

Using input As FileStream = File.OpenRead("Document.pdf"), pdfDocument As New PdfDocument(input)
    Dim page As Page = pdfDocument.Pages(0)
    page.Rotation = PageRotationAngle.Clockwise90
    page.Resize(
        New RectangleF(0, 0, 595.28F, 841.89F),
        PageContentHorizontalAlignment.Center,
        PageContentVerticalAlignment.Center)
    Using output As FileStream = File.Create("Result.pdf")
        pdfDocument.Save(output)
    End Using
End Using
```

### PageRotationAngle Values

| Value | Description |
|-------|-------------|
| `None` | No rotation |
| `Clockwise90` | 90° clockwise |
| `Clockwise180` | 180° |
| `Clockwise270` | 270° clockwise |

## Transform Page Content

### Rotate Content

```csharp
// Rotate content 270° around point (300, 300)
page.RotateContent(300, 300, 270);
```

### Scale Content

```csharp
// Scale content to 50% on both axes
page.ScaleContent(0.5, 0.5);
```

### Offset Content

```csharp
// Move content 50 pts right and 50 pts up
page.OffsetContent(50, 50);
```

Full example — rotate content:

```csharp
using (FileStream input = File.OpenRead("Document.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    Page page = pdfDocument.Pages[0];
    page.RotateContent(300, 300, 270);
    using (FileStream output = File.Create("Result.pdf"))
        pdfDocument.Save(output);
}
```

## Remove Pages

```csharp
using (FileStream input = File.OpenRead("Document.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    // Remove by index
    pdfDocument.Pages.RemoveAt(0);
    using (FileStream output = File.Create("Result.pdf"))
        pdfDocument.Save(output);
}
```

```vb
Using input As FileStream = File.OpenRead("Document.pdf"), pdfDocument As New PdfDocument(input)
    pdfDocument.Pages.RemoveAt(0)
    Using output As FileStream = File.Create("Result.pdf")
        pdfDocument.Save(output)
    End Using
End Using
```

## PageCollection API Reference

| Member | Description |
|--------|-------------|
| `Add(DXPaperKind)` | Append a new blank page |
| `Add(Page)` | Append an existing `Page` object |
| `Insert(int, Page)` | Insert at a specific index |
| `Remove(Page)` | Remove a specific page object |
| `RemoveAt(int)` | Remove by index |
| `Count` | Total page count |
| `this[int]` | Access page by index |
