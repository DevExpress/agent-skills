# Getting Started with XtraTabControl (.NET Framework 4.6.2+)

This guide is for **.NET Framework** projects. For .NET 10+, see [getting-started.md](getting-started.md). Once the project is configured, all `XtraTabControl` code (pages, headers, events, appearance) is identical on both platforms.

## System Requirements

- .NET Framework 4.6.2 or newer, targeting Windows
- Visual Studio 2022+
- DevExpress WinForms subscription with the [Unified Component Installer](https://www.devexpress.com/Products/Try/), or DevExpress NuGet packages from nuget.org
- A valid DevExpress license

In an existing project, keep its target framework and DevExpress version. For a new .NET Framework project, target 4.6.2+ and use DevExpress `26.2.*`.

## Install the NuGet Package

```powershell
# SDK-style project
dotnet add package DevExpress.Win.Navigation

# legacy packages.config project (Package Manager Console)
Install-Package DevExpress.Win.Navigation
```

> The DevExpress Unified Component Installer is only needed for the license and the local offline NuGet feed — the package is also on nuget.org. Do **not** hand-edit a non-SDK `.csproj` to add `<Reference>` entries and do **not** copy DevExpress DLLs with shell commands; that routinely leaves the project unable to build.

This package ships `DevExpress.XtraEditors.v<version>.dll`, which contains the `DevExpress.XtraTab` namespace (`XtraTabControl`, `XtraTabPage`, and `DevExpress.XtraTab.ViewInfo` / `DevExpress.XtraTab.Buttons`).

## Required Assemblies (Manual Reference)

If you reference assemblies directly (no NuGet, no installer), add references from `C:\Program Files\DevExpress {version}\Components\Bin\Framework\` (replace `<version>` with your DevExpress version, e.g., `26.2`):

- `DevExpress.Data.v<version>.dll`
- `DevExpress.Utils.v<version>.dll`
- `DevExpress.XtraEditors.v<version>.dll`

Prefer the NuGet package over manual references so all DevExpress assemblies stay on one version.

## Enable Skins at Startup

Enable skins once, before any form is shown, in `Program.Main`:

```csharp
static class Program {
    [STAThread]
    static void Main() {
        DevExpress.XtraEditors.WindowsFormsSettings.LoadApplicationSettings();
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        DevExpress.LookAndFeel.UserLookAndFeel.Default.SetSkinStyle("WXI");
        Application.Run(new MainForm());
    }
}
```

## Minimal Setup in Code

The control API is identical to the .NET 10+ guide:

```csharp
using DevExpress.XtraTab;
using DevExpress.XtraEditors;
using System.Drawing;
using System.Windows.Forms;

public partial class MainForm : XtraForm {
    public MainForm() {
        InitializeComponent();

        var tabControl = new XtraTabControl { Dock = DockStyle.Fill };
        Controls.Add(tabControl);

        var page1 = new XtraTabPage { Text = "Page 1" };
        page1.Controls.Add(new SimpleButton {
            Text = "Button #1", Size = new Size(160, 32), Location = new Point(12, 12)
        });
        var page2 = new XtraTabPage { Text = "Page 2" };

        tabControl.TabPages.AddRange(new[] { page1, page2 });
    }
}
```

## .NET Framework–Specific Gotchas

- **Platform architecture**: 64-bit .NET Framework targets need 64-bit DevExpress assemblies — they ship in the same location.
- **MSBuild Targets**: The installer path registers MSBuild `.targets` files that resolve version-specific assembly references (for example, `DevExpress.XtraEditors.v26.2.dll`) automatically. Without the installer (NuGet only), make sure project references use real version strings.
- **License file**: .NET Framework projects must include the `licenses.licx` file in the project (the installer adds it automatically). NuGet-only projects need to add it manually — see the DevExpress licensing documentation.

## What to Learn Next

The remaining references in this skill ([pages-and-content.md](pages-and-content.md), [headers-and-layout.md](headers-and-layout.md), [events-and-closing.md](events-and-closing.md), [appearance-and-customization.md](appearance-and-customization.md)) apply identically to both .NET and .NET Framework once the project is configured.

## Source Material

- [XtraTabControl](https://docs.devexpress.com/content/WindowsForms/DevExpress.XtraTab.XtraTabControl?md=true) — `XtraTabControl` class reference
- [XtraTabPage](https://docs.devexpress.com/content/WindowsForms/DevExpress.XtraTab.XtraTabPage?md=true) — `XtraTabPage` class reference
