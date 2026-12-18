# Advanced Features — DevExpress Word Processing Document API

This reference covers fields, content controls, custom XML parts, track changes, document comparison, merge/split, search/replace with regex, watermarks, hyphenation, and VBA macro handling.

## When to Use This Reference

Use this when you need to:
- Insert and update document fields (TOC, PAGE, NUMPAGES, DATE, IF, HYPERLINK, MERGEFIELD, etc.)
- Work with content controls (plain text, rich text, dropdown, checkbox, date picker)
- Read or write custom XML parts embedded in a DOCX
- Enable Track Changes and access, accept, or reject revisions
- Compare two documents and produce a revision-marked output
- Merge multiple Word documents into one or split a document by sections
- Search and replace text using regex patterns
- Add text or image watermarks to a document
- Configure hyphenation settings
- Preserve or remove VBA macro modules when loading DOCM files

## Fields

Fields are dynamic placeholders that can be calculated, updated, or converted to plain text. Use `Document.Fields.Create()` to insert a field by its field code string.

### Insert a Field

```csharp
using DevExpress.XtraRichEdit;
using DevExpress.XtraRichEdit.API.Native;

using (var server = new RichEditDocumentServer())
{
    Document doc = server.Document;
    doc.AppendText("Page: ");

    // Insert PAGE field
    doc.Fields.Create(doc.Paragraphs[0].Range.End, "PAGE");

    // Insert NUMPAGES field
    doc.AppendText(" of ");
    doc.Fields.Create(doc.Range.End, "NUMPAGES");

    // Insert DATE field with format switch
    Paragraph datePara = doc.Paragraphs.Append();
    doc.Fields.Create(datePara.Range.Start, @"DATE \@ ""MMMM d, yyyy""");

    // Insert TOC field (Table of Contents)
    Paragraph tocPara = doc.Paragraphs.Append();
    doc.Fields.Create(tocPara.Range.Start, "TOC \\o \"1-3\" \\h \\z \\u");

    // Update all fields
    doc.Fields.Update();

    server.SaveDocument("fields.docx", DocumentFormat.Docx);
}
```

A field created with `Fields.Create` has no result until it is updated: an inserted `TOC` stays empty in the saved file and in the PDF. Update the fields after the last change and before saving or exporting (`Field.Update()`, `Fields.Update()` or `Document.UpdateAllFields()`). A `TOC` lists paragraphs whose style has an outline level (the "Heading 1", "Heading 2", ... styles).

### Supported Field Codes (partial list)

| Field Code | Description |
|-----------|-------------|
| `PAGE` | Current page number |
| `NUMPAGES` | Total page count |
| `DATE \@ "format"` | Current date/time |
| `TOC` | Table of contents (with heading levels, hyperlinks) |
| `HYPERLINK "url"` | Hyperlink |
| `MERGEFIELD FieldName` | Mail merge placeholder |
| `DOCVARIABLE VarName` | Dynamically computed content |
| `INCLUDEPICTURE "path"` | Inline image |
| `IF condition "true" "false"` | Conditional field |
| `SEQ Identifier` | Sequential numbering |
| `STYLEREF StyleName` | Reference a styled paragraph |
| `SYMBOL number \f "FontName"` | Insert a symbol character |
| `DOCPROPERTY PropertyName` | Insert a document property value |
| `REF BookmarkName` | Reference content at a bookmark |

### Update a Specific Field

```csharp
// Update a single field
Field tocField = doc.Fields[0];
tocField.Update();

// Update all fields in the document
doc.Fields.Update();
```

### Read a Field's Code and Result

`Field` has no `Code` or `Result` text property. It has `CodeRange`, `ResultRange`, `Range`, `IsMergeField`, `Locked` and `ShowCodes`:

```csharp
foreach (Field f in doc.Fields)
{
    string code = doc.GetText(f.CodeRange).Trim();     // e.g. MERGEFIELD CustomerName
    string result = doc.GetText(f.ResultRange);        // the text shown in the document
    Console.WriteLine($"{code} -> {result}");
}
```

`doc.Fields` holds the fields of the main body only. For fields in a header, use the header's `SubDocument.Fields`.

### Convert a Field to Static Text

