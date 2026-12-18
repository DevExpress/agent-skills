# Getting Started with the PDF Document API for Java

> **CTP**: the PDF Document API for Java (`devexpress-docs-pdf`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add the library to a Maven or Gradle project, including native libraries for each platform
- Create a document, load one (with or without a password), and save it
- Run the application in Docker or on Linux, or supply fonts that the server does not have

## System Requirements

- Java 17 or later (DevExpress 26.2.3 and later; 26.2.1 and 26.2.2 are compiled for Java 21 and need Java 21)
- Maven 3.9+ or Gradle 8+
- Windows x64, Linux x64, or macOS arm64
- A free CTP registration on DevExpress.com (the Office & PDF File API for Java is a Community Technology Preview)

In an existing project, keep its DevExpress version and JDK. For a new project, use Java 17 or later and DevExpress `26.2.3` or later.

## Maven

`devexpress-docs-pdf` brings the DevExpress and managed third-party dependencies. The native libraries for drawing and text shaping are platform-specific and must be added explicitly.

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>pdf-app</artifactId>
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
            <artifactId>devexpress-docs-pdf</artifactId>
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

| Platform | Skija | LWJGL and HarfBuzz classifier |
|---|---|---|
| Windows x64 | `io.github.humbleui:skija-windows-x64:0.145.0` | `natives-windows` |
| Linux x64 | `io.github.humbleui:skija-linux-x64:0.145.0` | `natives-linux` |
| macOS arm64 | `io.github.humbleui:skija-macos-arm64:0.145.0` | `natives-macos-arm64` |

Add the LWJGL artifacts `org.lwjgl:lwjgl:3.4.3` and `org.lwjgl:lwjgl-harfbuzz:3.4.3` with the classifier from the table. For an application that runs on several platforms, add the artifacts of every platform: each jar contains only its own native file.

Keep the Skija and LWJGL versions that the DevExpress version expects (for 26.2.3: Skija 0.145.0, LWJGL 3.4.3). A different version can fail at runtime with `UnsatisfiedLinkError`.

## Gradle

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
    implementation 'com.devexpress:devexpress-docs-pdf:26.2.3'

    runtimeOnly 'io.github.humbleui:skija-windows-x64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-windows'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-windows'

    runtimeOnly 'io.github.humbleui:skija-linux-x64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-linux'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-linux'

    runtimeOnly 'io.github.humbleui:skija-macos-arm64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-macos-arm64'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-macos-arm64'
}

application {
    mainClass = 'com.example.Main'
}
```

## JPEG Images Inside PDF Files

The library decodes JPEG (DCT) images in PDF files with an external libjpeg-turbo module by default. Windows and macOS do not have it, and Linux has it only when the `libjpeg-turbo` package is installed. Without it, `applyRedaction`, `compressImages`, and `optimize` throw `InvalidOperationException: libturbojpeg native library is not available` on pages that contain JPEG images, and `exportToImages` leaves those images blank.

Switch to the built-in decoder once at application startup. It works on every platform:

```java
import com.devexpress.pdf.PdfRenderingSettings;

public class Startup {
    public static void main(String[] args) {
        PdfRenderingSettings.setUseExternalDctDecoder(false);
        // ... open and process documents ...
    }
}
```

Do this in every program that redacts, compresses, optimizes, or renders documents you did not create yourself.

## Create, Save, and Load

```java
import com.devexpress.docs.pdf.*;
import com.devexpress.drawing.printing.DXPaperKind;
import com.devexpress.system.drawing.PointF;

import java.io.*;
import java.nio.file.*;

