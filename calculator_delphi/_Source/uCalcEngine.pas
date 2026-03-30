unit uCalcEngine;

interface

uses
  System.SysUtils, System.Math, System.Classes;

type
  TCalcState = (csInputFirst, csInputSecond, csResult, csError);
  TOperatorKind = (opNone, opAdd, opSubtract, opMultiply, opDivide);

  TCalcEngine = class
  private
    FState: TCalcState;
    FFirstOperand: Extended;
    FSecondOperand: Extended;
    FCurrentInput: string;
    FOperator: TOperatorKind;
    FLastOperator: TOperatorKind;
    FLastOperand: Extended;
    FExpression: string;
    FOperatorJustPressed: Boolean;
    FOnDisplayChanged: TNotifyEvent;
    FOnExpressionChanged: TNotifyEvent;
    FFormatSettings: TFormatSettings;

    function ParseInput: Extended;
    function FormatResult(Value: Extended): string;
    function PerformCalc(A, B: Extended; Op: TOperatorKind): Extended;
    procedure NotifyDisplay;
    procedure NotifyExpression;
    function OperatorSymbol(Op: TOperatorKind): string;
  public
    constructor Create;

    procedure InputDigit(const D: string);
    procedure InputDecimalPoint;
    procedure InputOperator(Op: TOperatorKind);
    procedure Calculate;
    procedure ApplyPercent;
    procedure ApplyReciprocal;
    procedure ApplySquare;
    procedure ApplySqrt;
    procedure ApplyNegate;
    procedure ClearEntry;
    procedure ClearAll;
    procedure Backspace;

    property DisplayValue: string read FCurrentInput;
    property ExpressionText: string read FExpression;
    property State: TCalcState read FState;
    property OnDisplayChanged: TNotifyEvent read FOnDisplayChanged write FOnDisplayChanged;
    property OnExpressionChanged: TNotifyEvent read FOnExpressionChanged write FOnExpressionChanged;
  end;

implementation

constructor TCalcEngine.Create;
begin
  inherited;
  FFormatSettings := TFormatSettings.Create;
  FFormatSettings.DecimalSeparator  := '.';
  FFormatSettings.ThousandSeparator := ',';
  ClearAll;
end;

procedure TCalcEngine.NotifyDisplay;
begin
  if Assigned(FOnDisplayChanged) then
    FOnDisplayChanged(Self);
end;

procedure TCalcEngine.NotifyExpression;
begin
  if Assigned(FOnExpressionChanged) then
    FOnExpressionChanged(Self);
end;

function TCalcEngine.OperatorSymbol(Op: TOperatorKind): string;
begin
  case Op of
    opAdd:      Result := '+';
    opSubtract: Result := WideChar($2212); // −
    opMultiply: Result := WideChar($00D7); // ×
    opDivide:   Result := WideChar($00F7); // ÷
  else
    Result := '';
  end;
end;

function TCalcEngine.ParseInput: Extended;
var
  S: string;
begin
  S := FCurrentInput;
  if S = '' then S := '0';
  if not TryStrToFloat(S, Result, FFormatSettings) then
    Result := 0;
end;

function TCalcEngine.FormatResult(Value: Extended): string;
var
  IntPart: Int64;
begin
  if IsNan(Value) or IsInfinite(Value) then
  begin
    FState := csError;
    Result := '0'#$C73C#$B85C' '#$B098#$B20C' '#$C218' '#$C5C6#$C2B5#$B2C8#$B2E4;
    Exit;
  end;

  if (Abs(Value) >= 1e15) or ((Abs(Value) < 1e-9) and (Value <> 0)) then
  begin
    Result := FormatFloat('0.##########E+##', Value, FFormatSettings);
    Exit;
  end;

  if Frac(Value) = 0 then
  begin
    IntPart := Trunc(Value);
    Result := FormatFloat('#,##0', IntPart, FFormatSettings);
  end
  else
  begin
    Result := FormatFloat('#,##0.##############', Value, FFormatSettings);
  end;
end;

function TCalcEngine.PerformCalc(A, B: Extended; Op: TOperatorKind): Extended;
begin
  case Op of
    opAdd:      Result := A + B;
    opSubtract: Result := A - B;
    opMultiply: Result := A * B;
    opDivide:
      begin
        if B = 0 then
          Result := Infinity
        else
          Result := A / B;
      end;
  else
    Result := A;
  end;
