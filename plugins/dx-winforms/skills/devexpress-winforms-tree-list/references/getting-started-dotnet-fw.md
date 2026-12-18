# Getting Started with the DevExpress WinForms TreeList (.NET Framework 4.6.2+)

This guide is for **.NET Framework** projects. For .NET 10+, see [getting-started.md](getting-started.md). Once the project is configured, every other reference in this skill applies identically to both target frameworks.

## System Requirements

- .NET Framework 4.6.2 or newer (Windows)
- Visual Studio 2022+
- DevExpress WinForms subscription via the [Unified Component Installer](https://www.devexpress.com/Products/Try/), or DevExpress packages from nuget.org
- A valid DevExpress license

In an existing project, keep its target framework and DevExpress version. For a new .NET Framework project, target 4.6.2+ and use DevExpress `26.2.*`.

## Install the NuGet Package

```powershell
# SDK-style project
dotnet add package DevExpress.Win.TreeList

# legacy packages.config project (Package Manager Console)
Install-Package DevExpress.Win.TreeList
```

> The DevExpress Unified Component Installer is only needed for the license and the local offline NuGet feed — the package is also on nuget.org. Do **not** hand-edit a non-SDK `.csproj` to add `<Reference>` entries and do **not** copy DevExpress DLLs with shell commands; that routinely leaves the project unable to build.

## Setup (.NET Framework)

The control, its columns, and its in-place editors are declared exactly as on .NET 10+ — see [Minimal Bound Example](#minimal-bound-example) below and [getting-started.md](getting-started.md).

> **Typed DataSets** are available in .NET Framework projects (they are *not* in .NET SDK projects) — convenient when binding to a database.

## Required Assemblies (Manual Reference)

Prefer the NuGet package (it pulls all dependencies). If you reference assemblies directly, add (replace `26.2` with your version):

- `DevExpress.XtraTreeList.v26.2.dll` (the control)
- `DevExpress.XtraEditors.v26.2.dll`, `DevExpress.Utils.v26.2.dll`, `DevExpress.Data.v26.2.dll` (core dependencies)
- `DevExpress.Printing.v26.2.Core.dll` (only for print / export)

## Minimal Bound Example

The snippet below is condensed (control created in the constructor) to show the binding fields only. **For a designer-backed form, declare the `TreeList`, its columns, and editors in `InitializeComponent()` in `MainForm.Designer.cs`** so the form stays editable in the WinForms designer — `.NET Framework` projects serialize the designer file exactly the same way as SDK-style projects. See the worked [`.Designer.cs` example in getting-started.md](getting-started.md#authoring-the-designercs-file).

```csharp
using DevExpress.XtraTreeList;
using DevExpress.XtraEditors;
using System.Windows.Forms;

public partial class MainForm : XtraForm {
    public MainForm() {
        InitializeComponent();                  // designer-backed form: control + columns live here
        treeList.DataSource = GetData();        // any IList / BindingList / DataTable
        treeList.ExpandAll();
    }
}
```

See [getting-started.md](getting-started.md) for the full data model and the full designer-file split, and [data-binding.md](data-binding.md) for bound/unbound/dynamic modes.
