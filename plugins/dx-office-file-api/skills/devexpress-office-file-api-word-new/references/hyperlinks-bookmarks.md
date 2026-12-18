# Hyperlinks and Bookmarks

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Insert a link to a web page, a file, or an email address
- Mark a heading or a phrase with a bookmark and link to it from another place in the document
- Build a "Contents" list of links to bookmarks
- Get PDF bookmarks (the outline panel) when you export to PDF
- Read bookmark text, rename, move, or remove bookmarks
- Find hyperlinks, change their URLs, or turn them into plain text

## Concept

A `Hyperlink` is an `Inline` element (like `TextFragment`) that you add to `Paragraph.InlineElements`. The API stores it as a HYPERLINK field: `Uri`, `Anchor`, `Target`, and `ToolTip` form the field code, and `Hyperlink.Content` holds the visible elements.

A `Bookmark` is a named `DocumentRange`. `WordDocument.Bookmarks` (`BookmarkCollection`) creates, finds, and removes bookmarks. A hyperlink whose `Anchor` is a bookmark name is an internal link.

| `Hyperlink` member | Use |
|---|---|
| `new Hyperlink(text)` | Creates the link with one `TextFragment` in `Content`, styled with the `Hyperlink` character style (the API adds that style to `CharacterStyles`) |
| `Uri` | Web address, file path, or `mailto:` address |
| `Anchor` | Bookmark name. Only `Anchor` = link inside this document; `Uri` + `Anchor` = bookmark in the linked document |
| `Target` | Browser frame, for example `_blank` |
| `ToolTip` | Text shown on hover |
| `DisplayText` | Text of the single text fragment in `Content`; `null` if `Content` has several elements |
| `Content` | Elements shown as the link; add `TextFragment`s with different formatting |
| `GetText()` | Text of all `Content` elements |

## Insert Hyperlinks

```csharp
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();

Paragraph web = document.Body.AddParagraph("For product updates, visit the ");
web.InlineElements.Add(new Hyperlink("DevExpress website") {
    Uri = "https://www.devexpress.com",
    ToolTip = "Open the DevExpress website",
    Target = "_blank"
});
web.AddText(".");

Paragraph mail = document.Body.AddParagraph("Send questions to ");
mail.InlineElements.Add(new Hyperlink("our support team") { Uri = "mailto:support@example.com" });
mail.AddText(".");

// Mixed formatting inside one link: add more fragments to Content.
Paragraph mixed = document.Body.AddParagraph("Read the ");
var link = new Hyperlink("release ") { Uri = "https://www.example.com/notes" };
link.Content.Add(new TextFragment("notes") {
    CharacterStyleName = "Hyperlink",                       // added fragments get no style automatically
    CharacterProperties = new CharacterProperties { Bold = true }
});
mixed.InlineElements.Add(link);

using var output = File.Create("links.docx");
document.Save(output, DocumentFormat.Docx);
```

To insert a link at a character position in existing text, call `document.Body.Insert(position, hyperlink)` (`int` offset or `DocumentPosition`). To change how all links look, edit `document.CharacterStyles["Hyperlink"]` (see [Formatting and Styles](formatting-and-styles.md)).

## Bookmarks, Internal Links, and a Contents List

`Bookmarks.Create(range, name)` marks a range. Get the range of a whole paragraph with `Body.GetRange(paragraph)`, of found text with `Body.FindText(text)` (returns an `IList<DocumentRange>`), or use `Bookmarks.Create(new DocumentPosition(document.Body, offset), length, name)`.

The example builds chapters, bookmarks each heading, inserts a "Contents" list of internal links, and exports DOCX and PDF. The PDF gets one outline entry per linked bookmark.

```csharp
using System.IO;
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;

using var document = new WordDocument();

// Bookmark names double as PDF outline titles: keep them readable and Word-safe.
string[] chapters = { "Introduction", "Results", "Appendix" };

// Contents first: a link may point to a bookmark that you create later.
document.Body.AddParagraph("Contents");
foreach (string name in new[] { "Introduction", "Results", "Appendix", "Budget" }) {
    Paragraph entry = document.Body.AddParagraph();
    entry.InlineElements.Add(new Hyperlink(name) { Anchor = name });
}

foreach (string chapter in chapters) {
    Paragraph heading = document.Body.AddParagraph(chapter);
    heading.Properties.PageBreakBefore = true;
    document.Body.AddParagraph($"Text of the {chapter} chapter.");
    document.Bookmarks.Create(document.Body.GetRange(heading), chapter);
}

// Bookmark a phrase inside a paragraph.
document.Body.AddParagraph("The total budget is 42 million.");
DocumentRange budget = document.Body.FindText("42 million")[0];
document.Bookmarks.Create(budget, "Budget");

using (var docx = File.Create("contents.docx"))
    document.Save(docx, DocumentFormat.Docx);
using (var pdf = File.Create("contents.pdf"))
    document.ExportToPdf(pdf, new PdfExportOptions { ExportBookmarks = true });   // true is the default
```

To add a contents list to an existing document, insert the entries, then reset each affected bookmark with `bookmark.Range = document.Body.GetRange(heading)` (see Gotchas).

### PDF bookmarks (outline)

