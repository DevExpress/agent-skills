# Bookmarks (Document Outline)

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add a bookmark tree (the table of contents in the viewer's navigation pane)
- Point bookmarks to pages, positions on a page, or URLs
- Style bookmarks (bold, italic, color) or collapse them
- Read, find, or remove bookmarks

`document.getBookmarks()` is the top level of the outline (a `java.util.List<Bookmark>`). Each `Bookmark` has a title, a target (`getActionTarget()`: a page with an optional `Destination`, or an `InteractiveAction`), and `getChildren()`.

## Create Bookmarks

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class AddBookmarks {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            Page first = document.getPages().get(0);
            Page second = document.getPages().get(1);

            Bookmark chapter1 = document.getBookmarks().add("1. Installation", first);
            chapter1.setBold(true);
            chapter1.setTextColor(PdfColor.getBlue());
            chapter1.getChildren().add("1.1 Requirements", first, new XyzDestination());
            chapter1.getChildren().add("1.2 Setup", second, new FitDestination());

            Bookmark chapter2 = document.getBookmarks().add("2. Usage", second);
            chapter2.setInitiallyClosed(true);                // children collapsed when the file opens
            chapter2.getChildren().add("2.1 First Steps", second);

            // Bookmark that opens a URL
            UriAction help = new UriAction();
            help.setUri("https://docs.devexpress.com");
            Bookmark web = new Bookmark("Online Help");
            web.setActionTarget(new ActionTarget(help));
            web.setItalic(true);
            document.getBookmarks().add(web);

            try (OutputStream output = Files.newOutputStream(Path.of("bookmarks.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

| Method | Target |
|---|---|
| `add(String title, Page page)` | A page |
| `add(String title, Page page, Destination destination)` | A position or zoom on a page: `XyzDestination` (`setTop`, `setLeft`, `setZoom`), `FitDestination`, `FitHorizontallyDestination`, ... |
| `add(Bookmark)` | A bookmark you created with `new Bookmark(title)` and `setActionTarget(new ActionTarget(...))` |

The target page must belong to the same document. To point at the position of a heading, use `XyzDestination` with `setTop(y)` (page coordinates, bottom-left origin).

## Find a Page by Its Heading

To build bookmarks for chapter headings, find the heading text first:

```java
for (TextSearchInfo result : document.findText("Chapter 2", new TextSearchOptions(true, false))) {
    document.getBookmarks().add("Chapter 2", document.getPages().get(result.getPageIndex()));
    break;                                                   // first occurrence only
}
```

## Read, Find, and Remove

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class EditBookmarks {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("bookmarks.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (Bookmark bookmark : document.getBookmarks().toFlatIterable()) {     // every level, outline order
                ActionTarget target = bookmark.getActionTarget();
                String goesTo = target == null ? "-"
                        : target.getPage() != null ? "page " + (document.getPages().indexOf(target.getPage()) + 1)
                        : target.getAction() instanceof UriAction uri ? uri.getUri() : "action";
                System.out.println(bookmark.getTitle() + " -> " + goesTo);
            }

            // Find at any level; the array returns the parent (null for a top-level bookmark)
            Bookmark[] parent = new Bookmark[1];
            Bookmark setup = document.getBookmarks().findByTitle("1.2 Setup", parent, null);
            if (setup != null)
                (parent[0] != null ? parent[0].getChildren() : document.getBookmarks()).remove(setup);

            Bookmark help = document.getBookmarks().findByTitle("Online Help");
            document.getBookmarks().remove(help);                                    // with its children

            try (OutputStream output = Files.newOutputStream(Path.of("bookmarks-edited.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

Other search methods: `find(Predicate<Bookmark>)`, `findAll(Predicate<Bookmark>)`. To remove all bookmarks, call `getBookmarks().clear()` or optimize with `OptimizationOptions.setRemoveBookmarkOutlines(true)`.
