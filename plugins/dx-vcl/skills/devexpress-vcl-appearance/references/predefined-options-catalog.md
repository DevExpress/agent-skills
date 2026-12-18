# Predefined Appearance Options Catalog

Menu of exact values to offer when the user asks for "a skin / palette / icon set / DPI mode / render
mode / painting style" without naming one. Never guess a value.

## When You Need This

- Choices to offer: skins + units, palettes, DPI/render modes, painting styles, icon sets

## Built-In Skins

This is the complete **VCL Skin Library** (ExpressSkins Library; older ExpressBars/Page Control topics call
it "installed separately"). A name not listed here is a custom skin ([custom skins](custom-skins-and-skin-editor.md))
or invalid. **Every skin needs its `Unit` in `uses`/`#include`** unless the project's DevExpress Project Settings include it
([rule](../SKILL.md#every-skin-needs-its-registration-unit-easy-to-miss)). Unit = `dxSkin` + the exact name,
except where shown; confirm unusual ones under `<DevExpress VCL install>\ExpressSkins Library\Sources\dxSkin*.pas`.

### Vector Skins (support palettes; recommended for high DPI)

| Family | Names | Unit |
|---|---|---|
| Windows 11-inspired | `WXI`, `WXICompact` | `dxSkinWXI` (both) |
| Office-inspired | `Office2019Black`, `Office2019Colorful`, `Office2019DarkGray`, `Office2019White` | `dxSkinOffice2019Black`, ... |
| DevExpress designs | `TheBezier`, `Basic` | `dxSkinTheBezier`, `dxSkinBasic` |

### Raster Skins (no palettes; blur at high DPI)

| Family | Names |
|---|---|
| Office-inspired | `Office2016Colorful`, `Office2016Dark`, `Office2013DarkGray`, `Office2013LightGray`, `Office2013White`, `Office2010Black`, `Office2010Blue`, `Office2010Silver`, `Office2007Black`, `Office2007Blue`, `Office2007Green`, `Office2007Silver`, `Office2007Pink` |
| DevExpress designs | `DevExpressDarkStyle`, `DevExpressStyle`, `Black`, `Blue`, `Pumpkin`, `Springtime` (unit `dxSkinSpringTime`), `Summer2008`, `Valentine`, `Xmas2008Blue`, `Blueprint`, `Caramel`, `Coffee`, `Darkroom` (unit `dxSkinDarkRoom`), `DarkSide`, `Foggy`, `GlassOceans`, `HighContrast`, `iMaginary`, `Lilian`, `LiquidSky`, `LondonLiquidSky`, `McSkin`, `Metropolis`, `MetropolisDark`, `MoneyTwins`, `Sharp`, `SharpPlus`, `Silver`, `Stardust`, `TheAsphaltWorld`, `Whiteprint` |
| Visual Studio-inspired | `VisualStudio2013Blue`, `VisualStudio2013Dark`, `VisualStudio2013Light`, `VS2010` |
| Windows 7-inspired | `Seven`, `SevenClassic` |

## Color Palettes

Vector skins only; names are skin-specific. Resolve the skin first, then present its list below. The lists come from `TdxSkinController.PopulateSkinColorPalettes`
in v26.1 ([code](skins-and-palettes.md#discover-palette-names-at-run-time)); re-enumerate for another
version. Raster skins: `'Default'` only.

| Skins | Palettes (exact names, including spaces) |
|---|---|
| `WXI`, `WXICompact` | `Calmness`, `Clearness`, `Darkness`, `Default`, `Office Black`, `Office Colorful`, `Office Dark Gray`, `Office White`, `Sharpness` |
| `Office2019Black`, `Office2019Colorful`, `Office2019DarkGray`, `Office2019White` | `Amber`, `Default`, `Fire Brick`, `Forest`, `Pine`, `Plum`, `Yale` |
| `Basic` | `Blue Dark`, `Default`, `Pine Dark`, `Pine Light`, `Violet Dark`, `Violet Light` |
| `TheBezier` | `Aquarelle`, `Art House`, `Blackberry Shake`, `Blue Velvet`, `BW`, `Cherry Ink`, `Crambe`, `Dark Turquoise`, `Date Fruit`, `Default`, `Dragonfly`, `Fireball`, `Ghost Shark`, `Gloom Gloom`, `Grasshopper`, `High Contrast Black`, `High Contrast White`, `Leaf Rustle`, `Mercury Ice`, `Milk Snake`, `Moray Eel`, `Nebula`, `Neon Lollipop`, `Norwegian Wood`, `Office Black`, `Office Colorful`, `Office Dark Gray`, `Office White`, `Oxygen 3`, `Plastic Space`, `Prometheus`, `Starshine`, `Tokyo`, `Twenty`, `Twenty Gold`, `Vacuum`, `Volcano`, `VS 2019 Blue`, `VS Blue`, `VS Dark`, `VS Light`, `Witch Rave` |

## DPI Awareness Modes (`TdxProcessDpiAwareness`)

| Mode | Recommendation |
|---|---|
| **Per Monitor v2** (`pdaPerMonitorDpiAwareV2`) | **Use** for any DevExpress project. |
| Per Monitor (`pdaPerMonitorDpiAware`), System (`pdaSystemDpiAware`), Unaware (`pdaUnaware`) | Legacy; prefer Per Monitor v2. |
| **GDI Scaled** (`pdaUnawareGdiScaled`) | **Never** — conflicts with DevExpress scaling, disables DirectX. |

Set in the project file (`<AppDPIAwarenessMode>PerMonitorV2</AppDPIAwarenessMode>`), not code — [details](high-dpi-and-rendering.md#per-monitor-dpi-awareness).

## Render Modes (`TdxRenderMode`)

| Mode | When to offer |
|---|---|
| `rmDefault` | Property default (inherit). |
| `rmGDI` | Basic, no requirements. |
| `rmGDIPlus` | Antialiasing; CPU-bound. |
| `rmDirectX` | Graphics-heavy scenes on a discrete GPU; Windows 7 Platform Update+; not under GDI Scaled. |

Only affects universal-rendering controls (Chart, Gantt, Tile Control/Bar, Gallery family, List View) —
[details](high-dpi-and-rendering.md#directx--gdi-render-modes).

## Form Corners (`TdxFormCorners`)

`fcDefault`, `fcRectangular`, `fcRounded` (8 px), `fcSmallRounded` (4 px) — `TdxSkinController.FormCorners`.

## Page/Tab Control Painting Styles

`Default`, `Tabs`, `Buttons`, `FlatButtons`, `ExtraFlat`, `UltraFlat`, `Flat`, `Office11`, `Slanted`,
`OneNote`, `Skin` — only `Skin` uses the skin engine. Numeric `Properties.Style` values and how to set them:
the DevExpress Documentation MCP.

## Icon Collections

Icon collections and icon names: load the `devexpress-vcl-icon-library` skill (its catalog lists the
built-in **DevAV** and **SVG Images** collections and searches the user's registered custom collections) —
never guess.
