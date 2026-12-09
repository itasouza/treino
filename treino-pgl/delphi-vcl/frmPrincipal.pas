unit frmPrincipal;
{ Tela principal: filtros, grade de entregas e ações. }

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Grids, Vcl.DBGrids, Data.DB;

type
  TFormPrincipal = class(TForm)
    pnlTopo: TPanel;
    btnIncluir: TButton;
    btnAlterarPeso: TButton;
    btnExcluir: TButton;
    btnAvancarStatus: TButton;
    btnImportar: TButton;
    pnlFiltro: TPanel;
    lblCliente: TLabel;
    edtCliente: TEdit;
    lblSituacao: TLabel;
    cbSituacao: TComboBox;
    chkAtrasadas: TCheckBox;
    btnFiltrar: TButton;
    btnLimpar: TButton;
    grdEntregas: TDBGrid;
    dlgAbrir: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure btnIncluirClick(Sender: TObject);
    procedure btnAlterarPesoClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnAvancarStatusClick(Sender: TObject);
    procedure btnImportarClick(Sender: TObject);
    procedure btnFiltrarClick(Sender: TObject);
    procedure btnLimparClick(Sender: TObject);
  private
    function CodigoSelecionado: string;
  end;

var
  FormPrincipal: TFormPrincipal;

implementation

{$R *.dfm}

uses
  dmConexao, frmEntrega, uEntregaDAO, uImportacaoCSV, uStatusEntrega;

procedure TFormPrincipal.FormCreate(Sender: TObject);
var
  S: TSituacao;
begin
  grdEntregas.DataSource := DM.dsEntregas;

  // Combo de situação montado a partir da própria regra (sem texto repetido)
  cbSituacao.Items.Clear;
  cbSituacao.Items.Add('(todas)');
  for S := Low(TSituacao) to High(TSituacao) do
    cbSituacao.Items.Add(NOMES_SITUACAO[S]);
  cbSituacao.ItemIndex := 0;
end;

function TFormPrincipal.CodigoSelecionado: string;
begin
  if DM.qryEntregas.IsEmpty then
    raise Exception.Create('Nenhuma entrega selecionada.');
  Result := DM.qryEntregas.FieldByName('CodigoRastreio').AsString;
end;

{ ---------- Filtros ---------- }

procedure TFormPrincipal.btnFiltrarClick(Sender: TObject);
var
  Situacao: string;
begin
  if cbSituacao.ItemIndex > 0 then
    Situacao := cbSituacao.Text
  else
    Situacao := '';
  DM.FiltrarEntregas(Trim(edtCliente.Text), Situacao, chkAtrasadas.Checked);
end;

procedure TFormPrincipal.btnLimparClick(Sender: TObject);
begin
  edtCliente.Clear;
  cbSituacao.ItemIndex := 0;
  chkAtrasadas.Checked := False;
  DM.FiltrarEntregas('', '', False);
end;

{ ---------- Ações ---------- }

procedure TFormPrincipal.btnIncluirClick(Sender: TObject);
var
  F: TFormEntrega;
begin
  F := TFormEntrega.Create(nil);
  try
    if F.ShowModal = mrOk then
      DM.AtualizarEntregas;
  finally
    F.Free;
  end;
end;

procedure TFormPrincipal.btnAlterarPesoClick(Sender: TObject);
var
  Codigo, Texto: string;
  Peso: Double;
  DAO: TEntregaDAO;
begin
  Codigo := CodigoSelecionado;
  Texto := DM.qryEntregas.FieldByName('PesoKg').AsString;
  if not InputQuery('Alterar peso', 'Novo peso (kg) de ' + Codigo + ':', Texto) then
    Exit;
  if not TryStrToFloat(Texto, Peso) or (Peso <= 0) then
    raise Exception.Create('Peso inválido.');

  DAO := TEntregaDAO.Create(DM.Conexao);
  try
    DAO.AtualizarPeso(Codigo, Peso);
  finally
    DAO.Free;
  end;
  DM.AtualizarEntregas;
end;

procedure TFormPrincipal.btnExcluirClick(Sender: TObject);
var
  Codigo: string;
  DAO: TEntregaDAO;
begin
  Codigo := CodigoSelecionado;
  if MessageDlg('Excluir a entrega ' + Codigo + ' e todo o rastreio dela?',
                mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  DAO := TEntregaDAO.Create(DM.Conexao);
  try
    DAO.Excluir(Codigo);
  finally
    DAO.Free;
  end;
  DM.AtualizarEntregas;
end;

{ Avança para a próxima situação respeitando a regra de uStatusEntrega }
procedure TFormPrincipal.btnAvancarStatusClick(Sender: TObject);
var
  Codigo: string;
  Atual, Proxima: TSituacao;
  DAO: TEntregaDAO;
begin
  Codigo := CodigoSelecionado;

  // Entrega sem nenhum evento (ex.: veio da importação): o primeiro é POSTADO
  if DM.qryEntregas.FieldByName('Situacao').IsNull then
    Proxima := sitPostado
  else
  begin
    Atual := TextoParaSituacao(DM.qryEntregas.FieldByName('Situacao').AsString);
    if not ProximaSituacao(Atual, Proxima) then
    begin
      ShowMessage('A entrega ' + Codigo + ' já foi entregue: o status não muda mais.');
      Exit;
    end;
  end;

  DAO := TEntregaDAO.Create(DM.Conexao);
  try
    DAO.RegistrarEvento(Codigo, NOMES_SITUACAO[Proxima], '');
  finally
    DAO.Free;
  end;
  DM.AtualizarEntregas;
end;

procedure TFormPrincipal.btnImportarClick(Sender: TObject);
var
  Qtd: Integer;
begin
  if not dlgAbrir.Execute then
    Exit;
  Screen.Cursor := crHourGlass;
  try
    Qtd := ImportarEntregasCSV(DM.Conexao, dlgAbrir.FileName);
  finally
    Screen.Cursor := crDefault;
  end;
  DM.AtualizarEntregas;
  ShowMessage(Format('%d entrega(s) importada(s).', [Qtd]));
end;

end.
