// DevExpress ExpressLayoutControl (VCL) - Quick Start (C++Builder)
// Builds a captioned "Order" layout in code with three editors, a separator,
// and an empty-space spacer.
// Requires: DevExpress VCL (ExpressLayoutControl + ExpressEditors) installed via the DevExpress VCL installer.
//
// Header (LayoutQuickStart.h) should declare:
//   private:
//     TdxLayoutControl *FLayoutControl;
//     void __fastcall BuildLayout();
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "LayoutQuickStart.h"
#include "dxLayoutControl.hpp"
#include "dxLayoutContainer.hpp"
#include "cxCalendar.hpp"
#include "cxCurrencyEdit.hpp"
#include "cxSpinEdit.hpp"
#include "System.DateUtils.hpp"

#pragma package(smart_init)
#pragma link "dxLayoutControl"
#pragma link "dxLayoutContainer"
#pragma link "cxCalendar"
#pragma link "cxCurrencyEdit"
#pragma link "cxSpinEdit"
#pragma resource "*.dfm"

void __fastcall TfrmLayoutQuickStart::FormCreate(TObject *Sender)
{
  AutoSize = true;  // The form adopts the layout's size
  FLayoutControl = new TdxLayoutControl(this);
  FLayoutControl->Parent = this;
  BuildLayout();
}

void __fastcall TfrmLayoutQuickStart::BuildLayout()
{
  TdxLayoutGroup *ALayoutGroup;
  TdxLayoutItem *ALayoutItem;
  TcxDateEdit *ACalendar;
  TcxCurrencyEdit *ACurrencyEdit;
  TcxSpinEdit *ASpinEdit;

  FLayoutControl->BeginUpdate();
  try
  {
    FLayoutControl->AutoSize = true;
    ALayoutGroup = FLayoutControl->Items->CreateGroup();
    ALayoutGroup->CaptionOptions->Text = "Order";

    ACalendar = new TcxDateEdit(this);
    ACalendar->Properties->Kind = ckDate;
    ACalendar->EditValue = Today();
    ALayoutItem = ALayoutGroup->CreateItemForControl(ACalendar);
    ALayoutItem->CaptionOptions->Text = "Purchase Date: ";

    ACurrencyEdit = new TcxCurrencyEdit(this);
    ACurrencyEdit->Value = 0;
    ALayoutItem = ALayoutGroup->CreateItemForControl(ACurrencyEdit);
    ALayoutItem->CaptionOptions->Text = "Price: ";

    ASpinEdit = new TcxSpinEdit(this);
    ALayoutItem = ALayoutGroup->CreateItemForControl(ASpinEdit);
    ALayoutItem->CaptionOptions->Text = "Quantity: ";

    ALayoutGroup->CreateItem(__classid(TdxLayoutSeparatorItem));
    dynamic_cast<TdxLayoutEmptySpaceItem*>(
      ALayoutGroup->CreateItem(__classid(TdxLayoutEmptySpaceItem)))->Height = 20;

    ACurrencyEdit = new TcxCurrencyEdit(this);
    ACurrencyEdit->Properties->ReadOnly = true;
    ACurrencyEdit->Value = 0;
    ALayoutItem = ALayoutGroup->CreateItemForControl(ACurrencyEdit);
    ALayoutItem->CaptionOptions->Text = "Payment Amount: ";
  }
  __finally
  {
    FLayoutControl->EndUpdate();
  }
}
