unit uMainForm;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Classes,
  Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.Graphics,
  uCalcEngine, uCalcButton, uCalcDisplay, uMemoryManager, uHistoryManager;

type
  TButtonDef = record
    Caption:    string;
    Kind:       TButtonKind;
    Row, Col:   Integer;
    Action:     string;
  end;

  TMainForm = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
  private
    // 패널
    pnlTitleBar:     TPanel;
    pnlDisplay:      TCalcDisplay;
    pnlMemory:       TPanel;
    pnlButtons:      TPanel;
    pnlHistorySlide: TPanel;

    // 제목바 컨트롤
    lblHamburger:    TLabel;
    lblTitle:        TLabel;
    lblHistory:      TLabel;

    // 메모리 버튼
    btnMC, btnMR, btnMAdd, btnMSub, btnMS, btnMv: TCalcButton;

    // 계산 버튼 배열
    FCalcButtons: array of TCalcButton;

    // 엔진 및 매니저
    FEngine:  TCalcEngine;
    FMemory:  TMemoryManager;
    FHistory: THistoryManager;

    procedure BuildTitleBar;
    procedure BuildMemoryBar;
    procedure BuildButtonGrid;
    procedure HandleCalcButton(Sender: TObject);
    procedure HandleMemoryButton(Sender: TObject);
    procedure OnEngineDisplayChanged(Sender: TObject);
    procedure OnEngineExpressionChanged(Sender: TObject);
    procedure UpdateMemoryButtons;
    procedure lblHistoryClick(Sender: TObject);
    procedure lblHamburgerClick(Sender: TObject);
  public
    { Public declarations }
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

