unit untEntregaListagem;
{ Tela principal: filtros, grade de entregas e ações. }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Grids, Vcl.DBGrids, Data.DB, untEnum;

type
  TfrmEntregaListagem = class(TForm)
    pnlFiltro: TPanel;
    lblCliente: TLabel;
    edtCliente: TEdit;
    lblSituacao: TLabel;
    cbSituacao: TComboBox;
    chkAtrasadas: TCheckBox;
    btnFiltrar: TButton;
    btnLimpar: TButton;
    grdListagem: TDBGrid;
    pnlBotoes: TPanel;
    btnNovo: TButton;
    btnModificar: TButton;
    btnApagar: TButton;
    btnAvancarStatus: TButton;
    btnImportar: TButton;
    btnFechar: TButton;
    dstGenerico: TDataSource;
    dlgAbrir: TOpenDialog;
    procedure FormShow(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnModificarClick(Sender: TObject);
    procedure btnApagarClick(Sender: TObject);
    procedure btnAvancarStatusClick(Sender: TObject);
    procedure btnImportarClick(Sender: TObject);
    procedure btnFecharClick(Sender: TObject);
  private
    procedure AbrirCadastro(estadoCadastro: TEstadoDoCadastro);
    procedure RefreshQuery;
    function TemSelecionada: Boolean;
  end;

var
  frmEntregaListagem: TfrmEntregaListagem;

implementation

{$R *.dfm}

uses
  untDataModuloTreino, untEntregaCadastro, untFuncoes;

procedure TfrmEntregaListagem.FormShow(Sender: TObject);
begin
  btnLimparClick(Sender);   //abre sem filtro
end;

//reabre a consulta mantendo os filtros (params) atuais
procedure TfrmEntregaListagem.RefreshQuery;
begin
  dtmTreino.cdsEntregaListagem.Close;
  dtmTreino.cdsEntregaListagem.Open;
end;

function TfrmEntregaListagem.TemSelecionada: Boolean;
begin
  Result := not dtmTreino.cdsEntregaListagem.IsEmpty;
  if not Result then
    ShowMessage('Nenhuma entrega selecionada.');
end;

{ ---------- Filtros ---------- }

procedure TfrmEntregaListagem.btnFiltrarClick(Sender: TObject);
var
  sSituacao: string;
begin
  if cbSituacao.ItemIndex > 0 then   //item 0 = (todas)
    sSituacao := cbSituacao.Text
  else
    sSituacao := '';

  try
    with dtmTreino.cdsEntregaListagem do
    begin
      Close;
      Params.ParamByName('CLIENTE').AsString    := Trim(edtCliente.Text);
      Params.ParamByName('SITUACAO').AsString   := sSituacao;
      Params.ParamByName('ATRASADAS').AsInteger := Ord(chkAtrasadas.Checked);
      Open;
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao pesquisar: ' + E.Message);
  end;
end;

procedure TfrmEntregaListagem.btnLimparClick(Sender: TObject);
begin
  edtCliente.Clear;
  cbSituacao.ItemIndex := 0;
  chkAtrasadas.Checked := False;
  btnFiltrarClick(Sender);
end;

{ ---------- Cadastro ---------- }

procedure TfrmEntregaListagem.AbrirCadastro(estadoCadastro: TEstadoDoCadastro);
begin
  try
    frmEntregaCadastro := TfrmEntregaCadastro.Create(Self);
    frmEntregaCadastro.EstadoDoCadastro := estadoCadastro;
    if estadoCadastro = ecNovo then
      frmEntregaCadastro.ValorPrimaryKey := 0
    else
      frmEntregaCadastro.ValorPrimaryKey := dtmTreino.cdsEntregaListagemEntregaId.AsInteger;
    frmEntregaCadastro.ShowModal;
  finally
    frmEntregaCadastro.Release;
    RefreshQuery;
  end;
end;

procedure TfrmEntregaListagem.btnNovoClick(Sender: TObject);
begin
  AbrirCadastro(ecNovo);
end;

procedure TfrmEntregaListagem.btnModificarClick(Sender: TObject);
begin
  if TemSelecionada then
    AbrirCadastro(ecModificar);
end;

procedure TfrmEntregaListagem.btnApagarClick(Sender: TObject);
begin
  if TemSelecionada then
    AbrirCadastro(ecApagar);
end;

{ ---------- Ações extras ---------- }

procedure TfrmEntregaListagem.btnAvancarStatusClick(Sender: TObject);
var
  sCodigo, sProxima: string;
begin
  if not TemSelecionada then
    Exit;

  sCodigo  := dtmTreino.cdsEntregaListagemCodigoRastreio.AsString;
  sProxima := ProximaSituacao(dtmTreino.cdsEntregaListagemSituacao.AsString);
  if sProxima = '' then
  begin
    ShowMessage('A entrega ' + sCodigo + ' já foi entregue: o status não muda mais.');
    Exit;
  end;

  try
    dtmTreino.AvancarStatus(sCodigo, sProxima);
  except
    on E: Exception do
      MessageDlg('Erro ao avançar o status: ' + E.Message, mtError, [mbOK], 0);
  end;
  RefreshQuery;
end;

procedure TfrmEntregaListagem.btnImportarClick(Sender: TObject);
var
  iQtd: Integer;
begin
  if not dlgAbrir.Execute then
    Exit;

  Screen.Cursor := crHourGlass;
  try
    try
      iQtd := dtmTreino.ImportarCSV(dlgAbrir.FileName);
      ShowMessage(Format('%d entrega(s) importada(s).', [iQtd]));
    except
      on E: Exception do
        MessageDlg('Erro na importação (nada foi gravado): ' + E.Message, mtError, [mbOK], 0);
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  RefreshQuery;
end;

procedure TfrmEntregaListagem.btnFecharClick(Sender: TObject);
begin
  Close;
end;

end.
