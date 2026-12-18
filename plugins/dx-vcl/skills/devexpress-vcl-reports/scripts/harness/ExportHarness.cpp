// Headless verification harness for DevExpress VCL Reports in C++Builder.
// Build-CppHarness.ps1 copies the project to a temporary folder, puts this file in place of the project's main .cpp,
// fills in the project's USEFORM and CreateForm lines at the HARNESS markers, builds the copy with the project's own
// .cbproj and runs it. The project itself is not changed.
// The harness creates the project's forms, waits until the message loop runs, executes RunChecks, writes result.txt
// (OK / FAIL / EXCEPTION ...) into the folder passed as the first argument, and terminates.
// Without edits it exports every TdxReport and TdxReportControl owned by a form or data module. To click buttons or
// set parameters first, edit RunChecks in a copy outside the project and pass the copy to Build-CppHarness.ps1 with
// -Harness; to call members of a form, #include its header.
#include <vcl.h>
#pragma hdrstop
#include <tchar.h>
#include "dxReport.hpp"
#include "dxReport.Control.hpp"
#pragma link "dxReport"
// HARNESS:USEFORM

class TRunner : public TObject
{
public:
  TTimer *Timer;
  TStringList *Log;
  String OutDir;
  bool Failed;
  int Count;
  void __fastcall Tick(TObject *Sender);
  void __fastcall AppException(TObject *Sender, Exception *E);
  template <class T> void ExportReport(T *AReport, const String &ASource);
  void ExportAll();
  void RunChecks();
};

void __fastcall TRunner::AppException(TObject *Sender, Exception *E)
{
  // Never show a modal error dialog: it blocks the run and pops up on the user's desktop
  Failed = true;
  Log->Add("APP EXCEPTION " + E->ClassName() + ": " + E->Message);
  Log->SaveToFile(OutDir + "\\result.txt", TEncoding::UTF8);
}

// T = TdxReport or TdxReportControl (its ExportTo* methods pass through to its internal report)
template <class T> void TRunner::ExportReport(T *AReport, const String &ASource)
{
  String AName = "report" + IntToStr(++Count);
  try
  {
    AReport->ExportToHTML(OutDir + "\\" + AName + ".html");
    AReport->ExportToText(OutDir + "\\" + AName + ".txt");
    Log->Add("exported " + AName + ".html, " + AName + ".txt from " + ASource);
  }
  catch (Exception &E)
  {
    Failed = true;
    Log->Add("EXPORT FAILED " + ASource + ": " + E.ClassName() + ": " + E.Message);
  }
}

void TRunner::ExportAll()
{
  // Every form and data module, so a report created in code (new TdxReport(this)) is found too
  TList *AOwners = new TList();
  for (int I = 0; I < Screen->FormCount; I++)
    AOwners->Add(Screen->Forms[I]);
  for (int I = 0; I < Screen->DataModuleCount; I++)
    AOwners->Add(Screen->DataModules[I]);
  for (int I = 0; I < AOwners->Count; I++)
  {
    TComponent *AOwner = static_cast<TComponent *>(AOwners->Items[I]);
    for (int J = 0; J < AOwner->ComponentCount; J++)
    {
      TComponent *C = AOwner->Components[J];
      String ASource = AOwner->Name + "." + C->Name;
      if (TdxReport *AReport = dynamic_cast<TdxReport *>(C))
        ExportReport(AReport, ASource);
      else if (TdxReportControl *AControl = dynamic_cast<TdxReportControl *>(C))
        ExportReport(AControl, ASource);
    }
  }
  delete AOwners;
  if (Count == 0)
  {
    Failed = true;
    Log->Add("no TdxReport or TdxReportControl found: edit RunChecks");
  }
}

void TRunner::RunChecks()
{
  // EDIT when the report is prepared by a button or needs parameters, for example:
  //   #include "uMain.h" at the top, then here:
  //   MainForm->btnReportClick(NULL); Application->ProcessMessages();
  //   MainForm->dxReport1->Parameters->ParamByName[L"OrderID"]->Value = 11001;
  ExportAll();
}

void __fastcall TRunner::Tick(TObject *Sender)
{
  Timer->Enabled = false;
  try
  {
    RunChecks();
    Log->Add(Failed ? "FAIL" : "OK");
  }
  catch (Exception &E)
  {
    Log->Add("EXCEPTION " + E.ClassName() + ": " + E.Message);
  }
  Log->SaveToFile(OutDir + "\\result.txt", TEncoding::UTF8);
  Application->Terminate();
}

int WINAPI _tWinMain(HINSTANCE, HINSTANCE, LPTSTR, int)
{
  Application->Initialize();
  TRunner *R = new TRunner();
  R->Log = new TStringList();
  R->Failed = false;
  R->Count = 0;
  R->OutDir = ParamCount() > 0 ? ExcludeTrailingPathDelimiter(ParamStr(1)) : ExtractFileDir(ParamStr(0));
  Application->OnException = R->AppException;
  try
  {
    // HARNESS:CREATEFORM
  }
  catch (Exception &E)
  {
    // An exception in a constructor or FormCreate: the form was never created
    R->Log->Add("EXCEPTION creating the forms: " + E.ClassName() + ": " + E.Message);
    R->Log->Add("FAIL");
    R->Log->SaveToFile(R->OutDir + "\\result.txt", TEncoding::UTF8);
    return 1;
  }
  R->Timer = new TTimer(NULL);
  R->Timer->Interval = 500;
  R->Timer->OnTimer = R->Tick;
  Application->Run();
  return 0;
}
