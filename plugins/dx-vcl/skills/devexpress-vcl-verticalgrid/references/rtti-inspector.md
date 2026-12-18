# RTTI Inspector — DevExpress ExpressVerticalGrid (VCL)

`TcxRTTIInspector` is a runtime counterpart of the RAD Studio Object Inspector: users browse and edit
the published properties of the component assigned to `InspectedObject`.

## When You Need This

- `TcxRTTIInspector.InspectedObject`, property filtering, custom `TcxPropertyEditor`

## Key Classes and Units

| Class/Type | Unit | Purpose |
|---|---|---|
| `TcxRTTIInspector` | `cxOI` | Ready-to-use runtime Object Inspector (`TcxCustomRTTIInspector` → `TcxUnboundVerticalGrid`) |
| `TcxCustomRTTIInspector` | `cxOI` | Base class; declares `InspectedObject` and inspector-wide events |
| `TcxPropertyEditor` | `cxOI` | Base class for a property editor; override to customize how a property type is edited |
| `cxRegisterPropertyEditor` | `cxOI` | Associates a property editor class with a property type and owning class |
| `cxRegisterEditPropertiesClass` | `cxOI` | Associates a property editor class with an in-place editor properties class |

## Basic Usage

### Bind the inspector to a component

# [Delphi](#tab/tabid-delphi)
```delphi
uses cxOI;

procedure TMyForm.FormCreate(Sender: TObject);
begin
  RTTIInspector.InspectedObject := DBVerticalGrid;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
#include "cxOI.hpp"

void __fastcall TMyForm::FormCreate(TObject *Sender)
{
  RTTIInspector->InspectedObject = DBVerticalGrid;
}
```

***

**In the `.dfm`** `InspectedObject` (a published `TPersistent` property) references any component on the
form by name — no code needed; the inspector is a vertical grid, so its `OptionsView.*`/`Styles.*`/
`LookAndFeel.*` lines and the `Version = 1` line apply too (verified):

```dfm
  object cxRTTIInspector1: TcxRTTIInspector
    Left = 0
    Top = 0
    Width = 300
    Height = 400
    Align = alLeft
    InspectedObject = cxButton1
    OptionsView.RowHeaderWidth = 120
    TabOrder = 0
    OnFilterProperty = cxRTTIInspector1FilterProperty
    OnPropertyChanged = cxRTTIInspector1PropertyChanged
    Version = 1
  end
```

Declare `cxRTTIInspector1: TcxRTTIInspector;` and the handlers in the form class and add `cxOI` (plus
`cxVGrid`, `cxInplaceContainer`, `cxEdit`) to `uses`. A component on a data module: `InspectedObject = dmMain.DockingManager1`.

At runtime, the user can browse and edit the published properties of whatever object is currently
assigned to `InspectedObject` (pick it by name: `InspectedObject := FindComponent(cbObject.Text)`). A common pattern is rebinding it in response to a selection change, for
example, focusing a different row:

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TRTTIInspectorForm.DBVerticalGridClick(Sender: TObject);
begin
  RTTIInspector.InspectedObject := DBVerticalGrid.FocusedRow;
end;
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TRTTIInspectorForm::DBVerticalGridClick(TObject *Sender)
{
  RTTIInspector->InspectedObject = DBVerticalGrid->FocusedRow;
}
```

***

## Common Scenarios

### Implement a custom property editor

The built-in property editors (`TcxPropertyEditor` descendants) handle most standard property types.
For a specialized editing experience, for example a combo box that lists image indexes instead of raw
integers, derive from a `TcxPropertyEditor` descendant and register it.

# [Delphi](#tab/tabid-delphi)
```delphi
unit ImageIndexPropertyEditor;

interface

uses cxOI, cxEdit, Vcl.ImgList, cxImageComboBox, Vcl.Controls;

type
  TcxImageIndexProperty = class(TcxIntegerProperty)
  public
    procedure AdjustInnerEditProperties(AProperties: TcxCustomEditProperties); override;
    function GetImages: TCustomImageList; virtual;
    procedure SetValue(const Value: string); override;
  end;

