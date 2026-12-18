# Merging Another Bar Manager (frames, modules) — DevExpress ExpressBars (VCL)

Use this when a frame, module, or embedded form has its **own** `TdxBarManager` (own items, `OnClick` handlers,
image lists) and its commands must appear in the main form's toolbars or Ribbon while that module is active.
MDI child forms merge automatically on maximize — see [toolbars-and-buttons.md](toolbars-and-buttons.md#mdi-applications).

## When You Need This

- A frame/module with its own manager: `Merge`/`Unmerge`

## What `Merge`/`Unmerge` do (verified)

`MainManager.Merge(AChild: TdxBarManager; ACanCreateNewBar: Boolean = True)` (unit `dxBar`):

- Takes **only child toolbars whose `Visible` is `True` at the moment of the call**; hidden ones are skipped silently
  (see [Child toolbars must be visible](#child-toolbars-must-be-visible-when-merge-runs)).
- A child toolbar whose `Caption` equals the caption of a main-manager toolbar is merged **into** that toolbar (its
  links are appended there).
- Every other visible child toolbar gets a **new** `TdxBar` in the main manager with the same `Caption`, holding its
  links (`ACanCreateNewBar = False` skips them). Find it with `MainManager.BarByCaption(ChildBar.Caption)` — keep
  toolbar captions unique. Until you dock it in a Ribbon group it is a normal toolbar docked at the main form's top.
- The child toolbars are hidden while merged. The **items stay in the child manager** (owner = the frame), so a
  click on a merged link runs the frame's own `OnClick` handler.
- Raises `EdxBarMergeException` if a child toolbar is already merged; merging a manager into itself also raises.

`MainManager.Unmerge(AChild)` removes the links, deletes the toolbars `Merge` created, and makes the child
toolbars visible again (they reappear docked on the frame if the frame is showing). `Unmerge` without a
parameter unmerges every child. Notifications: `OnBeforeMerge`, `OnMerge`, `OnAfterMerge`
(`procedure(Sender, ChildBarManager: TdxBarManager; AddItems: Boolean)`; `AddItems` = `True` for merge).

## A Ribbon group accepts only toolbars of `Ribbon.BarManager`

`Group.ToolBar := FrameBar` with a toolbar of another manager is **silently ignored** (`ToolBar` stays `nil`; no
exception). Merge first, then dock the toolbar that `Merge` created in the main manager.

## Pattern: one Ribbon tab per active module (verified)

`tabModule` is a `TdxRibbonTab` of the main Ribbon reserved for the module (no groups in the `.dfm`). Each frame
has its own manager `bmFrame` whose toolbars become the tab's groups.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMainForm.ActivateModule(AFrame: TModuleFrame);
var
  I: Integer;
  AMergedBar: TdxBar;
begin
  dxRibbon1.BeginUpdate;
  try
    dxBarManager1.Merge(AFrame.bmFrame);             // visible frame toolbars -> toolbars of dxBarManager1
    tabModule.Groups.Clear;
    for I := 0 to AFrame.bmFrame.Bars.Count - 1 do
    begin
      AMergedBar := dxBarManager1.BarByCaption(AFrame.bmFrame.Bars[I].Caption);
      if AMergedBar <> nil then
        tabModule.Groups.Add.ToolBar := AMergedBar;  // a group shows only a toolbar of Ribbon.BarManager
    end;
    tabModule.Caption := 'Mail';                     // the module's name
    tabModule.Active := True;
  finally
    dxRibbon1.EndUpdate;
  end;
end;

procedure TMainForm.DeactivateModule(AFrame: TModuleFrame);
begin
  dxRibbon1.BeginUpdate;
  try
    AFrame.Visible := False;                         // hide first: Unmerge shows the frame's toolbars again
    tabModule.Groups.Clear;
    dxBarManager1.Unmerge(AFrame.bmFrame);           // deletes the merged toolbars
  finally
    dxRibbon1.EndUpdate;
  end;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMainForm::ActivateModule(TModuleFrame *AFrame)
{
  dxRibbon1->BeginUpdate();
  try {
    dxBarManager1->Merge(AFrame->bmFrame);
    tabModule->Groups->Clear();
    for (int I = 0; I < AFrame->bmFrame->Bars->Count; I++) {
      TdxBar *AMergedBar = dxBarManager1->BarByCaption(AFrame->bmFrame->Bars->Items[I]->Caption);
      if (AMergedBar != NULL)
        tabModule->Groups->Add()->ToolBar = AMergedBar;
    }
    tabModule->Caption = "Mail";
    tabModule->Active = true;
  }
  __finally {
    dxRibbon1->EndUpdate();
  }
}

void __fastcall TMainForm::DeactivateModule(TModuleFrame *AFrame)
{
  dxRibbon1->BeginUpdate();
  try {
    AFrame->Visible = false;
    tabModule->Groups->Clear();
    dxBarManager1->Unmerge(AFrame->bmFrame);
  }
  __finally {
    dxRibbon1->EndUpdate();
  }
}
```

***

Switching modules: `DeactivateModule(Old)`, then `ActivateModule(New)` and `New.Visible := True`. To send some
toolbars to a contextual tab instead, mark them (for example `Tag = 1` on the frame's `TdxBar`) and add those to the
context's tab in the same loop. Both managers should use compatible image lists (each item draws from **its own**
manager's `ImageOptions.Images`/`LargeImages`).

## Child toolbars must be visible when `Merge` runs

- In the frame's `.dfm`, write each toolbar to merge with `Visible = True` and docked
  (`DockingStyle = dsTop`, `DockedDockingStyle = dsTop`) — a `dsNone` toolbar appears as a floating window whenever
  it becomes visible (for example after `Unmerge`).
- A frame toolbar's `Visible` reads **`False` after the frame got its `Parent` while hidden**
  (`Frame.Visible := False; Frame.Parent := Panel;`) — `Merge` then adds nothing (verified). Either merge **before**
  assigning the frame's `Parent` the first time (create the frame, `ActivateModule`, then `Parent`/`Align`), or set
  `Visible := True` on each toolbar to merge right before `Merge` (`Merge` hides them again).
- After `Unmerge` the toolbars are visible again, so a later `Merge` of the same (hidden) frame works without
  extra steps (verified).
- A toolbar that must not be merged: `Visible = False` in the frame's `.dfm` (or merge with `TdxBar.Merge`
  per toolbar: `MainBar.Merge(ChildBar)` / `MainBar.Unmerge(ChildBar)`).

Merging is one-level: a toolbar that already holds merged toolbars cannot itself be merged elsewhere. Item-level
merge rules (`TdxBarItem.MergeKind`, `MergeOrder`) and MDI options: [toolbars-and-buttons.md](toolbars-and-buttons.md#mdi-applications).
