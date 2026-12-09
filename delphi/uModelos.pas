unit uModelos;
{ Exercício 1 - Orientação a objetos: herança, interface e polimorfismo.
  Compatível com Delphi 10 Seattle (sem variáveis inline). }

interface

uses
  System.SysUtils;

type
  { Classe base: qualquer solicitação feita ao sistema }
  TSolicitacao = class
  private
    FId: Integer;
    FDataCriacao: TDateTime;
  public
    constructor Create(AId: Integer);
    function Descricao: string; virtual;     // virtual -> pode ser sobrescrito
    property Id: Integer read FId;
    property DataCriacao: TDateTime read FDataCriacao;
  end;

  { Interface: qualquer forma de calcular frete }
  IFreteCalculadora = interface
    ['{6C3A1B0E-2E4F-4B6D-9C1A-7F2E8D4B5A10}']
    function Calcular(APesoKg: Double; const AUF: string): Currency;
    function PrazoDias(const AUF: string): Integer;
  end;

  { Entrega herda de Solicitacao }
  TEntrega = class(TSolicitacao)
  private
    FCodigoRastreio: string;
    FCEP: string;
    FUF: string;
    FPesoKg: Double;
    FValorFrete: Currency;
    procedure SetPesoKg(const Value: Double);
    procedure SetCEP(const Value: string);
  public
    constructor Create(AId: Integer; const ACodigo, ACEP, AUF: string; APesoKg: Double);
    function Descricao: string; override;    // polimorfismo
    procedure CalcularFrete(const ACalculadora: IFreteCalculadora);
    property CodigoRastreio: string read FCodigoRastreio;
    property CEP: string read FCEP write SetCEP;
    property UF: string read FUF;
    property PesoKg: Double read FPesoKg write SetPesoKg;
    property ValorFrete: Currency read FValorFrete;
  end;

  { Duas implementações da mesma interface (Strategy) }
  TFretePadrao = class(TInterfacedObject, IFreteCalculadora)
  public
    function Calcular(APesoKg: Double; const AUF: string): Currency;
    function PrazoDias(const AUF: string): Integer;
  end;

  TFreteExpresso = class(TInterfacedObject, IFreteCalculadora)
  public
    function Calcular(APesoKg: Double; const AUF: string): Currency;
    function PrazoDias(const AUF: string): Integer;
  end;

  EEntregaInvalida = class(Exception);

implementation

{ TSolicitacao }

constructor TSolicitacao.Create(AId: Integer);
begin
  inherited Create;
  FId := AId;
  FDataCriacao := Now;
end;

function TSolicitacao.Descricao: string;
begin
  Result := Format('Solicitação #%d', [FId]);
end;

{ TEntrega }

constructor TEntrega.Create(AId: Integer; const ACodigo, ACEP, AUF: string; APesoKg: Double);
begin
  inherited Create(AId);
  FCodigoRastreio := ACodigo;
  FUF := UpperCase(AUF);
  SetCEP(ACEP);
  SetPesoKg(APesoKg);
end;

procedure TEntrega.SetCEP(const Value: string);
var
  Limpo: string;
  C: Char;
begin
  Limpo := '';
  for C in Value do
    if CharInSet(C, ['0'..'9']) then
      Limpo := Limpo + C;
  if Length(Limpo) <> 8 then
    raise EEntregaInvalida.CreateFmt('CEP inválido: %s', [Value]);
  FCEP := Limpo;
end;

procedure TEntrega.SetPesoKg(const Value: Double);
begin
  if Value <= 0 then
    raise EEntregaInvalida.Create('Peso deve ser maior que zero.');
  FPesoKg := Value;
end;

function TEntrega.Descricao: string;
begin
  Result := Format('Entrega %s para %s/%s (%.3f kg)', [FCodigoRastreio, FCEP, FUF, FPesoKg]);
end;

procedure TEntrega.CalcularFrete(const ACalculadora: IFreteCalculadora);
begin
  FValorFrete := ACalculadora.Calcular(FPesoKg, FUF);
end;

{ TFretePadrao: valor base por UF + valor por kg (mesma regra da TabelaFrete) }

function TFretePadrao.Calcular(APesoKg: Double; const AUF: string): Currency;
begin
  if AUF = 'SP' then Result := 12.00 + APesoKg * 1.50
  else if AUF = 'RJ' then Result := 15.00 + APesoKg * 2.00
  else if AUF = 'MG' then Result := 16.00 + APesoKg * 2.20
  else Result := 20.00 + APesoKg * 2.80;
end;

function TFretePadrao.PrazoDias(const AUF: string): Integer;
begin
  if AUF = 'SP' then Result := 1
  else if (AUF = 'RJ') or (AUF = 'MG') then Result := 3
  else Result := 5;
end;

{ TFreteExpresso: 60% mais caro, metade do prazo (mínimo 1 dia) }

function TFreteExpresso.Calcular(APesoKg: Double; const AUF: string): Currency;
var
  Padrao: IFreteCalculadora;
begin
  Padrao := TFretePadrao.Create;          // interface: liberado sozinho (contagem de referência)
  Result := Padrao.Calcular(APesoKg, AUF) * 1.6;
end;

function TFreteExpresso.PrazoDias(const AUF: string): Integer;
var
  Padrao: IFreteCalculadora;
begin
  Padrao := TFretePadrao.Create;
  Result := Padrao.PrazoDias(AUF) div 2;
  if Result < 1 then
    Result := 1;
end;

end.
