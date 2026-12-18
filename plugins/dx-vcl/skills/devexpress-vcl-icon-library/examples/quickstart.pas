unit Main;

// Form unit for the verified Ribbon-with-icons .dfm in references/design-time-dfm.md.
// All icons live in the .dfm (written by scripts/icons-to-dfm.ps1); this unit only declares the fields.

interface

uses
  System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.Menus, Vcl.ActnList, System.Actions,
  System.ImageList, Vcl.ImgList,
  cxClasses, cxGraphics, cxImageList, cxControls, cxLookAndFeels, cxLookAndFeelPainters, cxButtons,
  dxGDIPlusClasses, dxBar, dxRibbon, dxRibbonForm;

type
  TfrmMain = class(TdxRibbonForm)
    dxRibbon1: TdxRibbon;
    dxRibbon1Tab1: TdxRibbonTab;
    btnFind: TcxButton;
    btnRefresh: TcxButton;
    ActionList1: TActionList;
    actFind: TAction;
    dxBarManager1: TdxBarManager;
    barFile: TdxBar;
    barClipboard: TdxBar;
    barQAT: TdxBar;
    btnNew: TdxBarLargeButton;
    btnOpen: TdxBarLargeButton;
    btnSave: TdxBarLargeButton;
    btnCut: TdxBarButton;
    btnUndo: TdxBarButton;
    btnFindAction: TdxBarLargeButton;
    ilIcons: TcxImageList;  // 0 New, 1 Open, 2 Save, 3 Cut, 4 Undo, 5 Find
    procedure FormCreate(Sender: TObject);
    procedure actFindExecute(Sender: TObject);
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  DisableAero := True;
end;

procedure TfrmMain.actFindExecute(Sender: TObject);
begin
  Caption := 'Find clicked';
end;

end.
