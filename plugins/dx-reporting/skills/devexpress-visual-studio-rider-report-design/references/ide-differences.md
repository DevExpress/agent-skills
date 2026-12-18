# Report Designer IDE Differences

DevExpress XtraReport code-behind (`.Designer.cs`) works with both the Visual Studio and JetBrains Rider Report Designers. The serialization format, `InitializeComponent()` contract, and all code patterns in this skill are identical for both IDEs.

## IDE Support Matrix

| Feature | Visual Studio | JetBrains Rider |
|---|---|---|
| OS | Windows only | Windows only |
| Custom controls in toolbox | ✅ | ❌ |
| Report Design Analyzer| ✅ | ✅ |
| Built-in AI assistance | ✅ | ❌ |
| Reflects code changes without reopening | ✅ | ❌ |

## JetBrains Rider: Reopen to Reflect Changes

After editing a `.Designer.cs` file, you must **close and reopen the report** in the Rider designer for changes to appear. This is a Rider limitation shared with its WinForms designer — not a DevExpress limitation.

## JetBrains Rider: No Custom Control Support

Custom `XRControl` subclasses cannot be rendered or placed in the Rider designer toolbox. Use standard DevExpress controls (`XRLabel`, `XRTable`, `XRPictureBox`, etc.) for designer-visible layouts. Custom controls added in code still render correctly at runtime.

## JetBrains Rider: Report Design Analyzer

The Report Design Analyzer flags layout, creation, script, export, and accessibility issues (errors, warnings, and information messages).

Recent versions of the Rider plugin display these issues on the **Report Designer** tab of the **Problems** tool window (**View** | **Tool Windows** | **Problems**, or the bell icon in the report status bar). Each message has a **Code** (the same codes as the Visual Studio Error List), a **Description** with fix recommendations, and a **Source** (the control or script). Accessibility messages are hidden by default.

If the Report Designer tab does not appear in the Problems tool window when the Report Designer is open, the installed plugin version does not include the Analyzer. Run the application to verify layout correctness.

Details: [Report Designer for JetBrains Rider - User Interface](https://docs.devexpress.com/XtraReports/405681).

## JetBrains Rider: Setup

The designer is the **DevExpress Report Designer** plugin from the JetBrains Marketplace. It also requires DevExpress components installed with the DevExpress Unified Component Installer, and runs on Windows only (it is based on the WinForms End-User Report Designer). Supported Rider versions depend on the DevExpress version: see [Report Designer for JetBrains Rider](https://docs.devexpress.com/XtraReports/405659).

## Visual Studio Report Designer Troubleshooting

If your report won't open or displays incorrectly in the Visual Studio designer, consult:

- [Report Designer Errors](https://docs.devexpress.com/content/XtraReports/403089/report-designer-ides/report-designer-for-visual-studio/report-designer-errors?v=26.1&md=true)
- [Error List Panel (errors, warnings, information messages)](https://docs.devexpress.com/content/XtraReports/403060/report-designer-ides/report-designer-for-visual-studio/dock-panels/error-list/errors-warnings-and-information-messages?v=26.1&md=true)
