# Custom Buttons, New Tab Button, Tab Drag and Drop & Tab Hints — ExpressPageControl (VCL)

All members are on `Properties` (`TcxCustomTabControlProperties`) or the control itself and apply to both
`TcxPageControl` and `TcxTabControl` unless noted. Close buttons: [tab-appearance.md](tab-appearance.md#closable-tabs).

## When You Need This

- Custom buttons in tabs or in the navigator bar (`Properties.CustomButtons`, `TcxPCButton`)
- The New tab button (`NewButtonMode`, `OnNewTabButtonClick`, `OnNew`)
- Reorder tabs with the mouse (`AllowTabDragDrop`, `OnTab*Drag*`)
- Tab hints (`ShowTabHints`, `TcxTabSheet.TabHint`, `OnGetTabHint`)

## Custom Buttons

`Properties.CustomButtons.Buttons` is a collection of `TcxPCButton`. A button has no predefined action:
handle its `OnClick`.

| Member | Description |
|---|---|
| `TcxPCButton.Position` | `pcbpHeader` (default; navigator bar), `pcbpTabs` (in tabs), `pcbpTabsAndHeader` |
| `TcxPCButton.TabImageIndex` / `HeaderImageIndex` | Image in a tab / in the navigator bar (`-1` = none) |
| `TcxPCButton.Hint` / `Enabled` / `Visible` | Hint (shown with `Properties.ShowButtonHints = True`), availability, visibility |
| `TcxPCButton.OnClick` | `TNotifyEvent`; `Sender` is the clicked `TcxPCButton` |
| `TcxPCButton.OnCanShow` | `(AButton: TcxPCButton; ATabIndex: Integer; var ACanShow: Boolean)` — hide an in-tab button for one tab; fires only for buttons shown in tabs |
| `Properties.CustomButtons.Mode` | In-tab visibility: `cbmNone` (**default** — in-tab buttons are hidden), `cbmActiveTab`, `cbmEveryTab`, `cbmActiveAndHoverTabs` |
| `Properties.CustomButtons.TabImages` / `HeaderImages` | Image lists for `TabImageIndex` / `HeaderImageIndex`. **Not** `Properties.Images`: without these the buttons are drawn empty |

# [Delphi](#tab/tabid-delphi)
```delphi
var
  AButton: TcxPCButton;
begin
  cxPageControl1.Properties.CustomButtons.TabImages := cxImageList1;    // in-tab button images
  cxPageControl1.Properties.CustomButtons.HeaderImages := cxImageList1; // navigator bar button images
  cxPageControl1.Properties.CustomButtons.Mode := cbmActiveAndHoverTabs;
  cxPageControl1.Properties.ShowButtonHints := True;

  AButton := cxPageControl1.Properties.CustomButtons.Buttons.Add as TcxPCButton;
  AButton.Position := pcbpTabs;
  AButton.TabImageIndex := 0;
  AButton.Hint := 'Pin';
  AButton.OnClick := PinButtonClick;
  AButton.OnCanShow := PinButtonCanShow;

  AButton := cxPageControl1.Properties.CustomButtons.Buttons.Add as TcxPCButton;
  AButton.Position := pcbpHeader;
  AButton.HeaderImageIndex := 1;
  AButton.Hint := 'Info';
  AButton.OnClick := InfoButtonClick;
end;

procedure TForm1.PinButtonCanShow(AButton: TcxPCButton; ATabIndex: Integer; var ACanShow: Boolean);
begin
  ACanShow := ATabIndex <> 0;  // no Pin button in the first tab
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here - translated from the Delphi sample.
TcxPageControlProperties *P = cxPageControl1->Properties;
P->CustomButtons->TabImages = cxImageList1;     // in-tab button images
P->CustomButtons->HeaderImages = cxImageList1;  // navigator bar button images
P->CustomButtons->Mode = cbmActiveAndHoverTabs;
P->ShowButtonHints = true;

TcxPCButton *AButton = static_cast<TcxPCButton*>(P->CustomButtons->Buttons->Add());
AButton->Position = pcbpTabs;
AButton->TabImageIndex = 0;
AButton->Hint = "Pin";
AButton->OnClick = PinButtonClick;
AButton->OnCanShow = PinButtonCanShow;

void __fastcall TForm1::PinButtonCanShow(TcxPCButton *AButton, int ATabIndex, bool &ACanShow)
{
  ACanShow = ATabIndex != 0;  // no Pin button in the first tab
}
```

***

## New Tab Button

`Properties.NewButtonMode := nbmTab` shows the button next to the last tab (`nbmNone` is the default).
`Properties.NewButton` (`TcxPCNewButton`, a `TcxTab`) sets its `Caption`, `ImageIndex` (from
`Properties.Images`), and `Width`. Give it a caption or an image: without them the button is hard to see.

| Event | Fires |
|---|---|
| `OnNewTabButtonClick(Sender; var AHandled: Boolean)` | Before a tab is created. `AHandled := True` cancels the creation |
| `OnNew(Sender; AIndex: Integer)` | After the tab is created; `AIndex` is its index |

On a `TcxPageControl` a click creates a `TcxTabSheet` with an empty caption and activates it: `OnChange` fires
first (the active page has no caption yet), then `OnNew` with `AIndex` = the new page's `PageIndex`. Fill the page
in `OnNew`.

# [Delphi](#tab/tabid-delphi)
```delphi
cxPageControl1.Properties.NewButtonMode := nbmTab;
cxPageControl1.Properties.NewButton.Caption := 'New';
cxPageControl1.Properties.NewButton.ImageIndex := 3;

procedure TForm1.cxPageControl1NewTabButtonClick(Sender: TObject; var AHandled: Boolean);
begin
  AHandled := cxPageControl1.PageCount >= 10;  // at most 10 pages
end;

procedure TForm1.cxPageControl1New(Sender: TObject; AIndex: Integer);
var
  APage: TcxTabSheet;
begin
  Inc(FDocCounter);
  APage := cxPageControl1.Pages[AIndex];  // the sheet the control has created
  APage.Caption := Format('Document %d', [FDocCounter]);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here - translated from the Delphi sample.
cxPageControl1->Properties->NewButtonMode = nbmTab;
cxPageControl1->Properties->NewButton->Caption = "New";
cxPageControl1->Properties->NewButton->ImageIndex = 3;

void __fastcall TForm1::cxPageControl1NewTabButtonClick(TObject *Sender, bool &AHandled)
{
  AHandled = cxPageControl1->PageCount >= 10;  // at most 10 pages
}

void __fastcall TForm1::cxPageControl1New(TObject *Sender, int AIndex)
{
  TcxTabSheet *APage = cxPageControl1->Pages[AIndex];  // the sheet the control has created
  APage->Caption = "Document " + IntToStr(++FDocCounter);
}
```

***

`OnNew` and `OnNewTabButtonClick` are published: write `OnNew = cxPageControl1New` in a `.dfm`.

## Tab Drag and Drop

`Properties.AllowTabDragDrop := True` lets users reorder tabs with the mouse. The events take the control as
`TcxCustomTabControl`:

| Event | Signature |
|---|---|
| `OnTabStartDrag` | `(AControl: TcxCustomTabControl; AIndex: Integer)` |
| `OnTabDragAndDrop` | `(AControl: TcxCustomTabControl; AIndex, ADestinationIndex: Integer; var AAccept: Boolean)` — `AAccept := False` forbids that position |
| `OnTabEndDrag` | `(AControl: TcxCustomTabControl; ANewIndex: Integer)` — after the drop |

The online topic of `OnTabEndDrag` mentions `ATab`/`AAllow` parameters; the declared type
(`TcxTabControlTabEndDragEvent`) has only the two parameters above.

# [Delphi](#tab/tabid-delphi)
```delphi
cxPageControl1.Properties.AllowTabDragDrop := True;
cxPageControl1.OnTabDragAndDrop := cxPageControl1TabDragAndDrop;

procedure TForm1.cxPageControl1TabDragAndDrop(AControl: TcxCustomTabControl; AIndex,
  ADestinationIndex: Integer; var AAccept: Boolean);
begin
  AAccept := ADestinationIndex <> 0;  // the first position is reserved
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here - translated from the Delphi sample.
cxPageControl1->Properties->AllowTabDragDrop = true;
cxPageControl1->OnTabDragAndDrop = cxPageControl1TabDragAndDrop;

void __fastcall TForm1::cxPageControl1TabDragAndDrop(TcxCustomTabControl *AControl, int AIndex,
  int ADestinationIndex, bool &AAccept)
{
  AAccept = ADestinationIndex != 0;  // the first position is reserved
}
```

***

## Tab Hints

`Properties.ShowTabHints := True` enables tab hints. By default a hint appears only for a tab with a truncated
caption and, in a page control, for a page with `TcxTabSheet.TabHint`. `OnGetTabHint(Sender; ATabIndex:
Integer; var AHint: string; var ACanShow: Boolean)` changes the text; set `ACanShow := True` to show a hint for
any tab. `AHint` starts as the page's `TabHint` (or caption) in a page control and as an empty string in a tab
control.

# [Delphi](#tab/tabid-delphi)
```delphi
cxPageControl1.Properties.ShowTabHints := True;
cxTabSheet1.TabHint := 'Start page';

procedure TForm1.cxPageControl1GetTabHint(Sender: TObject; ATabIndex: Integer; var AHint: string;
  var ACanShow: Boolean);
begin
  AHint := Format('%s (tab %d)', [cxPageControl1.Pages[ATabIndex].Caption, ATabIndex]);
  ACanShow := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here - translated from the Delphi sample.
cxPageControl1->Properties->ShowTabHints = true;
cxTabSheet1->TabHint = "Start page";

void __fastcall TForm1::cxPageControl1GetTabHint(TObject *Sender, int ATabIndex, String &AHint,
  bool &ACanShow)
{
  AHint = cxPageControl1->Pages[ATabIndex]->Caption + " (tab " + IntToStr(ATabIndex) + ")";
  ACanShow = true;
}
```

***

## Troubleshooting

| Symptom | Solution |
|---|---|
| Custom buttons are empty squares | Assign `Properties.CustomButtons.TabImages` / `HeaderImages`; `Properties.Images` is not used for them |
| In-tab custom buttons never appear | `CustomButtons.Mode` defaults to `cbmNone`; also check `Position` (`pcbpHeader` is the navigator bar only) |
| New tab button not visible | `NewButtonMode := nbmTab`, then set `NewButton.Caption` or `NewButton.ImageIndex` |
| New page has no caption in `OnChange` | `OnChange` fires before `OnNew`; set the caption in `OnNew` |
| Hint shows only for some tabs | Handle `OnGetTabHint` and set `ACanShow := True` |
