#include <vcl.h>
#pragma hdrstop

#include "ApplySkinAndPalette.h"  // declares class TMyForm : public TdxForm (dxSkinController1, FormCreate)
#include "dxForms.hpp"
#include "dxSkinsForm.hpp"
#include "cxLookAndFeels.hpp"
#include "dxSkinWXI.hpp"  // Registers the 'WXI'/'WXICompact' painters; skip both lines if <Project>.dxSettings lists it
#pragma link "dxSkinWXI"   // links the unit so its initialization runs (no component references it)

#pragma package(smart_init)
#pragma resource "*.dfm"

void __fastcall TMyForm::FormCreate(TObject *Sender)  // .dfm, form object: OnCreate = FormCreate
{
  dxSkinController1->BeginUpdate();
  try
  {
    dxSkinController1->UseSkins = true;
    dxSkinController1->NativeStyle = false;
    dxSkinController1->SkinName = "WXICompact";
    dxSkinController1->SkinPaletteName = "Sharpness";
  }
  __finally
  {
    dxSkinController1->EndUpdate();
  }
}
