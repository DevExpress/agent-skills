# Digital Signatures

## When you need to:
- Sign a PDF with an X.509 certificate (PKCS#7 or PAdES)
- Certify a document (author signature) and restrict later changes
- Lock form fields when a signature is applied
- Add a trusted timestamp from a TSA server
- Customize the visible signature box
- Save a signed document without breaking its signatures (incremental update)
- Verify signatures, timestamps, certificate revocation (CRL/OCSP), and LTV data

## How Signing Works

1. Get a `SignatureField` (load a document that has one, or create the field and its `SignatureWidgetAnnotation` — see [form-fields.md](form-fields.md#signature-field)).
2. Call `pdfDocument.AddSignature(field, ...)` with `SignatureOptions` or a `Pkcs7DocumentSigner`.
3. Call `Save`. The signature is computed during `Save`: `field.IsSigned` stays `false` until the document is saved and reloaded.

Signing types are in `DevExpress.Docs.Pdf`; the certificate is a standard `System.Security.Cryptography.X509Certificates.X509Certificate2` with a private key.

## Sign a Document

```csharp
using DevExpress.Docs.Pdf;
using System.IO;
using System.Security.Cryptography.X509Certificates;

X509Certificate2 certificate = X509CertificateLoader.LoadPkcs12FromFile("YOUR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD");

using (FileStream input = File.OpenRead("Contract.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    SignatureField field = (SignatureField)pdfDocument.Fields.FindByName("Signature1");

    pdfDocument.AddSignature(field, new SignatureOptions {
        Certificate = certificate,
        SignerName = "Jane Cooper",
        Reason = "Approved",
        Location = "Berlin",
        ContactInfo = "jane.cooper@example.com",
        HashAlgorithm = HashAlgorithm.SHA256       // SHA256 (default), SHA384, SHA512
    });

    using (FileStream output = File.Create("Contract_signed.pdf"))
        pdfDocument.Save(output);
}
```

On .NET Framework, load the certificate with `new X509Certificate2("YOUR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD")` (`X509CertificateLoader` is .NET 9+).

To sign a new document, create the field and widget first, then call `AddSignature` before the first `Save`:

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Drawing.Printing;
using System.Drawing;
using System.IO;
using System.Security.Cryptography.X509Certificates;

X509Certificate2 certificate = X509CertificateLoader.LoadPkcs12FromFile("YOUR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD");

using (PdfDocument pdfDocument = new PdfDocument()) {
    Page page = pdfDocument.Pages.Add(DXPaperKind.A4);
    page.AddTextFragment("Invoice #1024", 50, 770);

    SignatureField field = new SignatureField("Signature");
    pdfDocument.Fields.Add(field);
    SignatureWidgetAnnotation widget = new SignatureWidgetAnnotation(field, new RectangleF(50, 100, 220, 60));
    widget.AddTextFragment("Digitally signed by Jane Cooper", 5, 25);
    page.Annotations.Add(widget);

    pdfDocument.AddSignature(field, new SignatureOptions { Certificate = certificate, SignerName = "Jane Cooper" });

    using (FileStream output = File.Create("Invoice_signed.pdf"))
        pdfDocument.Save(output);
}
```

You can call `AddSignature` for several fields before one `Save`; each field gets its own valid signature.

### Signature Appearance

The visible signature box is the field's `SignatureWidgetAnnotation`. Add text and images with `AddTextFragment(string, float, float)`, `AddImageFragment(DXImage, float, float)`, or `AddFragment(PageFragment)` (coordinates are relative to the widget's bottom-left corner). Configure the widget before `Save`.

```csharp
SignatureWidgetAnnotation widget = pdfDocument.Pages[0].Annotations
    .OfType<SignatureWidgetAnnotation>()
    .First(w => w.FormField == field);
widget.AddImageFragment(DXImage.FromStream(File.OpenRead("handwritten.png")), 5, 5);
widget.AddTextFragment("Jane Cooper", 90, 30);
```

## Certify a Document and Lock Fields

The first signature in a document can certify it. `SignatureOptions.CertificationLevel` sets which changes keep the certification valid:

| `CertificationLevel` | Allowed later changes |
|---|---|
| `NoCertification` (default) | Ordinary (approval) signature, no certification |
| `NoChangesAllowed` | None |
| `FillForms` | Form filling and signing |
| `FillFormsAndAnnotate` | Form filling, signing, and annotations |

For an approval signature, set `SignatureField.Permission` (`SignaturePermission.NoChanges`, `FormFillingAndSigning`, `AnnotationsAndFormFilling`) and `SignatureField.Lock` before signing. `Lock` lists the fields that PDF viewers make read-only once this signature is applied: `FieldLockInfo.CreateAll()`, `FieldLockInfo.CreateInclude(names)`, or `FieldLockInfo.CreateExclude(names)`. It is stored with the signature and does not change `FormField.ReadOnly` in the document model.

```csharp
using DevExpress.Docs.Pdf;
using System.IO;
using System.Security.Cryptography.X509Certificates;

X509Certificate2 author = X509CertificateLoader.LoadPkcs12FromFile("YOUR_AUTHOR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD");
X509Certificate2 approver = X509CertificateLoader.LoadPkcs12FromFile("YOUR_APPROVER_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD");

// 1. The author certifies the form: recipients may fill fields and sign
using (FileStream input = File.OpenRead("Form.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    SignatureField authorField = (SignatureField)pdfDocument.Fields.FindByName("AuthorSignature");
    pdfDocument.AddSignature(authorField, new SignatureOptions {
        Certificate = author,
        SignerName = "ACME Legal",
        CertificationLevel = CertificationLevel.FillForms
    });
    using (FileStream output = File.Create("Form_certified.pdf"))
        pdfDocument.Save(output);
}

// 2. The approver fills a field, then signs and locks it
using (FileStream input = File.OpenRead("Form_certified.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    ((TextBoxField)pdfDocument.Fields.FindByName("ApprovedBy")).Value = "John Smith";

    SignatureField approverField = (SignatureField)pdfDocument.Fields.FindByName("ApproverSignature");
    approverField.Lock = FieldLockInfo.CreateInclude(new[] { "ApprovedBy" });
    approverField.Permission = SignaturePermission.NoChanges;
    pdfDocument.AddSignature(approverField, new SignatureOptions { Certificate = approver, SignerName = "John Smith" });

    using (FileStream output = File.Create("Form_approved.pdf"))
        pdfDocument.Save(output);
}
```

## PAdES Signatures and Timestamps

Use `Pkcs7DocumentSigner` when you need a PAdES signature profile or a timestamp. Pass it to `AddSignature(SignatureField, DocumentSigner)`.

| Member | Description |
|---|---|
| `new Pkcs7DocumentSigner(SignatureOptions)` | Signer with the given certificate and signer details |
| `new Pkcs7DocumentSigner(SignatureOptions, ITsaClient)` | Also embeds a timestamp from a TSA server |
| `Profile` | `SignatureProfile.Pdf` (default) or `SignatureProfile.PAdES_BES` |

`TsaClient` (namespace `DevExpress.Office.Tsp`) requests the timestamp. Its constructors take the TSA URL and a `DevExpress.Office.DigitalSignatures.HashAlgorithmType`, and optionally a user name/password and an `HttpClient`.

```csharp
using DevExpress.Docs.Pdf;
using DevExpress.Office.DigitalSignatures;
using DevExpress.Office.Tsp;
using System;
using System.IO;
using System.Security.Cryptography.X509Certificates;

X509Certificate2 certificate = X509CertificateLoader.LoadPkcs12FromFile("YOUR_CERTIFICATE.pfx", "YOUR_CERTIFICATE_PASSWORD");
ITsaClient tsaClient = new TsaClient(new Uri("https://freetsa.org/tsr"), HashAlgorithmType.SHA256);

using (FileStream input = File.OpenRead("Contract.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    SignatureField field = (SignatureField)pdfDocument.Fields.FindByName("Signature1");
    var options = new SignatureOptions { Certificate = certificate, SignerName = "Jane Cooper", Reason = "Approved" };
    var signer = new Pkcs7DocumentSigner(options, tsaClient) { Profile = SignatureProfile.PAdES_BES };

    pdfDocument.AddSignature(field, signer);
    using (FileStream output = File.Create("Contract_pades.pdf"))
        pdfDocument.Save(output);
}
```

## Save Without Breaking Signatures

`SaveOptions.SaveMode` controls how `Save` writes a loaded document:

| `SaveMode` | Behavior |
|---|---|
| `Auto` (default) | If the document was loaded from a stream and contains signatures, saves changes as an incremental update that keeps the signed bytes intact. Otherwise, rewrites the document |
| `Rewrite` | Rewrites the whole document, then applies pending signatures. Existing signatures are lost: their fields are no longer signed |

Keep the default when you fill fields or add a second signature to a signed document. An incremental update does not authorize an edit: changes must still be allowed by the certification level, signature permissions, and field locks, or PDF viewers report the certification as broken. Use `Rewrite` only when you intentionally discard signatures (for example, to produce a smaller unsigned copy).

```csharp
using (FileStream input = File.OpenRead("Contract_signed.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    ((TextBoxField)pdfDocument.Fields.FindByName("Comment")).Value = "Received";
    using (FileStream output = File.Create("Contract_updated.pdf"))
        pdfDocument.Save(output, new SaveOptions { SaveMode = SaveMode.Auto });   // existing signatures are kept
}
```

Conversions that rewrite content, such as `ConvertToPdfA`, invalidate signatures; the result reports `ComplianceRule.SignaturesInvalidated` (see [pdfa-pdfua.md](pdfa-pdfua.md)).

## Read Signature Information

`PdfDocument.GetSignatures()` lists the signatures in a loaded document (an empty list if there are none). `TryGetSignatures(out IReadOnlyList<SignatureInfo>)` returns `false` when the document has no signatures. Each item derives from `SignatureInfo` (`Field`, `SignerName`, `Reason`, `ContactInfo`, `SigningTime`):

| Type | Meaning | Extra members |
|---|---|---|
| `AuthoringSignatureInfo` | Certification (author) signature | `Permission`, `FieldLock` |
| `ApprovalSignatureInfo` | Ordinary signature | `Permission` (nullable), `FieldLock` |
| `TimestampSignatureInfo` | Document timestamp | — |
| `UsageRightsSignatureInfo` | Usage-rights signature | — |

```csharp
using DevExpress.Docs.Pdf;
using System;
using System.IO;

using (FileStream input = File.OpenRead("Form_approved.pdf"))
using (PdfDocument pdfDocument = new PdfDocument(input)) {
    foreach (SignatureInfo info in pdfDocument.GetSignatures()) {
        Console.WriteLine($"{info.Field.Name}: {info.SignerName}, {info.Reason}, {info.SigningTime}");
        if (info is AuthoringSignatureInfo certification)
            Console.WriteLine($"  Certification, allowed changes: {certification.Permission}");
        else if (info is ApprovalSignatureInfo approval && approval.FieldLock != null)
            Console.WriteLine($"  Locks ({approval.FieldLock.Action}): {string.Join(", ", approval.FieldLock.FieldNames)}");
    }
}
```

`SignatureField.IsSigned` and `SignatureField.SignatureInfo` give the same data for one field. `GetSignatures` does not check cryptographic validity; use `PdfSignatureValidator` for that.

## Verify Signatures

`PdfSignatureValidator` reads the document stream and checks each signature:

| Member | Description |
|---|---|
| `new PdfSignatureValidator(Stream, string documentPassword = null)` | Opens the signed document |
| `GetPkcs7Signature(string fieldName)` | Returns `Pkcs7Signature`; throws `ArgumentException` if the field is not signed |
| `VerifyLtv(bool verifyEntireCertificateChain, bool tryFetchCrlOnline = false, bool tryFetchOcspOnline = false)` | Checks revocation data for all signatures; returns `LtvVerificationStatus` per signature |

`Pkcs7Signature` members: `IsSignatureVerified` (the signed bytes were not changed), `IsTimeStampVerified`, `TimeStampDate`, `IsDocumentTimeStamp`, `SignatureCertificate`, `SignatureCertificateChain`, `CrlList`, `OcspList`, and `CheckCertificateRevocation(DateTimeOffset atDateTime, bool tryFetchCrlOnline = false, bool tryFetchOcspOnline = false)`.

```csharp
using DevExpress.Docs.Pdf;
using System;
using System.IO;

using (FileStream stream = File.OpenRead("Contract_signed.pdf")) {
    var validator = new PdfSignatureValidator(stream);
    Pkcs7Signature signature = validator.GetPkcs7Signature("Signature1");

    Console.WriteLine($"Integrity OK: {signature.IsSignatureVerified}");
    Console.WriteLine($"Signer: {signature.SignatureCertificate.Subject}");
    if (signature.TimeStampDate != null)
        Console.WriteLine($"Timestamp: {signature.TimeStampDate}, valid: {signature.IsTimeStampVerified}");

    // Revocation at signing time; online lookups are off unless requested
    SignatureCertificateRevocationStatus revocation = signature.CheckCertificateRevocation(
        signature.TimeStampDate ?? DateTimeOffset.Now, tryFetchCrlOnline: true, tryFetchOcspOnline: true);
    Console.WriteLine($"CRL revoked: {revocation.IsCrlRevoked}, OCSP: {revocation.OcspRevocationStatus}");

    // Long-term validation data for every signature in the document
    foreach (LtvVerificationStatus ltv in validator.VerifyLtv(verifyEntireCertificateChain: true)) {
        foreach (var entry in ltv.CertificateRevocationStatuses)
            Console.WriteLine($"{ltv.SignatureFieldName}: {entry.Key.Subject} -> OCSP {entry.Value.OcspRevocationStatus}, CRL revoked {entry.Value.IsCrlRevoked}");
    }
}
```

`SignatureCertificateRevocationStatus`: `IsCrlRevoked`, `IsCrlFoundOnline`, `OcspRevocationStatus` (`None` — no OCSP data, `Good`, `Revoked`, `Unknown`), `IsOcspFoundOnline`. Online CRL/OCSP lookups are off unless you pass `true`.

`IsSignatureVerified` does not check that the certificate is trusted. To check trust, build an `X509Chain` for `SignatureCertificate` with your own policy.

## Important Notes

- Sign with a certificate that has a private key (`certificate.HasPrivateKey`).
- Each signing pass needs a `Save`; save to a new stream, not the stream the document was loaded from.
- Keep `SaveMode.Auto` for edits that must keep existing signatures. The earlier revision stays in the file, so content you remove, redact, or compress is still recoverable there; for permanent removal or a smaller file, save with `SaveMode.Rewrite`, which removes the signatures. PDF/A conversion invalidates signatures.
- A timestamp and online CRL/OCSP checks need network access to the TSA/CA servers.
