# Protect and Encrypt PDF Documents

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Encrypt a PDF with an owner password and an optional user (open) password
- Allow or block printing, editing, copying, and form filling
- Open an encrypted PDF, check its permissions, or remove encryption

## Encrypt with Permissions

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class ProtectReport {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            // Owner password first; an empty user password lets anyone open the file
            EncryptionOptions options = new EncryptionOptions("Owner#2026", "");
            options.setAlgorithm(EncryptionAlgorithm.AES_256);
            options.setPrintPermissions(DocumentPrintPermissions.NOT_ALLOWED);
            options.setModificationPermissions(DocumentModificationPermissions.NOT_ALLOWED);
            options.setDataExtractionPermissions(DocumentDataExtractionPermissions.NOT_ALLOWED);
            options.setInteractivityPermissions(DocumentInteractivityPermissions.NOT_ALLOWED);
            document.encrypt(options);

            try (OutputStream output = Files.newOutputStream(Path.of("protected.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

**All permissions default to `ALLOWED`.** `new EncryptionOptions(owner, user)` alone only adds passwords; set every permission you want to block.

| Setter | Values |
|---|---|
| `EncryptionOptions(ownerPassword, userPassword)` | User password `""`: the file opens without a password, the restrictions apply |
| `setAlgorithm` | `EncryptionAlgorithm.AES_128`, `AES_256` |
| `setPrintPermissions` | `DocumentPrintPermissions.NOT_ALLOWED`, `LOW_QUALITY`, `ALLOWED` |
| `setModificationPermissions` | `DocumentModificationPermissions.NOT_ALLOWED`, `DOCUMENT_ASSEMBLING`, `ALLOWED` |
| `setDataExtractionPermissions` | `DocumentDataExtractionPermissions.NOT_ALLOWED`, `ACCESSIBILITY`, `ALLOWED` |
| `setInteractivityPermissions` | `DocumentInteractivityPermissions.NOT_ALLOWED`, `FORM_FILL_AND_SIGN`, `ALLOWED` |

If the owner and user passwords are equal, the user who opens the file gets full rights.

## Open an Encrypted PDF and Check Permissions

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.pdf.PdfIncorrectPasswordException;

import java.io.*;
import java.nio.file.*;

public class CheckPermissions {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("protected.pdf"));
             PdfDocument document = new PdfDocument(input, "")) {
            System.out.println("Access mode: " + document.getAccessMode());          // Owner or User
            System.out.println("Print: " + document.getPrintPermissions());
            System.out.println("Modify: " + document.getModificationPermissions());
            System.out.println("Copy: " + document.getDataExtractionPermissions());
            System.out.println("Forms: " + document.getInteractivityPermissions());
        } catch (PdfIncorrectPasswordException e) {
            System.out.println("Wrong password: " + e.getMessage());
        }
    }
}
```

`new PdfDocument(input)` without a password throws `PdfIncorrectPasswordException` if the file has a user password. With the user password the document opens in `USER` mode; with the owner password in `OWNER` mode. If the user password is empty, the file always opens in `USER` mode, whatever password you pass, so `getAccessMode()` cannot confirm the owner password.

The restrictions are enforced by PDF viewers. Code that opens the file with this API can still call `removeEncryption()` in `USER` mode; do not rely on permissions to protect content from programs, and set a user password when the content itself is confidential.

## Remove Encryption

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class RemoveEncryption {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("protected.pdf"));
             PdfDocument document = new PdfDocument(input, "Owner#2026")) {
            document.removeEncryption();
            try (OutputStream output = Files.newOutputStream(Path.of("unprotected.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

## Notes

- `save` keeps the encryption of a loaded file. Call `removeEncryption()` or `encrypt(...)` with new options to change it.
- Encrypt after all other changes (content, forms, signatures) in the same session; the settings apply on `save`.
- To lock form answers, encryption with `setModificationPermissions(NOT_ALLOWED)` and `setInteractivityPermissions(NOT_ALLOWED)` is one option; flattening is another ([form-fields.md](form-fields.md#lock-a-filled-form)).
