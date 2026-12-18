# Fields, Document Variables, and Mail Merge

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Insert a field (`DATE`, `PAGE`, `IF`, `=` formula, `MERGEFIELD`, `DOCVARIABLE`, `INCLUDEPICTURE`, `TOC`) or a field with nested fields
- Build a table of contents with page numbers
- Calculate field results (`UpdateAllFields`, `UpdateFields`), keep a result (`Locked`), read field codes and results
- Supply DOCVARIABLE values from code (text, formatted content, or a picture)
- Fill a template with one data record, or mail merge a list, `DataTable`, or `DataSet` into letters, invoices, or labels
- Put each record on a new page (section), in one shared table, or in its own document
- Show per-record values in headers and footers
- Build master-detail reports (merge regions)
- Insert a different picture per record (logo, photo, signature)
- Track, change, or cancel the merge record by record

## Concept

A `Field` is an inline element (`Paragraph.InlineElements`). `Field.Code` and `Field.Result` are `FieldFragment` objects that can hold `TextFragment`s, nested `Field`s, and other elements. **The API never calculates a field on its own**: a new field has an empty `Result` until you call `WordDocument.UpdateAllFields()`, `DocumentFragment.UpdateAllFields()`, or `DocumentFragment.UpdateFields(...)`. `FieldUpdateOptions` passes a data source (for `MERGEFIELD`) and an `IDocumentVariableProvider` (for `DOCVARIABLE`) to an update.

Mail merge is `WordDocument.MailMerge(MailMergeOptions, ...)`. The template keeps its fields and is not modified; the merged output contains field results only (merged fields are replaced by their results).

## Insert, Update, and Read Fields

```csharp
using System;
using DevExpress.Docs.Word;

using var document = new WordDocument();

// A field with a text code
Paragraph dateParagraph = document.Body.AddParagraph("Report date: ");
var dateField = new Field(@"DATE \@ ""MMMM d, yyyy""");
dateParagraph.InlineElements.Add(dateField);

// Nested fields: build the code from text fragments and Field objects
Paragraph statusParagraph = document.Body.AddParagraph("Status: ");
var ifField = new Field();
ifField.Code.Add(new TextFragment("IF "));
ifField.Code.Add(new Field("= 2 + 2"));
ifField.Code.Add(new TextFragment(@" = 4 ""Passed"" ""Failed"""));
statusParagraph.InlineElements.Add(ifField);

Console.WriteLine(dateField.Result.Count);          // 0: not calculated on insert
document.UpdateAllFields();                         // body, headers, footers, comments, text boxes

Console.WriteLine(dateField.Result.GetText());      // e.g. November 23, 2026
Console.WriteLine(ifField.Result.GetText());        // Passed
Console.WriteLine(ifField.Code.GetText());          // IF 4 = 4 "Passed" "Failed" (nested results)
Console.WriteLine(dateField.GetText());             // result text only

// Locked fields keep their current result
var fixedDate = new Field(@"DATE \@ ""yyyy-MM-dd""") { Locked = true };
fixedDate.Result.Add(new TextFragment("2026-01-01"));
document.Body.AddParagraph("Issued: ").InlineElements.Add(fixedDate);

// Update selected fields only
var timeField = new Field(@"TIME \@ ""HH:mm""");
document.Body.AddParagraph("Time: ").InlineElements.Add(timeField);
document.Body.UpdateFields(timeField, fixedDate);
Console.WriteLine(fixedDate.Result.GetText());      // 2026-01-01

// Find fields in a loaded document
foreach (Block block in document.Body)
    if (block is Paragraph paragraph)
        foreach (Inline inline in paragraph.InlineElements)
            if (inline is Field field)
                Console.WriteLine($"{field.Code.GetText()} => {field.Result.GetText()}");
```

| Member | Purpose |
|---|---|
| `new Field(string code)` / `new Field()` + `Code.Add(...)` | Create a field with a text code / with nested fields |
| `Field.Code`, `Field.Result` | `FieldFragment`: `Add`, `Insert`, `Remove`, `RemoveAt`, `Clear`, `Count`, indexer, `GetText()` |
| `Field.GetText()` | Result text |
| `Field.Locked` | Updates do not change the result |
| `WordDocument.UpdateAllFields([FieldUpdateOptions])` | Update every field in the document |
| `DocumentFragment.UpdateAllFields([options])` | Update fields in one fragment (body, comment content, text box) |
| `DocumentFragment.UpdateFields(params Field[])`, `UpdateFields(options, params Field[])`, `UpdateFields(IEnumerable<Field>[, options])` | Update selected fields |
| `FieldUpdateOptions` | `DataSource`, `DataMember`, `ActiveRecordIndex`, `DocumentVariableProvider` |
| `PdfExportOptions.UpdateFieldsBeforeExport` | Update fields during PDF export ([PDF Export](export-pdf.md)) |

