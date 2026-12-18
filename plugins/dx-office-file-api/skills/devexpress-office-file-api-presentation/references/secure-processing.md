# Secure Processing — DevExpress Presentation API

Protect an application that loads presentations from untrusted sources, remove private or unsafe content before you share or archive a presentation, and encrypt or write-protect presentation files.

## When to Use This Reference

Use this when you need to:
- Limit file size, slide count, shapes per slide, or XML size/nesting when loading a presentation
- Skip macros, ActiveX controls, OLE objects, custom XML parts, external images, embedded chart data, or restricted hyperlinks while loading
- Log or decide per violation whether to keep loading (`ISecurityLoadingHandler`)
- Find out what private or unsafe content a presentation contains (`Presentation.Inspect`)
- Remove metadata, comments, notes, hidden slides/shapes, off-slide content, macros, and other content (`Presentation.Sanitize`)
- Encrypt a presentation with a password, or open an encrypted file (`Presentation.Encrypt`, `LoadOptions.Password`)
- Make a file open read-only in PowerPoint (`Presentation.Protect`), or remove encryption and protection

## Key Classes and Types

| Class/Member | Namespace | Purpose |
|---|---|---|
| `LoadOptions.SecurityLoadingLimits` | `DevExpress.Docs.Presentation` | `PresentationSecurityLoadingLimits`: `MaxFileSize` (bytes), `MaxSlideCount`, `MaxShapeCountPerSlide`, `MaxXmlElementCount`, `MaxXmlElementDepth` |
| `LoadOptions.SecurityLoadingOptions` | `DevExpress.Docs.Presentation` | `PresentationSecurityLoadingOptions`: `RemoveMacros`, `RemoveActiveXContent`, `RemoveOleObjects`, `RemoveCustomXMLParts`, `RemoveExternalImages`, `RemoveEmbeddedChartData`, `RestrictedHyperlinkRemovalMode` |
| `LoadOptions.SecurityLoadingHandler` | `DevExpress.Docs.Presentation` | Your `ISecurityLoadingHandler` implementation |
| `ISecurityLoadingHandler` | `DevExpress.Docs.Office` | `HandleLimitExceeded` → `SecurityLimitAction` (`Throw` / `Continue`); `HandleOptionsViolation` → `SecurityViolationAction` (`Remove` / `Keep`) |
| `SecurityLoadingLimitExceededException` | **`DevExpress.Docs`** | Thrown when a loaded file exceeds a limit |
| `RestrictedHyperlinkRemovalMode` | `DevExpress.Docs.Office` | `None` (keep), `Full` (remove the link and its text), `UriOnly` (remove the URL, keep the text) |
| `Presentation.Inspect()` / `Inspect(PresentationInspectOptions)` | `DevExpress.Docs.Presentation` | Detects content; does not modify the presentation. Returns `PresentationInspectResult` |
| `PresentationInspectResult` | `DevExpress.Docs.Presentation` | `ContentTypes` (`IReadOnlyList<PresentationContentType>`), `CreateSanitizeOptions()` |
| `Presentation.Sanitize()` / `Sanitize(PresentationSanitizeOptions)` | `DevExpress.Docs.Presentation` | Removes content; returns `IReadOnlyList<PresentationSanitizeResult>` (`Type`, `Action`: `Removed` / `MadeVisible`) |
| `PresentationSanitizeOptions` | `DevExpress.Docs.Presentation` | `Metadata` (`MetadataRemovalScope` flags), `RemoveComments`, `RemoveNotes`, `HiddenSlides` / `HiddenShapes` (`HiddenContentSanitizeMode`: `Ignore`, `MakeVisible`, `Remove`), `RemoveOffSlideContent`, `RemoveEmbeddedChartData`, `RemoveMacros`, `RemoveActiveXContent`, `RemoveOleObjects`, `RemoveCustomXmlParts` |
| `Presentation.Encrypt(EncryptionOptions)` / `RemoveEncryption()` | `DevExpress.Docs.Presentation` | Set or remove the password required to open the file; applied on `Save` |
| `EncryptionOptions(password, EncryptionType type = Strong)` | `DevExpress.Docs.Office` | `Strong` (agile, AES-256 / SHA-512) or `Compatible` (standard, AES-128 / SHA-1). An empty or `null` password throws `ArgumentException` |
| `Presentation.Protect(WriteProtectionOptions)` / `RemoveProtection()` / `ProtectionMode` | `DevExpress.Docs.Presentation` | Make the file open read-only in PowerPoint; `ProtectionMode` is `DocumentProtectionMode.None` or `ReadOnly` |
| `WriteProtectionOptions(password, HashAlgorithmType hashAlgorithm = Sha512)` | `DevExpress.Docs.Office` | Hash algorithm: `Sha256`, `Sha384`, `Sha512` |
| `LoadOptions.Password` | `DevExpress.Docs.Presentation` | Password to open an encrypted file; also set `LoadOptions.DocumentFormat` |