implementation

uses System.SysUtils, cxVGrid;

resourcestring
  sNoImage = 'no image';

procedure TcxImageIndexProperty.AdjustInnerEditProperties(AProperties: TcxCustomEditProperties);
var
  I: Integer;
  AComboBoxItem: TcxImageComboBoxItem;
  AImageComboBoxProperties: TcxImageComboBoxProperties;
  AImages: TCustomImageList;
begin
  AImageComboBoxProperties := AProperties as TcxImageComboBoxProperties;
  AImages := GetImages;
  if AImages <> nil then
  begin
    AImageComboBoxProperties.Images := AImages;
    AImageComboBoxProperties.Items.Clear;
    for I := 0 to AImages.Count - 1 do
    begin
      AComboBoxItem := AImageComboBoxProperties.Items.Add as TcxImageComboBoxItem;
      AComboBoxItem.ImageIndex := I;
      AComboBoxItem.Value := I;
      AComboBoxItem.Description := IntToStr(I);
    end;
  end;
  AComboBoxItem := AImageComboBoxProperties.Items.Add as TcxImageComboBoxItem;
  AComboBoxItem.ImageIndex := -1;
  AComboBoxItem.Value := Integer(-1);
  AComboBoxItem.Description := sNoImage;
end;

procedure TcxImageIndexProperty.SetValue(const Value: string);
begin
  if Value = sNoImage then
    SetOrdValue(-1)
  else
    inherited SetValue(Value);
end;

function TcxImageIndexProperty.GetImages: TCustomImageList;
begin
  Result := nil;
  if GetComponent(0) is TcxCaptionRowProperties then
    Result := TcxCaptionRowProperties(GetComponent(0)).Row.VerticalGrid.Images;
end;

initialization
  cxRegisterPropertyEditor(TypeInfo(TImageIndex), TcxCaptionRowProperties, 'ImageIndex', TcxImageIndexProperty);
  cxRegisterEditPropertiesClass(TcxImageIndexProperty, TcxImageComboBoxProperties);
end.
```

# [C++](#tab/tabid-cpp)
```cpp
// ImageIndexPropertyEditor.h
#include <System.TypInfo.hpp>
#include "cxOI.hpp"
#include "cxEdit.hpp"
#include "cxImageComboBox.hpp"

class TcxImageIndexProperty : public TcxIntegerProperty
{
public:
  __fastcall TcxImageIndexProperty(TComponent *AOwner, TcxCustomRTTIInspector *AInspector, int APropCount)
    : TcxIntegerProperty(AOwner, AInspector, APropCount) {}
  virtual void __fastcall AdjustInnerEditProperties(TcxCustomEditProperties *AProperties);
  virtual TCustomImageList* __fastcall GetImages();
  virtual void __fastcall SetValue(const String Value);
};

// ImageIndexPropertyEditor.cpp
void __fastcall TcxImageIndexProperty::AdjustInnerEditProperties(TcxCustomEditProperties *AProperties)
{
  TcxImageComboBoxProperties *AImageComboBoxProperties =
    static_cast<TcxImageComboBoxProperties*>(AProperties);
  TCustomImageList *AImages = GetImages();
  TcxImageComboBoxItem *AComboBoxItem;
  if (AImages != NULL)
  {
    AImageComboBoxProperties->Images = AImages;
    AImageComboBoxProperties->Items->Clear();
    for (int i = 0; i < AImages->Count; i++)
    {
      AComboBoxItem = AImageComboBoxProperties->Items->Add();
      AComboBoxItem->ImageIndex = i;
      AComboBoxItem->Value = i;
      AComboBoxItem->Description = IntToStr(i);
    }
  }
  AComboBoxItem = AImageComboBoxProperties->Items->Add();
  AComboBoxItem->ImageIndex = -1;
  AComboBoxItem->Value = -1;
  AComboBoxItem->Description = "no image";
}

