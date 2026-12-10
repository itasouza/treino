program ODelphi;

uses
  Vcl.Forms,
  uDadosEmbutidos in 'uDadosEmbutidos.pas',
  uConfig in 'uConfig.pas',
  uIAClient in 'uIAClient.pas',
  uMarkdownView in 'uMarkdownView.pas',
  uChatForm in 'uChatForm.pas' {frmChat};

{$R *.res}

begin
  // "ODelphi.exe /gerardados" só regrava a uDadosEmbutidos.pas e sai
  if TAppConfig.TratarGerarDados then
    Exit;

  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmChat, frmChat);
  Application.Run;
end.
