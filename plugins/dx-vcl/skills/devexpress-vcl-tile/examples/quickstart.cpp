// DevExpress ExpressTileControl (VCL) - Quick Start (C++Builder)
// Creates a TdxTileControl in code with one group and two clickable tiles.
// Requires: DevExpress VCL (ExpressTileControl) installed via the DevExpress VCL installer.
//
// Header (TileQuickStart.h) should declare:
//   private:
//     TdxTileControl *FTileControl;
//     void __fastcall BuildTiles();
//     void __fastcall TileItemClick(TdxTileControlItem *Sender);
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "TileQuickStart.h"
#include "dxTileControl.hpp"
#include "dxCustomTileControl.hpp"
#include "shellapi.h"

#pragma package(smart_init)
#pragma link "dxTileControl"
#pragma link "dxCustomTileControl"
#pragma resource "*.dfm"

void __fastcall TfrmTileQuickStart::FormCreate(TObject *Sender)
{
  FTileControl = new TdxTileControl(this);
  FTileControl->Parent = this;
  FTileControl->Align = alClient;
  BuildTiles();
}

void __fastcall TfrmTileQuickStart::BuildTiles()
{
  TdxTileControlGroup *AGroup;
  TdxTileControlItem *AItem;
  FTileControl->BeginUpdate();
  AGroup = FTileControl->Groups->Add();
  AItem = FTileControl->CreateItem(tcisRegular, AGroup);
  AItem->Text1->Value = "Open DevExpress";
  AItem->OnClick = TileItemClick;
  AItem = FTileControl->CreateItem(tcisRegular, AGroup);
  AItem->Text1->Value = "Open Documentation";
  AItem->Tag = 1; // distinguishes the documentation tile in the shared handler
  AItem->OnClick = TileItemClick;
  FTileControl->EndUpdate();
}

void __fastcall TfrmTileQuickStart::TileItemClick(TdxTileControlItem *Sender)
{
  if (Sender->Tag == 1)
    ShellExecute(0, L"open", L"https://docs.devexpress.com", NULL, NULL, SW_SHOW);
  else
    ShellExecute(0, L"open", L"https://www.devexpress.com", NULL, NULL, SW_SHOW);
}
