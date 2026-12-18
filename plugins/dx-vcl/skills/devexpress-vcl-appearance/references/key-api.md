# Key API — DevExpress VCL Appearance

The main members for skins, palettes, render modes, and per-control overrides.

## When You Need This

- Find the unit for a base form, image list or glyph class, or custom-skin loading
- Look up a `TdxSkinController` member (`NativeStyle`, `UseSkins`, `SkinName`, `SkinPaletteName`, `SetSkin`, events)
- Read back the skin in effect, list palettes, or set a render mode or per-control `LookAndFeel`

| Member (class) | Description |
|---|---|
| `NativeStyle` / `UseSkins` (`TdxSkinController`) | Skins apply only when `NativeStyle = False` and `UseSkins = True`. `NativeStyle` defaults to `True` in a standard installation — a `.dfm` must contain `NativeStyle = False`. |
| `SkinName` / `SkinPaletteName` | Active skin; palette of the active **vector** skin (raster skins ignore it). |
| `SetSkin(ASkinName, ASkinPaletteName = '')` (`TdxSkinController`) | Sets both at once. |
| `PopulateSkinColorPalettes(AValues)` (class method) | Palette names of the **active** skin, sorted alphabetically (`'Default'` is not necessarily first). |
| `RootLookAndFeel.SkinName`, `<LookAndFeel>.Painter.GetPainterData(ASkinInfo)` → `ASkinInfo.Skin.Name`, `GetFormSkin` | Read back the skin actually in effect — globally, per control, per form ([how](skins-and-palettes.md#discover-palette-names-at-run-time)). |
| `RenderMode` | `rmDefault`/`rmGDI`/`rmGDIPlus`/`rmDirectX` (only for universal-rendering controls). |
| `OnSkinForm` / `OnSkinControl` | Per-form skin, or exclude standard forms/controls from skinning. |
| `LookAndFeel` (`TcxControl`) | Per-control override of the global skin. |

`SkinPaletteName` and `UseSkins` are published only on `TdxSkinController`, not on its base class
`TcxCustomLookAndFeelController` (unit `cxLookAndFeels`) — only the skin controller's `.dfm` block may contain them.

## Other Units

| Unit | Declares |
|---|---|
| `dxForms` | `TdxForm` (DPI-aware base form) |
| `dxGDIPlusClasses` / `cxGraphics` / `cxImageList` | `TdxSmartGlyph`, `TdxGPImage` / `TcxImageList` / `TcxCustomImageList` |
| `dxSkinsDefaultPainters` | `dxSkinsUserSkinLoadFromFile`/`FromStream`, `dxSkinsUserSkinPopulateSkinNames` |
