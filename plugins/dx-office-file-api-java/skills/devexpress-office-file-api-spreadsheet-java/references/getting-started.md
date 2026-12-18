# Getting Started with the Spreadsheet Document API for Java

## When you need to:
- Add the library to a Maven or Gradle project, including the native libraries for each platform
- Create a workbook, fill cells and formulas, calculate, save as XLSX, and export to PDF
- Load a workbook from a file, stream, channel, or byte array
- Understand the document model and indexing
- Run the application on Linux or in Docker, or supply fonts the server does not have

## System Requirements

- Java 17 or later (DevExpress 26.2.3 and later; 26.2.1 and 26.2.2 are compiled for Java 21 and need Java 21)
- Maven 3.9+ or Gradle 8+
- Windows x64, Linux x64, or macOS arm64
- A free CTP registration on DevExpress.com (the Office & PDF File API for Java is a Community Technology Preview)

In an existing project, keep its DevExpress version and JDK. For a new project, use Java 17 or later and DevExpress `26.2.3` or later.

## Maven

`devexpress-docs-spreadsheet` brings the DevExpress and managed third-party dependencies. The native libraries for fonts, drawing, and text shaping are platform-specific and must be added explicitly.

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>spreadsheet-app</artifactId>
    <version>1.0</version>

    <properties>
        <maven.compiler.release>17</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <devexpress.version>26.2.3</devexpress.version>
        <skija.version>0.145.0</skija.version>
        <lwjgl.version>3.4.3</lwjgl.version>
    </properties>

    <dependencies>
        <dependency>
            <groupId>com.devexpress</groupId>
            <artifactId>devexpress-docs-spreadsheet</artifactId>
            <version>${devexpress.version}</version>
        </dependency>
        <dependency>
            <groupId>io.github.humbleui</groupId>
            <artifactId>skija-windows-x64</artifactId>
            <version>${skija.version}</version>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.lwjgl</groupId>
            <artifactId>lwjgl</artifactId>
            <version>${lwjgl.version}</version>
            <classifier>natives-windows</classifier>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.lwjgl</groupId>
            <artifactId>lwjgl-harfbuzz</artifactId>
            <version>${lwjgl.version}</version>
            <classifier>natives-windows</classifier>
            <scope>runtime</scope>
        </dependency>
        <!-- Part of the runtime set on every platform (renders 3D charts) -->
        <dependency>
            <groupId>org.lwjgl</groupId>
            <artifactId>lwjgl-opengl</artifactId>
            <version>${lwjgl.version}</version>
            <classifier>natives-windows</classifier>
            <scope>runtime</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.codehaus.mojo</groupId>
                <artifactId>exec-maven-plugin</artifactId>
                <version>3.5.0</version>
                <configuration>
                    <mainClass>com.example.Main</mainClass>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
```

Run: `mvn -q compile exec:java`.

### Native Libraries per Platform

| Platform | Skija | LWJGL, HarfBuzz, and OpenGL classifier |
|---|---|---|
| Windows x64 | `io.github.humbleui:skija-windows-x64:0.145.0` | `natives-windows` |
| Linux x64 | `io.github.humbleui:skija-linux-x64:0.145.0` | `natives-linux` |
| macOS arm64 | `io.github.humbleui:skija-macos-arm64:0.145.0` | `natives-macos-arm64` |

Add `org.lwjgl:lwjgl:3.4.3`, `org.lwjgl:lwjgl-harfbuzz:3.4.3` and `org.lwjgl:lwjgl-opengl:3.4.3` with the classifier from the table. For an application that runs on several platforms, add the artifacts of every platform: each jar contains only its own native file.

**The Spreadsheet API needs Skija for every operation, not only for PDF export**: it measures text with the system fonts when it edits cells. Without the Skija artifact, the first cell edit fails with `UnsatisfiedLinkError: Library file skija.dll not found` (`libskija.so`, `libskija.dylib`).

Keep the Skija and LWJGL versions that the DevExpress version expects (for 26.2.3: Skija 0.145.0, LWJGL 3.4.3). A different version can fail at runtime with `UnsatisfiedLinkError`. All `com.devexpress` artifacts in a project must share one version.

## Gradle

This example targets Windows x64, Linux x64, and macOS arm64. Keep the blocks for the platforms the application runs on.

```groovy
plugins {
    id 'application'
}

java {
    toolchain { languageVersion = JavaLanguageVersion.of(17) }
}

repositories {
    mavenCentral()
}

dependencies {
    implementation 'com.devexpress:devexpress-docs-spreadsheet:26.2.3'

    runtimeOnly 'io.github.humbleui:skija-windows-x64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-windows'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-windows'
    runtimeOnly 'org.lwjgl:lwjgl-opengl:3.4.3:natives-windows'

    runtimeOnly 'io.github.humbleui:skija-linux-x64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-linux'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-linux'
    runtimeOnly 'org.lwjgl:lwjgl-opengl:3.4.3:natives-linux'

    runtimeOnly 'io.github.humbleui:skija-macos-arm64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-macos-arm64'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-macos-arm64'
    runtimeOnly 'org.lwjgl:lwjgl-opengl:3.4.3:natives-macos-arm64'
}

application {
    mainClass = 'com.example.Main'
}
```

## Create, Calculate, Save, and Export

Save as `src/main/java/com/example/Main.java`, the main class configured in the Maven and Gradle builds above.

```java
package com.example;

