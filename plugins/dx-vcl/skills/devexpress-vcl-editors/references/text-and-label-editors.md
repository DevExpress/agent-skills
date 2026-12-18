# Text Editors (Mask, Memo, MRU, Popup, BLOB, Hyperlink) — DevExpress ExpressEditors (VCL)

Reference for the ExpressEditors text-oriented editors. Every editor is configured through its `Properties` object;
its value is usually the inherited `EditValue` (unless noted). Labels (`TcxLabel`, `TdxFormattedLabel`) →
[labels.md](labels.md); `TcxRichEdit` → [rich-edit.md](rich-edit.md); `TdxTokenEdit` → [token-edit.md](token-edit.md).

## When You Need This

- `TcxMaskEdit`, `TcxMemo`, `TcxMRUEdit`, `TcxPopupEdit`, `TcxBlobEdit`, `TcxHyperLinkEdit`

## TcxMaskEdit (unit `cxMaskEdit`)

Single-line text editor with input-mask validation.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The editor's value |
| `Properties.EditMask` | `TcxMaskEditProperties` | Input mask restricting characters/format |
| `Properties.MaskKind` | `TcxMaskEditProperties` | Mask type: `emkStandard` (default), `emkRegExpr`, or `emkRegExprEx` (regular expression with auto-complete) |
| `Properties.CaseInsensitive` | `TcxMaskEditProperties` | Case handling for the mask |
| `Properties.ValidateOnEnter` | `TcxMaskEditProperties` | Validate the input when the user presses Enter (default `True` for mask editors) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxMaskEdit;
FMask := TcxMaskEdit.Create(Self);
FMask.Parent := Self;
FMask.Properties.EditMask := '000-00-0000';  // e.g. an SSN-style mask
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxMaskEdit.hpp"
#pragma link "cxMaskEdit"
FMask = new TcxMaskEdit(this);
FMask->Parent = this;
FMask->Properties->EditMask = "000-00-0000";  // e.g. an SSN-style mask
```
***

### Standard mask characters (`MaskKind := emkStandard`, the default)

`Properties.EditMask` is a string with up to three semicolon-separated fields: `<mask>;<save-literals 0|1>;<blank-char>`
(for example `!\(999\) 000-0000;1;_`: the mask itself, `1` = keep the literal characters in `Text`/`EditValue`
(`0` = strip them), and `_` = the placeholder shown for characters not yet entered). The user types `5551234567`
and sees `(555) 123-4567`: the brackets, space and dash are inserted automatically. `.dfm`:
`Properties.EditMask = '!\(999\) 000-0000;1;_'` on a `TcxMaskEdit` (`MaskKind` defaults to `emkStandard`).

| Character | Meaning in the mask |
|---|---|
| `L` | Requires an alphabetic character |
| `l` | Permits (does not require) an alphabetic character |
| `A` | Requires an alphanumeric character |
| `a` | Permits (does not require) an alphanumeric character |
| `C` | Requires any character |
| `c` | Permits (does not require) any character |
| `0` | Requires a numeric character |
| `9` | Permits (does not require) a numeric character |
| `#` | Permits a numeric character or `+`/`-`, not required |
| `:` / `/` | Time / date separator (from regional settings unless overridden) |
| `<` / `>` / `<>` | Force lowercase / force uppercase / no case conversion for the characters that follow |
| `!` | Represent optional characters as leading (rather than trailing) blanks |
| `\` | Treat the following mask character as a literal |
| space | A literal space (write a real space; `_` in the mask is a literal underscore, not a space as in `TMaskEdit`) |
| any other character | Literal character, inserted automatically and skipped over while editing |

### Regular-expression masks (`emkRegExpr`, `emkRegExprEx`)

Mostly standard syntax — `[ ]`, `[^ ]`, `( | )`, `*`, `+`, `?`, `{n}`, `{n,}`, `{n,m}`, `\d \D \w \W \s \S`, `.`,
`\xNN` — with DevExpress specifics: **spaces are ignored unless quoted**, literal strings go in single quotes
(`'I like '`; `''` = one quote), `:` and `/` are the regional time/date separators. `emkRegExprEx` also
auto-completes input while only one continuation is possible.

```delphi
FMask.Properties.MaskKind := emkRegExpr;
FMask.Properties.EditMask := '[\w\-.]+\@[\w\-]+(\.[\w\-]+)+';   // e-mail
// 24-hour time: ([01]?\d|2[0-3]):[0-5]\d:[0-5]\d
```
C++: `FMask->Properties->MaskKind = emkRegExpr;` (double the backslashes in C++ string literals).

---

## TcxMemo (unit `cxMemo`)

Multi-line plain-text editor. Its content is the `Lines` (`TStrings`) collection.

| Member | On | Description |
|---|---|---|
| `Lines` | editor (from `TcxCustomMemo`) | Text content (`TStrings`) |
| `Properties.WordWrap` | `TcxMemoProperties` | Wrap long lines |
| `Properties.ScrollBars` | `TcxMemoProperties` | Scroll bar visibility |
| `Properties.VisibleLineCount` | `TcxMemoProperties` | Preferred visible line count |
| `Properties.WantReturns` / `WantTabs` | `TcxMemoProperties` | Enter / Tab is inserted into the text instead of moving focus |
| `Properties.Alignment` | `TcxMemoProperties` | `TAlignment` directly (`taLeftJustify`, ...) — not `Alignment.Horz` as on single-line editors |
| `Properties.CharCase` / `Properties.MaxLength` | text properties | Case conversion / character limit (0 = none) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxMemo;
FMemo := TcxMemo.Create(Self);
FMemo.Parent := Self;
FMemo.Properties.WordWrap := True;
FMemo.Lines.Add('First line');
FMemo.Lines.Add('Second line');
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxMemo.hpp"
#pragma link "cxMemo"
FMemo = new TcxMemo(this);
FMemo->Parent = this;
FMemo->Properties->WordWrap = true;
FMemo->Lines->Add("First line");
FMemo->Lines->Add("Second line");
```
***

