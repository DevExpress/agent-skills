# Getting Started with the New Word Processing Document API (.NET Framework)

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add the new Word Processing Document API to a .NET Framework project (console, WinForms, WPF, ASP.NET Web Forms/MVC, Windows service)
- Reference the assemblies directly instead of NuGet
- Write code that compiles with the default C# 7.3 compiler of .NET Framework projects

For .NET 10+ projects, see [getting-started.md](getting-started.md).

## System Requirements

- .NET Framework 4.6.2 or later
- Windows
- A DevExpress license that includes the Office File API

## Installation

### NuGet (recommended)

```
Install-Package DevExpress.Docs.Word
```

All DevExpress packages in a project must have the same version.

### Assembly References (alternative)

If DevExpress components are installed with the Unified Component Installer, you can reference these assemblies instead of the package (`vXX.X` is the installed version):

- `DevExpress.Charts.vXX.X.Core.dll`
- `DevExpress.Data.vXX.X.dll`
- `DevExpress.DataAccess.vXX.X.dll`
- `DevExpress.DataVisualization.vXX.X.Core.dll`
- `DevExpress.Docs.Core.vXX.X.dll`
- `DevExpress.Docs.Word.vXX.X.dll`
- `DevExpress.Drawing.vXX.X.dll`
- `DevExpress.Office.vXX.X.Core.dll`
- `DevExpress.Pdf.vXX.X.Core.dll`
- `DevExpress.Pdf.vXX.X.Drawing.dll`
- `DevExpress.Printing.vXX.X.Core.dll`
- `DevExpress.RichEdit.vXX.X.Core.dll`
- `DevExpress.Spreadsheet.vXX.X.Core.dll`
- `DevExpress.XtraCharts.vXX.X.dll`
- `DevExpress.XtraTreeMap.vXX.X.dll`

`DevExpress.RichEdit.vXX.X.Core.dll` also contains the legacy `RichEditDocumentServer` API. Import only `DevExpress.Docs.Word` in code that uses the new API; do not add `using DevExpress.XtraRichEdit.API.Native` in the same file (`Paragraph`, `Table`, `Section`, `DocumentFormat`, and other names collide).

## C# Language Version

.NET Framework projects default to C# 7.3. Do not use `using var` declarations, file-scoped namespaces, top-level statements, target-typed `new()`, or static local functions unless the project sets a newer `<LangVersion>`. Use `using (...) { }` blocks. Pattern matching with `is Type name` is available in C# 7.3.

## Create Your First Document

```csharp
using System;
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;

namespace WordDemo {
    class Program {
        static void Main(string[] args) {
            using (WordDocument document = new WordDocument()) {
                // A new document has only the "Normal" paragraph style.
                ParagraphStyle titleStyle = document.ParagraphStyles.Add(BuiltInParagraphStyle.Title);
                Paragraph title = document.Body.AddParagraph("Quarterly Sales Report");
                title.StyleName = titleStyle.Name;   // "Title"

                Paragraph summary = document.Body.AddParagraph("Total sales grew by ");
                TextFragment growth = summary.AddText("14%");
                growth.CharacterProperties.Bold = true;
                growth.CharacterProperties.ForeColor = new OfficeColor(Color.SeaGreen);
                summary.AddText(" in the second quarter.");

                Table table = new Table(2, 2);
                document.Body.Add(table);
                table.Rows[0].Cells[0].Content.Add(new Paragraph("Region"));
                table.Rows[0].Cells[1].Content.Add(new Paragraph("Sales"));
                table.Rows[1].Cells[0].Content.Add(new Paragraph("North"));
                table.Rows[1].Cells[1].Content.Add(new Paragraph("$15,500"));
                table.PreferredWidth = TableWidth.Percent(60);

                document.Body.AddParagraph("Figures are preliminary.");

                using (FileStream docx = File.Create("SalesReport.docx"))
                    document.Save(docx, DocumentFormat.Docx);
                using (FileStream pdf = File.Create("SalesReport.pdf"))
                    document.ExportToPdf(pdf);
            }
        }
    }
}
```

## Load an Existing Document

```csharp
using System;
using System.IO;
using DevExpress.Docs.Word;

namespace WordDemo {
    class Program {
        static void Main(string[] args) {
            using (FileStream input = File.OpenRead("SalesReport.docx"))
            using (WordDocument document = new WordDocument(input, DocumentFormat.Docx)) {
                foreach (Block block in document.Body) {
                    Paragraph paragraph = block as Paragraph;
                    if (paragraph != null)
                        Console.WriteLine(paragraph.StyleName + ": " + paragraph.GetText().TrimEnd());
                }
            }
        }
    }
}
```

## Gotchas

- **ASP.NET (System.Web)**: create a `WordDocument` per request; do not share one instance between threads.
- **Assembly binding**: when you upgrade DevExpress, update every DevExpress reference to the same version.
- The API is the same as on .NET; see [Documents](documents.md) and the other references for features. Translate `using var` and other C# 8+ syntax in those samples to C# 7.3.
