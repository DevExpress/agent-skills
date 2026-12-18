# Context Menu for Dock Controls — ExpressDockingLibrary (VCL)

A shared context menu for dock panels and containers. Docking operations in code are in [runtime-docking.md](runtime-docking.md).

## When You Need This

- Add a context menu to dock panels (Float, Dock, Auto Hide, Close)
- Find the dock control under the cursor in `OnContextPopup`

## Context Menu for Dock Controls

Dock controls publish `OnContextPopup` and `PopupMenu`. A shared handler (`OnContextPopup = DockPanelContextPopup`
on every panel in the `.dfm`) finds the dock control under the cursor with
`dxDockingController.GetDockControlAtPos(ScreenPoint)` — the innermost *visible* dock control whose window is
there (a panel, or a container when the point is on its caption/tabs) — and shows a menu that toggles its
docking state. Check items with the control's current state: `Dockable`, `FloatDockSite <> nil` (or
`DockState = dsFloating`), `AutoHide`, and `CanAutoHide` — `False` while floating and for a panel inside an
auto hidden container (that container's `AutoHide` is the one to toggle). The lookup and these state values
were verified with the `.dfm` in [design-time-dfm-containers.md](design-time-dfm-containers.md#ide-style-form-with-containers-verified)
(a point over a panel's client area returns the panel; over a hidden tab's child it returns the visible tab's panel). The sample uses a
`TPopupMenu` (`miDockable`, `miHide`, `miFloating`, `miAutoHide`); with ExpressBars, a `TdxBarPopupMenu` with
checked `TdxBarButton`s (`Down`) and `PopupFromCursorPos` works the same way.

# [Delphi](#tab/tabid-delphi)
```delphi
// private: FPopupDockControl: TdxCustomDockControl;
procedure TForm1.DockPanelContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  P: TPoint;
begin
  GetCursorPos(P);
  FPopupDockControl := dxDockingController.GetDockControlAtPos(P);
  if FPopupDockControl = nil then Exit;
  miDockable.Checked := FPopupDockControl.Dockable;
  miFloating.Checked := FPopupDockControl.DockState = dsFloating;
  miAutoHide.Enabled := FPopupDockControl.CanAutoHide;
  miAutoHide.Checked := FPopupDockControl.AutoHide;
  PopupMenu1.Popup(P.X, P.Y);
  Handled := True;
end;

procedure TForm1.miDockableClick(Sender: TObject);
begin
  FPopupDockControl.Dockable := not FPopupDockControl.Dockable;
end;

procedure TForm1.miHideClick(Sender: TObject);
begin
  FPopupDockControl.Visible := False;
end;

procedure TForm1.miFloatingClick(Sender: TObject);
var
  P: TPoint;
begin
  if FPopupDockControl.DockState <> dsFloating then
  begin
    GetCursorPos(P);
    FPopupDockControl.MakeFloating(P.X, P.Y);
  end;
end;

procedure TForm1.miAutoHideClick(Sender: TObject);
begin
  FPopupDockControl.AutoHide := not FPopupDockControl.AutoHide;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// private: TdxCustomDockControl *FPopupDockControl;
void __fastcall TForm1::DockPanelContextPopup(TObject *Sender, const TPoint &MousePos, bool &Handled)
{
  TPoint P;
  GetCursorPos(&P);
  FPopupDockControl = dxDockingController()->GetDockControlAtPos(P);
  if (FPopupDockControl == NULL) return;
  miDockable->Checked = FPopupDockControl->Dockable;
  miFloating->Checked = FPopupDockControl->DockState == dsFloating;
  miAutoHide->Enabled = FPopupDockControl->CanAutoHide();
  miAutoHide->Checked = FPopupDockControl->AutoHide;
  PopupMenu1->Popup(P.X, P.Y);
  Handled = true;
}

void __fastcall TForm1::miDockableClick(TObject *Sender)
{
  FPopupDockControl->Dockable = !FPopupDockControl->Dockable;
}

void __fastcall TForm1::miHideClick(TObject *Sender)
{
  FPopupDockControl->Visible = false;
}

void __fastcall TForm1::miFloatingClick(TObject *Sender)
{
  if (FPopupDockControl->DockState != dsFloating)
  {
    TPoint P;
    GetCursorPos(&P);
    FPopupDockControl->MakeFloating(P.X, P.Y);
  }
}

void __fastcall TForm1::miAutoHideClick(TObject *Sender)
{
  FPopupDockControl->AutoHide = !FPopupDockControl->AutoHide;
}
```

***

Other controller lookups: `GetDockControlForWindow(AWnd)`, `GetFloatDockSiteAtPos(P)`,
`GetNearestDockSiteAtPos(P)`.
