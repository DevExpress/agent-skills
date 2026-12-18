# QR Codes

> **CTP**: the Barcode Generation API for Java (`devexpress-docs-barcode`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Generate a QR code for a URL, text, Wi-Fi credentials, or a vCard
- Set error correction, version, and compaction mode
- Add a logo or a frame with a call to action
- Generate an EPC (SEPA credit transfer) payment QR code

## Basic QR Code

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;

public class QrBasic {
    public static void main(String[] args) throws Exception {
        QRCodeOptions options = new QRCodeOptions();
        options.setShowText(false);                                   // on by default, also for QR codes
        options.setErrorCorrectionLevel(QRCodeErrorCorrectionLevel.M);
        options.setModuleSize(8);
        options.setIncludeQuietZone(true);                            // default: 4-module margin

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "wifi.png"))) {
            generator.export("WIFI:T:WPA;S:Guest Café;P:Welcome-2026;;", StandardCharsets.UTF_8, output, DXImageFormat.getPng());
        }
    }
}
```

| Setting | Values | Default | Notes |
|---|---|---|---|
| `setErrorCorrectionLevel` | `L` (7%), `M` (15%), `Q` (25%), `H` (30%) | `L` | Use `M` for print, `H` with a logo or for damaged surfaces. Higher levels make the symbol larger. |
| `setVersion` | `QRCodeVersion.AUTO_VERSION`, `VERSION_1` ... `VERSION_40` | `AUTO_VERSION` | A version too small for the data is silently enlarged; more data than version 40 holds throws `Msg_InvalidBarcodeData`. |
| `setCompactionMode` | `AUTO`, `NUMERIC`, `ALPHA_NUMERIC`, `BYTE` | `AUTO` | `NUMERIC` takes digits only, `ALPHA_NUMERIC` takes `0-9 A-Z $ % * + - . / :` and space; other characters throw `Msg_InvalidBarcodeSymbols`. Use `BYTE` for `byte[]` input. |
| `setIncludeQuietZone` | `true`, `false` | `true` | Keep it on unless the layout adds a white margin of 4 modules. |
| `setModuleSize` | size of one module in `getUnit()` units | 2 px | See [size-layout.md](size-layout.md). |

Text is encoded as UTF-8 bytes, also without a `Charset` argument. Phone scanners decode UTF-8 QR codes; some industrial scanners expect ISO-8859-1: pass `StandardCharsets.ISO_8859_1` for them.

## Binary Data

```java
QRCodeOptions options = new QRCodeOptions();
options.setCompactionMode(QRCodeCompactionMode.BYTE);   // required: with AUTO the code is empty
options.setShowText(false);
try (BarcodeGenerator generator = new BarcodeGenerator(options);
     OutputStream output = Files.newOutputStream(Path.of("output", "payload.png"))) {
    generator.export(new byte[] {0x02, 0x41, 0x42, (byte) 0xFF}, output, DXImageFormat.getPng());
}
```

## Logo

The API places the logo in the center and scales it. Use error correction `H` (or at least `Q`) so the covered modules can be restored. Keep the `DXImage` open until the last export: the options keep a reference to it.

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.*;

import java.io.*;
import java.nio.file.*;

public class QrLogo {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (InputStream logoStream = Files.newInputStream(Path.of("logo.png"));
             DXImage logo = DXImage.fromStream(logoStream)) {
            QRCodeOptions options = new QRCodeOptions();
            options.setShowText(false);
            options.setErrorCorrectionLevel(QRCodeErrorCorrectionLevel.H);
            options.setModuleSize(8);
            options.setLogo(logo);

            try (BarcodeGenerator generator = new BarcodeGenerator(options);
                 OutputStream output = Files.newOutputStream(Path.of("output", "qr-logo.png"))) {
                generator.export("https://www.devexpress.com", output, DXImageFormat.getPng());
            }
        }   // close the logo after the export, not before
    }
}
```

`DXImage.fromStream` reads PNG, JPEG, BMP, GIF, TIFF, EMF, and SVG.

## Frames

