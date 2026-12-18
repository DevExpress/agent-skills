# Bookmarks (Document Outline)

## When you need to:
- Add a bookmark hierarchy (table of contents in the viewer's navigation panel)
- Point bookmarks to pages, page locations, or URLs
- Style bookmarks (bold, italic, color) or collapse them
- Find, read, or remove existing bookmarks

## Concept

`PdfDocument.Bookmarks` is the top level of the outline. Each `Bookmark` has a `Title`, a target (`ActionTarget`), and nested `Children` (also a `BookmarkCollection`). A target is a page with an optional `Destination` (`FitDestination`, `XyzDestination`, `FitHorizontallyDestination`, and so on), or an `InteractiveAction` such as `UriAction`.

## Create Bookmarks

```csharp
using DevExpress.Docs.Pdf;
using System.IO;

using (FileStream input = File.OpenRead("Manual.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    // Top-level bookmark to a page
    Bookmark chapter1 = pdfDocument.Bookmarks.Add("Chapter 1. Installation", pdfDocument.Pages[0]);
    chapter1.Bold = true;
    chapter1.TextColor = PdfColor.Blue;

    // Nested bookmarks
    chapter1.Children.Add("1.1 Requirements", pdfDocument.Pages[0], new XyzDestination());
    chapter1.Children.Add("1.2 Setup", pdfDocument.Pages[1], new FitDestination());

    Bookmark chapter2 = pdfDocument.Bookmarks.Add("Chapter 2. Usage", pdfDocument.Pages[2]);
    chapter2.Children.Add("2.1 First Steps", pdfDocument.Pages[2]);
    chapter2.InitiallyClosed = true;   // children are collapsed when the file opens

    // Bookmark that opens a URL
    Bookmark web = pdfDocument.Bookmarks.Add("Online Help", new UriAction { Uri = "https://docs.devexpress.com" });
    web.Italic = true;

    using (FileStream output = File.Create("Manual_bookmarks.pdf"))
        pdfDocument.Save(output);
}
```

`BookmarkCollection.Add` overloads:

| Overload | Target |
|---|---|
| `Add(string title, Page page)` | Page |
| `Add(string title, Page page, Destination destination)` | Location on a page |
| `Add(string title, InteractiveAction action)` | Action, for example `UriAction` or `RemoteGoToAction` |
| `Add(string title, ActionTarget target)` | Prepared `ActionTarget` |
| `Add(Bookmark bookmark)` | Bookmark created with `new Bookmark(title) { ActionTarget = ... }` |

`Bookmark` properties: `Title`, `ActionTarget`, `Children`, `Bold`, `Italic`, `TextColor` (`PdfColor`), `InitiallyClosed`.

## Read, Find, and Remove Bookmarks

```csharp
using DevExpress.Docs.Pdf;
using System;
using System.IO;

using (FileStream input = File.OpenRead("Manual_bookmarks.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    // All bookmarks at every level, in outline order
    foreach (Bookmark bookmark in pdfDocument.Bookmarks.ToFlatEnumerable()) {
        ActionTarget target = bookmark.ActionTarget;
        string goesTo = target?.Page != null
            ? $"page {pdfDocument.Pages.IndexOf(target.Page) + 1}"
            : target?.Action is UriAction uri ? uri.Uri : "-";
        Console.WriteLine($"{bookmark.Title} -> {goesTo}");
    }

    // FindByTitle and Find search all levels; the out parameter returns the parent (null for top level)
    Bookmark setup = pdfDocument.Bookmarks.FindByTitle("1.2 Setup", out Bookmark parent);
    parent.Children.Remove(setup);

    // Remove a top-level bookmark with its children
    pdfDocument.Bookmarks.Remove(pdfDocument.Bookmarks.FindByTitle("Online Help"));

    using (FileStream output = File.Create("Manual_edited.pdf"))
        pdfDocument.Save(output);
}
```

Other search methods: `Find(Predicate<Bookmark>)`, `Find(Predicate<Bookmark>, out Bookmark parent)`, `FindAll(Predicate<Bookmark>)`.

## Important Notes

- A bookmark's target page must belong to the same `PdfDocument`.
- To remove all bookmarks, call `pdfDocument.Bookmarks.Clear()` or optimize with `OptimizationOptions.RemoveBookmarkOutlines` ([optimization.md](optimization.md)).
- Link annotations on a page use the same `ActionTarget` model ([annotations.md](annotations.md)).
