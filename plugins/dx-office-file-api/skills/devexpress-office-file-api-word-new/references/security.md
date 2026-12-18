# Security: Encryption, Protection, Range Permissions, and Safe Loading

> **CTP**: `DevExpress.Docs.Word` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Require a password to open a document, open an encrypted file, or remove encryption
- Restrict editing (read-only, comments only, tracked changes only, form filling) or require a password to modify
- Let specific users or everyone edit some ranges of a protected document
- Read or remove protection from a loaded file
- Load untrusted files safely: size limits, removal of macros, DDE fields, `INCLUDEPICTURE` fields, external content
- Find and remove metadata, comments, tracked changes, macros, and hidden text before you share a file

## Concept

Two independent layers:

| Layer | Users need the password to | API |
|---|---|---|
| Encryption | Open the file | `WordDocument.Encrypt(EncryptionOptions)`, `LoadOptions.Password`, `WordDocument.RemoveEncryption()` |
| Protection | Remove editing restrictions; with `RequirePasswordToModify`, open the file in edit mode | `WordDocument.Protect(DocumentProtectionOptions)`, `WordDocument.RemoveProtection()` |

Protection is enforced by Word and other editors, not by this API: your code can edit a protected document and remove protection without a password. `EncryptionOptions`, `EncryptionType`, `HashAlgorithmType`, `DocumentProtectionMode`, `ISecurityLoadingHandler`, `MetadataRemovalScope`, `HiddenContentSanitizeMode`, and `InvisibleContentSanitizeMode` are in `DevExpress.Docs.Office`. `DocumentProtectionOptions`, `DocumentProtectionType`, `RangePermissionDefinition`, `DocumentSecurityLoadingLimits`, `DocumentSecurityLoadingOptions`, `DocumentInspectOptions`, `DocumentSanitizeOptions`, and `TrackedChangesSanitizeMode` are in `DevExpress.Docs.Word`. `SecurityLoadingLimitExceededException` is in `DevExpress.Docs`.

## Encrypt, Open, and Decrypt a Document

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using System;
using System.IO;

// Encrypt: the file is encrypted when it is saved
using (WordDocument document = new WordDocument()) {
    document.Body.AddParagraph("Confidential");
    document.Encrypt(new EncryptionOptions("password", EncryptionType.Strong));
    using (FileStream output = File.Create("encrypted.docx"))
        document.Save(output, DocumentFormat.Docx);
}

// Open: pass the password in LoadOptions
LoadOptions loadOptions = new LoadOptions() { Password = "password" };
using (FileStream input = File.OpenRead("encrypted.docx"))
using (WordDocument document = new WordDocument(input, loadOptions)) {
    Console.WriteLine(document.EncryptionType);   // Strong (null when the file is not encrypted)

    // Saving again keeps the same password; Encrypt replaces it; RemoveEncryption drops it
    document.RemoveEncryption();
    using (FileStream output = File.Create("decrypted.docx"))
        document.Save(output, DocumentFormat.Docx);
}
```

- `EncryptionOptions(password, type = EncryptionType.Strong)`: the password is a constructor argument (no settable `Password`). `Strong` uses modern algorithms; `Compatible` uses outdated algorithms for old Office versions; use `Strong` unless you must support them.
- The password must have 1-255 characters. `""` and `null` throw `ArgumentException` in the constructor; a longer password throws `ArgumentException` at `Encrypt`.
- DOCX, DOCM, DOTX, DOTM, DOC, and DOT files are encrypted. RTF, ODT, Flat OPC, HTML, and TXT output is written unencrypted without a warning.
- A missing or wrong password throws `Exception` "Cannot load the document." with an `InvalidOperationException` inside: "A password is required to open this file." or "The specified password is incorrect." `LoadOptions.Password` is cleared after every load attempt.
- PDF passwords are a different class: `DevExpress.Docs.Pdf.EncryptionOptions` ([export-pdf.md](export-pdf.md)).

## Restrict Editing

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using System;
using System.IO;

using (FileStream input = File.OpenRead("input.docx"))
using (WordDocument document = new WordDocument(input)) {
    // Users can only add comments; the password removes the restriction in Word
    DocumentProtectionOptions options = new DocumentProtectionOptions("password", HashAlgorithmType.Sha512) {
        ProtectionType = DocumentProtectionType.AllowComments
    };
    document.Protect(options);
    Console.WriteLine($"{document.ProtectionType} / {document.ProtectionMode}");   // AllowComments / None

    using (FileStream output = File.Create("comments_only.docx"))
        document.Save(output, DocumentFormat.Docx);

    // Password to modify, no editing restrictions: Word opens the file read-only until the user enters the password
    document.Protect(new DocumentProtectionOptions("password") {
        ProtectionType = DocumentProtectionType.None,
        RequirePasswordToModify = true
    });
    Console.WriteLine($"{document.ProtectionType} / {document.ProtectionMode}");   // None / ReadOnly

    using (FileStream output = File.Create("password_to_modify.docx"))
        document.Save(output, DocumentFormat.Docx);
}
```

