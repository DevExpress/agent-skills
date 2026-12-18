# Content Extraction — DevExpress PDF Document API

The PDF Document API provides tools to extract text (with word and character coordinates), search for text strings across pages, and extract embedded images from PDF documents — without requiring Acrobat.

## When to Use This Reference

Use this when you need to:
- Extract all text from specific pages or the entire document
- Get word bounding boxes in page coordinates (for highlighting, indexing, etc.)
- Search for a text string and get the positions of matches
- Extract embedded images from PDF pages
- Build a text index or content-based analysis of a PDF
- Render a page to an image (preview, thumbnail) at a given DPI or size

## Key Classes and Types

| Class | Purpose |
|-------|---------|
| `PdfDocumentProcessor.GetPageText(pageNumber)` | Get the text of one page as a `string` (1-based page number) |
| `PdfDocumentProcessor.GetText()` | Get the text of the whole document as a `string` |
| `PdfDocumentProcessor.NextWord()` | Move to the next word in the document and return it as a `PdfPageWord` (`null` after the last word) |
| `PdfDocumentProcessor.FindText(text, parameters)` | Find the next occurrence of a string; call it again to continue the search |
| `PdfDocumentProcessor.GetDXImages(area)` | Extract images from a `PdfDocumentArea` (a page number and a rectangle) |
| `PdfWord` / `PdfPageWord` | A word: `Text`, `Rectangles` (page coordinates), `Characters`; `PdfPageWord` adds `PageNumber` |
| `PdfTextSearchResults` | One `FindText` result: `Status`, `PageNumber`, `Page`, `Words`, `Rectangles` |
| `PdfTextSearchStatus` | `Found`, `NotFound`, or `Finished` (no more matches) |
| `PdfTextSearchParameters` | Search options: `CaseSensitive`, `WholeWords`, `Direction` |

All coordinates returned by these methods use the **page coordinate system** (origin at bottom-left of the crop box, Y increases upward, units in points).

## Extract Text

```csharp
using DevExpress.Pdf;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("document.pdf");

    // Text of one page (1-based page number)
    string firstPage = processor.GetPageText(1);

    // Text of each page
    for (int pageNum = 1; pageNum <= processor.Document.Pages.Count; pageNum++)
    {
        Console.WriteLine($"--- Page {pageNum} ---");
        Console.WriteLine(processor.GetPageText(pageNum));
    }

    // Text of the whole document
    string allText = processor.GetText();
}
```

### Get Words with Coordinates

`NextWord` walks through the document word by word, across pages:

```csharp
using DevExpress.Pdf;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("document.pdf");

    PdfPageWord word = processor.NextWord();
    while (word != null)
    {
        // A word has one rectangle per line it occupies (page coordinates, points)
        PdfOrientedRectangle bounds = word.Rectangles[0];
        Console.WriteLine($"Page {word.PageNumber}: \"{word.Text}\" " +
            $"at X={bounds.Left:F1}, Y={bounds.Top:F1}, W={bounds.Width:F1}, H={bounds.Height:F1}");

        word = processor.NextWord();
    }
}
```

## Search for Text

Each `FindText` call returns the next match. Call it in a loop until `Status` is no longer `Found`:

```csharp
using DevExpress.Pdf;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("document.pdf");

    PdfTextSearchParameters parameters = new PdfTextSearchParameters
    {
        CaseSensitive = false,
        WholeWords = true
    };

    PdfTextSearchResults result = processor.FindText("invoice total", parameters);
    if (result.Status == PdfTextSearchStatus.NotFound)
        Console.WriteLine("Text not found.");

    while (result.Status == PdfTextSearchStatus.Found)
    {
        string matchText = string.Join(" ", result.Words.Select(w => w.Text));
        Console.WriteLine($"Found \"{matchText}\" on page {result.PageNumber}");

        result = processor.FindText("invoice total", parameters); // next match
    }
}
```

### Highlight Search Results

Add a highlight annotation over each match. `result.Rectangles` are already in page coordinates, so no conversion is needed:

