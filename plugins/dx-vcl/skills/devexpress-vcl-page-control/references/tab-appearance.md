# Tab Layout, Images, Navigator Bar, Close Button & Custom Painting — ExpressPageControl (VCL)

All members below are on `Properties` (`TcxCustomTabControlProperties`) and apply equally to
`TcxPageControl` and `TcxTabControl` unless noted. Painting styles: [painting-styles.md](painting-styles.md).

## When You Need This

- Tab position and rotation, multi-line and fixed-size tabs
- Hide the tab panel
- Tab images
- The navigator bar
- Closable tabs (`CloseButtonMode`)
- Owner-drawn tabs

## Tab Position & Arrangement

| Member | Values / Default | Description |
|---|---|---|
| `TabPosition` | `tpTop` (default), `tpBottom`, `tpLeft`, `tpRight` | Tab panel position and orientation |
| `Rotate` | `False` | Rotates tabs relative to the tab panel. Captions read vertically when the panel is top/bottom with `Rotate = True`, or left/right with `Rotate = False`. **Left/right tabs with horizontal captions need `Rotate = True`** (verified in source: `IsVerticalText`). The OneNote style (`10`) ignores `Rotate`: its left/right captions are always vertical |
| `Options` | set of `TcxPCOption`; `pcoTopToBottomText` | Caption direction of vertical tabs (top-to-bottom) |
| `TabWidth` / `TabHeight` | `0` (fit caption + image) | Fixed tab size, pixels |
| `MultiLine` | `False` | Wrap tabs into several rows |
| `RaggedRight` | `False` | `True` = do not stretch multi-line tabs to fill each row |
| `ScrollOpposite` | `False` | Non-button styles: selecting a tab moves the rows between it and the page to the opposite side |
| `HideTabs` | `False` | Hide the whole tab panel (and navigator bar) |
| `TabCaptionAlignment` | `taCenter` | Caption alignment (`TAlignment`) |
| `TabsScroll` | `True` | `False` = shrink tabs to fit instead of showing scroll buttons |

# [Delphi](#tab/tabid-delphi)
```delphi
with cxPageControl1.Properties do
begin
  TabPosition := tpBottom;                    // bottom panel, vertical tabs, top-to-bottom text
  Rotate := True;
  Options := Options + [pcoTopToBottomText];
  TabWidth := 130;                            // fixed-width tabs in several unstretched rows
  MultiLine := True;
  RaggedRight := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxPageControlProperties *P = cxPageControl1->Properties;
P->TabPosition = tpBottom;                    // bottom panel, vertical tabs, top-to-bottom text
P->Rotate = true;
P->Options = P->Options << pcoTopToBottomText;
P->TabWidth = 130;                            // fixed-width tabs in several unstretched rows
P->MultiLine = true;
P->RaggedRight = true;
```

***

## Tab Images

Assign a `TImageList` to `Properties.Images`; by default tab *i* shows image *i*. Override per tab
with `TcxTabSheet.ImageIndex` (page control) or `TcxTab.ImageIndex` (tab control), or per repaint with
`OnGetImageIndex` (highest priority). `Properties.ImageBorder` sets the image border width (pixels).

# [Delphi](#tab/tabid-delphi)
```delphi
cxPageControl1.Properties.Images := ImageList1;
cxPageControl1.Pages[0].ImageIndex := 2;
cxTabControl1.Properties.Tabs[0].ImageIndex := 2;

procedure TForm1.cxPageControl1GetImageIndex(Sender: TObject; TabIndex: Integer;
  var ImageIndex: Integer);
begin
  ImageIndex := TabIndex;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
cxPageControl1->Properties->Images = ImageList1;
cxPageControl1->Pages[0]->ImageIndex = 2;
cxTabControl1->Properties->Tabs->Tabs[0]->ImageIndex = 2;

void __fastcall TForm1::cxPageControl1GetImageIndex(TObject *Sender, int TabIndex,
  int &ImageIndex)
{
  ImageIndex = TabIndex;
}
```

***

## Navigator Bar

Shown inside the tab panel, only when tabs are in a single row (`MultiLine = False`) and the tab panel
is visible. Sections: custom buttons, Go dialog (drop-down list of tabs), scroll arrows, Close button.
The Go dialog and arrows appear only when tabs do not fit.

| Setting | Effect |
|---|---|
| `Options` + `pcoGoDialog` | Show the Go dialog button |
| `Options` + `pcoNoArrows` | Hide the scroll arrow buttons |
| `Options` + `pcoCloseButton` | Show a Close button in the navigator bar |
| `NavigatorPosition` | `npRightTop` (default), `npLeftTop`, `npLeftBottom`, `npRightBottom` — corner of the tab panel; "Left/Right" applies to horizontal panels, "Top/Bottom" to vertical ones |