| `DocumentProtectionType` | Users can |
|---|---|
| `ReadOnly` (default in `DocumentProtectionOptions`) | Only read; plus edit ranges with range permissions |
| `AllowComments` | Add comments; plus edit ranges with range permissions |
| `TrackedChanges` | Edit, but every change is tracked |
| `FillInForms` | Fill in form fields and content controls only |
| `None` | Edit freely (use with `RequirePasswordToModify`) |

- `DocumentProtectionOptions(password, hashAlgorithm = HashAlgorithmType.Sha512)`; `HashAlgorithmType`: `Sha256`, `Sha384`, `Sha512`. A `null` password lets users remove the restriction without a password. With `RequirePasswordToModify = true`, a `null` or empty password throws `ArgumentException` at `Protect`. The restriction password and the modify password are the same.
- Read the state: `WordDocument.ProtectionType` (`DocumentProtectionType`), `WordDocument.ProtectionMode` (`DocumentProtectionMode.None` or `ReadOnly`; `ReadOnly` means "password to modify"), `WordDocument.EncryptionType` (`EncryptionType?`).
- Each `Protect` call replaces all current protection settings. `RemoveProtection()` removes restrictions and the modify password without a password; encryption and range permissions stay. `RemoveEncryption()` keeps protection.

## Range Permissions (Editable Ranges)

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using System;
using System.IO;

using (WordDocument document = new WordDocument()) {
    Paragraph title = document.Body.AddParagraph("Contract");
    Paragraph notes = document.Body.AddParagraph("Notes: anyone can edit this paragraph.");
    Paragraph terms = document.Body.AddParagraph("Terms: only John can edit this paragraph.");

    // Everyone: userName = null, group = "Everyone". One user: userName, group = null
    document.RangePermissions.Create(document.Body.GetRange(notes), new RangePermissionDefinition(null, "Everyone"));
    document.RangePermissions.Create(document.Body.GetRange(terms), new RangePermissionDefinition("john.smith@example.com", null));

    // Range permissions work only in a document protected as ReadOnly or AllowComments
    document.Protect(new DocumentProtectionOptions("password", HashAlgorithmType.Sha512) {
        ProtectionType = DocumentProtectionType.ReadOnly
    });

    foreach (RangePermission permission in document.RangePermissions) {
        string text = permission.DocumentFragment.GetText(permission.Range).Trim();
        Console.WriteLine($"User: {permission.UserName}, group: {permission.Group}, text: {text}");
    }

    // Remove (iterate backwards); the text stays
    for (int i = document.RangePermissions.Count - 1; i >= 0; i--)
        if (document.RangePermissions[i].Group == "Everyone")
            document.RangePermissions.Remove(document.RangePermissions[i]);

    using (FileStream output = File.Create("permissions.docx"))
        document.Save(output, DocumentFormat.Docx);
}
```

- `WordDocument.RangePermissions` contains permissions from the body, headers, footers, comments, and text boxes. Use `permission.DocumentFragment.GetText(permission.Range)` to read the text.
- `Create` merges a range that overlaps or touches a permission with the same user and group into one permission and returns it. The old `RangePermission` object gets `Invalidated == true`; reading its `UserName`, `Group`, or `Range` throws `InvalidOperationException`. The same happens after `Remove` or when all text of the range is deleted.

## Load Untrusted Documents Safely

```csharp
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using System;
using System.IO;

