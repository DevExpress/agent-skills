unit DockingQuickStart;
// DevExpress ExpressDockingLibrary (VCL) - Quick Start (Delphi)
// Creates a dock site and two dock panels in code and docks them.
// Requires: DevExpress VCL (ExpressDockingLibrary) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  dxDockControl, dxDockPanel;

type
  TfrmDockingQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FSite: TdxDockSite;
    FLeftPanel, FBottomPanel: TdxDockPanel;
    procedure BuildDockLayout;
  end;

var
  frmDockingQuickStart: TfrmDockingQuickStart;

implementation

{$R *.dfm}

procedure TfrmDockingQuickStart.FormCreate(Sender: TObject);
begin
  FSite := TdxDockSite.Create(Self);
  FSite.Name := 'dxDockSite1';   // unique Names: saved layouts match dock controls by Name
  FSite.Parent := Self;
  FSite.Align := alClient;
  BuildDockLayout;
end;

procedure TfrmDockingQuickStart.BuildDockLayout;
begin
  FLeftPanel := TdxDockPanel.Create(Self);
  FLeftPanel.Name := 'pnlExplorer';
  FLeftPanel.Caption := 'Explorer';
  FLeftPanel.DockTo(FSite, dtLeft, 0);

  FBottomPanel := TdxDockPanel.Create(Self);
  FBottomPanel.Name := 'pnlOutput';
  FBottomPanel.Caption := 'Output';
  FBottomPanel.DockTo(FSite, dtBottom, 0);
end;

end.
