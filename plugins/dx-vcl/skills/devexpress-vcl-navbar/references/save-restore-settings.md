# Save & Restore Settings — DevExpress ExpressNavBar (VCL)

`TdxNavBar` can persist its layout (items, groups, links, View, optionally custom styles) to the registry,
an INI file, or a stream, and reload it later.

## When You Need This

- Save and restore the layout (registry, INI, stream)

## Key Methods

| Method | Unit | Purpose |
|---|---|---|
| `TdxNavBar.SaveToRegistry(ARegistryPath: string; SaveStyles: Boolean = True)` | `dxNavBar` | Save layout to the registry |
| `TdxNavBar.LoadFromRegistry(ARegistryPath: string; LoadStyles: Boolean = True)` | `dxNavBar` | Restore layout from the registry |
| `TdxNavBar.SaveToIniFile(AFileName: string; SaveStyles: Boolean = True)` | `dxNavBar` | Save layout to an INI file |
| `TdxNavBar.LoadFromIniFile(AFileName: string; LoadStyles: Boolean = True)` | `dxNavBar` | Restore layout from an INI file |
| `TdxNavBar.SaveToStream(AStream: TStream; SaveStyles: Boolean = True)` | `dxNavBar` | Save layout to a `TStream` |
| `TdxNavBar.LoadFromStream(AStream: TStream; LoadStyles: Boolean = True)` | `dxNavBar` | Restore layout from a `TStream` |

Items, groups, links, and the active `View` are **always** saved/restored. The `SaveStyles`/`LoadStyles`
`Boolean` argument only controls whether custom style
settings stored in `OptionsStyle.CustomStyleRepository` are included. Default style settings (`OptionsStyle.DefaultStyles`), controls embedded in groups, and settings of the NavBar control
itself are **never** saved/restored ([classic-styles.md](classic-styles.md) explains default vs. custom styles).
If the loaded View differs from the current one, its default styles are applied.

## Basic Usage — Registry

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TForm1.FormCreate(Sender: TObject);
begin
  dxNavBar1.SaveToRegistry('HKEY_LOCAL_MACHINE\SOFTWARE\Developer Express Inc\NavBarLayout', True);
end;

procedure TForm1.cxButton1Click(Sender: TObject);
begin
  dxNavBar1.LoadFromRegistry('HKEY_LOCAL_MACHINE\SOFTWARE\Developer Express Inc\NavBarLayout', True);
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TForm1::FormCreate(TObject *Sender)
{
  dxNavBar1->SaveToRegistry("HKEY_LOCAL_MACHINE\\SOFTWARE\\Developer Express Inc\\NavBarLayout", true);
}

void __fastcall TForm1::cxButton1Click(TObject *Sender)
{
  dxNavBar1->LoadFromRegistry("HKEY_LOCAL_MACHINE\\SOFTWARE\\Developer Express Inc\\NavBarLayout", true);
}
```

***

## Basic Usage — INI File

Useful when you build multiple `TdxNavBar` controls with the same structure: customize one, save its
layout to an INI file, and apply the saved settings to the others.

# [Delphi](#tab/tabid-delphi)
```delphi
dxNavBar1.SaveToIniFile('Example.ini', True);
dxNavBar2.LoadFromIniFile('Example.ini', True);
```

# [C++](#tab/tabid-cpp)
```cpp
dxNavBar1->SaveToIniFile("Example.ini", true);
dxNavBar2->LoadFromIniFile("Example.ini", true);
```

***

## Notes

- A load call adds and modifies stored groups; it does not delete groups created after the save call.
  Before loading a layout, clear existing content with `dxNavBar1.Groups.Clear` (and re-create items) if
  you want to restore only the saved groups.
- `Groups.Clear` also destroys group controls and the controls embedded in them, and loading does not
  restore `OptionsGroupControl.UseControl` (verified: `False` after an INI round trip). After a
  clear-then-load, re-create embedded controls in code. Loading **without** `Clear` keeps existing group
  controls.
- Verified round trip (`SaveToStream`/`SaveToIniFile` → change → `LoadFrom*`): `View`, group/item captions,
  links, and `OptionsExpansion.Expanded` are restored.

## Troubleshooting

- **Layout not restored**: ensure the same registry path/INI file name is used for save and load.
- **Duplicated items after load**: clear the current layout (`Groups.Clear`) before loading when the saved layout includes items.