```csharp
Field field = doc.Fields[0];
DocumentRange resultRange = field.ResultRange; // DocumentRange containing the field result
field.Unlink(); // Replaces the field with its current result (static text)

// Or convert all fields at once
doc.Fields.Unlink();
```

## Content Controls

Content controls are interactive or structured containers in a document.

```csharp
// Access content controls (requires a document with content controls)
foreach (ContentControlBase cc in doc.ContentControls)
{
    Console.WriteLine($"Tag: {cc.Tag}, Type: {cc.ControlType}");
    if (cc.ControlType == ContentControlType.PlainText)
    {
        string value = doc.GetText(cc.Range);
        Console.WriteLine($"Value: {value}");
    }
}

// Insert new content controls at a position
ContentControlPlainText nameField = doc.ContentControls.InsertPlainTextControl(doc.Range.End);
nameField.Tag = "CustomerName";
nameField.Title = "Customer name";
```

> Other insert methods: `InsertRichTextControl`, `InsertCheckboxControl`, `InsertComboBoxControl`, `InsertDropDownListControl`, `InsertDatePickerControl`. Remove a control with `doc.ContentControls.Remove(control, isRemoveContent)`.

## Custom XML Parts

DOCX files can contain custom XML data. The Word Processing Document API allows reading, writing, and removing these parts.

```csharp
// Access custom XML parts in a loaded document
foreach (ICustomXmlPart part in doc.CustomXmlParts)
{
    Console.WriteLine(part.CustomXmlPartDocument.OuterXml); // System.Xml.XmlDocument
}

// Add a new custom XML part
string xml = "<root><item>Value</item></root>";
doc.CustomXmlParts.Add(xml);

// Remove a custom XML part
ICustomXmlPart partToRemove = doc.CustomXmlParts[0];
doc.CustomXmlParts.Remove(partToRemove);
```

## Track Changes

### Enable Track Changes

```csharp
using DevExpress.XtraRichEdit;
using DevExpress.XtraRichEdit.API.Native;

using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("input.docx", DocumentFormat.Docx);
    Document doc = server.Document;

    // Enable tracking
    DocumentTrackChangesOptions trackOptions = doc.TrackChanges;
    trackOptions.Enabled = true;
    trackOptions.TrackFormatting = true;
    trackOptions.TrackMoves = true;

    // Any modifications made here are recorded as revisions
    CharacterProperties cp = doc.BeginUpdateCharacters(doc.Paragraphs[0].Range);
    cp.Bold = true;
    doc.EndUpdateCharacters(cp);

    server.SaveDocument("tracked.docx", DocumentFormat.Docx);
}
```

### Change Display Options for Revisions

```csharp
TrackChangesOptions displayOpts = server.Options.Annotations.TrackChanges;
displayOpts.DisplayForReviewMode = DisplayForReviewMode.SimpleMarkup;
displayOpts.DisplayFormatting = DisplayFormatting.ColorOnly;
displayOpts.FormattingColor = RevisionColor.ClassicBlue;
displayOpts.DisplayInsertionStyle = DisplayInsertionStyle.Underline;
displayOpts.InsertionColor = RevisionColor.DarkRed;

// Hide all revision marks in PDF export
displayOpts.DisplayForReviewMode = DisplayForReviewMode.NoMarkup;
```

### Access Revisions

```csharp
RevisionCollection revisions = doc.Revisions;

// Get revisions from the main body
var bodyRevisions = revisions.Get(doc);

// Get revisions from a header
SubDocument header = doc.Sections[0].BeginUpdateHeader(HeaderFooterType.First);
var headerRevisions = revisions.Get(header);
doc.Sections[0].EndUpdateHeader(header);

// Get revisions in a specific range
var rangeRevisions = revisions.Get(doc.Paragraphs[0].Range);

// RevisionCollection and Get(...) are IEnumerable<Revision>: no Count property, no indexer.
int total = doc.Revisions.Count();                 // LINQ (using System.Linq)
List<Revision> list = revisions.Get(doc).ToList();
foreach (Revision r in list)
    Console.WriteLine($"{r.Type} by {r.Author}: '{doc.GetText(r.Range)}'"); // Revision has no Text property
```

### Accept and Reject Revisions

