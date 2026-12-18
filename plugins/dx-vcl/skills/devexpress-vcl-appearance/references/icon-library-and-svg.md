# SVG Glyphs and Skin Palettes

Use **SVG** for UI glyphs in high-DPI/multi-monitor apps: it scales without blur, and DevExpress controls
recolor Icon Library SVGs to match the active vector-skin palette.

**Everything else about icons belongs to the `devexpress-vcl-icon-library` skill** — load it for: finding an
icon in the Icon Library or a custom collection, loading glyphs (`Glyph.LoadFromFile`, `TdxSmartGlyph`),
filling a `TcxImageList`, writing icon blocks into a `.dfm`, the named SVG color classes, adapting
third-party SVGs, and the supported SVG subset. This file covers only how the skin palette reaches the icons.

## When You Need This

- SVG recoloring under palettes
- Icons themselves: `devexpress-vcl-icon-library`

## Palette Recoloring Switches

The application-level properties are `Boolean`; the per-list and per-glyph ones are `TdxDefaultBoolean`
(`bDefault` = inherit the application value, `bTrue`/`bFalse` = override; unit `dxCore`).

| Scope | Properties |
|---|---|
| Application | `TdxVisualRefinements.UseEnabledSkinPaletteForSVG` / `UseDisabledSkinPaletteForSVG` (class properties, `cxLookAndFeels`) |
| One image list | `TcxCustomImageList.UseEnabledSkinPaletteForSVG` / `UseDisabledSkinPaletteForSVG` (`cxImageList`) |
| One glyph | `TdxSmartGlyph.UseEnabledSkinPaletteForSVG` / `UseDisabledSkinPaletteForSVG` (`dxGDIPlusClasses`; declared protected in `TdxGPImage`, published by `TdxSmartGlyph`) |

Recoloring happens only when a **DevExpress control** paints the image with its skin painter (verified:
`bFalse` on the glyph/list draws the original `#1177D7` "Blue" pixels, `bDefault`/`bTrue` none).
`cxImageList1.Draw(Canvas, X, Y, Index)` on a plain canvas always draws the original SVG colors.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| SVG glyph not recolored by the palette | `Use*SkinPaletteForSVG` disabled at some scope | Check the glyph, then the image list, then `TdxVisualRefinements` |
| Third-party SVG icon has wrong colors in the skinned app | No named DevExpress color classes in the file | Fix the file as described in the `devexpress-vcl-icon-library` skill |
