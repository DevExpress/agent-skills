# Labels (TcxLabel, TdxFormattedLabel) — DevExpress ExpressEditors (VCL)

Read-only text controls: `TcxLabel` (plain text, shadow/outline effects, rotation) and `TdxFormattedLabel` (BBCode
markup, hyperlinks). Text editors → [text-and-label-editors.md](text-and-label-editors.md).

## When You Need This

- `TcxLabel` (fonts, colors, shadow)
- `TdxFormattedLabel` BBCode

## TcxLabel (unit `cxLabel`)

Unformatted label editor (no user input). Text is the inherited `Caption`.

| Member | On | Description |
|---|---|---|
| `Caption` | editor (from `TControl`) | Displayed text |
| `Transparent` | `TcxLabel` (control-level, from `TcxControl`) | Transparent background — set this, not `Properties.Transparent` (deprecated, backward compatibility only) |
| `Properties.WordWrap` | `TcxCustomLabelProperties` | Wrap the caption |
| `Properties.Alignment.Horz` / `.Vert` | `TcxCustomLabelProperties` | `taLeftJustify` (default), `taCenter`, `taRightJustify` / `taTopJustify` (default), `taVCenter`, `taBottomJustify` — alignment inside the label bounds (use with `AutoSize = False`) |
| `AutoSize` (default `True`) | `TcxLabel` | `False` keeps the set `Width`/`Height` (needed for centered or right-aligned text in a fixed area) |
| `Style.Font`, `Style.TextColor` | `TcxLabel.Style` | Font and text color — see the `.dfm` notes below |
| `Properties.ShowEndEllipsis`, `Properties.ShowAccelChar` | `TcxCustomLabelProperties` | `...` when the text does not fit / `&` marks an accelerator |
| `Properties.Angle` | `TcxCustomLabelProperties` | Text rotation angle |
| `Properties.LabelEffect` | `TcxCustomLabelProperties` | Text shadow kind (`TcxLabelEffect`, below) |
| `Properties.Depth` | `TcxCustomLabelProperties` | Shadow offset in pixels; **default `0` = no shadow** |
| `Properties.ShadowedColor` | `TcxCustomLabelProperties` | Shadow color (default `clBtnShadow`) |
| `Properties.Orientation` | `TcxCustomLabelProperties` | Shadow direction (`TcxLabelOrientation`, below) |
| `Properties.LabelStyle` / `PenWidth` | `TcxCustomLabelProperties` | Text painting style (`TcxLabelStyle`, below) / outline width for `cxlsOutLine` (default `1`) |

All enums below are declared in `cxLabel`. There is no value named "shadow": **a text shadow needs
`LabelEffect` ≠ `cxleNormal` *and* `Depth` > 0** — setting only `LabelEffect` shows nothing.

| Enum (property) | Values |
|---|---|
| `TcxLabelEffect` (`LabelEffect`) | `cxleNormal` (default, no shadow), `cxleFun` (gradient shadow), `cxleExtrude` (solid shadow in `ShadowedColor` — the usual "drop shadow"), `cxleCool` (shadow drawn only at the `Depth` offset) |
| `TcxLabelOrientation` (`Orientation`) | `cxoLeft`, `cxoRight`, `cxoTop`, `cxoBottom`, `cxoLeftTop`, `cxoLeftBottom`, `cxoRightTop`, `cxoRightBottom` (default) |
| `TcxLabelStyle` (`LabelStyle`) | `cxlsNormal` (default), `cxlsRaised`, `cxlsLowered`, `cxlsOutLine` (outline `PenWidth` wide) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxLabel;
FLabel := TcxLabel.Create(Self);
FLabel.Parent := Self;
FLabel.Caption := 'Total:';
FLabel.Transparent := True;
// Drop shadow: both LabelEffect and a non-zero Depth are required
FLabel.Properties.LabelEffect := cxleExtrude;
FLabel.Properties.Depth := 3;
FLabel.Properties.ShadowedColor := clGray;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxLabel.hpp"
#pragma link "cxLabel"
FLabel = new TcxLabel(this);
FLabel->Parent = this;
FLabel->Caption = "Total:";
FLabel->Transparent = true;
// Drop shadow: both LabelEffect and a non-zero Depth are required
FLabel->Properties->LabelEffect = cxleExtrude;
FLabel->Properties->Depth = 3;
FLabel->Properties->ShadowedColor = clGray;
```
***

In a `.dfm`: `Properties.LabelEffect = cxleExtrude`, `Properties.Depth = 3`, `Properties.ShadowedColor = clGray`.

### TcxLabel in the `.dfm` (font, color, alignment)

Verified `.dfm`:

```dfm
object lblTitle: TcxLabel
  Left = 8
  Top = 6
  AutoSize = False
  Caption = 'Your Monthly Payment'
  ParentFont = False
  Style.Font.Charset = DEFAULT_CHARSET
  Style.Font.Color = clWindowText
  Style.Font.Height = -16
  Style.Font.Name = 'Segoe UI'
  Style.Font.Style = [fsBold]
  Style.TextColor = clWhite
  Style.IsFontAssigned = True
  Properties.Alignment.Horz = taCenter
  Properties.Alignment.Vert = taVCenter
  Transparent = True
  Height = 21
  Width = 200
  AnchorX = 108
  AnchorY = 17
