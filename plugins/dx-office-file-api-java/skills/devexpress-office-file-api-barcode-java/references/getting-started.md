# Getting Started with the Barcode Generation API for Java

> **CTP**: the Barcode Generation API for Java (`devexpress-docs-barcode`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add the library to a Maven or Gradle project, including native libraries for each platform
- Generate the first barcode with options objects or the Fluent API builders
- Run the application in Docker or on Linux, or supply fonts that the server does not have

## System Requirements

- Java 17 or later (DevExpress 26.2.3 and later; 26.2.1 and 26.2.2 are compiled for Java 21 and need Java 21)
- Maven 3.9+ or Gradle 8+
- Windows x64, Linux x64, or macOS arm64
- A free CTP registration on DevExpress.com (the Office & PDF File API for Java is a Community Technology Preview)

In an existing project, keep its DevExpress version and JDK. For a new project, use Java 17 or later and DevExpress `26.2.3` or later.

## Maven

`devexpress-docs-barcode` brings the DevExpress and managed third-party dependencies. The native libraries for drawing and text shaping are platform-specific and must be added explicitly.

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>barcode-app</artifactId>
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
            <artifactId>devexpress-docs-barcode</artifactId>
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

If the project already uses `devexpress-docs-pdf` or `devexpress-docs-presentation`, the native libraries are already there; add `devexpress-docs-barcode` with the same DevExpress version.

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
    implementation 'com.devexpress:devexpress-docs-barcode:26.2.3'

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

## Packages and Types

| Package | Types |
|---|---|
| `com.devexpress.docs.barcode` | `BarcodeGenerator`, all `*Options` and `*OptionsBuilder` classes, enums (`QRCodeErrorCorrectionLevel`, `SizeMode`, `BorderSide`, ...), `BarcodeLabel`, QR frame options |
| `com.devexpress.docs` | `Padding` |
| `com.devexpress.drawing` | `DXImage`, `DXImageFormat`, `DXFont`, `DXFontStyle`, `DXGraphicsUnit`, `DXStringAlignment` |
| `com.devexpress.system.drawing` | `Color` |
| `com.devexpress.tiff` | `TiffCodecSettings`, `TiffBackend` (TIFF export only) |

## First Barcode: Options Object

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;
import com.devexpress.system.drawing.Color;

import java.io.*;
import java.nio.file.*;

public class FirstBarcode {
    public static void main(String[] args) throws Exception {
        Code128Options options = new Code128Options();
        options.setModuleSize(3);              // narrowest bar: 3 px
        options.setBarHeight(90);              // bar height: 90 px
        options.setForeColor(Color.getBlack());
        options.setBackColor(Color.getWhite());

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "code128.png"))) {
            generator.export("PO-4589-2026", output, DXImageFormat.getPng());
        }
    }
}
```

## First Barcode: Fluent API

Every options class has a builder: `<Class>Builder.create()`, `with...` methods for each setter, then `build()`. The builders also have shortcuts: `withHeader(String)`, `withFooter(String)`, `withPadding(int)`, `withSize(width, height)`.

```java
import com.devexpress.docs.barcode.*;
import com.devexpress.drawing.DXImageFormat;

import java.io.*;
import java.nio.file.*;

public class FluentBarcode {
    public static void main(String[] args) throws Exception {
        QRCodeOptions options = QRCodeOptionsBuilder.create()
                .withErrorCorrectionLevel(QRCodeErrorCorrectionLevel.Q)
                .withShowText(false)
                .withModuleSize(6)
                .withFooter("Scan to track your order")
                .build();

        Files.createDirectories(Path.of("output"));
        try (BarcodeGenerator generator = new BarcodeGenerator(options);
             OutputStream output = Files.newOutputStream(Path.of("output", "track.png"))) {
            generator.export("https://example.com/track/4589", output, DXImageFormat.getPng());
        }
    }
}
```

## Generator Life Cycle

- `new BarcodeGenerator(options)` keeps a reference to the options object. Each export reads the options again, so changes made between exports apply to the next export. `setOptions(...)` switches to another options object (even another symbology).
- Reuse one generator for a batch of barcodes; create one generator per thread for parallel work ([export.md](export.md#many-barcodes)).
- `close()` releases the generator. Use try-with-resources.

## Fonts

The human-readable text uses Arial 10 pt by default (`setTextFont(new DXFont("Consolas", 12))` to change it), and `BarcodeLabel` headers and footers use Times New Roman 8 pt. A font that is not installed is replaced without an error. On Linux servers and in containers, install fonts (for example, `fontconfig` and `fonts-dejavu-core`) or register font files at startup:

```java
import com.devexpress.drawing.DXFontRepository;

public class RegisterFonts {
    public static void main(String[] args) throws Exception {
        DXFontRepository.getInstance().addFont("fonts/OpenSans-Regular.ttf");   // before the first export
    }
}
```

## Docker and Linux

Use a JDK 17 or later base image, copy the application with all dependencies (for example, `gradle installDist` or the Maven `dependency:copy-dependencies` goal), add the `natives-linux` artifacts, and install these packages:

```dockerfile
FROM eclipse-temurin:17-jdk-noble
RUN apt-get update && \
    apt-get install -y --no-install-recommends fontconfig fonts-dejavu-core libgl1 libegl1 && \
    fc-cache -f && rm -rf /var/lib/apt/lists/*
```

## Logging

The library logs through SLF4J. Without a provider, it prints `SLF4J(W): No SLF4J providers were found` once; this is harmless.

## What to Learn Next

- [Symbologies](symbologies.md): input rules for each barcode type
- [Size and appearance](size-layout.md), [export](export.md), [QR codes](qr-codes.md), [GS1](gs1.md)
