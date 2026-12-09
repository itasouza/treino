program TreinoPGLPadrao;
{ Treino PGL reescrito no padrão do ProjetoSistemaCilindros:
  DataModule único (Query -> Provider -> ClientDataSet) e telas simples. }

uses
  Vcl.Forms,
  untDataModuloTreino in 'untDataModuloTreino.pas' {dtmTreino: TDataModule},
  untEntregaListagem in 'untEntregaListagem.pas' {frmEntregaListagem},
  untEntregaCadastro in 'untEntregaCadastro.pas' {frmEntregaCadastro},
  untEnum in 'untEnum.pas',
  untFuncoes in 'untFuncoes.pas';

{$R *.res}

begin
  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TdtmTreino, dtmTreino);   //o DataModule primeiro: as telas usam a conexão
  Application.CreateForm(TfrmEntregaListagem, frmEntregaListagem);
  Application.Run;
end.