- With `PdfExportOptions.ExportBookmarks = true` (default, namespace `DevExpress.Docs.Word.Export`), the PDF outline contains **only document bookmarks that an internal hyperlink references** (`Anchor` set, `Uri` empty). The link can be in the body, a table cell, or a header. Unreferenced bookmarks do not appear, and a `Uri` + `Anchor` link does not count.
- The outline is a flat list in document order. Each entry's title is the **bookmark name**, not the bookmarked text.
- `ExportBookmarks = false` exports no outline.
- To get a PDF outline, add a contents list like the one above (it is useful to readers anyway). Export options: [PDF Export](export-pdf.md).

## Read, Rename, Move, and Remove Bookmarks

```csharp
using System;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var input = File.OpenRead("contents.docx");
using var document = new WordDocument(input);

foreach (Bookmark bookmark in document.Bookmarks)
    Console.WriteLine($"{bookmark.Name}: '{bookmark.DocumentFragment.GetText(bookmark.Range).Trim()}'");

// Lookup is case-insensitive; a missing name returns null.
Bookmark results = document.Bookmarks["results"];
if (results != null) {
    // Rename: update links yourself, the API does not.
    string oldName = results.Name;
    results.Name = "Findings";
    foreach (Paragraph paragraph in document.Body.OfType<Paragraph>())
        foreach (Hyperlink link in paragraph.InlineElements.OfType<Hyperlink>().Where(h => h.Anchor == oldName))
            link.Anchor = "Findings";
}

// Move: assign a new range.
Bookmark budget = document.Bookmarks["Budget"];
budget.Range = document.Body.FindText("total budget")[0];

// Remove the bookmark, keep its text. Links keep the old Anchor value.
document.Bookmarks.Remove(document.Bookmarks["Appendix"]);

using var output = File.Create("contents-edited.docx");
document.Save(output, DocumentFormat.Docx);
```

`bookmark.DocumentFragment` is the container that holds the bookmark (the body, a header, ...). If you remove the block that a bookmark covers, the API removes the bookmark from the collection and sets `Bookmark.Invalidated = true` on objects you still hold.

## Find, Change, and Remove Hyperlinks

Hyperlinks can be in body paragraphs, table cells, headers, footers, comments, and text boxes. This helper walks body paragraphs and tables, including nested tables. To reach the other parts too, take the paragraphs from `GetAllParagraphs` in [Every Paragraph of the Document](text-and-paragraphs.md#every-paragraph-of-the-document) and read their `InlineElements`:

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var input = File.OpenRead("links.docx");
using var document = new WordDocument(input);

foreach (Hyperlink link in GetHyperlinks(document.Body)) {
    Console.WriteLine($"{link.GetText()} | URI: {link.Uri} | Bookmark: {link.Anchor}");
    if (!string.IsNullOrEmpty(link.Uri))
        link.Uri = link.Uri.Replace("www.example.com", "portal.example.com");
}

// Turn every mailto: link into plain text (keep the text, drop the link).
foreach (Paragraph paragraph in document.Body.OfType<Paragraph>()) {
    foreach (Hyperlink link in paragraph.InlineElements.OfType<Hyperlink>().ToList()) {
        if (link.Uri != null && link.Uri.StartsWith("mailto:")) {
            int i = paragraph.InlineElements.IndexOf(link);
            paragraph.InlineElements[i] = new TextFragment(link.GetText());
        }
    }
}
// To remove a link together with its text: paragraph.InlineElements.Remove(link).

using var output = File.Create("links-edited.docx");
document.Save(output, DocumentFormat.Docx);

static IEnumerable<Hyperlink> GetHyperlinks(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is Paragraph paragraph) {
            foreach (Hyperlink link in paragraph.InlineElements.OfType<Hyperlink>())
                yield return link;
        }
        else if (block is Table table) {
            foreach (TableRow row in table.Rows)
                foreach (TableCell cell in row.Cells)
                    foreach (Hyperlink link in GetHyperlinks(cell.Content))
                        yield return link;
        }
    }
}
```

## Gotchas

- **Bookmark names are not validated like in Word.** The API accepts names with spaces, names that start with a digit, and empty names. Word does not allow these. Use letters, digits, and underscores, start with a letter, and keep names within 40 characters. On save, names longer than 40 characters are cut to 40, and an empty name is lost.
- **Names are unique, case-insensitive.** Creating `"summary"` when `"Summary"` exists throws `InvalidOperationException`. `Bookmarks["SUMMARY"]` finds `"Summary"`.
- **No outline without links.** Bookmarks alone do not make PDF bookmarks; each one needs an internal hyperlink (`Anchor`) somewhere in the document.
- **Renaming or removing a bookmark does not update hyperlinks.** Fix `Hyperlink.Anchor` values yourself.
- **Text added to `Hyperlink.Content` has no style.** Set `CharacterStyleName = "Hyperlink"` on added fragments to keep the link look.
- **`foreach (var block in document.Body)` does not visit table cells, headers, or footers.** Recurse into `TableCell.Content` and each `Section.Headers`/`Footers` to find every link.
- **Content inserted at a bookmark's start goes inside the bookmark.** `Body.Insert(Body.IndexOf(heading), block)` and `InsertText` at the range start extend the bookmark to the new content. Create bookmarks after such inserts, or reassign `bookmark.Range`.
- **Bookmark text includes field codes.** `GetText(bookmark.Range)` over a paragraph with a hyperlink returns `HYPERLINK \l "Name"` followed by the link text.
- **`FindText` returns an empty list when nothing matches.** Check `Count` before indexing `[0]`.