LoadOptions loadOptions = new LoadOptions() {
    SecurityLoadingLimits = new DocumentSecurityLoadingLimits() {
        MaxFileSize = 10 * 1024 * 1024,
        MaxParagraphCount = 100_000,
        MaxTableCount = 100,
        MaxTableRowCount = 1000
    },
    SecurityLoadingOptions = new DocumentSecurityLoadingOptions() {
        RemoveMacros = true,
        RemoveActiveXContent = true,
        RemoveOleObjects = true,
        RemoveExternalImages = true,
        RemoveDDEFields = true,              // removes DDE/DDEAUTO fields, code and result
        RemoveIncludePictureFields = true    // removes INCLUDEPICTURE fields, code and result
    },
    SecurityLoadingHandler = new SecurityLogger()   // optional: log, continue, or keep content
};

try {
    using (FileStream input = File.OpenRead("received.docx"))
    using (WordDocument document = new WordDocument(input, loadOptions))
        Console.WriteLine($"Loaded {document.Body.Count} blocks");
}
catch (SecurityLoadingLimitExceededException e) {   // thrown directly, not wrapped in "Cannot load the document."
    Console.WriteLine($"Rejected: {e.Message}");
}

class SecurityLogger : ISecurityLoadingHandler {
    public SecurityLimitAction HandleLimitExceeded(SecurityLimitExceededParams parameters) {
        Console.WriteLine($"Limit exceeded: {parameters.PropertyName}");   // for example, MaxParagraphCount
        return SecurityLimitAction.Throw;      // Continue = load the whole document anyway
    }
    public SecurityViolationAction HandleOptionsViolation(SecurityOptionsViolationParams parameters) {
        Console.WriteLine($"Detected: {parameters.PropertyName}");         // for example, RemoveDDEFields
        return SecurityViolationAction.Remove; // Keep = keep this content
    }
}
```

Limits (`int?`/`long?`, `null` = no limit, all `null` by default): `MaxFileSize`, `MaxXmlElementDepth`, `MaxXmlElementCount`, `MaxSectionsCount`, `MaxParagraphCount`, `MaxTableCount`, `MaxTableRowCount`, `MaxSubDocumentCount`. Removal options (all `false` by default): `RemoveMacros`, `RemoveActiveXContent`, `RemoveOleObjects`, `RemoveCustomXMLParts`, `RemoveExternalImages`, `RestrictedHyperlinkRemovalMode` (`None`, `Full`, `UriOnly`), `RemoveDDEFields`, `RemoveIncludePictureFields`.

`HandleLimitExceeded` is called once per exceeded limit (`MaxTableRowCount`: once per table). `HandleOptionsViolation` is called once per option that found content, and the returned action applies to all content of that option. Without a handler, limits throw and options remove content.

## Inspect and Sanitize Before Sharing

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Word;
using System;
using System.IO;

using (FileStream input = File.OpenRead("received.docx"))
using (WordDocument document = new WordDocument(input)) {
    // Detect (does not modify the document)
    DocumentInspectResult inspection = document.Inspect();   // or Inspect(DocumentInspectOptions.Comments | DocumentInspectOptions.TrackedChanges)
    foreach (DocumentContentType type in inspection.ContentTypes)
        Console.WriteLine($"Detected: {type}");

    // Remove personal data and comments, but ACCEPT tracked changes (the default rejects them)
    DocumentSanitizeOptions options = new DocumentSanitizeOptions() {
        Metadata = MetadataRemovalScope.AuthorInfo | MetadataRemovalScope.OrganizationInfo,
        RemoveComments = true,
        TrackedChanges = TrackedChangesSanitizeMode.Accept,
        HiddenText = HiddenContentSanitizeMode.MakeVisible,
        InvisibleText = InvisibleContentSanitizeMode.Ignore,
        RemoveCustomXmlParts = false,
        RemoveMacros = true,
        RemoveOleObjects = false,
        RemoveActiveXContent = true
    };
    foreach (DocumentSanitizeResult result in document.Sanitize(options))
        Console.WriteLine($"{result.Type}: {result.Action}");   // Removed, MadeVisible, Accepted, Rejected

    using (FileStream output = File.Create("shared.docx"))
        document.Save(output, DocumentFormat.Docx);
}
```

