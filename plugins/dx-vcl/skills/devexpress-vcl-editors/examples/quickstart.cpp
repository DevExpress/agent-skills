// DevExpress ExpressEditors (VCL) - Quick Start (C++Builder)
// Creates a TcxImageComboBox in code and populates it with four items.
// Requires: DevExpress VCL (ExpressEditors) installed via the DevExpress VCL installer.
//
// Header (EditorsQuickStart.h) should declare:
//   private:
//     TcxImageList *FImageList;
//     TcxImageComboBox *FImageCombo;
//     void __fastcall BuildImageCombo();
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "EditorsQuickStart.h"
#include "cxGraphics.hpp"        // Declares TcxImageList
#include "cxImageComboBox.hpp"  // Declares TcxImageComboBox, TcxImageComboBoxItem, TcxImageComboBoxProperties

#pragma package(smart_init)
#pragma link "cxGraphics"
#pragma link "cxImageComboBox"
#pragma resource "*.dfm"

void __fastcall TfrmEditorsQuickStart::FormCreate(TObject *Sender)
{
  // Add 4 glyphs before running, in code via Add/AddImage/LoadFromFile.
  FImageList = new TcxImageList(this);
  FImageList->Width = 16;
  FImageList->Height = 16;

  FImageCombo = new TcxImageComboBox(this);
  FImageCombo->Parent = this;
  FImageCombo->Left = 16;
  FImageCombo->Top = 16;
  FImageCombo->Width = 200;
  BuildImageCombo();
}

void __fastcall TfrmEditorsQuickStart::BuildImageCombo()
{
  TcxImageComboBoxItem *AItem;
  TcxImageComboBoxProperties *AProperties;
  AProperties = FImageCombo->Properties;
  AProperties->BeginUpdate();
  try
  {
    AProperties->Images = FImageList;  // Without this, items show text but no glyph even
                                        // though ImageIndex is set below
    AItem = AProperties->Items->Add();
    AItem->ImageIndex = 0; AItem->Description = "Dr";  AItem->Value = 0;
    AItem = AProperties->Items->Add();
    AItem->ImageIndex = 1; AItem->Description = "Mr";  AItem->Value = 1;
    AItem = AProperties->Items->Add();
    AItem->ImageIndex = 2; AItem->Description = "Ms";  AItem->Value = 2;
    AItem = AProperties->Items->Add();
    AItem->ImageIndex = 3; AItem->Description = "Mrs"; AItem->Value = 3;
  }
  __finally
  {
    AProperties->EndUpdate();
  }
  FImageCombo->EditValue = 0; // Select the first item
}
