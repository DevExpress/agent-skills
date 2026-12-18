# Upgrade workflow details

Detail that `SKILL.md` does not carry. Read the section you need.

- [Scope and division of labor](#scope-and-division-of-labor)
- [Detect](#detect)
- [Versions, feeds and license](#versions-feeds-and-license)
- [Project Converter notes](#project-converter-notes)
- [Larger solutions](#larger-solutions)
- [Runtime checks by surface](#runtime-checks-by-surface)
- [Closing steps by platform](#closing-steps-by-platform)
- [Escalate what remains](#escalate-what-remains)

## Scope and division of labor

- Moving a solution between DevExpress major/minor versions (25.2 → 26.2, 26.1 → 26.2)
- Assessing upgrade risk before committing ("what breaks if we go to 26.2?")
- Fixing a half-finished upgrade (mixed versions, runtime and client-side errors, assembly load versions, stale client scripts)
- Verifying that DevExpress package references are consistent

This skill covers the **DevExpress layer**. The Project Converter can retarget DevExpress-based projects to the minimum supported frameworks and update known 3rd-party package references as part of its run. For broader framework modernization, and if available, use **GitHub Copilot modernization** (`@modernize-dotnet`). Recommended order for combined upgrades: framework migration → build green → DevExpress version upgrade.

## Detect

Also scan `nuget.config` and the build, bundling and app configuration files that can carry DevExpress client asset references: `angular.json`, `vite.config.*`, `webpack.config.*`, `appsettings*.json`. If a configuration value is needed and cannot be read safely, ask the user for a redacted copy.

Map package names to platforms with this table. .NET Framework assembly names differ from NuGet package names and embed the version, e.g. `DevExpress.Docs.v26.2.dll`; look them up in the documentation.

| Reference pattern | Platform / product |
|---|---|
| `DevExpress.Win.*` (e.g. `DevExpress.Win.Grid`, `DevExpress.Win.ProjectTemplates`) | WinForms |
| `DevExpress.WPF.*` / `DevExpress.Wpf.*` | WPF |
| `DevExpress.Blazor*` | Blazor |
| `DevExpress.AspNetCore.*`, `DevExtreme.AspNet.*` | ASP.NET Core / DevExtreme-based controls |
| `DevExpress.MAUI.*` | .NET MAUI |
| `DevExpress.ExpressApp*` | XAF |
| `DevExpress.Dashboard.*` and `DevExpress.Drawing.*` | BI Dashboard |
| `DevExpress.Document.Processor`, `DevExpress.Docs.*` and `DevExpress.Drawing.*` | Office & PDF File API |
| `DevExpress.Reporting.Core` and Reporting-related platform packages and `DevExpress.Drawing.*` | Reports / rendering (platform per host app) |
| npm: `devextreme`, `devextreme-dist`, `devexpress-reporting`, `@devexpress/analytics-core` | Client-side scripts that must version-match the server |

**VCL projects.** `*.dproj`, `*.cbproj`, `*.dpk`, `*.dpr` mean a Delphi / C++Builder solution using DevExpress VCL. There is no NuGet or Project Converter path: the VCL suite is installed and upgraded through the DevExpress installer, which is a user action. Run the breaking-change queries (SKILL.md step 4) for the VCL platform, deliver the assessment, and hand the upgrade itself back to the user.

Record current versions, target frameworks, reference style (PackageReference, `packages.config`, `*.Directory.props`, assembly references) and the configured NuGet sources.

## Versions, feeds and license

- **Distribution:** NuGet.org for v25.1 and later; DevExpress's own NuGet feed (a personal feed URL with an authorization key) or installer-generated offline packages for v24.2 and earlier. Verify that the target build is reachable from the package source the solution uses.
- **Framework minimums:** take them from the breaking-change entries that SKILL.md step 1 names. DevExpress raises a minimum when .NET, .NET Framework, Visual Studio or a JS framework reaches end of support, so most majors keep the previous minimums. The docs server can serve one version only (the latest, unless set otherwise), so a docs page confirms a minimum only when it names the target version.
- **License:** keys are tied upward, so a new major requires an updated key (a newer key also covers older versions; from v26.1 DevExtreme JS/TS components share the single key with .NET products). Registering a key is a user action, via the Unified Installer in Repair/Register mode or by downloading and registering it manually.

## Project Converter notes

Commands and rules are in SKILL.md step 2. In addition:

- Read the output: a `Processing ... - OK` line per changed file, `Skipped` for untouched files. Exit codes: 0 success, 1 finished with warnings (for example removed CSS file references, which you must address), -1 error (the converter still writes the files it could change, a project it could not convert included).
- Windows only, and only with a local DevExpress installation. Otherwise skip it and edit references manually.
- DevExtreme-based ASP.NET Core projects: expect `package.json` changes and, with `/devextreme:copyres`, replaced files under `wwwroot/js/devextreme` and `wwwroot/css/devextreme`. Lock files stay as they were.
- It writes `.bak` backups of the files it changes; step 2 never turns them off. Diff against them to see what it changed.
- It does not list the breaking changes it could not fix. Treat the post-converter build errors as the starting point, not a scope limit: run the per-area queries regardless of what compiled.

CLI reference: https://docs.devexpress.com/GeneralInformation/8409

## Larger solutions

Most applications target a single platform; for them, do the assessment directly. Delegate only when there is genuine parallel or independent work:

- a multi-platform solution;
- an app that pairs a .NET backend with a JS frontend (for example ASP.NET Core + Angular), with the client side handed to a subagent;
- a very wide version range that produces large per-area lists.

In those cases (Claude Code: the Agent tool; Copilot: task tool, /fleet, custom agents), spawn one assessment subagent per platform or per side of the app. Each runs the list query, greps the code, fetches only the matching full texts, and returns a table of about 1k tokens at most: one row per applicable breaking change (SC link, affected code locations, proposed fix, risk). In clients without subagents, do the same work one area at a time.

When more than about ten entries apply, keep a worklist as you go (entry ID, matched locations, status) and build the report from it.

For an exhaustive sweep, also point the user to the Support Center **Version History** page (https://supportcenter.devexpress.com/versionhistory) filtered to **Breaking Changes** for their platforms and version range.

## Runtime checks by surface

Where the app has them, check that forms and views with DevExpress components open, themes and skins render (browser cache cleared for web), reports preview and export, localization loads, and no trial banners appear.

## Closing steps by platform

Only for platforms in use. These are user actions unless the tool is available:

- WinForms: rebuild custom skin libraries with the Skin Editor.
- WPF: upgrade custom themes with the WPF Theme Designer.
- Blazor: rebuild custom themes from the new version's theme sources and force a refresh of cached static resources.
- ASP.NET Web Forms: update custom theme assemblies.
- All: if the app uses localized resources beyond German, Spanish and Japanese (the languages DevExpress ships in the box), the user downloads target-version satellite assemblies from the DevExpress Localization Service; they are generated per account.

## Escalate what remains

For any unresolvable issue, prepare a Support Center-ready summary for the user (platform, product, exact build numbers, minimal repro description, the SC breaking-change entry involved) and link them to https://supportcenter.devexpress.com/ticket/create. DevExpress asks for a reproducible sample project. Do not create tickets programmatically.
