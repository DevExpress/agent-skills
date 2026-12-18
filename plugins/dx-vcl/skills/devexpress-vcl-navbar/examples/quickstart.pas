unit NavBarQuickStart;
// DevExpress ExpressNavBar (VCL) - Quick Start (Delphi)
// Creates a TdxNavBar in code with two items linked into a group and applies a view.
// Requires: DevExpress VCL (ExpressNavBar) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  dxNavBar, dxNavBarCollns, dxNavBarViewsFact;   // TdxNavBar, TdxNavBarGroup, TdxNavBarItem, dxNavBarViewsFactory

type
  TfrmNavBarQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FNavBar: TdxNavBar;
    procedure BuildNavBar;
  end;

var
  frmNavBarQuickStart: TfrmNavBarQuickStart;

implementation

{$R *.dfm}

procedure TfrmNavBarQuickStart.FormCreate(Sender: TObject);
begin
  FNavBar := TdxNavBar.Create(Self);
  FNavBar.Parent := Self;
  FNavBar.Align := alLeft;
  FNavBar.Width := 200;
  BuildNavBar;
end;

procedure TfrmNavBarQuickStart.BuildNavBar;
begin
  with FNavBar do
  begin
    // Items
    with Items.Add do
      Caption := 'Inbox';
    with Items.Add do
      Caption := 'Outbox';
    // Group + links
    with Groups.Add do
    begin
      Caption := 'Local';
      CreateLink(Items[0]);
      CreateLink(Items[1]);
    end;
    // Apply a view
    View := dxNavBarViewsFactory.GetIDFromName('AdvExplorerBarView');
  end;
end;

end.