end;

procedure TCalcEngine.InputDigit(const D: string);
begin
  if FState = csError then Exit;

  if FState = csResult then
  begin
    FCurrentInput := D;
    FExpression := '';
    FState := csInputFirst;
    FOperator := opNone;
    NotifyExpression;
  end
  else if FOperatorJustPressed then
  begin
    FCurrentInput := D;
    FOperatorJustPressed := False;
    FState := csInputSecond;
  end
  else
  begin
    if (FCurrentInput = '0') and (D <> '.') then
      FCurrentInput := D
    else if Length(StringReplace(FCurrentInput, ',', '', [rfReplaceAll])) < 16 then
      FCurrentInput := FCurrentInput + D;
  end;

  NotifyDisplay;
end;

procedure TCalcEngine.InputDecimalPoint;
begin
  if FState = csError then Exit;

  if FState = csResult then
  begin
    FCurrentInput := '0.';
    FExpression := '';
    FState := csInputFirst;
    FOperator := opNone;
    FOperatorJustPressed := False;
    NotifyExpression;
    NotifyDisplay;
    Exit;
  end;

  if FOperatorJustPressed then
  begin
    FCurrentInput := '0.';
    FOperatorJustPressed := False;
    FState := csInputSecond;
    NotifyDisplay;
    Exit;
  end;

  if Pos('.', FCurrentInput) = 0 then
  begin
    if FCurrentInput = '' then
      FCurrentInput := '0.';
    FCurrentInput := FCurrentInput + '.';
  end;

  NotifyDisplay;
end;

procedure TCalcEngine.InputOperator(Op: TOperatorKind);
var
  CurVal: Extended;
begin
  if FState = csError then Exit;

  CurVal := ParseInput;

  case FState of
    csInputFirst, csResult:
    begin
      FFirstOperand := CurVal;
      FOperator := Op;
      FExpression := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(Op);
      FState := csInputSecond;
      FOperatorJustPressed := True;
      NotifyExpression;
    end;

    csInputSecond:
    begin
      if FOperatorJustPressed then
      begin
        // 연산자 교체 (계산 없이)
        FOperator := Op;
        FExpression := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(Op);
        NotifyExpression;
      end
      else
      begin
        // 중간 계산 후 새 연산자 적용
        FSecondOperand := CurVal;
        FFirstOperand  := PerformCalc(FFirstOperand, FSecondOperand, FOperator);
        FCurrentInput  := FormatResult(FFirstOperand);
        FOperator      := Op;
        FExpression    := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(Op);
        FOperatorJustPressed := True;
        NotifyDisplay;
        NotifyExpression;
      end;
    end;
  end;
end;

procedure TCalcEngine.Calculate;
var
  CurVal: Extended;
  ResultVal: Extended;
begin
  if FState = csError then Exit;

  CurVal := ParseInput;

  case FState of
    csInputFirst:
    begin
      FExpression := FormatResult(CurVal) + ' =';
      NotifyExpression;
    end;

    csInputSecond:
    begin
      FSecondOperand := CurVal;
      FLastOperand   := FSecondOperand;
      FLastOperator  := FOperator;
      ResultVal      := PerformCalc(FFirstOperand, FSecondOperand, FOperator);
      FExpression    := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(FOperator) + ' ' + FormatResult(FSecondOperand) + ' =';
      FFirstOperand  := ResultVal;
      FCurrentInput  := FormatResult(ResultVal);
      FState         := csResult;
      FOperatorJustPressed := False;
      NotifyExpression;
      NotifyDisplay;
    end;

    csResult:
    begin
      // 반복 = : 마지막 피연산자 재사용
      CurVal        := ParseInput;
      FExpression   := FormatResult(CurVal) + ' ' + OperatorSymbol(FLastOperator) + ' ' + FormatResult(FLastOperand) + ' =';
      ResultVal     := PerformCalc(CurVal, FLastOperand, FLastOperator);
      FCurrentInput := FormatResult(ResultVal);
      NotifyExpression;
      NotifyDisplay;
    end;
  end;
