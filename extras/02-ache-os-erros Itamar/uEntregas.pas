unit uEntregas;

interface

uses
  System.SysUtils, System.Classes, Data.DB,
  FireDAC.Stan.Param, FireDAC.DApt, FireDAC.Comp.Client;

type
  TEntregaService = class
  private
    FConexao: TFDConnection;
    FLinhas: TStringList;
  public
    constructor Create(AConexao: TFDConnection);
    function BuscarPorCliente(const ANomeCliente: string): Integer;
    function PesoMedio(APesoTotal: Integer; AEntregas: Integer): Integer;
    procedure MarcarComoEntregue(AEntregaId, APedidoId: Integer);
    procedure Exportar(const AArquivo: string);
    property Linhas: TStringList read FLinhas;
  end;

implementation

constructor TEntregaService.Create(AConexao: TFDConnection);
begin
  FConexao := AConexao;
  FLinhas := TStringList.Create;
end;

function TEntregaService.BuscarPorCliente(const ANomeCliente: string): Integer;
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  Q.Connection := FConexao;
  Q.SQL.Text :=
    'SELECT e.Id, e.PesoKg, e.DataEntrega ' +
    'FROM Entregas e ' +
    'JOIN Pedidos p ON p.Id = e.PedidoId ' +
    'JOIN Clientes c ON c.Id = p.ClienteId ' +
    'WHERE c.Nome = ''' + ANomeCliente + '''';
  Q.Open;

  while not Q.Eof do
  begin
    FLinhas.Add(Format('%d;%s;%s', [
      Q.FieldByName('Id').AsInteger,
      Q.FieldByName('PesoKg').AsString,
      Q.FieldByName('DataEntrega').AsString]));
  end;

  Result := Q.RecordCount;
  Q.Free;
end;

function TEntregaService.PesoMedio(APesoTotal: Integer; AEntregas: Integer): Integer;
begin
  Result := APesoTotal div AEntregas;
end;

procedure TEntregaService.MarcarComoEntregue(AEntregaId, APedidoId: Integer);
begin
  FConexao.StartTransaction;
  FConexao.ExecSQL(
    'UPDATE Entregas SET Entregue = 1, DataEntrega = GETDATE() WHERE Id = :Id',
    [AEntregaId]);
  FConexao.ExecSQL(
    'UPDATE Pedidos SET Status = ''ENTREGUE'' WHERE Id = :Id',
    [APedidoId]);
  FConexao.Commit;
end;

procedure TEntregaService.Exportar(const AArquivo: string);
begin
  try
    FLinhas.SaveToFile(AArquivo);
  except
  end;
end;

end.