import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class Main {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        try (Workbook workbook = new Workbook()) {                 // a new workbook has one worksheet, "Sheet1"
            Worksheet worksheet = workbook.getWorksheets().get(0);
            worksheet.setName("Sales");
            ICellCollection cells = worksheet.getCells();

            String[] headers = {"Product", "Units", "Unit Price", "Amount"};
            for (int c = 0; c < headers.length; c++)
                cells.get(0, c).setValue(CellValue.fromText(headers[c]));   // (row, column), zero-based

            String[] products = {"Laptop", "Monitor", "Keyboard", "Mouse"};
            int[] units = {12, 25, 40, 55};
            double[] prices = {1250, 310, 45, 25};
            for (int i = 0; i < products.length; i++) {
                cells.get(i + 1, 0).setValue(CellValue.fromText(products[i]));
                cells.get(i + 1, 1).setValue(CellValue.fromNumeric(units[i]));
                cells.get(i + 1, 2).setValue(CellValue.fromNumeric(prices[i]));
            }
            worksheet.get("D2:D5").setFormula("=B2*C2");             // relative references shift per row
            cells.get("A6").setValue(CellValue.fromText("Total"));
            cells.get("D6").setFormula("=SUM(D2:D5)");

            worksheet.get("A1:D1").applyFont(new FontFormat("Calibri", 11).withBold(true));
            worksheet.get("C2:D6").applyNumberFormat(new NumberFormat("$#,##0.00"));
            worksheet.getColumns().get("A").setWidth(14.0);           // in characters

            workbook.calculate();                                    // formulas are not calculated on assignment or save
            System.out.println("Total: " + cells.get("D6").getValue().getNumericValue());

            try (OutputStream xlsx = Files.newOutputStream(Path.of("output", "Sales.xlsx"))) {
                workbook.save(xlsx, DocumentFormat.XLSX);
            }
            try (OutputStream pdf = Files.newOutputStream(Path.of("output", "Sales.pdf"))) {
                workbook.exportToPdf(pdf);
            }
        }
    }
}
```

- **Calculate before you read or save results.** `setFormula` does not calculate. `save` does not calculate either (`SaveOptions.getCalculateBeforeSave()` is `false`): a saved file has formula cells without values until Excel recalculates them. `exportToPdf` calculates by default.
- `Workbook` is `AutoCloseable`: open it in try-with-resources.
- Formulas use English function names and `,` separators whatever the system locale ([formulas.md](formulas.md)).

## Load and Save

```java
import com.devexpress.docs.spreadsheet.*;

import java.io.*;
import java.nio.file.*;

public class LoadAndSave {
    public static void main(String[] args) throws Exception {
        Files.createDirectories(Path.of("output"));
        // The stream is declared first: Workbook does not close streams passed to it
        try (InputStream input = Files.newInputStream(Path.of("input.xlsx"));
             Workbook workbook = new Workbook(input)) {
            Worksheet sales = workbook.getWorksheets().get("Sales");
            if (sales == null)
                throw new IllegalStateException("The workbook has no 'Sales' worksheet.");
            System.out.println("Sheets: " + workbook.getSheets().getCount()
                    + ", used range: " + sales.getDataRange());

            sales.getCells().get("G1").setValue(CellValue.fromText("Checked"));
            try (OutputStream output = Files.newOutputStream(Path.of("output", "input-checked.xlsx"))) {
                workbook.save(output, DocumentFormat.XLSX);
            }
        }
    }
}
```

- Save to a different file than the one you loaded. To replace the input, save to a temporary file and move it after the workbook is closed.
- Load and save overloads, formats (XLSX, XLSM, XLSB, XLS, XLT, XLTX, XLTM, CSV, and tab-delimited `TEXT`), CSV options, merging, and document properties: [workbooks.md](workbooks.md).
- Workbooks from uploads or other systems: set load limits and remove macros and external links ([security.md](security.md)).

| Constructor | Notes |
|---|---|
| `new Workbook()` | New workbook with one worksheet |
| `new Workbook(InputStream)`, `(ReadableByteChannel)`, `(byte[])` | Format detected from the content |
| `new Workbook(..., DocumentFormat)` | Required for CSV and `TEXT` from a stream or bytes ("Cannot determine document format." otherwise) |
| `new Workbook(..., LoadOptions)` | `setDocumentFormat`, `setPassword`, `setCalculateOnLoad`, CSV/text options, security limits |

## Document Model

| Object | Access | Notes |
|---|---|---|
| `Workbook` | root | Sheets, styles, table styles, theme, defined names, calculation options, document properties |
| `Sheet` | `workbook.getSheets()` | Worksheets and chart sheets in tab order |
| `Worksheet` | `workbook.getWorksheets().get(0)` or `.get("Name")` (`null` if missing) | Cells, rows, columns, tables, shapes, protected ranges, merged cells |
| `Cell` | `cells.get("A1")`, `cells.get(row, column)` | Zero-based indexes |
| `ICellRange` | `worksheet.get("A1:D10")`, `worksheet.getRange(row, column, rowCount, columnCount)` | The last two arguments are **counts**, not end indexes |
| `Row`, `Column` | `worksheet.getRows().get(i)`, `worksheet.getColumns().get("A")` | Column width in characters |

Fonts: the API uses the fonts installed on the machine to measure text and to render PDF. On Linux servers and in Docker images, install the fonts that the workbooks use (and fontconfig) with the image's package manager; otherwise text measurement and PDF output use substitute fonts.

## Next

- Cells, values, and ranges: [cells-and-ranges.md](cells-and-ranges.md)
- Names that differ from .NET samples: [java-conventions.md](java-conventions.md)
