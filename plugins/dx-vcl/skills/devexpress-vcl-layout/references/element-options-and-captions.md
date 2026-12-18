# Element Options, Captions & Alignment — ExpressLayoutControl

Options shared by layout groups and items, caption and control areas, BBCode captions, and alignment constraints. Groups are in [groups.md](groups.md); auxiliary items in [auxiliary-items.md](auxiliary-items.md).

## When You Need This

- Set sizes, alignment, padding, or visibility of a group or item
- Position the caption or the control inside an item
- Use BBCode formatting or hyperlinks in captions
- Align items across groups

## Element Options (Groups and Items)

| Member | Description |
|---|---|
| `SizeOptions.Width` / `.Height` (in code also `Width` / `Height`) | Size in pixels. `0` = automatic. In a `.dfm` write only `SizeOptions.*` — `Width`/`Height` are public and fail to load |
| `SizeOptions.MaxWidth` / `.MaxHeight` | Upper limit for the automatic size |
| `SizeOptions.SizableHorz` / `.SizableVert` | Per-element override of `LayoutControl.OptionsItem.SizableHorz`/`SizableVert` (user resizing in customization mode). Separators and splitters are not resizable by default |
| `AlignHorz` / `AlignVert` | `ahLeft`/`ahCenter`/`ahRight`/`ahClient`/`ahParentManaged` (default) and `avTop`/`avCenter`/`avBottom`/`avClient`/`avParentManaged`. In a vertical group `AlignVert := avCenter` positions the item in the **whole** group height, not in its slot: it is centered over its siblings and overlaps them (verified with a label item under a row of editors). Use `avCenter` to center text next to taller controls in a **horizontal** group; in a vertical group leave the default |
| `Offsets` / `Padding` | Extra spacing around/inside the element |
| `CaptionOptions.Visible` / `.AlignHorz` (`TAlignment`) / `.AlignVert` / `.Hint` | Caption visibility, text alignment, hint |
| `AllowRemove` | Whether users can hide the element by dragging it out in customization mode |
| Item: `ControlOptions.ShowBorder` / `.AlignHorz` / `.AlignVert` / `.MinWidth` / `.MinHeight` | Linked control border, alignment, and minimum size inside the item |
| Group: `ShowBorder` | Group border |
| Group: `Expanded` / `ButtonOptions.ShowExpandButton` | Collapsed state / expand button (default `False`). Events: `OnExpanding`/`OnCollapsing` (`procedure(Sender: TObject; var Allow: Boolean)`; `Allow := False` cancels), `OnExpanded`/`OnCollapsed` (`TNotifyEvent`) |
| Group: `ButtonOptions.CheckBox` / `.Buttons` | Caption check box (see [Group Caption Check Box](groups.md#group-caption-check-box)) / custom action buttons (see [Group Action Buttons](groups.md#group-action-buttons)) |
| Group: `Locked` | Users cannot change the group's *internal* layout in customization mode. Moving or hiding the group is still allowed. `LayoutControl.OptionsItem.ShowLockedGroupChildren := False` (default `True`) also hides its children from the runtime Customization Form's tree |
| Group: `ScrollOptions.Horizontal` / `.Vertical` | `smNone` (default; parent scrolls) / `smAuto` / `smIndependent` (own scrollbar when content overflows). Limit the group size (`SizeOptions.Height`) so the scroll bar can appear |
| Group: `WrapItemsMode` | Wrap children to new lines when the layout gets narrow: `wmParentManaged` (default; root follows `OptionsItem.AllowGroupWrapItems`, default `False`) / `wmNone` / `wmImmediateChildren` (this group's items) / `wmAllChildren` (also nested groups). Never wraps a tabbed group or a group with fewer than two children, and is suspended in customization mode |
| Group: `UseIndent` | Margins between child element edges |
| Group: `ItemControlAreaAlignment` | `catDefault` (controls of sibling items start at a common line, whatever the caption lengths) / `catNone` (each control follows its own caption) / `catAuto` / `catOwn`. Works within one group only — across groups use [Alignment Constraints](#alignment-constraints). Applies only while `LayoutControl.OptionsItem.AutoControlAreaAlignment` and the item's `ControlOptions.AutoControlAreaAlignment` are `True` (both default); `False` on one item lets its control follow its own caption |
| Group / item: `OnCaptionClick` (`TNotifyEvent`) | Click on the caption |
| Group: `RoundedMode` / item: `ControlOptions.RoundedMode` | `TdxDefaultBoolean` (unit `dxCore`) override of the control's rounded corners ([splitters-and-options.md](splitters-and-options.md#rounded-corners)) |

# [Delphi](#tab/tabid-delphi)
```delphi
ALayoutGroup.ShowBorder := False;
ALayoutGroup.ButtonOptions.ShowExpandButton := True;
ALayoutGroup.ScrollOptions.Vertical := smIndependent;
ALayoutItem.SizeOptions.Height := 80;
ALayoutItem.AlignHorz := ahClient;  // Stretch horizontally
ALayoutItem.ControlOptions.ShowBorder := False;
```

# [C++](#tab/tabid-cpp)
```cpp
ALayoutGroup->ShowBorder = false;
ALayoutGroup->ButtonOptions->ShowExpandButton = true;
ALayoutGroup->ScrollOptions->Vertical = smIndependent;
ALayoutItem->SizeOptions->Height = 80;
ALayoutItem->AlignHorz = ahClient;
ALayoutItem->ControlOptions->ShowBorder = false;
```

***

**A row of fields (horizontal group)**: an item that is not `ahClient` keeps its control's width, so a field
created in code stays at the editor's default width while its neighbors stretch. Set `AlignHorz := ahClient` on
the field that should take the free width (City in a City / State / ZIP row) and give the others a fixed
`SizeOptions.Width`. Several `ahClient` items in one row all stretch and share the free width.

## Caption and Control Area Options

`Item.AlignHorz`/`AlignVert` position the *item* in its group; `Item.ControlOptions.AlignHorz`/`AlignVert`
position the *control* inside the item's control area (default `ahClient`/`avClient`: the control fills it).

| Member | Effect |
|---|---|
| `CaptionOptions.ImageIndex` / `.Glyph` / `.VisibleElements` | Caption image ([building-layouts.md](building-layouts.md#nesting-direction-caption-position-glyph)); `[cveImage]` = image only, `[cveText]` = text only |
| `CaptionOptions.Hint` | Hint for the caption |
| `CaptionOptions.AlignHorz` (`TAlignment`, `taRightJustify`, …) | Text alignment inside the caption area |
| `CaptionOptions.Width` | Fixed caption width in pixels (`0` = automatic) |
| `CaptionOptions.WordWrap` | Wrap the caption within `Width` (items and label items). A long label without `WordWrap` + `Width` (or `AlignHorz = ahClient`) widens the whole layout |
| `CaptionOptions.EllipsisPosition` | `epNone` (default) / `epEndEllipsis` / `epPathEllipsis` / `epWordEllipsis` (unit `Vcl.StdCtrls`) — cuts text that does not fit a fixed `Width` |
| `CaptionOptions.ShowAccelChar` | Default `True`: `&` marks an accelerator, so write `&&` for a literal `&` (or set `False`) |
| `ControlOptions.OriginalWidth` / `.OriginalHeight` | The control's own size when `ControlOptions.AlignHorz`/`AlignVert` is not client |
| `ControlOptions.MinWidth` / `.MinHeight` | Lower size limit of the control |
| `Offsets.Left` (`Top`/`Right`/`Bottom`) | Indent one element; inner group space: `Padding` ([look-and-feel-and-captions.md](look-and-feel-and-captions.md#inner-padding-of-one-group-or-item)) |

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  Vcl.StdCtrls;  // epEndEllipsis

ALayoutItem.CaptionOptions.Width := 220;
ALayoutItem.CaptionOptions.AlignHorz := taRightJustify;
ALayoutItem.CaptionOptions.EllipsisPosition := epEndEllipsis;
ALayoutItem.ControlOptions.AlignHorz := ahLeft;   // Control keeps its own width, left-aligned...
ALayoutItem.ControlOptions.OriginalWidth := 90;   // ...of 90 px
ALayoutItem.Offsets.Left := 40;
ALayoutGroup.ItemControlAreaAlignment := catNone;
```

# [C++](#tab/tabid-cpp)
```cpp
ALayoutItem->CaptionOptions->Width = 220;
ALayoutItem->CaptionOptions->AlignHorz = taRightJustify;
ALayoutItem->CaptionOptions->EllipsisPosition = epEndEllipsis;
ALayoutItem->ControlOptions->AlignHorz = ahLeft;
ALayoutItem->ControlOptions->OriginalWidth = 90;
ALayoutItem->Offsets->Left = 40;
ALayoutGroup->ItemControlAreaAlignment = catNone;
```

***

## Formatted Captions & Hyperlinks (BBCode)

Every caption (`CaptionOptions.Text` of items, groups, labels, separators) accepts BBCode-inspired markup — no
switch is needed: `[B]`, `[I]`, `[U]`, `[S]`, `[COLOR=#E67E22]`/`[COLOR=Orange]`, `[BACKCOLOR=…]`, `[SIZE=12]`,
`[FONT=Arial]`, `[SUB]`, `[SUP]`, `[URL=https://…]text[/URL]`, `[HINT=text]…[/HINT]`, `[NOPARSE]`. For a
multi-line label, set `CaptionOptions.WordWrap := True` on a `TdxLayoutLabeledItem` with `AlignHorz = ahClient`.

A click on a `[URL]` link opens its URI in the shell unless a handler sets `AArgs.Handled := True`. Handle
`CaptionOptions.FormattedText.OnHyperlinkClick` (`TdxHyperlinkClickEvent = procedure(Sender: TObject; AArgs:
TdxHyperlinkClickEventArgs) of object`, unit `cxControls`; `AArgs.URI` is read/write, also `Button`, `Shift`,
`HyperlinkIndex`). The element-level `OnHyperlinkClick` an older `.dfm` may contain is deprecated.
Control-wide settings: `OptionsItem.FormattedText` (`HyperlinkColor`, `ShowHyperlinkHint`, events).

Verified `.dfm`:

```dfm
    object liDescription: TdxLayoutLabeledItem
      Parent = lgHeader
      AlignHorz = ahClient
      CaptionOptions.Text = 'Based on [URL=https://www.devexpress.com]DevExpress[/URL]. [B]Bold[/B] text.'
      CaptionOptions.WordWrap = True
      CaptionOptions.FormattedText.OnHyperlinkClick = liDescriptionHyperlinkClick
      Index = 0
    end
```

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxControls, Vcl.Dialogs;

procedure TMyForm.liDescriptionHyperlinkClick(Sender: TObject; AArgs: TdxHyperlinkClickEventArgs);
begin
  AArgs.Handled := MessageDlg('Open ' + AArgs.URI + '?', mtConfirmation, [mbYes, mbNo], 0) <> mrYes;
end;

// Highlight an item caption, for example, for a failed validation
liCity.CaptionOptions.Text := '[B]City:[/B]';
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxControls.hpp"

void __fastcall TMyForm::liDescriptionHyperlinkClick(TObject *Sender, TdxHyperlinkClickEventArgs *AArgs)
{
  AArgs->Handled = MessageDlg("Open " + AArgs->URI + "?", mtConfirmation,
    TMsgDlgButtons() << mbYes << mbNo, 0) != mrYes;
}

liCity->CaptionOptions->Text = "[B]City:[/B]";
```

***

To restore a plain caption later, keep the original text in a field; do not strip tags from `Text`.

## Alignment Constraints

The control automatically aligns controls whose items share an edge. To align items or groups that
are not aligned automatically (for example, across groups), use code:

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AConstraint: TdxLayoutAlignmentConstraint;
begin
  AConstraint := dxLayoutControl1.CreateAlignmentConstraint;
  AConstraint.Kind := ackLeft;  // ackLeft (default) / ackTop / ackRight / ackBottom
  AConstraint.AddItem(dxLayoutItem1);
  AConstraint.AddItem(dxLayoutItem2);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TdxLayoutAlignmentConstraint *AConstraint = dxLayoutControl1->CreateAlignmentConstraint();
AConstraint->Kind = ackLeft;
AConstraint->AddItem(dxLayoutItem1);
AConstraint->AddItem(dxLayoutItem2);
```

***

An element joins at most one constraint of each kind (`Element.AlignmentConstraint`). A constraint is
destroyed automatically when fewer than two elements use it.
