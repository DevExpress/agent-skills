# Ribbon Advanced UI — DevExpress ExpressBars (VCL)

Contextual tabs, dialog launcher, ScreenTips, KeyTips, and in-Ribbon gallery basics. Application Menu/Backstage View: [ribbon-application-menu-backstage.md](ribbon-application-menu-backstage.md); Ribbon basics: [ribbon.md](ribbon.md); galleries in depth: [ribbon-galleries.md](ribbon-galleries.md).

| Class/Type | Unit | Purpose |
|---|---|---|
| `TdxRibbonGalleryItem` | `dxRibbonGallery` | In-Ribbon gallery bar item |
| `TdxRibbonContext` | `dxRibbon` | Contextual-tab context |
| `TdxBarScreenTipRepository`, `TdxBarScreenTip` | `dxBar` | Rich tooltips for items, caption buttons, Application/Help button — what the IDE drops (descendants of `TdxScreenTipRepository`/`TdxScreenTip`, unit `dxScreenTip`) |

## When You Need This

- Contextual tabs
- Dialog launcher
- ScreenTips
- KeyTips

## Contextual Tabs

Requires a `TdxRibbonForm` with `Ribbon.SupportNonClientDrawing := True` and `DisableAero := True` in its `FormCreate`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRibbon;
var
  AContext: TdxRibbonContext;
begin
  AContext := dxRibbon1.Contexts.Add;
  AContext.Caption := 'Picture Tools';   // title-bar label
  AContext.Color := clGreen;             // label/tab gradient color
  dxRibbon1.Tabs[2].Context := AContext; // any number of tabs per context
  AContext.Activate;                     // or AContext.Visible := True; hide with Visible := False
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbon.hpp"
TdxRibbonContext *AContext = dxRibbon1->Contexts->Add();
AContext->Caption = "Picture Tools";
AContext->Color = clGreen;
dxRibbon1->Tabs->Items[2]->Context = AContext;
AContext->Activate();                    // or AContext->Visible = true
```

***

In the `.dfm`, contexts are a collection on the Ribbon, and a tab joins one by **index** (`ContextIndex`,
written in the tab block — there is no `Context = ` line). Verified:

```dfm
  object dxRibbon1: TdxRibbon
    ...
    Contexts = <
      item
        Caption = 'Selection Tools'
        Color = clGreen
      end>
    object tabSelection: TdxRibbonTab
      Caption = 'Selection'
      Groups = <
        item
          ToolbarName = 'barSelection'
        end>
      Index = 1
      ContextIndex = 0
    end
  end
```

To show the context without switching to its tab (for example, when a selection appears) call
`dxRibbon1.Contexts[0].Activate(False)` — `Activate(True)`, the default, also selects the context's first tab —
and hide it with `Visible := False`.

## Dialog Launcher (group caption button)

A group's dialog launcher is a caption button of the hosted toolbar (`TdxBar.CaptionButtons`).

# [Delphi](#tab/tabid-delphi)
```delphi
// FontBar: the TdxBar docked in the group; FontClick: TNotifyEvent handler
with FontBar.CaptionButtons.Add do
begin
  KeyTip := 'FN';
  ScreenTip := stFontDialog;   // optional TdxScreenTip (unit dxScreenTip) from a TdxScreenTipRepository
  OnClick := FontClick;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TdxBarCaptionButton *AButton = FontBar->CaptionButtons->Add();
AButton->KeyTip = "FN";
AButton->ScreenTip = stFontDialog;
AButton->OnClick = FontClick;   // void __fastcall FontClick(TObject *Sender)
```

***

In the `.dfm` a caption button is an entry of the toolbar's `CaptionButtons` collection (verified):

```dfm
    object barFont: TdxBar
      Caption = 'Font'
      CaptionButtons = <
        item
          KeyTip = 'FN'
          ScreenTip = stFontDialog
          OnClick = barFontCaptionButtons0Click
        end>
      ...
```

## ScreenTips

A ScreenTip is a rich tooltip: a bold **header**, a **description**, and an optional **footer**, each band with
its own text and glyph. Tips live in a repository component (top-level block of the form); each tip is a named
component nested in it (declare a field for each). Two repository classes, same members:
`TdxBarScreenTipRepository`/`TdxBarScreenTip` (unit `dxBar`, what the IDE drops for bars) and their ancestors
`TdxScreenTipRepository`/`TdxScreenTip` (unit `dxScreenTip`) — any of them works for bar items and for controls.

Bar items (`TdxBarItem.ScreenTip`), caption buttons, `Ribbon.ApplicationButton`, and `Ribbon.HelpButton` reference a
tip with `ScreenTip = <name>` (verified):

```dfm
  object dxBarScreenTipRepository1: TdxBarScreenTipRepository
    StandardFooter.Text = 'Press F1 for help'
    object stSave: TdxBarScreenTip
      Header.Text = 'Save (Ctrl+S)'
      Description.Text = 'Save the document'
      UseStandardFooter = True
    end
  end
  ...
    object btnSave: TdxBarLargeButton
      Caption = '&Save'
      Category = 0
      ScreenTip = stSave
    end
