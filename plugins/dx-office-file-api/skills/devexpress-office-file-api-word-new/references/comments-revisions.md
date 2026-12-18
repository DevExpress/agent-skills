# Comments and Revisions (Track Changes)

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add a comment (author, date, text) to a word, a paragraph, or any range, and reply to it
- Read comments, replies, and the commented text (review reports, export to a table)
- Edit, move, or remove comments and replies
- Exclude comments from PDF, or remove them before you share a document
- Turn on Track Changes so that code edits become revisions with an author
- List revisions (type, author, date, text) and accept or reject all, some, or one of them
- Remove tracked changes before you share a document

## Concept

`WordDocument.Comments` (`CommentCollection`) contains top-level `Comment` objects; replies (`Reply`) are in `Comment.Replies`. Both derive from `CommentBase` (`Author`, `Date`, `Content`, `GetText()`, `GetCommentedText()`) and `MarkedRangeBase` (`Range`, `DocumentFragment`, `Invalidated`). `Content` is a `DocumentFragment`: you fill it like the document body.

`WordDocument.Revisions` (`RevisionCollection`) is an enumerable of `Revision` objects (`Type`, `Author`, `Date`, `Range`, `Accept()`, `Reject()`) in the body, headers, footers, comments, and text boxes. Set `WordDocument.TrackChanges = true` and every edit you make in code becomes a revision by `WordDocument.RevisionAuthor`.

## Add Comments and Replies

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.Body.AddText("The contract takes effect on ");
TextFragment date = document.Body.AddText("January 1, 2027");
document.Body.AddText(".");
Paragraph terms = document.Body.AddParagraph("Payment is due within 30 days.");

// Comment on a text fragment
Comment comment = document.Comments.Create(document.Body.GetRange(date), new CommentDefinition {
    Author = "John Smith",
    Date = new DateTime(2026, 5, 1, 10, 0, 0)    // default: DateTime.Now
});
comment.Content.AddText("Please confirm the effective date.");   // a new comment has empty content

// Reply
Reply reply = comment.CreateReply(new CommentDefinition { Author = "Jane Doe" });
reply.Content.AddText("The date is confirmed.");

// Comment on a whole paragraph, with content filled before Create (one CommentContent per comment)
var legalNote = new CommentContent();
legalNote.AddText("Check the payment term.");
legalNote.AddParagraph("Our standard is 45 days.");
Comment second = document.Comments.Create(document.Body.GetRange(terms), new CommentDefinition { Author = "Legal", Content = legalNote });

// Comment on any range: fragment, start offset, length
Comment third = document.Comments.Create(new DocumentRange(document.Body, 4, 8), new CommentDefinition { Author = "Editor" });
third.Content.AddText("Wording?");

Console.WriteLine(document.Comments.Count);           // 3 (replies are not counted)
Console.WriteLine(comment.GetCommentedText());        // January 1, 2027

using var stream = File.Create("Commented.docx");
document.Save(stream, DocumentFormat.Docx);
```

- Set `Author` and `Date` in `CommentDefinition`. Fill the text through `comment.Content` after `Create`, or put a filled `CommentContent` in `CommentDefinition.Content` (`new CommentContent()`, then `AddText` or `AddParagraph`). The same works for replies.
- A comment or reply created without content has an empty `Content`; `Content.AddText` adds the first paragraph.
- Comment ranges in the body only (table cells included): `Comments.Create` throws `ArgumentException` for a range outside the body, such as in a header, footer, or text box.
- `DocumentFragment.GetText()` of the body does not include comment text. See [Extract and Copy](extract-and-copy.md).

## Read Comments

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument(File.ReadAllBytes("Commented.docx"));
foreach (Comment comment in document.Comments) {
    Console.WriteLine($"{comment.Author} ({comment.Date:g}) on \"{comment.GetCommentedText()}\": {comment.GetText().TrimEnd()}");
    foreach (Reply reply in comment.Replies)
        Console.WriteLine($"    {reply.Author} ({reply.Date:g}): {reply.GetText().TrimEnd()}");
}

// The same data through ranges and content fragments
Comment first = document.Comments[0];
string commented = first.DocumentFragment.GetText(first.Range);   // same as GetCommentedText()
string text = first.Content.GetText();                             // same as GetText()
```

`GetText()` and `GetCommentedText()` return text in `DocumentFragment.GetText()` format (paragraphs separated by `\r\n`, field codes included).

## Edit and Remove Comments

