unit uPrincipal;

{ Exercício: regra de transição de status da entrega
  Fluxo normal: POSTADO -> EM_TRANSITO -> SAIU_PARA_ENTREGA -> ENTREGUE
  OCORRENCIA (ex.: cliente ausente) pode acontecer em EM_TRANSITO ou em
  SAIU_PARA_ENTREGA, e depois volta para SAIU_PARA_ENTREGA.
  ENTREGUE é final: não muda mais.
  Use um enum (TSituacao) e case. A ordem do enum é a mesma dos Items dos
  combos, então ItemIndex vira TSituacao direto. }

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TSituacao = (sitPostado, sitEmTransito, sitSaiuParaEntrega, sitEntregue, sitOcorrencia);

  TfrmPrincipal = class(TForm)
    lblAtual: TLabel;
    cbAtual: TComboBox;
    btnAvancar: TButton;
    lblPara: TLabel;
    cbPara: TComboBox;
    btnPodeMudar: TButton;
    lblResultado: TLabel;
    lblHistorico: TLabel;
    memHistorico: TMemo;
    procedure btnAvancarClick(Sender: TObject);
    procedure btnPodeMudarClick(Sender: TObject);
  private
    function PodeMudar(De, Para: TSituacao): Boolean;
    function ProximaSituacao(Atual: TSituacao; out Proxima: TSituacao): Boolean;
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

{$R *.dfm}

function TfrmPrincipal.PodeMudar(De, Para: TSituacao): Boolean;
begin
  case De of
    sitPostado:         Result := Para = sitEmTransito;
    sitEmTransito:      Result := Para in [sitSaiuParaEntrega, sitOcorrencia];
    sitSaiuParaEntrega: Result := Para in [sitEntregue, sitOcorrencia];
    sitOcorrencia:      Result := Para = sitSaiuParaEntrega;
  else
    Result := False;    // sitEntregue: estado final
  end;
end;

// Próximo passo do fluxo normal. False quando já está entregue
function TfrmPrincipal.ProximaSituacao(Atual: TSituacao; out Proxima: TSituacao): Boolean;
begin
  Result := True;
  case Atual of
    sitPostado:         Proxima := sitEmTransito;
    sitEmTransito:      Proxima := sitSaiuParaEntrega;
    sitSaiuParaEntrega: Proxima := sitEntregue;
    sitOcorrencia:      Proxima := sitSaiuParaEntrega;
  else
    Result := False;
  end;
end;

procedure TfrmPrincipal.btnPodeMudarClick(Sender: TObject);
var
  De, Para: TSituacao;
begin
  De   := TSituacao(cbAtual.ItemIndex);
  Para := TSituacao(cbPara.ItemIndex);

  if PodeMudar(De, Para) then
  begin
    lblResultado.Font.Color := clGreen;
    lblResultado.Caption := Format('Pode mudar de %s para %s.', [cbAtual.Text, cbPara.Text]);
    cbAtual.ItemIndex := cbPara.ItemIndex;
    memHistorico.Lines.Add(cbAtual.Text);
  end
  else
  begin
    lblResultado.Font.Color := clRed;
    lblResultado.Caption := Format('Não pode mudar de %s para %s.', [cbAtual.Text, cbPara.Text]);
  end;
end;

procedure TfrmPrincipal.btnAvancarClick(Sender: TObject);
var
  Proxima: TSituacao;
begin
  if ProximaSituacao(TSituacao(cbAtual.ItemIndex), Proxima) then
  begin
    cbAtual.ItemIndex := Ord(Proxima);
    memHistorico.Lines.Add(cbAtual.Text);
    lblResultado.Font.Color := clGreen;
    lblResultado.Caption := 'Avançou para ' + cbAtual.Text + '.';
  end
  else
  begin
    lblResultado.Font.Color := clRed;
    lblResultado.Caption := 'Entrega já está ENTREGUE: não muda mais.';
  end;
end;

end.
