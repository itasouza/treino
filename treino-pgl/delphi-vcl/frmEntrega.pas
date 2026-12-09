unit frmEntrega;
{ Cadastro de entrega: busca o endereço pelo CEP (REST), calcula o frete
  (padrão ou expresso, via interface) e grava em transação (DAO). }

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  uModelos;

type
  TFormEntrega = class(TForm)
    lblPedido: TLabel;
    edtPedido: TEdit;
    lblCEP: TLabel;
    edtCEP: TEdit;
    btnBuscarCEP: TButton;
    lblEndereco: TLabel;
    lblUF: TLabel;
    edtUF: TEdit;
    lblPeso: TLabel;
    edtPeso: TEdit;
    rgFrete: TRadioGroup;
    btnCalcular: TButton;
    lblFrete: TLabel;
    btnSalvar: TButton;
    btnCancelar: TButton;
    procedure btnBuscarCEPClick(Sender: TObject);
    procedure btnCalcularClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
  private
    function CriarCalculadora: IFreteCalculadora;
    function CriarEntrega: TEntrega;
    function NovoCodigoRastreio: string;
  end;

var
  FormEntrega: TFormEntrega;

implementation

{$R *.dfm}

uses
  dmConexao, uEntregaDAO, uViaCep;

function TFormEntrega.CriarCalculadora: IFreteCalculadora;
begin
  if rgFrete.ItemIndex = 1 then
    Result := TFreteExpresso.Create
  else
    Result := TFretePadrao.Create;
end;

function TFormEntrega.NovoCodigoRastreio: string;
begin
  Result := 'PGL' + FormatDateTime('yymmddhhnnss', Now) + 'BR';
end;

function TFormEntrega.CriarEntrega: TEntrega;
var
  Peso: Double;
begin
  if not TryStrToFloat(edtPeso.Text, Peso) then
    raise Exception.Create('Informe um peso válido.');
  if Trim(edtUF.Text) = '' then
    raise Exception.Create('Informe a UF (ou busque pelo CEP).');
  // A própria classe valida CEP e peso (exceção EEntregaInvalida)
  Result := TEntrega.Create(0, NovoCodigoRastreio, edtCEP.Text, edtUF.Text, Peso);
end;

procedure TFormEntrega.btnBuscarCEPClick(Sender: TObject);
var
  Endereco: TEndereco;
begin
  Screen.Cursor := crHourGlass;
  try
    Endereco := ConsultarCEP(StringReplace(edtCEP.Text, '-', '', [rfReplaceAll]));
  finally
    Screen.Cursor := crDefault;
  end;
  lblEndereco.Caption := Format('%s, %s - %s',
    [Endereco.Logradouro, Endereco.Bairro, Endereco.Cidade]);
  edtUF.Text := Endereco.UF;
end;

procedure TFormEntrega.btnCalcularClick(Sender: TObject);
var
  Entrega: TEntrega;
  Calc: IFreteCalculadora;
begin
  Entrega := CriarEntrega;
  try
    Calc := CriarCalculadora;
    Entrega.CalcularFrete(Calc);
    lblFrete.Caption := Format('Frete: %s  |  Prazo: %d dia(s)',
      [CurrToStrF(Entrega.ValorFrete, ffCurrency, 2), Calc.PrazoDias(Entrega.UF)]);
  finally
    Entrega.Free;
  end;
end;

procedure TFormEntrega.btnSalvarClick(Sender: TObject);
var
  Entrega: TEntrega;
  DAO: TEntregaDAO;
  PedidoId: Integer;
begin
  if not TryStrToInt(edtPedido.Text, PedidoId) then
    raise Exception.Create('Informe o número do pedido.');

  Entrega := CriarEntrega;
  DAO := TEntregaDAO.Create(DM.Conexao);
  try
    Entrega.CalcularFrete(CriarCalculadora);
    DAO.ExpedirPedido(PedidoId, Entrega);   // entrega + evento + status, em transação
    ShowMessage('Entrega ' + Entrega.CodigoRastreio + ' gravada.');
    ModalResult := mrOk;
  finally
    DAO.Free;
    Entrega.Free;
  end;
end;

end.
