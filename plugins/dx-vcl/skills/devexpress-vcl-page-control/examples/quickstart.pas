unit PageControlQuickStart;
// DevExpress ExpressPageControl (VCL) - Quick Start (Delphi)
// Creates a TcxPageControl in code and adds three pages.
// Requires: DevExpress VCL (ExpressPageControl) installed via the DevExpress VCL installer.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  cxPC;   // TcxPageControl, TcxTabControl, TcxTabSheet

type
  TfrmPageControlQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FPageControl: TcxPageControl;
    procedure AddPage(const ACaption: string);
  end;

var
  frmPageControlQuickStart: TfrmPageControlQuickStart;

implementation

{$R *.dfm}

procedure TfrmPageControlQuickStart.FormCreate(Sender: TObject);
begin
  FPageControl := TcxPageControl.Create(Self);
  FPageControl.Parent := Self;
  FPageControl.Align := alClient;
  AddPage('First Page');
  AddPage('Second Page');
  AddPage('Third Page');
  FPageControl.ActivePageIndex := 0; // Select the first page
end;

procedure TfrmPageControlQuickStart.AddPage(const ACaption: string);
var
  NewPage: TcxTabSheet;
begin
  NewPage := TcxTabSheet.Create(FPageControl.Owner);
  NewPage.PageControl := FPageControl;
  NewPage.Caption := ACaption;
end;

end.
