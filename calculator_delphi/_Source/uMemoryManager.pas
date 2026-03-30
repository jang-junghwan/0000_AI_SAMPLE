unit uMemoryManager;

interface

uses
  System.SysUtils, System.Generics.Collections;

type
  TMemoryManager = class
  private
    FStack: TList<Extended>;
    function GetHasMemory: Boolean;
    function GetCanShowList: Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    procedure MemoryStore(Value: Extended);
    procedure MemoryClear;
    function  MemoryRecall: Extended;
    procedure MemoryAdd(Value: Extended);
    procedure MemorySubtract(Value: Extended);
    function  GetAll: TArray<Extended>;

    property HasMemory: Boolean read GetHasMemory;
    property CanShowList: Boolean read GetCanShowList;
  end;

implementation

constructor TMemoryManager.Create;
begin
  inherited;
  FStack := TList<Extended>.Create;
end;

destructor TMemoryManager.Destroy;
begin
  FStack.Free;
  inherited;
end;

function TMemoryManager.GetHasMemory: Boolean;
begin
  Result := FStack.Count > 0;
end;

function TMemoryManager.GetCanShowList: Boolean;
begin
  Result := FStack.Count >= 2;
end;

procedure TMemoryManager.MemoryStore(Value: Extended);
begin
  FStack.Insert(0, Value);
end;

procedure TMemoryManager.MemoryClear;
begin
  FStack.Clear;
end;

function TMemoryManager.MemoryRecall: Extended;
begin
  if FStack.Count > 0 then
    Result := FStack[0]
  else
    Result := 0;
end;

procedure TMemoryManager.MemoryAdd(Value: Extended);
begin
  if FStack.Count > 0 then
    FStack[0] := FStack[0] + Value
  else
    FStack.Insert(0, Value);
end;

procedure TMemoryManager.MemorySubtract(Value: Extended);
begin
  if FStack.Count > 0 then
    FStack[0] := FStack[0] - Value
  else
    FStack.Insert(0, -Value);
end;

function TMemoryManager.GetAll: TArray<Extended>;
var
  I: Integer;
begin
  SetLength(Result, FStack.Count);
  for I := 0 to FStack.Count - 1 do
    Result[I] := FStack[I];
end;

end.
