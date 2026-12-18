// DevExpress ExpressBars (VCL) - Quick Start (C++Builder)
// Builds a bar manager, a top-docked toolbar with a button, and a status bar entirely in code.
// Requires: DevExpress VCL (ExpressBars) installed via the DevExpress VCL installer.
//
// Header (BarsQuickStart.h) should include "dxBar.hpp" and "dxStatusBar.hpp" and declare:
//   private:
//     TdxBarManager *FBarManager;
//     TdxStatusBar *FStatusBar;
//     void __fastcall HelloClick(TObject *Sender);
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "BarsQuickStart.h"
#include "dxBar.hpp"        // TdxBarManager, TdxBar, TdxBarButton, TdxBarItemLink
#include "dxStatusBar.hpp"  // TdxStatusBar and panel styles

#pragma package(smart_init)
#pragma link "dxBar"         // both controls are created only at runtime
#pragma link "dxStatusBar"
#pragma resource "*.dfm"

void __fastcall TfrmBarsQuickStart::FormCreate(TObject *Sender)
{
  // The manager creates dock controls on the owner form's edges automatically
  FBarManager = new TdxBarManager(this);
  FBarManager->BeginUpdate();
  try
  {
    TdxBar *ABar = FBarManager->AddToolBar();
    ABar->Caption = "Standard";
    ABar->DockingStyle = dsTop;
    TdxBarItemLink *ALink = ABar->ItemLinks->AddButton();  // creates a TdxBarButton and its link
    ALink->Item->Caption = "&Hello";
    ALink->Item->OnClick = HelloClick;
    ALink->UserPaintStyle = psCaption;
    ABar->Visible = true;
  }
  __finally
  {
    FBarManager->EndUpdate();
  }

  FStatusBar = new TdxStatusBar(this);
  FStatusBar->Parent = this;
  TdxStatusBarPanel *APanel = FStatusBar->Panels->Add();
  APanel->PanelStyleClass = __classid(TdxStatusBarTextPanelStyle);
  APanel->Text = "Ready";
  APanel->Fixed = false;
}

void __fastcall TfrmBarsQuickStart::HelloClick(TObject *Sender)
{
  FStatusBar->Panels->Items[0]->Text = "Hello clicked";
}
