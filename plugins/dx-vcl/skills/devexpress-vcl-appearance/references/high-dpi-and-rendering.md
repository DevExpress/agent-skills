# High DPI, Adaptive Scaling, and Render Modes

Checklist for a DPI-aware app in mixed-DPI multi-monitor setups: **Per Monitor v2** + DevExpress form
classes + **SVG glyphs** (`devexpress-vcl-icon-library` skill) + **vector skins**
([catalog](predefined-options-catalog.md#built-in-skins)) + `TdxLayoutControl` as the form container.

## When You Need This

- Per Monitor v2, blurry UI, DevExpress base forms, GDI/GDI+/DirectX render modes

**Fixing blurry or badly scaled UI — do both steps:**

1. Set **Per Monitor v2** in the project file ([below](#per-monitor-dpi-awareness)).
2. Change every form that derives from `TForm` to `TdxForm` ([below](#use-devexpress-form-classes-as-the-form-ancestor)):
   the class declaration, `dxForms` in `uses` (C++: `#include "dxForms.hpp"` in the header and
   `#pragma link "dxForms"` in the `.cpp`), and in C++ also the constructor's base initializer
   (`: TdxForm(Owner)`). The `.dfm` needs no change.

## Per-Monitor DPI Awareness

The process DPI awareness mode is set in the project file (`.dproj`/`.cbproj`), not in code or a `.dfm`. It
must be **Per Monitor v2** (`TdxProcessDpiAwareness.pdaPerMonitorDpiAwareV2`, unit `dxDPIAwareUtils`):
`<AppDPIAwarenessMode>PerMonitorV2</AppDPIAwarenessMode>`. Change every existing `AppDPIAwarenessMode`
element (project files usually have one per configuration/platform group, e.g. `Cfg_1_Win32`, `Cfg_2_Win32`); if
there is none, add it to the `Base_Win32` and `Base_Win64` property groups. The element applies to the generated
manifest (`<Manifest_File>$(BDS)\bin\default_app.manifest</Manifest_File>`); a project with its own manifest file
takes the mode from that file's `dpiAwareness` element. Do not call `dxSetProcessDpiAwareness` in the
application instead — the DevExpress docs forbid it.

> **Never use GDI Scaled** (`pdaUnawareGdiScaled`) with DevExpress components — it conflicts with
> DevExpress scaling and disables DirectX rendering.

## Use DevExpress Form Classes as the Form Ancestor

RAD Studio versions implement DPI awareness differently for `TForm`; derive every form from a DevExpress
class for consistent behavior (all built-in DevExpress dialogs derive from `TdxForm`).

| Class | Unit | Use for |
|---|---|---|
| `TdxForm` | `dxForms` | Default `TForm` replacement — any simple form/dialog. |
| `TdxSkinForm` | `dxSkinsForm` | A form that overrides the global `FormCorners`/`ShowFormShadow` (for example, a splash screen). |
| `TdxFluentDesignForm` | `dxSkinsFluentDesignForm` | Fluent Design applications. |
| `TdxRibbonForm` | `dxRibbonForm` | Ribbon UI main form (Ribbon in the title bar); in MDI apps the child forms must be `TdxRibbonForm` too. Whenever a form becomes a `TdxRibbonForm`, also set `DisableAero := True` in its `FormCreate` (public, so code only; add the handler and `OnCreate = FormCreate` to the `.dfm` if missing) and `SupportNonClientDrawing = True` on its Ribbon; otherwise Windows keeps drawing its own title bar. |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxForms;  // TdxForm

type
  TMyForm = class(TdxForm)
  end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxForms.hpp"  // TdxForm (header)

class TMyForm : public TdxForm
{
public:
  __fastcall TMyForm(TComponent *Owner);
};

// .cpp
#pragma link "dxForms"
__fastcall TMyForm::TMyForm(TComponent *Owner) : TdxForm(Owner) {}
```

***

## Vector Skins and Layout

Vector skins draw elements as SVG primitives (sharp at any DPI, palette-capable); raster skins stretch
bitmaps and blur. Layout groups/items of `TdxLayoutControl` rescale on DPI changes and keep relative
sizes when a skin switch changes control dimensions (Layout Control details: the DevExpress Documentation MCP).

## DirectX / GDI Render Modes

Most controls use the **standard** technique (GDI + GDI+ canvases) — always GDI mode, `OnCustomDraw~`
events available. Only these controls use the **universal rendering technique** and can switch modes; they
have **no** `OnCustomDraw~` events (appearance only via skins and public API):

- `TdxChartControl`; `TdxGanttControl`
- `TdxListViewControl`, `TdxGalleryControl`, `TdxColorGallery`, `TdxDBColorGallery`
- `TdxTileControl`, `TdxTileBar`

| Mode | Notes |
|---|---|
| `rmDirectX` | Direct2D on a Direct3D context; best with a discrete GPU for many images/text/transparency/animation on 4K+ displays. Needs Windows 7 Platform Update (DirectX 11)+; unavailable in GDI Scaled mode; `TcxControl.Transparent` has no effect. |
| `rmGDIPlus` | GDI+ only; antialiased primitives; can be slower than GDI without semitransparent shapes. |
| `rmGDI` | Basic mode. |
| `rmDefault` | Property default: controller → `cxDefaultLookAndFeelRenderMode` constant; control → global setting. |

The control-level `LookAndFeel.RenderMode` overrides the global one.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSkinsForm, dxChartControl, cxLookAndFeels;  // cxLookAndFeels: TdxRenderMode (rmDirectX)
// ...
dxSkinController1.RenderMode := rmDirectX;              // application-wide
dxChartControl1.LookAndFeel.RenderMode := rmDirectX;    // one control
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSkinsForm.hpp"
#include "dxChartControl.hpp"
#include "cxLookAndFeels.hpp"
// ...
dxSkinController1->RenderMode = rmDirectX;
dxChartControl1->LookAndFeel->RenderMode = rmDirectX;
```

***

Without a skin controller, set the global mode through `RootLookAndFeel.RenderMode` (function `RootLookAndFeel`, unit `cxLookAndFeels`); a fixed
application-wide mode can also go into Project Settings (`RenderMode`, [project-settings-files.md](project-settings-files.md)).
Before offering or forcing `rmDirectX`, check `IsDirectD2Available` (unit `dxDirectX.D2D.Types`) and fall
back to `rmGDIPlus`/`rmDefault` when it returns `False`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxLookAndFeels, dxDirectX.D2D.Types;
// ...
if IsDirectD2Available then
  RootLookAndFeel.RenderMode := rmDirectX;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxLookAndFeels.hpp"
#include "dxDirectX.D2D.Types.hpp"
// ...
if (IsDirectD2Available())
  RootLookAndFeel()->RenderMode = rmDirectX;
```

***

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Blurry only on the high-DPI monitor | GDI Scaled mode, raster skin, or bitmap glyphs | Per Monitor v2; vector skin; SVG glyphs |
| Forms scale differently per RAD Studio version | Forms derive from `TForm` | Derive from `TdxForm` (or a specific DevExpress form class) |
| Render mode change has no visible effect | No universal-rendering control, or GDI Scaled mode | Check the control list above and the DPI mode |
| Chart/Tile/Gallery/Gantt has no `OnCustomDraw` event | Universal rendering technique | Use skins and the control's appearance API |
