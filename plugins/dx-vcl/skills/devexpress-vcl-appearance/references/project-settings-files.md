# DevExpress Project Settings Files (v26.1)

A fixed application-wide skin in a VCL application is set in two project files, not with a
`TdxSkinController`: the `<Project>.dxsettings` file and the `<Project>.dxSettings` unit generated from it. Write
both, with the same values. A `TdxSkinController` is only for a skin that changes at run time
([skins-and-palettes.md](skins-and-palettes.md#the-skin-controller)).

Complete working set (skin `WXICompact`, palette `Default`, project `Project1`):
[examples/Project1.dxsettings](../examples/Project1.dxsettings),
[examples/Project1.dxSettings.pas](../examples/Project1.dxSettings.pas),
[examples/Project1.dxSettings.cpp](../examples/Project1.dxSettings.cpp).

## When You Need This

- The fixed app-wide skin, palette, Light Style, Touch Mode, render modes in `<Project>.dxsettings` + unit

## Files and Project Registration

| File | Location / registration |
|---|---|
| `<Project>.dxsettings` | Next to the project file. Not listed in the `.dproj`/`.cbproj`. Older projects may have `<Project>.skincfg` instead (legacy INI format) |
| `<Project>.dxSettings.pas` (Delphi) | `.dpr` `uses`: `Project1.dxSettings in 'Project1.dxSettings.pas',` and `.dproj`: `<DCCReference Include="Project1.dxSettings.pas"/>` in the item group with the other `DCCReference` lines |
| `<Project>.dxSettings.cpp` (C++Builder) | `.cbproj`: `<CppCompile Include="Project1.dxSettings.cpp"><BuildOrder>N</BuildOrder></CppCompile>` (`N` = next free build order); no header file. The unit links `dxSkinsCore`/`dxSkinsForm`, which come from `dxSkinsCoreRS<NN>.lib`: if the `.cbproj` `<AllPackageLibs>` does not list it, add it with the same `RS<NN>` suffix as the other DevExpress libraries there (otherwise the link fails: `Could not locate the file 'dxSkinsForm.o'`). The `dxSkin<Name>.hpp` headers link their own skin libraries |

`<Project>` is the project file name without extension, so the unit name contains a dot
(`unit Project1.dxSettings;`). Use these files only in a **VCL application** project: the IDE removes the unit
from DLL, package (BPL), and console projects. There, apply the skin with a `TdxSkinController`
([Quick Start](../SKILL.md#quick-start--switch-the-skin-in-code)).

## The `.dxsettings` File

UTF-8 XML, tab-indented, one top-level element per settings group. The appearance group:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Appearance>
	<Version>1.0.0</Version>
	<Enabled>true</Enabled>
	<ShowNotifications>true</ShowNotifications>
	<Kind>2</Kind>
	<NativeStyle>false</NativeStyle>
	<ScrollbarMode>0</ScrollbarMode>
	<ScrollMode>0</ScrollMode>
	<SkinName>WXICompact</SkinName>
	<RenderMode>0</RenderMode>
	<TouchMode>false</TouchMode>
	<FormCorners>0</FormCorners>
	<SkinPaletteName>Default</SkinPaletteName>
	<ShowFormShadow>2</ShowFormShadow>
	<UseSkins>true</UseSkins>
	<UseImageSet>0</UseImageSet>
	<UseSkinsInPopupMenus>true</UseSkinsInPopupMenus>
	<LightStyleMode>3</LightStyleMode>
	<UseGlobalSkin>true</UseGlobalSkin>
	<Skins>
		<dxSkinBasic>false</dxSkinBasic>
		...
		<dxSkinWXI>true</dxSkinWXI>
		...
	</Skins>
</Appearance>
```

- Booleans are `true`/`false`; enumerations are **ordinal numbers**, not identifiers.
- `<Skins>` has one element per skin unit of the VCL Skin Library — all 57, as in the example file. `true`
  includes the skin (its unit is linked), `false` excludes it. A missing element makes the IDE ask the developer
  about "new skins" on the next compile, so always write the complete list.
- Other top-level groups (for example, splash forms or reports AI settings written by other DevExpress
  packages) may follow `</Appearance>`. Keep them unchanged.

| Element | Type (ordinals) | Statement in the unit |
|---|---|---|
| `Version`, `Enabled`, `ShowNotifications` | `1.0.0`, `true`, `true` | none (IDE state) |
| `Kind` | `TcxLookAndFeelKind`: 0 `lfFlat`, 1 `lfStandard`, 2 `lfUltraFlat`, 3 `lfOffice11` | `ARoot.Kind := lfUltraFlat;` |
| `NativeStyle` | Boolean — must be `false` for any skin to apply | `ARoot.NativeStyle := False;` |
| `ScrollbarMode` | `TdxScrollbarMode`: 0 `sbmDefault`, 1 `sbmTouch`, 2 `sbmClassic`, 3 `sbmHybrid` | `ARoot.ScrollbarMode := sbmDefault;` |
| `ScrollMode` | `TdxScrollMode`: 0 `scmDefault`, 1 `scmClassic`, 2 `scmSmooth` | `ARoot.ScrollMode := scmDefault;` |
| `SkinName` | string ([catalog](predefined-options-catalog.md#built-in-skins)) | `ARoot.SkinName := 'WXICompact';` |
| `RenderMode` | `TdxRenderMode`: 0 `rmDefault`, 1 `rmGDI`, 2 `rmDirectX`, 3 `rmGDIPlus` | `ARoot.RenderMode := rmDefault;` |
| `TouchMode` | Boolean | `ARoot.TouchMode := False;` |
| `FormCorners` | `TdxFormCorners`: 0 `fcDefault`, 1 `fcRectangular`, 2 `fcRounded`, 3 `fcSmallRounded` | `ARoot.FormCorners := fcDefault;` |
| `SkinPaletteName` | string ([catalog](predefined-options-catalog.md#color-palettes)); `Default` for raster skins | `ARoot.SkinPaletteName := 'Default';` |
| `ShowFormShadow` | `TdxDefaultBoolean`: 0 `bFalse`, 1 `bTrue`, 2 `bDefault` | `ARoot.ShowFormShadow := bDefault;` |
| `UseSkins` | Boolean | `ARoot.UseSkins := True;` |
| `UseImageSet` | `TdxSkinImageSet`: 0 `imsDefault`, 1 `imsOriginal`, 2 `imsAlternate` | `ARoot.UseImageSet := TdxSkinImageSet.imsDefault;` |
| `UseSkinsInPopupMenus` | Boolean | `ARoot.UseSkinsInPopupMenus := True;` |
| `LightStyleMode` | `TcxLightStyleMode`: 0 `lsmNone`, 1 `lsmWithPaddings`, 2 `lsmWithoutPaddings`, 3 `lsmOnlyBorders`, 4 `lsmCustom` | `TdxVisualRefinements.LightStyleMode := lsmOnlyBorders;` (in `LoadAppearance`) |
| `UseGlobalSkin` | Boolean — whether the Ribbon, Bar Manager, Layout Control, and similar controls follow the global skin ([Per-Control](per-control-appearance.md)) | `ARoot.UseGlobalSkin := True;` |
| `Skins/<unit>` | Boolean | `true` → the unit is in `uses` |

The example values are the defaults of a new project, except `NativeStyle` (`false` so that the skin applies).

## The `<Project>.dxSettings` Unit

The IDE regenerates it from the `.dxsettings` file whenever the developer changes DevExpress settings in the IDE,
so a value that is only in the unit is lost, and a value only in the `.dxsettings` file has no effect on a
command-line build. Its parts (see the example files):

- **`uses`**: `Winapi.Windows`, `System.SysUtils`, `System.Classes`, `Vcl.Themes`, `dxCore`, `cxLookAndFeels`,
  `dxSkinsCore`, `dxSkinsForm`, then the `dxSkin<Name>` unit of every skin that is `true` under `<Skins>`.
  C++: `#include "<unit>.hpp"` plus `#pragma link "<unit>"` for each (no `Winapi.Windows`, `System.Classes`, `dxCore`).
- **`LoadAppearanceToRootLookAndFeel`**: one assignment per element in the table above, in that order.
- **`LoadAppearance`**: sets `cxProjectSettingsAreOverriding` and `cxCanUseSkinsWithoutSkinController`, applies
  the values to `TcxRootLookAndFeel.Instance` inside `BeginUpdate`/`EndUpdate`, then sets `LightStyleMode`.
- **`Initialize`** is chained into `System.InitProc`, so the settings apply in `Application.Initialize`,
  before any form is created. No form or `.dfm` change is needed.

Edit only these parts. Code that other settings groups add to the unit (splash forms, for example) stays as is.

## Apply or Change the Fixed Skin

1. **Find the files**: `<Project>.dxsettings` and `<Project>.dxSettings.pas`/`.cpp` next to the project file.
2. **Files exist**: in **both** files, set `SkinName` and `SkinPaletteName` (and `NativeStyle` = `false`). Set the
   new skin's `<Skins>` element to `true` and add its unit to the unit's `uses` (C++: `#include` and
   `#pragma link`). Leave the previous skin included unless the developer wants it removed. Change other
   values the same way: element and matching statement together.
3. **No files, VCL application**: copy the three example files, rename `Project1` to the project name in the
   file names and in `unit Project1.dxSettings;`, set the values, and register the unit in the project
   ([above](#files-and-project-registration)). Do not add a `TdxSkinController` or `dxSkin<Name>` units to forms.
4. **The project already applies a fixed skin through a `TdxSkinController`**: ask before replacing it. To replace
   it, remove the controller's `.dfm` block, its form field, and the skin code in `FormCreate`, then write the files.
5. **Build and run** — verify the form ([Constraints](../SKILL.md#constraints--rules), rule 8). To confirm the skin at run
   time, read `TcxRootLookAndFeel.Instance.SkinName` or a control's `LookAndFeel.Painter.LookAndFeelName`.

**Runtime switching on top of the files**: one `TdxSkinController` on the main form, skin set in code after the
form loads (`FormCreate` or later): the settings override a controller's `.dfm` skin values while forms load. A
skin that is `true` under `<Skins>` needs no extra unit; add the `dxSkin<Name>` unit for any other skin.
