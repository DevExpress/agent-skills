# Barcode Symbologies

> **CTP**: the Barcode Generation API for Java (`devexpress-docs-barcode`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Choose a barcode type for the data, the scanner, or a standard
- Know what input each type accepts and what the API adds (check digits, prefixes)
- Set symbology-specific options

## Choose a Symbology

| Need | Use | Options class |
|---|---|---|
| URL, text, contact data, anything for phones | QR Code | `QRCodeOptions` ([qr-codes.md](qr-codes.md)) |
| Small parts, electronics, healthcare, lots of data in a small square | Data Matrix | `DataMatrixOptions` |
| Tickets, boarding passes (small, no quiet zone) | Aztec | `AztecCodeOptions` |
| ID cards, driver licenses, shipping documents (wide, stacked) | PDF417 | `PDF417Options` |
| Alphanumeric IDs, order numbers, internal labels | Code 128 | `Code128Options` |
| Retail products (worldwide / North America) | EAN-13 / UPC-A | `EAN13Options` / `UPCAOptions` |
| Small retail packages | EAN-8 / UPC-E | `EAN8Options` / `UPCE0Options`, `UPCE1Options` |
| Shipping cartons (GTIN-14) | ITF-14 | `ITF14Options` |
| Pallet labels (SSCC) | SSCC-18 | `SSCCOptions` ([gs1.md](gs1.md)) |
| GS1 data: batch, expiry, serial number | GS1-128, GS1 Data Matrix, GS1 DataBar | [gs1.md](gs1.md) |
| SEPA credit transfer QR (EPC069-12) | EPC QR Code | `QRCodeEPCOptions` ([qr-codes.md](qr-codes.md#epc-payment-qr-codes)) |
| Legacy systems that require them | Code 39, Code 93, Codabar, Code 11, MSI, 2 of 5 family, postal and pharma codes | see the table below |

When nobody prescribes a type, prefer QR Code or Data Matrix for 2D and Code 128 for 1D: they encode the most characters in the least space.

## Input Rules

The API computes check digits; you pass the data digits. "Replaced" means that a wrong check digit you pass is silently replaced with the right one. All results below were verified with 26.2.2.

| Options class | Accepts | Pass | The API adds |
|---|---|---|---|
| `EAN13Options` | digits | 12 digits (13 with a check digit: replaced) | check digit |
| `EAN8Options` | digits | 7 digits (8: replaced) | check digit |
| `UPCAOptions` | digits | 11 digits (12: replaced) | check digit |
| `UPCE0Options`, `UPCE1Options` | digits | the UPC-A number without the check digit: 10 digits, or 11 with the number system digit (0 for UPC-E0, 1 for UPC-E1). The number must be zero-suppressible; otherwise `Msg_InvalidBarcodeTextFormat` | compression to UPC-E, check digit |
| `UPCSupplemental2Options`, `UPCSupplemental5Options` | digits | 2 or 5 digits | — (draws the add-on only) |
| `ITF14Options` | digits | 13 digits (14 digits are used as is, **not** checked) | check digit |
| `Interleaved2of5Options` | digits | any number of digits | check digit (default `setCalculateChecksum(true)`) and a leading `0` when the count is odd |
| `Industrial2of5Options`, `Matrix2of5Options` | digits | any number of digits | optional check digit (`setCalculateChecksum`) |
| `DeutschePostIdentcodeOptions` | digits | 11 digits | check digit |
| `DeutschePostLeitcodeOptions` | digits | 13 digits (other lengths throw `Specified argument was out of the range of valid values`) | check digit |
| `Code128Options` | ASCII 0-127 | any ASCII text | start code, check character; `#`, `$`, `[`, `@` are FNC placeholders by default |
| `Code39Options` | `A-Z 0-9 - . $ / + %` and space | uppercase text | optional check character (`setCalculateChecksum(true)`) |
| `Code39ExtendedOptions` | ASCII 0-127 | any ASCII text (encoded as Code 39 Full ASCII) | — |
| `Code93Options` | `A-Z 0-9 - . $ / + %` and space | uppercase text | two check characters (default on) |
| `Code93ExtendedOptions` | ASCII 0-127 | any ASCII text | two check characters |
| `Code11Options` | `0-9` and `-` | digits and dashes | check characters |
| `CodabarOptions` | `0-9 - $ : / . +` | the data without start and stop characters | start and stop (`A` by default; `setStartSymbol`, `setStopSymbol`) |
| `CodeMSIOptions` | digits | digits | check digit (`MSIChecksum.MODULO_10` by default) |
| `PostNetOptions` | digits | 5, 9, or 11 digits (ZIP, ZIP+4, delivery point); the API does not check the length | check digit |
| `IntelligentMailOptions` | digits | 20, 25, 29, or 31 digits; other lengths throw `Msg_InvalidIntelligentMailBarcodeDataLength` | — |
| `IntelligentMailPackageOptions` | digits | 22 or more digits (encoded as GS1-128) | — |
| `PharmacodeOptions` | digits | a number; the Pharmacode standard allows 3 to 131070 for one track (`PharmacodeType.ONE_TRACK`, default) | — |
| `SSCCOptions`, `EAN128Options`, `DataBarOptions`, `DataMatrixGS1Options`, `QRCodeGS1Options` | GS1 data | see [gs1.md](gs1.md) | |
| `QRCodeOptions` | any text or bytes | text (UTF-8 by default) or `byte[]` with `BYTE` mode | — |
| `MicroQRCodeOptions` | depends on the mode | up to 35 digits (M4); default mode `ALPHA_NUMERIC` takes only `0-9 A-Z $ % * + - . / :` and space | — |
| `DataMatrixOptions` | any text or bytes | text or `byte[]` with `BINARY` mode | — |
| `PDF417Options` | any text or bytes | text (`TEXT` mode, default) or `byte[]` with `BINARY` mode | — |
| `AztecCodeOptions` | any text or bytes | text or `byte[]` with `BINARY` mode | — |

An empty string throws `ArgumentException: 'String.Empty' is not a valid value for 'text'`.

### Validate Check Digits Yourself

Because the API replaces a wrong check digit without an error, a typo in a 13-digit EAN becomes a valid-looking barcode for a different product. When the input already has a check digit, validate it before export:

```java
public class Gtin {
    /** True when the last digit of an EAN-8, UPC-A, EAN-13, or GTIN-14 is a correct GS1 check digit. */
    static boolean hasValidCheckDigit(String digits) {
        if (!digits.matches("\\d{8}|\\d{12,14}")) return false;
        int sum = 0;
        for (int i = digits.length() - 2, weight = 3; i >= 0; i--, weight = 4 - weight)
            sum += (digits.charAt(i) - '0') * weight;
        return (10 - sum % 10) % 10 == digits.charAt(digits.length() - 1) - '0';
    }

    public static void main(String[] args) {
        System.out.println(hasValidCheckDigit("5901234123457"));   // true
        System.out.println(hasValidCheckDigit("5901234123450"));   // false: the API would print ...457
    }
}
```

## Code 128

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.file.*;

public class Code128Sample {
    public static void main(String[] args) throws Exception {
        Code128Options options = Code128OptionsBuilder.create()
                .withCharset(Code128CharacterSet.CHARSET_AUTO)   // default: the API switches sets for the shortest code
                .withFNC1Substitute("")                          // keep # $ [ @ as data
                .withFNC2Substitute("")
                .withFNC3Substitute("")
                .withFNC4Substitute("")
                .withModuleSize(2)
                .build();

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "asset.png"))) {
            generator.export("Asset#A-17 @Room 4", output, DXImageFormat.getPng());
        }
    }
}
```

- `CHARSET_A` has uppercase letters, digits, and control characters; `CHARSET_B` has upper- and lowercase letters and digits; `CHARSET_C` encodes digit pairs and needs an even digit count (`setAddLeadingZero(true)` pads an odd count; otherwise `Msg_InvalidBarcodeTextFormat`). Keep `CHARSET_AUTO` unless a specification requires a set.
- The default placeholders are FNC1 `#`, FNC2 `$`, FNC3 `[`, FNC4 `@`. Keep them only when you need these function characters on purpose; FNC1 is for GS1 data, and GS1 data goes to `EAN128Options` ([gs1.md](gs1.md)).
- Code 128 takes ASCII only: `"Grüße"` throws `Msg_InvalidBarcodeSymbols`. Use a 2D code for other characters.

