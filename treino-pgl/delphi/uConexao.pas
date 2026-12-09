unit uConexao;
{ Exercício 2 - Conexão FireDAC com SQL Server.
  Em aplicação VCL, troque FireDAC.ConsoleUI.Wait por FireDAC.VCLUI.Wait. }

interface

uses
  FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Stan.Async, FireDAC.DApt,
  FireDAC.Phys.MSSQL, FireDAC.ConsoleUI.Wait, FireDAC.Stan.Intf;

function CriarConexao(const AServidor, ABanco: string;
  const AUsuario: string = ''; const ASenha: string = ''): TFDConnection;

implementation

function CriarConexao(const AServidor, ABanco, AUsuario, ASenha: string): TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  try
    Result.DriverName := 'MSSQL';
    Result.Params.Values['Server']   := AServidor;
    Result.Params.Values['Database'] := ABanco;
    if AUsuario = '' then
      Result.Params.Values['OSAuthent'] := 'Yes'        // autenticação do Windows
    else
    begin
      Result.Params.Values['User_Name'] := AUsuario;
      Result.Params.Values['Password']  := ASenha;      // em produção: não deixe senha no código
    end;
    Result.LoginPrompt := False;
    Result.Connected := True;
  except
    Result.Free;      // se falhar, não vaza o objeto
    raise;
  end;
end;

end.
