# UI Adorners (TdxUIAdornerManager) — DevExpress ExpressEditors (VCL)

Badges and guides drawn over any control or control element. Galleries, sliders, range control →
[galleries-and-visual-utilities.md](galleries-and-visual-utilities.md); callout popup → [callout-and-hints.md](callout-and-hints.md).

## When You Need This

- `TdxUIAdornerManager` badges and guides

## TdxUIAdornerManager (unit `dxUIAdorners`)

Two layers: `Badges` (marks anchored to UI elements) and `Guides` (darkens the form except the selected
guide's target; `Guides.DeactivateKey` = Esc by default; `TdxGuide.OnGetCalloutPopupControl` supplies a callout).
Show/hide a layer with `Badges.Active` / `Guides.Active`.

# [Delphi](#tab/tabid-delphi)
```delphi
uses dxUIAdorners;
var ABadge: TdxBadge;
begin
  dxUIAdornerManager1.BeginUpdate;
  try
    ABadge := dxUIAdornerManager1.Badges.Add;
    ABadge.Text := 'New';
    ABadge.Background.Color := clLime;
    ABadge.TargetElementClass := TdxAdornerTargetElementControl;
    (ABadge.TargetElement as TdxAdornerTargetElementControl).Control := cxButton1;
    dxUIAdornerManager1.Badges.Active := True;
  finally
    dxUIAdornerManager1.EndUpdate;
  end;
end;
```
# [C++](#tab/tabid-cpp)
```cpp
#include "dxUIAdorners.hpp"
#pragma link "dxUIAdorners"
dxUIAdornerManager1->BeginUpdate();
try
{
  TdxBadge *ABadge = dxUIAdornerManager1->Badges->Add();
  ABadge->Text = "New";
  ABadge->Background->Color = clLime;
  ABadge->TargetElementClass = __classid(TdxAdornerTargetElementControl);
  dynamic_cast<TdxAdornerTargetElementControl*>(ABadge->TargetElement)->Control = cxButton1;
  dxUIAdornerManager1->Badges->Active = true;
}
__finally
{
  dxUIAdornerManager1->EndUpdate();
}
```
***

Badges and guides are usually declared in the `.dfm` as nested `TdxBadge` / `TdxGuide` objects of the manager
(each needs a form field). A target is either a control (`TargetElement.Control`) or a path to an element inside a
DevExpress container (`TargetElementClassName = 'TdxAdornerTargetElementPath'` + `TargetElement.Path`, built from
component names, for example `'<Grid>.<Level>.<View>.<Column>.Header'`) (verified):

```dfm
object dxUIAdornerManager1: TdxUIAdornerManager
  Badges.Active = True
  Guides.BorderColor = clYellow
  Images = cxImageList1
  OnAdornerClick = dxUIAdornerManager1AdornerClick
  OnGuideGetCalloutPopupControl = dxUIAdornerManager1GuideGetCalloutPopupControl
  Left = 304
  Top = 16
  object bdgEmail: TdxBadge
    TargetElement.Control = edEmail
    Size.Height = 15
    Size.Width = 15
    Text = '5'
  end
  object bdgError: TdxBadge
    TargetElement.Control = edName
    Visible = False
    Alignment.Horz = taLeftJustify
    Alignment.Vert = taVCenter
    Background.ImageIndex = 0
    Offset.X = -8
  end
  object gdName: TdxGuide
    TargetElement.Control = edName
  end
  object gdColumn: TdxGuide
    TargetElementClassName = 'TdxAdornerTargetElementPath'
    TargetElement.Path = 'cxGrid1.cxGrid1Level1.cxGrid1TableView1.cxGrid1TableView1Name.Header'
  end
end
```

| Member | Description |
|---|---|
| `TdxBadge.Text`, `Font`, `Size.Width`/`Height`, `Offset.X`/`Y`, `Alignment.Horz`/`Vert` | Badge content, size, and position relative to the target (`Alignment` = `TcxEditAlignment`: `taRightJustify`+`taTopJustify` is the top-right corner) |
| `TdxBadge.Background.Color` / `.Glyph` / `.ImageIndex` (with manager `Images`) | Badge fill: color (`clDefault` = skin color) or image, for example the stock icons `cxEditErrorIcon`/`cxEditWarningIcon`/`cxEditInfoIcon` (`Background.Glyph.Assign(cxEditWarningIcon)`) |
| `TdxBadge.Visible` / `OnClick` | Show or hide one badge (validation markers); per-badge click |
| `Guides.LayerColor` (`TdxAlphaColor`), `Guides.BorderColor`, `Guides.DeactivateKey` | Dimmed layer (`dxColorToAlphaColor(clBlack, 100)`), guide frame color, key that closes the guides |
| `TdxGuide.AllowCalloutPopup` (default `True`) | Show the callout for this guide |
| `OnAdornerClick(AManager: TdxUIAdornerManager; AAdorner: TdxCustomAdorner)` | Any badge/guide clicked (`AAdorner.Tag` identifies it) |
| `OnActiveChanged(AManager; AAdorners: TdxCustomAdorners)` | `Badges`/`Guides` layer switched on or off (Esc closes guides) |
| `OnGuideGetCalloutPopupControl(AManager; AGuide: TdxGuide; var AControl: TWinControl)` | Return the control shown in the guide's callout (C++: `TWinControl *&AControl`) |

Use a badge as a validation marker: set `Visible := Error` in the editor's `Properties.OnValidate` and show the
message in `OnAdornerClick`.

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.edNamePropertiesValidate(Sender: TObject; var DisplayValue: Variant;
  var ErrorText: TCaption; var Error: Boolean);
begin
  Error := VarToStr(DisplayValue) = '';
  ErrorText := 'Please enter a value';
  bdgError.Visible := Error;
end;

procedure TMyForm.dxUIAdornerManager1GuideGetCalloutPopupControl(AManager: TdxUIAdornerManager;
  AGuide: TdxGuide; var AControl: TWinControl);
begin
  FGuideLabel.Caption := 'Editor: ' + TdxAdornerTargetElementControl(AGuide.TargetElement).Control.Name;
  AControl := FGuideLabel;   // a TcxLabel created in code (no Parent), freed by the form
end;
```
# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::edNamePropertiesValidate(TObject *Sender, Variant &DisplayValue,
  TCaption &ErrorText, bool &Error)
{
  Error = VarToStr(DisplayValue) == "";
  ErrorText = "Please enter a value";
  bdgError->Visible = Error;
}

void __fastcall TMyForm::dxUIAdornerManager1GuideGetCalloutPopupControl(TdxUIAdornerManager *AManager,
  TdxGuide *AGuide, TWinControl *&AControl)
{
  FGuideLabel->Caption = "Editor: " +
    static_cast<TdxAdornerTargetElementControl*>(AGuide->TargetElement)->Control->Name;
  AControl = FGuideLabel;
}
```
***