```csharp
using System;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var document = new WordDocument(File.ReadAllBytes("Commented.docx"));
CommentCollection comments = document.Comments;   // ordered by position in the document

// Edit author, date, text, and the commented range
Comment first = comments.First(c => c.Author == "John Smith");
first.Author = "Reviewer";
first.Date = DateTime.Now;
first.Content.Clear();
first.Content.AddParagraph("Updated comment text.");
Paragraph lastParagraph = (Paragraph)document.Body[document.Body.Count - 1];
first.Range = document.Body.GetRange(lastParagraph);   // must be in the same fragment

// Remove comments by one author (with their replies) and that author's replies elsewhere
for (int i = comments.Count - 1; i >= 0; i--) {
    Comment comment = comments[i];
    if (comment.Author == "Editor") {
        comments.RemoveAt(i);                 // or comments.Remove(comment)
        continue;
    }
    for (int j = comment.Replies.Count - 1; j >= 0; j--)
        if (comment.Replies[j].Author == "Jane Doe")
            comment.RemoveReply(comment.Replies[j]);
}

Console.WriteLine(comments.Count);   // 2

using var stream = File.Create("Edited.docx");
document.Save(stream, DocumentFormat.Docx);
```

- Removing a comment removes its replies and keeps the commented text.
- After removal, `Invalidated` is `true` for the comment and its replies; any other member access throws `InvalidOperationException`.
- Iterate backwards (or over a copy) when you remove items in a loop.

## Comments in PDF, Protection, and Sanitizing

| Task | How |
|---|---|
| PDF without comments | `PdfExportOptions.ExportComments = false`. **Default is `true`**: comments appear in the PDF. See [PDF Export](export-pdf.md). |
| Let Word users only comment | `document.Protect(...)` with `DocumentProtectionType.AllowComments`. See [Security](security.md). |
| Check for comments | `document.Inspect().ContentTypes` contains `DocumentContentType.Comment` |
| Remove all comments | `document.Sanitize()` (`SanitizeOptions.RemoveComments`), or `document.Comments.RemoveAt(...)` in a loop |

```csharp
using System.IO;
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;

using var document = new WordDocument(File.ReadAllBytes("Commented.docx"));
using var stream = File.Create("Clean.pdf");
document.ExportToPdf(stream, new PdfExportOptions { ExportComments = false });
```

## Track Changes

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

// A source document without revisions
using (var original = new WordDocument()) {
    original.Body.AddParagraph("Quarterly Report");
    original.Body.AddParagraph("Reporting period: Q2 2026");
    original.Body.AddParagraph("Draft notes.");
    using var output = File.Create("Report.docx");
    original.Save(output, DocumentFormat.Docx);
}

using var document = new WordDocument(File.ReadAllBytes("Report.docx"));
document.TrackChanges = true;             // saved with the document (Word's Track Changes option)
document.RevisionAuthor = "John Smith";   // not saved; empty after loading

((Paragraph)document.Body[0]).Properties.Alignment = ParagraphAlignment.Center;  // ParagraphPropertyChanged
document.Body.ReplaceText("Q2 2026", "Q3 2026");                                  // Deleted + Inserted

document.RevisionAuthor = "Jane Doe";     // later edits get another author
document.Body.AddParagraph("Approved by the project office.");                    // Inserted
document.Body.Remove(document.Body[2]);   // Deleted: the paragraph stays until you accept

Console.WriteLine(document.Body.GetText());   // ...Q2 2026Q3 2026 / Draft notes.Approved by the project office.

foreach (Revision revision in document.Revisions)
    Console.WriteLine($"{revision.Type}: \"{document.Body.GetText(revision.Range).Trim()}\" by {revision.Author} at {revision.Date}");

using var stream = File.Create("Report-tracked.docx");
document.Save(stream, DocumentFormat.Docx);
```

What edits produce while `TrackChanges` is `true`:

| Edit | Revisions |
|---|---|
| Add text or paragraphs, `ReplaceText` insert part | `Inserted` |
| `Body.Remove(block)`, `InlineElements.Remove/Clear`, `ReplaceText` delete part | `Deleted`; **the element stays in the collection** and its text stays in `GetText()` until you accept |
| Character formatting (`CharacterProperties.Bold = true`) | `CharacterPropertyChanged` |
| Paragraph formatting (`Properties.Alignment`) | `ParagraphPropertyChanged` |
| Add a table | `Inserted` + `TableRowInserted` |
| Remove content you inserted yourself (same author) | Text is removed without a `Deleted` revision |
| Remove content inserted by another author | `Deleted` (the `Inserted` revision stays) |

`RevisionType` also has `MovedFrom`, `MovedTo`, `SectionPropertyChanged`, `TablePropertyChanged`, `TableRowPropertyChanged`, `TableCellPropertyChanged`, `TableCellInserted`, `TableCellDeleted`, `TableCellsMerged`, `TableCellsSplit`, `CharacterStyleDefinitionChanged`, `ParagraphStyleDefinitionChanged`, `TableRowDeleted` (for revisions loaded from files).

- Set `TrackChanges = false` to stop tracking; existing revisions stay. Edits made while it is `false` create no revisions.
- `RevisionAuthor = null` is stored as `""`; revisions then have an empty `Author`. `Revision.Date` is the time of the edit.
- To stop Word users from turning tracking off: `document.Protect(...)` with `DocumentProtectionType.TrackedChanges` ([Security](security.md)).

## Get, Accept, and Reject Revisions

```csharp
using System;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var document = new WordDocument(File.ReadAllBytes("Report-tracked.docx"));

