# Buttons (TcxButton) — DevExpress ExpressEditors (VCL)

`TcxButton` (unit `cxButtons`) is a push button — not a data editor (no `Properties`/`EditValue`). It supports
standard, command-link, drop-down, and flat speed-button modes with bitmap/SVG glyphs, and takes the skin.
Picking an Icon Library icon and writing glyph/image-list data into the `.dfm`: `devexpress-vcl-icon-library` skill.

## When You Need This

- `TcxButton`: glyph layout, command link, drop-down, speed button, colors

## Members

| Member | Description |
|---|---|
| `Caption`, `ModalResult`, `Default`, `Cancel`, `Action`, `OnClick` | Standard VCL button members (`ModalResult` closes a modal form: `mrOk` = 1, `mrYes` = 6, `mrNo` = 7, …; the `.dfm` stores the number) |
| `Kind` | `cxbkStandard` (default), `cxbkCommandLink` (large caption + `Description` line, glyph on the left), `cxbkDropDown` (the whole button opens `DropDownMenu`), `cxbkDropDownButton` (separate arrow part), `cxbkOfficeDropDown` |
| `Description` | Second text line of a `cxbkCommandLink` button |
| `PaintStyle` | `bpsDefault` (glyph + caption), `bpsCaption`, `bpsGlyph` |
| `OptionsImage.Glyph` / `.Images` + `.ImageIndex` | Glyph (bitmap/SVG, `TdxSmartGlyph`) or an image-list image. In code: `Glyph.LoadFromFile`, or `Glyph.Assign(<TBitmap/TPngImage/any TGraphic, TPicture, or smart image>)` for an image built in memory |
| `OptionsImage.Layout` | Glyph position: `blGlyphLeft` (default), `blGlyphRight`, `blGlyphTop`, `blGlyphBottom` (`TButtonLayout`, unit `Vcl.Buttons` — add it to `uses` when you assign it in code) |
| `OptionsImage.Spacing` (default 4) / `.Margin` (default -1 = centered) | Pixels between glyph and caption / from the edge to the content |
| `OptionsImage.NumGlyphs`, `.SVGOptions` | States in a bitmap strip / SVG colorization |
| `SpeedButtonOptions.Flat` / `.Transparent` | Flat look (no frame until hot) / no background |
| `SpeedButtonOptions.CanBeFocused` (default `True`) | `False` = never takes focus (toolbar-style button, buttons inside popups) |
| `SpeedButtonOptions.GroupIndex` / `.Down` / `.AllowAllUp` | Toggle group (non-zero shared `GroupIndex` = radio-like) and pressed state; bare `Down`/`GroupIndex` are deprecated |
| `Colors.*` | Per-state colors, see [Colors](#colors) |
| `DropDownMenu`, `OnDropDownMenuPopup` | Popup for drop-down kinds — a `TPopupMenu`, or an ExpressBars `TdxBarPopupMenu`/`TdxRibbonPopupMenu` |
| `WordWrap`, `Font` / `ParentFont`, `LookAndFeel`, `FormattedText` | Caption wrapping, font, per-button look & feel, BBCode caption options |
| `OnCustomDraw(Sender; ACanvas: TcxCanvas; AViewInfo: TcxButtonViewInfo; var AHandled: Boolean)` | Owner draw: paint into `AViewInfo.Bounds`, check `AViewInfo.State` (`cxbsDefault`, `cxbsNormal`, `cxbsHot`, `cxbsPressed`, `cxbsDisabled`); `AHandled := True` skips default painting |
| `OnGetDrawParams(Sender: TcxCustomButton; AState: TcxButtonState; var AColor: TColor; AFont: TFont)` | Change the background color / font per state before painting (e.g. underline on hover) |

## In the `.dfm`

Verified `.dfm`:

```dfm
object btnSave: TcxButton
  Left = 8
  Top = 24
  Width = 85
  Height = 80
  Caption = 'Save'
  OptionsImage.ImageIndex = 25
  OptionsImage.Images = ilButtons
  OptionsImage.Layout = blGlyphTop
  OptionsImage.Margin = 4
  OptionsImage.Spacing = 6
  SpeedButtonOptions.CanBeFocused = False
  SpeedButtonOptions.Flat = True
  SpeedButtonOptions.Transparent = True
  TabOrder = 0
  OnClick = btnSaveClick
end
object btnLink: TcxButton
  Left = 100
  Top = 24
  Width = 360
  Height = 68
  Caption = 'Save'
  Description = 'Save the message and then close it.'
  Kind = cxbkCommandLink
  ModalResult = 6
  TabOrder = 1
end
```

A glyph embedded in the `.dfm` is binary data (`OptionsImage.Glyph.SourceDPI = 96` + `OptionsImage.Glyph.Data = {...}`);
do not type it by hand — use `OptionsImage.Images`/`ImageIndex`, or load the glyph in code.

## In Code

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxButtons, Vcl.Buttons;
FButton := TcxButton.Create(Self);
FButton.Parent := Self;
FButton.Caption := 'Save';
FButton.OptionsImage.Glyph.LoadFromFile('Save.svg');
FButton.OptionsImage.Layout := blGlyphTop;   // glyph above the caption
FButton.PaintStyle := bpsDefault;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxButtons.hpp"
#pragma link "cxButtons"
FButton = new TcxButton(this);
FButton->Parent = this;
FButton->Caption = "Save";
FButton->OptionsImage->Glyph->LoadFromFile("Save.svg");
FButton->OptionsImage->Layout = blGlyphTop;
FButton->PaintStyle = bpsDefault;
```
***

Drop-down button (attach a popup menu and switch to drop-down mode):

# [Delphi](#tab/tabid-delphi)
```delphi
FButton.DropDownMenu := PopupMenu1;
FButton.Kind := cxbkDropDown;       // whole button opens the menu; cxbkDropDownButton adds a separate arrow
```
# [C++](#tab/tabid-cpp)
```cpp
FButton->DropDownMenu = PopupMenu1;
FButton->Kind = cxbkDropDown;       // whole button opens the menu; cxbkDropDownButton adds a separate arrow
```
***

## Colors

`Colors` (`TcxButtonColors`) holds a background and a text color per state: `Default`/`DefaultText` (the default or
focused button), `Normal`/`NormalText`, `Hot`/`HotText`, `Pressed`/`PressedText`, `Disabled`/`DisabledText`
(`clDefault` = look & feel color).

- **Text colors work under skins**; the background colors are used only without a skin (a skin paints its own
  button element).
- An unassigned `NormalText` falls back to `DefaultText`, but `HotText`/`PressedText` do not fall back — set them
  too, or the text switches to the skin color on hover/press.
- For a link-like command button, a common choice is the skin's hyperlink color:
  `RootLookAndFeel.Painter.DefaultHyperlinkTextColor` (unit `cxLookAndFeels`), assigned at run time.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxButtons, cxLookAndFeels;
var
  AColor: TColor;
begin
  AColor := RootLookAndFeel.Painter.DefaultHyperlinkTextColor;
  btnLink.Colors.DefaultText := AColor;
  btnLink.Colors.HotText := AColor;
  btnLink.Colors.PressedText := AColor;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxButtons.hpp"
#include "cxLookAndFeels.hpp"
TColor AColor = RootLookAndFeel()->Painter->DefaultHyperlinkTextColor();
btnLink->Colors->DefaultText = AColor;
btnLink->Colors->HotText = AColor;
btnLink->Colors->PressedText = AColor;
```
***

## Troubleshooting

- **`TcxButton` shows no glyph**: assign `OptionsImage.Glyph` (bitmap or SVG) or `OptionsImage.Images` +
  `OptionsImage.ImageIndex`, and use a glyph-inclusive `PaintStyle` (`bpsDefault` or `bpsGlyph`).
- **`E2003 Undeclared identifier: 'blGlyphTop'`**: add `Vcl.Buttons` to `uses` (`TButtonLayout` lives there).
- **`Colors.Normal`/`Hot` have no effect**: a skin is active — only the `*Text` colors apply under a skin.
- **Toolbar-style button steals focus from the editor**: `SpeedButtonOptions.CanBeFocused = False`.