end
```

- The font is `Style.Font.*` (not the control's `Font`), with `ParentFont = False`. After the font lines the IDE
  always writes **`Style.IsFontAssigned = True`** — it marks the style font as explicitly set, so a style
  controller or the parent font does not replace it. Write it whenever you write `Style.Font.*` lines (any
  `TcxCustomEdit`: labels, text editors, check boxes, group boxes).
- **Text color under a skin**: the skin's text color replaces `Style.Font.Color`. Set **`Style.TextColor`** for a
  color that must show (white text on a dark panel, a navy caption). Without a skin, `Style.Font.Color` works.
- `AnchorX`/`AnchorY` are written by the IDE for a label whose `Alignment.Horz`/`.Vert` is not left/top: the
  point (form coordinates: the center for `taCenter`/`taVCenter`, otherwise the right/bottom edge) that an
  auto-sized label keeps fixed when its text changes. Optional in hand-written `.dfm`s — omit them, or set
  `AnchorX = Left + Width div 2` for a centered label.
- Code: `lblTitle.Style.Font.Size := 12; lblTitle.Style.TextColor := clNavy; lblTitle.Properties.Alignment.Horz := taCenter;`
  (assigning `Style.Font` in code marks it as assigned automatically).

---

## TdxFormattedLabel (unit `dxFormattedLabel`)

Label that renders BBCode-inspired markup in its `Caption`.

| Member | On | Description |
|---|---|---|
| `Caption` | editor (from `TControl`) | Caption supporting BBCode-inspired markup tags |
| `Properties.FormattedText` | `TdxCustomFormattedLabelProperties` | Formatted-text settings and events |
| `Properties.FormattedText.HyperlinkColor` | `TdxCommonFormattedTextProperties` | Hyperlink color — set through `FormattedText`, not the deprecated `Properties.HyperlinkColor` |
| `Properties.WordWrap` | `TdxCustomFormattedLabelProperties` | Wrap the caption |
| `Properties.FormattedText.OnHyperlinkClick` | `TdxFormattedTextPropertiesBase` | Hyperlink-click event (the `Properties.OnHyperlink*` events are deprecated) |
| `Properties.FormattedText.ShowHyperlinkHint` / `ShowTextHint` | `TdxCommonFormattedTextProperties` | Show the URL/`[HINT]` text of a link / `[HINT]` hints of plain text (also needs `ShowHint := True` on the label) |
| `Properties.ShowEndEllipsis` | `TdxCustomFormattedLabelProperties` | `...` when the text does not fit |
| `Properties.Alignment.Horz` / `.Vert` | `TdxCustomFormattedLabelProperties` | `taLeftJustify`/`taRightJustify`/`taCenter`; `taTopJustify`/`taBottomJustify`/`taVCenter` |

**Markup tags** (case-insensitive, nestable; `[TAG]text[/TAG]`):

| Tag | Effect |
|---|---|
| `[B]` `[I]` `[U]` `[S]` | Bold, italic, underline, strikeout |
| `[FONT=Times New Roman]` `[SIZE=12]` | Typeface, size |
| `[COLOR=#E67E22]` `[BACKCOLOR=orange]` | Font / background color: `#RRGGBB` or a `TdxAlphaColors` color name |
| `[SUB]` `[SUP]` | Subscript, superscript |
| `[URL=https://...]` | Hyperlink (`http(s)://`, `mailto://`, `file:///`); the URL is the hint unless wrapped in `[HINT]` |
| `[HINT=text]` | Hint for the enclosed range: `[URL=https://x.com][HINT=Support]Support[/HINT][/URL]` |
| `[NOPARSE]` | Literal content — tags inside are shown as text |

Build a `[COLOR]` value from a `TColor`: `C := ColorToRGB(AColor); Tag := Format('[COLOR=#%.2x%.2x%.2x]', [GetRValue(C),
GetGValue(C), GetBValue(C)]);` (`GetRValue`... are in `Winapi.Windows`). Assign the markup to `Caption` at run time;
in a `.dfm` it is an ordinary string (`Caption = '[B]Questions?[/B] Visit our [URL=https://...]site[/URL]'`).

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxFormattedLabel;
FFmt := TdxFormattedLabel.Create(Self);
FFmt.Parent := Self;
FFmt.Caption := 'Price: [b]$100[/b]';  // BBCode-inspired markup
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxFormattedLabel.hpp"
#pragma link "dxFormattedLabel"
FFmt = new TdxFormattedLabel(this);
FFmt->Parent = this;
FFmt->Caption = "Price: [b]$100[/b]";  // BBCode-inspired markup
```
***

## Troubleshooting

- **Formatted label shows raw tags**: use `TdxFormattedLabel` (not `TcxLabel`) for BBCode markup.
- **Label text color ignored** (stays black/gray): a skin is active — set `Style.TextColor`, not `Style.Font.Color`.
- **Centered label is not centered**: `AutoSize = True` shrinks the label to its text — set `AutoSize = False` and a width.
- **Text shadow not visible**: set both `Properties.LabelEffect` (≠ `cxleNormal`) and `Properties.Depth` > 0.
