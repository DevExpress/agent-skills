# Barcode example: Code 128, EAN-13, and QR code (Java)

```java
// DevExpress Barcode Generation API for Java (CTP): Code 128, EAN-13, and a QR code with a frame.
// Dependencies: com.devexpress:devexpress-docs-barcode + skija and LWJGL natives (see SKILL.md).

import com.devexpress.docs.Padding;
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

public class QuickStart {
    public static void main(String[] args) throws Exception {
        Path dir = Files.createDirectories(Path.of("output"));

        // 1. Code 128: any printable ASCII text. Empty FNC substitutes keep # $ [ @ as data.
        Code128Options code128 = new Code128Options();
        code128.setFNC1Substitute("");
        code128.setFNC2Substitute("");
        code128.setFNC3Substitute("");
        code128.setFNC4Substitute("");
        code128.setModuleSize(3);
        code128.setBarHeight(80);
        code128.setPadding(new Padding(30, 0, 30, 0));   // quiet zone: 10 modules left and right
        export(code128, "ORD#2026-00042", dir.resolve("order.png"));

        // 2. EAN-13: pass 12 digits; the API appends the check digit.
        EAN13Options ean13 = new EAN13Options();
        ean13.setModuleSize(3);
        export(ean13, "590123412345", dir.resolve("product.png"));

        // 3. QR code with a "SCAN ME" frame, error correction M, no text under the symbol.
        RectangleQRFrameOptions frame = new RectangleQRFrameOptions();
        frame.setText("SCAN ME");
        frame.setTextColor(Color.getWhite());
        frame.setFrameColor(Color.fromArgb(0, 92, 175));

        QRCodeOptions qr = new QRCodeOptions();
        qr.setShowText(false);
        qr.setErrorCorrectionLevel(QRCodeErrorCorrectionLevel.M);
        qr.setModuleSize(8);
        qr.setFrameOptions(frame);
        try (BarcodeGenerator generator = new BarcodeGenerator(qr);
             OutputStream output = Files.newOutputStream(dir.resolve("menu.png"))) {
            generator.export("https://example.com/menu?lang=de&table=12", StandardCharsets.UTF_8, output, DXImageFormat.getPng());
        }

        System.out.println("Saved to " + dir.toAbsolutePath());
    }

    static void export(BarcodeOptions options, String text, Path file) throws IOException {
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(file)) {
            generator.export(text, output, DXImageFormat.getPng());
        }
    }
}
```
