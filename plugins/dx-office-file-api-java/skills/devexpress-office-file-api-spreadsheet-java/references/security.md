# Security: Encryption, Protection, and Untrusted Workbooks

## When you need to:
- Encrypt a workbook with a password, open an encrypted file, or remove encryption
- Protect workbook structure, worksheets, chart sheets, cells, and formulas from edits in Excel
- Let users edit specific ranges of a protected worksheet
- Load workbooks from uploads or other untrusted sources safely (size limits, macros, external links)
- Find and remove metadata, comments, macros, and hidden content before you share a workbook

## Passwords Do Not Belong in Source Code

Every example in this file reads passwords from environment variables. Do not write a password as a string literal: the source code (and the repository that stores it) would expose it. In an application, read the password from the user, a request, or a secret store.

```java
static String requirePassword(String variable) {
    String value = System.getenv(variable);
    if (value == null || value.isBlank())
        throw new IllegalStateException("Set the " + variable + " environment variable.");
    return value;
}
```

The complete programs below contain the same helper.

## Encryption vs. Protection

| Goal | API | Effect |
|---|---|---|
| Nobody opens the file without the password | `workbook.encrypt(new EncryptionOptions(password))` | The file is encrypted when you save it |
| Users cannot add, delete, rename, hide, or move sheets in Excel | `workbook.protect(new WorkbookProtectionOptions(password))` | Hash of the password stored; file opens without a password |
| Users cannot edit locked cells or see hidden formulas in Excel | `worksheet.protect(new WorksheetProtectionOptions(password))` | Same |
| Users edit some cells of a protected sheet | `applyProtection(new ProtectionFormat(false, false))` or `getProtectedRanges().add(...)` | Same |
| Excel suggests read-only mode | `workbook.setReadOnlyRecommended(true)` | Users can decline |

Encryption and protection are independent: you can apply both. Protection is enforced by spreadsheet applications, not by this API: your code can still change protected cells and ranges. The one exception: deleting rows, columns, or cells that contain locked cells on a protected worksheet throws `InvalidOperationException` ("The affected range contains locked cells on a protected worksheet."). Call `worksheet.removeProtection()` first.

`EncryptionOptions` and `EncryptionType` are in `com.devexpress.docs.office`. The protection option classes are in `com.devexpress.docs.spreadsheet`.

## Encrypt a Workbook

```java
import com.devexpress.docs.office.EncryptionOptions;
import com.devexpress.docs.office.EncryptionType;
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class EncryptWorkbook {
    public static void main(String[] args) throws Exception {
        String password = requirePassword("WORKBOOK_PASSWORD");
        Files.createDirectories(Path.of("output"));
        try (InputStream input = Files.newInputStream(Path.of("report.xlsx"));
             Workbook workbook = new Workbook(input)) {
            workbook.encrypt(new EncryptionOptions(password, EncryptionType.STRONG));
            try (OutputStream output = Files.newOutputStream(Path.of("output", "report-encrypted.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }
    }

    static String requirePassword(String variable) {
        String value = System.getenv(variable);
        if (value == null || value.isBlank())
            throw new IllegalStateException("Set the " + variable + " environment variable.");
        return value;
    }
}
```

- `new EncryptionOptions(password)` uses `EncryptionType.STRONG` (AES, Excel 2010+). `COMPATIBLE` is for older readers. For XLS and XLT files the API applies RC4 for both types.
- The password must contain 1 to 255 characters.
- XLSX, XLSM, XLSB, XLTX, XLTM, XLS, and XLT files support encryption. CSV and TXT output is never encrypted.
- A workbook loaded with a password is saved encrypted with the same password. Call `encrypt` again to change it, or `removeEncryption()` to save without encryption (protection settings stay).

## Open an Encrypted Workbook

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;
import java.util.*;

