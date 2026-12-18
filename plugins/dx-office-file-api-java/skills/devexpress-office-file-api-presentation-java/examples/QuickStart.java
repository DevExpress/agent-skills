import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;
import com.devexpress.system.drawing.Color;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

// Builds a three-slide status report (title, bullet list, table), adds footers and a background,
// saves it as PPTX, and exports it to PDF.
public class QuickStart {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();                       // remove the default slide
            SlideMaster master = presentation.getSlideMasters().get(0);

            // Slide 1: title and subtitle placeholders of the Title layout
            Slide titleSlide = new Slide(master.getLayouts().getOrCreate(SlideLayoutType.TITLE));
            setPlaceholderText(titleSlide, PlaceholderType.CENTERED_TITLE, "Daily Testing Status Report");
            setPlaceholderText(titleSlide, PlaceholderType.SUBTITLE, "Build and test summary");
            presentation.getSlides().add(titleSlide);

            // Slide 2: a bullet list in the body placeholder of the Object layout
            Slide highlights = new Slide(master.getLayouts().getOrCreate(SlideLayoutType.OBJECT));
            setPlaceholderText(highlights, PlaceholderType.TITLE, "Today's Highlights");
            Shape body = findPlaceholder(highlights, PlaceholderType.BODY);
            TextArea bullets = new TextArea();
            bullets.getParagraphs().clear();
            for (String item : new String[]{"5 successful builds", "2 failed builds", "12 new bugs reported"})
                bullets.getParagraphs().add(new TextParagraph(item));
            body.setTextArea(bullets);
            presentation.getSlides().add(highlights);

            // Slide 3: replace the body placeholder with a table of the same size
            Slide status = new Slide(master.getLayouts().getOrCreate(SlideLayoutType.OBJECT));
            setPlaceholderText(status, PlaceholderType.TITLE, "Build Status");
            Shape tableArea = findPlaceholder(status, PlaceholderType.BODY);
            RectangleF bounds = presentation.getActualShapeBounds(status, tableArea);
            status.getShapes().remove(tableArea);
            String[][] data = {
                    {"Build", "Branch", "Status"},
                    {"#5421", "main", "Passed"},
                    {"#5420", "ui-fix", "Failed"}};
            Table table = new Table(data.length, data[0].length,
                    bounds.getX(), bounds.getY(), bounds.getWidth(), bounds.getHeight());
            for (int row = 0; row < data.length; row++)
                for (int col = 0; col < data[row].length; col++)
                    table.get(row, col).getTextArea().setText(data[row][col]);
            table.setStyle(new ThemedTableStyle(TableStyleType.LIGHT_STYLE_1));
            status.getShapes().add(table);
            presentation.getSlides().add(status);

            // Footer text and slide numbers on every slide; one background for all slides of the master
            HeaderFooterManager footers = presentation.getHeaderFooterManager();
            for (Slide slide : presentation.getSlides()) {
                footers.addFooterPlaceholder(slide, "Created with DevExpress Presentation API");
                footers.addSlideNumberPlaceholder(slide);
            }
            master.setBackground(new CustomSlideBackground(new SolidFill(Color.fromArgb(194, 228, 249))));

            try (OutputStream pptx = Files.newOutputStream(Path.of("StatusReport.pptx"))) {
                presentation.save(pptx, DocumentFormat.PPTX);
            }
            try (OutputStream pdf = Files.newOutputStream(Path.of("StatusReport.pdf"))) {
                presentation.exportToPdf(pdf);
            }
            System.out.println("Saved " + presentation.getSlides().size() + " slides");
        }
    }

    // find returns null when nothing matches: fail with a clear message if the layout has no such placeholder
    static Shape findPlaceholder(Slide slide, PlaceholderType type) {
        Shape placeholder = slide.getShapes().find(Shape.class,
                s -> s.getPlaceholderSettings() != null && s.getPlaceholderSettings().getType() == type);
        if (placeholder == null)
            throw new IllegalStateException("The slide layout has no " + type + " placeholder");
        return placeholder;
    }

    static void setPlaceholderText(Slide slide, PlaceholderType type, String text) {
        findPlaceholder(slide, type).setTextArea(new TextArea(text));
    }
}
