unit uCalcDisplay;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Classes,
  Vcl.Controls, Vcl.Graphics;

type
  TCalcDisplay = class(TCustomControl)
  private
    FExpressionText: string;
    FValueText: string;

    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    function CalcValueFontSize(const S: string): Integer;
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;

    procedure SetExpression(const AText: string);
    procedure SetValue(const AText: string);

    property ExpressionText: string read FExpressionText;
    property ValueText: string read FValueText;
  end;

implementation

const
  CLR_BG_DISPLAY   = $00F3F3F3;  // #F3F3F3
  CLR_TEXT_PRIMARY = $00000000;  // #000000
  CLR_TEXT_EXPR    = $00666666;  // #666666

constructor TCalcDisplay.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FExpressionText := '';
  FValueText      := '0';
end;

procedure TCalcDisplay.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

function TCalcDisplay.CalcValueFontSize(const S: string): Integer;
var
  Len: Integer;
begin
  // 쉼표 제외한 실제 자릿수 기준
  Len := Length(S);
  if Len <= 6  then Result := 47
  else if Len <= 9  then Result := 35
  else if Len <= 12 then Result := 26
  else                   Result := 20;
end;

procedure TCalcDisplay.SetExpression(const AText: string);
begin
  FExpressionText := AText;
  Invalidate;
end;

procedure TCalcDisplay.SetValue(const AText: string);
begin
  FValueText := AText;
  Invalidate;
end;

procedure TCalcDisplay.Paint;
var
  R, ExprRect, ValRect: TRect;
  ExprHeight: Integer;
begin
  R := ClientRect;

  // 배경
  Canvas.Brush.Color := CLR_BG_DISPLAY;
  Canvas.FillRect(R);

  ExprHeight := 28;

  // 수식 라인 (상단, 소형, 우측 정렬)
  ExprRect := Rect(R.Left + 8, R.Top + 4, R.Right - 8, R.Top + ExprHeight + 4);
  Canvas.Font.Name  := 'Segoe UI';
  Canvas.Font.Size  := 14;
  Canvas.Font.Color := CLR_TEXT_EXPR;
  Canvas.Font.Style := [];
  Canvas.Brush.Style := bsClear;
  DrawText(Canvas.Handle, PChar(FExpressionText), -1, ExprRect,
           DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);

  // 숫자 라인 (하단, 대형, 우측 정렬)
  ValRect := Rect(R.Left + 8, R.Top + ExprHeight + 4, R.Right - 8, R.Bottom - 4);
  Canvas.Font.Name  := 'Segoe UI';
  Canvas.Font.Size  := CalcValueFontSize(FValueText);
  Canvas.Font.Color := CLR_TEXT_PRIMARY;
  Canvas.Font.Style := [];
  Canvas.Brush.Style := bsClear;
  DrawText(Canvas.Handle, PChar(FValueText), -1, ValRect,
           DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS);
end;

end.