```csharp
using DevExpress.Pdf;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("document.pdf");

    PdfTextSearchResults result = processor.FindText("important");
    while (result.Status == PdfTextSearchStatus.Found)
    {
        PdfTextMarkupAnnotationData highlight = processor.AddTextMarkupAnnotation(
            result.PageNumber, result.Rectangles, PdfTextMarkupAnnotationType.Highlight);
        highlight.Color = new PdfRGBColor(1.0, 1.0, 0.0); // Yellow

        result = processor.FindText("important");
    }

    processor.SaveDocument("highlighted.pdf");
}
```

## Extract Images

```csharp
using DevExpress.Drawing;
using DevExpress.Pdf;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("document.pdf");

    for (int pageNum = 1; pageNum <= processor.Document.Pages.Count; pageNum++)
    {
        // The area covers the whole visible page
        PdfPage page = processor.Document.Pages[pageNum - 1];
        IList<DXBitmap> images = processor.GetDXImages(new PdfDocumentArea(pageNum, page.CropBox));

        int imgIndex = 0;
        foreach (DXBitmap image in images)
        {
            string outputPath = $"page{pageNum}_image{imgIndex}.png";
            image.Save(outputPath);
            Console.WriteLine($"Saved: {outputPath} ({image.Width}x{image.Height})");
            imgIndex++;
        }
    }
}
```

## Render Pages to Images

`CreateDXBitmap` renders one page (1-based number) to a `DXBitmap`:

```csharp
using DevExpress.Drawing;

using (PdfDocumentProcessor processor = new PdfDocumentProcessor())
{
    processor.LoadDocument("input.pdf");

    // By resolution: a Letter page (8.5 x 11 in) at 150 DPI is 1275 x 1650 px
    using (DXBitmap preview = processor.CreateDXBitmap(1, PdfPageRenderingParameters.CreateWithResolution(150)))
        preview.Save("page1.png", DXImageFormat.Png);

    // By size: the second argument is the largest edge in pixels, not a DPI
    using (DXBitmap thumbnail = processor.CreateDXBitmap(1, 300))
        thumbnail.Save("page1-thumb.png", DXImageFormat.Png);
}
```

The pixel size follows the page size in points: `width = page width / 72 * DPI`. On Linux and macOS, add `DevExpress.Pdf.SkiaRenderer`; see [getting-started.md](getting-started.md). The older `CreateBitmap` returns a `System.Drawing.Bitmap`, which is Windows-only; prefer `CreateDXBitmap`.

## PdfWord Members

| Member | Type | Description |
|--------|------|-------------|
| `Text` | `string` | The word's text content |
| `Rectangles` | `IList<PdfOrientedRectangle>` | Word bounds in page coordinates, one per line for a hyphenated word |
| `Rectangles[i].Left` / `.Top` | `double` | Top-left corner (points from the left and bottom of the crop box) |
| `Rectangles[i].Width` / `.Height` | `double` | Size in points |
| `Rectangles[i].Angle` | `double` | Rotation angle of the text |
| `Characters` | `IList<PdfCharacter>` | Individual characters with their own bounds |
| `PageNumber` | `int` | Page of the word (`PdfPageWord` only) |

## Troubleshooting

- **`GetPageText` returns an empty string**: The page may use image-based text (scanned document). The PDF Document API extracts only programmatic text, not OCR content. Use an OCR library separately for scanned PDFs.
- **Word coordinates seem wrong**: Coordinates are in the page coordinate system (origin = bottom-left of crop box). If the page is rotated, coordinates rotate accordingly. Convert to world coordinates for drawing.
- **`FindText` returns `Status == NotFound`**: The exact text was not found. Try a case-insensitive search with `PdfTextSearchParameters.CaseSensitive = false`. Hyphenated or ligature text may split differently than expected.
- **`GetDXImages` returns empty**: Some PDFs render images via patterns or XObjects rather than embedded images. Not all visual images are extractable as discrete image resources.
- **Images are low resolution**: The extracted resolution matches what is embedded in the PDF, not the displayed resolution. The PDF may use upscaled low-resolution images internally.
