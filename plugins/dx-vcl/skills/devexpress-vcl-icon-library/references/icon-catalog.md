# Icon Catalog — Collections, Search, and Canonical Command Icons

Use this when you need to:
- choose an icon for a command, a Ribbon group, a navigation item, or a status;
- know which collection to take icons from (SVG vs PNG, general vs product-specific categories);
- run `scripts/find-icon.ps1` or list categories;
- use icons from a custom collection.

## Where the Library Is

`%DXVCL%\ExpressLibrary\Sources\Icon Library\` — `DXVCL` is the environment variable the DevExpress VCL installer
creates (typically `C:\Program Files (x86)\DevExpress\VCL`). Layout:

```
Icon Library\<Collection>\<Category>\<Name>.svg
Icon Library\<Collection>\<Category>\<Name>_16x16.png | <Name>_32x32.png
```

Custom collections are folders anywhere on disk with the same `<Category>\<files>` layout, registered under
`HKEY_CURRENT_USER\SOFTWARE\Developer Express\IconLibrary\Collections` (the folder name is the collection name).
`find-icon.ps1` searches them too.

## Collections

| Collection | Format | Size | Use |
|---|---|---|---|
| **SVG Images** | SVG (viewBox 32×32) | ~2,600 icons, 46 categories | **Default choice.** General categories (Actions, Edit, Save, Print, History, Find, Format, Export, Zoom, Arrows, Navigation, Data, Filter, Grid, Chart, Layout, Pages, Setup, Status, Miscellaneous, **Icon Builder**) plus product-specific ones (RichEdit, Spreadsheet, PDF Viewer, Scheduling, Dashboards, Reports, Snap, Outlook Inspired, XAF, DiagramIcons, Business Objects, ...) |
| **DevAV** | SVG + some 16/32 PNG | ~180 SVG, 13 categories | Business-app icons (Actions, Contacts, People, Sales, Opportunities, Print, View, Zoom) — fills gaps (Add, Remove, Delete, Exit, PrintPreview, Mail) |
| **Images** | PNG 16×16 + 32×32 | ~2,500 files, 56 categories | Raster fallback (classic Office look) |
| **Office 2013** | PNG 16×16 + 32×32 | ~730 files | Flat Office 2013 raster style |
| **Grayscale Images** | PNG 16×16 + 32×32 | ~530 files | Monochrome raster set |

`Icon Builder` (inside SVG Images) is a general-purpose set with prefixed names: `Actions_Settings`,
`Actions_Home`, `Actions_User`, `Business_Report`, `Electronics_Printer`, ... — the place for Settings, Options,
Home, Info, User, Calendar.

Same-named icons in different categories are usually **different drawings** (`Actions\New.svg`,
`Dashboards\New.svg`, `DiagramIcons\new.svg` all differ). Take the general-purpose category unless the UI belongs to
that product area (a spreadsheet editor may use `Spreadsheet\*`). Byte-identical copies exist too —
`find-icon.ps1` collapses them.

## find-icon.ps1

```powershell
# Best icon for each command (exact name, or <Prefix>_<name> in Icon Builder)
powershell -ExecutionPolicy Bypass -File <this skill>/scripts/find-icon.ps1 -Exact -Max 1 -Query 'New,Open,Save,Print'
# Partial match: all words must occur in the name
powershell -ExecutionPolicy Bypass -File <this skill>/scripts/find-icon.ps1 -Query 'export pdf' -Max 5
# Limit to collections / categories; PNG or both formats
powershell -ExecutionPolicy Bypass -File <this skill>/scripts/find-icon.ps1 -Query arrow -Collection 'SVG Images' -Category 'Arrows,Navigation'
powershell -ExecutionPolicy Bypass -File <this skill>/scripts/find-icon.ps1 -Query save -Format png
# Every collection\category with counts
powershell -ExecutionPolicy Bypass -File <this skill>/scripts/find-icon.ps1 -ListCategories
```

Lists are **one quoted, comma-separated string** (`-Query 'a,b,c'`) — `powershell -File` does not pass arrays.
Output per query: `== <query> (<n> files)`, then `<Collection>\<Category>\<File>  (+k identical)  ->  <full path>`,
best first: exact before partial, SVG before PNG, SVG Images → DevAV → other collections → custom, general
categories before product-specific ones. Pass the full paths to `icons-to-dfm.ps1 -Path`.

No hit? Try synonyms (Remove/Delete/Trash, Settings/Options/Customization, Mail/Envelope/Send, Person/User/Employee/
Contact/Customer), or browse a whole category: `-Category Arrows -Query '*' -Max 100`.

## Canonical Icons for Common Commands

Verified in the installed library (v26.1). Paths are relative to `Icon Library\`. Use them as the default set.

| Command | Icon | Command | Icon |
|---|---|---|---|
| New | `SVG Images\Actions\New.svg` | Undo | `SVG Images\History\Undo.svg` |
| Open | `SVG Images\Actions\Open.svg` | Redo | `SVG Images\History\Redo.svg` |
| Save | `SVG Images\Save\Save.svg` | Cut | `SVG Images\Edit\Cut.svg` |
| Save As | `SVG Images\Save\SaveAs.svg` | Copy | `SVG Images\Edit\Copy.svg` |
| Save All | `SVG Images\Save\SaveAll.svg` | Paste | `SVG Images\Edit\Paste.svg` |
| Close | `SVG Images\Actions\Close.svg` | Delete | `SVG Images\Icon Builder\Actions_Delete.svg` or `DevAV\Actions\Delete.svg` |
| Exit | `DevAV\Actions\Exit.svg` | Add | `SVG Images\Icon Builder\Actions_Add.svg` or `DevAV\Actions\Add.svg` |
| Print | `SVG Images\Print\Print.svg` | Remove | `DevAV\Actions\Remove.svg` |
| Print Preview | `DevAV\Actions\PrintPreview.svg` | Edit | `SVG Images\Actions\Edit.svg` |
| Page Setup | `SVG Images\Setup\PageSetup.svg` | Refresh | `SVG Images\Actions\Refresh.svg` |
| Find | `SVG Images\Find\Find.svg` | Clear | `SVG Images\Actions\Clear.svg` |
| Replace | `SVG Images\Format\Replace.svg` | Filter | `SVG Images\Filter\Filter.svg` |
| Export | `SVG Images\Export\Export.svg` | Sort Ascending | `SVG Images\Data\SortAsc.svg` |
| Export to PDF | `SVG Images\Export\ExportToPDF.svg` | Sort Descending | `SVG Images\Data\SortDesc.svg` |
| Export to Excel | `SVG Images\Export\ExportToXLSX.svg` | Bold / Italic / Underline | `SVG Images\Format\Bold.svg`, `Italic.svg`, `Underline.svg` |
| Export to CSV | `SVG Images\Export\ExportToCSV.svg` | Align Left / Center / Right | `SVG Images\Format\AlignLeft.svg`, `AlignCenter.svg`, `AlignRight.svg` |
| Export to Word | `SVG Images\Export\ExportToDOCX.svg` | Zoom In / Out | `SVG Images\Zoom\ZoomIn.svg`, `ZoomOut.svg` |
| Settings | `SVG Images\Icon Builder\Actions_Settings.svg` | Properties | `SVG Images\Setup\Properties.svg` |
| Options | `SVG Images\Icon Builder\Actions_Options.svg` | Home | `SVG Images\Icon Builder\Actions_Home.svg` |
| About / Info | `SVG Images\Icon Builder\Actions_Info.svg` | Help / Question | `SVG Images\Miscellaneous\Question.svg` |
| Next | `SVG Images\Arrows\Next.svg` | Previous | `SVG Images\Arrows\Prev.svg` |
| Mail | `DevAV\Contacts\Mail.svg` | Calendar | `SVG Images\Icon Builder\Actions_Calendar.svg` |
| User | `SVG Images\Icon Builder\Actions_User.svg` | Customer / Employee | `SVG Images\Business Objects\BO_Customer.svg`, `BO_Employee.svg` |
| Apply / OK | `DevAV\Actions\Apply.svg` | Cancel | `SVG Images\XAF\Action_Cancel.svg` |
| Warning | `SVG Images\Status\Warning.svg` | Error | `SVG Images\Miscellaneous\Error.svg` |
| Information | `SVG Images\Miscellaneous\Information.svg` | Show / Hide | `DevAV\Actions\Show.svg`, `Hide.svg` |

A Ribbon **group** usually gets the icon of its main command as its collapsed-group glyph (`TdxBar.Glyph`), and the
**application button** an app/logo-like icon (`About`, `Home`) — see
[using-icons-in-controls.md](using-icons-in-controls.md#ribbon-application-button-and-group-glyphs).

## PNG Icons

PNG files come in `_16x16` and `_32x32` variants. A PNG image list holds one size (`icons-to-dfm.ps1 -Size 32` for a
32×32 list); large Ribbon items then need a second list in `ImageOptions.LargeImages` with the `_32x32` files at
the same indexes. PNGs do not recolor with skin palettes. Prefer SVG.

## Font Icons

The IDE's Image Picker also offers Windows font icons (Segoe Fluent Icons / Segoe MDL2 Assets). They are SVGs that
reference a font installed with Windows 10/11 — not files in the Icon Library, and they render only where the font
exists. Use Icon Library SVGs instead.
