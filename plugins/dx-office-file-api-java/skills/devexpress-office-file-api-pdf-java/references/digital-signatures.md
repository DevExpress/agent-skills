# Digital Signatures

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Sign a PDF with a PKCS#12 (`.pfx`/`.p12`) certificate, in a new or an existing signature field
- Certify a document (allow no changes, form filling, or annotations)
- Lock form fields with a signature, add a timestamp, choose a PAdES profile
- List signatures in a document or verify them
- Save a signed document without breaking its signatures, or save content changes to it (`SaveMode`)

## Sign a New Signature Field

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.nio.file.*;

public class SignContract {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input);
             InputStream certificate = Files.newInputStream(Path.of("YOUR_CERTIFICATE.pfx"))) {
            SignatureField field = new SignatureField("Signature1");
            document.getFields().add(field);
            document.getPages().get(0).getAnnotations().add(
                    new SignatureWidgetAnnotation(field, new RectangleF(50, 80, 200, 60)));

            SignatureOptions options = new SignatureOptions();
            options.setCertificate(certificate, "YOUR_CERTIFICATE_PASSWORD");
            options.setHashAlgorithm(HashAlgorithm.SHA_256);
            options.setSignerName("Jane Cooper");
            options.setReason("I approve this contract");
            options.setLocation("Berlin");
            options.setContactInfo("jane.cooper@example.com");
            options.setCertificationLevel(CertificationLevel.NO_CHANGES_ALLOWED);   // certification signature

            document.addSignature(field, options);       // the signature is created when you save

            try (OutputStream output = Files.newOutputStream(Path.of("signed.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

- `addSignature` only registers the signature; `save` computes it. Save once, after all other changes.
- Without `setCertificationLevel`, the signature is an approval signature (`NO_CERTIFICATION`).
- `setCertificate` also accepts a `java.security.KeyStore` with an alias and password: `options.setCertificate(keyStore, "alias", password)`.
- To sign a document that already has signatures, keep the default `SaveMode.AUTO` ([Save Signed Documents](#save-signed-documents)).

| `CertificationLevel` | Changes allowed after signing |
|---|---|
| `NO_CERTIFICATION` | Approval signature (default) |
| `NO_CHANGES_ALLOWED` | None |
| `FILL_FORMS` | Form filling and signing |
| `FILL_FORMS_AND_ANNOTATE` | Form filling, signing, and annotations |

## Save Signed Documents

`SaveOptions.setSaveMode(SaveMode)` decides how `save` writes a document you loaded: `document.save(output, saveOptions)`.

| `SaveMode` | Result |
|---|---|
| `AUTO` (default) | For a loaded document that is signed, or that you sign now, `save` appends an incremental update: the original bytes stay unchanged, so existing signatures stay valid. The update holds only form field values and definitions, annotations (including widgets), and new signatures. **Page content changes (`applyRedaction`, `removeText`, new text, `optimize`, `compressImages`), new pages, and metadata changes are silently dropped.** Other documents are written anew, as with `REWRITE`. |
| `REWRITE` | Writes the whole file anew with every change. **Signatures from the loaded document are removed**; their fields stay as unsigned fields. |

- To add a signature, annotations, or form values to a signed document, keep `AUTO`.
- To change the content of a signed document, save with `REWRITE`, then load the result and sign it again if it must stay signed.
- If the cross-reference table of the source file is corrupted, `AUTO` cannot write an update and `save` throws `InvalidOperationException`: save with `REWRITE`.

## Sign an Existing Field

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class SignExistingField {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("form.pdf"));
             PdfDocument document = new PdfDocument(input);
             InputStream certificate = Files.newInputStream(Path.of("YOUR_CERTIFICATE.pfx"))) {
            if (document.getFields().findByName("Signature1") instanceof SignatureField field && !field.getIsSigned()) {
                SignatureOptions options = new SignatureOptions();
                options.setCertificate(certificate, "YOUR_CERTIFICATE_PASSWORD");
                options.setReason("Approved");
                document.addSignature(field, options);
                try (OutputStream output = Files.newOutputStream(Path.of("form-signed.pdf"))) {
                    document.save(output);
                }
            }
        }
    }
}
```

## Lock Fields

`signatureField.setLock(...)` makes fields read-only once the field is signed:

```java
signatureField.setLock(FieldLockInfo.createAll());                         // all fields
signatureField.setLock(FieldLockInfo.createInclude(List.of("Amount", "Date")));
signatureField.setLock(FieldLockInfo.createExclude(List.of("Comments")));
```

## Timestamp and PAdES Profile

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.office.digitalsignatures.HashAlgorithmType;
import com.devexpress.office.tsp.TsaClient;
import com.devexpress.system.drawing.RectangleF;

import java.io.*;
import java.net.URI;
import java.net.http.HttpClient;
import java.nio.file.*;

public class SignWithTimestamp {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("input.pdf"));
             PdfDocument document = new PdfDocument(input);
             InputStream certificate = Files.newInputStream(Path.of("YOUR_CERTIFICATE.pfx"))) {
            SignatureField field = new SignatureField("Signature1");
            document.getFields().add(field);
            document.getPages().get(0).getAnnotations().add(
                    new SignatureWidgetAnnotation(field, new RectangleF(50, 80, 200, 60)));

            SignatureOptions options = new SignatureOptions();
            options.setCertificate(certificate, "YOUR_CERTIFICATE_PASSWORD");

            HttpClient http = HttpClient.newHttpClient();   // AutoCloseable only on Java 21+
            TsaClient tsa = new TsaClient(URI.create("https://freetsa.org/tsr"), HashAlgorithmType.SHA_256, http);
            Pkcs7DocumentSigner signer = new Pkcs7DocumentSigner(options, tsa);
            signer.setProfile(SignatureProfile.P_AD_ES_BES);
            document.addSignature(field, signer);

            try (OutputStream output = Files.newOutputStream(Path.of("signed-timestamp.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

The timestamp needs network access to the time stamp authority at save time.

## Signature Appearance

Add text or images to the widget before you sign:

```java
SignatureWidgetAnnotation widget = new SignatureWidgetAnnotation(field, new RectangleF(50, 80, 200, 60));
widget.addTextFragment("Signed by Jane Cooper", 5, 30);
widget.setOutlineColor(PdfColor.getBlack());
```

## List Signatures

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class ListSignatures {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("signed.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            for (SignatureInfo signature : document.getSignatures()) {
                System.out.println(signature.getField().getName() + ": " + signature.getSignerName()
                        + ", reason " + signature.getReason() + ", at " + signature.getSigningTime());
                if (signature instanceof AuthoringSignatureInfo authoring)
                    System.out.println("  certification, allowed changes: " + authoring.getPermission());
            }
        }
    }
}
```

`SignatureInfo` subclasses: `AuthoringSignatureInfo` (certification), `ApprovalSignatureInfo` (approval; `getFieldLock()`), `TimestampSignatureInfo`, `UsageRightsSignatureInfo`.

## Validate Signatures

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class ValidateSignature {
    public static void main(String[] args) throws Exception {
        try (InputStream input = Files.newInputStream(Path.of("signed.pdf"))) {
            PdfSignatureValidator validator = new PdfSignatureValidator(input);
            Pkcs7Signature signature = validator.getPkcs7Signature("Signature1");
            System.out.println("Verified: " + signature.getIsSignatureVerified());
            System.out.println("Signer: " + signature.getSignatureCertificate().getSubjectX500Principal().getName());
        }
    }
}
```

`getIsSignatureVerified()` checks that the signed bytes are unchanged and the signature matches the certificate. It does not check that the certificate is trusted; check the chain (`getSignatureCertificateChain()`) against your trust store.