const
  CLR_BG = $00F3F3F3;

  // 특수문자: ⌫=#$232B  ¹=#$00B9  ²=#$00B2  √=#$221A  ÷=#$00F7  ×=#$00D7  −=#$2212
  BUTTON_DEFS: array[0..23] of TButtonDef = (
    // 행 0 - 기능
    (Caption:'%';                              Kind:bkFunction; Row:0; Col:0; Action:'func_pct'),
    (Caption:'CE';                             Kind:bkFunction; Row:0; Col:1; Action:'func_ce'),
    (Caption:'C';                              Kind:bkFunction; Row:0; Col:2; Action:'func_c'),
    (Caption:#$232B;                           Kind:bkFunction; Row:0; Col:3; Action:'func_back'),
    // 행 1 - 수학
    (Caption:#$00B9+'/x';                      Kind:bkFunction; Row:1; Col:0; Action:'func_recip'),
    (Caption:'x'+#$00B2;                       Kind:bkFunction; Row:1; Col:1; Action:'func_sq'),
    (Caption:#$00B2+#$221A+'x';               Kind:bkFunction; Row:1; Col:2; Action:'func_sqrt'),
    (Caption:#$00F7;                           Kind:bkOperator; Row:1; Col:3; Action:'op_div'),
    // 행 2
    (Caption:'7'; Kind:bkNumber;   Row:2; Col:0; Action:'digit_7'),
    (Caption:'8'; Kind:bkNumber;   Row:2; Col:1; Action:'digit_8'),
    (Caption:'9'; Kind:bkNumber;   Row:2; Col:2; Action:'digit_9'),
    (Caption:#$00D7;               Kind:bkOperator; Row:2; Col:3; Action:'op_mul'),
    // 행 3
    (Caption:'4'; Kind:bkNumber;   Row:3; Col:0; Action:'digit_4'),
    (Caption:'5'; Kind:bkNumber;   Row:3; Col:1; Action:'digit_5'),
    (Caption:'6'; Kind:bkNumber;   Row:3; Col:2; Action:'digit_6'),
    (Caption:#$2212;               Kind:bkOperator; Row:3; Col:3; Action:'op_sub'),
    // 행 4
    (Caption:'1'; Kind:bkNumber;   Row:4; Col:0; Action:'digit_1'),
    (Caption:'2'; Kind:bkNumber;   Row:4; Col:1; Action:'digit_2'),
    (Caption:'3'; Kind:bkNumber;   Row:4; Col:2; Action:'digit_3'),
    (Caption:'+'; Kind:bkOperator; Row:4; Col:3; Action:'op_add'),
    // 행 5
    (Caption:'+/'+#$2212;          Kind:bkFunction; Row:5; Col:0; Action:'func_neg'),
    (Caption:'0';                  Kind:bkNumber;   Row:5; Col:1; Action:'digit_0'),
    (Caption:'.';                  Kind:bkNumber;   Row:5; Col:2; Action:'digit_dot'),
    (Caption:'=';                  Kind:bkEquals;   Row:5; Col:3; Action:'calc')
  );

procedure TMainForm.FormCreate(Sender: TObject);
begin
  Caption    := #$ACC4#$C0B0#$AE30;
  Color      := CLR_BG;
  Font.Name  := 'Segoe UI';
  KeyPreview := True;
  Constraints.MinWidth  := 260;
  Constraints.MinHeight := 460;
  ClientWidth  := 320;
  ClientHeight := 500;

  FEngine  := TCalcEngine.Create;
  FMemory  := TMemoryManager.Create;
  FHistory := THistoryManager.Create;

  FEngine.OnDisplayChanged    := OnEngineDisplayChanged;
  FEngine.OnExpressionChanged := OnEngineExpressionChanged;

  BuildTitleBar;
  BuildMemoryBar;

  // 디스플레이 패널
  pnlDisplay := TCalcDisplay.Create(Self);
  pnlDisplay.Parent := Self;
  pnlDisplay.Align  := alTop;
  pnlDisplay.Height := 120;

  BuildButtonGrid;

  // 히스토리 슬라이드 패널 (초기 숨김)
  pnlHistorySlide := TPanel.Create(Self);
  pnlHistorySlide.Parent  := Self;
  pnlHistorySlide.Align   := alRight;
  pnlHistorySlide.Width   := 0;
  pnlHistorySlide.Color   := $00FFFFFF;
  pnlHistorySlide.BevelOuter := bvNone;

  UpdateMemoryButtons;
  OnEngineDisplayChanged(Self);
  OnEngineExpressionChanged(Self);
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  FEngine.Free;
  FMemory.Free;
  FHistory.Free;
end;

procedure TMainForm.BuildTitleBar;
begin
  pnlTitleBar := TPanel.Create(Self);
  pnlTitleBar.Parent     := Self;
  pnlTitleBar.Align      := alTop;
  pnlTitleBar.Height     := 48;
  pnlTitleBar.Color      := CLR_BG;
  pnlTitleBar.BevelOuter := bvNone;

  lblHamburger := TLabel.Create(Self);
  lblHamburger.Parent    := pnlTitleBar;
  lblHamburger.Caption   := #$2630;
  lblHamburger.Font.Size := 16;
  lblHamburger.Left      := 12;
  lblHamburger.Top       := 12;
  lblHamburger.Cursor    := crHandPoint;
  lblHamburger.OnClick   := lblHamburgerClick;

  lblTitle := TLabel.Create(Self);
  lblTitle.Parent     := pnlTitleBar;
  lblTitle.Caption    := #$D45C#$C900;
  lblTitle.Font.Size  := 14;
  lblTitle.Font.Style := [fsBold];
  lblTitle.Left       := 44;
  lblTitle.Top        := 13;

  lblHistory := TLabel.Create(Self);
  lblHistory.Parent    := pnlTitleBar;
  lblHistory.Caption   := #$21BA;
  lblHistory.Font.Size := 16;
  lblHistory.Align     := alRight;
  lblHistory.Alignment := taRightJustify;
  lblHistory.Width     := 36;
  lblHistory.Top       := 12;
  lblHistory.Cursor    := crHandPoint;
  lblHistory.OnClick   := lblHistoryClick;
end;

procedure TMainForm.BuildMemoryBar;
  procedure MakeMemBtn(var Btn: TCalcButton; const ACaption, AAction: string; ALeft: Integer);
  begin
    Btn := TCalcButton.Create(Self);
    Btn.Parent     := pnlMemory;
    Btn.ButtonKind := bkMemory;
    Btn.Caption    := ACaption;
    Btn.Tag        := NativeInt(PChar(AAction)); // action 임시 저장
    Btn.Height     := 40;
    Btn.Top        := 2;
    Btn.Left       := ALeft;
    Btn.OnClick    := HandleMemoryButton;
  end;
begin
  pnlMemory := TPanel.Create(Self);
  pnlMemory.Parent     := Self;
  pnlMemory.Align      := alTop;
  pnlMemory.Height     := 44;
  pnlMemory.Color      := CLR_BG;
  pnlMemory.BevelOuter := bvNone;

  MakeMemBtn(btnMC,   'MC',  'mc',  0);
  MakeMemBtn(btnMR,   'MR',  'mr',  0);
  MakeMemBtn(btnMAdd, 'M+',  'm+',  0);
  MakeMemBtn(btnMSub, 'M-',  'm-',  0);
  MakeMemBtn(btnMS,   'MS',  'ms',  0);
  MakeMemBtn(btnMv,   'Mv',  'mv',  0);
end;

procedure TMainForm.BuildButtonGrid;
var
  I: Integer;
  Btn: TCalcButton;
begin
  pnlButtons := TPanel.Create(Self);
  pnlButtons.Parent     := Self;
  pnlButtons.Align      := alClient;
  pnlButtons.Color      := CLR_BG;
  pnlButtons.BevelOuter := bvNone;

  SetLength(FCalcButtons, Length(BUTTON_DEFS));

  for I := 0 to High(BUTTON_DEFS) do
  begin
    Btn := TCalcButton.Create(Self);
    Btn.Parent     := pnlButtons;
    Btn.ButtonKind := BUTTON_DEFS[I].Kind;
    Btn.Caption    := BUTTON_DEFS[I].Caption;
    Btn.Tag        := I;
    Btn.OnClick    := HandleCalcButton;
    FCalcButtons[I] := Btn;
  end;

  FormResize(Self);
end;

procedure TMainForm.FormResize(Sender: TObject);
var
  I, BtnW, BtnH, MemBtnW: Integer;
begin
  if not Assigned(pnlButtons) then Exit;

  BtnW := pnlButtons.Width  div 4;
  BtnH := pnlButtons.Height div 6;

  for I := 0 to High(FCalcButtons) do
  begin
    FCalcButtons[I].Left   := BUTTON_DEFS[I].Col * BtnW + 1;
    FCalcButtons[I].Top    := BUTTON_DEFS[I].Row * BtnH + 1;
    FCalcButtons[I].Width  := BtnW - 2;
    FCalcButtons[I].Height := BtnH - 2;
  end;

  // 메모리 버튼 균등 배치
  if Assigned(pnlMemory) then
  begin
    MemBtnW := pnlMemory.Width div 6;
    btnMC.Left   := MemBtnW * 0 + 1; btnMC.Width   := MemBtnW - 2;
    btnMR.Left   := MemBtnW * 1 + 1; btnMR.Width   := MemBtnW - 2;
    btnMAdd.Left := MemBtnW * 2 + 1; btnMAdd.Width := MemBtnW - 2;
    btnMSub.Left := MemBtnW * 3 + 1; btnMSub.Width := MemBtnW - 2;
    btnMS.Left   := MemBtnW * 4 + 1; btnMS.Width   := MemBtnW - 2;
    btnMv.Left   := MemBtnW * 5 + 1; btnMv.Width   := MemBtnW - 2;
  end;
end;

procedure TMainForm.HandleCalcButton(Sender: TObject);
var
  Idx: Integer;
  Action: string;
begin
  Idx    := (Sender as TCalcButton).Tag;
  Action := BUTTON_DEFS[Idx].Action;

  if Action.StartsWith('digit_') then
  begin
    if Action = 'digit_dot' then
      FEngine.InputDecimalPoint
    else
      FEngine.InputDigit(Action.Substring(6));
  end
  else if Action.StartsWith('op_') then
  begin
    if Action = 'op_add'  then FEngine.InputOperator(opAdd)
    else if Action = 'op_sub'  then FEngine.InputOperator(opSubtract)
    else if Action = 'op_mul'  then FEngine.InputOperator(opMultiply)
    else if Action = 'op_div'  then FEngine.InputOperator(opDivide);
  end
  else if Action = 'calc'        then
  begin
    FHistory.AddEntry(FEngine.ExpressionText, FEngine.DisplayValue);
    FEngine.Calculate;
  end
  else if Action = 'func_pct'    then FEngine.ApplyPercent
  else if Action = 'func_ce'     then FEngine.ClearEntry
  else if Action = 'func_c'      then FEngine.ClearAll
  else if Action = 'func_back'   then FEngine.Backspace
  else if Action = 'func_recip'  then FEngine.ApplyReciprocal
  else if Action = 'func_sq'     then FEngine.ApplySquare
  else if Action = 'func_sqrt'   then FEngine.ApplySqrt
  else if Action = 'func_neg'    then FEngine.ApplyNegate;
end;

procedure TMainForm.HandleMemoryButton(Sender: TObject);
var
  Btn: TCalcButton;
  CurVal: Extended;
  FS: TFormatSettings;
begin
  Btn := Sender as TCalcButton;
  FS := TFormatSettings.Create;
  FS.DecimalSeparator := '.';
  if not TryStrToFloat(FEngine.DisplayValue, CurVal, FS) then
    CurVal := 0;

  if Btn = btnMC   then FMemory.MemoryClear
  else if Btn = btnMR   then
  begin
    // 메모리 값을 표시로 불러오기
    FEngine.ClearEntry;
    FEngine.InputDigit(FloatToStr(FMemory.MemoryRecall, FS));
  end
  else if Btn = btnMAdd then FMemory.MemoryAdd(CurVal)
  else if Btn = btnMSub then FMemory.MemorySubtract(CurVal)
  else if Btn = btnMS   then FMemory.MemoryStore(CurVal);

  UpdateMemoryButtons;
end;

procedure TMainForm.OnEngineDisplayChanged(Sender: TObject);
begin
  if Assigned(pnlDisplay) then
    pnlDisplay.SetValue(FEngine.DisplayValue);
end;

procedure TMainForm.OnEngineExpressionChanged(Sender: TObject);
begin
  if Assigned(pnlDisplay) then
    pnlDisplay.SetExpression(FEngine.ExpressionText);
end;

procedure TMainForm.UpdateMemoryButtons;
begin
  btnMC.Enabled := FMemory.HasMemory;
  btnMR.Enabled := FMemory.HasMemory;
  btnMv.Enabled := FMemory.CanShowList;
  btnMC.Invalidate;
  btnMR.Invalidate;
  btnMv.Invalidate;
end;

procedure TMainForm.lblHistoryClick(Sender: TObject);
begin
  if pnlHistorySlide.Width = 0 then
    pnlHistorySlide.Width := 220
  else
    pnlHistorySlide.Width := 0;
end;

procedure TMainForm.lblHamburgerClick(Sender: TObject);
begin
  // 메뉴 확장 (표준 모드 고정)
end;

procedure TMainForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  // 비출력 특수키만 처리 (출력 가능한 문자는 FormKeyPress에서 처리)
  case Key of
    VK_RETURN: begin FHistory.AddEntry(FEngine.ExpressionText, FEngine.DisplayValue); FEngine.Calculate; end;
    VK_ESCAPE: FEngine.ClearAll;
    VK_DELETE: FEngine.ClearEntry;
    VK_BACK:   FEngine.Backspace;
    VK_F9:     FEngine.ApplyNegate;
  end;
end;

procedure TMainForm.FormKeyPress(Sender: TObject; var Key: Char);
begin
  // 출력 가능한 문자 처리 (VK 코드 충돌 없음)
  case Key of
    '0'..'9': FEngine.InputDigit(Key);
    '+': FEngine.InputOperator(opAdd);
    '-': FEngine.InputOperator(opSubtract);
    '*': FEngine.InputOperator(opMultiply);
    '/': FEngine.InputOperator(opDivide);
    '%': FEngine.ApplyPercent;
    'r', 'R': FEngine.ApplyReciprocal;
    '@': FEngine.ApplySqrt;
    'q', 'Q': FEngine.ApplySquare;
    '.', ',': FEngine.InputDecimalPoint;
    '=': begin FHistory.AddEntry(FEngine.ExpressionText, FEngine.DisplayValue); FEngine.Calculate; end;
  end;
end;

end.
