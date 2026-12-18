# Key API — DevExpress Icon Library (VCL)

Members that connect Icon Library icons to image lists, bar and Ribbon items, buttons, and glyphs.

## When You Need This

- Assign an image list or image index to a bar/Ribbon item or a `TcxButton`
- Give one control its own glyph, or load an icon in code

## Members

| Member (class) | Description |
|---|---|
| `ImageOptions.Images` (`TdxBarManager`) | Image list for all bar/Ribbon items; with SVG icons it also serves large items |
| `ImageOptions.SVGOptions.UseRegularAsLarge` / `.LargeSize` | `True` (default): large items draw `Images` icons at `LargeSize` (32×32) |
| `ImageIndex` / `LargeImageIndex` (`TdxBarItem`) | Index in `Images` for small / large display. On `TdxBarLargeButton`, setting `LargeImageIndex` also sets `ImageIndex` (`SyncImageIndex`, default `True`) |
| `Glyph` / `LargeGlyph` (`TdxBarItem`), `Glyph` (`TdxBar`), `ApplicationButton.Glyph` (`TdxRibbon`) | Per-item `TdxSmartGlyph`; overrides the image list |
| `OptionsImage.Images` + `OptionsImage.ImageIndex` / `OptionsImage.Glyph` (`TcxButton`) | Button icon from a list / own glyph |
| `TdxSmartGlyph.LoadFromResource(Instance, Name, RT_RCDATA)` / `LoadFromFile` | Load an icon in code |
| `TdxSmartGlyph.SourceWidth` / `SourceHeight` | Draw size before DPI scaling (library SVGs default to 32) |
| `TcxImageList.Add(TdxSmartImage)` | Append an image (kept as SVG) in code; returns the index |

Units for these classes: [Required Units](../SKILL.md#required-units). Wiring per control:
[using-icons-in-controls.md](using-icons-in-controls.md); loading in code: [runtime-loading.md](runtime-loading.md).
