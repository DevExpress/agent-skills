# Rich Edit (TcxRichEdit) — DevExpress ExpressEditors (VCL)

`TcxRichEdit` (unit `cxRichEdit`; data-aware `TcxDBRichEdit`, unit `cxDBRichEdit`) is a skinnable RTF editor built on
the Windows RichEdit control. Formatting works as in `TRichEdit` (`SelAttributes`, `Paragraph`), plus extended
attributes (`SelAttributes2`, `Paragraph2`). For a full word processor use the separate Rich Edit Control
(**ExpressRichEditControl**).

## When You Need This

- `TcxRichEdit`: URLs, selection attributes, highlight, find, tables

## Properties (`Properties.*`, `TcxRichEditProperties`)

| Member | Description |
|---|---|
| `ReadOnly`, `HideSelection` (`True`), `WordWrap` (`True`), `WantReturns`/`WantTabs`, `MaxLength` | Memo behavior |
| `ScrollBars` (`ssNone` default, `ssHorizontal`, `ssVertical`, `ssBoth`), `HideScrollBars` (`True`) | Scroll bars / hide them when not needed |
| `PlainText` (`False`) | `True` = plain text: `Lines` load/save without RTF |
| `RichEditClass` | `recRichEdit10`, `recRichEdit20`, `recRichEdit41` (default: the newest; required for tables) |
| `AllowObjects` (`False`) | Allow embedded OLE objects/pictures (pasted or loaded RTF images) |
| `AutoURLDetect` (`False`), `ShowURLHint` (`True`) | Detect and underline URLs / show the URL as a hint |
| `OnURLClick(Sender: TcxCustomRichEdit; const URLText: string; Button: TMouseButton)` | A detected URL was clicked (open it with `ShellExecute`) |
| `OnURLMove(Sender: TcxCustomRichEdit; const URLText: string)`, `OnURLHint(Sender; var URLHint: string)` | Mouse over a URL / change its hint |
| `OnSelectionChange` (`TNotifyEvent`) | Caret or selection moved — update toolbar states, caret position |
| `OnChange`, `OnEditValueChanged` | Text changed |
| `ZoomFactor` (`Double`, `1.0` = 100%), `SelectionBar`, `MemoMode`, `StreamModes`, `OnQueryInsertObject`, `OnProtectChange` | Zoom, left selection bar, other options |

Verified `.dfm`:

```dfm
object reMain: TcxRichEdit
  Left = 308
  Top = 32
  Align = alClient
  Properties.AllowObjects = True
  Properties.AutoURLDetect = True
  Properties.HideSelection = False
  Properties.ReadOnly = True
  Properties.RichEditClass = recRichEdit41
  Properties.ScrollBars = ssVertical
  Properties.OnSelectionChange = reMainPropertiesSelectionChange
  Properties.OnURLClick = reMainPropertiesURLClick
  Style.BorderStyle = ebsNone
  Style.Edges = []
  Style.HotTrack = False
  TabOrder = 3
  Height = 400
  Width = 692
end
```

## Editor Members (`TcxCustomRichEdit`)

| Member | Description |
|---|---|
| `Lines` (`LoadFromFile`/`SaveToFile`/`LoadFromStream`, `Text`) | Content (RTF unless `PlainText`) |
| `SelStart`, `SelLength`, `SelText`, `SelectAll`, `ClearSelection` | Selection |
| `CaretPos: TPoint` | Caret position: `Y` = line, `X` = column (0-based) |
| `SelAttributes` (`TTextAttributes`: `Name`, `Size`, `Style`, `Color`) | Character format of the selection |
| `SelAttributes2` (`TcxTextAttributes2`, unit `cxRichEditUtils`) | Extended: **`BackgroundColor`** (highlight), `UnderlineType`, `Weight`, `Offset`, `Protected`, … |
| `Paragraph` (`TParaAttributes`: `Alignment`, `Numbering`, indents) / `Paragraph2` (`TcxParaAttributes2`: `LineSpacing`, `SpaceBefore`/`SpaceAfter`, numbering styles) | Paragraph format |
| `DefAttributes` / `DefAttributes2` | Default character format |
| `FindText(ASearchStr, AStartPos, ALength, AOptions: TSearchTypes; AForward = True): Integer` | Position of the match or -1 (`stMatchCase`, `stWholeWord`; unit `Vcl.ComCtrls`) |
| `Undo`, `CanUndo`, `CopyToClipboard`/`CutToClipboard`/`PasteFromClipboard`, `PasteSpecial`, `InsertObject`, `Print(Caption)` | Editing commands |
| `InnerControl` (`TcxRichInnerEdit`, a `TWinControl`) | The inner RichEdit window — `InnerControl.Handle` for `EM_*` messages the wrapper does not expose |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxRichEdit, cxRichEditUtils;

