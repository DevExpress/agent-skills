# Layout Persistence — ExpressDockingLibrary (VCL)

Save the docking layout (positions, sizes, containers) and restore it later. Unit `dxDockControl`.

| Class | Methods | Scope |
|---|---|---|
| `TdxDockingController` (global `dxDockingController`) | `SaveLayoutToIniFile(AFileName; AForm = nil)`, `LoadLayoutFromIniFile(…)`, `SaveLayoutToRegistry(ARegistryPath; AForm = nil)`, `LoadLayoutFromRegistry(…)`, `SaveLayoutToStream(AStream; AForm = nil)`, `LoadLayoutFromStream(…)` | All forms when `AForm` is omitted/`nil`; only `AForm`'s dock controls otherwise |
| `TdxDockingManager` | Same names, **one parameter only** (`AFileName` / `ARegistryPath` / `AStream`) — passing a form fails with `E2034 Too many actual parameters` | Only dock controls on the manager's own form |

- INI file: the name is opened as given, so a name without a path lands in the **current working directory**
  (not necessarily the executable's folder — shortcuts, the IDE, and other launchers change it). For a file next
  to the `.exe`, build the full path as below. A missing extension becomes `.ini`;
  `LoadLayoutFromIniFile` silently does nothing when the file does not exist.
- **Dock controls are matched by `Name`.** `.dfm` components have one; give every `TdxDockSite` and
  `TdxDockPanel` created in code a unique `Name` before saving (`Panel.Name := 'pnlOutput'`). Unnamed controls
  are saved as `Name=` and not matched on load (verified): wrong positions/sizes, the panel ends up outside your
  site, then access violations.
- Loading undocks all controls first, so the result does not depend on the current arrangement. Make sure
  the same dock panels/sites exist at load time as at save time (`TdxDockingManager.OnCreateMissingDockControl`
  exists for missing ones — confirm its usage via MCP).

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  System.IOUtils;

function TForm1.LayoutFileName: string;
begin
  Result := TPath.Combine(TPath.GetDirectoryName(ParamStr(0)), 'DockLayout.ini');
end;

procedure TForm1.SaveLayoutClick(Sender: TObject);
begin
  dxDockingController.SaveLayoutToIniFile(LayoutFileName, Self);   // omit Self for all forms
  // or, with a manager on this form: dxDockingManager1.SaveLayoutToIniFile(LayoutFileName);
end;

procedure TForm1.LoadLayoutClick(Sender: TObject);
begin
  if FileExists(LayoutFileName) then
    dxDockingController.LoadLayoutFromIniFile(LayoutFileName, Self);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include <System.IOUtils.hpp>

String __fastcall TForm1::LayoutFileName()
{
  return TPath::Combine(TPath::GetDirectoryName(ParamStr(0)), "DockLayout.ini");
}

void __fastcall TForm1::SaveLayoutClick(TObject *Sender)
{
  dxDockingController()->SaveLayoutToIniFile(LayoutFileName(), this);   // omit this for all forms
  // or, with a manager on this form: dxDockingManager1->SaveLayoutToIniFile(LayoutFileName());
}

void __fastcall TForm1::LoadLayoutClick(TObject *Sender)
{
  if (FileExists(LayoutFileName()))
    dxDockingController()->LoadLayoutFromIniFile(LayoutFileName(), this);
}
```

***

Verified round trip (also for named code-created controls, and `TdxDockingManager.SaveLayoutToStream`/
`LoadLayoutFromStream` with a `TMemoryStream` rewound to `Position := 0` for a "reset layout" default): save,
merge panels into tabs / float / move, load — the left/center/right arrangement and sizes come back, and
controls inside the panels (buttons, memos) keep their panel. Re-sync any UI state that depends on the layout
(for example, a "merge into tabs" button's `Enabled`) after loading.

## When You Need This

- Save/restore layouts (INI, registry, stream)
- What a layout file stores
- Preset layouts

## What a Layout Stores and Preset Layouts

- The INI layout has a `[Root]` section (`DockControlCount`) and one numbered section per dock control
  (`ClassName`, `Name`, `ParentForm`, `DockType`, sizes, `ChildCount`/`ChildrenN`). Besides positions it stores
  each control's **settings**: `AllowDock*`/`AllowDockClients*`, `AllowFloating`, caption buttons, `Dockable`,
  `Visible`, `AutoHide`, and for tab containers `ShowCaption`, `AutoHideBarExpandAllTabs`, and the
  `TabsProperties` (tab position, close-button mode, options). Loading **overwrites** the `.dfm`/code values of
  these properties (verified: `TabPosition`, `ShowCaption`, `CaptionButtons`, `Dockable` changed after saving came
  back on load) — set such properties again after loading if code must enforce them, or re-save the layouts.
- Layout sites, containers, and float sites created by end-user docking are saved with an empty `Name=` and
  recreated on load — only `TdxDockSite`s and `TdxDockPanel`s need names.
- Never hand-write a layout file. To ship **preset layouts** ("Default", "Debug" desktops), arrange the panels,
  save each preset with `SaveLayoutToIniFile`, deploy the files next to the `.exe` (any extension, for example
  `.layout`), list them, and load the selected one:

# [Delphi](#tab/tabid-delphi)
```delphi
const
  LayoutExt = '.layout';

procedure TForm1.PopulateLayouts(AItems: TStrings);   // e.g. a combo box's Items
var
  SR: TSearchRec;
begin
  AItems.Clear;
  if FindFirst(ExtractFilePath(ParamStr(0)) + '*' + LayoutExt, faAnyFile, SR) = 0 then
  try
    repeat
      AItems.Add(ChangeFileExt(SR.Name, ''));
    until FindNext(SR) <> 0;
  finally
    FindClose(SR);
  end;
end;

procedure TForm1.ApplyLayout(const APresetName: string);
var
  AFileName: string;
begin
  AFileName := ExtractFilePath(ParamStr(0)) + APresetName + LayoutExt;
  if FileExists(AFileName) then
    dxDockingController.LoadLayoutFromIniFile(AFileName);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
const String LayoutExt = ".layout";

void __fastcall TForm1::PopulateLayouts(TStrings *AItems)   // e.g. a combo box's Items
{
  AItems->Clear();
  TSearchRec SR;
  if (FindFirst(ExtractFilePath(ParamStr(0)) + "*" + LayoutExt, faAnyFile, SR) == 0)
  {
    try {
      do
        AItems->Add(ChangeFileExt(SR.Name, ""));
      while (FindNext(SR) == 0);
    }
    __finally {
      FindClose(SR);
    }
  }
}

void __fastcall TForm1::ApplyLayout(const String APresetName)
{
  String AFileName = ExtractFilePath(ParamStr(0)) + APresetName + LayoutExt;
  if (FileExists(AFileName))
    dxDockingController()->LoadLayoutFromIniFile(AFileName);
}
```

***
