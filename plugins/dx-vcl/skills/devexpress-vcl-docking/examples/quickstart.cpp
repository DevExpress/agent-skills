// DevExpress ExpressDockingLibrary (VCL) - Quick Start (C++Builder)
// Creates a dock site and two dock panels in code and docks them.
// Requires: DevExpress VCL (ExpressDockingLibrary) installed via the DevExpress VCL installer.
//
// Header (DockingQuickStart.h) should declare:
//   private:
//     TdxDockSite *FSite;
//     TdxDockPanel *FLeftPanel;
//     TdxDockPanel *FBottomPanel;
//     void __fastcall BuildDockLayout();
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "DockingQuickStart.h"
#include "dxDockControl.hpp"
#include "dxDockPanel.hpp"

#pragma package(smart_init)
#pragma link "dxDockControl"
#pragma link "dxDockPanel"
#pragma resource "*.dfm"

void __fastcall TfrmDockingQuickStart::FormCreate(TObject *Sender)
{
  FSite = new TdxDockSite(this);
  FSite->Name = "dxDockSite1";   // unique Names: saved layouts match dock controls by Name
  FSite->Parent = this;
  FSite->Align = alClient;
  BuildDockLayout();
}

void __fastcall TfrmDockingQuickStart::BuildDockLayout()
{
  FLeftPanel = new TdxDockPanel(this);
  FLeftPanel->Name = "pnlExplorer";
  FLeftPanel->Caption = "Explorer";
  FLeftPanel->DockTo(FSite, dtLeft, 0);

  FBottomPanel = new TdxDockPanel(this);
  FBottomPanel->Name = "pnlOutput";
  FBottomPanel->Caption = "Output";
  FBottomPanel->DockTo(FSite, dtBottom, 0);
}