Results of an update:

| Field | Result after `UpdateAllFields()` |
|---|---|
| `DATE`, `TIME`, `IF`, `=` formula | Calculated |
| `PAGE`, `NUMPAGES` in the body | The page number and the page count: the update lays out the pages. In headers and footers the result stays empty, but PDF export renders correct page numbers. |
| `PAGEREF bookmark` | The number of the page with the bookmark |
| `MERGEFIELD Name` without a data source | `«Name»` |
| `DOCVARIABLE` without a provider, unknown field types | Empty |
| `TOC` | One paragraph per heading: the heading text, a tab, and the page number. See [Table of Contents](#table-of-contents-toc). |

Updates replace the elements of `Field.Result`: re-read `Result` after an update instead of keeping references to old result elements. Nested fields are updated before the field that contains them.

Field codes in `MERGEFIELD`/`DATE` switches work as in Word: `\# "#,##0.00"`, `\@ "yyyy-MM-dd"`, `\* Upper`, `\b "text before"`, `\f "text after"`. To use a field inside another field's code (for example a `MERGEFIELD` in an `IF` condition), add a nested `Field` object. Braces typed as text (`"IF { MERGEFIELD Total } > 100 ..."`) are not parsed as a nested field.

## Table of Contents (TOC)

Insert a `TOC` field and call `UpdateAllFields()`. The update lays out the pages and fills the field with one paragraph per heading, with page numbers.

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading1);   // TOC \o uses outline levels of heading styles
document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading2);

var toc = new Field(@"TOC \o ""1-3"" \h \z \u");
document.Body.AddParagraph().InlineElements.Add(toc);
document.Body.AddParagraph("Introduction").StyleName = "Heading 1";
document.Body.AddParagraph("Some text.");
Paragraph chapter = document.Body.AddParagraph("Details");
chapter.StyleName = "Heading 1";
chapter.Properties.PageBreakBefore = true;
document.Body.AddParagraph("Subtopic").StyleName = "Heading 2";

document.UpdateAllFields();
Console.WriteLine(toc.Result.GetText());    // Introduction<TAB>1, Details<TAB>2, Subtopic<TAB>2 (one paragraph each)

using var stream = File.Create("Toc.docx");
document.Save(stream, DocumentFormat.Docx);   // the TOC result is saved
```

- A later `UpdateAllFields()` (for example after a merge or a `DOCVARIABLE` update) rebuilds the TOC from the current headings. An update of a loaded document keeps the entries and page numbers.
- A TOC with no matching headings gets the result "No table of contents entries found."
- `PAGEREF` fields get their page numbers in the same update.

## DOCVARIABLE Fields and IDocumentVariableProvider

`DOCVARIABLE Name [arguments]` calls `IDocumentVariableProvider.GetValue(name, arguments)` during an update or a mail merge. Return a `DocumentVariableValue`, or `null` to leave the result empty.

| `DocumentVariableValue` member | Meaning |
|---|---|
| `new DocumentVariableValue(string text)` | Plain text result |
| `new DocumentVariableValue(WordDocument content)` | Formatted content (paragraphs, tables, pictures, hyperlinks) |
| `new DocumentVariableValue(DXImage image)` | A picture (`DevExpress.Drawing.DXImage`) |
| `KeepLastParagraph` | Keep the last paragraph mark of the inserted document (default `false`) |
| `PreserveInsertedContentFormatting` | Keep the inserted content formatting (default `false`) |
| `FieldLocked` | Lock the field after the update (default `false`) |
| `Text`, `Content` | The value passed to the constructor |

```csharp
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Word;

using var document = new WordDocument();
document.Body.AddParagraph().InlineElements.Add(new Field(@"DOCVARIABLE Greeting ""John Smith"""));
document.Body.AddParagraph().InlineElements.Add(new Field("DOCVARIABLE Signature"));

document.UpdateAllFields(new FieldUpdateOptions {
    DocumentVariableProvider = new VariableProvider()
});

using var stream = File.Create("Variables.docx");
document.Save(stream, DocumentFormat.Docx);

