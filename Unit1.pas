unit Unit1;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.DialogService, FMX.DialogService.Async,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.ListBox, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Edit, FMX.ScrollBox, FMX.Memo, FMX.Memo.Types;

type
  TMainForm = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Label1: TLabel;
    procedure Button2Click(Sender: TObject);
  private
    FInlineMemo:    TMemo;
    procedure ShowInlineEditor(const AControl: TControl);
    procedure InlineMemoExit(Sender: TObject);
    procedure DoCalc(const AData: string);
    { Private declarations }
  public
    { Public declarations }
  end;


var
  MainForm: TMainForm;


implementation

{$R *.fmx}

procedure TMainForm.ShowInlineEditor(const AControl: TControl);
var
  R: TRectF;
begin
  if Assigned(FInlineMemo) then Exit; // уже открыт

  // Создаём «временный» Memo поверх выбранного элемента
  FInlineMemo := TMemo.Create(Self);
  FInlineMemo.Parent := Self;
  FInlineMemo.Stored := False;
  FInlineMemo.HitTest := True;
  FInlineMemo.TextSettings.HorzAlign := TTextAlign.Leading;
  FInlineMemo.Lines.Text := 'Ввод данных для расчета';

  // Позиционируем возле кнопки
  R := AControl.AbsoluteRect;
  // слегка расширим по ширине
  R.Inflate(20, 10);
  // переводим в координаты формы

  FInlineMemo.Position.X := AControl.Position.X;
  FInlineMemo.Position.Y := AControl.Position.Y + AControl.Height + 10;
  FInlineMemo.Width := 400;
  FInlineMemo.Height := 120;

  FInlineMemo.OnExit := InlineMemoExit;
  FInlineMemo.SetFocus;
end;

procedure TMainForm.Button2Click(Sender: TObject);
begin
  ShowInlineEditor(Sender as TControl);
end;


procedure TMainForm.InlineMemoExit(Sender: TObject);
var
  Approx: Integer;
  SavedText: string;
begin
  if FInlineMemo = nil then Exit;

  // забираем данные
  SavedText := FInlineMemo.Lines.Text;

  // удаляем временный редактор (окончил редактирование — панель исчезает)
  FInlineMemo.Free;
  FInlineMemo := nil;

  // выполняем расчет.
  DoCalc(SavedText);

end;

procedure TMainForm.DoCalc(const AData: string);
Var
  k:              integer;
  TaskFill:       TThread;
  TaskClear:      TThread;
  p:              array [0..1000] of pointer;

begin
  // AData в этом примере не используем, чтобы не усложнять текст программы;

  for k := 0 to 1000 do
    p[k] := nil;

  TaskFill := TThread.CreateAnonymousThread(
  procedure
  var
    k:      integer;
    N:      integer;
    Count:  integer;
    tmp:    pointer;
  begin
    repeat

      for k := 0 to 1000 do If p[k] = nil then begin
        N := random(2000) + 2;
        GetMem(tmp, N);
        FillChar(tmp^, N, random(255));
        p[k] := tmp;
      end;

      Sleep(1);
      inc(Count);

    until Count > 100;

  end);

  TaskClear := TThread.CreateAnonymousThread(
  procedure
  var
    k:    integer;
    Count:  integer;
  begin
    repeat

      for k := 0 to 1000 do If (p[k] <> nil) then begin
        FreeMem(p[k]);
        p[k] := nil;
      end;

      Sleep(1);
      inc(Count);

    until Count > 100;

  end);

  TaskFill.Start;
  TaskClear.Start;

  Sleep(1000); // вместо ожидания потоков - фактические результаты расчета
               // нам в этом примере не нужны

end;

end.
