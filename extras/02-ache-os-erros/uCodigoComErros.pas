unit uCodigoComErros;
{ PARTE 2 - ACHE OS ERROS
  Este código COMPILA, mas tem 8 problemas: vazamento de memória, segurança,
  erros de lógica e más práticas. Ache todos antes de abrir o GABARITO.md.
  Meta: 15 minutos. No teste, explique cada um e diga como corrigiria. }

interface

uses
  System.SysUtils, System.Classes, FireDAC.Comp.Client;

type
  TRelatorioEntregas = class
  private
    FConexao: TFDConnection;
    FLinhas: TStringList;
  public
    constructor Create(AConexao: TFDConnection);
    function BuscarPorCliente(const ANomeCliente: string): Integer;
    function PesoMedio(AEntregas, APesoTotal: Integer): Double;
    procedure MarcarComoEntregue(const ACodigo: string);
    procedure Exportar(const AArquivo: string);
  end;

implementation

constructor TRelatorioEntregas.Create(AConexao: TFDConnection);
begin
  FConexao := AConexao;
  FLinhas := TStringList.Create;
end;

function TRelatorioEntregas.BuscarPorCliente(const ANomeCliente: string): Integer;
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  Q.Connection := FConexao;
  Q.SQL.Text :=
    'SELECT e.CodigoRastreio FROM dbo.Entrega e ' +
    'JOIN dbo.Pedido p ON p.PedidoId = e.PedidoId ' +
    'JOIN dbo.Cliente c ON c.ClienteId = p.ClienteId ' +
    'WHERE c.Nome = ''' + ANomeCliente + '''';
  Q.Open;
  while not Q.Eof do
  begin
    FLinhas.Add(Q.FieldByName('CodigoRastreio').AsString);
  end;
  Result := Q.RecordCount;
  Q.Free;
end;

function TRelatorioEntregas.PesoMedio(AEntregas, APesoTotal: Integer): Double;
begin
  Result := APesoTotal / AEntregas;
end;

procedure TRelatorioEntregas.MarcarComoEntregue(const ACodigo: string);
begin
  FConexao.StartTransaction;
  FConexao.ExecSQL('UPDATE dbo.Entrega SET DataEntrega = GETDATE() WHERE CodigoRastreio = :C', [ACodigo]);
  FConexao.ExecSQL('UPDATE dbo.Pedido SET Status = ''ENTREGUE'' ' +
                   'WHERE PedidoId = (SELECT PedidoId FROM dbo.Entrega WHERE CodigoRastreio = :C)', [ACodigo]);
  FConexao.Commit;
end;

procedure TRelatorioEntregas.Exportar(const AArquivo: string);
begin
  try
    FLinhas.SaveToFile(AArquivo);
  except
  end;
end;

end.
