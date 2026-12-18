# Getting Started with the Presentation API for Java

> **CTP**: the Presentation API for Java (`devexpress-docs-presentation`) is a Community Technology Preview. Do not use it in mission-critical production applications.

## When you need to:
- Add the library to a Maven or Gradle project, including native libraries for each platform
- Create a presentation, load one from a stream, channel, or byte array, and save it as PPTX, PPTM, POTX, or POTM
- Understand the document model and the coordinate system
- Run the application in Docker or on Linux, or supply fonts that the server does not have

## System Requirements

- Java 17 or later (DevExpress 26.2.3 and later; 26.2.1 and 26.2.2 are compiled for Java 21 and need Java 21)
- Maven 3.9+ or Gradle 8+
- Windows x64, Linux x64, or macOS arm64
- A free CTP registration on DevExpress.com (the Office & PDF File API for Java is a Community Technology Preview)

In an existing project, keep its DevExpress version and JDK. For a new project, use Java 17 or later and DevExpress `26.2.3` or later.

## Maven

`devexpress-docs-presentation` brings the DevExpress and managed third-party dependencies. The native libraries for drawing, text shaping, and 3D rendering are platform-specific and must be added explicitly.

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>
    <groupId>com.example</groupId>
    <artifactId>presentation-app</artifactId>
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
            <artifactId>devexpress-docs-presentation</artifactId>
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
        <!-- Needed to export slides with 3D charts to PDF or images -->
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

Add `org.lwjgl:lwjgl:3.4.3` and `org.lwjgl:lwjgl-harfbuzz:3.4.3` with the classifier from the table, and `org.lwjgl:lwjgl-opengl:3.4.3` when the application exports slides with 3D charts. For an application that runs on several platforms, add the artifacts of every platform: each jar contains only its own native file. Without the Skija artifact, saving works but PDF and image export fail at runtime with `Library file skija.dll not found` (`libskija.so`, `libskija.dylib`).

Keep the Skija and LWJGL versions that the DevExpress version expects (for 26.2.3: Skija 0.145.0, LWJGL 3.4.3). A different version can fail at runtime with `UnsatisfiedLinkError`. All `com.devexpress` artifacts in a project must share one version.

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
    implementation 'com.devexpress:devexpress-docs-presentation:26.2.3'

    runtimeOnly 'io.github.humbleui:skija-windows-x64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-windows'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-windows'
    runtimeOnly 'org.lwjgl:lwjgl-opengl:3.4.3:natives-windows'

    runtimeOnly 'io.github.humbleui:skija-linux-x64:0.145.0'
    runtimeOnly 'org.lwjgl:lwjgl:3.4.3:natives-linux'
    runtimeOnly 'org.lwjgl:lwjgl-harfbuzz:3.4.3:natives-linux'
    runtimeOnly 'org.lwjgl:lwjgl-opengl:3.4.3:natives-linux'
}

application {
    mainClass = 'com.example.Main'
}
```

## Create, Save, and Load

```java
import com.devexpress.docs.office.*;
import com.devexpress.docs.presentation.*;

import java.io.*;
import java.nio.file.*;

