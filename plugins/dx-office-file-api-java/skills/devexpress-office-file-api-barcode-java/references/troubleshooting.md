# Troubleshooting

> **CTP**: the Barcode Generation API for Java (`devexpress-docs-barcode`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Understand a `Msg_...` exception message
- Fix native library, Java version, and font errors
- Find out why a barcode does not scan

## Exceptions

The API throws `com.devexpress.system.JavaException` (a `RuntimeException`). Its message is a resource key, not a sentence. Catch `RuntimeException` and log the key with the input that caused it.

| Message | Meaning | Fix |
|---|---|---|
| `Msg_InvalidBarcodeSymbols` | The text has a character the symbology cannot encode: a letter in EAN/UPC, lowercase in Code 39 or in QR `ALPHA_NUMERIC` mode, non-ASCII in Code 128 | Remove the character, or use Code 128, Code 39 Extended, or a 2D code with a `Charset` |
| `Msg_InvalidBarcodeTextFormat` | Wrong length or structure: UPC-E with 6 or 7 digits (pass 10 or 11 digits of the UPC-A), a fixed Code 128 character set that cannot encode the text | See the input rules in [symbologies.md](symbologies.md#input-rules) |
| `Msg_InvalidBarcodeData` | The data does not fit the symbol (more than QR version 40 or the largest Data Matrix holds), SSCC with other than 17 digits, EPC text other than `getStringData()` or invalid EPC fields | Shorten the data, choose a larger symbology, check the fields |
| `Msg_InvalidBarcodeEmptyText` | The symbology got no data, for example Aztec with `byte[]` and the default compaction mode | `AztecCodeCompactionMode.BINARY` for bytes |
| `Msg_InvalidIntelligentMailBarcodeDataLength` | Intelligent Mail data is not 20, 25, 29, or 31 digits | Pass the tracking code + routing code |
| `Msg_CantFitBarcodeToControlBounds` | `SizeMode.BARCODE_IMAGE` with `setWidth` or `setHeight` missing (0) | Set both, or use `SizeMode.AUTO` |
| `ArgumentException` | `null` or empty text | Skip empty values before export |
| `ArgumentOutOfRangeException` | A value of the wrong length for a fixed-length postal code (Deutsche Post Leitcode with 12 digits) | Pass the exact number of digits |
| `ObjectDisposedException` | A `DXImage` (QR logo) was closed before the export | Close the logo after the last export |

## Native Libraries and Java Version

| Error | Cause | Fix |
|---|---|---|
| `UnsatisfiedLinkError: Library file skija.dll not found` (`libskija.so`, `libskija.dylib`) | `skija-<os>` is missing | Add `io.github.humbleui:skija-windows-x64` (or `-linux-x64`, `-macos-arm64`) 0.145.0, scope `runtime` |
| An LWJGL error such as `Failed to locate library: lwjgl.dll` | LWJGL natives are missing | Add `org.lwjgl:lwjgl` with classifier `natives-<os>` |
| Complex scripts (Arabic, Hebrew, Indic) shaped wrongly in the text | `lwjgl-harfbuzz` natives are missing (Latin text still works) | Add `org.lwjgl:lwjgl-harfbuzz` with classifier `natives-<os>` |
| `UnsupportedClassVersionError ... class file version 65.0` | DevExpress 26.2.1 or 26.2.2 on Java 17 | Use Java 21, or DevExpress 26.2.3+ |
| `TiffException: libtiff native library is not available (JNA)` | TIFF export without the managed codec | `TiffCodecSettings.setBackend(TiffBackend.MANAGED)` |
| `IllegalStateException: Cannot find class 'com.devexpress.drawing.skia.internal.SkiaGraphicsBackend'` | The first export runs on a `parallelStream()` / common-pool thread whose context class loader does not see the application classes (`mvn exec:java`, application servers) | Use an `ExecutorService` created by your code, or export once on the main thread before the parallel work |
| Different versions of `com.devexpress` artifacts | `NoSuchMethodError`, `NoClassDefFoundError` | Use one version for all `com.devexpress` artifacts |
| Text drawn with another font on Linux or in Docker | The font is not installed; the API substitutes it without an error | Install the font (`fontconfig`, `fonts-dejavu-core`) or register it with `DXFontRepository` ([getting-started.md](getting-started.md#fonts)) |

## Wrong Data, No Error

| Symptom | Cause | Fix |
|---|---|---|
| Code 128 scans without `#`, `$`, `[`, or `@`, or with other characters | FNC1-FNC4 placeholders | Set the four `setFNC<n>Substitute("")` |
| EAN-13, EAN-8, UPC-A scans with another last digit | A wrong check digit was replaced | Validate the check digit before export |
| ITF-14 scans with a wrong check digit | 14 digits are encoded as is | Pass 13 digits |
| GS1 scanner rejects the data or shows `(01)` | Parentheses in the text | Pass AIs as digits; separate variable-length fields with `#` |
| GS1 QR code contains `#` | `QRCodeGS1Options` with `export(text, Charset, ...)`: this overload does not convert the placeholder | Call `export(text, ...)` without the `Charset` |
| QR Code, Data Matrix, or a 1D barcode from `byte[]` is empty or wrong | Default compaction mode (QR Code, Data Matrix); 1D symbologies ignore bytes | Use a 2D symbology with its binary compaction mode |
| EPC payment QR code has a positive amount for a refund | Negative amounts are written as positive | Validate the amount (greater than 0) |
| `.png` file contains SVG or EMF | `DXImage.save(path)` of a vector image | `save(path, DXImageFormat.getPng())` |
| QR code has the URL printed under it | `ShowText` is `true` by default | `setShowText(false)` |
| `print(...)` prints nothing | Not implemented in this version | Export to PDF and print the file |
| PDF is a Letter page with a small barcode at the top left | `exportToPdf` page layout | Place the image with the PDF Document API ([export.md](export.md#place-a-barcode-in-a-pdf-document)) |
| Barcode placed in a PDF with `ImageFragment` is much smaller than `setScaleX`/`setScaleY` | The image has a DPI other than 96 (`setDpi(300)`): the scale is multiplied by 96 / DPI | Keep the default DPI for images placed in a PDF, or multiply the scale by `dpi / 96` |
| Exports in parallel fail or mix data | One generator shared between threads | One generator per thread |

## Barcode Does Not Scan

Test every new layout with the scanner that will read it, or with a decoder library in a test (for example ZXing).

1. **Size**: the module is too small for the printer or the camera. Use at least 3 printer dots per module, 0.33 mm for EAN/UPC, 0.5 mm for QR codes read by phones. Increase `setModuleSize`; do not stretch a small image.
2. **Quiet zone**: 1D barcodes have no quiet zone. Add `setPadding` of at least 10 modules left and right, especially next to text, a border, or a colored background.
3. **Border**: a border on the bars breaks the start and stop patterns. Add padding inside the border.
4. **Contrast**: dark bars on a light background. Inverted codes (`setForeColor(Color.getWhite())` on black) and red bars do not scan with many readers.
5. **Scaling**: `SizeMode.BARCODE_IMAGE` and non-integer module sizes give bars of uneven width; JPEG blurs edges. Use `SizeMode.AUTO`, integer pixels or dots per module, and PNG or a vector format.
6. **Rotation**: angles other than multiples of 90 are antialiased.
7. **Density**: long data in a small QR code. Shorten the data (a short URL), lower the error correction level, or enlarge the module.
8. **Character set**: the scanner expects ISO-8859-1 but the QR code is UTF-8 (or the other way around). Pass the charset the scanner expects.
9. **Micro QR**: many phone apps and libraries (ZXing) cannot read Micro QR codes. Use a QR code unless the scanner supports Micro QR.
