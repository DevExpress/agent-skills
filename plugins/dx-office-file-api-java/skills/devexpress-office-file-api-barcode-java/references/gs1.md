# GS1 Barcodes

> **CTP**: the Barcode Generation API for Java (`devexpress-docs-barcode`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Encode GS1 Application Identifiers (AIs): GTIN `01`, batch `10`, expiry `17`, serial `21`, weight `310n`, ...
- Create GS1-128 (EAN-128), GS1 Data Matrix, GS1 DataBar, or GS1 QR codes
- Create SSCC-18 pallet labels and ITF-14 carton codes

## Write GS1 Data

GS1 data is a sequence of AI + value pairs. The barcode starts with FNC1 (the API adds it) and needs an FNC1 separator **after every variable-length value that is not the last one**. In the text you pass, the FNC1 placeholder stands for that separator. It is `#` by default (`setFNC1Substitute(...)` changes it).

| Rule | Correct | Wrong |
|---|---|---|
| No parentheses: the API encodes them as data | `0109501101530003` | `(01)09501101530003` |
| Put fixed-length AIs (`01`, `11`, `17`, `00`, ...) first | `010950110153000317261231` + `10ABC123` | `10ABC123#0109501101530003` (works, but longer) |
| Separator after a variable-length value (`10`, `21`, `30`, ...) when another AI follows | `10ABC123#21SN42` | `10ABC12321SN42` (reads as batch `ABC12321SN42`) |
| No separator after the last value | `...21SN42` | `...21SN42#` |

Parentheses are only for the human-readable line. `DataMatrixGS1Options.setHumanReadableText(true)` (default) and `EAN128Options.setHumanReadableText(true)` print the AIs in parentheses under the symbol when `setShowText(true)`.

Build the string in code from the fields:

```java
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

public class Gs1Data {
    static String gs1(String gtin14, LocalDate expiry, String batch, String serial) {
        return "01" + gtin14                                              // fixed length: 14 digits
             + "17" + expiry.format(DateTimeFormatter.ofPattern("yyMMdd")) // fixed length: 6 digits
             + "10" + batch + "#"                                         // variable length: separator
             + "21" + serial;                                             // last value: no separator
    }

    public static void main(String[] args) {
        System.out.println(gs1("09501101530003", LocalDate.of(2026, 12, 31), "ABC123", "SN42"));
        // 01095011015300031726123110ABC123#21SN42
    }
}
```

## GS1 Data Matrix

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.file.*;

public class Gs1DataMatrix {
    public static void main(String[] args) throws Exception {
        DataMatrixGS1Options options = new DataMatrixGS1Options();
        options.setFNC1Substitute("#");          // default
        options.setShowText(false);
        options.setModuleSize(4);

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "gs1-dm.png"))) {
            generator.export("01095011015300031726123110ABC123#21SN42", output, DXImageFormat.getPng());
        }
    }
}
```

A scanner reads `]d2` + `01095011015300031726123110ABC123<GS>21SN42`. If a value can contain `#`, choose another placeholder that never occurs in the data (for example `setFNC1Substitute("~")`).

## GS1-128 (EAN-128)

```java
EAN128Options options = new EAN128Options();
options.setFNC1Substitute("#");       // default
options.setHumanReadableText(true);   // print "(01)09501101530003(17)261231(10)ABC123" under the bars
options.setModuleSize(2);
try (BarcodeGenerator generator = new BarcodeGenerator(options);
     OutputStream output = Files.newOutputStream(Path.of("output", "gs1-128.png"))) {
    generator.export("010950110153000317261231" + "10ABC123", output, DXImageFormat.getPng());
}
```

GS1-128 symbols get long quickly: keep the module size at 2 px or more and check that the image fits the label. The GS1 maximum is 48 data characters per symbol.

## GS1 DataBar

`DataBarOptions` draws the GS1 DataBar family. `DataBarType.EXPANDED_STACKED` is the default; `OMNIDIRECTIONAL`, `TRUNCATED`, `STACKED`, `STACKED_OMNIDIRECTIONAL`, and `LIMITED` encode only a GTIN (`01` + 14 digits); `EXPANDED` and `EXPANDED_STACKED` encode AI strings.

```java
DataBarOptions options = new DataBarOptions();
options.setType(DataBarType.EXPANDED);
options.setFNC1Substitute("#");
options.setSegmentsInRow(4);          // EXPANDED_STACKED only: segments per row
// weight 1.250 kg: AI 3103 = kilograms with 3 decimals
// "0109501101530003" + "3103001250"
```

## GS1 QR Code

`QRCodeGS1Options` sets the GS1 FNC1 mode and replaces the FNC1 placeholder (`#` by default) with the GS1 separator, like GS1 Data Matrix, but **only** in the `export(text, ...)` overloads without a `Charset`. With a `Charset` (`export(text, StandardCharsets.UTF_8, ...)`), `#` stays in the data and GS1 scanners reject the code. GS1 data is ASCII, so you do not need the `Charset`. Parentheses are encoded as data in every overload.

```java
QRCodeGS1Options options = new QRCodeGS1Options();
options.setShowText(false);
options.setModuleSize(6);
try (BarcodeGenerator generator = new BarcodeGenerator(options);
     OutputStream output = Files.newOutputStream(Path.of("output", "gs1-qr.png"))) {
    // no Charset argument: "#" becomes the GS1 separator
    generator.export("0109501101530003" + "10ABC123#" + "21SN42", output, DXImageFormat.getPng());
}
```

## SSCC-18

`SSCCOptions` encodes a Serial Shipping Container Code as GS1-128 with AI `00`. Pass **17 digits**: extension digit + GS1 company prefix + serial reference. The API adds `00` and the check digit; 18 or 20 digits throw `Msg_InvalidBarcodeData`.

```java
SSCCOptions options = new SSCCOptions();
options.setModuleSize(3);
// encodes "00" + "01234560001234567" + the check digit
// generator.export("01234560001234567", output, DXImageFormat.getPng());
```

## ITF-14

`ITF14Options` encodes a GTIN-14 as Interleaved 2 of 5. Pass **13 digits**: the API appends the check digit. A 14-digit value is encoded as is, even with a wrong check digit.

```java
ITF14Options options = new ITF14Options();
options.setModuleSize(3);
options.setBarHeight(120);
// generator.export("1950110153000", output, DXImageFormat.getPng());   // encodes the 13 digits + the check digit
```