```csharp
// Accept all revisions in the document
doc.Revisions.AcceptAll(doc);

// Reject all revisions in the document
doc.Revisions.RejectAll(doc);

// Accept or reject by a condition (e.g., by author)
doc.Revisions.AcceptAll(r => r.Author == "Legal");
doc.Revisions.RejectAll(r => r.Author == "Sales");

// Or one by one. Read the text of a change before you accept or reject it: afterwards its range is gone.
foreach (Revision revision in doc.Revisions.Where(r => r.Author == "Janet Leverling").ToList())
{
    Console.WriteLine($"{revision.Type} by {revision.Author}: {doc.GetText(revision.Range)}");
    revision.Accept(); // or: revision.Reject();
}

// Reject all revisions in a specific section header
SubDocument hdr = doc.Sections[0].BeginUpdateHeader(HeaderFooterType.Odd);
doc.Revisions.RejectAll(hdr);
doc.Sections[0].EndUpdateHeader(hdr);
```

## Compare Documents

```csharp
using DevExpress.XtraRichEdit;
using DevExpress.XtraRichEdit.API.Native;

using (var server1 = new RichEditDocumentServer())
using (var server2 = new RichEditDocumentServer())
{
    server1.LoadDocument("original.docx", DocumentFormat.Docx);
    server2.LoadDocument("revised.docx", DocumentFormat.Docx);

    // Compare throws InvalidOperationException ("Compared documents must have no revisions") when a document
    // has tracked changes. Accept them (or reject them) first, depending on whether they were approved.
    Document original = server1.Document;
    Document revised = server2.Document;
    original.Revisions.AcceptAll();
    revised.Revisions.AcceptAll();

    // Compare — returns a new Document with revision marks
    Document result = RichEditDocumentServerExtensions.Compare(original, revised);

    // Save result to a new server
    using (var resultServer = new RichEditDocumentServer())
    {
        resultServer.Document.AppendDocumentContent(result.Range);
        resultServer.SaveDocument("comparison.docx", DocumentFormat.Docx);
    }
}
```

### Comparison Options

```csharp
CompareDocumentOptions compareOpts = new CompareDocumentOptions();
compareOpts.Author = "Reviewer";             // Author of the revision marks (empty when not set)
compareOpts.CompareFormatting = false;       // Ignore formatting changes
compareOpts.ComparisonLevel = ComparisonLevel.Word; // Word or Character (no Paragraph or Sentence level)

// Return the comparison as a new document
Document result = RichEditDocumentServerExtensions.Compare(original, revised, compareOpts);

// Or write the revision marks into one of the source documents
// RichEditDocumentServerExtensions.Compare(original, revised, compareOpts, ComparisonTargetType.Original);
```

> **Limitation**: Comments, tables, math equations, fields, and content controls are ignored when comparing.

## Merge Documents

```csharp
using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("document1.docx", DocumentFormat.Docx);

    // Append another document at the end (the format is detected from the file)
    server.Document.AppendDocumentContent("document2.docx");

    // Or insert at a specific position
    // server.Document.InsertDocumentContent(position, "document2.docx");

    // Control formatting behavior: overloads that take InsertOptions
    // also require an explicit DocumentFormat
    server.Document.InsertDocumentContent(server.Document.Range.End,
        "document3.docx", DocumentFormat.Docx, InsertOptions.KeepSourceFormatting);
    // Options: KeepSourceFormatting, MatchDestinationFormatting, UseDestinationStyles, KeepTextOnly, MergeFormatting

    server.SaveDocument("merged.docx", DocumentFormat.Docx);
}
```

### Merge with Section Boundaries

To preserve different page layouts (margins, paper size, headers/footers), insert each document into a new section. See the `merge-documents.md` article for the full `SectionsMerger` helper pattern.

```csharp
// Append a section break before inserting the next document
Section newSection = server.Document.AppendSection();
newSection.StartType = SectionStartType.NextPage;
server.Document.InsertDocumentContent(server.Document.Range.End,
    "next_doc.docx", DocumentFormat.Docx, InsertOptions.KeepSourceFormatting);
```

## Split Documents

Split by extracting content from specific ranges and saving to new files:

```csharp
using (var sourceServer = new RichEditDocumentServer())
{
    sourceServer.LoadDocument("long_doc.docx", DocumentFormat.Docx);
    Document source = sourceServer.Document;

    // Split at a specific section boundary
    for (int i = 0; i < source.Sections.Count; i++)
    {
        using (var partServer = new RichEditDocumentServer())
        {
            partServer.Document.AppendDocumentContent(source.Sections[i].Range);
            partServer.SaveDocument($"part_{i}.docx", DocumentFormat.Docx);
        }
    }
}
```

## Search and Replace

### Basic Search

```csharp
// Find all occurrences (case-insensitive)
DocumentRange[] found = doc.FindAll("old text", SearchOptions.None);

// Case-sensitive search
DocumentRange[] exact = doc.FindAll("OldText", SearchOptions.CaseSensitive);

// Whole word search
DocumentRange[] words = doc.FindAll("word", SearchOptions.WholeWord);
```

### Regex Search

```csharp
using System.Text.RegularExpressions;
// API.Native also has a Match class: alias it, or CS0104 "'Match' is an ambiguous reference"
using Match = System.Text.RegularExpressions.Match;

// Find all 6-letter words
Regex regex = new Regex(@"\b\w{6}\b");
DocumentRange[] matches = doc.FindAll(regex);

foreach (DocumentRange match in matches)
{
    string matched = doc.GetText(match);
    Console.WriteLine($"Found: {matched}");
}
```

### Search and Replace

`ReplaceAll` replaces every occurrence and returns the count. It searches only the `SubDocument` it is called on: the main body does not include headers, footers, text boxes or comments.

```csharp
// Body
int replaced = doc.ReplaceAll("{{ClientName}}", "Contoso Ltd.", SearchOptions.None);
replaced += doc.ReplaceAll(new Regex(@"\{\{Date\}\}"), DateTime.Today.ToString("d"));

// Every header and footer in use, of every section
HeaderFooterType[] types = { HeaderFooterType.Primary, HeaderFooterType.First, HeaderFooterType.Even };
foreach (Section section in doc.Sections)
{
    foreach (HeaderFooterType type in types)
    {
        if (section.HasHeader(type))
        {
            SubDocument header = section.BeginUpdateHeader(type);
            replaced += header.ReplaceAll("{{ClientName}}", "Contoso Ltd.", SearchOptions.None);
            section.EndUpdateHeader(header);
        }
        if (section.HasFooter(type))
        {
            SubDocument footer = section.BeginUpdateFooter(type);
            replaced += footer.ReplaceAll("{{ClientName}}", "Contoso Ltd.", SearchOptions.None);
            section.EndUpdateFooter(footer);
        }
    }
}
```

To replace with formatted content, or to inspect each match first, use `FindAll` and edit the ranges:

```csharp
// Replace text manually (FindAll + delete + insert)
DocumentRange[] occurrences = doc.FindAll("placeholder", SearchOptions.None);
// Iterate in reverse order to preserve positions
for (int i = occurrences.Length - 1; i >= 0; i--)
{
    doc.Delete(occurrences[i]);
    doc.InsertText(occurrences[i].Start, "replacement");
}
```

## Watermarks

`Document.WatermarkManager` adds a watermark to every header of every section, first-page and even-page headers included, in one call:

```csharp
using System.Drawing;

TextWatermarkOptions options = new TextWatermarkOptions
{
    Layout = WatermarkLayout.Diagonal,
    Color = Color.LightGray,
    FontFamily = "Calibri",
    Semitransparent = true
};
doc.WatermarkManager.SetText("CONFIDENTIAL", options);

// One header only: doc.WatermarkManager.SetText(section, HeaderFooterType.First, "CONFIDENTIAL", options);
// A picture: doc.WatermarkManager.SetImage(...); remove: doc.WatermarkManager.Remove();
```

It writes the watermark object that Word's Design > Watermark creates (WordArt in the header). The PDF draws it as outlines, so its text cannot be searched or selected.

For a custom shape instead, add it to **every header in use of every section**: a section with a different first page has its own first-page header, and each section can have its own headers. Put the shape behind the text, rotate it, and center it on the page. Make the box wide enough for the text at its font size, or the text wraps:

