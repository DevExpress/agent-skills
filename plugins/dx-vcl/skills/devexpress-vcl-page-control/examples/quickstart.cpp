// DevExpress ExpressPageControl (VCL) - Quick Start (C++Builder)
// Creates a TcxPageControl in code and adds three pages.
// Requires: DevExpress VCL (ExpressPageControl) installed via the DevExpress VCL installer.
//
// Header (PageControlQuickStart.h) should #include "cxPC.hpp" and declare:
//   private:
//     TcxPageControl *FPageControl;
//     void __fastcall AddPage(String ACaption);
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "PageControlQuickStart.h"
#include "cxPC.hpp"   // TcxPageControl, TcxTabControl, TcxTabSheet

#pragma package(smart_init)
#pragma link "cxPC"
#pragma resource "*.dfm"

void __fastcall TfrmPageControlQuickStart::FormCreate(TObject *Sender)
{
  FPageControl = new TcxPageControl(this);
  FPageControl->Parent = this;
  FPageControl->Align = alClient;
  AddPage("First Page");
  AddPage("Second Page");
  AddPage("Third Page");
  FPageControl->ActivePageIndex = 0; // Select the first page
}

void __fastcall TfrmPageControlQuickStart::AddPage(String ACaption)
{
  TcxTabSheet *NewPage = new TcxTabSheet(FPageControl->Owner);
  NewPage->PageControl = FPageControl;
  NewPage->Caption = ACaption;
}
