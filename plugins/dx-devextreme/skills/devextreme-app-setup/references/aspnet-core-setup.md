# ASP.NET Core Controls setup

**When you need to:** Add DevExtreme ASP.NET Core Controls (`Html.DevExtreme()` Razor builders) to a new or existing ASP.NET Core MVC / Razor Pages project, or repair one that renders blank, shows a license banner, or fails to compile its views.

## 1. Pick the version from NuGet, not npm

The `DevExtreme.AspNet.Core` NuGet package is the anchor. Check what the configured feeds offer, then match the client files to that exact version:

```text
dotnet nuget list source
dotnet package search DevExtreme.AspNet.Core --exact-match --format json
dotnet add package DevExtreme.AspNet.Core --version NUGET_VERSION
```

Local DevExpress feeds (for example `C:\Program Files\DevExpress 26.2\...\Packages`) can be newer than nuget.org. The npm `latest` tag can be newer than either; do not use it to choose the version. Report an inaccessible feed instead of substituting another version.

## 2. Get the client files from `devextreme-dist`

The `devextreme` npm package does not ship `dist/js` in 25.2+. Use `devextreme-dist`; it contains everything the builders need:

```text
npm init -y
npm install --save-exact devextreme-dist@NUGET_VERSION
```

Needed from `node_modules/devextreme-dist`:

- `css/` - the theme files and their `icons` / `fonts` subfolders (copy the whole folder)
- `js/dx.all.js`, `js/dx.aspnet.data.js`, `js/dx.aspnet.mvc.js`

Copy them under `wwwroot/lib/devextreme/` and add `node_modules/` to `.gitignore`. `dx.aspnet.data.js` is required by `.DataSource(d => d.Mvc()...)` and `WebApi()`; `dx.aspnet.mvc.js` wires the builders' inline initializers. jQuery is required too.

## 3. Layout: scripts go in `<head>`

The builders write inline scripts at the place where the control is rendered, and those call `DevExpress.utils.readyCallbacks.add(...)`. Scripts placed at the end of `<body>` load too late and the page renders blank with no server error.

```cshtml
<head>
    <link rel="stylesheet" href="~/lib/bootstrap/dist/css/bootstrap.min.css" />
    <link rel="stylesheet" href="~/lib/devextreme/css/dx.fluent.blue.light.css" />
    <script src="~/lib/jquery/dist/jquery.min.js"></script>
    <script src="~/lib/devextreme/js/dx.all.js"></script>
    <script src="~/lib/devextreme/js/dx.aspnet.data.js"></script>
    <script src="~/lib/devextreme/js/dx.aspnet.mvc.js"></script>
</head>
<body class="dx-viewport">
```

The ASP.NET Core template loads jQuery at the end of `<body>`. Move that `<script>` tag into `<head>` before `dx.all.js`, and delete the original at the bottom of `<body>`. A second copy of jQuery replaces `$` and drops the DevExtreme plugins registered on the first one. Scripts at the end of `<body>` that don't depend on DevExtreme, such as `bootstrap.bundle.min.js` and `site.js`, can stay where they are.

Keep any project script that defines handlers referenced by name (for example `.OnCellPrepared("myHandler")`) in the `<head>` as well, after the DevExtreme files. Load one theme only. Keep the template's Bootstrap stylesheet and load it before the DevExtreme theme, so the theme's rules win where they overlap. Remove Bootstrap only if the visual check shows a real conflict, such as broken control layout, fonts or spacing that the load order doesn't fix. Report the removal and why.

## 4. Razor imports

Add to `Views/_ViewImports.cshtml` (or `Pages/_ViewImports.cshtml`):

```cshtml
@using DevExtreme.AspNet.Mvc
```

No `Program.cs` change is needed for the builders themselves.

## 5. License

A missing or evaluation license produces a build warning (`DX1000`) and an orange "For evaluation purposes only" banner at the top of every page. The code is not at fault. The warning names the license file it read (for example `%APPDATA%\DevExpress\DevExpress_License.txt`). Tell the developer to register a license; do not try to hide the banner.

## 6. Verify

1. `dotnet build` - Razor views compile at build time, so builder mistakes surface here. Views are not recompiled by `dotnet run --no-build`: rebuild after editing a `.cshtml`.
2. Run the app and request the page; confirm the markup contains the control's `DevExpress.aspnet.createComponent(...)` or `.dxName(...)` initializer.
3. Render it. A successful build and a 200 response do not prove the control appears. If no browser tool is available, headless Edge or Chrome is enough:

```text
msedge --headless=new --disable-gpu --window-size=1500,850 --virtual-time-budget=10000 --screenshot=out.png http://localhost:PORT/
```

A blank page with a styled header usually means the scripts are not in `<head>` (section 3). Stop the running app before rebuilding; it locks the output files.

Source: [ASP.NET Core setup](https://docs.devexpress.com/AspNetCore/401027/devextreme-based-controls/get-started/configure-a-non-visual-studio-project).