---

## TcxMRUEdit (unit `cxMRUEdit`)

Single-line text editor that shows a drop-down of most-recently-used items.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | Current text value |
| `Properties.MaxItemCount` | `TcxMRUEditProperties` | Max items in the MRU drop-down |
| `Properties.LookupItems` | `TcxMRUEditProperties` | The MRU list (`.dfm`: `Properties.LookupItems.Strings = (...)`); entered values are added to it |
| `Properties.ShowEllipsis` | `TcxMRUEditProperties` | Show the ellipsis button (default `True`) |
| `Properties.OnButtonClick` | `TcxMRUEditProperties` | Ellipsis-button click — a plain `TNotifyEvent` `(Sender: TObject)`, unlike `TcxButtonEdit`'s `(Sender; AButtonIndex)` |
| `Properties.DropDownRows` / `DropDownSizeable` | drop-down properties | Visible rows / resizable list |

A search box without the ellipsis button and without the hot-track/shadow/border padding (verified):

```dfm
object mruSearch: TcxMRUEdit
  Left = 8
  Top = 8
  Properties.ImmediatePost = True
  Properties.ShowEllipsis = False
  Properties.OnChange = mruSearchPropertiesChange
  Style.HotTrack = False
  Style.Shadow = False
  Style.TransparentBorder = False
  TabOrder = 0
  Width = 280
end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxMRUEdit;
FMRU := TcxMRUEdit.Create(Self);
FMRU.Parent := Self;
FMRU.Properties.MaxItemCount := 10;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxMRUEdit.hpp"
#pragma link "cxMRUEdit"
FMRU = new TcxMRUEdit(this);
FMRU->Parent = this;
FMRU->Properties->MaxItemCount = 10;
```
***

---

## TcxPopupEdit (unit `cxDropDownEdit`)

Text editor that embeds an arbitrary control in its drop-down window.

| Member | On | Description |
|---|---|---|
| `Properties.PopupControl` | `TcxCustomPopupEditProperties` | The control embedded in the drop-down (`TControl`) |
| `Properties.PopupSizeable` | `TcxCustomPopupEditProperties` | Whether the drop-down is resizable |
| `Properties.ImmediateDropDownWhenActivated` | `TcxPopupEditProperties` | Auto-open on activation |
| `Properties.PopupSysPanelStyle` | `TcxCustomDropDownEditProperties` | Bottom panel with a size grip and a close (×) button (default `False`: the popup closes only when focus leaves it) |
| `Properties.PopupWidth` / `PopupHeight` / `PopupAutoSize` | `TcxCustomDropDownEditProperties` | Drop-down size (`PopupAutoSize` default `True`) |
| `Properties.OnInitPopup` / `OnCloseUp` | `TcxCustomDropDownEditProperties` | Before the popup opens (sync the embedded control) / after it closes |
| `DroppedDown` | editor (`TcxCustomDropDownEdit`) | `True`/`False` opens/closes the drop-down from code |