end;

procedure TCalcEngine.ApplyPercent;
var
  Val: Extended;
begin
  if FState = csError then Exit;
  Val := ParseInput;

  case FState of
    csInputFirst, csResult:
      Val := Val / 100;

    csInputSecond:
    begin
      case FOperator of
        opAdd, opSubtract: Val := FFirstOperand * (Val / 100);
        opMultiply, opDivide: Val := Val / 100;
      end;
    end;
  end;

  FCurrentInput := FormatResult(Val);
  if FState = csInputSecond then
    FExpression := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(FOperator) + ' ' + FormatResult(Val);
  FOperatorJustPressed := False;
  NotifyDisplay;
  NotifyExpression;
end;

procedure TCalcEngine.ApplyReciprocal;
var
  Val: Extended;
begin
  if FState = csError then Exit;
  Val := ParseInput;
  if Val = 0 then
  begin
    FCurrentInput := '0'#$C73C#$B85C' '#$B098#$B20C' '#$C218' '#$C5C6#$C2B5#$B2C8#$B2E4;
    FState := csError;
    NotifyDisplay;
    Exit;
  end;
  Val := 1 / Val;
  if FState = csInputSecond then
    FExpression := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(FOperator) + ' 1/(' + FCurrentInput + ')'
  else
    FExpression := '1/(' + FCurrentInput + ')';
  FCurrentInput := FormatResult(Val);
  FOperatorJustPressed := False;
  NotifyDisplay;
  NotifyExpression;
end;

procedure TCalcEngine.ApplySquare;
var
  Val: Extended;
begin
  if FState = csError then Exit;
  Val := ParseInput;
  if FState = csInputSecond then
    FExpression := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(FOperator) + ' sqr(' + FCurrentInput + ')'
  else
    FExpression := 'sqr(' + FCurrentInput + ')';
  Val := Val * Val;
  FCurrentInput := FormatResult(Val);
  FOperatorJustPressed := False;
  NotifyDisplay;
  NotifyExpression;
end;

procedure TCalcEngine.ApplySqrt;
var
  Val: Extended;
begin
  if FState = csError then Exit;
  Val := ParseInput;
  if Val < 0 then
  begin
    FCurrentInput := #$C798#$BABB#$B41C' '#$C785#$B825#$C785#$B2C8#$B2E4;
    FState := csError;
    NotifyDisplay;
    Exit;
  end;
  if FState = csInputSecond then
    FExpression := FormatResult(FFirstOperand) + ' ' + OperatorSymbol(FOperator) + ' √(' + FCurrentInput + ')'
  else
    FExpression := '√(' + FCurrentInput + ')';
  Val := Sqrt(Val);
  FCurrentInput := FormatResult(Val);
  FOperatorJustPressed := False;
  NotifyDisplay;
  NotifyExpression;
end;

procedure TCalcEngine.ApplyNegate;
var
  Val: Extended;
begin
  if FState = csError then Exit;
  Val := ParseInput;
  Val := -Val;
  FCurrentInput := FormatResult(Val);
  FOperatorJustPressed := False;
  NotifyDisplay;
end;

procedure TCalcEngine.ClearEntry;
begin
  if FState = csError then
  begin
    ClearAll;
    Exit;
  end;
  FCurrentInput := '0';
  FOperatorJustPressed := False;
  NotifyDisplay;
end;

procedure TCalcEngine.ClearAll;
begin
  FState := csInputFirst;
  FCurrentInput := '0';
  FFirstOperand := 0;
  FSecondOperand := 0;
  FOperator := opNone;
  FLastOperator := opNone;
  FLastOperand := 0;
  FExpression := '';
  FOperatorJustPressed := False;
  NotifyDisplay;
  NotifyExpression;
end;

procedure TCalcEngine.Backspace;
begin
  if FState = csError then Exit;
  if FState = csResult then
  begin
    ClearAll;
    Exit;
  end;
  if FOperatorJustPressed then Exit;

  if Length(FCurrentInput) > 1 then
    FCurrentInput := Copy(FCurrentInput, 1, Length(FCurrentInput) - 1)
  else
    FCurrentInput := '0';

  NotifyDisplay;
end;

end.
