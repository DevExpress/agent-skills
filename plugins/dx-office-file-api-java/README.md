# AI Agent Skills for DevExpress Office & PDF File API for Java

This plugin contains AI agent skills for the [DevExpress Office & PDF File API for Java](https://docs.devexpress.com/OfficeFileApiJava/) (CTP; Java libraries that generate, edit, merge, sign, and convert PDF documents, PowerPoint presentations, and Excel workbooks, and generate barcodes, without Adobe software or Microsoft Office).

---

## Prerequisites

- Java 17+ application built with Maven or Gradle
- DevExpress v26.2.3+ Maven artifacts from Maven Central (`com.devexpress:devexpress-docs-pdf`, `com.devexpress:devexpress-docs-presentation`, `com.devexpress:devexpress-docs-spreadsheet`, `com.devexpress:devexpress-docs-barcode`) and the platform native libraries (Skija, LWJGL, LWJGL HarfBuzz; LWJGL OpenGL for presentations)
- A free CTP registration: the Office & PDF File API for Java is a Community Technology Preview, free for registered DevExpress.com users ([register](https://www.devexpress.com/products/java/office-pdf-file-api/)). The offer covers only the builds listed on the registration page; a commercial license will be available after the official release ([Licensing](https://docs.devexpress.com/OfficeFileApiJava/405691))

---

## Included AI Agent Skills

| Skill | Capabilities | Docs |
| --- | --- | --- |
| [devexpress-office-file-api-pdf-java](skills/devexpress-office-file-api-pdf-java/) | PDF Document API for Java (`com.devexpress.docs.pdf`, CTP): content, pages and merging, forms, search and redaction, annotations, bookmarks, encryption, digital signatures, PDF/A and PDF/UA, optimization, export to images, ZUGFeRD, text recognition (OCR, `devexpress-docs-ocr`) | [Get Started](https://docs.devexpress.com/OfficeFileApiJava/405993/pdf-document-api/get-started) |
| [devexpress-office-file-api-presentation-java](skills/devexpress-office-file-api-presentation-java/) | Presentation API for Java (`com.devexpress.docs.presentation`, CTP): slides, masters and layouts, shapes, text, tables, charts, themes, speaker notes, merge and split, text search and replace, export to PDF and images, encryption and sanitization | [Get Started](https://docs.devexpress.com/OfficeFileApiJava/405861/presentation-api/get-started-create-presentation) |
| [devexpress-office-file-api-spreadsheet-java](skills/devexpress-office-file-api-spreadsheet-java/) | Spreadsheet Document API for Java (`com.devexpress.docs.spreadsheet`, CTP): workbooks and worksheets, cell values, formulas and calculation, formatting, styles and themes, tables, filtering and sorting, charts, pictures and shapes, CSV import and export, merge and extract, export to PDF, encryption, protection, safe loading and sanitization | [Get Started](https://docs.devexpress.com/OfficeFileApiJava/406309/spreadsheet-document-api/get-started) |
| [devexpress-office-file-api-barcode-java](skills/devexpress-office-file-api-barcode-java/) | Barcode Generation API for Java (`com.devexpress.docs.barcode`, CTP): QR Code, Data Matrix, PDF417, Aztec, Code 128, EAN/UPC, GS1-128, GS1 Data Matrix, SSCC, EPC payment QR codes, QR logos and frames, print sizing, export to PNG, SVG, PDF, and TIFF, barcodes in PDF documents and presentations | [Get Started](https://docs.devexpress.com/OfficeFileApiJava/405783/barcode-generation-api/getting-started) |

---

## Skill Folder Content

Each skill is self-contained and follows the same structure:

```
devexpress-office-file-api-pdf-java/
├── SKILL.md      -- YAML frontmatter (activators, prerequisites), navigation guide
├── examples/     -- complete runnable Java programs
└── references/   -- scenario-focused deep dives
```

---

For agent-specific and IDE-specific setup instructions, see the [repository README](../../README.md).
