unit uEntregaDAO;
{ Exercício 3 - CRUD com FireDAC: TFDQuery com parâmetros, transação
  explícita e chamada de procedure (TFDStoredProc). }

interface

uses
  System.SysUtils, System.Variants, Data.DB, FireDAC.Comp.Client, FireDAC.Stan.Param, uModelos;

type
  TEntregaDAO = class
  private
    FConexao: TFDConnection;
  public
    constructor Create(AConexao: TFDConnection);
    function Inserir(APedidoId: Integer; AEntrega: TEntrega): Integer;
    procedure AtualizarPeso(const ACodigo: string; ANovoPeso: Double);
    procedure Excluir(const ACodigo: string);
    function UltimaSituacao(const ACodigo: string): string;
    procedure RegistrarEvento(const ACodigo, ASituacao, ALocal: string);
    procedure ExpedirPedido(APedidoId: Integer; AEntrega: TEntrega);
  end;

implementation

constructor TEntregaDAO.Create(AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

function TEntregaDAO.Inserir(APedidoId: Integer; AEntrega: TEntrega): Integer;
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    // Sempre parâmetros: evita SQL injection e reaproveita o plano de execução
    Q.SQL.Text :=
      'INSERT INTO dbo.Entrega (PedidoId, CodigoRastreio, CEPDestino, UFDestino, PesoKg, ValorFrete) ' +
      'OUTPUT INSERTED.EntregaId ' +
      'VALUES (:PedidoId, :Codigo, :CEP, :UF, :Peso, :Frete)';
    Q.ParamByName('PedidoId').AsInteger := APedidoId;
    Q.ParamByName('Codigo').AsString    := AEntrega.CodigoRastreio;
    Q.ParamByName('CEP').AsString       := AEntrega.CEP;
    Q.ParamByName('UF').AsString        := AEntrega.UF;
    Q.ParamByName('Peso').AsFloat       := AEntrega.PesoKg;
    Q.ParamByName('Frete').AsCurrency   := AEntrega.ValorFrete;
    Q.Open;                                   // OUTPUT devolve uma linha
    Result := Q.Fields[0].AsInteger;
  finally
    Q.Free;
  end;
end;

procedure TEntregaDAO.AtualizarPeso(const ACodigo: string; ANovoPeso: Double);
begin
  // ExecSQL direto na conexão para comandos simples
  if FConexao.ExecSQL(
       'UPDATE dbo.Entrega SET PesoKg = :Peso WHERE CodigoRastreio = :Codigo',
       [ANovoPeso, ACodigo]) = 0 then
    raise Exception.CreateFmt('Entrega %s não encontrada.', [ACodigo]);
end;

procedure TEntregaDAO.Excluir(const ACodigo: string);
begin
  // Ordem importa por causa da chave estrangeira: filhos antes do pai
  FConexao.StartTransaction;
  try
    FConexao.ExecSQL(
      'DELETE ev FROM dbo.EventoRastreio ev ' +
      'JOIN dbo.Entrega e ON e.EntregaId = ev.EntregaId WHERE e.CodigoRastreio = :C', [ACodigo]);
    FConexao.ExecSQL('DELETE FROM dbo.Entrega WHERE CodigoRastreio = :C', [ACodigo]);
    FConexao.Commit;
  except
    FConexao.Rollback;
    raise;
  end;
end;

function TEntregaDAO.UltimaSituacao(const ACodigo: string): string;
var
  V: Variant;
begin
  V := FConexao.ExecSQLScalar(
    'SELECT TOP 1 ev.Situacao FROM dbo.EventoRastreio ev ' +
    'JOIN dbo.Entrega e ON e.EntregaId = ev.EntregaId ' +
    'WHERE e.CodigoRastreio = :C ORDER BY ev.DataEvento DESC', [ACodigo]);
  if VarIsNull(V) or VarIsEmpty(V) then
    Result := '(sem eventos)'
  else
    Result := V;
end;

procedure TEntregaDAO.RegistrarEvento(const ACodigo, ASituacao, ALocal: string);
var
  SP: TFDStoredProc;
begin
  SP := TFDStoredProc.Create(nil);
  try
    SP.Connection := FConexao;
    SP.StoredProcName := 'dbo.sp_RegistrarEvento';
    SP.Prepare;                                // lê os parâmetros da procedure
    SP.ParamByName('@CodigoRastreio').AsString := ACodigo;
    SP.ParamByName('@Situacao').AsString       := ASituacao;
    SP.ParamByName('@Local').AsString          := ALocal;
    SP.ExecProc;                               // erro do THROW chega aqui como exceção
  finally
    SP.Free;
  end;
end;

procedure TEntregaDAO.ExpedirPedido(APedidoId: Integer; AEntrega: TEntrega);
var
  NovoId: Integer;
begin
  // Duas tabelas, uma regra de negócio: ou grava tudo, ou nada
  FConexao.StartTransaction;
  try
    NovoId := Inserir(APedidoId, AEntrega);
    FConexao.ExecSQL(
      'INSERT INTO dbo.EventoRastreio (EntregaId, Situacao, Local) VALUES (:Id, ''POSTADO'', ''Centro de distribuição'')',
      [NovoId]);
    FConexao.ExecSQL('UPDATE dbo.Pedido SET Status = ''EXPEDIDO'' WHERE PedidoId = :P', [APedidoId]);
    FConexao.Commit;
  except
    FConexao.Rollback;
    raise;
  end;
end;

end.
