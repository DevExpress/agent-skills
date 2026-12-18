# Security: Encryption, Write Protection, Safe Loading, Sanitization

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Encrypt a presentation with a password, open an encrypted file, or remove encryption
- Protect a presentation from editing (modify password) or remove that protection
- Load untrusted files safely: size and count limits, strip macros, OLE, ActiveX, custom XML, custom tags
- Inspect a presentation for private or risky content (metadata, comments, notes, hidden slides, custom tags)
- Sanitize it before you share or archive it

## Encrypt and Open an Encrypted Presentation

```java
import com.devexpress.docs.office.EncryptionOptions;
import com.devexpress.docs.office.EncryptionType;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class EncryptPresentation {
    public static void main(String[] args) throws Exception {
        // Encrypt and save
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            presentation.encrypt(new EncryptionOptions("Open#2026", EncryptionType.STRONG));
            try (OutputStream output = Files.newOutputStream(Path.of("encrypted.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }

        // Open: password AND document format are required
        LoadOptions loadOptions = new LoadOptions();
        loadOptions.setPassword("Open#2026");
        loadOptions.setDocumentFormat(DocumentFormat.PPTX);
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("encrypted.pptx")), loadOptions)) {
            System.out.println("Slides: " + presentation.getSlides().size());

            // Save a decrypted copy
            presentation.removeEncryption();
            try (OutputStream output = Files.newOutputStream(Path.of("decrypted.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }

        // Wrong password
        loadOptions.setPassword("wrong");
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("encrypted.pptx")), loadOptions)) {
            System.out.println("unexpected");
        } catch (RuntimeException e) {
            // JavaException "Cannot load the document."; the cause says why
            System.out.println(e.getMessage() + " / " + (e.getCause() != null ? e.getCause().getMessage() : ""));
        }
    }
}
```