```

| Member | Notes |
|---|---|
| `Header`, `Description`, `Footer` (`TdxScreenTipBand`) | Each: `Text`, `Glyph` (`TdxSmartGlyph` — image left of the text; binary in the `.dfm`, so assign it in code), `GlyphFixedWidth`, `PlainText` (default `True`), `TextAlign` |
| `UseStandardFooter` / repository `StandardFooter` | Shared footer (`Text`, `Glyph`) for every tip that opts in |
| `UseHintAsHeader` | Header text = the control's/item's `Hint` (one tip object can serve many controls) |
| `Width` | Fixed tip width (`0` = automatic) |
| Repository `ShowDescription` | `False` shows headers only; with `TdxBarManager.ShowHint := False` (all bar tips off) this implements a "ScreenTip style" option |
| Repository `HeaderFont`/`DescriptionFont`/`FooterFont` + `AssignedFonts` (`[stbHeader, stbDescription, stbFooter]`) | Custom band fonts — a font is used only when its band is in `AssignedFonts` |

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxScreenTip;
var
  ATip: TdxScreenTip;
begin
  ATip := dxBarScreenTipRepository1.Items.Add;   // creates a TdxScreenTip (do not cast to TdxBarScreenTip)
  ATip.Header.Text := 'Save';
  ATip.Header.Glyph.Assign(AIcon);              // AIcon: a TBitmap/TdxSmartImage loaded elsewhere
  ATip.Description.Text := 'Save the document';
  btnSave.ScreenTip := ATip;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxScreenTip.hpp"
TdxScreenTip *ATip = dxBarScreenTipRepository1->Items->Add();
ATip->Header->Text = "Save";
ATip->Header->Glyph->Assign(AIcon);
ATip->Description->Text = "Save the document";
btnSave->ScreenTip = ATip;
```

***

### ScreenTips for ordinary controls

Controls outside the bars (editors, grids, buttons) show the same tips through a `TcxHintStyleController`
(`HintStyleClassName = 'TdxScreenTipStyle'`, `HintStyle.ScreenTipLinks`, `OnShowHintEx`) — documented in the
the DevExpress Documentation MCP. A `TdxBarScreenTipRepository` can feed both bar items and that controller.

## KeyTips

Alt shows KeyTips (max 3 chars) generated from `Caption` accelerators/`ShortCut`. Override with `KeyTip` on
`TdxRibbonTab`, `TdxBar` (group), `TdxBarItem`, `TdxRibbonApplicationButton`, `TdxBarCaptionButton`, and
Backstage View tab sheets/gallery items. Keep tab/App Button KeyTips unique per Ribbon and item KeyTips unique per tab.

## In-Ribbon Gallery

The gallery is a `TdxRibbonGalleryItem` linked into a group's toolbar. In code (unit `dxRibbonGallery`):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxRibbonGallery;
var
  AGallery: TdxRibbonGalleryItem;
  AGroup: TdxRibbonGalleryGroup;
begin
  AGallery := StylesBar.ItemLinks.AddItem(TdxRibbonGalleryItem).Item as TdxRibbonGalleryItem;
  AGallery.OnGroupItemClick := GalleryGroupItemClick;
  AGroup := AGallery.GalleryCategories.Add;
  AGroup.Header.Caption := 'Styles';
  AGroup.Items.Add.Caption := 'Heading 1';   // also Description, Glyph / ImageIndex, OnClick
end;
// procedure TForm1.GalleryGroupItemClick(Sender: TdxRibbonGalleryItem; AItem: TdxRibbonGalleryGroupItem);
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxRibbonGallery.hpp"
#pragma link "dxRibbonGallery"
TdxRibbonGalleryItem *AGallery =
  (TdxRibbonGalleryItem*)StylesBar->ItemLinks->AddItem(__classid(TdxRibbonGalleryItem))->Item;
AGallery->OnGroupItemClick = GalleryGroupItemClick;
TdxRibbonGalleryGroup *AGroup = AGallery->GalleryCategories->Add();
AGroup->Header->Caption = "Styles";
AGroup->Items->Add()->Caption = "Heading 1";
// void __fastcall GalleryGroupItemClick(TdxRibbonGalleryItem *Sender, TdxRibbonGalleryGroupItem *AItem);
```

***

Gallery options, the `.dfm` shape, drop-down galleries on a split button (`TdxRibbonDropDownGallery`), the color
gallery, and hot-track events: [ribbon-galleries.md](ribbon-galleries.md). Skin picker gallery: [skins.md](skins.md).

## Troubleshooting

- **Contextual tab never appears**: form must be `TdxRibbonForm`, `SupportNonClientDrawing := True`, `DisableAero := True` (in `FormCreate`), and the context activated.
- **Contextual tab never shows although `Activate` is called**: in the `.dfm` the tab needs `ContextIndex = <index in Contexts>`.
- **ScreenTip shows only the header**: the repository's `ShowDescription` is `False`.
