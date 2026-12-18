# Action Bars & Tile Selection — DevExpress ExpressTileControl (VCL)

Action bars are the tile controls' context menus: rows of action buttons shown over the content (top and/or
bottom) when the user right-clicks the main or a detail page, or checks tiles. A bar appears only if it has at
least one visible button; the top bar on a detail page always has a Back button. Bars auto-hide when a button
is clicked or the user interacts with tiles. Unit: `dxCustomTileControl`. Works for `TdxTileControl` and `TdxTileBar`.

## When You Need This

- Action bars (`ActionBars.Items`, events) and checked tiles (`Checked`, `CheckedItems`, `ItemCheckMode`, `Controller.HottrackedItem`)

## API

| Member | Description |
|---|---|
| Control `ActionBars.Items` (`TdxTileControlActionBarItems`) | Button collection: `Add` (returns `TdxTileControlActionBarItem`), `Items[i]`. In the `.dfm`: one `object` block per button under the control (writing `ActionBars.Items = < … >` raises an access violation on load) |
| Control `ActionBars.Color` / `Font` / `Images` | Bar background (default `clDefault`), caption font, image list for `ImageIndex` |
| Control `ActionBars.IndentHorz` / `IndentVert` / `ItemIndent` | Bar layout |
| Button `Caption`, `Visible` (default `True`) | Text; hide context-irrelevant buttons |
| Button `Glyph` (`TdxSmartImage`) / `ImageIndex` | Image; with neither, a default round image is shown. For a text-only button, assign a fully transparent glyph ([below](#text-only-button)) |
| Button `GlyphFrameCount` (1–3, default 1) | `Glyph` holds 1–3 state images side by side: normal, hot-tracked, pressed |
| Button `GlyphType` (`TImageType`, default `itMask`) | State images are transparency masks (`itMask`) or final images (`itImage`) |
| Button `Align` | `abiaLeft` (default, left→right) / `abiaRight` (right→left) — group related buttons |
| Button `Position` | `abipBottomBar` (default) / `abipTopBar` |
| Button `OnClick` / `Click` | `procedure(Sender: TdxTileControlActionBarItem)`; a user click hides the bars, then `OnClick` fires. Calling `Click` in code only fires `OnClick` — the bars stay open (call `HideActionBars`) |
| Control `ShowActionBars` / `HideActionBars` / `IsAnyActionBarVisible` | Programmatic visibility |
| Control `OnActionBarsShow` / `OnActionBarsHide` | `procedure(Sender: TdxCustomTileControl; AReason: TdxTileControlActionBarVisibilityChangeReason; var AHandled: Boolean)`; `AHandled := True` cancels |

`AReason` values: `abvcrManualSwitch`, `abvcrActionButtonClick`, `abvcrActiveDetailChange`,
`abvcrMouseLeftClick`, `abvcrMouseMiddleClick`, `abvcrMouseRightClick`, `abvcrTileElementInteraction`,
`abvcrTileItemCheckedStateChange`.

## Add a button in code

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.AddExitButton;
var
  AButton: TdxTileControlActionBarItem;
begin
  MainTileControl.ActionBars.Color := clSkyBlue;
  AButton := MainTileControl.ActionBars.Items.Add;
  AButton.Caption := 'Exit';
  AButton.Glyph.LoadFromFile('exit.png');   // normal | hot | pressed states in one row
  AButton.GlyphFrameCount := 3;
  AButton.Align := abiaRight;               // separate from left-aligned buttons
  AButton.OnClick := ExitButtonClick;
end;

procedure TForm1.ExitButtonClick(Sender: TdxTileControlActionBarItem);
begin
  Close;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::AddExitButton()
{
  MainTileControl->ActionBars->Color = clSkyBlue;
  TdxTileControlActionBarItem *AButton = MainTileControl->ActionBars->Items->Add();
  AButton->Caption = "Exit";
  AButton->Glyph->LoadFromFile("exit.png");  // normal | hot | pressed states in one row
  AButton->GlyphFrameCount = 3;
  AButton->Align = abiaRight;                // separate from left-aligned buttons
  AButton->OnClick = ExitButtonClick;
}

void __fastcall TForm1::ExitButtonClick(TdxTileControlActionBarItem *Sender)
{
  Close();
}
```

***

### Text-only button

An empty `Glyph` falls back to the default image, so load a 1×1 transparent PNG instead (verified: only the
caption is drawn). Works for buttons declared in the `.dfm` too — call it in `OnCreate`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses Vcl.Imaging.pngimage;

procedure MakeTextOnlyButton(AButton: TdxTileControlActionBarItem);
var
  APng: TPngImage;
  AStream: TMemoryStream;
begin
  APng := TPngImage.CreateBlank(COLOR_RGBALPHA, 8, 1, 1);  // one pixel
  AStream := TMemoryStream.Create;
  try
    APng.AlphaScanline[0][0] := 0;                           // fully transparent
    APng.SaveToStream(AStream);
    AStream.Position := 0;
    AButton.Glyph.LoadFromStream(AStream);                   // replaces the default image
  finally
    AStream.Free;
    APng.Free;
  end;
end;
// MakeTextOnlyButton(abiBlackTheme); MakeTextOnlyButton(abiWhiteTheme);
```

# [C++](#tab/tabid-cpp)
```cpp
#include <Vcl.Imaging.pngimage.hpp>
#include <memory>

void MakeTextOnlyButton(TdxTileControlActionBarItem *AButton)
{
  std::unique_ptr<TPngImage> APng(new TPngImage(COLOR_RGBALPHA, 8, 1, 1));  // CreateBlank: one pixel
  std::unique_ptr<TMemoryStream> AStream(new TMemoryStream());
  APng->AlphaScanline[0][0] = 0;                                            // fully transparent
  APng->SaveToStream(AStream.get());
  AStream->Position = 0;
  AButton->Glyph->LoadFromStream(AStream.get());                            // replaces the default image
}
```

***

## Keep bars open / show context-specific buttons

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.MainTileControlActionBarsHide(Sender: TdxCustomTileControl;
  AReason: TdxTileControlActionBarVisibilityChangeReason; var AHandled: Boolean);
begin
  if AReason = abvcrActionButtonClick then
    AHandled := True;              // stay visible after a button click
end;

procedure TForm1.MainTileControlActionBarsShow(Sender: TdxCustomTileControl;
  AReason: TdxTileControlActionBarVisibilityChangeReason; var AHandled: Boolean);
begin
  VerticalScrolling.Visible := MainTileControl.ActiveDetail = nil;  // hide on detail pages
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::MainTileControlActionBarsHide(TdxCustomTileControl *Sender,
  TdxTileControlActionBarVisibilityChangeReason AReason, bool &AHandled)
{
  if (AReason == abvcrActionButtonClick)
    AHandled = true;               // stay visible after a button click
}

void __fastcall TForm1::MainTileControlActionBarsShow(TdxCustomTileControl *Sender,
  TdxTileControlActionBarVisibilityChangeReason AReason, bool &AHandled)
{
  VerticalScrolling->Visible = (MainTileControl->ActiveDetail == NULL);  // hide on detail pages
}
```

***

Animation-switching button handlers: call `ShowNextFrame(amFade)` etc. from
[detail-pages-and-animation.md](detail-pages-and-animation.md#animated-tile-frames);
branch on `MainTileControl.ActiveDetail <> nil` to act on detail-page content instead.

## Tile Selection (Check Marks)

Right-click or swipe-down toggles a tile's checked state (frame + check mark); any checked tile shows the action
bars. Activating a tile, clicking a bar/button, starting a drag, or pressing Esc clears the selection.

| Member | Description |
|---|---|
| `OptionsBehavior.ItemCheckMode` | `tcicmMultiple` (default for `TdxTileControl`) / `tcicmNone` (default for `TdxTileBar`; disables and clears checks) |
| Item `Checked` | Checked state (default `False`) |
| Control `CheckedItems[i]` / `CheckedItemCount` | Current selection |
| Control `OnItemBeforeCheck` | `procedure(Sender: TdxCustomTileControl; AItem: TdxTileControlItem; var AAllow: Boolean)` — veto checking |
| Control `OnItemCheck` | `procedure(Sender: TdxCustomTileControl; AItem: TdxTileControlItem)` — update selection-specific buttons' `Visible` here. Also fires when `Checked` is set in code |
| Control `Style.CheckedItemFrameColor` / `CheckedItemCheckMarkColor` | Selection colors |
| Item/Group `Enabled := False` | Block checking (and activation) |

### Act on checked tiles

Selection-specific buttons are declared like any other (`.dfm`: one `TdxTileControlActionBarItem` block each;
`Tag = 0..3` on the resize buttons maps to `tcisSmall`..`tcisExtraLarge`) and shown/hidden in `OnItemCheck`.
Iterate `CheckedItems` **backwards** when the loop unchecks tiles (unchecking removes them from the list).
`Controller.HottrackedItem` (public) is the tile under the mouse — use it in the control's `OnContextPopup`
to check that tile on right-click and, for example, show your own popup menu for it.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.abiResizeClick(Sender: TdxTileControlActionBarItem);   // shared by the resize buttons
var
  I: Integer;
begin
  for I := TileControl1.CheckedItemCount - 1 downto 0 do
    if TileControl1.CheckedItems[I].Frames.Count = 0 then                // keep live tiles' size
      TileControl1.CheckedItems[I].Size := TdxTileControlItemSize(Sender.Tag);
end;

procedure TForm1.abiClearSelectionClick(Sender: TdxTileControlActionBarItem);
var
  I: Integer;
begin
  for I := TileControl1.CheckedItemCount - 1 downto 0 do
    TileControl1.CheckedItems[I].Checked := False;
end;

procedure TForm1.TileControl1ItemCheck(Sender: TdxCustomTileControl; AItem: TdxTileControlItem);
begin
  abiClearSelection.Visible := TileControl1.CheckedItemCount > 0;
  abiResizeSmall.Visible := TileControl1.CheckedItemCount > 0;     // etc. for each selection button
end;

procedure TForm1.TileControl1ContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  AItem: TdxTileControlItem;
begin
  AItem := TileControl1.Controller.HottrackedItem;
  if (AItem <> nil) and not AItem.Checked then
  begin
    AItem.Checked := True;          // fires OnItemCheck, shows the action bars
    Handled := True;                // suppress the default context menu
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::abiResizeClick(TdxTileControlActionBarItem *Sender)   // shared by the resize buttons
{
  for (int I = TileControl1->CheckedItemCount - 1; I >= 0; I--)
    if (TileControl1->CheckedItems[I]->Frames->Count == 0)                    // keep live tiles' size
      TileControl1->CheckedItems[I]->Size = (TdxTileControlItemSize)Sender->Tag;
}

void __fastcall TForm1::abiClearSelectionClick(TdxTileControlActionBarItem *Sender)
{
  for (int I = TileControl1->CheckedItemCount - 1; I >= 0; I--)
    TileControl1->CheckedItems[I]->Checked = false;
}

void __fastcall TForm1::TileControl1ItemCheck(TdxCustomTileControl *Sender, TdxTileControlItem *AItem)
{
  abiClearSelection->Visible = TileControl1->CheckedItemCount > 0;
  abiResizeSmall->Visible = TileControl1->CheckedItemCount > 0;     // etc. for each selection button
}

void __fastcall TForm1::TileControl1ContextPopup(TObject *Sender, const TPoint &MousePos, bool &Handled)
{
  TdxTileControlItem *AItem = TileControl1->Controller->HottrackedItem;
  if (AItem != NULL && !AItem->Checked) {
    AItem->Checked = true;          // fires OnItemCheck, shows the action bars
    Handled = true;                 // suppress the default context menu
  }
}
```

***

Per-selection settings work the same way: loop `CheckedItems` backwards, set `AnimationMode`,
`AnimationInterval`, `OptionsAnimate.AnimateText` (see
[detail-pages-and-animation.md](detail-pages-and-animation.md#animated-tile-frames)), then `Checked := False`.
