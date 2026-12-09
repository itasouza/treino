unit uStatusEntrega;
{ Regra de transição de status da entrega.
  Fluxo normal: POSTADO -> EM_TRANSITO -> SAIU_PARA_ENTREGA -> ENTREGUE
  Ocorrência (ex.: cliente ausente) pode acontecer em trânsito ou na saída
  para entrega, e depois a entrega volta a SAIU_PARA_ENTREGA.
  ENTREGUE é final: não muda mais. }

interface

uses
  System.SysUtils;

type
  TSituacao = (sitPostado, sitEmTransito, sitSaiuParaEntrega, sitEntregue, sitOcorrencia);

  ESituacaoInvalida = class(Exception);

const
  NOMES_SITUACAO: array[TSituacao] of string =
    ('POSTADO', 'EM_TRANSITO', 'SAIU_PARA_ENTREGA', 'ENTREGUE', 'OCORRENCIA');

function TextoParaSituacao(const ATexto: string): TSituacao;
function PodeMudar(ADe, APara: TSituacao): Boolean;
function ProximaSituacao(AAtual: TSituacao; out AProxima: TSituacao): Boolean;

implementation

function TextoParaSituacao(const ATexto: string): TSituacao;
var
  S: TSituacao;
begin
  for S := Low(TSituacao) to High(TSituacao) do
    if SameText(NOMES_SITUACAO[S], Trim(ATexto)) then
      Exit(S);
  raise ESituacaoInvalida.CreateFmt('Situação desconhecida: "%s"', [ATexto]);
end;

function PodeMudar(ADe, APara: TSituacao): Boolean;
begin
  case ADe of
    sitPostado:         Result := APara = sitEmTransito;
    sitEmTransito:      Result := APara in [sitSaiuParaEntrega, sitOcorrencia];
    sitSaiuParaEntrega: Result := APara in [sitEntregue, sitOcorrencia];
    sitOcorrencia:      Result := APara = sitSaiuParaEntrega;
  else
    Result := False;                    // sitEntregue: estado final
  end;
end;

function ProximaSituacao(AAtual: TSituacao; out AProxima: TSituacao): Boolean;
begin
  Result := True;
  case AAtual of
    sitPostado:         AProxima := sitEmTransito;
    sitEmTransito:      AProxima := sitSaiuParaEntrega;
    sitSaiuParaEntrega: AProxima := sitEntregue;
    sitOcorrencia:      AProxima := sitSaiuParaEntrega;
  else
    Result := False;                    // já entregue: não há próxima
  end;
end;

end.
