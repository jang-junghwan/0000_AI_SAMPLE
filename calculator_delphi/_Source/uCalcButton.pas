unit uCalcButton;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Classes,
  Vcl.Controls, Vcl.Graphics;

type
  TButtonKind = (bkNumber, bkOperator, bkFunction, bkEquals, bkMemory);

  TCalcButton = class(TCustomControl)
  private
    FButtonKind: TButtonKind;
    FIsHovered:  Boolean;
    FIsPressed:  Boolean;

    function GetBaseColor: TColor;
    function GetHoverColor: TColor;
    function GetPressColor: TColor;
    function GetTextColor: TColor;
    function GetButtonFontSize: Integer;

    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property ButtonKind: TButtonKind read FButtonKind write FButtonKind;
    property Caption;
    property Enabled;
    property OnClick;
  end;

implementation

// Delphi TColor = $00BBGGRR (BGR 역순)
const
  CLR_BTN_NUMBER        = $00FFFFFF;  // #FFFFFF
  CLR_BTN_NUMBER_HOVER  = $00E5E5E5;  // #E5E5E5
  CLR_BTN_NUMBER_PRESS  = $00CCCCCC;  // #CCCCCC
  CLR_BTN_OPERATOR      = $00E8E8E8;  // #E8E8E8
  CLR_BTN_OPERATOR_HOVER= $00D0D0D0;  // #D0D0D0
  CLR_BTN_OPERATOR_PRESS= $00B8B8B8;  // #B8B8B8
  CLR_BTN_EQUALS        = $00D47800;  // #0078D4 파란색
  CLR_BTN_EQUALS_HOVER  = $00BE6E10;  // #106EBE
  CLR_BTN_EQUALS_PRESS  = $00965C00;  // #005C96
  CLR_BTN_MEMORY        = $00F3F3F3;  // #F3F3F3
  CLR_BTN_MEMORY_HOVER  = $00E0E0E0;
  CLR_TEXT_PRIMARY      = $00000000;  // #000000
  CLR_TEXT_EQUALS       = $00FFFFFF;  // #FFFFFF
  CLR_TEXT_DISABLED     = $00AAAAAA;  // #AAAAAA

constructor TCalcButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FButtonKind := bkNumber;
  FIsHovered  := False;
  FIsPressed  := False;
  TabStop     := True;
end;

function TCalcButton.GetBaseColor: TColor;
begin
  case FButtonKind of
    bkNumber:            Result := CLR_BTN_NUMBER;
    bkOperator:          Result := CLR_BTN_OPERATOR;
    bkFunction:          Result := CLR_BTN_OPERATOR;
    bkEquals:            Result := CLR_BTN_EQUALS;
    bkMemory:            Result := CLR_BTN_MEMORY;
  else
    Result := CLR_BTN_NUMBER;
  end;
end;

function TCalcButton.GetHoverColor: TColor;
begin
  case FButtonKind of
    bkNumber:   Result := CLR_BTN_NUMBER_HOVER;
    bkOperator,
    bkFunction: Result := CLR_BTN_OPERATOR_HOVER;
    bkEquals:   Result := CLR_BTN_EQUALS_HOVER;
    bkMemory:   Result := CLR_BTN_MEMORY_HOVER;
  else
    Result := CLR_BTN_NUMBER_HOVER;
  end;
end;

function TCalcButton.GetPressColor: TColor;
begin
  case FButtonKind of
    bkNumber:   Result := CLR_BTN_NUMBER_PRESS;
    bkOperator,
    bkFunction: Result := CLR_BTN_OPERATOR_PRESS;
    bkEquals:   Result := CLR_BTN_EQUALS_PRESS;
    bkMemory:   Result := CLR_BTN_MEMORY_HOVER;
  else
    Result := CLR_BTN_NUMBER_PRESS;
  end;
end;

function TCalcButton.GetTextColor: TColor;
begin
  if not Enabled then
    Result := CLR_TEXT_DISABLED
  else if FButtonKind = bkEquals then
    Result := CLR_TEXT_EQUALS
  else
    Result := CLR_TEXT_PRIMARY;
end;

function TCalcButton.GetButtonFontSize: Integer;
begin
  case FButtonKind of
    bkMemory:   Result := 13;
    bkOperator: Result := 18;
    bkEquals:   Result := 20;
  else
    Result := 16;
  end;
end;

procedure TCalcButton.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;  // 깜빡임 방지
end;

procedure TCalcButton.Paint;
var
  R: TRect;
  BgColor: TColor;
  TxtRect: TRect;
begin
  R := ClientRect;

  if not Enabled then
    BgColor := GetBaseColor
  else if FIsPressed then
    BgColor := GetPressColor
  else if FIsHovered then
    BgColor := GetHoverColor
  else
    BgColor := GetBaseColor;

  Canvas.Brush.Color := BgColor;
  Canvas.Pen.Color   := BgColor;
  Canvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, 8, 8);  // 4px radius

  // 텍스트
  Canvas.Font.Name  := 'Segoe UI';
  Canvas.Font.Size  := GetButtonFontSize;
  Canvas.Font.Color := GetTextColor;
  Canvas.Font.Style := [];
  Canvas.Brush.Style := bsClear;

  TxtRect := R;
  DrawText(Canvas.Handle, PChar(Caption), -1, TxtRect,
           DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

procedure TCalcButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FIsPressed := True;
    Invalidate;
  end;
  inherited;
end;

procedure TCalcButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FIsPressed := False;
    Invalidate;
  end;
  inherited;
end;

procedure TCalcButton.CMMouseEnter(var Message: TMessage);
begin
  FIsHovered := True;
  Invalidate;
end;

procedure TCalcButton.CMMouseLeave(var Message: TMessage);
begin
  FIsHovered := False;
  FIsPressed := False;
  Invalidate;
end;

end.
