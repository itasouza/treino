unit untEntregaCadastro;
{ Cadastro de entrega. Abre conforme o EstadoDoCadastro vindo da listagem:
  ecNovo (inclui), ecModificar (só o peso) ou ecApagar (exclui). }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  System.JSON, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.DBCtrls, Vcl.Mask, Data.DB, REST.Types, REST.Client,
  Data.Bind.Components, Data.Bind.ObjectScope, untEnum;

type
  TfrmEntregaCadastro = class(TForm)
    pnlPrincipal: TPanel;
    lblPedido: TLabel;
    dbcbPedido: TDBLookupComboBox;
    lblCodigo: TLabel;
    dbeCodigo: TDBEdit;
    lblCEP: TLabel;
    dbeCEP: TDBEdit;
    btnBuscarCEP: TButton;
    lblEndereco: TLabel;
    lblUF: TLabel;
    dbeUF: TDBEdit;
    lblPeso: TLabel;
    dbePeso: TDBEdit;
    rgFrete: TRadioGroup;
    btnCalcular: TButton;
    lblFrete: TLabel;
    dbeFrete: TDBEdit;
    lblPrazo: TLabel;
    pnlPrincipalBottom: TPanel;
    btnGravar: TButton;
    btnCancelar: TButton;
    btnApagar: TButton;
    dstGenerico: TDataSource;
    dstPedidoAberto: TDataSource;
    RESTClient: TRESTClient;
    RESTRequest: TRESTRequest;
    RESTResponse: TRESTResponse;
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure dbeCEPKeyPress(Sender: TObject; var Key: Char);
    procedure btnBuscarCEPClick(Sender: TObject);
    procedure btnCalcularClick(Sender: TObject);
    procedure btnGravarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnApagarClick(Sender: TObject);
  private
    procedure HabilitaCampos(chave: Boolean);
    function DadosOk: Boolean;
    procedure CalcularFrete;
  public
    EstadoDoCadastro: TEstadoDoCadastro;
    ValorPrimaryKey: Integer;   //EntregaId (0 quando é novo)
  end;

var
  frmEntregaCadastro: TfrmEntregaCadastro;

implementation

{$R *.dfm}

uses
  untDataModuloTreino, untFuncoes;

procedure TfrmEntregaCadastro.FormShow(Sender: TObject);
begin
  //abre só a entrega escolhida
  dtmTreino.cdsEntregaCadastro.Close;
  dtmTreino.cdsEntregaCadastro.Params.ParamByName('ENTREGAID').AsInteger := ValorPrimaryKey;
  dtmTreino.cdsEntregaCadastro.Open;

  //pedidos ABERTO + o pedido da própria entrega (para o lookup mostrar o nome)
  dtmTreino.cdsPedidoAberto.Close;
  dtmTreino.cdsPedidoAberto.Params.ParamByName('PEDIDOID').AsInteger :=
    dtmTreino.cdsEntregaCadastroPedidoId.AsInteger;
  dtmTreino.cdsPedidoAberto.Open;

  case EstadoDoCadastro of
    ecNovo:
      begin
        Caption := Caption + ' - [NOVO]';
        btnApagar.Visible := False;
        dtmTreino.cdsEntregaCadastro.Append;
        dtmTreino.cdsEntregaCadastroCodigoRastreio.AsString :=
          'PGL' + FormatDateTime('yymmddhhnnss', Now) + 'BR';
      end;
    ecModificar:
      begin
        Caption := Caption + ' - [MODIFICAR]';
        btnApagar.Visible := False;
        HabilitaCampos(False);
        dbePeso.Enabled := True;   //só o peso pode mudar
        dtmTreino.cdsEntregaCadastro.Edit;
      end;
    ecApagar:
      begin
        Caption := Caption + ' - [APAGAR]';
        btnGravar.Visible := False;
        HabilitaCampos(False);
      end;
  end;
end;

procedure TfrmEntregaCadastro.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if dtmTreino.cdsEntregaCadastro.State in [dsInsert, dsEdit] then
    dtmTreino.cdsEntregaCadastro.Cancel;
end;

//Enter passa para o próximo campo
procedure TfrmEntregaCadastro.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    Key := #0;
    Perform(WM_NEXTDLGCTL, 0, 0);
  end;
end;

//Esc cancela e fecha
procedure TfrmEntregaCadastro.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    Close;
end;

procedure TfrmEntregaCadastro.HabilitaCampos(chave: Boolean);
begin
  dbcbPedido.Enabled   := chave;
  dbeCEP.Enabled       := chave;
  btnBuscarCEP.Enabled := chave;
  dbeUF.Enabled        := chave;
  dbePeso.Enabled      := chave;
  rgFrete.Enabled      := chave;
  btnCalcular.Enabled  := chave;
end;

