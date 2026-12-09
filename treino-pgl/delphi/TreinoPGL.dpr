program TreinoPGL;
{ Exercício 6 - Juntando tudo num programa de console.
  Abra no Delphi 10 Seattle, ajuste o servidor e rode os scripts SQL antes. }

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, FireDAC.Comp.Client,
  uModelos in 'uModelos.pas',
  uConexao in 'uConexao.pas',
  uEntregaDAO in 'uEntregaDAO.pas',
  uViaCep in 'uViaCep.pas',
  uImportacaoCSV in 'uImportacaoCSV.pas';

var
  Conexao: TFDConnection;
  DAO: TEntregaDAO;
  Entrega: TEntrega;
  Endereco: TEndereco;
  Frete: IFreteCalculadora;
begin
  ReportMemoryLeaksOnShutdown := True;   // mostra no fim se algo não foi liberado
  Conexao := nil;
  DAO := nil;
  Entrega := nil;
  try
    try
      // 1) REST: consulta o CEP de destino
      Endereco := ConsultarCEP('04583110');
      Writeln(Format('CEP %s: %s, %s - %s/%s',
        [Endereco.CEP, Endereco.Logradouro, Endereco.Bairro, Endereco.Cidade, Endereco.UF]));

      // 2) OO: cria a entrega e calcula o frete com duas estratégias
      Entrega := TEntrega.Create(0, 'PGL0000099BR', Endereco.CEP, Endereco.UF, 7.5);
      Frete := TFretePadrao.Create;
      Entrega.CalcularFrete(Frete);
      Writeln(Entrega.Descricao, ' | padrão: ', CurrToStrF(Entrega.ValorFrete, ffCurrency, 2));
      Frete := TFreteExpresso.Create;
      Entrega.CalcularFrete(Frete);
      Writeln('Expresso: ', CurrToStrF(Entrega.ValorFrete, ffCurrency, 2),
        ' em ', Frete.PrazoDias(Entrega.UF), ' dia(s)');

      // 3) Banco: expede o pedido 5 (grava entrega + evento + status, em transação)
      Conexao := CriarConexao('localhost', 'TreinoPGL');
      DAO := TEntregaDAO.Create(Conexao);
      DAO.ExpedirPedido(5, Entrega);
      Writeln('Situação: ', DAO.UltimaSituacao(Entrega.CodigoRastreio));

      // 4) Procedure: registra a entrega
      DAO.RegistrarEvento(Entrega.CodigoRastreio, 'ENTREGUE', 'São Paulo/SP');
      Writeln('Situação: ', DAO.UltimaSituacao(Entrega.CodigoRastreio));

      // 5) Importação em massa (crie o arquivo de exemplo antes)
      if FileExists('entregas.csv') then
        Writeln('Importadas: ', ImportarEntregasCSV(Conexao, 'entregas.csv'));
    except
      on E: Exception do
        Writeln(E.ClassName, ': ', E.Message);
    end;
  finally
    // Free x FreeAndNil: aqui as variáveis não são mais usadas, então Free basta
    DAO.Free;
    Entrega.Free;
    Conexao.Free;
  end;
  Write('Enter para sair...');
  Readln;
end.