void __fastcall TcxImageIndexProperty::SetValue(const String Value)
{
  if (Value == "no image")
    SetOrdValue(-1);
  else
    TcxIntegerProperty::SetValue(Value);
}

TCustomImageList* __fastcall TcxImageIndexProperty::GetImages()
{
  if (GetComponent(0)->InheritsFrom(__classid(TcxCaptionRowProperties)))
    return static_cast<TcxCaptionRowProperties*>(GetComponent(0))->Row->VerticalGrid->Images;
  return NULL;
}

// In a unit initialization function or the project source:
cxRegisterPropertyEditor(*GetPropInfo(__classid(TcxCaptionRowProperties), "ImageIndex")->PropType, __classid(TcxCaptionRowProperties),
  "ImageIndex", __classid(TcxImageIndexProperty));
cxRegisterEditPropertiesClass(__classid(TcxImageIndexProperty), __classid(TcxImageComboBoxProperties));
```

***

`AdjustInnerEditProperties` customizes the in-place editor used while the property is being edited;
`SetValue` interprets the text typed or selected by the user; `GetImages` (a virtual method defined on
this specific editor, not inherited) supplies the image list to populate from — override it in a
descendant to point at a different image list. Registration associates the editor with the property
type/owning class (`cxRegisterPropertyEditor`) and with the in-place editor properties class it uses
internally (`cxRegisterEditPropertiesClass`).

## Configuration Options

| Member | Description |
|---|---|
| `TcxCustomRTTIInspector.InspectedObject` | The component whose published properties are shown/edited |
| `TcxCustomRTTIInspector.OptionsView` | `ShowReadOnlyProperties`, `Sorted` |
| `TcxCustomRTTIInspector.OnFilterProperty` | `(Sender: TObject; const PropertyName: string; var Accept: Boolean)` — set `Accept := False` to hide a property |
| `TcxCustomRTTIInspector.OnFilterPropertyEx` | `(Sender: TObject; const FullPropertyName: string; var Accept: Boolean)` — called only for properties `OnFilterProperty` accepted |
| `TcxCustomRTTIInspector.OnPropertyChanged` | `TNotifyEvent`; fires after the **user** edits a value (not for changes made in code) |
| `TcxCustomRTTIInspector.RefreshInspectedProperties` | Refreshes the displayed values from `InspectedObject` |

Each shown property is a `TcxPropertyRow` — a `TcxEditorRow` descendant (`cxVGrid`), so
`RowByCaption('Caption')` + `TcxEditorRow(ARow).Properties.Value` reads the displayed value. Show only
selected properties (the filter applies to every object later assigned to `InspectedObject`):

# [Delphi](#tab/tabid-delphi)
```delphi
procedure TMyForm.RTTIInspectorFilterProperty(Sender: TObject; const PropertyName: string;
  var Accept: Boolean);
begin
  Accept := SameText(PropertyName, 'Caption') or SameText(PropertyName, 'Width');
end;
// FormCreate: RTTIInspector.OnFilterProperty := RTTIInspectorFilterProperty;  (before InspectedObject)
```

# [C++](#tab/tabid-cpp)
```cpp
void __fastcall TMyForm::RTTIInspectorFilterProperty(TObject *Sender, const UnicodeString PropertyName,
  bool &Accept)
{
  Accept = SameText(PropertyName, "Caption") || SameText(PropertyName, "Width");
}
// FormCreate: RTTIInspector->OnFilterProperty = RTTIInspectorFilterProperty;  (before InspectedObject)
```

***

## Troubleshooting

- **The inspector shows nothing**: `InspectedObject` was never assigned, or was assigned `nil`.
- **A custom property editor is never used**: confirm both `cxRegisterPropertyEditor` (property type + owning class) and `cxRegisterEditPropertiesClass` (editor + properties class) were called, typically in the unit's `initialization` section.
- **Edited values do not reflect in the inspected object**: verify `SetValue`/`SetOrdValue` in the custom editor actually writes back through the base class, and call `RefreshInspectedProperties` after changing `InspectedObject` externally.
