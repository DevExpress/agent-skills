# Color, Font & Shell Pickers — DevExpress ExpressEditors (VCL)

Pick a color (`TcxColorComboBox`, `TdxColorEdit`), a font name (`TcxFontNameComboBox`), or a shell path (`TcxShellComboBox`).

## When You Need This

- `TcxColorComboBox`, `TdxColorEdit`, `TcxFontNameComboBox`, `TcxShellComboBox`

## TcxColorComboBox (unit `cxColorComboBox`)

Combo box for picking a color; the selected color is `EditValue`.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The selected color |
| `Properties.DefaultColor` | `TcxCustomColorComboBoxProperties` | Default color |
| `Properties.CustomColors` | `TcxCustomColorComboBoxProperties` | Custom color list |
| `Properties.ColorComboStyle` | `TcxCustomColorComboBoxProperties` | Display style |
| `Properties.AllowSelectColor` | `TcxCustomColorComboBoxProperties` | Allow custom color selection |
| `Properties.Items` | `TcxCustomColorComboBoxProperties` | The color list actually shown in the drop-down (`TcxColorComboBoxItems`) |
| `Properties.PrepareList` | `TcxCustomColorComboBoxProperties` | Named color list loaded on init (Delphi/HTML4/X11/X11 ordered) |
| `Properties.PrepareDelphiColorList` / `PrepareHTML4ColorList` / `PrepareX11ColorList` / `PrepareX11OrderedColorList` | `TcxCustomColorComboBoxProperties` | Methods that (re)populate `Items` with a predefined color list at run time |
| `Properties.DropDownListStyle` | `TcxCustomColorComboBoxProperties` | `lsFixedList` (default) restricts input to the list; `lsEditList` also flips `AllowSelectColor` to `True` |
| `Properties.OnSelectCustomColor` | `TcxCustomColorComboBoxProperties` | Fires when a user picks a custom color via the color dialog; lets you veto/replace it |
| `ColorValue` (`TColor`) | editor | Typed access to the selected color (`.dfm`: `ColorValue = clBlack`) |
| `Properties.ColorBoxAlign` / `ColorBoxWidth` | `TcxCustomColorComboBoxProperties` | Color swatch side (`cbaLeft`, `cbaRight`) / swatch width |
| `Properties.ColorDialogType` / `ColorDialogShowFull` | `TcxCustomColorComboBoxProperties` | Dialog opened by the ellipsis button (needs `AllowSelectColor`): `cxcdtDefault` (Windows), `cxcdtAdvanced` (DevExpress `TdxColorDialog` look), `cxcdtCustom` → MCP; open the Windows dialog expanded |
| `Properties.ShowDescriptions` | `TcxCustomColorComboBoxProperties` | Show color names next to the swatch |
| `Properties.IncrementalFiltering` / `IncrementalFilteringOptions` | combo properties | Filter colors by typed name ([shared options](editors-and-properties.md#options-shared-by-many-editors)) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxColorComboBox;
FColor := TcxColorComboBox.Create(Self);
FColor.Parent := Self;
FColor.Properties.DefaultColor := clWhite;
FColor.EditValue := clRed;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxColorComboBox.hpp"
#pragma link "cxColorComboBox"
FColor = new TcxColorComboBox(this);
FColor->Parent = this;
FColor->Properties->DefaultColor = clWhite;
FColor->EditValue = clRed;
```
***

### Restrict the selectable colors

`Items` starts with the standard Delphi colors. Combine two settings:

1. **Limit the list**: build `Items` yourself, or call a `Prepare*ColorList` method for a built-in named palette.
2. **Block arbitrary colors**: keep `AllowSelectColor = False` (default; the ellipsis button opens no color dialog)
   and `DropDownListStyle = lsFixedList` — switching to `lsEditList` silently sets `AllowSelectColor` to `True`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxColorComboBox;
FColor := TcxColorComboBox.Create(Self);
FColor.Parent := Self;

// Option A: restrict to a hand-picked set of colors
FColor.Properties.Items.Clear;
FColor.Properties.Items.AddColor(clRed, 'Red');
FColor.Properties.Items.AddColor(clLime, 'Lime');
FColor.Properties.Items.AddColor(clBlue, 'Blue');

// Option B: restrict to a predefined named palette instead
// FColor.Properties.PrepareHTML4ColorList(False, False);

FColor.Properties.AllowSelectColor := False; // no color-dialog escape hatch
FColor.Properties.DropDownListStyle := lsFixedList; // no free-text entry
FColor.EditValue := clRed;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxColorComboBox.hpp"
#pragma link "cxColorComboBox"
FColor = new TcxColorComboBox(this);
FColor->Parent = this;

// Option A: restrict to a hand-picked set of colors
FColor->Properties->Items->Clear();
FColor->Properties->Items->AddColor(clRed, "Red");
FColor->Properties->Items->AddColor(clLime, "Lime");
FColor->Properties->Items->AddColor(clBlue, "Blue");

// Option B: restrict to a predefined named palette instead
// FColor->Properties->PrepareHTML4ColorList(false, false);

FColor->Properties->AllowSelectColor = false; // no color-dialog escape hatch
FColor->Properties->DropDownListStyle = lsFixedList; // no free-text entry
FColor->EditValue = clRed;
```
***

To allow the color dialog but constrain the result, handle `OnSelectCustomColor`: reassign `AColor` to force an
approved value; set `AddToList := False` to keep the pick out of `Items`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxColorComboBox1PropertiesSelectCustomColor(Sender: TObject;
  var AColor: TColor; var AColorDescription: string; var AddToList: Boolean);
begin
  if (AColor <> clRed) and (AColor <> clLime) and (AColor <> clBlue) then
  begin
    AColor := clRed;      // snap disallowed picks back to an approved color
    AddToList := False;   // don't remember it as a new list entry
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxColorComboBox1PropertiesSelectCustomColor(TObject *Sender,
  TColor &AColor, String &AColorDescription, bool &AddToList)
{
  if (AColor != clRed && AColor != clLime && AColor != clBlue)
  {
    AColor = clRed;      // snap disallowed picks back to an approved color
    AddToList = false;   // don't remember it as a new list entry
  }
}
```
***

---

## TdxColorEdit (unit `dxColorEdit`)

Editor that picks a color from a color gallery in a drop-down; the color is `EditValue`.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The selected color |
| `Properties.ColorPalette` | `TdxCustomColorEditProperties` | Which palette layout is shown: `cpStandard`, `cpExtended`, or `cpOffice` (unit `dxColorGallery`) |
| `Properties.ColorSet` | `TdxCustomColorEditProperties` | Which color set fills the palette: `csDefault`, `csTheme1`..`csTheme5`, or `csCustom` (unit `dxColorGallery`) |
| `Properties.OnGetCustomColorSet` | `TdxCustomColorEditProperties` | Fires only when `ColorSet = csCustom`; lets you rewrite the palette's color array before display |
| `Properties.DefaultColor` | `TdxCustomColorEditProperties` | Default color |
| `Properties.ItemSize` | `TdxCustomColorEditProperties` | Size of gallery items |
| `Properties.ShowItemBorders` | `TdxCustomColorEditProperties` | Borders around palette swatches |
| `ColorValue` (`TColor`) | editor | Typed access to the selected color |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxColorEdit;
FColorEdit := TdxColorEdit.Create(Self);
FColorEdit.Parent := Self;
FColorEdit.Properties.DefaultColor := clWhite;
FColorEdit.EditValue := clBlue;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxColorEdit.hpp"
#pragma link "dxColorEdit"
FColorEdit = new TdxColorEdit(this);
FColorEdit->Parent = this;
FColorEdit->Properties->DefaultColor = clWhite;
FColorEdit->EditValue = clBlue;
```
***

### Restrict the color gallery's palette

The drop-down is always a fixed gallery (no typed values), so you control *which* colors it shows:

- **Built-in palette/theme**: `Properties.ColorPalette` (layout) + `Properties.ColorSet` (colors). `cpStandard`
  ignores `ColorSet`; `cpOffice` uses it to pick a theme.
- **Your own colors**: `ColorSet := csCustom` and handle `OnGetCustomColorSet`, which passes the color array
  (`ASet`) to rewrite in place just before the palette is populated. Length depends on `ColorPalette`: 15
  (`cpStandard`), 40 (`cpExtended`), 20 (`cpOffice`: 10 theme + 10 standard).

Example — swaps the theme and standard halves of a `cpOffice` palette (replace the swap
with your own allow-list):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxColorEdit, dxColorGallery, dxCore;

procedure TForm1.FormCreate(Sender: TObject);
begin
  FColorEdit.Properties.ColorPalette := cpOffice;
  FColorEdit.Properties.ColorSet := csCustom; // fires OnGetCustomColorSet below
end;

procedure TForm1.dxColorEdit1PropertiesGetCustomColorSet(Sender: TObject; var ASet: TColors);
const
  ThemeColorCount = 10;
var
  I: Integer;
  AThemeColor: TColor;
begin
  for I := 0 to ThemeColorCount - 1 do
  begin
    AThemeColor := ASet[I];
    ASet[I] := ASet[I + ThemeColorCount];
    ASet[I + ThemeColorCount] := AThemeColor;
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxColorEdit.hpp"
#include "dxColorGallery.hpp"

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  FColorEdit->Properties->ColorPalette = cpOffice;
  FColorEdit->Properties->ColorSet = csCustom; // fires GetCustomColorSet below
}

void __fastcall TForm1::dxColorEdit1PropertiesGetCustomColorSet(TObject *Sender, TColors &ASet)
{
  const int ThemeColorCount = 10;
  TColor AThemeColor;
  for (int I = 0; I < ThemeColorCount; I++)
  {
    AThemeColor = ASet[I];
    ASet[I] = ASet[I + ThemeColorCount];
    ASet[I + ThemeColorCount] = AThemeColor;
  }
}
```
***

---

## TcxFontNameComboBox (unit `cxFontNameComboBox`)

Combo box that lists font typefaces; `EditValue` is the font name string.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The font name |
| `Properties.FontPreview` | `TcxCustomFontNameComboBoxProperties` | Preview pane under the list: `.Visible` (default `True`), `.PreviewType` (`cxfpFontName` default, `cxfpCustom` shows `.PreviewText`, `cxfpFullAlphabet`), `.Alignment` (default `taCenter`), `.ShowButtons` (bold/italic/underline/strikeout preview toggles) |
| `Properties.ShowFontTypeIcon` | `TcxCustomFontNameComboBoxProperties` | TrueType/raster icon: set of `ftiShowInCombo`, `ftiShowInList` |
| `Properties.UseOwnFont` | `TcxCustomFontNameComboBoxProperties` | Draw each name in its own typeface |
| `Properties.IncrementalFiltering` / `IncrementalFilteringOptions` | combo properties | Filter fonts by typed text |
| `Properties.FontTypes` | `TcxCustomFontNameComboBoxProperties` | Which font types to list |
| `Properties.MaxMRUFonts` | `TcxCustomFontNameComboBoxProperties` | Max MRU fonts |
| `Properties.LoadFontNames` | `TcxCustomFontNameComboBoxProperties` | Overridable font-loading method |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxFontNameComboBox;
FFont := TcxFontNameComboBox.Create(Self);
FFont.Parent := Self;
FFont.EditValue := 'Segoe UI';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxFontNameComboBox.hpp"
#pragma link "cxFontNameComboBox"
FFont = new TcxFontNameComboBox(this);
FFont->Parent = this;
FFont->EditValue = "Segoe UI";
```
***

### Advanced: load font names from a custom source

Override `LoadFontNames` to populate the list from a file:

```delphi
type
  TMyFontNameComboBoxProperties = class(TcxFontNameComboBoxProperties)
  private
    FFileName: string;
    procedure SetFileName(Value: string);
  public
    property FileName: string read FFileName write SetFileName;
    procedure LoadFontNames; override;
  end;

  TMyFontNameComboBox = class(TcxFontNameComboBox)
  public
    class function GetPropertiesClass: TcxCustomEditPropertiesClass; override;
  end;

implementation

procedure TMyFontNameComboBoxProperties.LoadFontNames;
begin
  Self.Items.Clear;
  if FileExists(FFileName) then
    Self.Items.LoadFromFile(FFileName)
  else Exit;
end;

procedure TMyFontNameComboBoxProperties.SetFileName(Value: string);
begin
  if FFileName <> Value then
  begin
    FFileName := Value;
    LoadFontNames;
  end;
end;

class function TMyFontNameComboBox.GetPropertiesClass: TcxCustomEditPropertiesClass;
begin
  Result := TMyFontNameComboBoxProperties;
end;

// Usage:
procedure TForm1.FormCreate(Sender: TObject);
begin
  MyFontNameCombo := TMyFontNameComboBox.Create(Self);
  MyFontNameCombo.Parent := Self;
  TMyFontNameComboBoxProperties(MyFontNameCombo.Properties).FileName := 'c:\FontNames.ini';
end;
```

---

## TcxShellComboBox (unit `cxShellComboBox`)

A combo box combined with a Shell Tree View; `EditValue`/`Path` is the shell item path.

| Member | On | Description |
|---|---|---|
| `Path` | editor | Current shell item path (use this — `AbsolutePath` is deprecated, backward compatibility only) |
| `EditValue` | editor (from `TcxCustomEdit`) | Stored path (absolute or relative) |
| `PopupShellTreeView` | editor | The embedded shell tree view |
| `AbsolutePIDL` / `Properties.OnChange` | editor / properties | Current folder as a PIDL / folder changed |

Repository item: `TcxEditRepositoryShellComboBoxItem` (unit `cxShellEditRepositoryItems`). The shell tree/list views
and the shell breadcrumb are in [shell-and-breadcrumb-controls.md](shell-and-breadcrumb-controls.md#shell-controls-file-explorer-ui).

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxShellComboBox;
FShell := TcxShellComboBox.Create(Self);
FShell.Parent := Self;
FShell.Path := 'C:\';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxShellComboBox.hpp"
#pragma link "cxShellComboBox"
FShell = new TcxShellComboBox(this);
FShell->Parent = this;
FShell->Path = "C:\\";
```
***

## Troubleshooting

- **`TcxColorComboBox` accepts any color**: keep `AllowSelectColor = False` and `DropDownListStyle = lsFixedList` (`lsEditList` re-enables the dialog); to keep the dialog but constrain picks, handle `OnSelectCustomColor`.
- **`TdxColorEdit` shows unwanted colors**: `ColorSet := csCustom` + `OnGetCustomColorSet`; the `ASet` size follows `ColorPalette` (15/40/20).
