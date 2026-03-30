unit uHistoryManager;

interface

uses
  System.SysUtils, System.Generics.Collections;

type
  THistoryEntry = record
    Expression: string;
    Result:     string;
    Timestamp:  TDateTime;
  end;

  THistoryManager = class
  private
    FEntries: TList<THistoryEntry>;
    const MAX_HISTORY = 50;
    function GetCount: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AddEntry(const AExpression, AResult: string);
    function  GetAll: TArray<THistoryEntry>;
    procedure Clear;

    property Count: Integer read GetCount;
  end;

implementation

constructor THistoryManager.Create;
begin
  inherited;
  FEntries := TList<THistoryEntry>.Create;
end;

destructor THistoryManager.Destroy;
begin
  FEntries.Free;
  inherited;
end;

function THistoryManager.GetCount: Integer;
begin
  Result := FEntries.Count;
end;

procedure THistoryManager.AddEntry(const AExpression, AResult: string);
var
  Entry: THistoryEntry;
begin
  Entry.Expression := AExpression;
  Entry.Result     := AResult;
  Entry.Timestamp  := Now;
  FEntries.Insert(0, Entry);

  while FEntries.Count > MAX_HISTORY do
    FEntries.Delete(FEntries.Count - 1);
end;

function THistoryManager.GetAll: TArray<THistoryEntry>;
var
  I: Integer;
begin
  SetLength(Result, FEntries.Count);
  for I := 0 to FEntries.Count - 1 do
    Result[I] := FEntries[I];
end;

procedure THistoryManager.Clear;
begin
  FEntries.Clear;
end;

end.
