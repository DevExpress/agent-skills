# Getting Started — DevExpress WPF MVVM Framework (.NET Framework)

This guide covers setting up the DevExpress MVVM Framework in a **.NET Framework 4.6.2+** WPF project. The MVVM API itself is identical to the .NET 10+ build — only project setup (assembly references vs. NuGet) and the compile-time source generator installation differ. For .NET 10+, see [getting-started.md](getting-started.md).

## When to Use This Reference

Use this when you need to:
- Set up the MVVM Framework in a .NET Framework 4.6.2+ WPF project
- Know which DLL assemblies to reference (installer-based projects)
- Install the `[GenerateViewModel]` compile-time generator under .NET Framework — including the `LangVersion` setting that avoids CS8370 build errors
- Understand framework-specific constraints

## System Requirements

- .NET Framework 4.6.2 or later targeting Windows (`UseWPF` is implicit for .NET Framework WPF projects)
- Visual Studio 2022+
- For compile-time view-model generation: **C# 9+** (set `<LangVersion>9</LangVersion>` or later)
- DevExpress installation (Unified Component Installer) for assembly references, or DevExpress NuGet packages from nuget.org
- A valid DevExpress license

In an existing project, keep its target framework and DevExpress version. For a new .NET Framework project, target 4.6.2+ and use DevExpress `26.2.*`.

> Runtime POCO (`ViewModelSource.Create<T>()`), `ViewModelBase`, `BindableBase`, and the compile-time generator all work on every .NET Framework version that DevExpress v26.2 supports (4.6.2+). Only the compile-time generator needs C# 9+.

## Installation Option A: DevExpress Installer (assembly references)

After running the DevExpress installer, reference the assemblies from the local install folder (typically `C:\Program Files\DevExpress 26.2\Components\Bin\Framework\`):

| Assembly | Provides |
|----------|---------|
| `DevExpress.Data.v26.2.dll` | Core data layer (dependency) |
| `DevExpress.Mvvm.v26.2.dll` | `ViewModelBase`, `BindableBase`, `Messenger`, commands, `ISupportParameter` / `ISupportParentViewModel`, the predefined-service interfaces |
| `DevExpress.Xpf.Core.v26.2.dll` | WPF service implementations (`DXMessageBoxService`, `DialogService`, …), behaviors, and the `dxmvvm:` / `dx:` XAML namespaces |

For a pure-MVVM library that does not reference WPF controls, reference only `DevExpress.Mvvm.v26.2.dll` (+ `DevExpress.Data.v26.2.dll`).

## Installation Option B: NuGet

The same NuGet packages used on .NET work on .NET Framework:

```
Install-Package DevExpress.Wpf.Core
Install-Package DevExpress.Mvvm.CodeGenerators   # for compile-time [GenerateViewModel]
```

**All DevExpress packages in a project must share the same version.**

## Compile-Time Generator on .NET Framework

`[GenerateViewModel]` needs C# 9+, so set the language version explicitly in the project file:

```xml
<PropertyGroup>
  <LangVersion>9</LangVersion>
</PropertyGroup>
```

> **Set `LangVersion` first.** A .NET Framework project that does not specify the language version compiles as C# 7.3, and a project that references `DevExpress.Mvvm.CodeGenerators` then fails to build with **CS8370** errors — even if no class uses the generator.

Then install the `DevExpress.Mvvm.CodeGenerators` NuGet package in the project (`packages.config` or `PackageReference`), next to `DevExpress.Mvvm` / `DevExpress.Wpf.Core`.

> The v26.2 documentation no longer describes the older `PackageReference` workaround (removing the package and referencing a `DevExpress.Mvvm.CodeGenerators.XX.Y.Z.dll` downloaded from GitHub Releases as an `<Analyzer>`). Do not introduce it in new work; leave it in place only in an existing project where it already builds.

If C# 9 is unavailable in your toolchain, use **Runtime POCO** (`ViewModelSource.Create<T>()`) or `ViewModelBase` instead — both support older language versions and VB.NET.

## XAML Namespaces

Same as on .NET:

```xaml
xmlns:dxmvvm="http://schemas.devexpress.com/winfx/2008/xaml/mvvm"
xmlns:dx="http://schemas.devexpress.com/winfx/2008/xaml/core"
```

## First View Model

The view-model code is identical to the .NET guide. A compile-time view model:

```csharp
using DevExpress.Mvvm.CodeGenerators;

namespace MyApp.ViewModels {
    [GenerateViewModel]
    partial class MainViewModel {
        [GenerateProperty]
        string username = "";

        [GenerateProperty]
        string status = "";

        [GenerateCommand]
        void Login() => Status = $"Welcome, {Username}!";
        bool CanLogin() => !string.IsNullOrEmpty(Username);
    }
}
```

Bind it directly (compile-time view models are instantiated as plain classes — do **not** use `ViewModelSource`):

```xaml
<Window.DataContext>
    <vm:MainViewModel/>
</Window.DataContext>
```

For the runtime-POCO and `ViewModelBase` variants (which work without the generator), see [getting-started.md](getting-started.md) and [viewmodels.md](viewmodels.md).

## Supported .NET Framework Versions

| Framework | Runtime POCO / `ViewModelBase` / `BindableBase` | Compile-time `[GenerateViewModel]` |
|-----------|---|---|
| .NET Framework 4.6.2 / 4.7.x / 4.8 | Yes | Yes (with C# 9+) |

DevExpress v24.2 and later require .NET Framework 4.6.2 or later, so earlier .NET Framework versions are not listed.

## Troubleshooting

- **`[GenerateViewModel]` emits nothing** — `<LangVersion>9</LangVersion>` missing, or the `DevExpress.Mvvm.CodeGenerators` package isn't referenced by this project. Verify both.
- **CS8370 errors right after adding `DevExpress.Mvvm.CodeGenerators`** — the project has no `LangVersion`, so it compiles as C# 7.3. Set `<LangVersion>9</LangVersion>` (or higher).
- **`FileNotFoundException` for a DevExpress assembly** — assembly path/version mismatch; ensure every referenced `DevExpress.*` DLL is the same version and `Copy Local` is `true`.
- **`ViewModelSource.Create` throws "type must be public and not sealed"** — make the POCO class `public`, non-sealed, with `virtual` bindable properties.
- **License error at startup** — register the DevExpress license or run where the installer has activated it.

## What to Learn Next

- [getting-started.md](getting-started.md) — the .NET 10+ setup
- [viewmodels.md](viewmodels.md) — strategies, properties, commands, migration
- [services.md](services.md) — predefined services and how to call them
- [behaviors.md](behaviors.md) — `EventToCommand` and friends
- [viewmodel-communication.md](viewmodel-communication.md) — `ISupportParameter`, `ISupportParentViewModel`, `Messenger`
