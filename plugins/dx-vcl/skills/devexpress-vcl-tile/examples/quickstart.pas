unit TileQuickStart;
// DevExpress ExpressTileControl (VCL) - Quick Start (Delphi)
// Creates a TdxTileControl in code with one group and two clickable tiles.
// Requires: DevExpress VCL (ExpressTileControl) installed via the DevExpress VCL installer.

interface

uses
  Winapi.Windows, Winapi.ShellAPI, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  dxTileControl, dxCustomTileControl;

type
  TfrmTileQuickStart = class(TForm)
    procedure FormCreate(Sender: TObject);
  private
    FTileControl: TdxTileControl;
    procedure BuildTiles;
    procedure TileItemClick(Sender: TdxTileControlItem);
  end;

var
  frmTileQuickStart: TfrmTileQuickStart;

implementation

{$R *.dfm}

procedure TfrmTileQuickStart.FormCreate(Sender: TObject);
begin
  FTileControl := TdxTileControl.Create(Self);
  FTileControl.Parent := Self;
  FTileControl.Align := alClient;
  BuildTiles;
end;

procedure TfrmTileQuickStart.BuildTiles;
var
  AGroup: TdxTileControlGroup;
  AItem: TdxTileControlItem;
begin
  FTileControl.BeginUpdate;
  AGroup := FTileControl.Groups.Add;
  AItem := FTileControl.CreateItem(tcisRegular, AGroup);
  AItem.Text1.Value := 'Open DevExpress';
  AItem.OnClick := TileItemClick;
  AItem := FTileControl.CreateItem(tcisRegular, AGroup);
  AItem.Text1.Value := 'Open Documentation';
  AItem.Tag := 1; // distinguishes the documentation tile in the shared handler
  AItem.OnClick := TileItemClick;
  FTileControl.EndUpdate;
end;

procedure TfrmTileQuickStart.TileItemClick(Sender: TdxTileControlItem);
begin
  if Sender.Tag = 1 then
    ShellExecute(0, 'open', 'https://docs.devexpress.com', nil, nil, SW_SHOW)
  else
    ShellExecute(0, 'open', 'https://www.devexpress.com', nil, nil, SW_SHOW);
end;

end.
