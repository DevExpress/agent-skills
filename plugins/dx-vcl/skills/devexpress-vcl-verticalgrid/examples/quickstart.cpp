//---------------------------------------------------------------------------
// DevExpress ExpressVerticalGrid (VCL) - Quick Start (C++Builder)
//
// Demonstrates:
//   - An unbound TcxVerticalGrid populated entirely in code
//   - A category row with nested editor rows (tree-like row structure)
//   - Assigning a specific in-place editor (TcxSpinEditProperties) to a row
//   - Reading/writing a cell value in unbound mode via Properties->Value
//   - Exporting the grid to XLSX
//
// Required headers: cxStyles.hpp, cxGraphics.hpp, cxEdit.hpp, cxSpinEdit.hpp,
// cxControls.hpp, cxInplaceContainer.hpp, cxVGrid.hpp, cxExportVGLink.hpp,
// cxDataStorage.hpp.
//
// Declare a TcxVerticalGrid named "cxVerticalGrid1" in the form's .dfm, add
// OnCreate = FormCreate to the form's .dfm block (TForm1::FormCreate below),
// and declare in the form header (VerticalGridQuickStart.h):
//   private:
//     TcxCategoryRow *FGeneralCategory;
//     TcxEditorRow *FNameRow;
//     TcxEditorRow *FHPRow;
//     void BuildRows();
//   __published:
//     void __fastcall FormCreate(TObject *Sender);
//---------------------------------------------------------------------------
#include <vcl.h>
#pragma hdrstop

#include "VerticalGridQuickStart.h"
#include "cxStyles.hpp"
#include "cxGraphics.hpp"
#include "cxEdit.hpp"
#include "cxSpinEdit.hpp"
#include "cxControls.hpp"
#include "cxInplaceContainer.hpp"
#include "cxVGrid.hpp"
#include "cxExportVGLink.hpp"
#include "cxDataStorage.hpp"

#pragma package(smart_init)
#pragma link "cxVGrid"
#pragma link "cxSpinEdit"
#pragma link "cxExportVGLink"
#pragma resource "*.dfm"

//---------------------------------------------------------------------------
void TForm1::BuildRows()
{
  // Top-level category row groups the two editor rows below it
  FGeneralCategory = static_cast<TcxCategoryRow*>(cxVerticalGrid1->Add(__classid(TcxCategoryRow)));
  FGeneralCategory->Properties->Caption = "General";
  FGeneralCategory->Expanded = true;

  // Plain string row, added as a child of the category
  FNameRow = static_cast<TcxEditorRow*>(
    cxVerticalGrid1->AddChild(FGeneralCategory, __classid(TcxEditorRow)));
  FNameRow->Properties->Caption = "Name";
  FNameRow->Properties->DataBinding->ValueTypeClass = __classid(TcxStringValueType);
  FNameRow->Properties->Value = "Sample Car";

  // Numeric row with an explicit spin-edit in-place editor
  FHPRow = static_cast<TcxEditorRow*>(
    cxVerticalGrid1->AddChild(FGeneralCategory, __classid(TcxEditorRow)));
  FHPRow->Properties->Caption = "HP";
  FHPRow->Properties->DataBinding->ValueTypeClass = __classid(TcxIntegerValueType);
  FHPRow->Properties->EditPropertiesClass = __classid(TcxSpinEditProperties);
  static_cast<TcxSpinEditProperties*>(FHPRow->Properties->EditProperties)->MinValue = 0;
  static_cast<TcxSpinEditProperties*>(FHPRow->Properties->EditProperties)->MaxValue = 2000;
  FHPRow->Properties->Value = 310;
}
//---------------------------------------------------------------------------
void __fastcall TForm1::FormCreate(TObject *Sender)
{
  BuildRows();

  // Read/write a cell value directly (unbound mode)
  if (FHPRow->Properties->Value > 300)
    FNameRow->Properties->Value = String(FNameRow->Properties->Value) + " (High Performance)";

  // Export the populated grid to XLSX
  cxExportVGToXLSX("VerticalGridQuickStart.xlsx", cxVerticalGrid1);
}
//---------------------------------------------------------------------------
