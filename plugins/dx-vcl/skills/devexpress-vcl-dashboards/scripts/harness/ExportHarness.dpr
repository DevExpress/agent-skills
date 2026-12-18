program ExportHarness;

{ Headless verification harness for DevExpress VCL Dashboards in Delphi.
  Build-DelphiHarness.ps1 copies the project to a temporary folder, puts this file in place of the project's .dpr,
  fills in the project's units and CreateForm lines at the HARNESS markers, builds the copy with the project's own
  .dproj and runs it. The project itself is not changed.
  The harness creates the project's forms, waits until the message loop runs, executes RunChecks, writes result.txt
  (OK / FAIL / EXCEPTION ...) into the folder passed as the first parameter, and terminates.
  Without edits it exports to PDF every TdxDashboardControl owned by a form or data module and every TdxDashboard
  held in a field declared as TdxDashboard in a form or data module; Build-DelphiHarness.ps1 then writes the PDF
  text next to it (dashN.txt) when pdftotext is installed.
  To click buttons or set parameters first, edit RunChecks in a copy outside the project and pass the copy to
  Build-DelphiHarness.ps1 with -Harness. }

uses
  Vcl.Forms, Vcl.ExtCtrls, System.SysUtils, System.Classes, System.Rtti,
  dxDashboard, dxDashboard.Control{HARNESS:USES};

type
  TRunner = class
    Timer: TTimer;
    Log: TStringList;
    Done: TList;
    OutDir: string;
    Failed: Boolean;
    Count: Integer;
    procedure Tick(Sender: TObject);
    procedure AppException(Sender: TObject; E: Exception);
    procedure ExportDashboard(ADashboard: TdxDashboard; const ASource: string);
    procedure ExportAll;
    procedure RunChecks;
  end;

procedure TRunner.AppException(Sender: TObject; E: Exception);
begin
  // Never show a modal error dialog: it blocks the run and pops up on the user's desktop
  Failed := True;
  Log.Add('APP EXCEPTION ' + E.ClassName + ': ' + E.Message);
  Log.SaveToFile(OutDir + '\result.txt', TEncoding.UTF8);
end;

procedure TRunner.ExportDashboard(ADashboard: TdxDashboard; const ASource: string);
var
  AName: string;
begin
  if (ADashboard = nil) or (Done.IndexOf(ADashboard) >= 0) then
    Exit;
  Done.Add(ADashboard);
  if ADashboard.Layout.Count = 0 then
  begin
    Log.Add('skipped ' + ASource + ': empty layout');
    Exit;
  end;
  Inc(Count);
  AName := 'dash' + IntToStr(Count);
  try
    ADashboard.ExportToPDF(OutDir + '\' + AName + '.pdf');
    Log.Add('exported ' + AName + '.pdf from ' + ASource);
  except
    on E: Exception do
    begin
      Failed := True;
      Log.Add('EXPORT FAILED ' + ASource + ': ' + E.ClassName + ': ' + E.Message);
    end;
  end;
end;

procedure TRunner.ExportAll;
var
  AOwners: TList;
  AOwner: TComponent;
  AContext: TRttiContext;
  AField: TRttiField;
  AValue: TObject;
  I, J: Integer;
begin
  // Every form and data module, so a control created in code (TdxDashboardControl.Create(Self)) is found too
  AOwners := TList.Create;
  try
    for I := 0 to Screen.FormCount - 1 do
      AOwners.Add(Screen.Forms[I]);
    for I := 0 to Screen.DataModuleCount - 1 do
      AOwners.Add(Screen.DataModules[I]);
    for I := 0 to AOwners.Count - 1 do
    begin
      AOwner := TComponent(AOwners[I]);
      for J := 0 to AOwner.ComponentCount - 1 do
        if AOwner.Components[J] is TdxDashboardControl then
          ExportDashboard(TdxDashboardControl(AOwner.Components[J]).Dashboard, AOwner.Name + '.' + AOwner.Components[J].Name);
      // TdxDashboard is not a component: look for fields declared as TdxDashboard (only those are read)
      for AField in AContext.GetType(AOwner.ClassType).GetFields do
        if (AField.FieldType is TRttiInstanceType) and
          TRttiInstanceType(AField.FieldType).MetaclassType.InheritsFrom(TdxDashboard) then
        begin
          AValue := AField.GetValue(AOwner).AsObject;
          if AValue <> nil then
            ExportDashboard(TdxDashboard(AValue), AOwner.Name + '.' + AField.Name);
        end;
    end;
  finally
    AOwners.Free;
  end;
  if Count = 0 then
  begin
    Failed := True;
    Log.Add('no dashboard with a layout found: edit RunChecks');
  end;
end;

procedure TRunner.RunChecks;
begin
  // EDIT when the dashboard is prepared by a button or needs parameters, for example:
  //   MainForm.btnLoadClick(nil); Application.ProcessMessages;
  //   MainForm.dxDashboardControl1.Parameters['Country'].Value := 'France';
  //   MainForm.dxDashboardControl1.ExportToPDF(OutDir + '\france.pdf');
  ExportAll;
end;

procedure TRunner.Tick(Sender: TObject);
begin
  Timer.Enabled := False;
  try
    RunChecks;
    if Failed then
      Log.Add('FAIL')
    else
      Log.Add('OK');
  except
    on E: Exception do
      Log.Add('EXCEPTION ' + E.ClassName + ': ' + E.Message);
  end;
  Log.SaveToFile(OutDir + '\result.txt', TEncoding.UTF8);
  Application.Terminate;
end;

var
  R: TRunner;
begin
  Application.Initialize;
  R := TRunner.Create;
  R.Log := TStringList.Create;
  R.Done := TList.Create;
  R.OutDir := ExcludeTrailingPathDelimiter(ParamStr(1));
  if R.OutDir = '' then
    R.OutDir := ExtractFileDir(ParamStr(0));
  Application.OnException := R.AppException;
  try
    {HARNESS:CREATEFORM}
  except
    on E: Exception do
    begin
      // An exception in a constructor: the form was never created
      R.Log.Add('EXCEPTION creating the forms: ' + E.ClassName + ': ' + E.Message);
      R.Log.Add('FAIL');
      R.Log.SaveToFile(R.OutDir + '\result.txt', TEncoding.UTF8);
      Halt(1);
    end;
  end;
  R.Timer := TTimer.Create(nil);
  R.Timer.Interval := 500;
  R.Timer.OnTimer := R.Tick;
  Application.Run;
end.
