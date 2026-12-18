// DevExpress ExpressNavBar (VCL) - Quick Start (C++Builder)
// Creates a TdxNavBar in code with two items linked into a group and applies a view.
// Requires: DevExpress VCL (ExpressNavBar) installed via the DevExpress VCL installer.
//
// Header (NavBarQuickStart.h) should declare:
//   private:
//     TdxNavBar *FNavBar;
//     void __fastcall BuildNavBar();
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "NavBarQuickStart.h"
#include "dxNavBar.hpp"        // TdxNavBar
#include "dxNavBarCollns.hpp"  // TdxNavBarGroup, TdxNavBarItem
#include "dxNavBarViewsFact.hpp" // dxNavBarViewsFactory

#pragma package(smart_init)
#pragma link "dxNavBar"
#pragma link "dxNavBarCollns"
#pragma resource "*.dfm"

void __fastcall TfrmNavBarQuickStart::FormCreate(TObject *Sender)
{
  FNavBar = new TdxNavBar(this);
  FNavBar->Parent = this;
  FNavBar->Align = alLeft;
  FNavBar->Width = 200;
  BuildNavBar();
}

void __fastcall TfrmNavBarQuickStart::BuildNavBar()
{
  // Items
  FNavBar->Items->Add()->Caption = "Inbox";
  FNavBar->Items->Add()->Caption = "Outbox";
  // Group + links
  TdxNavBarGroup *ALocal = FNavBar->Groups->Add();
  ALocal->Caption = "Local";
  ALocal->CreateLink(FNavBar->Items->Items[0]);
  ALocal->CreateLink(FNavBar->Items->Items[1]);
  // Apply a view
  FNavBar->View = dxNavBarViewsFactory()->GetIDFromName("AdvExplorerBarView");
}
