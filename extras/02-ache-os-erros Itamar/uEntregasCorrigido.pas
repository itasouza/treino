unit uEntregasCorrigido;

{ Versão de referência do avaliador.
  Cada correção está marcada com o número do item no gabarito. }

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
    destructor Destroy; override;                                        // [#1]
    function BuscarPorCliente(const ANomeCliente: string): Integer;
    function PesoMedio(APesoTotal: Double; AEntregas: Integer): Double;  // [#6]
    procedure MarcarComoEntregue(AEntregaId, APedidoId: Integer);
    procedure Exportar(const AArquivo: string);
    property Linhas: TStringList read FLinhas;
  end;

implementation

constructor TEntregaService.Create(AConexao: TFDConnection);
begin
  inherited Create;                                                      // [#2]
  if AConexao = nil then
    raise EArgumentNilException.Create('Conexão não informada.');
  FConexao := AConexao;
  FLinhas := TStringList.Create;
end;

destructor TEntregaService.Destroy;                                      // [#1]
begin
  FLinhas.Free;
  inherited;
end;

function TEntregaService.BuscarPorCliente(const ANomeCliente: string): Integer;
var
  Q: TFDQuery;
begin
  FLinhas.Clear;                                                         // [extra] não acumula entre chamadas
  Result := 0;

  Q := TFDQuery.Create(nil);
  try                                                                    // [#5]
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'SELECT e.Id, e.PesoKg, e.DataEntrega ' +
      'FROM Entregas e ' +
      'JOIN Pedidos p ON p.Id = e.PedidoId ' +
      'JOIN Clientes c ON c.Id = p.ClienteId ' +
      'WHERE c.Nome = :Nome';                                            // [#3]
    Q.ParamByName('Nome').AsString := ANomeCliente;                      // [#3]
    Q.Open;

    while not Q.Eof do
    begin
      FLinhas.Add(Format('%d;%s;%s', [
        Q.FieldByName('Id').AsInteger,
        Q.FieldByName('PesoKg').AsString,
        Q.FieldByName('DataEntrega').AsString]));
      Inc(Result);                                                       // [extra] conta no laço, sem RecordCount
      Q.Next;                                                            // [#4]
    end;
  finally
    Q.Free;                                                              // [#5]
  end;
end;

function TEntregaService.PesoMedio(APesoTotal: Double; AEntregas: Integer): Double;
begin
  if AEntregas <= 0 then                                                 // [#6]
    Exit(0);
  Result := APesoTotal / AEntregas;
end;

procedure TEntregaService.MarcarComoEntregue(AEntregaId, APedidoId: Integer);
begin
  FConexao.StartTransaction;
  try                                                                    // [#7]
    if FConexao.ExecSQL(
      'UPDATE Entregas SET Entregue = 1, DataEntrega = CAST(GETDATE() AS DATE) ' + // [extra]
      'WHERE Id = :Id', [AEntregaId]) = 0 then
      raise Exception.CreateFmt('Entrega %d não encontrada.', [AEntregaId]);

    FConexao.ExecSQL(
      'UPDATE Pedidos SET Status = ''ENTREGUE'' WHERE Id = :Id',
      [APedidoId]);

    FConexao.Commit;
  except
    FConexao.Rollback;                                                   // [#7]
    raise;
  end;
end;

procedure TEntregaService.Exportar(const AArquivo: string);
begin
  FLinhas.SaveToFile(AArquivo);                                          // [#8] erro sobe para quem chamou
end;

end.