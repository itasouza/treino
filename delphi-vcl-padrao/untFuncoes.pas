unit untFuncoes;
{ Funções soltas: frete e regra de status da entrega. }

interface

uses
  System.SysUtils;

function CalcularFrete(Peso: Double; const UF: string; Expresso: Boolean): Currency;
function PrazoFrete(const UF: string; Expresso: Boolean): Integer;
function ProximaSituacao(const Atual: string): string;

implementation

//valor base por UF + valor por kg; expresso é 60% mais caro
function CalcularFrete(Peso: Double; const UF: string; Expresso: Boolean): Currency;
begin
  if UF = 'SP' then
    Result := 12.00 + Peso * 1.50
  else if UF = 'RJ' then
    Result := 15.00 + Peso * 2.00
  else if UF = 'MG' then
    Result := 16.00 + Peso * 2.20
  else
    Result := 20.00 + Peso * 2.80;

  if Expresso then
    Result := Result * 1.6;
end;

//prazo em dias; expresso é metade do prazo (mínimo 1 dia)
function PrazoFrete(const UF: string; Expresso: Boolean): Integer;
begin
  if UF = 'SP' then
    Result := 1
  else if (UF = 'RJ') or (UF = 'MG') then
    Result := 3
  else
    Result := 5;

  if Expresso then
  begin
    Result := Result div 2;
    if Result < 1 then
      Result := 1;
  end;
end;

{ Fluxo: POSTADO -> EM_TRANSITO -> SAIU_PARA_ENTREGA -> ENTREGUE.
  OCORRENCIA volta para SAIU_PARA_ENTREGA. ENTREGUE é final: devolve ''. }
function ProximaSituacao(const Atual: string): string;
begin
  if Atual = '' then                       //sem evento (veio da importação)
    Result := 'POSTADO'
  else if Atual = 'POSTADO' then
    Result := 'EM_TRANSITO'
  else if Atual = 'EM_TRANSITO' then
    Result := 'SAIU_PARA_ENTREGA'
  else if Atual = 'SAIU_PARA_ENTREGA' then
    Result := 'ENTREGUE'
  else if Atual = 'OCORRENCIA' then
    Result := 'SAIU_PARA_ENTREGA'
  else if Atual = 'ENTREGUE' then
    Result := ''
  else
    raise Exception.Create('Situação desconhecida: ' + Atual);
end;

end.