```csharp
using System.Drawing;
using DevExpress.Office.Utils;

foreach (Section section in doc.Sections)
{
    var types = new List<HeaderFooterType> { HeaderFooterType.Primary };
    if (section.DifferentFirstPage) types.Add(HeaderFooterType.First);
    if (doc.DifferentOddAndEvenPages) types.Add(HeaderFooterType.Even);
    foreach (HeaderFooterType type in types)
    {
        SubDocument header = section.BeginUpdateHeader(type);
        Shape box = header.Shapes.InsertTextBox(header.Range.Start,
            new SizeF(Units.InchesToDocumentsF(7.5f), Units.InchesToDocumentsF(1.5f)));
        box.TextWrapping = TextWrappingType.BehindText;
        box.RotationAngle = -45;
        box.RelativeHorizontalPosition = ShapeRelativeHorizontalPosition.Page;
        box.HorizontalAlignment = ShapeHorizontalAlignment.Center;
        box.RelativeVerticalPosition = ShapeRelativeVerticalPosition.Page;
        box.VerticalAlignment = ShapeVerticalAlignment.Center;
        box.Fill.SetNoFill();
        box.Line.Fill.SetNoFill();

        SubDocument text = box.TextBox.Document;
        text.AppendText("CONFIDENTIAL");
        text.Paragraphs[0].Alignment = ParagraphAlignment.Center;
        CharacterProperties font = text.BeginUpdateCharacters(text.Range);
        font.FontSize = 80;
        font.Bold = true;
        font.ForeColor = Color.LightGray;
        text.EndUpdateCharacters(font);
        section.EndUpdateHeader(header);
    }
}
```

## Hyphenation

```csharp
// Enable automatic hyphenation for the document
doc.Hyphenation = true;
doc.HyphenateCaps = false;

// Disable hyphenation for a specific paragraph
ParagraphProperties pp = doc.BeginUpdateParagraphs(doc.Paragraphs[0].Range);
pp.SuppressHyphenation = true;
doc.EndUpdateParagraphs(pp);
```

## VBA Macros

When loading a DOCM file, the VBA project is preserved. You can delete VBA modules but cannot add new ones.

```csharp
using (var server = new RichEditDocumentServer())
{
    server.LoadDocument("macro-enabled.docm", DocumentFormat.Docm);
    Document doc = server.Document;

    // Access VBA project (if present)
    if (doc.VbaProject != null)
    {
        // List modules
        foreach (var module in doc.VbaProject.Modules)
        {
            Console.WriteLine($"Module: {module.Name}");
        }

        // Remove a module (cannot add new modules)
        // doc.VbaProject.Modules.Remove(module);
    }

    // Save back as DOCM to preserve macros
    server.SaveDocument("output.docm", DocumentFormat.Docm);
}
```

## Document Properties

```csharp
// Built-in document properties
doc.DocumentProperties.Title = "My Report";
doc.DocumentProperties.Author = "My Application";
doc.DocumentProperties.Company = "Acme Corp";
doc.DocumentProperties.Keywords = "report, quarterly";

// Other built-in properties: Subject, Category, Description, Manager, Creator, LastModifiedBy,
// Created, Modified, LastPrinted (DateTime), Revision (int), Application, AppVersion, Template, ...
// (there is no CreatedDate, ModifiedDate or RevisionNumber)
doc.DocumentProperties.LastModifiedBy = "";

// Custom document properties
doc.CustomProperties.Add("ProjectCode", "PROJ-2025-001");
```

## Troubleshooting

- **`Compare` throws exception**: Both input documents must have zero existing tracked revisions. Call `doc.Revisions.AcceptAll(doc)` first.
- **Field result is `{FIELD}` placeholder**: Call `doc.Fields.Update()` after inserting fields.
- **Regex search returns no results**: Verify the pattern with `System.Text.RegularExpressions.Regex` independently before passing to `FindAll`.
- **Watermark missing on some pages**: Use `WatermarkManager.SetText`, or add the shape to every header in use of every section (first-page headers too).
- **VBA modules cannot be added**: This is a known limitation — you can only delete modules; use a pre-built DOCM template if you need macros.
- **Merge loses header/footer**: Headers/footers belong to sections. When using `AppendDocumentContent`, copy headers/footers manually using `BeginUpdateHeader`/`EndUpdateHeader` pattern (see merge-documents.md).
