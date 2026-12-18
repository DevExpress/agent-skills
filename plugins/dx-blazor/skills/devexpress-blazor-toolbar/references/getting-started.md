# Getting Started — DevExpress Blazor Toolbar

## When to Use This Reference

- Setting up `DxToolbar` for the first time
- Understanding unbound vs. bound item modes
- Creating a minimal working toolbar

## Prerequisites

- .NET 10+ (DevExpress v26.2+; .NET 8+ for earlier versions). In an existing project, keep its target framework and DevExpress version. For a new project, use `net10.0` and DevExpress `26.2.*`.
- Interactive render mode for click handling (InteractiveServer, InteractiveWebAssembly, or InteractiveAuto)
- Access to NuGet.org and a valid DevExpress license

## Step 1: Install NuGet Packages

Install the packages from NuGet.org:

```bash
dotnet add package DevExpress.Blazor
dotnet add package DevExpress.Images.Blazor   # DevExpress Icon Library (item icons)
```

Both packages must have the same version. `DevExpress.Images.Blazor` is needed only if toolbar items show icons. For version-specific icon API, see [Icons](../SKILL.md#icons).

## Step 2: Register DevExpress Resources

### Program.cs

```csharp
builder.Services.AddDevExpressBlazor();
```

### App.razor

Add theme and script registration inside the `<head>` section of `Components/App.razor`:

```razor
@using DevExpress.Blazor
@DxResourceManager.RegisterTheme(Themes.Fluent)
@DxResourceManager.RegisterScripts()
```

> In a Blazor Web App, without these calls DevExpress components will appear unstyled and client-side interactivity will not work.

### Blazor Hybrid (MAUI) theme setup

`wwwroot/index.html` hosts the `<head>`, so Razor calls cannot run there. Do not add `@DxResourceManager.RegisterTheme(...)` or `@DxResourceManager.RegisterScripts()`; the components obtain their scripts automatically. Add the theme's stylesheet links to the `<head>` of `wwwroot/index.html` instead (Fluent Light Blue shown; other themes: [Hybrid theme setup](https://docs.devexpress.com/Blazor/401523/styling-and-themes/themes)):
```html
<head>
    <!-- ... -->
    <link href="_content/DevExpress.Blazor.Themes.Fluent/core.min.css" rel="stylesheet" />
    <link href="_content/DevExpress.Blazor.Themes.Fluent/global.min.css" rel="stylesheet" />
    <link href="_content/DevExpress.Blazor.Themes.Fluent/modes/light.min.css" rel="stylesheet" />
    <link href="_content/DevExpress.Blazor.Themes.Fluent/accents/blue.min.css" rel="stylesheet" />
</head>
```

## Step 3: Add Global Using (optional)

Add to `_Imports.razor` to avoid repeating `@using` in every file:

```razor
@using DevExpress.Blazor
@using DevExpress.Images.Blazor
```

## Step 4: Add DxToolbar to a Page

### Option A: Unbound Mode (Inline Items)

Declare items directly as child components:

```razor
@page "/toolbar-demo"
@rendermode InteractiveServer
@using DevExpress.Blazor
@using DevExpress.Images.Blazor

<DxToolbar>
    <DxToolbarItem Text="New" IconUrl="@Icons.DocumentBlank" Click="OnNew" />
    <DxToolbarItem Text="Open" IconUrl="@Icons.Folder" Click="OnOpen" />
    <DxToolbarItem Text="Save" IconUrl="@Icons.Save"
                   BeginGroup="true" Click="OnSave" />
    <DxToolbarItem IconUrl="@Icons.SettingsGear" Tooltip="Settings" AdaptiveText="Settings"
                   Alignment="ToolbarItemAlignment.Right" />
</DxToolbar>

@code {
    void OnNew()  { }
    void OnOpen() { }
    void OnSave() { }
}
```

### Option B: Bound Mode (Data Collection)

Bind to a hierarchical data collection using `Data` and `DxToolbarDataMapping`:

```razor
@page "/toolbar-bound"
@rendermode InteractiveServer
@using DevExpress.Blazor
@using DevExpress.Images.Blazor

<DxToolbar Data="@toolbarItems">
    <DataMappings>
        <DxToolbarDataMapping Text="Name" Key="Id" ParentKey="ParentId" IconUrl="IconUrl" />
    </DataMappings>
</DxToolbar>

@code {
    record ToolbarMenuItem(int Id, int? ParentId, string Name, string? IconUrl = null);

    List<ToolbarMenuItem> toolbarItems = new() {
        new(1, null, "File"),
        new(2, 1,    "New",  Icons.DocumentBlank),
        new(3, 1,    "Open", Icons.FolderOpen),
        new(4, 1,    "Save", Icons.Save),
        new(5, null, "Edit"),
        new(6, 5,    "Cut"),
        new(7, 5,    "Copy"),
        new(8, 5,    "Paste"),
    };
}
```

## Step 5: Verify the Build

```bash
dotnet build
```

Common issues and fixes:

| Error | Fix |
|---|---|
| `DxToolbar` not recognized | Add `@using DevExpress.Blazor` or update `_Imports.razor` |
| Click handlers not firing | Add `@rendermode InteractiveServer` to the page |
| License error | Verify DevExpress license registration |

## Placing the Toolbar in a Layout

To add a Toolbar to the application shell, edit `MainLayout.razor`:

```razor
@inherits LayoutComponentBase
@using DevExpress.Blazor
@using DevExpress.Images.Blazor

<DxToolbar>
    <DxToolbarItem Text="Home" NavigateUrl="/" />
    <DxToolbarItem Text="Counter" NavigateUrl="/counter" />
    <DxToolbarItem Text="Weather" NavigateUrl="/weather" />
</DxToolbar>

<main>
    @Body
</main>
```

> Items with `NavigateUrl` are rendered as links and work in static SSR without interactive mode.
