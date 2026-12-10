unit untDataModuloTreino;
{ DataModule único: conexão e todos os datasets do treino.
  Lê o banco do config.ini ao lado do executável. }

interface

uses
  System.SysUtils, System.Classes, System.IniFiles, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf,
  FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async,
  FireDAC.Phys, FireDAC.Phys.ODBCBase, FireDAC.Phys.MSSQL, FireDAC.Phys.MSSQLDef,
  FireDAC.VCLUI.Wait, FireDAC.Comp.UI, FireDAC.Comp.Client, FireDAC.Stan.Param,
  FireDAC.DatS, FireDAC.DApt.Intf, FireDAC.DApt, FireDAC.Comp.DataSet,
  Datasnap.Provider, Datasnap.DBClient, MidasLib;

type
  TdtmTreino = class(TDataModule)
    cnx: TFDConnection;
    FDPhysMSSQLDriverLink1: TFDPhysMSSQLDriverLink;
    FDGUIxWaitCursor1: TFDGUIxWaitCursor;
    QryEntregaListagem: TFDQuery;
    dspEntregaListagem: TDataSetProvider;
    cdsEntregaListagem: TClientDataSet;
    cdsEntregaListagemEntregaId: TAutoIncField;
    cdsEntregaListagemCodigoRastreio: TStringField;
    cdsEntregaListagemCliente: TStringField;
    cdsEntregaListagemUF: TStringField;
    cdsEntregaListagemPesoKg: TBCDField;
    cdsEntregaListagemValorFrete: TBCDField;
    cdsEntregaListagemPrazoPrevisto: TDateField;
    cdsEntregaListagemDataEntrega: TDateField;
    cdsEntregaListagemSituacao: TStringField;
    QryEntrega: TFDQuery;
    dspEntrega: TDataSetProvider;
    cdsEntregaCadastro: TClientDataSet;
    cdsEntregaCadastroEntregaId: TAutoIncField;
    cdsEntregaCadastroPedidoId: TIntegerField;
    cdsEntregaCadastroCodigoRastreio: TStringField;
    cdsEntregaCadastroCEPDestino: TStringField;
    cdsEntregaCadastroUFDestino: TStringField;
    cdsEntregaCadastroPesoKg: TBCDField;
    cdsEntregaCadastroValorFrete: TBCDField;
    cdsEntregaCadastroPrazoPrevisto: TDateField;
    cdsEntregaCadastroDataEntrega: TDateField;
    QryPedidoAberto: TFDQuery;
    dspPedidoAberto: TDataSetProvider;
    cdsPedidoAberto: TClientDataSet;
    cdsPedidoAbertoPedidoId: TAutoIncField;
    cdsPedidoAbertoDescricao: TStringField;
    spRegistrarEvento: TFDStoredProc;
    qryImportaEntrega: TFDQuery;
    procedure DataModuleCreate(Sender: TObject);
    procedure cdsEntregaCadastroReconcileError(DataSet: TCustomClientDataSet;
      E: EReconcileError; UpdateKind: TUpdateKind; var Action: TReconcileAction);
  private
    OperationError: string;   //mensagem do OnReconcileError
    procedure ConfigurarConexao;
    procedure AplicarEntrega;
  public
    procedure GravarEntrega(Novo: Boolean);
    procedure ExcluirEntrega;
    procedure AvancarStatus(const Codigo, Situacao: string);
    function ImportarCSV(const Arquivo: string): Integer;
  end;

var
  dtmTreino: TdtmTreino;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TdtmTreino.DataModuleCreate(Sender: TObject);
begin
  ConfigurarConexao;
  cnx.Connected := True;
end;

procedure TdtmTreino.ConfigurarConexao;
var
  Ini: TIniFile;
  Usuario: string;
begin
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini');
  try
    cnx.Params.Clear;
    cnx.Params.Values['DriverID'] := 'MSSQL';
    cnx.Params.Values['Server']   := Ini.ReadString('Banco', 'Servidor', 'localhost');
    cnx.Params.Values['Database'] := Ini.ReadString('Banco', 'Banco', 'TreinoPGL');

    Usuario := Ini.ReadString('Banco', 'Usuario', '');
    if Usuario = '' then
      cnx.Params.Values['OSAuthent'] := 'Yes'   //autenticação do Windows
    else
    begin
      cnx.Params.Values['User_Name'] := Usuario;
      cnx.Params.Values['Password']  := Ini.ReadString('Banco', 'Senha', '');
    end;

    if Ini.ReadString('Banco', 'Encrypt', '') <> '' then
      cnx.Params.Values['Encrypt'] := Ini.ReadString('Banco', 'Encrypt', '');
  finally
    Ini.Free;
  end;
end;

procedure TdtmTreino.cdsEntregaCadastroReconcileError(DataSet: TCustomClientDataSet;
  E: EReconcileError; UpdateKind: TUpdateKind; var Action: TReconcileAction);
begin
  OperationError := E.Message;
end;

//manda o que está no cdsEntregaCadastro para o banco
procedure TdtmTreino.AplicarEntrega;
begin
  OperationError := '';
  cdsEntregaCadastro.ApplyUpdates(0);
  if OperationError <> '' then
    raise Exception.Create(OperationError);
