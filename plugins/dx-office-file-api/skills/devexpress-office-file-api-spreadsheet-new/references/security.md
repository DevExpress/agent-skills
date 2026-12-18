# Security: Encryption, Protection, and Safe Loading

> **CTP**: `DevExpress.Docs.Spreadsheet` is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Require a password to open a workbook, open an encrypted file, or remove encryption
- Protect workbook structure, a worksheet, or a chart sheet; lock cells and hide formulas
- Let users edit some cells of a protected worksheet (unlocked cells, protected ranges)
- Read or remove protection from a loaded file
- Load untrusted files safely: limits, removal of macros, external links, and restricted formulas
- Find and remove metadata, comments, macros, and hidden content before you share a file

## Concept

Three independent layers:

| Layer | Users need the password to | API |
|---|---|---|
| Encryption | Open the file | `Workbook.Encrypt(EncryptionOptions)`, `LoadOptions.Password`, `Workbook.RemoveEncryption()` |
| Workbook protection | Change sheet structure / windows; optionally modify the file | `Workbook.Protect(WorkbookProtectionOptions)`, `Workbook.RemoveProtection()` |
| Sheet protection | Edit locked cells and objects | `Worksheet.Protect(WorksheetProtectionOptions)`, `ChartSheet.Protect(ChartSheetProtectionOptions)`, `Sheet.RemoveProtection()` |

Protection is enforced by Excel, not by this API: your code can still change protected cells and remove protection without a password. Option classes take the password in the constructor (`null` = no password) plus an optional `HashAlgorithmType` (`Sha256`, `Sha384`, `Sha512`; default `Sha512`). `EncryptionOptions`, `EncryptionType`, `HashAlgorithmType`, `ISecurityLoadingHandler`, `MetadataRemovalScope`, `HiddenContentSanitizeMode`, and `InvisibleContentSanitizeMode` are in `DevExpress.Docs.Office`; `WorkbookInspectOptions`, `WorkbookContentType`, `WorkbookSanitizeAction`, and `WorkbookSanitizeOptions` are in `DevExpress.Docs.Spreadsheet`.

Legacy members that do not exist: `Workbook.Unprotect(password)`, `Worksheet.Unprotect(password)`, `Workbook.IsProtected`, `Worksheet.Protect(password, permissions)`, `Workbook.DocumentSettings.Encryption`, `EncryptionSettings`. Use the option-object methods shown below.

## Encrypt, Open, and Decrypt a Workbook

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

// Never hardcode passwords: read them from configuration, user secrets, or a vault
string password = Environment.GetEnvironmentVariable("WORKBOOK_PASSWORD")
    ?? throw new InvalidOperationException("WORKBOOK_PASSWORD is not set.");