## Code 39

Code 39 takes uppercase letters only. Code 39 Extended (Full ASCII) encodes lowercase letters as two-character pairs, which most scanners decode only when Full ASCII mode is on in the scanner. Prefer Code 128 for mixed-case data.

```java
Code39Options options = new Code39Options();
options.setCalculateChecksum(true);      // mod 43 check character, off by default
options.setWideNarrowRatio(3f);          // wide-to-narrow bar ratio; 2.5 to 3 reads best
```

## 2D Symbologies

| Options class | Key settings | Defaults |
|---|---|---|
| `QRCodeOptions` | `setErrorCorrectionLevel(L/M/Q/H)`, `setVersion(QRCodeVersion.VERSION_1..40)`, `setCompactionMode(NUMERIC/ALPHA_NUMERIC/BYTE/AUTO)`, `setIncludeQuietZone`, `setLogo`, `setFrameOptions` | L, `AUTO_VERSION`, `AUTO`, quiet zone on |
| `MicroQRCodeOptions` | `setVersion(VERSION_M1..M4)`, `setErrorCorrectionLevel(L/M/Q)`, `setCompactionMode(NUMERIC/ALPHA_NUMERIC/BYTE)` | `AUTO_VERSION`, L, `ALPHA_NUMERIC` |
| `DataMatrixOptions` | `setMatrixSize(DataMatrixSize.MATRIX_10X10 ... MATRIX_144X144, MATRIX_8X18 ... MATRIX_16X48)`, `setCompactionMode(ASCII/C40/TEXT/X12/EDIFACT/BINARY)` | `MATRIX_AUTO`, `ASCII` |
| `PDF417Options` | `setColumns`, `setRows`, `setErrorCorrectionLevel(LEVEL_0..LEVEL_8)`, `setCompactionMode(TEXT/BINARY)`, `setYToXRatio`, `setTruncateSymbol` | 1 column, 3 rows, `LEVEL_2`, `TEXT`, ratio 3 |
| `AztecCodeOptions` | `setVersion(AztecCodeVersion...)`, `setErrorCorrectionLevel(LEVEL_1..LEVEL_4)`, `setCompactionMode(TEXT/BINARY)` | auto version |

- A fixed version or matrix size that is too small for the data is silently enlarged (QR Code, Data Matrix). Too much data for the largest size throws `Msg_InvalidBarcodeData`.
- 2D codes show the encoded text under the symbol by default: `setShowText(false)`.
- Micro QR Code is not supported by many phone scanner apps; use it only when the reader supports it.

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.file.*;

public class Pdf417Sample {
    public static void main(String[] args) throws Exception {
        PDF417Options options = new PDF417Options();
        options.setShowText(false);
        options.setColumns(6);                                       // data columns
        options.setErrorCorrectionLevel(PDF417ErrorCorrectionLevel.LEVEL_5);
        options.setModuleSize(2);

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "license.png"))) {
            generator.export("DL:D1234567;NAME=ANA SILVA;DOB=1990-04-12;EXP=2030-04-12", output, DXImageFormat.getPng());
        }
    }
}
```
