// Form unit for the verified Ribbon-with-icons .dfm in references/design-time-dfm.md.
// All icons live in the .dfm (written by scripts/icons-to-dfm.ps1); this unit only declares the fields.

// ---- Main.h ----
#ifndef MainH
#define MainH

#include <System.Classes.hpp>
#include <Vcl.Controls.hpp>
#include <Vcl.Forms.hpp>
#include <Vcl.Menus.hpp>
#include <Vcl.ActnList.hpp>
#include <System.Actions.hpp>
#include <System.ImageList.hpp>
#include <Vcl.ImgList.hpp>
#include "cxClasses.hpp"
#include "cxGraphics.hpp"
#include "cxImageList.hpp"
#include "cxControls.hpp"
#include "cxLookAndFeels.hpp"
#include "cxLookAndFeelPainters.hpp"
#include "cxButtons.hpp"
#include "dxGDIPlusClasses.hpp"
#include "dxBar.hpp"
#include "dxRibbon.hpp"
#include "dxRibbonForm.hpp"

class TfrmMain : public TdxRibbonForm
{
__published:
  TdxRibbon *dxRibbon1;
  TdxRibbonTab *dxRibbon1Tab1;
  TcxButton *btnFind;
  TcxButton *btnRefresh;
  TActionList *ActionList1;
  TAction *actFind;
  TdxBarManager *dxBarManager1;
  TdxBar *barFile;
  TdxBar *barClipboard;
  TdxBar *barQAT;
  TdxBarLargeButton *btnNew;
  TdxBarLargeButton *btnOpen;
  TdxBarLargeButton *btnSave;
  TdxBarButton *btnCut;
  TdxBarButton *btnUndo;
  TdxBarLargeButton *btnFindAction;
  TcxImageList *ilIcons;  // 0 New, 1 Open, 2 Save, 3 Cut, 4 Undo, 5 Find
  void __fastcall FormCreate(TObject *Sender);
  void __fastcall actFindExecute(TObject *Sender);
public:
  __fastcall TfrmMain(TComponent *Owner);
};

extern PACKAGE TfrmMain *frmMain;

#endif

// ---- Main.cpp ----
#include <vcl.h>
#pragma hdrstop

#include "Main.h"
#pragma package(smart_init)
#pragma link "cxClasses"
#pragma link "cxGraphics"
#pragma link "cxImageList"
#pragma link "cxControls"
#pragma link "cxLookAndFeels"
#pragma link "cxLookAndFeelPainters"
#pragma link "cxButtons"
#pragma link "dxGDIPlusClasses"
#pragma link "dxBar"
#pragma link "dxRibbon"
#pragma link "dxRibbonForm"
#pragma resource "*.dfm"

TfrmMain *frmMain;

__fastcall TfrmMain::TfrmMain(TComponent *Owner) : TdxRibbonForm(Owner)
{
}

void __fastcall TfrmMain::FormCreate(TObject *Sender)
{
  DisableAero = true;
}

void __fastcall TfrmMain::actFindExecute(TObject *Sender)
{
  Caption = "Find clicked";
}