**What to use as `PopupControl`**: any `TControl` that is on the form. When nothing specific is asked for, use a list
control for a single choice (`TcxListBox`, `TcxTreeView`). For several inputs, use a container (`TdxPanel` or
`TcxGroupBox`) with child controls (a memo plus OK/Cancel `TcxButton`s, for example). The editor does not read the
embedded control by itself. In the child control's event (a list's `OnClick`, an OK button's `OnClick`), copy the
choice into the editor's `EditValue` and close the popup with `DroppedDown := False`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxDropDownEdit;
FPopup := TcxPopupEdit.Create(Self);
FPopup.Parent := Self;
FPopup.Properties.PopupControl := MyListBox;  // any TControl on the form
FPopup.Properties.PopupSizeable := True;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxDropDownEdit.hpp"
#pragma link "cxDropDownEdit"
FPopup = new TcxPopupEdit(this);
FPopup->Parent = this;
FPopup->Properties->PopupControl = MyListBox;  // any TControl on the form
FPopup->Properties->PopupSizeable = true;
```
***

---

## TcxBlobEdit (unit `cxBlobEdit`)

Binary Large Object (BLOB) editor; the data kind is set by `Properties.BlobEditKind`.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The BLOB data |
| `Properties.BlobEditKind` | `TcxCustomBlobEditProperties` | Kind of stored data (`TcxBlobEditKind`, below) |
| `Properties.BlobPaintStyle` | `TcxCustomBlobEditProperties` | How the edit box indicates the data kind (`TcxBlobPaintStyle`, below) |
| `Properties.PictureAutoSize` | `TcxCustomBlobEditProperties` | Auto-size a picture BLOB |
| `Properties.MemoWordWrap` | `TcxCustomBlobEditProperties` | Wrap text in a memo BLOB |
| `Properties.MemoCharCase` / `MemoScrollBars` / `MemoMaxLength` / `MemoWantReturns` / `MemoWantTabs` | `TcxCustomBlobEditProperties` | Drop-down memo options (`ecNormal`..., `ssNone`/`ssHorizontal`/`ssVertical`/`ssBoth`, 0 = no limit, default `True`/`True`) |
| `Properties.PictureGraphicClassName` (string) / `PictureGraphicClass` | `TcxCustomBlobEditProperties` | Graphic class for a picture BLOB — set `'TdxSmartImage'` (unit `dxGDIPlusClasses`) so PNG/JPEG/GIF/SVG data loads, not only BMP; same idea as `TcxImage.Properties.GraphicClassName` |
| `Properties.PopupWidth` / `PopupHeight` | drop-down properties | Drop-down size (a picture needs a larger drop-down than a memo) |

`.dfm` for a picture BLOB (the same lines work on `TcxDBBlobEdit` and on a `TcxEditRepositoryBlobItem` / grid column) (verified):

```dfm
object cxBlobEdit1: TcxBlobEdit
  Left = 16
  Top = 16
  Properties.BlobEditKind = bekPict
  Properties.PictureGraphicClassName = 'TdxSmartImage'
  Properties.PopupHeight = 275
  Properties.PopupWidth = 470
  TabOrder = 0
  Width = 200
end
```

An unbound picture BLOB's `EditValue` is the image file's raw bytes as an `AnsiString` — load a file with
`TdxSmartImage.LoadFromFile`, `SaveToStream` into a `TMemoryStream`, copy the stream into an `AnsiString`, and assign it.

Both enums are declared in `cxBlobEdit`:

| Enum (property) | Values |
|---|---|
| `TcxBlobEditKind` (`BlobEditKind`) | `bekAuto` (kind taken from the dataset field — data-aware `TcxDBBlobEdit` only), `bekMemo` (text, editable in the drop-down memo), `bekPict` (image, editable in the drop-down), `bekOle` / `bekBlob` (OLE / raw binary data — display only; editing must be implemented by you) |
| `TcxBlobPaintStyle` (`BlobPaintStyle`) | `bpsIcon` (default, a kind icon), `bpsDefault` (`(memo)` / `(picture)` text), `bpsText` (memo text itself) |

For a standalone (unbound) BLOB edit, set `BlobEditKind` explicitly to `bekMemo` or `bekPict` — `bekAuto` has no field to read.

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxBlobEdit;
FBlob := TcxBlobEdit.Create(Self);
FBlob.Parent := Self;
FBlob.Properties.BlobEditKind := bekMemo;
FBlob.Properties.BlobPaintStyle := bpsText;
FBlob.Properties.MemoWordWrap := True;
FBlob.EditValue := 'Notes stored as a memo BLOB';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxBlobEdit.hpp"
#pragma link "cxBlobEdit"
FBlob = new TcxBlobEdit(this);
FBlob->Parent = this;
FBlob->Properties->BlobEditKind = bekMemo;
FBlob->Properties->BlobPaintStyle = bpsText;
FBlob->Properties->MemoWordWrap = true;
FBlob->EditValue = "Notes stored as a memo BLOB";
```
***

---

## TcxHyperLinkEdit (unit `cxHyperLinkEdit`)

Hyperlink editor; `EditValue` holds the URL/command text.

| Member | On | Description |
|---|---|---|
| `EditValue` | editor (from `TcxCustomEdit`) | The hyperlink URL |
| `Properties.SingleClick` | `TcxCustomHyperLinkEditProperties` | Activate on a single click |
| `Properties.Prefix` / `UsePrefix` | `TcxCustomHyperLinkEditProperties` | Prefix (e.g., `http://`) handling |
| `Properties.LinkColor` | `TcxCustomHyperLinkEditProperties` | Link color |
| `Properties.OnStartClick` | `TcxCustomHyperLinkEditProperties` | Executes when the link is activated |

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxHyperLinkEdit;
FLink := TcxHyperLinkEdit.Create(Self);
FLink.Parent := Self;
FLink.Properties.SingleClick := True;
FLink.EditValue := 'https://www.devexpress.com';
```
# [C++](#tab/tabid-cpp)
```cpp
#include "cxHyperLinkEdit.hpp"
#pragma link "cxHyperLinkEdit"
FLink = new TcxHyperLinkEdit(this);
FLink->Parent = this;
FLink->Properties->SingleClick = true;
FLink->EditValue = "https://www.devexpress.com";
```
***

---

## Troubleshooting

- **Mask not applied**: set `Properties.MaskKind` appropriately for the `Properties.EditMask` you use.
