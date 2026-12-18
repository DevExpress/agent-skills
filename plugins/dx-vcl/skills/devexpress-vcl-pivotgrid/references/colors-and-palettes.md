# Colors in Light and Dark Palettes — DevExpress ExpressPivotGrid (VCL)

All types are in unit `cxCustomPivotGrid` unless noted. Styles are `TcxStyle` objects from a `TcxStyleRepository`
(`.dfm` rules: [design-time-dfm.md](design-time-dfm.md#styles-in-the-dfm-verified)).
Style events and the style table: [appearance-and-editors.md](appearance-and-editors.md). App-wide skins and
palettes: the `devexpress-vcl-appearance` skill.

## When You Need This

- Style colors that stay readable in dark palettes and follow a run-time skin change

## Derive style colors from the skin

A `TcxStyle` with a fixed `Color` and no `TextColor` (a pale yellow grand total, a light green "maximum") is
unreadable in a dark palette: its text color comes from the skin, which is light there. Derive style colors from
the active skin and palette instead — `RootLookAndFeel.Painter.DefaultContentColor`/`DefaultContentTextColor` and
the palette's named colors (`Success`, `Danger`, `Warning`, …) via `TdxSkinColorDataHelper.GetDisplayColor`; the
APIs, the units, and the skin-change listener are in the `devexpress-vcl-appearance` skill
(if installed). A highlight that reads well in both light and dark
palettes is a tint of the content color: mix the palette color into `DefaultContentColor` (25–35 %) and use
`DefaultContentTextColor` as `TextColor`.

Two rules when the colors follow a run-time skin or palette change:

- **Call `PivotGrid.LayoutChanged` after recoloring the styles** (public method): it recalculates every cell with
  the new style colors at once. The skin change has already repainted the grid by the time your handler runs.
- **Stop listening before the form is destroyed.** Free the listener (a `TcxLookAndFeel` created in code) in
  `FormDestroy` and ignore notifications while `csDestroying in ComponentState`: during form destruction the skin
  objects are already gone, and reading palette colors raises an access violation (in
  `dxCoreGraphics.TdxColorData.IsEqual`).

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.SkinChanged(Sender: TcxLookAndFeel; AChangedValues: TcxLookAndFeelValues);
begin
  if csDestroying in ComponentState then
    Exit;
  stGrandTotal.Color := MixColors(RootLookAndFeel.Painter.DefaultContentColor, AWarningColor, 0.25); // your helper
  stGrandTotal.TextColor := RootLookAndFeel.Painter.DefaultContentTextColor;
  cxPivotGrid1.LayoutChanged; // every cell picks up the new style colors
end;

procedure TMyForm.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FSkinWatcher); // no notifications while the skin objects are destroyed
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here (C++Builder toolchain unavailable) - translated from the Delphi sample.
void __fastcall TMyForm::SkinChanged(TcxLookAndFeel *Sender, TcxLookAndFeelValues AChangedValues)
{
  if (ComponentState.Contains(csDestroying))
    return;
  stGrandTotal->Color = MixColors(RootLookAndFeel()->Painter->DefaultContentColor(), AWarningColor, 0.25); // your helper
  stGrandTotal->TextColor = RootLookAndFeel()->Painter->DefaultContentTextColor();
  cxPivotGrid1->LayoutChanged(); // every cell picks up the new style colors
}

void __fastcall TMyForm::FormDestroy(TObject *Sender)
{
  delete FSkinWatcher; // no notifications while the skin objects are destroyed
  FSkinWatcher = nullptr;
}
```

***

**Rule colors in selected cells.** Selected cells (and the focused one) use `Styles.Selected`/`Inactive`, text
color included, so the selection looks the same everywhere. To show a rule color (red/green sign) in the selection
as well, recolor the text in `OnCustomDrawCell` with `ADone = False` — on a light selection background only, so the
colored text stays readable on a dark selection:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.cxPivotGrid1CustomDrawCell(Sender: TcxCustomPivotGrid; ACanvas: TcxCanvas;
  AViewInfo: TcxPivotGridDataCellViewInfo; var ADone: Boolean);
begin
  if (AViewInfo.DataField = pgfVariation) and AViewInfo.Selected and VarIsNumeric(AViewInfo.Value) and
    IsLightColor(ACanvas.Brush.Color) then // your helper: perceived brightness of ColorToRGB(...) > 160 of 255
    if AViewInfo.Value < 0 then
      ACanvas.Font.Color := stRed.TextColor
    else
      ACanvas.Font.Color := stBlue.TextColor;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
// Not compiled here (C++Builder toolchain unavailable) - translated from the Delphi sample.
void __fastcall TMyForm::cxPivotGrid1CustomDrawCell(TcxCustomPivotGrid *Sender, TcxCanvas *ACanvas,
  TcxPivotGridDataCellViewInfo *AViewInfo, bool &ADone)
{
  if (AViewInfo->DataField == pgfVariation && AViewInfo->Selected && VarIsNumeric(AViewInfo->Value) &&
      IsLightColor(ACanvas->Brush->Color)) // your helper: perceived brightness of ColorToRGB(...) > 160 of 255
    ACanvas->Font->Color = (double(AViewInfo->Value) < 0) ? stRed->TextColor : stBlue->TextColor;
}
```

***

**Per-field max/min highlighting** — a field's own `Styles` (`TcxPivotGridFieldStyles`): `MaximumValue`/`MinimumValue`
(over all cells), `ColumnMaximumValue`/`ColumnMinimumValue` (per column), `RowMaximumValue`/`RowMinimumValue` (per row),
plus `Content`, `Total`, `ColumnHeader`, `RowHeader`. In code, index them as `Field.Styles.Values[gs_MaximumValue]`
(`gs_ColumnMaximumValue` … `gs_RowMinimumValue` constants, unit `cxCustomPivotGrid`):

```dfm
    object pgfAmount: TcxPivotGridField
      ...
      Styles.MaximumValue = stMax
      Styles.MinimumValue = stMin
    end
```
