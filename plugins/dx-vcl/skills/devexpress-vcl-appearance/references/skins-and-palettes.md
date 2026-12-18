# Skins and Palettes

Application-wide appearance through the DevExpress Skin Engine. A fixed skin goes into the Project Settings
files ([project-settings-files.md](project-settings-files.md)); the skin controller below is for switching at
runtime. Skin units rule and the basic switching code: [SKILL.md](../SKILL.md#quick-start--switch-the-skin-in-code).

## When You Need This

- Runtime switching with `TdxSkinController`
- Palettes
- Global options
- Excluding forms/controls
- VCL Styles

## The Skin Controller

`TdxSkinController` (unit `dxSkinsForm`) manages global look & feel at run time. Use **exactly one**,
on the main form — never on child forms/frames; all instances share one global state
(`dxSkinControllersList`, `RootLookAndFeel`).

Members (implemented in `TcxCustomLookAndFeelController`, unit `cxLookAndFeels`, and published on `TdxSkinController`;
the deprecated `TcxLookAndFeelController` publishes only `Kind`, `NativeStyle`, `RenderMode`, `ScrollbarMode`,
`ScrollMode`, `SkinName`, `TouchMode` — `SkinPaletteName = …` on it fails to load from a `.dfm`):

| Member | Type / values | Description |
|---|---|---|
| `NativeStyle` | `Boolean` | `True` = OS-native drawing; all skin/palette settings ignored. Default `True` in a standard installation (`USENATIVELOOKANDFEELASDEFAULT`), so set it to `False` explicitly. |
| `UseSkins` | `Boolean` | Enables the skin engine. |
| `SkinName` | `string` | Active skin ([catalog](predefined-options-catalog.md#built-in-skins)). |
| `SkinPaletteName` | `string` | Palette of the active **vector** skin; raster skins always use `'Default'` (`sdxDefaultColorPaletteName`). |
| `SetSkin(ASkinName, ASkinPaletteName = '')` | `TdxSkinController` | Sets both. Omitted palette (or `SkinName :=` alone): the current palette is kept if the new skin has one with that name, otherwise `'Default'`. An unknown palette name also falls back to `'Default'`. |
| `UseSkinsInPopupMenus` | `Boolean` | Whether the skin affects pop-up menus. |
| `FormCorners` | `TdxFormCorners`: `fcDefault`/`fcRectangular`/`fcRounded`/`fcSmallRounded` | Corner shape of skinned forms. |
| `ShowFormShadow` | `TdxDefaultBoolean` | Shadow of skinned forms (none if `BorderStyle = bsNone`). |
| `RenderMode` | `TdxRenderMode`: `rmDefault`/`rmGDI`/`rmGDIPlus`/`rmDirectX` | Global render mode — [High DPI & Rendering](high-dpi-and-rendering.md#directx--gdi-render-modes). |
| `ScrollMode` | `TdxScrollMode`: `scmDefault`/`scmClassic`/`scmSmooth` | Default scrolling mode. |
| `ScrollbarMode` | `TdxScrollbarMode`: `sbmDefault`/`sbmClassic`/`sbmTouch`/`sbmHybrid` | Default scrollbar type. |
| `TouchMode` | `Boolean` | Touch-optimized UI. |
| `BeginUpdate`/`EndUpdate`, `Reset` | | Batch changes; restore defaults. |
| `Refresh`, `GetFormSkin(AForm, var ASkinName): Boolean` (class function) | `TdxSkinController` | Redraw skinned forms/controls; returns whether a form is skinned and its skin name. |

## Discover Palette Names at Run Time

Palettes are skin-specific. `PopulateSkinColorPalettes` (class method) lists those of the **active** skin,
sorted alphabetically (`'Default'` is somewhere in the list, not first; a raster skin returns only
`'Default'`); to offer palettes for another skin, set `SkinName` first. Names per skin:
[catalog](predefined-options-catalog.md#color-palettes).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSkinsForm, cxDropDownEdit;  // TcxComboBox
// ...
cxComboBox1.Properties.Items.Clear;
TdxSkinController.PopulateSkinColorPalettes(cxComboBox1.Properties.Items);
cxComboBox1.ItemIndex := cxComboBox1.Properties.Items.IndexOf(dxSkinController1.SkinPaletteName);
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSkinsForm.hpp"
#include "cxDropDownEdit.hpp"  // TcxComboBox
#pragma link "cxDropDownEdit"
// ...
cxComboBox1->Properties->Items->Clear();
TdxSkinController::PopulateSkinColorPalettes(cxComboBox1->Properties->Items);
cxComboBox1->ItemIndex = cxComboBox1->Properties->Items->IndexOf(dxSkinController1->SkinPaletteName);
```

***

**Read back the active skin** (for example, to verify a change): `RootLookAndFeel.SkinName`, or the painter
itself — `RootLookAndFeel.Painter.GetPainterData(ASkinInfo)` returns `False` for a non-skin look and
otherwise `ASkinInfo.Skin.Name` (`TdxSkinInfo`, unit `dxSkinInfo`; [snippet](custom-skins-and-skin-editor.md#show-skin-display-names)).
The same works per control: `cxButton1.LookAndFeel.Painter`. For a form: `TdxSkinController.GetFormSkin(Form1, ASkinName)`.

## DevExpress Project Settings

The v26.1 mechanism for an application-wide skin that does not change at runtime (the v26.1 docs call it
*DevExpress Application Settings*): `<Project>.dxsettings` plus the generated `<Project>.dxSettings.pas`/`.cpp`
unit, which applies the skin, palette, `NativeStyle`, Light Style, Touch Mode, scrollbar/render modes, form corners
and shadow, and `UseGlobalSkin` at startup. Format, example files, and how to create or change them:
[project-settings-files.md](project-settings-files.md).

- **Detect** them before any skin change: `<Project>.dxSettings.pas`/`.cpp` next to the project file. Its
  `uses` is the list of skins the project already links.
- **Runtime switching on top of Project Settings**: one `TdxSkinController`, skin set in code. Project
  Settings override the controller's `.dfm` skin values during form loading, so call `SetSkin` after the form
  loads (for example, in `FormCreate` or later). A skin the unit's `uses` lists needs no extra unit; add the
  `dxSkin<Name>` unit only for other skins.
- **DLL, BPL, or console project**: Project Settings are not possible. Use the controller with the skin units
  in `uses` ([Quick Start](../SKILL.md#quick-start--switch-the-skin-in-code)).

## Light Style and Fading

- `TdxVisualRefinements.ApplyLightStyle(AUsePaddingForStandaloneEditors = False)` (class method, unit
  `cxLookAndFeels`) — removes double/thick borders and adds cell/header padding in supported controls.
  Call before `Application.Initialize` in the project source (Delphi `.dpr` / C++ `_tWinMain`):
  `TdxVisualRefinements.ApplyLightStyle(True);` / `TdxVisualRefinements::ApplyLightStyle(true);`.
  Class members (all `class` properties/procedures of `TdxVisualRefinements`):

  | Member | Type / effect |
  |---|---|
  | `Padding`, `HeaderPadding` | `TdxPadding` (record, unit `cxGeometry`, re-declared in `cxLookAndFeels`; fields `Left`/`Top`/`Right`/`Bottom: Integer`) — extra cell / header padding at 96 DPI, scaled automatically. Not an `Integer`: assign a `TRect` (implicit conversion), e.g. `TdxVisualRefinements.Padding := Rect(2, 2, 2, 2);` (`Rect` needs `System.Types` in `uses`); reset with `TdxPadding.Null`. C++: fill a `TdxPadding` variable's fields and assign it |
  | `UsePaddingForStandaloneEditors` | `Boolean` — `Padding` also applies to standalone editors (`ApplyLightStyle(True)` sets it) |
  | `LightBorders` | `Boolean` — one-pixel borders |
  | `UseEnabledSkinPaletteForSVG`, `UseDisabledSkinPaletteForSVG` | `Boolean` — SVG recoloring by the palette, application-wide ([icon-library-and-svg.md](icon-library-and-svg.md)) |
  | `ApplyLightStyle(AUsePaddingForStandaloneEditors = False)`, `Reset`, `BeginUpdate`/`EndUpdate` | Turn Light Style on (borders + paddings) / back to zero / batch several changes into one redraw |

  Cell/header paddings affect only the Data Grid and Vertical Grid; all refinements are ignored while the `WXI`
  or `WXICompact` skin is active. Verified sequence in the project source:
  `TdxVisualRefinements.ApplyLightStyle(True); TdxVisualRefinements.Padding := Rect(2, 2, 2, 2);`.
- Light borders only (no padding): `TdxVisualRefinements.LightBorders := True;` (C++:
  `TdxVisualRefinements::LightBorders = true;`) — the same state as Project Settings `LightStyleMode` =
  `lsmOnlyBorders` ([project-settings-files.md](project-settings-files.md)). The DevExpress demos set it in the
  main form's `FormCreate`; `TdxVisualRefinements.Reset` turns off borders and padding.
- **Fading animation** (hover fade-in/out of scrollbars, editor buttons, Ribbon/bar items, `TcxButton`)
  is built in when a skin, native style, or Ribbon color scheme is active and the element is not
  custom-drawn. Tune speed via the `dxFadeInDefaultAnimationFrameCount`, `dxFadeInDefaultAnimationFrameDelay`,
  `dxFadeOutDefaultAnimationFrameCount`, `dxFadeOutDefaultAnimationFrameDelay` constants (unit `dxFading`);
  `dxFader` returns the `TdxFader` controller object.

## Exclude Forms and Controls from Skinning

The controller also skins standard `TPanel`, `TFrame`, `TButton`, `TCheckBox`, `TDBCheckBox`,
`TRadioButton` (prefer DevExpress counterparts) — including those inside third-party components.

| Goal | API |
|---|---|
| Never skin certain form classes | `TdxSkinIgnoredFormList.Add(AClass, AIncludeDescendants = True)` / `Remove` / `Clear` / `AddClassName` (class methods; list is prepopulated with known third-party forms) |
| Different skin, or no skin, per form | `OnSkinForm(Sender; AForm: TCustomForm; var ASkinName: string; var UseSkin: Boolean)` — affects the form and its standard controls only |
| Skip individual standard controls | `OnSkinControl(Sender; AControl: TWinControl; var UseSkin: Boolean)` |

Call `Refresh` after changing conditions used in these handlers.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxSkinsForm;
// At startup: never skin TMyFormClass1 (False = descendants are still skinned)
TdxSkinIgnoredFormList.Add(TMyFormClass1, False);

procedure TMyForm.dxSkinController1SkinControl(Sender: TObject;
  AControl: TWinControl; var UseSkin: Boolean);
begin
  if AControl.ClassType = TButton then
    UseSkin := False;  // leave standard buttons unskinned
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSkinsForm.hpp"
// ...
TdxSkinIgnoredFormList::Add(__classid(TMyFormClass1), false);

void __fastcall TMyForm::dxSkinController1SkinControl(TObject *Sender,
  TWinControl *AControl, bool &UseSkin)
{
  if (AControl->ClassType() == __classid(TButton))
    UseSkin = false;
}
```

***

## VCL Styles Incompatibility

Embarcadero **VCL Styles** and DevExpress skins use different rendering mechanisms and are not
compatible — do not enable VCL Styles in a project with DevExpress controls; use skins only.
