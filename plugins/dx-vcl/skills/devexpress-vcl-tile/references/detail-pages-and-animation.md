# Detail Pages & Animated Frames — DevExpress ExpressTileControl (VCL)

Two independent features (unit `dxCustomTileControl`):
- **Detail page** — what appears when a tile is *activated* (click/tap/Enter): any `TWinControl`
  (typically a `TFrame`) shown full-page (`TdxTileControl`) or in the remaining client area (`TdxTileBar`).
- **Frames** — what a single "live" tile *displays over time*: `TdxTileControlItemFrame` slides.

## When You Need This

- Detail pages (`DetailOptions`, `ActivateDetail`, events, tabs, transitions)
- Animated frames (`Frames`, `AnimationMode`, `AnimateText`)

## Detail Pages

| Member | Description |
|---|---|
| Item `DetailOptions.DetailControl` | The `TWinControl` shown on the item's detail page; may be reassigned at any time. The control is re-parented into a hidden detail site and its `Visible` becomes `True` — test `Showing`, not `Visible`. **Assigned in code**: give it no `Parent` (see below) |
| Item `DetailOptions.ShowTab` / `Caption` | Show a tab for the page in the control's title (default `False`; always shown if `OnActivateDetail` is handled). Empty `Caption` → first non-empty `Text1`..`Text4`, else component name |
| Item `DetailOptions.HasDetail` | Read-only: `True` if `DetailControl` is set, `ShowTab` is `True`, or `OnActivateDetail` is handled |
| Item `ActivateDetail` / `DeactivateDetail` | Show / close the page in code (`ActivateDetail` works even on disabled tiles) |
| Item `OnActivateDetail` / `OnDeactivateDetail` | `procedure(Sender: TdxTileControlItem)` — page opened / closed |
| Item `OnDeactivatingDetail` | `procedure(Sender: TdxCustomTileControl; AItem: TdxTileControlItem; var AAllow: Boolean)` — set `AAllow := False` to keep the page open |
| Control `OnItemActivateDetail` / `OnItemDeactivateDetail` | `procedure(Sender: TdxCustomTileControl; AItem: TdxTileControlItem)` — one handler for every tile's page (opened / closed) |
| Control `OnItemDeactivatingDetail` | `procedure(Sender: TdxCustomTileControl; AItem: TdxTileControlItem; var AAllow: Boolean)` (same type as the item's `OnDeactivatingDetail`); fires **first**, then the item's event only while `AAllow` is still `True`. `AAllow := False` keeps the page open for Back, `DeactivateDetail` (verified) and activating another tile's page — e.g. an unsaved-changes prompt. Assigning `ActiveDetail := nil` skips this check |
| Control `ActiveDetail` | Current page's site (`TdxTileControlDetailSite` / `TdxTileBarDetailSite`; `nil` on the main page); assign `nil` to return to the main page. Only compare it with `nil` — do not use the site's members |
| Control `OptionsDetailAnimate.AnimationMode` / `AnimationInterval` | Page transition: `damScroll` (default), `damScrollFade`, `damFade`, `damSegmentedFade`, `damRandomSegmentedFade` |
| Control `Title.TabsFontSize`, `TabsTextColor`/`TabsActiveTextColor`/`TabsHotTextColor` | Tab caption appearance (see [Title](layout-and-behavior.md#tile-control-title)) |

Users return via the Back button (title or top action bar) or by clicking another page's tab.

Assign the detail control in the `.dfm` (`DetailOptions.DetailControl = <Name>`), or lazily on first activation. A frame unit typically
exposes a global instance (`var ADetailPage: THousesDetailPage;` / C++ `extern PACKAGE THousesDetailPage *ADetailPage;`)
— add that unit to the main form's `uses` (or `#include` its `.h`).

> **Detail control assigned in code: no `Parent`.** If the control already has a `Parent` (for example,
> `Panel.Parent := Self`) when `DetailControl` is assigned at run time, closing its page (Back,
> `DeactivateDetail`, or opening another Tile Bar page) moves it back to that parent with `Visible = True`, so it
> shows over the tiles. Create it with an owner only (`TPanel.Create(Self)`, child controls parented to it), or
> hide it in `OnDeactivateDetail` (`Sender.DetailOptions.DetailControl.Visible := False`; it is shown again on
> the next activation). A control assigned in the `.dfm` stays in the detail site — keep `Visible = False` on it.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.HouseDetailPageActivateDetail(Sender: TdxTileControlItem);
begin
  if Sender.DetailOptions.DetailControl = nil then
    Sender.DetailOptions.DetailControl := ADetailPage;   // a TFrame instance
end;

// in code:  HouseDetailPage.ActivateDetail;  ...  HouseDetailPage.DeactivateDetail;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::HouseDetailPageActivateDetail(TdxTileControlItem *Sender)
{
  if (Sender->DetailOptions->DetailControl == NULL)
    Sender->DetailOptions->DetailControl = ADetailPage;  // a TFrame instance
}

// in code:  HouseDetailPage->ActivateDetail();  ...  HouseDetailPage->DeactivateDetail();
```

***

### Different detail control per frame

Handle the item's `OnActiveFrameChanged` (fires before the frame animation) and swap `DetailControl`:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.HouseTileActiveFrameChanged(Sender: TdxTileControlItem);
var
  ADetailControl: TWinControl;
begin
  case Sender.ActiveFrameIndex of
    1: ADetailControl := Panel2;
    2: ADetailControl := Panel3;
  else
    ADetailControl := Panel1;
  end;
  Sender.DetailOptions.DetailControl.Visible := False;
  Sender.DetailOptions.DetailControl := ADetailControl;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::HouseTileActiveFrameChanged(TdxTileControlItem *Sender)
{
  TWinControl *ADetailControl;
  switch (Sender->ActiveFrameIndex) {
    case 1: ADetailControl = Panel2; break;
    case 2: ADetailControl = Panel3; break;
    default: ADetailControl = Panel1; break;
  }
  Sender->DetailOptions->DetailControl->Visible = false;
  Sender->DetailOptions->DetailControl = ADetailControl;
}
```

***

## Animated Tile Frames

Frames are declared in the `.dfm` (`TdxTileControlItemFrame` blocks nested in the tile's block) or created in code — dataset example:
[dataset-and-gallery.md](dataset-and-gallery.md#populate-from-a-dataset). A frame
(`TdxTileControlItemFrame`) has the tile's content members (`Text1`..`Text4`, `Glyph`, `Style`,
`ParentStyle` — set `False` to use its own `Style`) plus `Data: Pointer`.

**The tile's own content is not a frame.** It shows only until the first frame change; after that the tile
cycles through its frames and never returns to its own `Text1`..`Text4`/`Glyph`. A tile that alternates
between N states needs N frames, one per state: with a single frame it shows its own text once, then that
frame for good (verified in source).

| Member | Description |
|---|---|
| Item `Frames.Add` / `Frames[i]` / `Frames.Count` | Manage frames |
| Item `ActiveFrameIndex` / `ActiveFrame` | Visible frame; setting it plays the animation immediately |
| Item `AnimationInterval` | Delay in ms between automatic frame changes (default `dxTileControlDefaultAnimationInterval` = 3000); `0` or negative stops automatic changes (setting `ActiveFrameIndex` still animates) |
| Item `AnimationMode` (`TdxDrawAnimationMode`, unit `dxAnimation`; default `amScrollUp`) | In declaration order: `amScrollLeft`, `amScrollUp`, `amScrollRight`, `amScrollDown`, `amFade`, `amSegmentedFade`, `amRandomSegmentedFade`, `amScrollLeftFade`, `amScrollUpFade`, `amScrollRightFade`, `amScrollDownFade` (the `*Fade` modes scroll and fade simultaneously) |
| Item `OptionsAnimate.AnimateText` | `False` = text blocks stay still while the frame content scrolls/fades (useful when all frames show the same text). Inherited: frame `OptionsAnimate` → tile `OptionsAnimate` → control `OptionsItemAnimate.AnimateText` (default `True`) until set; setting it adds `ioaavAnimateText` to `OptionsAnimate.AssignedValues` |
| Item `OnActiveFrameChanged` | Fires when the active frame changes (manual or automatic); `Sender.AnimationMode` set here applies to the next change |
| Control `Controller.StopItemContentAnimation` / `StartItemContentAnimation` | Pause / resume frame animation |

Switch the effect and advance one frame (for example, from action-bar buttons):

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxAnimation;

procedure TForm1.ShowNextFrame(AMode: TdxDrawAnimationMode);
begin
  HouseDetailPage.AnimationMode := AMode;           // set the mode before switching frames
  if HouseDetailPage.ActiveFrameIndex < HouseDetailPage.Frames.Count - 1 then
    HouseDetailPage.ActiveFrameIndex := HouseDetailPage.ActiveFrameIndex + 1
  else
    HouseDetailPage.ActiveFrameIndex := 0;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxAnimation.hpp"

void __fastcall TForm1::ShowNextFrame(TdxDrawAnimationMode AMode)
{
  HouseDetailPage->AnimationMode = AMode;           // set the mode before switching frames
  if (HouseDetailPage->ActiveFrameIndex < HouseDetailPage->Frames->Count - 1)
    HouseDetailPage->ActiveFrameIndex++;
  else
    HouseDetailPage->ActiveFrameIndex = 0;
}
```

***

Reverse the scroll direction on every frame change (one handler shared by several live tiles via
`OnActiveFrameChanged = ItemActiveFrameChanged` in each tile's `.dfm` block):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ItemActiveFrameChanged(Sender: TdxTileControlItem);
const
  Opposite: array[TdxDrawAnimationMode] of TdxDrawAnimationMode = (
    amScrollRight, amScrollDown, amScrollLeft, amScrollUp,
    amFade, amSegmentedFade, amRandomSegmentedFade,
    amScrollRightFade, amScrollDownFade, amScrollLeftFade, amScrollUpFade);
begin
  Sender.AnimationMode := Opposite[Sender.AnimationMode];
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::ItemActiveFrameChanged(TdxTileControlItem *Sender)
{
  static const TdxDrawAnimationMode Opposite[] = {
    amScrollRight, amScrollDown, amScrollLeft, amScrollUp,
    amFade, amSegmentedFade, amRandomSegmentedFade,
    amScrollRightFade, amScrollDownFade, amScrollLeftFade, amScrollUpFade};
  Sender->AnimationMode = Opposite[(int)Sender->AnimationMode];
}
```

***

## Troubleshooting

- **Detail page does not open**: `DetailOptions.HasDetail` is `False` — assign `DetailControl`, set `ShowTab`, or handle `OnActivateDetail`; also check the tile is `Enabled`.
- **Detail panel shows over the tiles after Back / after another Tile Bar page opens**: it had a `Parent` when
  `DetailControl` was assigned in code — create it without `Parent`, or hide it in `OnDeactivateDetail` (see above).
- **No tab in the title**: set `DetailOptions.ShowTab := True` (or handle `OnActivateDetail`).
- **Frames do not animate**: need 2+ frames; check `AnimationInterval` (> 0) and that animation was not stopped via `Controller.StopItemContentAnimation`.
- **`amScrollUpFade` etc. undeclared**: add `dxAnimation` to `uses` (`#include "dxAnimation.hpp"`).