class VariableProvider : IDocumentVariableProvider {
    public DocumentVariableValue GetValue(string variableName, IList<string> arguments) {
        if (variableName == "Greeting" && arguments.Count > 0)
            return new DocumentVariableValue($"Dear {arguments[0]},");
        if (variableName == "Signature") {
            // The API takes the content of this document; do not dispose it here
            var signature = new WordDocument();
            signature.Body.AddParagraph("Best regards,");
            signature.Body.AddParagraph("DevExpress Team");
            return new DocumentVariableValue(signature) { KeepLastParagraph = true };
        }
        return null;   // other variables stay empty
    }
}
```

## Inspect a Template Before Filling It

Before you fill an existing template, list what it contains in **every part**. The markers decide the approach: `MERGEFIELD`s call for `MailMerge` (or `UpdateAllFields` for one record), `TableStart:`/`TableEnd:` merge fields mark a master-detail region, and plain-text placeholders call for `ReplaceText`. A dump of `TextFragment` text, or of `Paragraph.GetText()`, does not show field codes: a template filled that way keeps its merge fields.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;

// A sample template: a merge field in the header and the body, an order region in a table, a text placeholder
using (var sample = new WordDocument()) {
    var header = new Header();
    header.AddParagraph("Invoice for ").InlineElements.Add(new Field("MERGEFIELD Name"));
    sample.Sections[0].Headers[HeaderFooterType.Odd] = header;
    sample.Body.AddParagraph("Customer ID: ").InlineElements.Add(new Field("MERGEFIELD Id"));
    var table = new Table(1, 2);
    var first = new Paragraph();
    first.InlineElements.Add(new Field("MERGEFIELD TableStart:Orders"));
    first.InlineElements.Add(new Field("MERGEFIELD Product"));
    table.Rows[0].Cells[0].Content.Add(first);
    var second = new Paragraph();
    second.InlineElements.Add(new Field("MERGEFIELD Amount"));
    second.InlineElements.Add(new Field("MERGEFIELD TableEnd:Orders"));
    table.Rows[0].Cells[1].Content.Add(second);
    sample.Body.Add(table);
    sample.Body.AddParagraph("Note: {{Note}}");
    using var output = File.Create("invoice-template.docx");
    sample.Save(output, DocumentFormat.Docx);
}

using FileStream input = File.OpenRead("invoice-template.docx");
using var template = new WordDocument(input);
foreach (Paragraph paragraph in GetAllParagraphs(template)) {
    foreach (Field field in paragraph.InlineElements.OfType<Field>())
        Console.WriteLine($"Field: {field.Code.GetText().Trim()}");
    string text = paragraph.GetText();
    if (text.Contains("{{"))
        Console.WriteLine($"Placeholder text: {text.TrimEnd()}");
}
// Field: MERGEFIELD Id
// Field: MERGEFIELD TableStart:Orders
// Field: MERGEFIELD Product
// Field: MERGEFIELD Amount
// Field: MERGEFIELD TableEnd:Orders
// Placeholder text: Note: {{Note}}
// Field: MERGEFIELD Name                 (the header)

// Paragraphs of every part, table cells included
static IEnumerable<Paragraph> GetAllParagraphs(WordDocument document) {
    foreach (IEnumerable<Block> part in GetAllParts(document))
        foreach (Paragraph paragraph in GetParagraphs(part))
            yield return paragraph;
}

static IEnumerable<Paragraph> GetParagraphs(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is Paragraph paragraph)
            yield return paragraph;
        else if (block is Table table)
            foreach (TableRow row in table.Rows)
                foreach (TableCell cell in row.Cells)
                    foreach (Paragraph nested in GetParagraphs(cell.Content))
                        yield return nested;
    }
}

// Every part with its own text: body, headers, footers, comments, replies, and the text boxes in each
static List<IEnumerable<Block>> GetAllParts(WordDocument document) {
    var parts = new List<IEnumerable<Block>> { document.Body };
    foreach (Section section in document.Sections) {
        foreach (Header header in section.Headers)
            if (!parts.Contains(header))      // sections can share one header object
                parts.Add(header);
        foreach (Footer footer in section.Footers)
            if (!parts.Contains(footer))
                parts.Add(footer);
    }
    foreach (Comment comment in document.Comments) {
        parts.Add(comment.Content);
        foreach (Reply reply in comment.Replies)
            parts.Add(reply.Content);
    }
    for (int i = 0; i < parts.Count; i++)     // the list grows: text boxes inside text boxes are found too
        foreach (Shape textBox in GetTextBoxes(parts[i]))
            parts.Add(textBox.Content);
    return parts;
}

// Text boxes in paragraphs and table cells, also inside groups and canvases
static IEnumerable<Shape> GetTextBoxes(IEnumerable<Block> blocks) {
    foreach (Block block in blocks) {
        if (block is Paragraph paragraph) {
            foreach (Shape shape in GetTextBoxShapes(paragraph.InlineElements))
                yield return shape;
        }
        else if (block is Table table)
            foreach (TableRow row in table.Rows)
                foreach (TableCell cell in row.Cells)
                    foreach (Shape shape in GetTextBoxes(cell.Content))
                        yield return shape;
    }
}

static IEnumerable<Shape> GetTextBoxShapes(IEnumerable<Inline> elements) {
    foreach (Inline element in elements) {
        if (element is Shape shape && shape.Content != null)
            yield return shape;
        else if (element is ContainerShapeBase container)
            foreach (Shape nested in GetTextBoxShapes(container.Shapes))
                yield return nested;
    }
}
```

