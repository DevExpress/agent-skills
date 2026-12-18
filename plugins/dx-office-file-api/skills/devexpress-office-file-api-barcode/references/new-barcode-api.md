# New Barcode Generation API — DevExpress.Docs.Barcode

Modern barcode API in the `DevExpress.Docs.Barcode` namespace (NuGet: `DevExpress.Docs.Barcode`).

## When You Need to:
- Generate barcode images for any supported symbology with the new API
- Use the fluent builder pattern to configure barcodes in a type-safe, chainable way
- Export barcodes asynchronously to streams or get `DXImage` objects
- Migrate from the legacy `DevExpress.BarCodes` namespace
- Use Micro QR Code

## Installation

```bash
dotnet add package DevExpress.Docs.Barcode
```

`DevExpress.Document.Processor` does not contain this API; it has only the legacy `DevExpress.BarCodes` classes. If the project also uses the Word, Excel, or PDF APIs, reference both packages with the same version:
```bash
dotnet add package DevExpress.Document.Processor
```

## Basic Pattern

```csharp
using System.IO;
using DevExpress.Docs.Barcode;
using DevExpress.Drawing;

// 1. Create options for the desired symbology
var qrOptions = new QRCodeOptions();
qrOptions.Dpi = 96;
qrOptions.ModuleSize = 2f;
qrOptions.ShowText = false;
qrOptions.CompactionMode = QRCodeCompactionMode.Byte;
qrOptions.ErrorCorrectionLevel = QRCodeErrorCorrectionLevel.Q;

// 2. Create BarcodeGenerator with the options
// 3. Export to a stream
using var output = new FileStream("BarCodeImage.png", FileMode.Create, FileAccess.Write);
using var generator = new BarcodeGenerator(qrOptions);
generator.Export("https://www.devexpress.com", output, DXImageFormat.Png);
```

```vb
Imports System.IO
Imports DevExpress.Docs.Barcode
Imports DevExpress.Drawing

Dim qrOptions As New QRCodeOptions()
qrOptions.Dpi = 96
qrOptions.ModuleSize = 2F
qrOptions.ShowText = False
qrOptions.CompactionMode = QRCodeCompactionMode.Byte
qrOptions.ErrorCorrectionLevel = QRCodeErrorCorrectionLevel.Q

Using output As New FileStream("BarCodeImage.png", FileMode.Create, FileAccess.Write)
    Using generator As New BarcodeGenerator(qrOptions)
        generator.Export("https://www.devexpress.com", output, DXImageFormat.Png)
    End Using
End Using
```

## Fluent Builder Pattern

Each options class has a corresponding `XxxOptionsBuilder` for fluent configuration:

```csharp
using DevExpress.Docs.Barcode;
using DevExpress.Drawing;

var aztecOptions = AztecCodeOptionsBuilder.Create()
    .WithCompactionMode(AztecCodeCompactionMode.Text)
    .WithErrorCorrectionLevel(AztecCodeErrorCorrectionLevel.Level1)
    .WithVersion(AztecCodeVersion.Version45x45)
    .Build();

using var stream = new FileStream("aztec.png", FileMode.Create);
using var generator = new BarcodeGenerator(aztecOptions);
generator.Export("0123-456789", stream, DXImageFormat.Png);
```

```vb
Imports DevExpress.Docs.Barcode
Imports DevExpress.Drawing

Dim aztecOptions = AztecCodeOptionsBuilder.Create() _
    .WithCompactionMode(AztecCodeCompactionMode.Text) _
    .WithErrorCorrectionLevel(AztecCodeErrorCorrectionLevel.Level1) _
    .WithVersion(AztecCodeVersion.Version45x45) _
    .Build()

Using stream As New FileStream("aztec.png", FileMode.Create),
      generator As New BarcodeGenerator(aztecOptions)
    generator.Export("0123-456789", stream, DXImageFormat.Png)
End Using
```

## Async Export

```csharp
using var output = new FileStream("output.png", FileMode.Create);
using var generator = new BarcodeGenerator(new QRCodeOptions());

// Export to stream (async)
await generator.ExportAsync("https://example.com", output, DXImageFormat.Png);

// Or get a DXImage object (async)
DXImage image = await generator.ExportToImageAsync("https://example.com", DXImageFormat.Png);
image.Save("output.png", DXImageFormat.Png);
```

## Export to DXImage (Sync)

```csharp
using var generator = new BarcodeGenerator(new QRCodeOptions());
DXImage image = generator.ExportToImage("https://example.com", DXImageFormat.Png);

// Use image in a document, UI, or save to file
image.Save("barcode.png", DXImageFormat.Png);
```

## Export to PDF

```csharp
using var output = new FileStream("barcode.pdf", FileMode.Create);
using var generator = new BarcodeGenerator(new Code128Options());
generator.ExportToPdf("12345678", output);
```

## Micro QR Code

Micro QR Code produces a compact 2D barcode for small labels.

```csharp
using DevExpress.Docs.Barcode;
using DevExpress.Drawing;

var microQrOptions = new MicroQRCodeOptions();
// Or use the fluent builder:
// var microQrOptions = MicroQRCodeOptionsBuilder.Create().Build();

using var output = new FileStream("micro_qr.png", FileMode.Create);
using var generator = new BarcodeGenerator(microQrOptions);
generator.Export("ABC-123", output, DXImageFormat.Png);
```

## Common Options Properties

All options classes inherit common properties from `BarcodeOptions`:

| Property | Type | Description |
|----------|------|-------------|
| `Dpi` | `float` | Output resolution (default: 96) |
| `ModuleSize` | `float` | Width/height of the smallest barcode element in pixels |
| `ShowText` | `bool` | Show human-readable text below the barcode |
| `Padding` | `Padding` | Quiet zone padding |
| `ForeColor` | `Color` | Barcode foreground color (default: Black) |
| `BackColor` | `Color` | Background color (default: White) |

## Key API

| Member | Description |
|--------|-------------|
| `BarcodeGenerator(BarcodeOptions)` | Constructor — accepts any `XxxOptions` instance |
| `BarcodeGenerator.Export(text, stream, format)` | Export barcode image to stream |
| `BarcodeGenerator.ExportAsync(text, stream, format)` | Async export to stream |
| `BarcodeGenerator.ExportToImage(text, format)` | Returns `DXImage` |
| `BarcodeGenerator.ExportToImageAsync(text, format)` | Async — returns `Task<DXImage>` |
| `BarcodeGenerator.ExportToPdf(text, stream)` | Export to PDF stream |
| `XxxOptionsBuilder.Create()` | Start fluent builder chain |
| `BarcodeOptionsBuilder.WithBackColor(Color)` | Common builder property |
| `BarcodeOptionsBuilder.WithShowText(bool)` | Common builder property |
| `BarcodeOptionsBuilder.Build()` | Produce the `BarcodeOptions` instance |

## Migration from DevExpress.BarCodes

Replace `using DevExpress.BarCodes;` with `using DevExpress.Docs.Barcode;` and update class names:

| Legacy (`DevExpress.BarCodes`) | New (`DevExpress.Docs.Barcode`) |
|-------------------------------|--------------------------------|
| `BarCode` + `Symbology.QRCode` | `QRCodeOptions` + `BarcodeGenerator` |
| `barCode.Save(path, format)` | `generator.Export(text, stream, format)` |
| `Options.QRCode.ErrorLevel` | `QRCodeOptions.ErrorCorrectionLevel` |
| `barCode.Module` | `options.ModuleSize` (same value, same `Unit`; see below) |
| `barCode.Unit` | `options.Unit` |
| `barCode.Dpi` | `options.Dpi` (the legacy value, or 300 if it was not set; for `Unit = Pixel`, 96; see below) |
| `barCode.BarHeight` | `options.BarHeight` |
| `barCode.CodeText` | the `text` argument of `Export` |
| `barCode.CodeBinaryData` | `Export(byte[], stream, format)`, or `Export(text, Encoding.UTF8, stream, format)` |
| `barCode.Margins` | `options.Margin` |
| `barCode.Paddings` | `options.Padding` |

For the full type mapping table, see [migrate-from-legacy-barcode-generation-api](https://docs.devexpress.com/OfficeFileAPI/405767).

### Keep the Same Size: Unit, Dpi, and ModuleSize

The two APIs have different defaults:

| | Legacy `BarCode` | New `BarcodeOptions` |
|---|---|---|
| `Unit` | `Millimeter` | `Pixel` |
| `Dpi` | 300 | 96 |

`ModuleSize` is measured in `Unit`, and `Dpi` converts it to image pixels. To keep the output the same, copy the module value as is, carry over the legacy unit, and set the DPI by these rules:

| Legacy `Unit` | New `Unit` | New `Dpi` | New `ModuleSize` |
|---|---|---|---|
| Not set (millimeters) | `DXGraphicsUnit.Millimeter` | The legacy `Dpi` if the code sets it, otherwise 300 | Legacy `Module` |
| `Millimeter`, `Inch`, or another physical unit | The same unit | The legacy `Dpi` if the code sets it, otherwise 300 | Legacy `Module` |
| `Pixel` | `DXGraphicsUnit.Pixel` (the default) | 96 (the default), whatever the legacy `Dpi` is | Legacy `Module` |

The `Pixel` row is the one exception to copying the DPI. The legacy `BarCode` ignores `Dpi` for pixel units, while the new API scales pixel sizes by `Dpi / 96`. A legacy QR Code with `Unit = Pixel`, `Module = 4` is 92 × 92 px at any legacy DPI. The new API gives 92 × 92 px at `Dpi = 96`, but 288 × 288 px at `Dpi = 300`. For physical units both APIs scale by `Dpi` in the same way, so an explicit legacy DPI such as 600 must be kept.

Do not rescale `ModuleSize` by a DPI ratio such as `96 / 300`. That gives fractional pixel modules (for example 1.28 px), and the barcode cannot be scanned. Image width and height match; the human-readable text and the default bar height can differ by a few pixels.

```csharp
// Legacy: new BarCode { Symbology = Symbology.QRCode, Unit = DXGraphicsUnit.Pixel, Module = 4 }
var qrOptions = new QRCodeOptions {
    Unit = DXGraphicsUnit.Pixel,
    ModuleSize = 4f,          // same value as the legacy Module; Dpi stays 96 for pixel units
    CompactionMode = QRCodeCompactionMode.Byte,
    ShowText = false,
};

// Legacy: new BarCode { Symbology = Symbology.Code128, Module = 0.3 }   (millimeters, legacy default 300 DPI)
var code128Options = new Code128Options {
    Unit = DXGraphicsUnit.Millimeter,
    Dpi = 300,
    ModuleSize = 0.3f,
};

// Legacy: new BarCode { Symbology = Symbology.DataMatrix, Module = 0.5, Dpi = 600 }   (explicit DPI is kept)
var dataMatrixOptions = new DataMatrixOptions {
    Unit = DXGraphicsUnit.Millimeter,
    Dpi = 600,
    ModuleSize = 0.5f,
    ShowText = false,         // the legacy BarCode hides the text for 2D symbols; the new options show it by default
};
```
