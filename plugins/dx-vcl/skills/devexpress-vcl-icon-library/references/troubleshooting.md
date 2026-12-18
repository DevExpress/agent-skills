# Troubleshooting — DevExpress Icon Library (VCL)

Symptoms, causes, and fixes for missing, blurry, mis-sized, or mis-colored icons and for the icon scripts.

## When You Need This

- Fix an item or button that shows no icon, a blurry or oversized icon, or icons missing on another PC
- Fix a form-load error on an image list or glyph, a missing `.res`, or a script that cannot find the Icon Library

| Symptom | Cause | Fix |
|---|---|---|
| Ribbon/toolbar item shows no icon | `ImageOptions.Images` not set, wrong index, or `ImageIndex` set on a large button that reads `LargeImageIndex` | Set `ImageOptions.Images`; large buttons: `LargeImageIndex`; check the index map the script printed |
| Large Ribbon button blurry or tiny | PNG list used for large items | Use SVG icons (or a separate 32×32 PNG `LargeImages` list) |
| Button glyph too big | Library SVG is 32×32 | `-GlyphSize 16` / `SourceWidth`,`SourceHeight := 16` |
| Icons missing on another PC | Code loads files from the Icon Library path | Embed in `.dfm` or as resource |
| Form-load error on an image list or glyph after editing | Hand-edited/truncated hex, or items merged into a legacy `Bitmap` list | Restore the block; let the script write the data; use a new list instead of a legacy one |
| `E1026 File not found: 'Icons.res'` | `dcc32` does not compile `.rc` files | Run `brcc32 Icons.rc` first ([runtime-loading.md](runtime-loading.md#icons-as-resources)) |
| SVG colors do not follow the skin palette | Icon lacks the named color classes, or palette use disabled | [svg-colors-and-adaptation.md](svg-colors-and-adaptation.md) |
| `find-icon.ps1` prints "Icon Library not found" | `DXVCL` variable missing | Pass `-Root "<DevExpress VCL>\ExpressLibrary\Sources\Icon Library"` |