The helpers are explained in [Every Paragraph of the Document](text-and-paragraphs.md#every-paragraph-of-the-document). A field nested in another field's code (for example a `MERGEFIELD` inside an `IF`) is in `field.Code`, not in `InlineElements`: walk `field.Code.OfType<Field>()` too if the template uses `IF` fields.

## Fill a Template with One Record (No Merge)

`UpdateAllFields(FieldUpdateOptions)` fills `MERGEFIELD`s with one record (`ActiveRecordIndex`, zero-based) and keeps the fields in the document, so you can update again with another record.

```csharp
using System.Data;
using System.IO;
using DevExpress.Docs.Word;

var customers = new DataTable("Customers");
customers.Columns.Add("Name");
customers.Columns.Add("City");
customers.Rows.Add("Maria Anders", "Berlin");
customers.Rows.Add("Thomas Hardy", "London");

using var document = new WordDocument();
Paragraph paragraph = document.Body.AddParagraph("Customer: ");
paragraph.InlineElements.Add(new Field("MERGEFIELD Name"));
paragraph.AddText(", ");
paragraph.InlineElements.Add(new Field("MERGEFIELD City"));

document.UpdateAllFields(new FieldUpdateOptions {
    DataSource = customers,
    ActiveRecordIndex = 1          // Thomas Hardy, London
});

using var stream = File.Create("Customer.docx");
document.Save(stream, DocumentFormat.Docx);
```

## Mail Merge

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Word;

var customers = new List<Customer> {
    new Customer { Name = "Maria Anders", City = "Berlin", Total = 1234.5m },
    new Customer { Name = "Thomas Hardy", City = "London", Total = 80m }
};

using var template = new WordDocument();
Paragraph greeting = template.Body.AddParagraph("Dear ");
greeting.InlineElements.Add(new Field("MERGEFIELD Name"));
greeting.AddText(",");
Paragraph message = template.Body.AddParagraph("Your order total is ");
message.InlineElements.Add(new Field(@"MERGEFIELD Total \# ""#,##0.00"""));
message.AddText(". Store: ");
message.InlineElements.Add(new Field("MERGEFIELD City"));

var options = new MailMergeOptions {
    DataSource = customers,
    MergeMode = MergeMode.NewSection          // each record starts on a new page
};

// 1. Get the merged document
using (WordDocument merged = template.MailMerge(options)) {
    Console.WriteLine(merged.Sections.Count);   // 2
    using var output = File.Create("Letters.docx");
    merged.Save(output, DocumentFormat.Docx);
}

// 2. Write the result to a stream, or get it as a byte array
using (var rtfStream = File.Create("Letters.rtf"))
    template.MailMerge(options, rtfStream, DocumentFormat.Rtf);
byte[] docx = template.MailMerge(options, DocumentFormat.Docx);

public class Customer {
    public string Name { get; set; }
    public string City { get; set; }
    public decimal Total { get; set; }
}
```

`MailMerge` overloads:

| Overload | Result |
|---|---|
| `MailMerge(MailMergeOptions)` | New `WordDocument` (dispose it) |
| `MailMerge(MailMergeOptions, Stream, DocumentFormat)` | Writes the merged document to the stream |
| `MailMerge(MailMergeOptions, DocumentFormat)` | `byte[]` in the format |
| `MailMerge(MailMergeOptions, IMailMergeDocumentConsumer)` | One `WordDocument` per record, passed to `Consume(recordIndex, document)`. Not for templates with merge regions (see [One Document per Record](#one-document-per-record)) |

`MailMergeOptions`:

| Property | Default | Meaning |
|---|---|---|
| `DataSource` | `null` | `IList`/`IList<T>` of objects (incl. arrays and anonymous types), `DataTable`, or `DataSet` |
| `DataMember` | `null` | Table name when `DataSource` is a `DataSet` |
| `MergeMode` | `NewParagraph` | `NewParagraph`, `NewSection`, `JoinTables` (see below) |
| `FirstRecordIndex`, `LastRecordIndex` | `0`, `-1` (last record) | Zero-based record range |
| `HeaderFooterLinkToPrevious` | `true` | Link headers/footers of each record section to the previous one |
| `CopyTemplateStyles` | `false` | `false`: the result gets only styles that merged content uses. `true`: all template styles |
| `NumberedListRestart` | `None` | `MailMergeNumberingRestart.None` (numbering continues through records), `Always`, `AlwaysExceptParagraphStyles` |
| `RegionStartTag`, `RegionEndTag` | empty (means `TableStart`/`TableEnd`) | Custom region tags, e.g. `BeginGroup`/`EndGroup` |
| `DocumentVariableProvider` | `null` | Provider for `DOCVARIABLE` fields in each record |
| `Callback` | `null` | `IMailMergeCallback` to track, edit, or cancel |

### Data Sources

```csharp
using System;
using System.Data;
using DevExpress.Docs.Word;

var table = new DataTable("Customers");
table.Columns.Add("Name");
table.Columns.Add("City");
table.Rows.Add("Maria Anders", "Berlin");
table.Rows.Add("Thomas Hardy", "London");
var dataSet = new DataSet();
dataSet.Tables.Add(table);

using var template = new WordDocument();
Paragraph paragraph = template.Body.AddParagraph();
paragraph.InlineElements.Add(new Field("MERGEFIELD Name"));
paragraph.AddText(" - ");
paragraph.InlineElements.Add(new Field("MERGEFIELD City"));

using WordDocument fromTable = template.MailMerge(new MailMergeOptions { DataSource = table });
using WordDocument fromDataSet = template.MailMerge(new MailMergeOptions {
    DataSource = dataSet,
    DataMember = "Customers"        // required for a DataSet
});
using WordDocument fromArray = template.MailMerge(new MailMergeOptions {
    DataSource = new[] { new { Name = "Ana Trujillo", City = "Mexico" } }
});
using WordDocument secondOnly = template.MailMerge(new MailMergeOptions {
    DataSource = table, FirstRecordIndex = 1, LastRecordIndex = 1
});

Console.WriteLine(fromDataSet.Body.GetText());   // two paragraphs: Maria Anders - Berlin, Thomas Hardy - London
Console.WriteLine(secondOnly.Body.GetText());    // Thomas Hardy - London
```

Data source pitfalls (none of them throws):
- A `DataSet` without `DataMember`, a `List<Dictionary<string, object>>`, or a missing column name gives empty values.
- A LINQ query (`IEnumerable<T>` that is not an `IList`) gives an **empty document**. Call `.ToList()`.
- An empty list or `DataSource = null` gives an empty document.

### Separate Records: MergeMode

| `MergeMode` | Result (3 records) |
|---|---|
| `NewParagraph` (default) | Template copies follow each other in one section. A template table is repeated per record (3 tables). |
| `NewSection` | One section per record (`SectionBreakNextPage`): each record starts on a new page. An empty paragraph with the section break mark ends each record. |
| `JoinTables` | If the template is a table row with merge fields, all records become rows of one table (1 table, 3 rows). If the template has other content (for example a title paragraph before the table), records are not joined: you get one table per record. |

### Merge Fields in Headers and Footers

Headers and footers are per section. To show each record's values in the header or footer, use `MergeMode.NewSection` and `HeaderFooterLinkToPrevious = false`.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Word;

var customers = new List<Customer> { new() { Name = "Maria Anders" }, new() { Name = "Thomas Hardy" } };

using var template = new WordDocument();
template.Body.AddParagraph("Dear ").InlineElements.Add(new Field("MERGEFIELD Name"));
var header = new Header();
header.AddParagraph("Statement for ").InlineElements.Add(new Field("MERGEFIELD Name"));
template.Sections[0].Headers[HeaderFooterType.Odd] = header;

using WordDocument merged = template.MailMerge(new MailMergeOptions {
    DataSource = customers,
    MergeMode = MergeMode.NewSection,
    HeaderFooterLinkToPrevious = false
});
foreach (Section section in merged.Sections)
    Console.WriteLine(section.Headers[HeaderFooterType.Odd].GetText());   // Statement for Maria Anders / ... Thomas Hardy

using var output = File.Create("Statements.pdf");
merged.ExportToPdf(output);

public class Customer { public string Name { get; set; } }
```

| Settings | Header values |
|---|---|
| `NewSection` + `HeaderFooterLinkToPrevious = false` | Each section shows its own record |
| `NewSection` + `HeaderFooterLinkToPrevious = true` (default) | All sections show the **first** record |
| `NewParagraph` (any link setting) | One section: the header shows the first record |

### Master-Detail Reports (Merge Regions)

A region between `MERGEFIELD TableStart:Orders` and `MERGEFIELD TableEnd:Orders` repeats for each item of the `Orders` collection of the current record. To repeat a table row, put the start field in the first cell and the end field in the last cell of the row.

```csharp
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Word;

var customers = new List<Customer> {
    new Customer { Name = "Maria Anders", Orders = new List<Order> {
        new Order { Product = "Chai", Quantity = 10 }, new Order { Product = "Chang", Quantity = 5 } } },
    new Customer { Name = "Thomas Hardy", Orders = new List<Order> {
        new Order { Product = "Tofu", Quantity = 8 } } }
};

using var template = new WordDocument();
template.Body.AddParagraph("Orders of ").InlineElements.Add(new Field("MERGEFIELD Name"));

var table = new Table(2, 2);
table.Rows[0].Cells[0].Content.Add(new Paragraph("Product"));
table.Rows[0].Cells[1].Content.Add(new Paragraph("Quantity"));
var product = new Paragraph();
product.InlineElements.Add(new Field("MERGEFIELD TableStart:Orders"));
product.InlineElements.Add(new Field("MERGEFIELD Product"));
table.Rows[1].Cells[0].Content.Add(product);
var quantity = new Paragraph();
quantity.InlineElements.Add(new Field("MERGEFIELD Quantity"));
quantity.InlineElements.Add(new Field("MERGEFIELD TableEnd:Orders"));
table.Rows[1].Cells[1].Content.Add(quantity);
template.Body.Add(table);

using WordDocument report = template.MailMerge(new MailMergeOptions {
    DataSource = customers,
    MergeMode = MergeMode.NewSection
});   // table 1: header + 2 rows, table 2: header + 1 row

using var output = File.Create("Orders.docx");
report.Save(output, DocumentFormat.Docx);

public class Customer { public string Name { get; set; } public List<Order> Orders { get; set; } }
public class Order { public string Product { get; set; } public int Quantity { get; set; } }
```

- A region can also span paragraphs: put `TableStart:Orders` and `TableEnd:Orders` in their own paragraphs around the detail paragraphs. The marker paragraphs stay in the result as empty paragraphs.
- A paragraph with both the start and end of a region (or two region markers) makes `MailMerge` throw `Exception` ("Cannot merge the document.") with an `InvalidOperationException` in `InnerException`.
- Templates with other tags (`MERGEFIELD BeginGroup:Orders`): set `RegionStartTag = "BeginGroup"`, `RegionEndTag = "EndGroup"`. Without these settings the region is not recognized and the detail rows come out empty.

### One Document per Record

Merge one record at a time: set `FirstRecordIndex` and `LastRecordIndex` to the same index (or pass a one-item list). This works for every template, including master-detail templates with `TableStart:`/`TableEnd:` regions.

```csharp
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Word;

var customers = new List<Customer> {
    new Customer { Id = "C1001", Name = "Maria Anders", Orders = new List<Order> {
        new Order { Product = "Chai", Quantity = 10 }, new Order { Product = "Chang", Quantity = 5 } } },
    new Customer { Id = "C1002", Name = "Thomas Hardy", Orders = new List<Order> {
        new Order { Product = "Tofu", Quantity = 8 } } }
};

// Template: a heading with the customer name and a table row that repeats for each order.
using var template = new WordDocument();
template.Body.AddParagraph("Invoice for ").InlineElements.Add(new Field("MERGEFIELD Name"));
var table = new Table(1, 2);
var product = new Paragraph();
product.InlineElements.Add(new Field("MERGEFIELD TableStart:Orders"));
product.InlineElements.Add(new Field("MERGEFIELD Product"));
table.Rows[0].Cells[0].Content.Add(product);
var quantity = new Paragraph();
quantity.InlineElements.Add(new Field("MERGEFIELD Quantity"));
quantity.InlineElements.Add(new Field("MERGEFIELD TableEnd:Orders"));
table.Rows[0].Cells[1].Content.Add(quantity);
template.Body.Add(table);
template.Body.AddParagraph("Thank you.");

Directory.CreateDirectory("invoices");
for (int i = 0; i < customers.Count; i++) {
    MailMergeOptions options = new MailMergeOptions {
        DataSource = customers,
        FirstRecordIndex = i,      // merge only record i
        LastRecordIndex = i
    };
    using WordDocument invoice = template.MailMerge(options);
    using FileStream output = File.Create(Path.Combine("invoices", customers[i].Id + ".docx"));
    invoice.Save(output, DocumentFormat.Docx);
}
// invoices/C1001.docx: Maria Anders with Chai and Chang; invoices/C1002.docx: Thomas Hardy with Tofu

public class Customer { public string Id { get; set; } public string Name { get; set; } public List<Order> Orders { get; set; } }
public class Order { public string Product { get; set; } public int Quantity { get; set; } }
```

For a template **without** merge regions, the `IMailMergeDocumentConsumer` overload does the same in one call. With regions, do not use it: `Consume` is also called for every row of a region, with the row's index inside that region, before the call for the record itself. A consumer that names files or looks up data by `recordIndex` then crashes (`ArgumentOutOfRangeException`, wrapped in "Cannot merge the document.") or overwrites files with single-row fragments.

```csharp
using System.Collections.Generic;
using System.IO;
using DevExpress.Docs.Word;

var customers = new List<Customer> { new() { Name = "Maria Anders" }, new() { Name = "Thomas Hardy" } };

using var template = new WordDocument();
template.Body.AddParagraph("Dear ").InlineElements.Add(new Field("MERGEFIELD Name"));

Directory.CreateDirectory("letters");
template.MailMerge(new MailMergeOptions { DataSource = customers }, new LetterWriter());

public class Customer { public string Name { get; set; } }

class LetterWriter : IMailMergeDocumentConsumer {
    public void Consume(int recordIndex, WordDocument document) {
        using (document) {   // you own each document: dispose it
            using var stream = File.Create(Path.Combine("letters", $"Letter{recordIndex + 1}.pdf"));
            document.ExportToPdf(stream);
        }
    }
}
```

### Track, Change, or Cancel the Merge

```csharp
using System;
using System.Collections.Generic;
using DevExpress.Docs.Word;

var customers = new List<Customer> { new() { Name = "Maria Anders" }, new() { Name = "Thomas Hardy" } };
using var template = new WordDocument();
template.Body.AddParagraph("Dear ").InlineElements.Add(new Field("MERGEFIELD Name"));

using WordDocument merged = template.MailMerge(new MailMergeOptions {
    DataSource = customers,
    Callback = new MergeTracker()
});
Console.WriteLine(merged.Body.GetText());

public class Customer { public string Name { get; set; } }

class MergeTracker : IMailMergeCallback {
    public bool MergeStarted(WordDocument target) => true;                 // false: nothing is merged
    public bool RecordStarted(int recordIndex, WordDocument target, WordDocument record) => true;
    public bool RecordFinished(int recordIndex, WordDocument target, WordDocument record) {
        ((Paragraph)record.Body[0]).AddText($" (#{recordIndex + 1})");    // edit merged record content
        return true;                                                       // false: drop this record AND stop
    }
    public void MergeFinished(WordDocument target) =>
        target.Body.AddParagraph("Contact us if you have questions.");
}
```

In `NewParagraph` mode, a paragraph added in `RecordFinished` with `record.Body.AddParagraph(...)` comes out after an empty paragraph and is glued to the first paragraph of the next record (`Record 1Dear Thomas Hardy`). Edit existing paragraphs, or use `MergeMode.NewSection`.

Returning `false` cancels the whole merge; it does not skip one record. To skip records, filter the data source before the merge. `MergeFinished` runs after a cancel in `RecordStarted`/`RecordFinished`, but not after `MergeStarted` returns `false`.

## Pictures from Data (Per-Record Images)

`MERGEFIELD` switches do not insert pictures. Two field combinations do. Both use a `MERGEFIELD` nested in the code of another field; the merged document contains the `PictureShape` directly (the fields are gone).

**Option A (recommended): `DOCVARIABLE` + provider returning a `DXImage`.** The field code is `DOCVARIABLE Logo "{ MERGEFIELD Logo }"`. For each record the `MERGEFIELD` is calculated first, so `GetValue` receives the record value (a file path, a key, an id) in `arguments[0]`. The image is embedded with its real size, and it works with any image source (files, database bytes, a web service).

**Option B: `INCLUDEPICTURE "{ MERGEFIELD Logo }" \d`.** No code needed, but the picture is a linked `UriOfficeImage`. The value must be an **absolute** path or URI: a relative path (`"red.png"`) or a missing file does not throw; you get a broken-image placeholder (87.5 x 87.5) in the output.

```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using DevExpress.Docs.Word;
using DevExpress.Drawing;

// Data: a path per record (could also be a database key)
var customers = new List<Customer> {
    new() { Name = "Red Company",  Logo = Path.GetFullPath("red.png") },
    new() { Name = "Blue Company", Logo = Path.GetFullPath("blue.png") }
};

using var template = new WordDocument();

// Option A: DOCVARIABLE Logo "{ MERGEFIELD Logo }"
var logoField = new Field();
logoField.Code.Add(new TextFragment("DOCVARIABLE Logo \""));
logoField.Code.Add(new Field("MERGEFIELD Logo"));
logoField.Code.Add(new TextFragment("\""));
template.Body.AddParagraph().InlineElements.Add(logoField);

template.Body.AddParagraph("Customer: ").InlineElements.Add(new Field("MERGEFIELD Name"));

// Option B: INCLUDEPICTURE "{ MERGEFIELD Logo }" \d (needs absolute paths)
var includeField = new Field();
includeField.Code.Add(new TextFragment("INCLUDEPICTURE \""));
includeField.Code.Add(new Field("MERGEFIELD Logo"));
includeField.Code.Add(new TextFragment("\" \\d"));
template.Body.AddParagraph().InlineElements.Add(includeField);

using WordDocument merged = template.MailMerge(new MailMergeOptions {
    DataSource = customers,
    MergeMode = MergeMode.NewSection,
    DocumentVariableProvider = new LogoProvider()
});

int pictures = merged.Body.OfType<Paragraph>()
    .SelectMany(p => p.InlineElements).OfType<PictureShape>().Count();
Console.WriteLine(pictures);   // 4: two per record

using var output = File.Create("Customers.pdf");
merged.ExportToPdf(output);

public class Customer {
    public string Name { get; set; }
    public string Logo { get; set; }
}

class LogoProvider : IDocumentVariableProvider {
    public DocumentVariableValue GetValue(string variableName, IList<string> arguments) {
        // arguments[0] is the MERGEFIELD value of the current record
        if (variableName == "Logo" && arguments.Count > 0 && File.Exists(arguments[0])) {
            byte[] bytes = File.ReadAllBytes(arguments[0]);   // or load bytes from a database by key
            return new DocumentVariableValue(DXImage.FromStream(new MemoryStream(bytes)));
        }
        return null;   // no picture for this record
    }
}
```

- `DXImage` (namespace `DevExpress.Drawing`) has `FromStream(Stream)` and `FromBase64String(string)`. There is no `FromFile`; read bytes yourself.
- The same field codes work without a merge: `UpdateAllFields(new FieldUpdateOptions { DataSource = ..., ActiveRecordIndex = i, DocumentVariableProvider = ... })` puts the picture into `Field.Result` and keeps the field.
- Quotes around the nested `MERGEFIELD` are optional for `DOCVARIABLE` (unquoted also passed the value), but keep them for paths with spaces.
- To resize the pictures, change `PictureShape.Width`/`Height` in `IMailMergeCallback.RecordFinished` or in the merged document.
- **Security**: `INCLUDEPICTURE` reads files and URLs named in the document. For templates from untrusted sources, load with `new LoadOptions { SecurityLoadingOptions = new DocumentSecurityLoadingOptions { RemoveIncludePictureFields = true } }` (default `false`): the loaded document contains no `INCLUDEPICTURE` fields. See [Security](security.md).

## Gotchas

- **Nothing calculates on insert.** A new field has an empty result in `GetText()`, in saved files, and in PDF unless you call `UpdateAllFields()` or set `PdfExportOptions.UpdateFieldsBeforeExport = true`.
- **`TOC \o` lists paragraphs with heading styles.** A new document has only "Normal": add the heading styles first (`ParagraphStyles.Add(BuiltInParagraphStyle.Heading1)`), or the TOC shows "No table of contents entries found."
- **`DocumentFragment.GetText()` shows field codes**: `U+0013` + code + `U+0015` + result (for example `\u0013DATE \@ "yyyy"\u0015` + `2026`). `Paragraph.GetText()`, `Field.GetText()`, and plain-text export show results only. See [Extract and Copy](extract-and-copy.md).
- **Template is not changed by `MailMerge`.** Use `UpdateAllFields(FieldUpdateOptions)` if you need the values in the template itself.
- **Data source must be an `IList`, `DataTable`, or `DataSet`.** `IEnumerable` queries, dictionaries, and a `DataSet` without `DataMember` merge silently as empty.
- **`NewSection` leaves an empty paragraph** (the section break) after each record; `NewParagraph` keeps everything in one section, so headers show only the first record.
- **Numbered lists continue across records** by default (1, 2, 3, 4). Set `NumberedListRestart = MailMergeNumberingRestart.Always` to restart at 1 for each record.
- **Callbacks returning `false` cancel the merge**, they do not skip a record.
- **`IMailMergeDocumentConsumer` and merge regions do not mix.** `Consume` also receives every region row as a separate document with the row's index. For one document per record with a master-detail template, merge each record with `FirstRecordIndex = LastRecordIndex = i`.
- **`INCLUDEPICTURE` with relative paths** produces broken-image placeholders silently. Use absolute paths or the `DOCVARIABLE` provider approach.
- **Merge errors** are wrapped: `MailMerge` throws `System.Exception` "Cannot merge the document." with the real error in `InnerException`. `null` options, stream, or consumer throw `ArgumentNullException`.
- Legacy `RichEditDocumentServer.MailMerge`, `Options.MailMerge`, and `CalculateDocumentVariable` event: see [Migration](migration.md).
