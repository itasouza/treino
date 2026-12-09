program TesteThread;

uses
  Vcl.Forms,
  uViaCep in '..\..\delphi\uViaCep.pas',
  frmThreadCEP in 'frmThreadCEP.pas' {FormThreadCEP};

{$R *.res}

begin
  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormThreadCEP, FormThreadCEP);
  Application.Run;
end.