public class OpenEncrypted {
    public static void main(String[] args) throws Exception {
        String password = requirePassword("WORKBOOK_PASSWORD");
        // Create an encrypted sample file so the program runs on its own
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {
            workbook.getWorksheets().get(0).getCells().get("A1").setValue(CellValue.fromText("Secret"));
            workbook.encrypt(new com.devexpress.docs.office.EncryptionOptions(password));
            try (OutputStream output = Files.newOutputStream(Path.of("output", "a.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }
        Files.copy(Path.of("output", "a.xlsx"), Path.of("output", "b.xlsx"), StandardCopyOption.REPLACE_EXISTING);

        LoadOptions options = new LoadOptions();
        options.setDocumentFormat(DocumentFormat.XLSX);   // required: the format of an encrypted file cannot be detected
        for (String name : List.of("a.xlsx", "b.xlsx")) {
            options.setPassword(password);                // required before EVERY load: the API clears it after each load
            try (InputStream input = Files.newInputStream(Path.of("output", name));
                 Workbook workbook = new Workbook(input, options)) {
                System.out.println(name + ": " + workbook.getWorksheets().get(0).getCells().get("A1").getValue().getTextValue());
            }
        }
    }

    static String requirePassword(String variable) {
        String value = System.getenv(variable);
        if (value == null || value.isBlank())
            throw new IllegalStateException("Set the " + variable + " environment variable.");
        return value;
    }
}
```

| Problem | Exception |
|---|---|
| No password, a wrong password, or the password was cleared by a previous load | `com.devexpress.system.JavaException` "Cannot load the document."; `getCause()` is `InvalidOperationException` ("A password is required to open this file." / "The specified password is incorrect.") |
| No `setDocumentFormat` for an encrypted XLSX, XLSM, XLSB, XLTX, or XLTM file | Same exception; the cause says "Cannot determine document format." |

## Protect the Workbook, a Worksheet, and Cells

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class ProtectSheet {
    public static void main(String[] args) throws Exception {
        String password = requirePassword("SHEET_PASSWORD");
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {
            Worksheet worksheet = workbook.getWorksheets().get(0);
            ICellCollection cells = worksheet.getCells();
            cells.get("A1").setValue(CellValue.fromText("Quantity"));
            cells.get("B1").setValue(CellValue.fromNumeric(10));
            cells.get("A2").setValue(CellValue.fromText("Total"));
            cells.get("B2").setFormula("=B1*18");
            workbook.calculate();

            // Cells are locked by default. Unlock the input cell; hide the formula of the result.
            worksheet.get("B1").applyProtection(new ProtectionFormat(false, false));   // (locked, hidden)
            cells.get("B2").getFormat().setProtection(new ProtectionFormat().withHidden(true));

            // Allow the default actions plus column and row resizing
            WorksheetProtectionOptions options = new WorksheetProtectionOptions(password);
            options.setPermissions(WorksheetProtectionPermissions.fromValue(
                    WorksheetProtectionPermissions.DEFAULT.getValue()
                            | WorksheetProtectionPermissions.FORMAT_COLUMNS.getValue()
                            | WorksheetProtectionPermissions.FORMAT_ROWS.getValue()));
            worksheet.protect(options);

            // Lock the workbook structure (sheets cannot be added, removed, or renamed in Excel)
            workbook.protect(new WorkbookProtectionOptions(password));

            System.out.println("Sheet protected: " + worksheet.getIsProtected()
                    + ", workbook mode: " + workbook.getProtectionMode());
            try (OutputStream output = Files.newOutputStream(Path.of("output", "protected.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }
    }

    static String requirePassword(String variable) {
        String value = System.getenv(variable);
        if (value == null || value.isBlank())
            throw new IllegalStateException("Set the " + variable + " environment variable.");
        return value;
    }
}
```

- Passwords for `protect` are optional: without one, users remove protection in Excel without a password. The file stores a hash (SHA-512 by default; pass a `HashAlgorithmType` to the options constructor to change it).
- `WorkbookProtectionOptions`: `setLockStructure` (default on), `setLockWindows`, `setRequirePasswordToModify(true)` (Excel asks for the modification password or opens read-only; `new WorkbookProtectionOptions(password, userName)` sets the name in the prompt).
- `WorksheetProtectionPermissions` flags: `DEFAULT` (select locked and unlocked cells), `FORMAT_CELLS`, `FORMAT_COLUMNS`, `FORMAT_ROWS`, `INSERT_COLUMNS`, `INSERT_ROWS`, `INSERT_HYPERLINKS`, `DELETE_COLUMNS`, `DELETE_ROWS`, `SORT`, `AUTO_FILTERS`, `PIVOT_TABLES`, `OBJECTS`, `SCENARIOS`, `SELECT_LOCKED_CELLS`, `SELECT_UNLOCKED_CELLS`, `NONE`. Combine `getValue()` results with `|` and pass them to `fromValue`.
- Drawing objects: `shape.setLock(false)` / `setLockText(false)`, or the `OBJECTS` permission, let users change shapes, pictures, and charts on a protected sheet.
- Chart sheets: `chartSheet.protect(new ChartSheetProtectionOptions(password))` with `setLockContent` / `setLockObjects`. Setting both to `false` removes protection.
- Read settings after loading: `workbook.getProtectionMode()`, `sheet.getIsProtected()`, `worksheet.getProtectionPermissions()`. These return flag combinations: test with `(mode.getValue() & WorkbookProtectionMode.LOCK_STRUCTURE.getValue()) != 0`.
- `workbook.removeProtection()` and `sheet.removeProtection()` need no password. Removing workbook protection does not remove sheet protection.

## Editable Ranges in a Protected Worksheet

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class ProtectedRanges {
    public static void main(String[] args) throws Exception {
        String sheetPassword = requirePassword("SHEET_PASSWORD");
        String rangePassword = requirePassword("WORKBOOK_PASSWORD");
        Files.createDirectories(Path.of("output"));
        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input)) {
            Worksheet sales = workbook.getWorksheets().get("Sales");
            if (sales == null)
                throw new IllegalStateException("The workbook has no 'Sales' worksheet.");

            // Users edit Units after they enter the range password; Price stays locked.
            sales.getProtectedRanges().add("Units", sales.get("C2:C21"), rangePassword);
            sales.protect(new WorksheetProtectionOptions(sheetPassword));

            ProtectedRange units = sales.getProtectedRanges().get("Units");
            System.out.println(units.getName() + " has password: " + units.getHasPassword());
            try (OutputStream output = Files.newOutputStream(Path.of("output", "sales-protected.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }
    }

    static String requirePassword(String variable) {
        String value = System.getenv(variable);
        if (value == null || value.isBlank())
            throw new IllegalStateException("Set the " + variable + " environment variable.");
        return value;
    }
}
```

- `add(name, range)` adds a range that users edit without a password. Ranges take effect only when the worksheet is protected.
- `ProtectedRange` is immutable: `set(index, range.withName(...) / withRange(...) / withPassword(...) / withSecurityDescriptor(...))`. `withPassword(null)` removes the range password.
- `get(name)`, `contains(name)`, `indexOf(name)`, `remove(name)`, `removeAt(index)`, `clear()`.
- Windows account permissions (Excel "Permissions" dialog): build the descriptor with `new SecurityDescriptorStringBuilder().allow(sid).deny(sid).toString()`. The API stores it and does not check the accounts.
- The API does not check range passwords: code edits any cell.

## Load Untrusted Workbooks Safely

Treat uploaded files and files from other systems as untrusted input. A workbook can be built to exhaust memory or CPU (millions of cells, deep XML) and can contain macros, ActiveX controls, OLE objects, links to other workbooks, and data connections. **All `WorkbookSecurityLoadingOptions` flags are `false` by default, and no limit applies by default**: set them explicitly.

```java
import com.devexpress.docs.SecurityLoadingLimitExceededException;
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class LoadUntrusted {
    public static void main(String[] args) throws Exception {
        WorkbookSecurityLoadingLimits limits = new WorkbookSecurityLoadingLimits();
        limits.setMaxFileSize(20L * 1024 * 1024);         // bytes
        limits.setMaxWorksheetCount(50);
        limits.setMaxSheetCellCount(2_000_000L);
        limits.setMaxChartCount(100);

        WorkbookSecurityLoadingOptions remove = new WorkbookSecurityLoadingOptions();
        remove.setRemoveMacros(true);
        remove.setRemoveActiveXContent(true);
        remove.setRemoveOleObjects(true);
        remove.setRemoveExternalWorkbooks(true);     // links to other workbooks
        remove.setRemoveExternalConnections(true);   // data connections
        remove.setRemoveRestrictedFormulas(true);    // formulas the API restricts for untrusted files

        LoadOptions options = new LoadOptions();
        options.setSecurityLoadingLimits(limits);
        options.setSecurityLoadingOptions(remove);

        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input, options)) {
            System.out.println("Loaded sheets: " + workbook.getSheets().getCount());
        } catch (SecurityLoadingLimitExceededException e) {
            System.out.println("Rejected: " + e.getMessage());
        }
    }
}
```

| `WorkbookSecurityLoadingLimits` | Applies to |
|---|---|
| `setMaxFileSize(Long)` | File size in bytes |
| `setMaxXmlElementDepth(Integer)`, `setMaxXmlElementCount(Long)` | XML nesting and size |
| `setMaxWorksheetCount(Integer)`, `setMaxChartCount(Integer)` | Whole workbook |
| `setMaxSheetCellCount(Long)`, `setMaxSheetRowCount(Integer)`, `setMaxSheetColumnCount(Integer)` | Each worksheet |

`null` (the default) means no limit. When a file exceeds a limit, the constructor throws `com.devexpress.docs.SecurityLoadingLimitExceededException`.

`WorkbookSecurityLoadingOptions` also has `setRemoveCustomXMLParts`, `setRemoveExternalImages`, `setRemovePivotCaches`, and `setRestrictedHyperlinkRemovalMode(RestrictedHyperlinkRemovalMode)` (`com.devexpress.docs.office`).

Other rules for untrusted input:
- Remove external workbooks. The API never reads linked files (references to other workbooks calculate to `#REF!`), but Excel can: set `CalculationOptions.setUpdateLinksMode(UpdateLinksMode.NEVER)` (the default is `DISPLAY_WARNING`) in output built from untrusted input, so Excel users who open it are not asked to update links ([formulas.md](formulas.md)).
- CSV files: formulas are not imported by default (`CsvLoadOptions.getImportFormulas()` is `false`). Keep it that way for untrusted CSV ([workbooks.md](workbooks.md)).
- Write the output to a new file in a folder you control. Do not build output paths from names inside the file.

### Log or Allow Violations

To log violations, or to continue a load that exceeds a limit, implement `com.devexpress.docs.office.ISecurityLoadingHandler` and pass it to `LoadOptions.setSecurityLoadingHandler`:

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class LogViolations {
    public static void main(String[] args) throws Exception {
        WorkbookSecurityLoadingLimits limits = new WorkbookSecurityLoadingLimits();
        limits.setMaxWorksheetCount(1);
        WorkbookSecurityLoadingOptions remove = new WorkbookSecurityLoadingOptions();
        remove.setRemoveMacros(true);

        LoadOptions options = new LoadOptions();
        options.setSecurityLoadingLimits(limits);
        options.setSecurityLoadingOptions(remove);
        options.setSecurityLoadingHandler(new ISecurityLoadingHandler() {
            public SecurityLimitAction handleLimitExceeded(SecurityLimitExceededParams parameters) {
                System.out.println("Limit exceeded: " + parameters.getPropertyName());
                return SecurityLimitAction.CONTINUE;      // THROW stops the load
            }
            public SecurityViolationAction handleOptionsViolation(SecurityOptionsViolationParams parameters) {
                System.out.println("Removed: " + parameters.getPropertyName());
                return SecurityViolationAction.REMOVE;    // KEEP keeps the content
            }
        });

        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input, options)) {
            System.out.println("Loaded sheets: " + workbook.getSheets().getCount());
        }
    }
}
```

`handleLimitExceeded` is called once per exceeded workbook limit, and once per worksheet for worksheet limits. `getPropertyName()` returns the limit or option name (`MaxWorksheetCount`, `RemoveMacros`).

## Inspect and Sanitize Before Sharing

`inspect()` reports content that can leak data; `sanitize()` removes it. Neither checks worksheet protection.

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class CleanBeforeSharing {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (InputStream input = Files.newInputStream(Path.of("report.xlsx"));
             Workbook workbook = new Workbook(input)) {
            WorkbookInspectResult found = workbook.inspect();
            for (WorkbookContentType type : found.getContentTypes())
                System.out.println("Found: " + type);

            // Remove only what was found; sanitize() without options uses the defaults listed below
            for (WorkbookSanitizeResult result : workbook.sanitize(found.createSanitizeOptions()))
                System.out.println(result.getType() + ": " + result.getAction());

            try (OutputStream output = Files.newOutputStream(Path.of("output", "report-clean.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }
    }
}
```

- `sanitize()` without options removes document properties and custom XML parts, comments and threaded comments, macros, ActiveX controls, OLE objects, hidden sheets, rows, and columns, and invisible cell text (text in the fill color).
- `WorkbookSanitizeOptions` selects what to remove: `setMetadata(MetadataRemovalScope)`, `setRemoveComments`, `setRemoveThreadedComments`, `setRemoveCustomXmlParts`, `setRemoveMacros`, `setRemoveActiveXContent`, `setRemoveOleObjects`, `setHiddenSheets` / `setHiddenRows` / `setHiddenColumns(HiddenContentSanitizeMode)`, `setInvisibleCellText(InvisibleContentSanitizeMode)`. The modes can make hidden content visible instead of removing it.
- Removing hidden rows or columns shifts the remaining cells. Formulas that refer to a removed sheet return `#REF!`.
- `inspect(WorkbookInspectOptions.fromValue(WorkbookInspectOptions._ALL_METADATA | WorkbookInspectOptions._ALL_HIDDEN_CONTENT))` limits the check. A new workbook reports `DOCUMENT_HISTORY` (creation and modification dates).
- To share only some sheets, `extract` them into a new workbook ([workbooks.md](workbooks.md)): `WorkbookExtractionOptions` can replace references to other sheets with values.

## PDF Output

To password-protect an exported PDF, pass encryption options to `PdfExportOptions` ([export-pdf.md](export-pdf.md)). Read that password from the environment too.