| Call | Tracked changes | Other content |
|---|---|---|
| `Sanitize()` / `new DocumentSanitizeOptions()` | **Rejected**: inserted text is deleted, deleted text comes back | Removes all metadata, custom XML parts, comments, macros, ActiveX, OLE objects, hidden text, invisible text |
| `Sanitize(inspection.CreateSanitizeOptions())` | **Rejected** if detected | Removes what `Inspect` detected; other settings are off |
| `TrackedChanges = TrackedChangesSanitizeMode.Accept` | Accepted: the document keeps the final text | |
| `TrackedChangesSanitizeMode.Ignore` | Kept as revisions | |

- `DocumentContentType` / `DocumentInspectOptions` cover `AuthorInfo`, `OrganizationInfo`, `DocumentDescription`, `DocumentHistory`, `CustomProperty`, `ExtendedProperty`, `Comment`, `CustomXmlPart`, `OleObject`, `Macro`, `ActiveXContent`, `HiddenText`, `InvisibleText` (text colored like the background), `TrackedChanges` (`DocumentInspectOptions` also has `AllMetadata`, `AllReviewData`, `All`).
- `MetadataRemovalScope` flags: `None`, `AuthorInfo`, `OrganizationInfo`, `DocumentDescription`, `DocumentHistory`, `CustomProperties`, `ExtendedProperties`, `All`. `Metadata` does not cover custom XML parts (`RemoveCustomXmlParts`). `HiddenContentSanitizeMode` / `InvisibleContentSanitizeMode`: `Ignore`, `MakeVisible`, `Remove`.
- `Sanitize` returns one result per processed content type, not per object; types without content are not listed.
- `Sanitize` does not remove DDE or `INCLUDEPICTURE` fields; use `DocumentSecurityLoadingOptions` when you load the file.

## Gotchas

- **`Sanitize()` without options rejects tracked changes.** A reviewer's inserted text disappears and deleted text returns; the result can differ from what the author sees in Word with "No Markup". To publish the final text, set `TrackedChanges = TrackedChangesSanitizeMode.Accept` (or call `document.Revisions.AcceptAll()` first, see [comments-revisions.md](comments-revisions.md)). `CreateSanitizeOptions()` rejects them too.
- `Sanitize` and `Inspect` work on the in-memory document. `Save` writes `Application`, `Version`, and dates again, so a saved and reloaded file reports `DocumentHistory` and `ExtendedProperty` again. Use `ExportedDocumentProperties` ([documents.md](documents.md)) to control what the file stores. A new document also reports these two types.
- After `Sanitize` removes content, elements you obtained earlier (for example, `Paragraph` objects) are no longer part of the document. Get them again.
- `Encrypt`, `RemoveEncryption`, `Protect`, and `RemoveProtection` affect how the file is written; they do not block your code. Save protected documents as DOCX or DOC: RTF keeps editing restrictions but loses the password to modify and encryption, ODT keeps no protection.
- `EncryptionOptions` exists in both `DevExpress.Docs.Office` (file encryption) and `DevExpress.Docs.Pdf` (PDF export). Do not import both namespaces without an alias.
- `SecurityLoadingLimitExceededException` is not wrapped: catch it before a general `catch (Exception)` that expects "Cannot load the document.".
