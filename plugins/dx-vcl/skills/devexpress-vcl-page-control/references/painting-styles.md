# Tab Painting Styles — DevExpress ExpressPageControl (VCL)

`TcxPageControl` and `TcxTabControl` share eleven predefined painting styles (unit `cxPC`).

## When You Need This

- The 11 painting styles (`Properties.Style`, `SetStyleByStyleName`)
- Default/XP/`LookAndFeel` interplay
- The Skin style
- Multi-select tabs

## Applying a Style

`Properties.Style` (`TcxPCStyleID`, an Integer; default `cxPCDefaultStyle` = `0`) holds the style.
`SetStyleByStyleName(StyleName: TCaption)` and `SetStandardStyle(StandardStyle: TcxPCStandardStyle)`
set it for you. These lines are equivalent:

# [Delphi](#tab/tabid-delphi)
```delphi
cxTabControl1.Properties.Style := 2;
cxTabControl1.SetStandardStyle(tsButtons);
cxTabControl1.SetStyleByStyleName('Buttons');
```

# [C++](#tab/tabid-cpp)
```cpp
cxTabControl1->Properties->Style = 2;
cxTabControl1->SetStandardStyle(tsButtons);
cxTabControl1->SetStyleByStyleName("Buttons");
```

***

The root-level `Style` property (no `Properties.`) is a deprecated alias. `TcxPCStandardStyle` has only
`tsTabs`, `tsButtons`, `tsFlatButtons` — use `Properties.Style` or `SetStyleByStyleName` for the rest.

| `Properties.Style` | `SetStyleByStyleName` | `SetStandardStyle` | Look |
|---|---|---|---|
| `0` | `'Default'` | — | Depends on `LookAndFeel` (see below); Flat when nothing is assigned |
| `1` | `'Tabs'` | `tsTabs` | Classic notebook tabs (XP style when native style is in effect) |
| `2` | `'Buttons'` | `tsButtons` | Selected tab = pressed button; multi-select capable |
| `3` | `'FlatButtons'` | `tsFlatButtons` | Selected tab = pressed button, others flat; multi-select capable |
| `5` | `'ExtraFlat'` | — | Selected tab = notebook tab, others flat |
| `6` | `'UltraFlat'` | — | Selected tab = plain notebook tab, others flat |
| `7` | `'Flat'` | — | Slightly lowered notebook tabs |
| `8` | `'Office11'` | — | Office 2003 look |
| `9` | `'Slanted'` | — | Slanted tabs; selected tab's top edge highlighted |
| `10` | `'OneNote'` | — | OneNote 2003 look |
| `11` | `'Skin'` | — | Uses the separately installed **ExpressSkins Library** |

Value `4` is unused.

## Default Style, `LookAndFeel`, and XP

`LookAndFeel` (`TcxLookAndFeel`, unit `cxLookAndFeels`) affects tabs only when `Properties.Style` is
`0` (Default) — and native style also when it is `1` (Tabs):

- `LookAndFeel.AssignedValues` contains `lfvNativeStyle` and `NativeStyle = True` → **XP** style
  (Windows XP or later; otherwise Tabs). XP has no `Style` value of its own.
- `AssignedValues` contains `lfvKind` → `lfStandard` = Tabs, `lfUltraFlat` = UltraFlat,
  `lfOffice11` = Office11, `lfFlat` = Flat (not Flat Buttons).
- `AssignedValues = []` → `Properties.Style` alone decides.

- Skins (ExpressSkins Library installed): `LookAndFeel.NativeStyle := False` plus `LookAndFeel.SkinName`
  (`lfvSkinName` in `AssignedValues`) for this control, or the application skin. The app-wide skin and palette
  (Project Settings files, `TdxSkinController` for run-time switching) and other global look-and-feel topics:
  `devexpress-vcl-appearance` skill.

## Multi-Select Tabs (`TcxTabControl`)

End users can Ctrl+Click to select several tabs when `Properties.MultiSelect = True` **and** the Buttons
or FlatButtons style is applied (code can set `Selected` without `MultiSelect`). The first selected tab
is the **main tab**: `Properties.TabIndex` points to it, its `IsMainTab` is `True`, and its `Selected`
returns `False`. Set `TabIndex := -1` to deselect the main tab.

# [Delphi](#tab/tabid-delphi)
```delphi
with cxTabControl1 do
begin
  SetStandardStyle(tsButtons);
  Properties.MultiSelect := True;
  Properties.TabIndex := -1;             // deselect the main tab
  Properties.Tabs[0].Selected := True;   // select the first and third tabs
  Properties.Tabs[2].Selected := True;
end;
// Read: Properties.Tabs[i].Selected / Properties.Tabs[i].IsMainTab
```

# [C++](#tab/tabid-cpp)
```cpp
cxTabControl1->SetStandardStyle(tsButtons);
cxTabControl1->Properties->MultiSelect = true;
cxTabControl1->Properties->TabIndex = -1;             // deselect the main tab
cxTabControl1->Properties->Tabs->Tabs[0]->Selected = true;
cxTabControl1->Properties->Tabs->Tabs[2]->Selected = true;
// Read: Properties->Tabs->Tabs[i]->Selected / ->IsMainTab
```

***

## Troubleshooting

| Symptom | Solution |
|---|---|
| `tsOneNote`/`tsSlanted` undeclared | Only 3 `TcxPCStandardStyle` members exist — use `Properties.Style` or `SetStyleByStyleName` |
| Style ignored, tabs look XP/Office-like | `LookAndFeel` overrides style `0`/`1` — pick another style value or clear `LookAndFeel.AssignedValues` |
| Ctrl+Click selects only one tab | Needs `Properties.MultiSelect := True` and the Buttons/FlatButtons style |
| `Skin` style has no effect | Requires the ExpressSkins Library; assign a skin (`LookAndFeel.SkinName`, or the app-wide skin — `devexpress-vcl-appearance` skill) |
