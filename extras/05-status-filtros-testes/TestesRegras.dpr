program TestesRegras;
{ Projeto de testes DUnitX (console). Rode com F9: cada teste aparece
  como Passed ou Failed. }

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

uses
  System.SysUtils,
  DUnitX.Loggers.Console,
  DUnitX.TestFramework,
  uModelos in '..\..\delphi\uModelos.pas',
  uStatusEntrega in '..\..\delphi\uStatusEntrega.pas',
  uTestesRegras in 'uTestesRegras.pas';

var
  Runner: ITestRunner;
  Resultados: IRunResults;
begin
  ReportMemoryLeaksOnShutdown := True;
  try
    TDUnitX.CheckCommandLine;
    Runner := TDUnitX.CreateRunner;
    Runner.UseRTTI := True;
    Runner.AddLogger(TDUnitXConsoleLogger.Create(True));
    Resultados := Runner.Execute;
    if not Resultados.AllPassed then
      System.ExitCode := EXIT_ERRORS;
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
  Write('Enter para sair...');
  Readln;
end.
