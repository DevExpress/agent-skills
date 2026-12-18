# Custom Skins and the VCL Skin Editor

Use when the built-in catalog is not enough: a custom skin, modified colors/palettes, custom skin
elements, or a skin loaded dynamically from a file.

**Concepts:** a skin is a set of **skin elements**, one per kind of UI element. Each element has a
background layer (solid/gradient/texture) and an optional glyph layer, with per-state sections (Normal,
Hot, Pressed, Disabled, Active). Vector skins also have **color palettes**: a Base Palette (the skin's color
scheme; extra presets possible), Skin Element State Palettes (per element texture/glyph state colors;
unspecified colors fall back to the base palette), and a lowest-priority Default Palette for custom SVG
glyphs.

## When You Need This

- A VCL Skin Editor skin (unit or `.skinres`), batch export, skin elements in code

## Skin Editor Output

A custom skin is authored in the standalone **VCL Skin Editor** (installed with DevExpress VCL) as a
`.skinproj` project; each skin in it starts from a built-in template skin. What the application uses is
the editor's output:

- **Build** generates, at the project location and named after the project: a **.RES** resource, a **.PAS**
  unit (registers the skin names), and **.DPK/.BPK/.CPP** IDE package files.
- A binary **`.skinres`** file — saved from the editor, or exported in batch:
  `dxSkinEditor.exe /MAKESKINRES="<path>\Project.skinproj" [/OUTPATH="<dir>"] [/S]` (`/S` = silent).

## Use the Custom Skin in an Application

**Option A — compiled skin unit:** copy the generated `.RES`/`.PAS` into the project, add the unit to
`uses` (C++: add to the project / `#include` its header), then set `SkinName` to the skin name defined in
the Skin Editor project.

**Option B — dynamic `.skinres` loading** (one skin in memory at a time; only saves memory if no built-in
or custom skin units are linked): load the skin project's `.skinres` file and set
`SkinName := 'UserSkin'`:

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxSkinsDefaultPainters;  // dxSkinsUserSkinLoadFromFile
// ...
dxSkinController1.NativeStyle := False;
if dxSkinsUserSkinLoadFromFile('MySkin.skinres') then  // optional 2nd param: skin name in the file
  dxSkinController1.SkinName := 'UserSkin'
else
  dxSkinController1.SetSkin('WXICompact', 'Sharpness');  // fallback (needs dxSkinWXI)
```

# [C++](#tab/tabid-cpp)
```cpp
#include "dxSkinsDefaultPainters.hpp"
// ...
dxSkinController1->NativeStyle = false;
if (dxSkinsUserSkinLoadFromFile("MySkin.skinres"))
  dxSkinController1->SkinName = "UserSkin";
else
  dxSkinController1->SetSkin("WXICompact", "Sharpness");
```

***

Related functions (unit `dxSkinsDefaultPainters`): `dxSkinsUserSkinLoadFromStream(AStream, ASkinName = '')`,
`dxSkinsUserSkinLoadFromFileByIndex`, `dxSkinsLoadedUserSkinHasMissingElements` (validate a loaded skin
against the current skin version).

## Show Skin Display Names

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  cxLookAndFeels, dxSkinInfo, dxSkinsDefaultPainters;
var
  ASkinInfo: TdxSkinInfo;
begin
  // GetPainterData returns False for non-skin (traditional) styles
  if RootLookAndFeel.Painter.GetPainterData(ASkinInfo) then
    Caption := ASkinInfo.Skin.DisplayName;  // Skin.Name = internal name ('WXI')
  // List display names (True) instead of internal names stored in a .skinres file
  dxSkinsUserSkinPopulateSkinNames('CustomSkins.skinres', cxComboBox1.Properties.Items, True);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxLookAndFeels.hpp"
#include "dxSkinInfo.hpp"
#include "dxSkinsDefaultPainters.hpp"
// ...
TdxSkinInfo *ASkinInfo = nullptr;
if (RootLookAndFeel()->Painter->GetPainterData(&ASkinInfo))  // untyped var -> void*: pass the address
  Caption = ASkinInfo->Skin->DisplayName;  // Skin->Name = internal name ("WXI")
dxSkinsUserSkinPopulateSkinNames("CustomSkins.skinres", cxComboBox1->Properties->Items, true);
```

***

## Add Custom Elements/Colors/Properties in Code (Rare)

Skin changes normally belong in the Skin Editor project. Programmatic access (Delphi; units `cxLookAndFeels`, `dxSkinInfo`,
`cxLookAndFeelPainters`, `dxSkinsCore`): `cxLookAndFeelPaintersManager.GetPainter(ASkinName, APainter)` →
`APainter.GetPainterData(ASkinInfo)` → `ASkinInfo.Skin` (`TdxSkin`).

| Goal | Methods |
|---|---|
| Elements (on a `TdxSkinControlGroup` from `Skin.GetGroupByName`) | `AddElement`/`AddElementEx`, `Elements`/`GetElementByName`, `Delete`/`RemoveElement`; copy with `TdxSkinElement.Assign` |
| Colors (skin) / properties (skin, group, element) | `AddColor`, `GetColorByName`; `AddProperty(AName, TdxSkinIntegerProperty)`, `GetPropertyByName`, `DeleteProperty` |

```delphi
var
  APainter: TcxCustomLookAndFeelPainter;
  ASkinInfo: TdxSkinInfo;
  ASkin: TdxSkin;
  AFormGroup: TdxSkinControlGroup;
  AOld: TdxSkinElement;
begin
  if cxLookAndFeelPaintersManager.GetPainter('MySkin_MoneyTwins1', APainter) then
  begin
    APainter.GetPainterData(ASkinInfo);
    ASkin := ASkinInfo.Skin;
    ASkin.AddColor('PreviewTextColor', TdxComplexColor.Create(ASkin.GetColorByName('SelectionColor').Value));
    AFormGroup := ASkin.GetGroupByName('Form');
    with AFormGroup.GetElementByName('FormCaption') do  // new integer property on an element
      TdxSkinIntegerProperty(AddProperty('TextShadowOffset', TdxSkinIntegerProperty)).Value :=
        TdxSkinIntegerProperty(GetPropertyByName('FontDelta')).Value + 1;
    AOld := AFormGroup.GetElementByName('FormLegacyLogo');
    if AOld <> nil then
    begin
      AFormGroup.AddElement('FormLogo').Assign(AOld);  // new element copies the old one
      AFormGroup.RemoveElement(AOld);
    end;
  end;
end;
```

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Custom skin not applied | Generated skin unit not in `uses` / `.skinres` not loaded first | Add the unit (Option A), or load the file before `SkinName := 'UserSkin'` |
| `dxSkinsUserSkin*` undeclared | Missing unit | Add `dxSkinsDefaultPainters` |
| `DisplayName` read fails | Active look & feel is not a skin | Guard with the `GetPainterData` result |