public class CreateAndLoad {
    public static void main(String[] args) throws Exception {
        // Create: a new presentation has a slide master, the predefined layouts, and one slide
        try (Presentation presentation = new Presentation()) {
            presentation.getSlides().clear();

            SlideMaster master = presentation.getSlideMasters().get(0);
            Slide slide = new Slide(master.getLayouts().getOrCreate(SlideLayoutType.TITLE));
            for (ShapeBase shapeBase : slide.getShapes()) {
                if (shapeBase instanceof Shape shape && shape.getPlaceholderSettings() != null) {
                    PlaceholderType type = shape.getPlaceholderSettings().getType();
                    if (type == PlaceholderType.CENTERED_TITLE)
                        shape.setTextArea(new TextArea("Quarterly Review"));
                    else if (type == PlaceholderType.SUBTITLE)
                        shape.setTextArea(new TextArea("Sales team"));
                }
            }
            presentation.getSlides().add(slide);

            try (OutputStream output = Files.newOutputStream(Path.of("review.pptx"))) {
                presentation.save(output, DocumentFormat.PPTX);
            }
        }

        // Load, modify, save to a new file, export to PDF
        try (Presentation presentation = new Presentation(Files.readAllBytes(Path.of("review.pptx")), DocumentFormat.PPTX)) {
            System.out.println("Slides: " + presentation.getSlides().size());
            SlideLayout blank = presentation.getSlideMasters().get(0).getLayouts().getOrCreate(SlideLayoutType.BLANK);
            presentation.getSlides().add(new Slide(blank));
            try (OutputStream output = Files.newOutputStream(Path.of("review-2.pptx"))) {
                presentation.save(output);
            }
            try (OutputStream pdf = Files.newOutputStream(Path.of("review-2.pdf"))) {
                presentation.exportToPdf(pdf);
            }
        }
    }
}
```

- **`Presentation` does not close the stream or channel you pass to it.** Declare the stream in the same try-with-resources statement, before the presentation.
- Save to a different file than the one you loaded. To replace the input file, save to a temporary file (or a `ByteArrayOutputStream`) and move it after the presentation is closed.
- `new Presentation()` contains one slide with the Title layout (empty title and subtitle placeholders; empty placeholders are not exported). Call `getSlides().clear()` first if you build every slide yourself.
- **Create slides from the master's layouts**: `new Slide(master.getLayouts().getOrCreate(SlideLayoutType.BLANK))`. `new Slide(SlideLayoutType.BLANK)` adds a duplicate layout to the master for every slide.
- `getPlaceholderSettings()` returns `null` for shapes that are not placeholders: check it before `getType()`.

### Load and Save Overloads

| Member | Notes |
|---|---|
| `new Presentation()` | New PPTX presentation |
| `new Presentation(InputStream)`, `(ReadableByteChannel)`, `(byte[])` | Format detected from the content |
| `new Presentation(..., DocumentFormat)` | Skips detection: faster |
| `new Presentation(..., LoadOptions)` | `setDocumentFormat`, `setPassword` (encrypted files), `setSecurityLoadingLimits`, `setSecurityLoadingOptions` ([security.md](security.md)) |
| `save(OutputStream)`, `save(WritableByteChannel)` | PPTX |
| `save(..., DocumentFormat)` | `PPTX`, `PPTM`, `POTX`, `POTM` |
| `save(..., SaveOptions)` | Format and encryption or write protection ([security.md](security.md)) |
| `exportToPdf(...)`, `exportToImages(...)` | [export.md](export.md) |

`DocumentFormat` values: `PPTX`, `PPTM` (macro-enabled), `POTX`, `POTM` (templates), `UNDEFINED`. Legacy binary `.ppt` files are not supported.

Channels work too:

```java
import java.nio.channels.*;

try (WritableByteChannel channel = FileChannel.open(Path.of("copy.pptx"),
        StandardOpenOption.CREATE, StandardOpenOption.WRITE, StandardOpenOption.TRUNCATE_EXISTING)) {
    presentation.save(channel, DocumentFormat.PPTX);
}
```

## Document Model

| Object | Access | Contains |
|---|---|---|
| `Presentation` | root | slides, slide masters, notes master, document properties, slide size |
| `Slide` | `presentation.getSlides()` (`ISlideCollection`) | shapes (`getShapes()`), layout (`getLayout()`), notes, background |
| `SlideMaster` | `presentation.getSlideMasters()` | layouts (`getLayouts()`), theme, shapes and background that all its slides share |
| `SlideLayout` | `master.getLayouts()` | placeholders and design for one slide type (`SlideLayoutType`) |
| `ShapeBase` | `slide.getShapes()` | `Shape` (geometric shape or placeholder, with `TextArea`), `PictureShape`, `Table`, `Chart` and `ChartEx` (Office 2016 charts), `ConnectorShape`, `GroupShape` |
| `NotesMaster`, notes slides | `presentation.getNotesMaster()`, `slide.getNotes()` | speaker notes ([notes-properties.md](notes-properties.md)) |

A valid presentation has at least one slide master with one layout. Text lives in `TextArea` → `TextParagraph` → `TextRun` ([text.md](text.md)).

## Coordinate System

| Parameter | Value |
|---|---|
| Units | Document units: 1/300 inch (1 inch = 300, 1 cm ≈ 118.11, 1 pt = 300/72 ≈ 4.17) |
| Origin | Top-left corner of the slide; Y increases downward |
| Default slide size | Widescreen 13.333 × 7.5 in = 4000 × 2250 units |
| 4:3 slide (`SlideSizeType.ON_SCREEN`) | 10 × 7.5 in = 3000 × 2250 units |

Shape constructors and `setX/setY/setWidth/setHeight` take document units. Font sizes are in points ([text.md](text.md)). Slide size: [slides.md](slides.md).

## Fonts

PDF and image export draw text with fonts installed on the machine. On Linux servers and in containers, install fonts (for example, `fontconfig` and `fonts-dejavu-core`) or register font files at startup:

```java
import com.devexpress.drawing.DXFontRepository;

public class RegisterFonts {
    public static void main(String[] args) throws Exception {
        DXFontRepository.getInstance().addFont("fonts/OpenSans-Regular.ttf");   // before you export
    }
}
```

Supported formats: TrueType (`.ttf`), OpenType CFF (`.otf`), collections (`.ttc`, `.otc`). Saving to PPTX does not need fonts: the file stores font names only.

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
- [Slides](slides.md), [shapes](shapes.md), [text](text.md), [tables](tables.md), [charts](charts.md), [advanced charts](charts-advanced.md)