**Defaults:**
- `LoadOptions` applies **no** limits and removes **nothing** unless you set these properties. Configure them before you call the `Presentation` constructor.
- `new PresentationSanitizeOptions()` and the parameterless `Sanitize()` enable **everything**: all metadata, comments, notes, embedded chart data, off-slide content, macros, ActiveX, OLE, custom XML, and `HiddenSlides` / `HiddenShapes` = `Remove`. **Hidden slides are deleted.** Set only the options you need, or set `HiddenSlides = HiddenContentSanitizeMode.MakeVisible` / `Ignore` to keep hidden slides.

## Limit File Size and Complexity on Load

If a file exceeds a limit, the constructor throws `SecurityLoadingLimitExceededException` (namespace `DevExpress.Docs`).

```csharp
using DevExpress.Docs;
using DevExpress.Docs.Presentation;

LoadOptions loadOptions = new LoadOptions {
    SecurityLoadingLimits = new PresentationSecurityLoadingLimits {
        MaxFileSize = 50L * 1024 * 1024, // 50 MB
        MaxSlideCount = 100,
        MaxShapeCountPerSlide = 500
    }
};

try {
    using FileStream inputStream = File.OpenRead("upload.pptx");
    using Presentation presentation = new Presentation(inputStream, loadOptions);
    // Process the presentation...
}
catch (SecurityLoadingLimitExceededException ex) {
    // For example: "The presentation exceeds the maximum allowed number of slides (100)."
    Console.WriteLine($"Rejected: {ex.Message}");
}
```

`MaxXmlElementCount` and `MaxXmlElementDepth` limit the number and nesting depth of XML elements in the package.

## Skip Unsafe Content on Load

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

LoadOptions loadOptions = new LoadOptions {
    SecurityLoadingOptions = new PresentationSecurityLoadingOptions {
        RemoveMacros = true,
        RemoveActiveXContent = true,
        RemoveOleObjects = true,
        RemoveCustomXMLParts = true,
        RemoveExternalImages = true,        // removes links to image files outside the package; embedded pictures stay
        RemoveEmbeddedChartData = true,
        RestrictedHyperlinkRemovalMode = RestrictedHyperlinkRemovalMode.Full
    }
};

using FileStream inputStream = File.OpenRead("upload.pptx");
using Presentation presentation = new Presentation(inputStream, loadOptions);
```

`RestrictedHyperlinkRemovalMode` affects only hyperlinks the API treats as restricted. Ordinary `https://` and `mailto:` links are kept in every mode. To remove all hyperlinks, clear `ShapeBase.Hyperlink` and `TextProperties.Hyperlink` after loading — see [hyperlinks.md](hyperlinks.md#remove-hyperlinks).

## Handle Security Violations

Implement `ISecurityLoadingHandler` to log each violation and decide what happens:

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

LoadOptions loadOptions = new LoadOptions {
    SecurityLoadingLimits = new PresentationSecurityLoadingLimits { MaxSlideCount = 200 },
    SecurityLoadingOptions = new PresentationSecurityLoadingOptions { RemoveMacros = true, RemoveOleObjects = true },
    SecurityLoadingHandler = new LoggingSecurityHandler()
};

using FileStream inputStream = File.OpenRead("upload.pptx");
using Presentation presentation = new Presentation(inputStream, loadOptions);

