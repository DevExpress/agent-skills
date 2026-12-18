# Troubleshooting — DevExpress VCL Appearance

Symptoms, causes, and fixes for skins, palettes, Project Settings, SVG colors, and high-DPI problems.

## When You Need This

- Fix a skin or palette that has no effect, is ignored at startup, or is not applied to one control or form
- Fix wrong SVG icon colors, blurry high-DPI UI, a custom skin that is not applied, or a handler that never runs

| Symptom | Cause | Fix |
|---|---|---|
| Skin/palette change has no effect | `NativeStyle = True` or `UseSkins = False` | `NativeStyle := False`, `UseSkins := True` |
| Valid built-in `SkinName` renders nothing different | Skin's `dxSkin<Name>` unit not linked | Add the unit ([rule above](../SKILL.md#every-skin-needs-its-registration-unit-easy-to-miss)) |
| Skin changed in `<Project>.dxsettings` has no effect in the built application | The `<Project>.dxSettings` unit was not changed too, or is not registered in the project | Make the matching change in the unit; register it in the `.dpr`/`.dproj` or `.cbproj` ([project-settings-files.md](project-settings-files.md)) |
| Skin set on the controller in the `.dfm` is ignored at startup | Project Settings (`<Project>.dxSettings`) override `.dfm` controller values while forms load | Set it in code after the form loads ([Choose the Mechanism First](../SKILL.md#choose-the-mechanism-first)) |
| `SkinPaletteName` ignored | Active skin is a raster skin | Use a vector skin ([catalog](predefined-options-catalog.md#built-in-skins)) |
| One control keeps its own look | Independent override / `UseGlobalSkin` resolves to false | [per-control-appearance.md](per-control-appearance.md) |
| A standard/third-party form looks skinned when it should not | Skin engine skins `TPanel`/`TButton`/... too | `TdxSkinIgnoredFormList.Add` or `OnSkinForm`/`OnSkinControl` ([skins-and-palettes.md](skins-and-palettes.md#exclude-forms-and-controls-from-skinning)) |
| SVG icon colors wrong under a skin/palette | Icon lacks DevExpress named CSS colors, or recoloring is off | [icon-library-and-svg.md](icon-library-and-svg.md#troubleshooting); fixing the SVG file: `devexpress-vcl-icon-library` skill |
| Blurry UI at high DPI | Raster skin/bitmap glyphs, or GDI Scaled DPI mode | Vector skin + SVG glyphs; DPI Awareness **Per Monitor v2** |
| Custom skin not applied | Generated skin unit not in `uses`, or `.skinres` not loaded before `SkinName := 'UserSkin'` | [custom-skins-and-skin-editor.md](custom-skins-and-skin-editor.md) |
| C++Builder link error `Could not locate the file 'dxSkinsForm.o'` (or `dxSkinsCore.o`, `dxSkinsLookAndFeelPainter.o`) | `dxSkinsCoreRS<NN>.lib` is missing from the `.cbproj` `<AllPackageLibs>` (a project that never used skins) | Add it with the same `RS<NN>` suffix as the other DevExpress libraries in that element |
| C++Builder `F1129 'dxColorEditor.hpp' file not found` (Win64x) | `TdxSkinColorDataHelper` has no Win64x header | Read the palette entry ([skin-colors-and-change-notifications.md](skin-colors-and-change-notifications.md), C++ sample) |
| Handler (such as `FormCreate`) never runs | Hand-written `.dfm` lacks the `OnXxx = HandlerName` line | Add the line to the component in the `.dfm` |