- `EncryptionOptions` and `EncryptionType` are in **`com.devexpress.docs.office`**. Do not confuse with `com.devexpress.docs.pdf.EncryptionOptions` (PDF export, see [export.md](export.md#password-protect-the-pdf)); with both packages imported by `*`, the name is ambiguous.
- **An encrypted file cannot be opened without the password.** **Always call `setDocumentFormat`**: the API cannot detect the format of an encrypted file, even with the right password.
- **The constructor clears the password in `LoadOptions`** (`getPassword()` returns `null` afterwards). Call `setPassword` again, or create new `LoadOptions`, for every load.
- Encryption stays on: a presentation loaded with a password is saved encrypted again (with the same password) until you call `removeEncryption()`.
- `encrypt` does not affect `exportToPdf`: the PDF is not password-protected.

| Load attempt | Result |
|---|---|
| No `LoadOptions`, or password without `setDocumentFormat` | `JavaException` "Cannot load the document.", cause "Cannot determine document format." |
| `setDocumentFormat(PPTX)`, no password | cause "A password is required to open this file." |
| Wrong password | cause "The specified password is incorrect." |

All three are `com.devexpress.system.JavaException` (unchecked, extends `RuntimeException`) with the same message; tell them apart by `getCause().getMessage()`. The same exception is thrown for empty, corrupted, or unsupported files.

| `EncryptionType` | Meaning |
|---|---|
| `STRONG` (default of `new EncryptionOptions(password)`) | Agile encryption, AES-256 with SHA-512 |
| `COMPATIBLE` | Standard encryption, AES-128 with SHA-1 |

`new EncryptionOptions(null)` and `new EncryptionOptions("")` throw `com.devexpress.system.ArgumentException`. Do not hard-code passwords in production code.

## Write Protection (Modify Password)

```java
import com.devexpress.docs.office.DocumentProtectionMode;
import com.devexpress.docs.office.HashAlgorithmType;
import com.devexpress.docs.office.WriteProtectionOptions;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class ProtectPresentation {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("input.pptx")))) {
            presentation.protect(new WriteProtectionOptions("Edit#2026", HashAlgorithmType.SHA512));
            System.out.println(presentation.getProtectionMode());          // ReadOnly
            try (OutputStream output = Files.newOutputStream(Path.of("protected.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }

        // The API opens and edits a protected file without the password
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("protected.pptx")))) {
            if (presentation.getProtectionMode() == DocumentProtectionMode.READ_ONLY) {
                presentation.removeProtection();
            }
            try (OutputStream output = Files.newOutputStream(Path.of("unprotected.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }
    }
}
```

- **Write protection is enforced only by PowerPoint**: it opens the file read-only until the user enters the password. The Presentation API loads, edits, and saves a protected file without a password, and `removeProtection()` needs no password. The protection stays in files saved after edits.
- Content is not encrypted. To keep content confidential, use `encrypt`.
- `getProtectionMode()`: `DocumentProtectionMode.NONE` or `READ_ONLY`.
- `new WriteProtectionOptions(password)` uses `HashAlgorithmType.SHA512`. Other values: `SHA256`, `SHA384`.
- Encryption and write protection can be combined: call both `encrypt` and `protect` before saving.

## Load Untrusted Files Safely

`LoadOptions` applies **no limits and removes nothing** by default (`getSecurityLoadingLimits()`, `getSecurityLoadingOptions()`, `getSecurityLoadingHandler()` return `null`). Set them before you call the constructor.

```java
import com.devexpress.docs.SecurityLoadingLimitExceededException;
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class SafeLoad {
    public static void main(String[] args) throws Exception {
        PresentationSecurityLoadingLimits limits = new PresentationSecurityLoadingLimits();
        limits.setMaxFileSize(50L * 1024 * 1024);      // bytes
        limits.setMaxSlideCount(200);
        limits.setMaxShapeCountPerSlide(500);
        limits.setMaxXmlElementCount(5_000_000L);
        limits.setMaxXmlElementDepth(256);

        PresentationSecurityLoadingOptions options = new PresentationSecurityLoadingOptions();
        options.setRemoveMacros(true);
        options.setRemoveActiveXContent(true);
        options.setRemoveOleObjects(true);
        options.setRemoveCustomXMLParts(true);
        options.setRemoveEmbeddedChartData(true);
        options.setRemoveCustomTags(true);
        options.setRemoveExternalImages(true);
        options.setRestrictedHyperlinkRemovalMode(RestrictedHyperlinkRemovalMode.URI_ONLY);

        LoadOptions loadOptions = new LoadOptions();
        loadOptions.setSecurityLoadingLimits(limits);
        loadOptions.setSecurityLoadingOptions(options);
        loadOptions.setSecurityLoadingHandler(new ISecurityLoadingHandler() {
            @Override
            public SecurityLimitAction handleLimitExceeded(SecurityLimitExceededParams e) {
                System.out.println("Limit exceeded: " + e.getPropertyName());     // e.g. MaxSlideCount
                return SecurityLimitAction.THROW;
            }

            @Override
            public SecurityViolationAction handleOptionsViolation(SecurityOptionsViolationParams e) {
                System.out.println("Removed: " + e.getPropertyName());            // e.g. RemoveCustomTags
                return SecurityViolationAction.REMOVE;
            }
        });

        try (InputStream input = Files.newInputStream(Path.of("untrusted.pptx"));
             Presentation presentation = new Presentation(input, loadOptions)) {
            System.out.println("Loaded " + presentation.getSlides().size() + " slides");
        } catch (SecurityLoadingLimitExceededException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}
```

| `PresentationSecurityLoadingLimits` | Type | Exception message when exceeded |
|---|---|---|
| `setMaxFileSize` | `Long` (bytes) | "The document exceeds the maximum allowed file size of N bytes." |
| `setMaxSlideCount` | `Integer` | "The presentation exceeds the maximum allowed number of slides (N)." |
| `setMaxShapeCountPerSlide` | `Integer` | "A slide exceeds the maximum allowed number of shapes per slide (N)." |
| `setMaxXmlElementCount` | `Long` | "The document exceeds the maximum allowed XML element count of N." |
| `setMaxXmlElementDepth` | `Integer` | "The document exceeds the maximum allowed XML element depth of N." |

- All limits default to `null` (no limit); set one to `null` to turn it off. Use `L` literals for the `Long` setters.
- **A hit limit throws `com.devexpress.docs.SecurityLoadingLimitExceededException`** (unchecked, not wrapped in `JavaException`). Catch this class, not `com.devexpress.office.SecurityLoadingLimitExceededException` (internal).
- With a handler, `handleLimitExceeded` decides: `SecurityLimitAction.THROW` or `CONTINUE` (load anyway). It can be called more than once for one limit (once per offending slide).
- `handleOptionsViolation` is called for content that a `setRemove...` option targets: `SecurityViolationAction.REMOVE` or `KEEP`. Without a handler the content is removed.

| `PresentationSecurityLoadingOptions` | Removes while loading |
|---|---|
| `setRemoveMacros` | VBA macros |
| `setRemoveActiveXContent` | ActiveX controls |
| `setRemoveOleObjects` | OLE objects |
| `setRemoveCustomXMLParts` | Custom XML parts (**`XML` in capitals** here, `Xml` in sanitize options) |
| `setRemoveEmbeddedChartData` | Embedded chart workbooks |
| `setRemoveCustomTags` | Custom tags (`p:tags` parts used by add-ins) |
| `setRemoveExternalImages` | Links to external images |
| `setRestrictedHyperlinkRemovalMode` | `RestrictedHyperlinkRemovalMode.NONE` (default), `URI_ONLY`, `FULL` |

## Inspect a Presentation

`inspect()` reports which risky or private content types the presentation has. It changes nothing.

```java
import com.devexpress.docs.presentation.*;

// All content types (same as inspect(PresentationInspectOptions.ALL))
PresentationInspectResult all = presentation.inspect();
for (PresentationContentType type : all.getContentTypes()) {
    System.out.println(type.name());            // AUTHOR_INFO, DOCUMENT_HISTORY, ...
}

// Selected content types: combine the int constants with |
PresentationInspectOptions selected = PresentationInspectOptions.fromValue(
        PresentationInspectOptions._ALL_METADATA
        | PresentationInspectOptions._COMMENTS
        | PresentationInspectOptions._NOTES
        | PresentationInspectOptions._HIDDEN_SLIDES
        | PresentationInspectOptions._CUSTOM_TAGS
        | PresentationInspectOptions._MACROS);
boolean hasNotes = presentation.inspect(selected).getContentTypes().contains(PresentationContentType.NOTE);
```

- `PresentationInspectOptions` is a flags class, not a Java enum: combine `_X` int constants and call `fromValue(int)`; test with `hasFlag(...)`. `MetadataRemovalScope` works the same way.
- `PresentationContentType.toString()` returns PascalCase (`AuthorInfo`); `name()` returns `AUTHOR_INFO`.
- **Every saved file reports `DOCUMENT_HISTORY`** (created/modified dates are written on save), and a new presentation also reports `EXTENDED_PROPERTY`. Do not treat them alone as "unsafe".

| `PresentationInspectOptions` flag | Reported `PresentationContentType` |
|---|---|
| `AUTHOR_INFO` | `AUTHOR_INFO` |
| `ORGANIZATION_INFO` | `ORGANIZATION_INFO` |
| `DOCUMENT_DESCRIPTION` | `DOCUMENT_DESCRIPTION` |
| `DOCUMENT_HISTORY` | `DOCUMENT_HISTORY` |
| `CUSTOM_PROPERTIES` | `CUSTOM_PROPERTY` |
| `EXTENDED_PROPERTIES` | `EXTENDED_PROPERTY` |
| `ALL_METADATA` | The six metadata types above |
| `COMMENTS` | `COMMENT` |
| `NOTES` | `NOTE` |
| `HIDDEN_SLIDES` | `HIDDEN_SLIDE` |
| `HIDDEN_SHAPES` | `HIDDEN_SHAPE` |
| `OFF_SLIDE_CONTENT` | `OFF_SLIDE_CONTENT` |
| `CUSTOM_TAGS` | `CUSTOM_TAG` |
| `CUSTOM_XML_PARTS` | `CUSTOM_XML_PART` |
| `EMBEDDED_CHART_DATA` | `EMBEDDED_CHART_DATA` |
| `MACROS` | `MACRO` |
| `ACTIVE_X_CONTENT` | `ACTIVE_X_CONTENT` |
| `OLE_OBJECTS` | `OLE_OBJECT` |
| `ALL` / `NONE` | Everything / nothing |

Flags are plural (`NOTES`, `CUSTOM_TAGS`); content types are singular (`NOTE`, `CUSTOM_TAG`).

## Inspect, Sanitize, Save

```java
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;
import java.util.List;

public class InspectAndSanitize {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("untrusted.pptx"));
             Presentation presentation = new Presentation(input)) {
            PresentationInspectResult inspection = presentation.inspect();
            System.out.println("Found: " + inspection.getContentTypes());

            // Removal options for exactly what was found
            PresentationSanitizeOptions options = inspection.createSanitizeOptions();
            List<PresentationSanitizeResult> results = presentation.sanitize(options);
            for (PresentationSanitizeResult result : results) {
                System.out.println(result.getType() + ": " + result.getAction());    // e.g. HiddenSlide: Removed
            }

            try (OutputStream output = Files.newOutputStream(Path.of("sanitized.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }
    }
}
```

- `createSanitizeOptions()` turns on removal for each type found, with `HiddenSlides`/`HiddenShapes` = `REMOVE` if hidden slides/shapes were found (otherwise `IGNORE`). **Hidden slides found by `inspect` are deleted.**
- `sanitize` returns one `PresentationSanitizeResult` per content type it changed: `getType()` (`PresentationContentType`) and `getAction()` (`PresentationSanitizeAction.REMOVED` or `MADE_VISIBLE`).
- Save after `sanitize`; changes are in memory only until then.
- After `sanitize`, `getDocumentProperties().getCustomProperties()` can still list removed custom properties in memory, but the saved file has none. Check the saved file (reload it) instead.

## Sanitize with Your Own Options

```java
import com.devexpress.docs.office.HiddenContentSanitizeMode;
import com.devexpress.docs.office.MetadataRemovalScope;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;
import java.util.List;

public class SanitizeForSharing {
    public static void main(String[] args) throws Exception {
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("untrusted.pptx")))) {
            // new PresentationSanitizeOptions() has EVERYTHING on; switch off what you want to keep
            PresentationSanitizeOptions options = new PresentationSanitizeOptions();
            options.setMetadata(MetadataRemovalScope.fromValue(
                    MetadataRemovalScope._AUTHOR_INFO | MetadataRemovalScope._ORGANIZATION_INFO));
            options.setRemoveNotes(false);                                      // keep speaker notes
            options.setHiddenSlides(HiddenContentSanitizeMode.MAKE_VISIBLE);   // keep hidden slides, unhide them
            options.setHiddenShapes(HiddenContentSanitizeMode.IGNORE);
            options.setRemoveComments(true);
            options.setRemoveCustomTags(true);
            options.setRemoveOffSlideContent(true);

            List<PresentationSanitizeResult> results = presentation.sanitize(options);
            System.out.println(results.size() + " content types changed");

            try (OutputStream output = Files.newOutputStream(Path.of("shared.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }
    }
}
```

**`sanitize()` without arguments and `new PresentationSanitizeOptions()` enable every option**: all metadata, comments, notes, custom tags, off-slide content, embedded chart data, macros, ActiveX, OLE, custom XML, and hidden slides and shapes = `REMOVE`. A plain `presentation.sanitize()` deletes hidden slides and all speaker notes.

| `PresentationSanitizeOptions` | Default | Removes |
|---|---|---|
| `setMetadata(MetadataRemovalScope)` | `ALL` | Document properties: `AUTHOR_INFO`, `ORGANIZATION_INFO`, `DOCUMENT_DESCRIPTION`, `DOCUMENT_HISTORY`, `CUSTOM_PROPERTIES`, `EXTENDED_PROPERTIES`, `ALL`, `NONE` |
| `setRemoveComments(boolean)` | `true` | Slide comments |
| `setRemoveNotes(boolean)` | `true` | Speaker notes |
| `setHiddenSlides(HiddenContentSanitizeMode)` | `REMOVE` | `IGNORE` (keep hidden), `MAKE_VISIBLE`, `REMOVE` |
| `setHiddenShapes(HiddenContentSanitizeMode)` | `REMOVE` | Same values |
| `setRemoveOffSlideContent(boolean)` | `true` | Shapes outside the slide area |
| `setRemoveCustomTags(boolean)` | `true` | Custom tags |
| `setRemoveEmbeddedChartData(boolean)` | `true` | Embedded chart workbooks |
| `setRemoveMacros(boolean)` | `true` | VBA macros |
| `setRemoveActiveXContent(boolean)` | `true` | ActiveX controls |
| `setRemoveOleObjects(boolean)` | `true` | OLE objects |
| `setRemoveCustomXmlParts(boolean)` | `true` | Custom XML parts |

`HiddenContentSanitizeMode` and `MetadataRemovalScope` are in `com.devexpress.docs.office`. The API has no getters for comments or custom tags; `inspect` and `sanitize` are the way to find and remove them.

## API Reference

| Type | Package | Members |
|---|---|---|
| `Presentation` | `com.devexpress.docs.presentation` | `encrypt`, `removeEncryption`, `protect`, `removeProtection`, `getProtectionMode`, `inspect`, `sanitize` |
| `LoadOptions` | `com.devexpress.docs.presentation` | `setPassword`, `setDocumentFormat`, `setSecurityLoadingLimits`, `setSecurityLoadingOptions`, `setSecurityLoadingHandler` |
| `EncryptionOptions`, `EncryptionType`, `WriteProtectionOptions`, `HashAlgorithmType`, `DocumentProtectionMode` | `com.devexpress.docs.office` | Encryption and write protection |
| `PresentationSecurityLoadingLimits`, `PresentationSecurityLoadingOptions` | `com.devexpress.docs.presentation` | Load limits and removal |
| `ISecurityLoadingHandler`, `SecurityLimitAction`, `SecurityViolationAction`, `RestrictedHyperlinkRemovalMode` | `com.devexpress.docs.office` | Loading handler |
| `SecurityLoadingLimitExceededException` | `com.devexpress.docs` | Thrown when a limit is hit |
| `PresentationInspectOptions`, `PresentationInspectResult`, `PresentationContentType` | `com.devexpress.docs.presentation` | Inspection |
| `PresentationSanitizeOptions`, `PresentationSanitizeResult`, `PresentationSanitizeAction` | `com.devexpress.docs.presentation` | Sanitization |
| `HiddenContentSanitizeMode`, `MetadataRemovalScope` | `com.devexpress.docs.office` | Sanitize option values |