public class LoggingSecurityHandler : ISecurityLoadingHandler {
    // A limit (file size, slide count, ...) is exceeded
    public SecurityLimitAction HandleLimitExceeded(SecurityLimitExceededParams parameters) {
        Console.WriteLine($"Limit exceeded: {parameters.PropertyName}");
        return SecurityLimitAction.Throw;       // or Continue
    }
    // Content restricted by SecurityLoadingOptions is found
    public SecurityViolationAction HandleOptionsViolation(SecurityOptionsViolationParams parameters) {
        Console.WriteLine($"Restricted content: {parameters.PropertyName}");
        return SecurityViolationAction.Remove;  // or Keep
    }
}
```

## Inspect a Presentation

`Inspect` reports content types found in the presentation and does not change it. The parameterless overload checks everything (`PresentationInspectOptions.All`).

```csharp
using DevExpress.Docs.Presentation;

using FileStream inputStream = File.OpenRead("Document.pptx");
using Presentation presentation = new Presentation(inputStream);

PresentationInspectResult result = presentation.Inspect();
foreach (PresentationContentType type in result.ContentTypes)
    Console.WriteLine($"Found: {type}");

bool hasMacros = result.ContentTypes.Contains(PresentationContentType.Macro);
```

Inspect selected content types only (`PresentationInspectOptions` is a flags enum):

```csharp
PresentationInspectOptions options = PresentationInspectOptions.AllMetadata
                                    | PresentationInspectOptions.Comments
                                    | PresentationInspectOptions.Notes
                                    | PresentationInspectOptions.Macros
                                    | PresentationInspectOptions.HiddenSlides;
PresentationInspectResult result = presentation.Inspect(options);
```

`PresentationInspectOptions` values: `AuthorInfo`, `OrganizationInfo`, `DocumentDescription`, `DocumentHistory`, `CustomProperties`, `ExtendedProperties`, `CustomXmlParts`, `AllMetadata`, `Comments`, `OleObjects`, `Macros`, `ActiveXContent`, `HiddenSlides`, `EmbeddedChartData`, `Notes`, `HiddenShapes`, `OffSlideContent`, `All`.

`PresentationContentType` values (in `ContentTypes` and `PresentationSanitizeResult.Type`): `AuthorInfo`, `OrganizationInfo`, `DocumentDescription`, `DocumentHistory`, `CustomProperty`, `ExtendedProperty`, `Comment`, `CustomXmlPart`, `OleObject`, `Macro`, `ActiveXContent`, `HiddenSlide`, `HiddenShape`, `OffSlideContent`, `EmbeddedChartData`, `Note`.

## Sanitize a Presentation

### Remove Everything Inspect Found

`CreateSanitizeOptions()` turns on removal for each content type the inspection found. Hidden slides found by `Inspect` are removed.

```csharp
using DevExpress.Docs.Presentation;

using FileStream inputStream = File.OpenRead("Document.pptx");
using Presentation presentation = new Presentation(inputStream);

PresentationInspectResult inspectResult = presentation.Inspect();
PresentationSanitizeOptions sanitizeOptions = inspectResult.CreateSanitizeOptions();
IReadOnlyList<PresentationSanitizeResult> results = presentation.Sanitize(sanitizeOptions);

foreach (PresentationSanitizeResult item in results)
    Console.WriteLine($"{item.Type}: {item.Action}");   // for example, "AuthorInfo: Removed"

using FileStream outputStream = File.Create("Document_Sanitized.pptx");
presentation.Save(outputStream);
```

### Choose What to Remove

Set each option explicitly. Options you do not set keep their default value (`true` / `Remove`).

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

PresentationSanitizeOptions options = new PresentationSanitizeOptions {
    Metadata = MetadataRemovalScope.AuthorInfo | MetadataRemovalScope.OrganizationInfo,
    RemoveComments = true,
    RemoveNotes = false,
    HiddenSlides = HiddenContentSanitizeMode.Ignore,      // keep hidden slides as they are
    HiddenShapes = HiddenContentSanitizeMode.MakeVisible,
    RemoveOffSlideContent = false,
    RemoveEmbeddedChartData = false,
    RemoveMacros = true,
    RemoveActiveXContent = true,
    RemoveOleObjects = true,
    RemoveCustomXmlParts = true
};
IReadOnlyList<PresentationSanitizeResult> results = presentation.Sanitize(options);
```

`MetadataRemovalScope` flags: `None`, `AuthorInfo`, `OrganizationInfo`, `DocumentDescription`, `DocumentHistory`, `CustomProperties`, `ExtendedProperties`, `All`.