end;

{ Grava a entrega. Se for nova, também cria o evento POSTADO e passa o
  pedido para EXPEDIDO. Tudo numa transação: ou grava tudo, ou nada. }
procedure TdtmTreino.GravarEntrega(Novo: Boolean);
var
  Codigo: string;
  PedidoId, EntregaId: Integer;
begin
  Codigo   := cdsEntregaCadastroCodigoRastreio.AsString;
  PedidoId := cdsEntregaCadastroPedidoId.AsInteger;

  cnx.StartTransaction;
  try
    cdsEntregaCadastro.Post;
    AplicarEntrega;

    if Novo then
    begin
      EntregaId := cnx.ExecSQLScalar(
        'SELECT EntregaId FROM dbo.Entrega WHERE CodigoRastreio = :C', [Codigo]);
      cnx.ExecSQL(
        'INSERT INTO dbo.EventoRastreio (EntregaId, Situacao, Local) ' +
        'VALUES (:Id, ''POSTADO'', ''Centro de distribuição'')', [EntregaId]);
      cnx.ExecSQL('UPDATE dbo.Pedido SET Status = ''EXPEDIDO'' WHERE PedidoId = :P', [PedidoId]);
    end;

    cnx.Commit;
  except
    cnx.Rollback;
    cdsEntregaCadastro.CancelUpdates;   //descarta o que ficou no cds
    raise;
  end;
end;

//apaga os eventos (filhos) e depois a entrega, numa transação
procedure TdtmTreino.ExcluirEntrega;
var
  EntregaId: Integer;
begin
  EntregaId := cdsEntregaCadastroEntregaId.AsInteger;

  cnx.StartTransaction;
  try
    cnx.ExecSQL('DELETE FROM dbo.EventoRastreio WHERE EntregaId = :Id', [EntregaId]);
    cdsEntregaCadastro.Delete;
    AplicarEntrega;
    cnx.Commit;
  except
    cnx.Rollback;
    cdsEntregaCadastro.CancelUpdates;
    raise;
  end;
end;

//a procedure grava o evento e, se for ENTREGUE, fecha entrega e pedido
procedure TdtmTreino.AvancarStatus(const Codigo, Situacao: string);
begin
  spRegistrarEvento.Prepare;   //lê os parâmetros da procedure
  spRegistrarEvento.ParamByName('@CodigoRastreio').AsString := Codigo;
  spRegistrarEvento.ParamByName('@Situacao').AsString       := Situacao;
  spRegistrarEvento.ParamByName('@Local').AsString          := '';
  spRegistrarEvento.ExecProc;
end;

{ Importa o CSV (PedidoId;CodigoRastreio;CEP;UF;PesoKg, com cabeçalho)
  em lotes de 500 linhas (Array DML), numa transação. Devolve a quantidade. }
function TdtmTreino.ImportarCSV(const Arquivo: string): Integer;
const
  TAM_LOTE = 500;
var
  Linhas, Campos: TStringList;
  I, Pos: Integer;
  FS: TFormatSettings;
begin
  Result := 0;
  FS := TFormatSettings.Create;
  FS.DecimalSeparator := ',';   //planilha brasileira

  Linhas := TStringList.Create;
  Campos := TStringList.Create;
  try
    Linhas.LoadFromFile(Arquivo, TEncoding.UTF8);
    Campos.StrictDelimiter := True;
    Campos.Delimiter := ';';
    qryImportaEntrega.Params.ArraySize := TAM_LOTE;

    cnx.StartTransaction;
    try
      Pos := 0;
      for I := 1 to Linhas.Count - 1 do   //linha 0 = cabeçalho
      begin
        if Trim(Linhas[I]) = '' then
          Continue;
        Campos.DelimitedText := Linhas[I];
        if Campos.Count < 5 then
          raise Exception.CreateFmt('Linha %d com colunas faltando: %s', [I + 1, Linhas[I]]);

        qryImportaEntrega.ParamByName('PedidoId').AsIntegers[Pos] := StrToInt(Campos[0]);
        qryImportaEntrega.ParamByName('Codigo').AsStrings[Pos]    := Trim(Campos[1]);
        qryImportaEntrega.ParamByName('CEP').AsStrings[Pos]       := StringReplace(Campos[2], '-', '', [rfReplaceAll]);
        qryImportaEntrega.ParamByName('UF').AsStrings[Pos]        := UpperCase(Trim(Campos[3]));
        qryImportaEntrega.ParamByName('Peso').AsFloats[Pos]       := StrToFloat(Campos[4], FS);
        Inc(Pos);
        Inc(Result);

        if Pos = TAM_LOTE then
        begin
          qryImportaEntrega.Execute(Pos, 0);   //envia o lote de uma vez
          Pos := 0;
        end;
      end;

      if Pos > 0 then
        qryImportaEntrega.Execute(Pos, 0);
      cnx.Commit;
    except
      cnx.Rollback;   //erro em qualquer linha desfaz a importação inteira
      raise;
    end;
  finally
    Campos.Free;
    Linhas.Free;
  end;
end;

end.
