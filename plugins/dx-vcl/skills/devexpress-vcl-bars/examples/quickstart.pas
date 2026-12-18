unit BarsQuickStart;
// DevExpress ExpressBars (VCL) - Quick Start (Delphi)
// Builds a bar manager, a top-docked toolbar with a button, and a status bar entirely in code.
// Requires: DevExpress VCL (ExpressBars) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms,
  dxBar,        // TdxBarManager, TdxBar, TdxBarButton, TdxBarItemLink
  dxStatusBar;  // TdxStatusBar and panel styles

type
  TfrmBarsQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FBarManager: TdxBarManager;
    FStatusBar: TdxStatusBar;
    procedure HelloClick(Sender: TObject);
  end;

var
  frmBarsQuickStart: TfrmBarsQuickStart;

implementation

{$R *.dfm}

procedure TfrmBarsQuickStart.FormCreate(Sender: TObject);
var
  ABar: TdxBar;
  ALink: TdxBarItemLink;
  APanel: TdxStatusBarPanel;
begin
  // The manager creates dock controls on the owner form's edges automatically
  FBarManager := TdxBarManager.Create(Self);
  FBarManager.BeginUpdate;
  try
    ABar := FBarManager.AddToolBar;
    ABar.Caption := 'Standard';
    ABar.DockingStyle := dsTop;
    ALink := ABar.ItemLinks.AddButton;  // creates a TdxBarButton and its link
    ALink.Item.Caption := '&Hello';
    ALink.Item.OnClick := HelloClick;
    ALink.UserPaintStyle := psCaption;
    ABar.Visible := True;
  finally
    FBarManager.EndUpdate;
  end;

  FStatusBar := TdxStatusBar.Create(Self);
  FStatusBar.Parent := Self;
  APanel := FStatusBar.Panels.Add;
  APanel.PanelStyleClass := TdxStatusBarTextPanelStyle;
  APanel.Text := 'Ready';
  APanel.Fixed := False;
end;

procedure TfrmBarsQuickStart.HelloClick(Sender: TObject);
begin
  FStatusBar.Panels[0].Text := 'Hello clicked';
end;

end.
