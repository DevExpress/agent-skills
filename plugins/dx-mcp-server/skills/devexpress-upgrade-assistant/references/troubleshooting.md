# Troubleshooting and References

## Error Symptom → Tool → Query

When a build or runtime error appears during the upgrade, do not guess the fix from memory. Route the error to the right tool. Remember that `question` is a semantic search string — phrase it descriptively (pass the project's platforms — as `technologies` to `devexpress_docs_search`, as `platforms` to the KB and breaking-changes tools — and the from→to range for breaking-changes queries):

| Symptom                                                                                                               | Tool                                                                                     | Query phrasing                                                                             |
|-----------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------|
| `CS0117` / `CS1061` — member missing after upgrade                                                                    | `devexpress_breaking_changes_search`                                                     | `"[TypeName] [MemberName] removed or renamed"`                                             |
| `CS0246` — type or namespace not found                                                                                | `devexpress_breaking_changes_search`; if no hit → `devexpress_docs_search`               | `"[TypeName] moved to different assembly"` → `"[TypeName] namespace and NuGet package"`    |
| A compiler message names a breaking change: a `go.devexpress.com/<Product>_BC<number>` link or a `T<number>` ID         | `devexpress_kb_get_content` with `https://supportcenter.devexpress.com/ticket/details/T<number>` (`BC1018632` → `T1018632`). The entry can predate `from_version`, so a range search misses it | No query needed |
| `CS0618` / `CS0619` — obsolete API warning/error                                                                      | `devexpress_breaking_changes_search`                                                     | `"[ObsoleteSymbol] obsolete replacement"` (the entry names the replacement)                |
| Wrong signature / no matching overload                                                                                | `devexpress_docs_search` → `devexpress_docs_get_content`                                 | `"[ClassName] [MethodName] method"` → then fetch the member page |
| Compiles, but behavior changed at runtime                                                                             | `devexpress_breaking_changes_search`                                                     | `"[control/feature] default behavior changed"`                                             |
| Visual/theme differences after upgrade                                                                                | `devexpress_breaking_changes_search` + platform theme step ([workflow-details.md](workflow-details.md#closing-steps-by-platform))             | `"[platform] theme skin rendering appearance"`                                             |
| `FileLoadException` / assembly version mismatch                                                                       | Check for mixed DevExpress.* versions in the solution first; then `devexpress_kb_search` | `"could not load file or assembly DevExpress [AssemblyName]"`                              |
| Designer fails to open a form/view/report                                                                             | `devexpress_kb_search`; then docs troubleshooting pages                                  | `"[ControlName] designer fails to open after upgrade"`                                     |
| Web client errors after upgrade (`dxWidget is not a function`, resources fail to load, components render incorrectly) | Check npm/NuGet version match + browser cache first; then `devexpress_kb_search`         | `"[error phrase]"`           |
| Build errors DX1000/DX1001/DX1002 or trial banners                                                                    | License key registration issue                                                           | Point the user to the license key topic (docs search: "register DevExpress license key")                                 |
| NuGet restore can't find the target version                                                                           | Feed/entitlement issue, not a code issue                                                 | Verify package source (NuGet.org for v25.1+) and subscription coverage; no tool call needed |
| TypeScript/type errors or wrong API shape after a DevExtreme update (Angular/React/Vue wrappers)                      | Check that `devextreme` and the framework wrapper are pinned to the same exact version; then `devexpress_kb_search`                             | "[component] [error phrase] after update" |
| A nested configuration component (`Column`, `StateStoring`) is ignored without an error in a React or Vue app                       | Check that every import of one wrapper module resolves to the same build: `devextreme-react/data-grid` mixed with `devextreme-react/cjs/data-grid` loads two copies                             | No query needed |
| DevExtreme loaded via CDN behaves differently than the docs describe                                                  | Compare the version inside the CDN URL with the Versions field of the docs topic                                                                | "[widget] [behavior]" |

## Documentation Links

> When the DevExpress MCP Server tools are available, search for a docs topic's title with `devexpress_docs_search` and fetch the URL it returns. Read Support Center links with `devexpress_kb_get_content`. The other links are for the user or a web fetch tool.

### Core Upgrade Path

- Upgrade Your Application to a New DevExpress Version — https://docs.devexpress.com/GeneralInformation/2221 (includes WinForms Skin Editor rebuild, WPF Theme Designer step, satellite assemblies, `InitializeComponent` regeneration, ASP.NET custom themes)
- Project Converter: 
  - Overview https://docs.devexpress.com/GeneralInformation/2529 
  - Dialog https://docs.devexpress.com/GeneralInformation/2530
  - Console https://docs.devexpress.com/GeneralInformation/8409
- NuGet package updates — https://docs.devexpress.com/GeneralInformation/118420. 
- Install from NuGet.org (v25.1+) and DevExpress NuGet feed setup (v24.2 and earlier)  https://docs.devexpress.com/GeneralInformation/116698
- License key setup (DX1000/1001/1002 reference) https://docs.devexpress.com/GeneralInformation/405494 
- Trial-message troubleshooting — https://docs.devexpress.com/GeneralInformation/403732
- Breaking Changes / Known Issues browser — https://supportcenter.devexpress.com/versionhistory
- Migrate .NET Framework WinForms apps to .NET — https://docs.devexpress.com/WindowsForms/405091

### Per-platform Troubleshooting and Upgrade Notes

- **Blazor** 
  - Upgrade to a New Version — https://docs.devexpress.com/Blazor/403265 
  - Troubleshooting index — https://docs.devexpress.com/Blazor/401608 
  - Rendering/cache/custom-theme issues — https://docs.devexpress.com/Blazor/403286 
  - CSS style migration example — https://github.com/DevExpress-Examples/blazor-style-migration
- **Web Reporting** 
  - Version Upgrade Guide (npm/NuGet version-match rule) — https://docs.devexpress.com/XtraReports/402395 
  - Troubleshooting — https://docs.devexpress.com/XtraReports/401726 
  - Application diagnostics — https://docs.devexpress.com/XtraReports/401687 
- **VS Report Designer troubleshooting** — https://docs.devexpress.com/XtraReports/403089
- **ASP.NET Core / DevExtreme-based controls** 
  - Troubleshooting index — https://docs.devexpress.com/AspNetCore/403828
  - DevExtreme per-framework migration guide — https://js.devexpress.com/Angular/Documentation/Guide/Common/Migrate_to_the_New_Version/ (equivalents exist for React, Vue, jQuery) 
  - DevExtreme CLI (codemods, prerequisites) — https://js.devexpress.com/Angular/Documentation/Guide/Common/DevExtreme_CLI/
- **ASP.NET Web Forms**
  - Post-update assembly conflicts — https://docs.devexpress.com/AspNet/403748 
  - Custom theme upgrade — https://docs.devexpress.com/ASPxThemeBuilder/17702
- **WinForms upgrade troubleshooting** (KB) —  https://supportcenter.devexpress.com/ticket/details/t972690 
- **WPF theme upgrade** — https://docs.devexpress.com/WpfThemeDesigner/118935
- **Localization Service** — https://docs.devexpress.com/GeneralInformation/16235 
- **Upgrade translations** — https://docs.devexpress.com/GeneralInformation/405953

**Framework layer:** 
- **GitHub Copilot modernization** — https://learn.microsoft.com/en-us/dotnet/core/porting/github-copilot-app-modernization/overview