A frame draws a colored border and a caption around the QR code. Frames are available on `QRCodeOptions` and `QRCodeEPCOptions`.

| Class | Look | Settings |
|---|---|---|
| `RectangleQRFrameOptions` | Rounded rectangle with a caption | `setText`, `setTextColor`, `setTextPosition(TOP/BOTTOM/LEFT/RIGHT)`, `setTextAlignment(CENTER/BASELINE)`, `setFrameColor`, `setFrameWidth`, `setCornerRadius`, `setPadding` |
| `CornerQRFrameOptions` | Corner brackets with a caption | the same, without `setCornerRadius` |
| `PaymentServicesAustriaQRFrameOptions` | Frame of the Austrian "Zahlen mit Code" standard | — (for EPC codes) |

```java
import com.devexpress.docs.Padding;
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class QrFrame {
    public static void main(String[] args) throws Exception {
        RectangleQRFrameOptions frame = new RectangleQRFrameOptions();
        frame.setText("SCAN ME");
        frame.setTextColor(Color.getWhite());
        frame.setTextPosition(QRFrameTextPosition.BOTTOM);
        frame.setFrameColor(Color.fromArgb(0, 92, 175));
        frame.setFrameWidth(10);
        frame.setCornerRadius(12);
        frame.setPadding(new Padding(8));

        QRCodeOptions options = new QRCodeOptions();
        options.setShowText(false);           // the frame caption replaces the human-readable text
        options.setModuleSize(8);
        options.setFrameOptions(frame);

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "qr-frame.png"))) {
            generator.export("https://example.com/menu", output, DXImageFormat.getPng());
        }
    }
}
```

## EPC Payment QR Codes

`QRCodeEPCOptions` builds the EPC069-12 payload ("GiroCode", "SEPA QR") from payment fields. **Encode `options.getStringData()`**: any other text throws `Msg_InvalidBarcodeData`.

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.file.*;

public class EpcPayment {
    public static void main(String[] args) throws Exception {
        QRCodeEPCOptions options = new QRCodeEPCOptions();
        options.setShowText(false);
        options.setModuleSize(6);
        options.setBeneficiaryName("Red Cross Belgium");
        options.setIBAN("BE72000000001616");
        options.setBIC("BPOTBEB1");
        options.setTransferAmount(25.00);
        options.setRemittanceInformation("Donation 2026");

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "giro.png"))) {
            generator.export(options.getStringData(), output, DXImageFormat.getPng());
        }
    }
}
```

| Field | Rule (checked by the API: `Msg_InvalidBarcodeData`) | Not checked by the API |
|---|---|---|
| `setBeneficiaryName` | required, up to 70 characters | |
| `setIBAN` | required, up to 34 characters | the IBAN checksum, country format, spaces, lowercase |
| `setBIC` | required with `EPCVersion.VERSION_1`; optional with `VERSION_2` (default) | the BIC format (8 or 11 characters) |
| `setTransferAmount` | `Double`, up to 999999999.99 EUR; `null` = no amount; `0` throws | a **negative** amount is written as positive (`-5.0` → `EUR5`); more than 2 decimals are rounded |
| `setPaymentReference` | structured creditor reference (RF...), up to 35 characters | the RF checksum |
| `setRemittanceInformation` | unstructured text, up to 140 characters; **not together with a payment reference** | |
| `setTransferPurpose` | 4-letter purpose code (`CHAR`, `GDDS`, ...) | |
| `setInformation` | note to the payer, up to 70 characters | |
| `setEPCEncoding` | `UTF_8` (default), `ISO_8859_1`, ... | |

Validate the IBAN (mod 97), the BIC, and the amount (greater than 0) yourself before export. The EPC payload has no currency other than EUR.

## Micro QR Code

`MicroQRCodeOptions` draws versions M1-M4 (up to 35 digits or 21 alphanumeric characters) for very small labels. The default compaction mode is `ALPHA_NUMERIC`, which takes uppercase letters, digits, and `$ % * + - . / :` and space; lowercase letters need `MicroQRCodeCompactionMode.BYTE`. Many phone apps cannot read Micro QR codes.