# [Delphi](#tab/tabid-delphi)
```delphi
with cxPageControl1.Properties do
begin
  Options := Options + [pcoGoDialog, pcoNoArrows];
  TabPosition := tpRight;
  NavigatorPosition := npLeftBottom;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
TcxPageControlProperties *P = cxPageControl1->Properties;
P->Options = P->Options << pcoGoDialog << pcoNoArrows;
P->TabPosition = tpRight;
P->NavigatorPosition = npLeftBottom;
```

***

## Closable Tabs

| Member | Description |
|---|---|
| `CloseButtonMode` | Close button in tabs: `cbmNone` (default), `cbmActiveTab`, `cbmEveryTab`, `cbmActiveAndHoverTabs` |
| `TcxTabSheet.AllowCloseButton` / `TcxTab.AllowCloseButton` | `False` hides the Close button for one page/tab |
| `CloseTabWithMiddleClick` | `True` = middle-click closes the tab under the pointer |
| `TcxCustomTabControl.CloseTab(AIndex)` | Close a tab in code (fires `OnCanCloseEx`/`OnCanClose` first). `AIndex` = `PageIndex` / `Properties.Tabs` index — hidden tabs count, unlike `TcxTabSheet.TabIndex`. Page control: **destroys** the `TcxTabSheet` and its child controls (drop your references); tab control: deletes the tab from `Properties.Tabs`. A closed active tab passes activation to a neighbor and fires `OnChange` |
| `TcxCustomTabControl.OnCanCloseEx(Sender; ATabIndex: Integer; var ACanClose: Boolean)` (control-level) | Veto closing any tab (button click or `CloseTab`); `ATabIndex` is the same index as `CloseTab`'s (`Pages[ATabIndex]`). If handled, `OnCanClose` does not fire |
| `TcxCustomTabControl.OnCanClose(Sender; var ACanClose: Boolean)` (control-level) | Veto closing the selected tab |

# [Delphi](#tab/tabid-delphi)
```delphi
cxPageControl1.Properties.CloseButtonMode := cbmEveryTab;
cxPageControl1.Pages[0].AllowCloseButton := False;           // first page can't be closed
cxTabControl1.Properties.Tabs[0].AllowCloseButton := False;  // same for a tab control

procedure TForm1.cxPageControl1CanCloseEx(Sender: TObject; ATabIndex: Integer;
  var ACanClose: Boolean);
begin
  ACanClose := MessageDlg('Close this page?', mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
cxPageControl1->Properties->CloseButtonMode = cbmEveryTab;
cxPageControl1->Pages[0]->AllowCloseButton = false;                      // first page can't be closed
cxTabControl1->Properties->Tabs->Tabs[0]->AllowCloseButton = false;      // same for a tab control

void __fastcall TForm1::cxPageControl1CanCloseEx(TObject *Sender, int ATabIndex,
  bool &ACanClose)
{
  ACanClose = MessageDlg("Close this page?", mtConfirmation,
    TMsgDlgButtons() << mbYes << mbNo, 0) == mrYes;
}
```

***

## Custom Painting

Set `Properties.OwnerDraw := True`, then handle `OnDrawTabEx` (change a tab's caption font) or
`OnDrawTab` (paint the whole tab on `AControl.Canvas` at `ATab.VisibleRect`; set `DefaultDraw := False`
to suppress default painting).

| Event | Signature |
|---|---|
| `OnDrawTabEx` | `(AControl: TcxCustomTabControl; ATab: TcxTab; Font: TFont)` |
| `OnDrawTab` | `(AControl: TcxCustomTabControl; ATab: TcxTab; var DefaultDraw: Boolean)` |

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.cxTabControl1DrawTabEx(AControl: TcxCustomTabControl; ATab: TcxTab;
  Font: TFont);
begin
  if ATab.IsMainTab then
    Font.Style := [fsBold];  // bold caption for the selected tab
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::cxTabControl1DrawTabEx(TcxCustomTabControl *AControl, TcxTab *ATab,
  TFont *Font)
{
  if (ATab->IsMainTab)
    Font->Style = TFontStyles() << fsBold;  // bold caption for the selected tab
}
```

***

## Troubleshooting

- **Caption direction**: `Rotate` turns tabs across the panel. Top/bottom tabs: `False` = horizontal captions (default), `True` = vertical. Left/right tabs: `False` = vertical captions (default), `True` = horizontal. `pcoTopToBottomText` only flips vertical text. The OneNote style ignores `Rotate`; pick another style for horizontal left/right captions.
- **Navigator bar / Go dialog missing**: requires `MultiLine = False`, tabs that overflow the panel, and `pcoGoDialog` in `Options`.
- **Close button not shown**: `CloseButtonMode` defaults to `cbmNone`; also check `AllowCloseButton` on the page/tab.
- **`OnDrawTab`/`OnDrawTabEx` never fire**: set `Properties.OwnerDraw := True`.