public class CreateAndLoad {
    public static void main(String[] args) throws Exception {
        // Create
        try (PdfDocument document = new PdfDocument()) {
            Page page = document.getPages().add(DXPaperKind.A4);
            TextFragment title = new TextFragment();
            title.setText("Hello, PDF");
            title.setLocation(new PointF(50, 770));
            title.setFontSize(24);
            page.addFragment(title);

            try (OutputStream output = Files.newOutputStream(Path.of("Hello.pdf"))) {
                document.save(output);
            }
        }

        // Load, modify, save to a new file
        try (InputStream input = Files.newInputStream(Path.of("Hello.pdf"));
             PdfDocument document = new PdfDocument(input)) {
            System.out.println("Pages: " + document.getPages().size());
            document.getPages().add(DXPaperKind.A4);
            try (OutputStream output = Files.newOutputStream(Path.of("Hello_2pages.pdf"))) {
                document.save(output);
            }
        }
    }
}
```

- `PdfDocument` does not close the stream or channel you pass to it. Declare the stream in the same try-with-resources statement, before the document.
- Save to a different file than the one you loaded. To replace the input file, save to a temporary file (or a `ByteArrayOutputStream`) and move it after the document is closed.
- `FileChannel` works too: `new PdfDocument(FileChannel.open(path))` and `document.save(writableChannel)`. Close the channel yourself.

## Open a Password-Protected Document

```java
import com.devexpress.docs.pdf.*;

import java.io.*;
import java.nio.file.*;

public class OpenEncrypted {
    public static void main(String[] args) throws Exception {
        LoadOptions loadOptions = new LoadOptions();
        loadOptions.setPassword("userPassword");
        try (InputStream input = Files.newInputStream(Path.of("encrypted.pdf"));
             PdfDocument document = new PdfDocument(input, loadOptions)) {
            System.out.println("Opened as: " + document.getAccessMode());   // OWNER or USER
        }
    }
}
```

`new PdfDocument(input, "password")` is a shorter overload. Without the right password the constructor throws `com.devexpress.pdf.PdfIncorrectPasswordException`.

## Coordinate System

| Parameter | Value |
|---|---|
| Origin | Bottom-left corner of the page |
| Units | Points (72 pt = 1 inch) |
| Y axis | Increases upward |
| A4 | 595 × 842 pt (`DXPaperKind.A4`) |
| Letter | 612 × 792 pt (`DXPaperKind.LETTER`) |

On A4, Y = 770 is about one inch from the top. A text fragment's location is the left end of its baseline area; an image fragment's location is its bottom-left corner.

## Fonts

`TextFont("Arial")` uses a font installed on the machine. On Linux servers and in containers, install fonts (for example, `fontconfig` and `fonts-dejavu-core`) or register font files at startup:

```java
import com.devexpress.drawing.DXFontRepository;

public class RegisterFonts {
    public static void main(String[] args) throws Exception {
        DXFontRepository.getInstance().addFont("fonts/OpenSans-Regular.ttf");   // before you create or load documents
    }
}
```

Supported formats: TrueType (`.ttf`), OpenType CFF (`.otf`), collections (`.ttc`, `.otc`). Variable fonts are not supported.

## Docker and Linux

Use a JDK 17 or later base image, copy the application with all dependencies (for example, `gradle installDist` or the Maven `dependency:copy-dependencies` goal), add the `natives-linux` artifacts, and install these packages:

```dockerfile
FROM eclipse-temurin:17-jdk-noble
ENV LIBGL_ALWAYS_SOFTWARE=1
RUN apt-get update && \
    apt-get install -y --no-install-recommends fontconfig fonts-dejavu-core libgl1 libegl1 libjpeg-turbo8 libtiff6 && \
    fc-cache -f && rm -rf /var/lib/apt/lists/*
```

## Logging

The library logs through SLF4J. Without a provider, it prints `SLF4J(W): No SLF4J providers were found` once; this is harmless. Add `org.slf4j:slf4j-simple` (or your logging backend) to see library messages.

## What to Learn Next

- [Java conventions](java-conventions.md): names and patterns that differ from .NET samples
- [Add content](add-content.md), [organize pages](organize-pages.md), [form fields](form-fields.md)
