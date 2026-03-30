program calculator_delphi;

uses
  Vcl.Forms,
  uMainForm      in '_Source\uMainForm.pas'      {MainForm},
  uCalcEngine    in '_Source\uCalcEngine.pas',
  uCalcButton    in '_Source\uCalcButton.pas',
  uCalcDisplay   in '_Source\uCalcDisplay.pas',
  uMemoryManager in '_Source\uMemoryManager.pas',
  uHistoryManager in '_Source\uHistoryManager.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := #$ACC4#$C0B0#$AE30;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