cxRichEdit1.SelAttributes.Style := cxRichEdit1.SelAttributes.Style + [fsBold];
cxRichEdit1.SelAttributes.Color := clRed;
cxRichEdit1.SelAttributes2.BackgroundColor := clYellow;   // text highlight
cxRichEdit1.Paragraph.Alignment := taCenter;
cxRichEdit1.Properties.ZoomFactor := 1.5;                 // 150 %

procedure TMyForm.reMainPropertiesSelectionChange(Sender: TObject);
begin
  StatusBar1.SimpleText := Format('Line %d, Col %d', [reMain.CaretPos.Y + 1, reMain.CaretPos.X + 1]);
end;

procedure TMyForm.reMainPropertiesURLClick(Sender: TcxCustomRichEdit; const URLText: string; Button: TMouseButton);
begin
  ShellExecute(Handle, 'open', PChar(URLText), nil, nil, SW_SHOWNORMAL);  // Winapi.ShellAPI
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxRichEdit.hpp"
#include "cxRichEditUtils.hpp"
#pragma link "cxRichEdit"

cxRichEdit1->SelAttributes->Style = cxRichEdit1->SelAttributes->Style << fsBold;
cxRichEdit1->SelAttributes->Color = clRed;
cxRichEdit1->SelAttributes2->BackgroundColor = clYellow;
cxRichEdit1->Paragraph->Alignment = taCenter;
cxRichEdit1->Properties->ZoomFactor = 1.5;

void __fastcall TMyForm::reMainPropertiesSelectionChange(TObject *Sender)
{
  StatusBar1->SimpleText = Format("Line %d, Col %d", ARRAYOFCONST((reMain->CaretPos.y + 1, reMain->CaretPos.x + 1)));
}

void __fastcall TMyForm::reMainPropertiesURLClick(TcxCustomRichEdit *Sender, const UnicodeString URLText,
  TMouseButton Button)
{
  ShellExecute(Handle, L"open", URLText.c_str(), NULL, NULL, SW_SHOWNORMAL);
}
```
***

Find and select the next match: `APos := cxRichEdit1.FindText('world', cxRichEdit1.SelStart + cxRichEdit1.SelLength,
Length(cxRichEdit1.Lines.Text), [stWholeWord]); if APos >= 0 then begin cxRichEdit1.SelStart := APos;
cxRichEdit1.SelLength := Length('world'); end;`

## Tables

Tables require `Properties.RichEditClass = recRichEdit41`:

```delphi
uses cxRichEdit, cxRichEditUtils;  // TcxRichEditTableParams
var ATableParams: TcxRichEditTableParams;
begin
  ATableParams := TcxRichEditTableParams.Create;
  try
    ATableParams.ColumnParams[ATableParams.AddColumnParams].Width := 100;
    cxRichEdit1.InsertTable(3, 5, ATableParams);  // InsertTable(AColumnCount, ARowCount, AParams)
  finally
    ATableParams.Free;
  end;
end;
```

## Troubleshooting

- **Pasted/loaded pictures are missing**: set `Properties.AllowObjects = True`.
- **URLs are not underlined / `OnURLClick` never fires**: set `Properties.AutoURLDetect = True`.
- **Selection disappears when focus moves to a toolbar**: set `Properties.HideSelection = False`.
- **RTF codes shown as text**: `Properties.PlainText = True` — set it to `False`.
- **`E2003 Undeclared identifier: 'TcxTextAttributes2'`** (or `TcxRichEditTableParams`): add `cxRichEditUtils` to `uses`.