//CEP só aceita número
procedure TfrmEntregaCadastro.dbeCEPKeyPress(Sender: TObject; var Key: Char);
begin
  if not CharInSet(Key, ['0'..'9', #8]) then
    Key := #0;
end;

procedure TfrmEntregaCadastro.btnBuscarCEPClick(Sender: TObject);
var
  Json: TJSONObject;
begin
  if Length(dbeCEP.Text) <> 8 then
  begin
    ShowMessage('Informe o CEP com 8 números.');
    dbeCEP.SetFocus;
    Exit;
  end;

  Screen.Cursor := crHourGlass;
  try
    try
      RESTRequest.Resource := dbeCEP.Text + '/json/';
      RESTRequest.Timeout  := 10000;   //10 s: nunca deixe sem timeout
      RESTRequest.Execute;

      if RESTResponse.StatusCode <> 200 then
        raise Exception.CreateFmt('Erro HTTP %d ao consultar o CEP.', [RESTResponse.StatusCode]);

      Json := RESTResponse.JSONValue as TJSONObject;   //o RESTResponse libera
      if Json.GetValue('erro') <> nil then             //ViaCEP responde 200 com {"erro": true}
        raise Exception.Create('CEP não encontrado.');

      lblEndereco.Caption := Json.GetValue('logradouro').Value + ', ' +
        Json.GetValue('bairro').Value + ' - ' + Json.GetValue('localidade').Value;
      dtmTreino.cdsEntregaCadastroUFDestino.AsString := Json.GetValue('uf').Value;
    except
      on E: Exception do
        MessageDlg('Erro ao buscar o CEP: ' + E.Message, mtWarning, [mbOK], 0);
    end;
  finally
    Screen.Cursor := crDefault;
  end;
end;

//confere os campos antes de calcular ou gravar
function TfrmEntregaCadastro.DadosOk: Boolean;
begin
  Result := False;
  if dbcbPedido.Text = '' then
  begin
    ShowMessage('Selecione o pedido.');
    dbcbPedido.SetFocus;
    Exit;
  end;
  if Length(Trim(dbeCEP.Text)) <> 8 then
  begin
    ShowMessage('Informe o CEP com 8 números.');
    dbeCEP.SetFocus;
    Exit;
  end;
  if Trim(dbeUF.Text) = '' then
  begin
    ShowMessage('Informe a UF (ou busque pelo CEP).');
    dbeUF.SetFocus;
    Exit;
  end;
  if dtmTreino.cdsEntregaCadastroPesoKg.AsFloat <= 0 then
  begin
    ShowMessage('O peso deve ser maior que zero.');
    dbePeso.SetFocus;
    Exit;
  end;
  Result := True;
end;

procedure TfrmEntregaCadastro.CalcularFrete;
var
  bExpresso: Boolean;
  sUF: string;
begin
  bExpresso := rgFrete.ItemIndex = 1;
  sUF := UpperCase(Trim(dtmTreino.cdsEntregaCadastroUFDestino.AsString));

  dtmTreino.cdsEntregaCadastroValorFrete.AsCurrency :=
    untFuncoes.CalcularFrete(dtmTreino.cdsEntregaCadastroPesoKg.AsFloat, sUF, bExpresso);
  lblPrazo.Caption := Format('Prazo: %d dia(s)', [PrazoFrete(sUF, bExpresso)]);
end;

procedure TfrmEntregaCadastro.btnCalcularClick(Sender: TObject);
begin
  if DadosOk then
    CalcularFrete;
end;

procedure TfrmEntregaCadastro.btnGravarClick(Sender: TObject);
var
  sCodigo: string;
begin
  if not DadosOk then
    Exit;

  if EstadoDoCadastro = ecNovo then
    CalcularFrete;   //frete sempre recalculado ao incluir

  sCodigo := dtmTreino.cdsEntregaCadastroCodigoRastreio.AsString;
  try
    dtmTreino.GravarEntrega(EstadoDoCadastro = ecNovo);
    ShowMessage('Entrega ' + sCodigo + ' gravada.');
  except
    on E: Exception do
      MessageDlg('Erro ao gravar (nada foi gravado): ' + E.Message, mtError, [mbOK], 0);
  end;
  Close;
end;

procedure TfrmEntregaCadastro.btnCancelarClick(Sender: TObject);
begin
  if Application.MessageBox('Confirma o cancelamento?', 'Atenção',
       MB_YESNO + MB_DEFBUTTON2 + MB_ICONQUESTION) = IDYES then
    Close;
end;

procedure TfrmEntregaCadastro.btnApagarClick(Sender: TObject);
begin
  if Application.MessageBox(
       PChar('Excluir a entrega ' + dbeCodigo.Text + ' e todo o rastreio dela?'),
       'Atenção', MB_YESNO + MB_DEFBUTTON2 + MB_ICONQUESTION) <> IDYES then
    Exit;

  try
    dtmTreino.ExcluirEntrega;
    ShowMessage('Entrega excluída.');
  except
    on E: Exception do
      MessageDlg('Erro ao excluir: ' + E.Message, mtError, [mbOK], 0);
  end;
  Close;
end;

end.
