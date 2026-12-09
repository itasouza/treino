program TreinoPGLVCL;
{ Versão com tela (VCL) do treino PGL.
  Reaproveita as units da pasta ..\delphi (modelo, DAO, REST e importação). }

uses
  Vcl.Forms,
  dmConexao in 'dmConexao.pas' {DM: TDataModule},
  frmPrincipal in 'frmPrincipal.pas' {FormPrincipal},
  frmEntrega in 'frmEntrega.pas' {FormEntrega},
  uModelos in '..\delphi\uModelos.pas',
  uEntregaDAO in '..\delphi\uEntregaDAO.pas',
  uViaCep in '..\delphi\uViaCep.pas',
  uImportacaoCSV in '..\delphi\uImportacaoCSV.pas',
  uStatusEntrega in '..\delphi\uStatusEntrega.pas';

{$R *.res}

begin
  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TDM, DM);                       // o DataModule primeiro: a tela usa a conexão
  Application.CreateForm(TFormPrincipal, FormPrincipal);
  Application.Run;
end.
