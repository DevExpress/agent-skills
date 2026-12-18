# SVG Icon Colors, Skin Palettes, and Third-Party Icons

Use this when you need to:
- understand why Icon Library SVGs change color with the skin palette (or why one does not);
- turn palette recoloring on or off for the application, one image list, or one glyph;
- make a third-party SVG icon match DevExpress icons and follow palettes;
- check whether an SVG uses features the DevExpress SVG engine supports.

## Named Colors

Icon Library SVGs color their shapes through **named CSS classes**: `Red`, `Green`, `Blue`, `Yellow`, `Black`,
`Purple`, `White`. When a DevExpress control paints the icon under a vector skin palette, each class is replaced
with the palette's color of that name, so icons stay legible on dark and light palettes.

```xml
<style type="text/css">
  .Black{fill:#727272;} .Blue{fill:#1177D7;} .Yellow{fill:#FFB115;}
</style>
<circle class="Yellow" cx="11" cy="21" r="7"/>
<circle class="Blue" cx="23" cy="11" r="5"/>
```

Recoloring happens only when a **DevExpress control** paints the image with its skin painter.
`cxImageList1.Draw(Canvas, X, Y, Index)` on a plain canvas draws the original colors. PNG icons never recolor.

## Palette Switches

The application-level properties are `Boolean`; the per-list and per-glyph ones are `TdxDefaultBoolean`
(`bDefault` = inherit the application value, `bTrue`/`bFalse` = override; unit `dxCore`).

| Scope | Properties |
|---|---|
| Application | `TdxVisualRefinements.UseEnabledSkinPaletteForSVG` / `UseDisabledSkinPaletteForSVG` (class properties, `cxLookAndFeels`) |
| One image list | `TcxCustomImageList.UseEnabledSkinPaletteForSVG` / `UseDisabledSkinPaletteForSVG` (`cxImageList`) |
| One glyph | `TdxSmartGlyph.UseEnabledSkinPaletteForSVG` / `UseDisabledSkinPaletteForSVG` (`dxGDIPlusClasses`) |

Keep the defaults for Icon Library icons. Set `bFalse` on a list or glyph that must keep its original colors
(brand logos, flags, multicolor illustrations).

## Third-Party SVG Icon Adaptation

A third-party icon recolors only if it defines and uses the named classes: a `<style>` block with the class colors
and a `class` attribute on each shape (as in the sample above). SVG is plain text, so add both to the file before
embedding it. Match the Icon Library conventions so the icon fits in:

- `viewBox="0 0 32 32"` and simple filled shapes, like the library icons;
- class colors with the library's base values: Black `#727272`, Blue `#1177D7`, Yellow `#FFB115`,
  Red `#D11C1C`, Green `#039C23`, White `#FFFFFF`;
- secondary parts through `opacity` (the library uses `0.75` and `0.5`), not extra colors.

A folder of such icons with category subfolders can be used as a custom collection
([icon-catalog.md](icon-catalog.md#where-the-library-is)); `find-icon.ps1` searches registered custom collections.

## Supported SVG Subset

Elements: `circle`, `ellipse`, `line`, `path` (all SVG 1.1 path commands), `polygon`, `polyline`, `rect`,
`g`, `pattern`, `clipPath`, `use` (`x`/`y`/`href` only), `image` (inline bitmaps only; external `href`
ignored), `text`/`tspan`, `linearGradient` (horizontal, vertical, two diagonals only — others snap to the
nearest), `radialGradient`, `stop`. Common attributes: `class`, `id`, `fill`/`fill-rule`/`fill-opacity`,
`opacity`, `stroke*`, `style`, `transform`.

Elements outside this list (filters, masks, external references) are not supported — simplify such icons or
pick a library icon.

**Limitation:** `TdxOfficeImage` (Rich Edit control/document server) does not support SVG.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Third-party icon keeps its colors under a dark palette | No named color classes | Add the `<style>` classes and `class` attributes |
| Library icon not recolored | `Use*SkinPaletteForSVG` = `bFalse` at the glyph or list, or `False` globally | Check the glyph, then the list, then `TdxVisualRefinements` |
| Icon recolored but should not be | Default palette use | Set `UseEnabledSkinPaletteForSVG := bFalse` on that glyph/list |
| Icon looks wrong or empty | Unsupported SVG feature | Simplify to the supported subset |