// Encrypt: the file is encrypted when it is saved
using (Workbook workbook = new Workbook()) {
    workbook.Worksheets[0].Cells["A1"].Value = "Confidential";
    workbook.Encrypt(new EncryptionOptions(password, EncryptionType.Strong));
    using (FileStream output = File.Create("encrypted.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}

// Open: pass the password in LoadOptions
LoadOptions loadOptions = new LoadOptions() { Password = password };
using (FileStream input = File.OpenRead("encrypted.xlsx"))
using (Workbook workbook = new Workbook(input, loadOptions)) {
    Console.WriteLine(workbook.Worksheets[0].Cells["A1"].Value.TextValue);

    // Saving again keeps the same password; Encrypt replaces it; RemoveEncryption drops it
    workbook.RemoveEncryption();
    using (FileStream output = File.Create("decrypted.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}

// From a byte array or MemoryStream, also set the format: an encrypted XLSX cannot be detected from content
byte[] buffer = File.ReadAllBytes("encrypted.xlsx");
try {
    // No Password (or a wrong one): the load throws
    using (Workbook workbook = new Workbook(buffer, new LoadOptions() { DocumentFormat = DocumentFormat.Xlsx })) { }
}
catch (Exception e) {
    // "Cannot load the document." + InnerException: "The specified password is incorrect." / "A password is required to open this file."
    Console.WriteLine($"{e.Message} {e.InnerException?.Message}");
}
```

- `EncryptionType.Strong` (default) uses modern algorithms; `Compatible` uses outdated algorithms for old Office versions. XLS files always use RC4 regardless of the type: use XLSX for sensitive data.
- XLSX, XLSM, XLSB, and XLS can be encrypted. CSV/TXT output is never encrypted.
- The password must have 1-255 characters. `""` and `null` throw `ArgumentException` in the constructor; a longer password throws `ArgumentException` only at `Save`.
- `LoadOptions.Password` is reset after every load (even a failed one). Set it again before you reuse the `LoadOptions` object.
- PDF passwords are a different class: `DevExpress.Docs.Pdf.EncryptionOptions` ([export-pdf.md](export-pdf.md)).

## Protect the Workbook Structure

```csharp
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

// Never hardcode passwords: read them from configuration, user secrets, or a vault
string password = Environment.GetEnvironmentVariable("WORKBOOK_PASSWORD")
    ?? throw new InvalidOperationException("WORKBOOK_PASSWORD is not set.");

using (Workbook workbook = new Workbook()) {
    workbook.Worksheets.Add(new Worksheet("Data"));

    WorkbookProtectionOptions options = new WorkbookProtectionOptions(password, "Finance Team") {
        LockStructure = true,              // default: no add/delete/rename/move/hide sheets
        LockWindows = false,
        RequirePasswordToModify = true     // Excel asks for the password or offers read-only mode
    };
    workbook.Protect(options);
    workbook.ReadOnlyRecommended = true;   // only a recommendation, not protection

    Console.WriteLine(workbook.ProtectionMode);   // flags: LockStructure, ReadOnly
    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}
```

`WorkbookProtectionOptions` constructors: `(password, hashAlgorithm = Sha512)` and `(password, userName, hashAlgorithm = Sha512)`; `userName` is shown in Excel's modify-password prompt. `Workbook.ProtectionMode` returns `WorkbookProtectionMode` flags (`None`, `ReadOnly`, `LockStructure`, `LockWindows`).

## Protect a Worksheet, Lock Cells, Hide Formulas

All cells are locked by default; locking takes effect only after the sheet is protected.

```csharp
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

// Never hardcode passwords: read them from configuration, user secrets, or a vault
string password = Environment.GetEnvironmentVariable("SHEET_PASSWORD")
    ?? throw new InvalidOperationException("SHEET_PASSWORD is not set.");

using (Workbook workbook = new Workbook()) {
    Worksheet worksheet = workbook.Worksheets[0];
    worksheet.Cells["A1"].Value = "Quantity";
    worksheet.Cells["B1"].Value = 10;
    worksheet.Cells["A2"].Value = "Total";
    worksheet.Cells["B2"].Formula = "=B1*18";

    // Unlock input cells
    worksheet["B1"].ApplyProtection(new ProtectionFormat(locked: false, hidden: false));
    // Keep B2 locked and hide its formula in the formula bar
    worksheet["B2"].ApplyProtection(new ProtectionFormat(locked: true, hidden: true));

    // Let users resize rows/columns and sort in addition to selecting cells
    WorksheetProtectionOptions options = new WorksheetProtectionOptions(password) {
        Permissions = WorksheetProtectionPermissions.Default
            | WorksheetProtectionPermissions.FormatColumns
            | WorksheetProtectionPermissions.FormatRows
            | WorksheetProtectionPermissions.Sort
    };
    worksheet.Protect(options);

    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}
```

`ProtectionFormat` is an immutable struct: use the constructor or `WithLocked`/`WithHidden`, then apply it with `CellRange.ApplyProtection`, `CellFormat.Protection`, or `Style.Protection`. `WorksheetProtectionPermissions` flags: `None`, `SelectLockedCells`, `SelectUnlockedCells`, `Default` (select locked and unlocked cells), `FormatCells`, `FormatColumns`, `FormatRows`, `InsertColumns`, `InsertRows`, `InsertHyperlinks`, `DeleteColumns`, `DeleteRows`, `Sort`, `AutoFilters`, `PivotTables`, `Objects`, `Scenarios`. In a protected sheet, `ShapeBase.Lock` and `ShapeBase.LockText` control drawing objects unless `Objects` is allowed.

Chart sheet: `chartSheet.Protect(new ChartSheetProtectionOptions(password) { LockContent = true, LockObjects = true })` (both `true` by default); read the state with `ChartSheet.ProtectionMode`.

## Protected Ranges (Edit With a Range Password)

```csharp
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

// Never hardcode passwords: read them from configuration, user secrets, or a vault
string rangePassword = Environment.GetEnvironmentVariable("RANGE_PASSWORD")
    ?? throw new InvalidOperationException("RANGE_PASSWORD is not set.");
string sheetPassword = Environment.GetEnvironmentVariable("SHEET_PASSWORD")
    ?? throw new InvalidOperationException("SHEET_PASSWORD is not set.");

using (Workbook workbook = new Workbook()) {
    Worksheet worksheet = workbook.Worksheets[0];
    worksheet.Cells["A1"].Value = "Region";
    worksheet.Cells["B1"].Value = "Budget";

    // Users enter the range password to edit B2:B3 (null password = edit freely)
    worksheet.ProtectedRanges.Add("Budget", worksheet["B2:B3"], rangePassword);
    worksheet.ProtectedRanges.Add("Notes", worksheet["D2:D3"].Union(worksheet["F2:F3"]), null);

    // ProtectedRange is immutable: assign a modified copy back by index
    int index = worksheet.ProtectedRanges.IndexOf("Budget");
    worksheet.ProtectedRanges[index] = worksheet.ProtectedRanges[index]
        .WithRange(worksheet["B2:B10"])
        .WithSecurityDescriptor(new SecurityDescriptorStringBuilder()
            .Allow("S-1-5-32-545")    // BUILTIN\Users edit without a password
            .ToString());

    ProtectedRange budget = worksheet.ProtectedRanges["Budget"];
    Console.WriteLine($"{budget.Name}: {budget.Range}, HasPassword = {budget.HasPassword}");

    worksheet.Protect(new WorksheetProtectionOptions(sheetPassword));   // ranges work only in a protected sheet

    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}
```

Range names start with a letter or underscore and may contain letters, digits, `_`, `.`, and spaces (otherwise `ArgumentException`). Names must be unique per worksheet (case-insensitive), but `Add` does not reject a duplicate: check `Contains(name)` first. You cannot read a range password, only `HasPassword`. Remove ranges with `Remove(name)`, `RemoveAt(index)`, or `Clear()`. Ranges move with cells when rows/columns are inserted or deleted.

## Check and Remove Protection

```csharp
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

using (FileStream input = File.OpenRead("input.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    Console.WriteLine($"Workbook: {workbook.ProtectionMode}");
    foreach (Sheet sheet in workbook.Sheets) {
        if (sheet is Worksheet worksheet && worksheet.IsProtected)
            Console.WriteLine($"{worksheet.Name}: {worksheet.ProtectionPermissions}");
        if (sheet.IsProtected)
            sheet.RemoveProtection();      // no password needed
    }
    workbook.RemoveProtection();           // does not touch sheet protection

    using (FileStream output = File.Create("result.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}
```

## Load Untrusted Workbooks Safely

```csharp
using DevExpress.Docs;
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

LoadOptions loadOptions = new LoadOptions() {
    SecurityLoadingLimits = new WorkbookSecurityLoadingLimits() {
        MaxFileSize = 10 * 1024 * 1024,
        MaxWorksheetCount = 50,
        MaxSheetCellCount = 1_000_000
    },
    SecurityLoadingOptions = new WorkbookSecurityLoadingOptions() {
        RemoveMacros = true,
        RemoveActiveXContent = true,
        RemoveOleObjects = true,
        RemoveExternalWorkbooks = true,
        RemoveExternalConnections = true,
        RemoveRestrictedFormulas = true
    },
    SecurityLoadingHandler = new SecurityLogger()   // optional: log, continue, or keep content
};

try {
    using (FileStream input = File.OpenRead("input.xlsx"))
    using (Workbook workbook = new Workbook(input, loadOptions))
        Console.WriteLine($"Loaded {workbook.Sheets.Count} sheets");
}
catch (SecurityLoadingLimitExceededException e) {   // namespace DevExpress.Docs
    Console.WriteLine($"Rejected: {e.Message}");
}

class SecurityLogger : ISecurityLoadingHandler {
    public SecurityLimitAction HandleLimitExceeded(SecurityLimitExceededParams parameters) {
        Console.WriteLine($"Limit exceeded: {parameters.PropertyName}");
        return SecurityLimitAction.Throw;      // Continue = load the whole document anyway
    }
    public SecurityViolationAction HandleOptionsViolation(SecurityOptionsViolationParams parameters) {
        Console.WriteLine($"Detected: {parameters.PropertyName}");
        return SecurityViolationAction.Remove; // Keep = keep this content
    }
}
```

Limits (`null` = no limit, all `null` by default): `MaxFileSize`, `MaxXmlElementDepth`, `MaxXmlElementCount`, `MaxWorksheetCount`, `MaxChartCount`, `MaxSheetCellCount`, `MaxSheetRowCount`, `MaxSheetColumnCount`. Removal options (all `false` by default): `RemoveMacros`, `RemoveActiveXContent`, `RemoveOleObjects`, `RemoveCustomXMLParts`, `RemoveExternalImages`, `RestrictedHyperlinkRemovalMode`, `RemovePivotCaches`, `RemoveRestrictedFormulas`, `RemoveExternalWorkbooks`, `RemoveExternalConnections`. `HandleLimitExceeded` is called once per exceeded workbook limit and once per worksheet for sheet limits; `HandleOptionsViolation` once per option that found content.

For CSV, keep `CsvLoadOptions.ImportFormulas = false` (default) for untrusted files.

## Inspect and Sanitize Before Sharing

```csharp
using DevExpress.Docs.Office;
using DevExpress.Docs.Spreadsheet;
using System;
using System.IO;

using (FileStream input = File.OpenRead("input.xlsx"))
using (Workbook workbook = new Workbook(input)) {
    // Detect (does not modify the workbook)
    WorkbookInspectResult inspection = workbook.Inspect(WorkbookInspectOptions.All);
    foreach (WorkbookContentType type in inspection.ContentTypes)
        Console.WriteLine($"Detected: {type}");

    // Remove what was detected: workbook.Sanitize(inspection.CreateSanitizeOptions())
    // Or choose per content type:
    WorkbookSanitizeOptions options = new WorkbookSanitizeOptions() {
        Metadata = MetadataRemovalScope.AuthorInfo | MetadataRemovalScope.CustomProperties,
        RemoveComments = true,
        HiddenSheets = HiddenContentSanitizeMode.MakeVisible,
        HiddenRows = HiddenContentSanitizeMode.MakeVisible,
        HiddenColumns = HiddenContentSanitizeMode.Ignore,
        InvisibleCellText = InvisibleContentSanitizeMode.Remove
    };
    foreach (WorkbookSanitizeResult result in workbook.Sanitize(options))
        Console.WriteLine($"{result.Type}: {result.Action}");   // Removed or MadeVisible

    using (FileStream output = File.Create("result_clean.xlsx"))
        workbook.Save(output, DocumentFormat.Xlsx);
}
```

- `Sanitize()` without options removes everything: metadata, custom XML parts, comments and threaded comments, macros, ActiveX, OLE objects, hidden sheets, rows, and columns, and invisible cell text (text colored like its fill). `WorkbookSanitizeOptions` defaults are the same (everything on, hidden content `Remove`).
- `HiddenContentSanitizeMode` / `InvisibleContentSanitizeMode`: `Ignore`, `MakeVisible`, `Remove`. `MetadataRemovalScope` flags: `None`, `AuthorInfo`, `OrganizationInfo`, `DocumentDescription`, `DocumentHistory`, `CustomProperties`, `ExtendedProperties`, `All`. `Metadata` does not cover custom XML parts (`RemoveCustomXmlParts`).
- `Sanitize` returns one result per processed content type, not per object.

## Gotchas

- `Encrypt` and `RemoveEncryption` change only how the file is written on the next save; the in-memory workbook is never encrypted. `Extract` results do not inherit workbook protection or encryption, but extracted worksheets keep their worksheet protection ([workbooks.md](workbooks.md)).
- Deleting rows, columns, or cells that contain locked cells on a protected worksheet throws `InvalidOperationException` ("The affected range contains locked cells on a protected worksheet"). Call `RemoveProtection()` first, or unlock the cells. Other edits are not blocked.
- `Sanitize` ignores worksheet protection. Removing hidden rows/columns deletes them and shifts cells; formulas that pointed to a removed hidden sheet return `#REF!`.
- A new workbook stores creation/modification dates, so `Inspect` reports `DocumentHistory` even for a blank workbook.
- `EncryptionOptions` exists in both `DevExpress.Docs.Office` (file encryption) and `DevExpress.Docs.Pdf` (PDF export). Do not import both namespaces without an alias.
- No API reads or writes cell comments; `Inspect`/`Sanitize` detect and remove comments that come from loaded files.
