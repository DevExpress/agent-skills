# Runtime Docking — ExpressDockingLibrary (VCL)

Dock, float, undock, show/hide, create and free dock controls in code, and react to docking events.
Members are on `TdxCustomDockControl` (unit `dxDockControl`) unless noted; `TdxDockPanel` is in `dxDockPanel`.
Member summary: [key-api.md](key-api.md#tdxcustomdockcontrol-unit-dxdockcontrol).
Basic `DockTo` calls: [SKILL.md Quick Start](../SKILL.md#quick-start-example--dock-three-panels).

> **Wiring a button, menu, or form event to this code**: the `.dfm` line (`OnClick = btnShowClick`,
> `OnCreate = FormCreate`) is required, and the method must be published — in Delphi, in the form class's
> first (IDE-managed) section; in C++, under `__published:` in the form's `.h`, never `public:`/`private:`.
> Otherwise the form fails to load (`Error reading btnShow.OnClick: Invalid property value`), or the handler never runs.

## When You Need This

- Dock, float, undock in code
- Restrict docking
- Show/hide/close (auto hidden too)
- A "View" command
- `DockState`
- Dynamic panels
- Docking events

## Docking Operations in Code

- `DockTo(AControl, AType, AIndex)` — `AIndex` is the tab index (tab container) or visual position (side
  container, left→right / top→bottom); negative or too large → last. Read the result from `DockIndex`.
- `MakeFloating` floats like a caption double-click; `MakeFloating(X, Y)` floats at screen coordinates
  (or moves an already floating control's window).
- `UnDock` clears the parent: the control is no longer displayed. Undock before rearranging in code — the
  same `DockTo` sequence on a docked layout can give different results. `LoadLayoutFrom*` undocks everything itself.
- `DockTo` undocks the moving control itself, and a **rejected** `DockTo` changes nothing. After an explicit
  `UnDock`, a rejected `DockTo` leaves the panel **undocked and invisible** ("the panel disappeared"). Skip the
  `UnDock` when moving one panel; if you undock, check `Panel.ParentDockControl <> nil` afterwards and fall back
  (dock to the site edge or `MakeFloating`).
- **A panel inside a tab container accepts only `dtClient`** (the moving panel becomes/moves to a tab of that
  container, even when it already is one). `DockTo(TabbedPanel, dtLeft…)` is ignored; dock to
  `TabbedPanel.TabContainer` with an edge type (side container next to the whole tab group) or to a site edge.
  Branch on `Target.TabContainer <> nil` when the target may be tabbed.
- A container left with one child is **destroyed** (`UnDock`, `Close`, or a `DockTo` that moves a child out).
  Never keep a `TabContainer`/`SideContainer` reference across docking operations — re-read it from a panel
  after each call; a stale reference raises an access violation.
- Wrap several operations in `dxDockingController.BeginUpdate`/`EndUpdate` to update the layout once.

# [Delphi](#tab/tabid-delphi)
```delphi
var
  P: TPoint;
  I: Integer;
begin
  // Float a panel at the top-left corner of its form's client area
  P := dxDockPanel1.ParentForm.ClientToScreen(Point(0, 0));
  dxDockPanel1.MakeFloating(P.X, P.Y);

  // Float all dock panels
  with dxDockingController do
    for I := 0 to DockControlCount - 1 do
      if DockControls[I] is TdxDockPanel then
        DockControls[I].MakeFloating;

  // Undock all dock panels (restart the scan: undocking can destroy containers)
  I := 0;
  with dxDockingController do
    while I < DockControlCount do
      if (DockControls[I] is TdxDockPanel) and (DockControls[I].ParentDockControl <> nil) then
      begin
        DockControls[I].UnDock;
        I := 0;
      end
      else
        Inc(I);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Float a panel at the top-left corner of its form's client area
TPoint P = dxDockPanel1->ParentForm->ClientToScreen(TPoint(0, 0));
dxDockPanel1->MakeFloating(P.X, P.Y);

TdxDockingController *C = dxDockingController();
// Float all dock panels
for (int i = 0; i < C->DockControlCount; i++)
  if (dynamic_cast<TdxDockPanel*>(C->DockControls[i]))
    C->DockControls[i]->MakeFloating();

// Undock all dock panels (restart the scan: undocking can destroy containers)
int i = 0;
while (i < C->DockControlCount)
  if (dynamic_cast<TdxDockPanel*>(C->DockControls[i]) && C->DockControls[i]->ParentDockControl)
  {
    C->DockControls[i]->UnDock();
    i = 0;
  }
  else
    i++;
```

***

## Restricting Docking

- An operation (end-user or `DockTo`) succeeds only if the source's `AllowDock` **and** the target's
  `AllowDockClients` include the dock type. Both default to all five `dt*` values and are checked only
  when docking.
- `AllowDock := []` makes the control float-only: it can no longer be docked anywhere. An already docked
  control stays docked (no automatic float, `AllowFloating` unchanged) until you call `MakeFloating`.
  `Dockable := False` freezes it for end-users (no drag/double-click docking; code still can dock it); `AllowFloating := False` keeps it docked.
- End-users drag a caption (or tab) to dock; holding **Ctrl** on drop floats without docking; **Esc** cancels.
  Double-clicking a caption/tab floats it and restores it again (manager option `doDblClickDocking`, on by default).
- For per-target logic, handle `OnDocking`/`OnCanDocking` (below).

# [Delphi](#tab/tabid-delphi)
```delphi
dxDockPanel1.AllowDockClients := [];   // nothing docks into this panel
dxDockPanel1.AllowDock := [dtLeft, dtRight];   // dock only to left/right edges
dxDockPanel1.AllowFloating := False;   // must stay docked
```

# [C++](#tab/tabid-cpp)
```cpp
dxDockPanel1->AllowDockClients = TdxDockingTypes();   // nothing docks into this panel
dxDockPanel1->AllowDock = TdxDockingTypes() << dtLeft << dtRight;   // dock only to left/right edges
dxDockPanel1->AllowFloating = false;   // must stay docked
```

***

## Show, Hide, Close, Create, and Destroy

| Action | Effect |
|---|---|
| `Visible := False` | Hides; the control keeps its parent and reappears in the same place/container when shown |
| `Close` / Close button | Fires `OnCloseQuery` then `OnClose`; then hides — or undocks (`doUndockOnClose`) or frees (`doFreeOnClose`) |
| `UnDock` | Removes from the layout (not displayed) |
| `Free` | Destroys the control |

Events: `OnVisibleChanging`/`OnVisibleChanged`, `OnClose(Sender: TdxCustomDockControl)` (before the close
action; not fired when `OnCloseQuery` cancels), `OnCloseQuery(Sender: TdxCustomDockControl; var CanClose:
Boolean)` to cancel or replace closing. Tool-window panels are usually designed once and toggled;
document panels are created/freed at runtime.

`DockState: TdxDockingState` (read-only) tells which of these applies: `dsDocked`, `dsFloating`, `dsHidden`
(`Visible = False`), `dsUndocked` (no parent), `dsDestroyed`. A panel inside an auto hidden container reports
`dsDocked` (verified).

### Show and activate a tool window ("View" menu)

One handler per "View → Messages/Watches/…" command: show the panel if it was closed/hidden, then make it
the active dock control. Activation also selects its tab in a tab container and slides an auto hidden
panel/container in (verified with a panel in an auto hidden tab container: the container slides in with that
tab selected).

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.ShowAndActivate(APanel: TdxDockPanel);
begin
  if not APanel.Visible then
    APanel.Visible := True;                        // closed panels come back where they were
  dxDockingController.ActiveDockControl := APanel; // = APanel.Activate
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::ShowAndActivate(TdxDockPanel *APanel)
{
  if (!APanel->Visible)
    APanel->Visible = true;                          // closed panels come back where they were
  dxDockingController()->ActiveDockControl = APanel; // = APanel->Activate()
}
```

***

If an auto hidden control is not on screen, `Visible := False` does nothing — show it first (or turn off
`AutoHide`):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.Button1Click(Sender: TObject);
begin
  if dxDockPanel1.AutoHide and not dxDockPanel1.Visible then
  begin
    dxDockingController.BeginUpdate;
    try
      dxDockPanel1.Visible := True;   // bring the auto hidden panel on screen
      dxDockPanel1.Visible := False;  // now hide it
    finally
      dxDockingController.EndUpdate;
    end;
  end
  else
    dxDockPanel1.Visible := not dxDockPanel1.Visible;
end;

// Instead of closing, dock the panel to the left edge and auto hide it
procedure TForm1.dxDockPanel1CloseQuery(Sender: TdxCustomDockControl; var CanClose: Boolean);
begin
  CanClose := False;
  Sender.DockTo(dxDockSite1, dtLeft, -1);
  Sender.AutoHide := True;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::Button1Click(TObject *Sender)
{
  if (dxDockPanel1->AutoHide && !dxDockPanel1->Visible)
  {
    dxDockingController()->BeginUpdate();
    try {
      dxDockPanel1->Visible = true;   // bring the auto hidden panel on screen
      dxDockPanel1->Visible = false;  // now hide it
    }
    __finally {
      dxDockingController()->EndUpdate();
    }
  }
  else
    dxDockPanel1->Visible = !dxDockPanel1->Visible;
}

// Instead of closing, dock the panel to the left edge and auto hide it
void __fastcall TForm1::dxDockPanel1CloseQuery(TdxCustomDockControl *Sender, bool &CanClose)
{
  CanClose = false;
  Sender->DockTo(dxDockSite1, dtLeft, -1);
  Sender->AutoHide = true;
}
```

***

### Create document panels dynamically and close them

Insert loads a bitmap into a new panel docked to the site (tabbed after the first); Delete closes all panels,
which frees them because of `doFreeOnClose`. The form has `dxDockingManager1`, `OpenDialog1`, and
`dxDockSite1` (`Align = alClient`).

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxDockControl, dxDockPanel, cxPC, Vcl.ExtCtrls, Vcl.Dialogs;

procedure TForm1.FormCreate(Sender: TObject);
begin
  OpenDialog1.Filter := '*.bmp|*.bmp';
  dxDockingManager1.Options := dxDockingManager1.Options + [doFreeOnClose];
  dxDockingManager1.DefaultTabContainerSiteProperties.TabsProperties.TabPosition := tpTop;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  APanel: TdxDockPanel;
  AImage: TImage;
  I: Integer;
begin
  if (Key = VK_INSERT) and OpenDialog1.Execute then
  begin
    APanel := TdxDockPanel.Create(Self);
    APanel.Caption := ExtractFileName(OpenDialog1.FileName);
    if dxDockSite1.ChildCount > 0 then
      APanel.DockTo(dxDockSite1.Children[1], dtClient, dxDockSite1.Children[1].ChildCount + 1)
    else
      APanel.DockTo(dxDockSite1, dtClient, 0);
    AImage := TImage.Create(Self);
    AImage.Parent := APanel;
    AImage.Align := alClient;
    AImage.Center := True;
    AImage.Picture.LoadFromFile(OpenDialog1.FileName);
  end;
  if Key = VK_DELETE then
    // backwards + bound check: freeing a panel can also free its container
    for I := dxDockingController.DockControlCount - 1 downto 0 do
      if (I < dxDockingController.DockControlCount) and
        (dxDockingController.DockControls[I] is TdxDockPanel) then
        dxDockingController.DockControls[I].Close;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxDockControl.hpp"
#include "dxDockPanel.hpp"
#include "cxPC.hpp"
#include <Vcl.ExtCtrls.hpp>
#include <Vcl.Dialogs.hpp>

void __fastcall TForm1::FormCreate(TObject *Sender)
{
  OpenDialog1->Filter = "*.bmp|*.bmp";
  dxDockingManager1->Options = dxDockingManager1->Options << doFreeOnClose;
  dxDockingManager1->DefaultTabContainerSiteProperties->TabsProperties->TabPosition = Cxpc::tpTop;
}

void __fastcall TForm1::FormKeyDown(TObject *Sender, WORD &Key, TShiftState Shift)
{
  if (Key == VK_INSERT && OpenDialog1->Execute())
  {
    TdxDockPanel *APanel = new TdxDockPanel(this);
    APanel->Caption = ExtractFileName(OpenDialog1->FileName);
    if (dxDockSite1->ChildCount > 0)
      APanel->DockTo(dxDockSite1->Children[1], dtClient, dxDockSite1->Children[1]->ChildCount + 1);
    else
      APanel->DockTo(dxDockSite1, dtClient, 0);
    TImage *AImage = new TImage(this);
    AImage->Parent = APanel;
    AImage->Align = alClient;
    AImage->Center = true;
    AImage->Picture->LoadFromFile(OpenDialog1->FileName);
  }
  if (Key == VK_DELETE)
  {
    TdxDockingController *C = dxDockingController();
    // backwards + bound check: freeing a panel can also free its container
    for (int i = C->DockControlCount - 1; i >= 0; i--)
      if (i < C->DockControlCount && dynamic_cast<TdxDockPanel*>(C->DockControls[i]))
        C->DockControls[i]->Close();
  }
}
```

***

## Docking Events

Handlers are per control; `TdxDockingManager` duplicates some of them (`OnLayoutChanged`, `OnCreate*` site/container events) for app-wide handling.

# [Delphi](#tab/tabid-delphi)
```delphi
// Assign to every panel's OnDocking: panels may dock only to dock/layout sites (no containers)
procedure TForm1.dxDockPanel1Docking(Sender: TdxCustomDockControl; Zone: TdxZone;
  X, Y: Integer; var Accept: Boolean);
begin
  if Zone = nil then Exit;
  Accept := (Zone.Owner is TdxDockSite) or (Zone.Owner is TdxLayoutDockSite);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Assign to every panel's OnDocking: panels may dock only to dock/layout sites (no containers)
void __fastcall TForm1::dxDockPanel1Docking(TdxCustomDockControl *Sender,
  TdxZone *Zone, int X, int Y, bool &Accept)
{
  if (Zone == NULL) return;
  Accept = (dynamic_cast<TdxDockSite*>(Zone->Owner) != NULL) ||
           (dynamic_cast<TdxLayoutDockSite*>(Zone->Owner) != NULL);
}
```

***

| Event (signature after `Sender: TdxCustomDockControl`) | Fires |
|---|---|
| `OnDocking(Zone, X, Y, var Accept)` | Repeatedly while the control is dragged over a target; `Accept := False` rejects it |
| `OnCanDocking(Source, Zone, X, Y, var Accept)` | On the *target*, right after the source's `OnDocking`; keep `Accept = False` if it already is |
| `OnDock(Site, ADockType, AIndex)` | After docking to a site/container (not when floated — use `OnEndDocking`) |
| `OnUnDock(Site)` / `OnMakeFloating(X, Y)` | After undocking / floating |
| `OnStartDocking(X, Y)` / `OnEndDocking(Zone, X, Y)` | End-user drag start/end (`OnStartDocking` not raised for code); `Zone = nil` → floated |
| `OnLayoutChanged` | The control docked, floated, or another control docked into it. `TdxDockingManager.OnLayoutChanged` = any layout change |
| `OnActivate`; manager `OnActiveDockControlChanged(Sender: TObject)` | Active dock control changes |
| `OnParentChanging` / `OnParentChanged` | Before/after docking or auto hide recreates the window handle — save/restore state of child controls (for example, memo selection) |

Context menu for dock controls: [dock-context-menu.md](dock-context-menu.md).
