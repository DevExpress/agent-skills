import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.pdf.PdfRenderingSettings;
import com.devexpress.system.drawing.PointF;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

/**
 * Creates a one-page PDF with a title, a table-like list, a fillable field, and a bookmark,
 * then reopens it and protects it against printing and editing.
 *
 * Requires com.devexpress:devexpress-docs-pdf and the Skija/LWJGL native runtime libraries
 * (see references/getting-started.md).
 */
public class QuickStart {
    public static void main(String[] args) throws Exception {
        PdfRenderingSettings.setUseExternalDctDecoder(false);   // decode JPEG images with the built-in decoder

        try (PdfDocument document = new PdfDocument()) {
            Page page = document.getPages().add(DXPaperKind.A4);

            TextFragment title = new TextFragment();
            title.setText("Quarterly Sales Report");
            title.setLocation(new PointF(50, 770));               // bottom-left origin, points
            title.setFont(new TextFont("Arial", TextFontStyle.BOLD));
            title.setFontSize(24);
            page.addFragment(title);

            String[][] rows = { { "North America", "1,250,000" }, { "Europe", "980,000" }, { "Asia", "1,410,000" } };
            float y = 720;
            for (String[] row : rows) {
                page.addTextFragment(row[0], 50, y);
                page.addTextFragment(row[1], 300, y);
                y -= 20;
            }
            page.addFragment(PathFragment.line(new PointF(50, y + 10), new PointF(400, y + 10),
                    Outline.create(Fill.createSolid(PdfColor.getGray()), 1)));

            page.addTextFragment("Reviewed by:", 50, 600);
            TextBoxField reviewer = new TextBoxField("Reviewer");
            document.getFields().add(reviewer);
            page.getAnnotations().add(new TextBoxWidgetAnnotation(reviewer, new RectangleF(140, 595, 200, 20)));

            document.getBookmarks().add("Quarterly Sales Report", page);
            document.getMetadata().getDocumentInfo().setTitle("Quarterly Sales Report");

            try (OutputStream output = Files.newOutputStream(Path.of("SalesReport.pdf"))) {
                document.save(output);
            }
        }

        try (InputStream input = Files.newInputStream(Path.of("SalesReport.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            EncryptionOptions options = new EncryptionOptions("Owner#2026", "");
            options.setAlgorithm(EncryptionAlgorithm.AES_256);
            options.setPrintPermissions(DocumentPrintPermissions.NOT_ALLOWED);
            options.setModificationPermissions(DocumentModificationPermissions.NOT_ALLOWED);
            document.encrypt(options);

            try (OutputStream output = Files.newOutputStream(Path.of("SalesReport_protected.pdf"))) {
                document.save(output);
            }
        }
        System.out.println("Created SalesReport.pdf and SalesReport_protected.pdf");
    }
}
