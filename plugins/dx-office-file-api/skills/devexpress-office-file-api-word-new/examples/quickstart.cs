// DevExpress.Docs.Word - New Word Processing Document API (CTP) Quick Start Example
//
// NOTE: This is a Community Technology Preview. Do not use in mission-critical production applications.
//
// Creates a sales report: built-in heading styles, formatted text, a table with a repeated
// header row, a "Page X of Y" footer, text replacement, DOCX + PDF output, and reads the text back.
// Package: DevExpress.Docs.Word. Compiles with C# 7.3 (.NET Framework 4.6.2+) and .NET 10+.

using System;
using System.Drawing;
using System.IO;
using DevExpress.Docs;
using DevExpress.Docs.Word;
using DevExpress.Docs.Word.Export;

namespace WordQuickStart {
    class Program {
        static void Main(string[] args) {
            using (WordDocument document = new WordDocument()) {
                // 1. Styles. A new document has only the "Normal" paragraph style.
                //    Add built-in styles before you use their names ("Title", "Heading 1").
                ParagraphStyle titleStyle = document.ParagraphStyles.Add(BuiltInParagraphStyle.Title);
                ParagraphStyle headingStyle = document.ParagraphStyles.Add(BuiltInParagraphStyle.Heading1);

                // 2. Title and an intro paragraph with a bold fragment and a placeholder.
                Paragraph title = document.Body.AddParagraph("Quarterly Sales Report");
                title.StyleName = titleStyle.Name;

                Paragraph intro = document.Body.AddParagraph("Prepared for {{Customer}}: total sales grew by ");
                TextFragment growth = intro.AddText("14%");
                growth.CharacterProperties.Bold = true;
                growth.CharacterProperties.ForeColor = new OfficeColor(Color.SeaGreen);
                intro.AddText(" in the second quarter.");

                // 3. Table. New cells contain no blocks: add a paragraph to each cell.
                Paragraph heading = document.Body.AddParagraph("Sales by Region");
                heading.StyleName = headingStyle.Name;

                string[,] data = {
                    { "Region", "Q1", "Q2" },
                    { "North", "$12,000", "$15,500" },
                    { "South", "$9,800", "$10,200" },
                    { "Total", "$21,800", "$25,700" }
                };
                Table table = new Table(4, 3);
                document.Body.Add(table);
                for (int r = 0; r < table.Rows.Count; r++)
                    for (int c = 0; c < table.Rows[r].Cells.Count; c++)
                        table.Rows[r].Cells[c].Content.Add(new Paragraph(data[r, c]));

                table.PreferredWidth = TableWidth.Percent(100);
                TableBorder border = new TableBorder(BorderLineStyle.Single, 3, new OfficeColor(Color.SteelBlue));
                TableBorders borders = table.Properties.Borders;
                borders.Left = borders.Top = borders.Right = borders.Bottom = border;
                borders.InsideHorizontal = borders.InsideVertical = border;
                table.Rows[0].Properties.RepeatAsHeaderRow = true;
                foreach (TableCell cell in table.Rows[0].Cells)
                    cell.Properties.BackColor = new OfficeColor(Color.AliceBlue);

                // A document cannot end with a table: add the closing paragraph yourself and set its style.
                Paragraph note = document.Body.AddParagraph("Figures are preliminary.");
                note.StyleName = "Normal";

                // 4. Footer with "Page X of Y". PAGE and NUMPAGES are rendered on PDF export.
                Footer footer = new Footer();
                Paragraph pageInfo = footer.AddParagraph("Page ");
                pageInfo.Properties.Alignment = ParagraphAlignment.Center;
                pageInfo.InlineElements.Add(new Field("PAGE"));
                pageInfo.AddText(" of ");
                pageInfo.InlineElements.Add(new Field("NUMPAGES"));
                document.Sections[0].Footers[HeaderFooterType.Odd] = footer;

                // 5. Replace a placeholder. Body.ReplaceText does not search headers and footers.
                int replaced = document.Body.ReplaceText("{{Customer}}", "Contoso Ltd.");
                Console.WriteLine("Placeholders replaced: " + replaced);

                // 6. Save to DOCX and export to PDF. Comments are exported by default; skip them here.
                using (FileStream docx = File.Create("SalesReport.docx"))
                    document.Save(docx, DocumentFormat.Docx);

                PdfExportOptions pdfOptions = new PdfExportOptions { ExportComments = false };
                using (FileStream pdf = File.Create("SalesReport.pdf"))
                    document.ExportToPdf(pdf, pdfOptions);
            }

            // 7. Load the saved file and read the text back. The caller owns the stream.
            using (FileStream input = File.OpenRead("SalesReport.docx"))
            using (WordDocument loaded = new WordDocument(input, DocumentFormat.Docx)) {
                foreach (Block block in loaded.Body) {
                    Paragraph paragraph = block as Paragraph;
                    // Paragraph.GetText() ends with the paragraph mark (CR LF): trim it.
                    if (paragraph != null)
                        Console.WriteLine("[" + paragraph.StyleName + "] " + paragraph.GetText().TrimEnd());
                    else if (block is Table)
                        Console.WriteLine("[Table] " + ((Table)block).Rows.Count + " rows");
                }
            }
        }
    }
}
