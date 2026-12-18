// DevExpress ExpressQuantumTreeList (VCL) - Quick Start (C++Builder)
// Creates an unbound TcxTreeList in code: two bands, three columns, a small
// node hierarchy, and a footer sum summary on the Budget column.
// Requires: DevExpress VCL (ExpressQuantumTreeList) installed via the DevExpress VCL installer.
//
// Header (TreeListQuickStart.h) should declare:
//   private:
//     TcxTreeList *FTreeList;
//     TcxTreeListColumn *FColBudget;
//     void __fastcall BuildTreeList();
//   __published:
//     void __fastcall FormCreate(TObject *Sender);

#include <vcl.h>
#pragma hdrstop

#include "TreeListQuickStart.h"
#include "cxCustomData.hpp"   // skSum
#include "cxDataStorage.hpp"
#include "cxTL.hpp"  // Declares TcxTreeList, TcxTreeListColumn, TcxTreeListNode, TcxTreeListBand

#pragma package(smart_init)
#pragma link "cxTL"
#pragma link "cxCustomData"
#pragma link "cxDataStorage"
#pragma resource "*.dfm"

void __fastcall TfrmTreeListQuickStart::FormCreate(TObject *Sender)
{
  FTreeList = new TcxTreeList(this);
  FTreeList->Parent = this;
  FTreeList->Align = alClient;
  BuildTreeList();
}

void __fastcall TfrmTreeListQuickStart::BuildTreeList()
{
  // Two bands: "Info" holds Department/Location, "Finance" holds Budget
  FTreeList->OptionsView->Bands = true;
  FTreeList->Bands->Add();
  FTreeList->Bands->Add();
  FTreeList->Bands->Items[0]->Caption->Text = "Info";
  FTreeList->Bands->Items[1]->Caption->Text = "Finance";

  TcxTreeListColumn *AColDepartment = FTreeList->CreateColumn(FTreeList->Bands->Items[0]);
  AColDepartment->Caption->Text = "Department";
  AColDepartment->DataBinding->ValueTypeClass = __classid(TcxStringValueType);

  TcxTreeListColumn *AColLocation = FTreeList->CreateColumn(FTreeList->Bands->Items[0]);
  AColLocation->Caption->Text = "Location";
  AColLocation->DataBinding->ValueTypeClass = __classid(TcxStringValueType);

  FColBudget = FTreeList->CreateColumn(FTreeList->Bands->Items[1]);
  FColBudget->Caption->Text = "Budget";
  FColBudget->DataBinding->ValueTypeClass = __classid(TcxCurrencyValueType);

  FTreeList->OptionsView->ColumnAutoWidth = true;

  // Populate a small hierarchy. Column order matches creation order above:
  // [Department, Location, Budget]
  TcxTreeListNode *ARoot = FTreeList->AddChild(NULL);
  Variant ARootValues[] = {"Corporate Headquarters", "Monterey", 1000000};
  ARoot->AssignValues(EXISTINGARRAY(ARootValues));

  TcxTreeListNode *AChild = FTreeList->AddChild(ARoot);
  Variant AChild1Values[] = {"Sales and Marketing", "San Francisco", 22000};
  AChild->AssignValues(EXISTINGARRAY(AChild1Values));

  AChild = FTreeList->AddChild(ARoot);
  Variant AChild2Values[] = {"Engineering", "Boston", 500000};
  AChild->AssignValues(EXISTINGARRAY(AChild2Values));

  ARoot->Expand(true);

  // Footer sum summary on Budget
  FTreeList->OptionsView->Footer = true;
  FColBudget->Options->Footer = true;
  TcxTreeListSummaryItem *ASummaryItem = FColBudget->Summary->FooterSummaryItems->Add();
  ASummaryItem->Kind = skSum;
  ASummaryItem->Format = "SUM = $,0.00;-$,0.00";
}
