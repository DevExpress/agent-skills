# UI Automation — ExpressLayoutControl

Exposes the layout control, its groups, and its items to UI Automation clients (screen readers, accessibility
checkers, UI test frameworks).

| Member | Unit | Description |
|---|---|---|
| `dxUIAutomationEnabled` | `dxUIAClasses` | Global `Boolean` variable, default `False`. UI Automation support of DevExpress controls works only when it is `True` (Windows 8 or later) |
| `Automation` (`TdxAutomationElementSettings`) | `dxUIAClasses` | `AutomationId`, `Name`, `Description` (`string`); `NamedBy`, `DescribedBy` (`TControl`); `IsContentElement`, `IsControlElement` (`TdxDefaultBoolean`); `OnInitializeProperties`, `OnCalculateProperty` |

`Automation` is published on `TdxLayoutControl`, `TdxLayoutGroup`, `TdxLayoutItem`, `TdxLayoutLabeledItem`,
`TdxLayoutCheckBoxItem`, and `TdxLayoutRadioButtonItem` — so `.dfm` lines such as
`Automation.AutomationId = 'liEmail'` belong only in those blocks. Separator, splitter, empty space, and image
items do not publish it.

## When You Need This

- UI Automation (`dxUIAutomationEnabled`, `AutomationId`, `NamedBy`/`DescribedBy`)

## Enable UI Automation

Set the flag in the project source before any form is created:

# [Delphi](#tab/tabid-delphi)
```delphi
program MyApp;

uses
  Vcl.Forms,
  dxUIAClasses,  // dxUIAutomationEnabled
  Main in 'Main.pas' {frmMain};

begin
  dxUIAutomationEnabled := True;
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
```

# [C++](#tab/tabid-cpp)
```cpp
#include <vcl.h>
#include "dxUIAClasses.hpp"
#pragma hdrstop
#pragma link "dxUIAClasses"
USEFORM("Main.cpp", frmMain);

int WINAPI _tWinMain(HINSTANCE, HINSTANCE, LPTSTR, int)
{
  dxUIAutomationEnabled = true;
  Application->Initialize();
  Application->CreateForm(__classid(TfrmMain), &frmMain);
  Application->Run();
  return 0;
}
```

***

## Identify and Name Elements

An element's automation name comes from its caption unless `Automation.Name` is set. Set `AutomationId` for UI
tests (reuse the element's unique `Name`), and set `Name` whenever the caption is hidden or not descriptive.

# [Delphi](#tab/tabid-delphi)
```delphi
dxLayoutControl1.Automation.AutomationId := 'lcOrder';
dxLayoutControl1.Automation.Name := 'Order form';
lgShipping.Automation.AutomationId := 'lgShipping';
liEmail.Automation.AutomationId := 'liEmail';
liEmail.Automation.Name := 'Customer e-mail address';  // Overrides the caption-based name
liEmail.Automation.Description := 'Used for order confirmations';
liSave.CaptionOptions.Visible := False;
liSave.Automation.Name := 'Save';                      // A hidden caption gives screen readers nothing
liDiscount.Automation.NamedBy := lblDiscountCaption;   // Name follows that control's Caption/Text
liDiscount.Automation.DescribedBy := lblDiscountHelp;
```

# [C++](#tab/tabid-cpp)
```cpp
dxLayoutControl1->Automation->AutomationId = "lcOrder";
dxLayoutControl1->Automation->Name = "Order form";
lgShipping->Automation->AutomationId = "lgShipping";
liEmail->Automation->AutomationId = "liEmail";
liEmail->Automation->Name = "Customer e-mail address";
liEmail->Automation->Description = "Used for order confirmations";
liSave->CaptionOptions->Visible = false;
liSave->Automation->Name = "Save";
liDiscount->Automation->NamedBy = lblDiscountCaption;
liDiscount->Automation->DescribedBy = lblDiscountHelp;
```

***

## Change Properties at Run Time

`OnInitializeProperties` (`procedure(ASender: TObject; AProperties: TdxAutomationProperties) of object`) sets
values when the element's automation properties are initialized. `OnCalculateProperty` (`procedure(ASender:
TObject; AProperty: TdxAutomationProperty; AProperties: TdxAutomationProperties) of object`) fires per
calculated property.

# [Delphi](#tab/tabid-delphi)
```delphi
uses
  dxUIAClasses;  // TdxAutomationProperties

procedure TfrmMain.liTotalInitializeProperties(ASender: TObject; AProperties: TdxAutomationProperties);
begin
  AProperties.Name.Value := 'Order total: ' + edtTotal.Text;
end;

// FormCreate
liTotal.Automation.OnInitializeProperties := liTotalInitializeProperties;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TfrmMain::liTotalInitializeProperties(TObject *ASender, TdxAutomationProperties *AProperties)
{
  AProperties->Name->Value = "Order total: " + edtTotal->Text;
}

// FormCreate
liTotal->Automation->OnInitializeProperties = liTotalInitializeProperties;
```

***

## Troubleshooting

- **No DevExpress elements in the UI Automation tree**: `dxUIAutomationEnabled` is `False`, or the OS is older
  than Windows 8.
- **A screen reader announces an empty name**: the caption is hidden — set `Automation.Name` or `NamedBy`.
- **`Property Automation does not exist` when the form loads**: an `Automation.*` line in a separator,
  splitter, empty space, or image item block.
