unit dmConexao;
{ DataModule: concentra a conexão e a consulta da grade.
  Lê os dados do banco do config.ini ao lado do executável. }

interface

uses
  System.SysUtils, System.Classes, System.IniFiles, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf,
  FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async,
  FireDAC.Phys, FireDAC.Phys.MSSQL, FireDAC.VCLUI.Wait, FireDAC.Comp.UI,
  FireDAC.Comp.Client, FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf,
  FireDAC.DApt, FireDAC.Comp.DataSet;

type
  TDM = class(TDataModule)
    Conexao: TFDConnection;
    DriverMSSQL: TFDPhysMSSQLDriverLink;
    WaitCursor: TFDGUIxWaitCursor;
    qryEntregas: TFDQuery;
    dsEntregas: TDataSource;
    procedure DataModuleCreate(Sender: TObject);
  private
    FFiltroCliente: string;
    FFiltroSituacao: string;
    FFiltroSoAtrasadas: Boolean;
    procedure ConfigurarConexao;
  public
    procedure FiltrarEntregas(const ACliente, ASituacao: string; ASoAtrasadas: Boolean);
    procedure AtualizarEntregas;
  end;

var
  DM: TDM;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TDM.DataModuleCreate(Sender: TObject);
begin
  ConfigurarConexao;
  Conexao.Connected := True;
  FiltrarEntregas('', '', False);         // abre sem filtro
end;

procedure TDM.ConfigurarConexao;
var
  Ini: TIniFile;
  Usuario: string;
begin
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini');
  try
    Conexao.Params.Clear;
    Conexao.Params.Values['DriverID'] := 'MSSQL';
    Conexao.Params.Values['Server']   := Ini.ReadString('Banco', 'Servidor', 'localhost');
    Conexao.Params.Values['Database'] := Ini.ReadString('Banco', 'Banco', 'TreinoPGL');

    Usuario := Ini.ReadString('Banco', 'Usuario', '');
    if Usuario = '' then
      Conexao.Params.Values['OSAuthent'] := 'Yes'
    else
    begin
      Conexao.Params.Values['User_Name'] := Usuario;
      Conexao.Params.Values['Password']  := Ini.ReadString('Banco', 'Senha', '');
    end;

    if Ini.ReadString('Banco', 'Encrypt', '') <> '' then
      Conexao.Params.Values['Encrypt'] := Ini.ReadString('Banco', 'Encrypt', '');
  finally
    Ini.Free;
  end;
  Conexao.LoginPrompt := False;
end;

{ Monta a consulta só com os filtros preenchidos.
  Cada filtro entra como parâmetro (nunca concatenando o valor no SQL). }
procedure TDM.FiltrarEntregas(const ACliente, ASituacao: string; ASoAtrasadas: Boolean);
begin
  FFiltroCliente := ACliente;
  FFiltroSituacao := ASituacao;
  FFiltroSoAtrasadas := ASoAtrasadas;

  qryEntregas.Close;
  qryEntregas.SQL.Clear;
  qryEntregas.SQL.Add('SELECT e.CodigoRastreio, c.Nome AS Cliente, e.UFDestino AS UF,');
  qryEntregas.SQL.Add('       e.PesoKg, e.ValorFrete, e.PrazoPrevisto, e.DataEntrega,');
  qryEntregas.SQL.Add('       u.Situacao');
  qryEntregas.SQL.Add('FROM dbo.Entrega e');
  qryEntregas.SQL.Add('JOIN dbo.Pedido p  ON p.PedidoId  = e.PedidoId');
  qryEntregas.SQL.Add('JOIN dbo.Cliente c ON c.ClienteId = p.ClienteId');
  qryEntregas.SQL.Add('OUTER APPLY (SELECT TOP 1 ev.Situacao FROM dbo.EventoRastreio ev');
  qryEntregas.SQL.Add('             WHERE ev.EntregaId = e.EntregaId');
  qryEntregas.SQL.Add('             ORDER BY ev.DataEvento DESC) u');
  qryEntregas.SQL.Add('WHERE 1 = 1');            // facilita somar filtros com AND

  if ACliente <> '' then
    qryEntregas.SQL.Add('  AND c.Nome LIKE :Cliente');
  if ASituacao <> '' then
    qryEntregas.SQL.Add('  AND u.Situacao = :Situacao');
  if ASoAtrasadas then
    qryEntregas.SQL.Add('  AND e.DataEntrega IS NULL AND e.PrazoPrevisto < CAST(GETDATE() AS DATE)');

  qryEntregas.SQL.Add('ORDER BY e.EntregaId DESC');

  if ACliente <> '' then
    qryEntregas.ParamByName('Cliente').AsString := '%' + ACliente + '%';
  if ASituacao <> '' then
    qryEntregas.ParamByName('Situacao').AsString := ASituacao;

  qryEntregas.Open;
end;

procedure TDM.AtualizarEntregas;
begin
  FiltrarEntregas(FFiltroCliente, FFiltroSituacao, FFiltroSoAtrasadas);   // mantém o filtro atual
end;

end.