// Revisions in one fragment, or inside a range
Console.WriteLine(document.Revisions.Get(document.Body).Count());
Console.WriteLine(document.Revisions.Get(document.Body.GetRange(document.Body[1])).Count());   // 2: Deleted + Inserted

// Accept by condition, reject the rest
document.Revisions.AcceptAll(r => r.Type == RevisionType.Inserted || r.Type == RevisionType.Deleted);
document.Revisions.RejectAll();           // the alignment change is undone

// One revision at a time
document.TrackChanges = true;
document.RevisionAuthor = "Reviewer";
document.Body.AddParagraph("Optional note.");
Revision added = document.Revisions.First();
added.Reject();                           // or added.Accept()

Console.WriteLine(document.Revisions.Count());   // 0
Console.WriteLine(document.Body.GetText());      // final text without revisions

using var stream = File.Create("Report-final.docx");
document.Save(stream, DocumentFormat.Docx);
```

| Revisions | Accept | Reject |
|---|---|---|
| All | `AcceptAll()` | `RejectAll()` |
| Matching a condition | `AcceptAll(Predicate<Revision>)` | `RejectAll(Predicate<Revision>)` |
| In a fragment (body, header, comment content) | `AcceptAll(DocumentFragment)` | `RejectAll(DocumentFragment)` |
| In a fragment and matching a condition | `AcceptAll(DocumentFragment, Predicate<Revision>)` | `RejectAll(DocumentFragment, Predicate<Revision>)` |
| One | `revision.Accept()` | `revision.Reject()` |

`RevisionCollection` has no `Count` property: use LINQ `Count()`. `Get(DocumentRange)` returns revisions that lie completely within the range. Accepting or rejecting does not change `TrackChanges`.

## Remove Tracked Changes Before Sharing

```csharp
using System;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

using var document = new WordDocument(File.ReadAllBytes("Report-tracked.docx"));
bool hasRevisions = document.Inspect().ContentTypes.Contains(DocumentContentType.TrackedChanges);
Console.WriteLine(hasRevisions);   // True

// Sanitize() rejects all revisions by default; Accept keeps the edits
document.Sanitize(new DocumentSanitizeOptions { TrackedChanges = TrackedChangesSanitizeMode.Accept });
document.TrackChanges = false;     // Sanitize does not turn tracking off

using var stream = File.Create("Report-shared.docx");
document.Save(stream, DocumentFormat.Docx);
```

`TrackedChangesSanitizeMode`: `Ignore` (keep revisions), `Accept`, `Reject` (default behavior of `Sanitize()`). `Sanitize()` also removes comments and other metadata; see [Security](security.md).

## Gotchas

- **Deleted text is still in the document** until you accept: `GetText()`, `Body.Count`, and `InlineElements` still contain it, and a deleted paragraph mark makes two paragraphs read as one (`"Draft notes.Approved by..."`). Accept or reject before you extract text.
- **Removing the last paragraph while tracking** leaves an empty paragraph after you accept the deletion. Remove it after acceptance, with `TrackChanges = false`.
- **`RevisionAuthor` is not saved.** Set it after every load, or revisions get an empty author.
- **Track Changes is on after loading a file saved with it.** Check `document.TrackChanges` before editing a received document, or your edits become revisions.
- **Removing your own inserted content** creates no `Deleted` revision (the insertion just shrinks).
- **Comments are exported to PDF by default** (`ExportComments = true`).
- **Use a new `CommentContent` for each comment.** `Create` makes the object in `CommentDefinition.Content` the comment's content: two comments created with the same object share their text, and an edit to one changes both.
- **Removed comments are invalid.** Do not keep references; check `Invalidated`.
- Legacy `RichEditDocumentServer` comment and revision APIs (`Document.Comments.Create(range, author)`, `Document.Revisions`, `TrackChanges` options): see [Migration](migration.md).