## Encrypt and Protect a Presentation

- **Encryption** — the file cannot be opened without the password.
- **Write protection** — PowerPoint opens the file read-only until the user enters the password. It does not hide content and does not block edits made with the Presentation API.

You can use both on the same file.

### Encrypt a Presentation

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

using Presentation presentation = new Presentation(File.ReadAllBytes("Document.pptx"));
presentation.Encrypt(new EncryptionOptions("Pa$$w0rd", EncryptionType.Strong));

using FileStream outputStream = File.Create("Encrypted.pptx");
presentation.Save(outputStream, DocumentFormat.Pptx);
```

### Open an Encrypted Presentation

Set `LoadOptions.Password` and `LoadOptions.DocumentFormat`. The API cannot detect the format of an encrypted file, so loading fails without `DocumentFormat` even when the password is correct. `Password` is ignored for files that are not encrypted.

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

LoadOptions loadOptions = new LoadOptions {
    Password = "Pa$$w0rd",
    DocumentFormat = DocumentFormat.Pptx   // required: the API cannot detect the format of an encrypted file
};
try {
    using FileStream inputStream = File.OpenRead("Encrypted.pptx");
    using Presentation presentation = new Presentation(inputStream, loadOptions);
    // Process the presentation...
}
catch (Exception ex) {
    // ex.Message is "Cannot load the document."; the reason is in InnerException.Message:
    // "A password is required to open this file." / "The specified password is incorrect."
    Console.WriteLine(ex.InnerException?.Message ?? ex.Message);
}
```

### Make a Presentation Read-Only

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

using Presentation presentation = new Presentation(File.ReadAllBytes("Document.pptx"));
presentation.Protect(new WriteProtectionOptions("Pa$$w0rd", HashAlgorithmType.Sha512));
// presentation.ProtectionMode is now DocumentProtectionMode.ReadOnly

using FileStream outputStream = File.Create("ReadOnly.pptx");
presentation.Save(outputStream);
```

A loaded file keeps its protection: check `presentation.ProtectionMode == DocumentProtectionMode.ReadOnly`.

### Remove Encryption and Protection

A presentation opened with a password stays encrypted when you save it. Call `RemoveEncryption()` to save an unencrypted copy.

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Presentation;

using FileStream inputStream = File.OpenRead("Encrypted.pptx");
using Presentation presentation = new Presentation(inputStream,
    new LoadOptions { Password = "Pa$$w0rd", DocumentFormat = DocumentFormat.Pptx });

presentation.RemoveEncryption();
presentation.RemoveProtection();   // no effect if the file is not write-protected

using FileStream outputStream = File.Create("Decrypted.pptx");
presentation.Save(outputStream);
```

## Troubleshooting

| Symptom | Cause | Solution |
|---------|-------|----------|
| `CS0246`: `SecurityLoadingLimitExceededException` not found | The exception is in the `DevExpress.Docs` namespace | Add `using DevExpress.Docs;` |
| Limits have no effect | `LoadOptions` was set after the presentation was loaded, or was not passed to the constructor | Pass `LoadOptions` to `new Presentation(stream, loadOptions)` |
| Slides disappeared after `Sanitize()` | Default options remove hidden slides | Set `HiddenSlides = HiddenContentSanitizeMode.Ignore` or `MakeVisible` |
| Embedded chart data is gone after `Sanitize()` | Default options remove embedded chart data | Set `RemoveEmbeddedChartData = false` |
| Ordinary web links are still present after loading with `RestrictedHyperlinkRemovalMode.Full` | Only restricted hyperlinks are removed | Clear hyperlinks explicitly after loading |
| `System.Exception: Cannot load the document.` for an encrypted file | Missing or wrong `LoadOptions.Password`, or `LoadOptions.DocumentFormat` not set | Read `ex.InnerException.Message`; set both `Password` and `DocumentFormat` |
| The saved file still asks for a password | A presentation loaded with a password keeps its encryption | Call `presentation.RemoveEncryption()` before `Save` |
| `CS0104`: `EncryptionOptions` is ambiguous | Both `DevExpress.Docs.Office` (file encryption) and `DevExpress.Docs.Pdf` (PDF export encryption) are imported | Use the full name, for example `new DevExpress.Docs.Office.EncryptionOptions(...)`, or an alias |
