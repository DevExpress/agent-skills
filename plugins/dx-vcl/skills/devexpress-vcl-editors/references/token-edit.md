# Token Edit (TdxTokenEdit) — DevExpress ExpressEditors (VCL)

Tag/recipient editor that turns typed words into tokens. Other text editors → [text-and-label-editors.md](text-and-label-editors.md).

## When You Need This

- `TdxTokenEdit`

## TdxTokenEdit (unit `dxTokenEdit`)

Turns typed words into clickable tokens (tags, e-mail addresses). Data-aware: `TdxDBTokenEdit` (`dxDBTokenEdit`).
`EditValue`/`Text` is the token texts joined by `Properties.EditValueDelimiter` (default `;`).

| Member | Description |
|---|---|
| `Properties.Tokens.Add(AText, ADisplayText = '', AHint = '', AGlyph = nil, AImageIndex = -1)` | Predefined token (`TdxTokenEditToken`: `Text` = ID stored in `EditValue`, `DisplayText` shown, `Hint`, `Glyph`, `ImageIndex`); `Tokens.FindByText(AText)` returns `nil` if none |
| `Properties.Images` | Image list for token `ImageIndex` |
| `Properties.AllowAddCustomTokens` | Accept words that match no predefined token (default `True`) |
| `Properties.EditValueDelimiter` (`Char`) / `InputDelimiters` (string, default `',;'`) | Separator in `EditValue` / characters that finish a token while typing |
| `Properties.GlyphPosition` (default `teepLeft`) / `CloseGlyphPosition` (default `teepRight`) | `teepNone`, `teepLeft`, `teepRight` |
| `Properties.MaxLineCount` (0 = unlimited), `PostEditValueOnFocusLeave`, `ReadOnly`, `ImmediatePost` | Layout / posting |
| `Properties.ValidateOnEnter`, `ValidationOptions` (e.g. `[evoShowErrorIcon, evoAllowLoseFocus]`), `OnValidate` | Validate the typed addresses on Enter / focus loss; show an error icon instead of an exception |
| `Properties.Lookup.Active` (default `True`), `.Sorted`, `.DropDownRows`, `.DisplayMask` | Suggestion drop-down for predefined tokens |
| `Properties.Lookup.FilterMode` / `.FilterSources` | `tefmStartsWith`, `tefmContains` (default) / set of `tefsText`, `tefsDisplayText` |
| `Properties.OnTokenClick` / `OnTokenGlyphClick` `(Sender: TObject; const ATokenText: string; AToken: TdxTokenEditToken)` | Token or token-glyph click (`AToken` is `nil` for a custom token) |
| `Properties.OnTokenAdd` / `OnTokenDelete` `(Sender; const ATokenText: string; AToken; var AAllow: Boolean)` | Veto adding/removing a token |

Verified `.dfm`:

```dfm
object dxTokenEdit1: TdxTokenEdit
  Left = 16
  Top = 16
  Properties.Tokens = <
    item
      DisplayText = 'January'
      Text = 'Jan'
    end
    item
      DisplayText = 'February'
      Text = 'Feb'
    end>
  Properties.Lookup.FilterMode = tefmStartsWith
  Properties.OnTokenDelete = dxTokenEdit1PropertiesTokenDelete
  TabOrder = 0
  Text = 'Jan'
  Width = 300
end
object teTo: TdxTokenEdit
  Left = 8
  Top = 40
  Properties.Images = ilContacts
  Properties.ImmediatePost = True
  Properties.Lookup.FilterSources = [tefsDisplayText]
  Properties.MaxLineCount = 3
  Properties.PostEditValueOnFocusLeave = True
  Properties.Tokens = <>
  Properties.ValidateOnEnter = True
  Properties.ValidationOptions = [evoShowErrorIcon, evoAllowLoseFocus]
  Properties.OnValidate = teToPropertiesValidate
  TabOrder = 1
  Width = 300
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxTokenEdit, dxMessageDialog;
dxTokenEdit1.Properties.Tokens.Add('delphi', 'Delphi');
dxTokenEdit1.Properties.AllowAddCustomTokens := False;
dxTokenEdit1.EditValue := 'delphi;Jan';

procedure TMyForm.dxTokenEdit1PropertiesTokenDelete(Sender: TObject; const ATokenText: string;
  AToken: TdxTokenEditToken; var AAllow: Boolean);
begin
  AAllow := dxMessageDlg('Delete ' + ATokenText + '?', mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxTokenEdit.hpp"
#include "dxMessageDialog.hpp"
#pragma link "dxTokenEdit"
dxTokenEdit1->Properties->Tokens->Add("delphi", "Delphi");
dxTokenEdit1->Properties->AllowAddCustomTokens = false;
dxTokenEdit1->EditValue = "delphi;Jan";

void __fastcall TMyForm::dxTokenEdit1PropertiesTokenDelete(TObject *Sender, const UnicodeString ATokenText,
  TdxTokenEditToken *AToken, bool &AAllow)
{
  AAllow = dxMessageDlg("Delete " + ATokenText + "?", mtConfirmation, TMsgDlgButtons() << mbYes << mbNo, 0) == mrYes;
}
```
***

With `AllowAddCustomTokens = False` an unknown word is rejected through validation: handle `Properties.OnValidate`,
check `Properties.Tokens.FindByText(DisplayValue) = nil`, and set `Error`/`ErrorText`
([input-validation.md](input-validation.md#validating-user-input)).

## Troubleshooting

- **Unknown words become tokens**: set `Properties.AllowAddCustomTokens = False` and validate in `Properties.OnValidate`.
- **`EditValue` not posted until Enter**: set `Properties.PostEditValueOnFocusLeave = True` (and `ImmediatePost` for data-aware use).
