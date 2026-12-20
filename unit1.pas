unit Unit1;

{$mode objfpc}{$H+}

interface

uses
 Classes, SysUtils, Forms, Controls, Graphics, StdCtrls, ExtCtrls, Math, Dialogs;

type
 TForm1 = class(TForm)
  Button1: TButton;
  Button2: TButton;
  Button3: TButton;
  SaveDialog1: TSaveDialog;
  Edit1: TEdit;
  Edit2: TEdit;
  Edit3: TEdit;
  Label1: TLabel;
  Label2: TLabel;
  Label3: TLabel;
  Label4: TLabel;
  Image1: TImage;
  procedure FormCreate(Sender: TObject);
  procedure Button1Click(Sender: TObject);
  procedure Button2Click(Sender: TObject);
  procedure Button3Click(Sender: TObject);
 private
  shown: integer;
  procedure DrawScene;
 public
 end;

var Form1: TForm1;

implementation

{$R *.lfm}

function ObjNum(value:double):string;
begin
 Result:=StringReplace(FloatToStrF(value,ffFixed,14,6),
   DefaultFormatSettings.DecimalSeparator,'.',[rfReplaceAll]);
end;

function Surface(x,z:double):double;
var a:double;
begin
 a:=Sqr(x-Pi)+Sqr(z-Pi);
 Result:=Sin(x)*Cos(z)/5-1.5*Cos(7*a/4)*Exp(-a);
end;

procedure TForm1.DrawScene;
var i,j,n,w,h,zoom,ang:integer;
 x,z,y,scale,rad:double;
 xx,yy,centerX,centerY:integer;
 topH,bottomH:array of integer;
 bmp:TBitmap;
begin
 n:=EnsureRange(StrToIntDef(Edit1.Text,20),2,80);
 zoom:=EnsureRange(StrToIntDef(Edit2.Text,100),30,200);
 ang:=EnsureRange(StrToIntDef(Edit3.Text,40),10,80);
 Edit1.Text:=IntToStr(n);
 Edit2.Text:=IntToStr(zoom);
 Edit3.Text:=IntToStr(ang);
 if shown>n then shown:=n;
 if shown<1 then shown:=1;

 bmp:=Image1.Picture.Bitmap;
 bmp.PixelFormat:=pf24bit;
 w:=Image1.Width;
 h:=Image1.Height;
 bmp.SetSize(w,h);
 bmp.Canvas.Brush.Color:=clWhite;
 bmp.Canvas.FillRect(0,0,w,h);
 centerX:=w div 2;
 centerY:=h div 2;
 scale:=60*zoom/100;
 rad:=ang*Pi/180;

 bmp.Canvas.Pen.Color:=TColor($00E5E5E5);
 for i:=0 to 10 do
 begin
  x:=2*Pi*i/10;
  bmp.Canvas.Line(centerX+Round((x-Pi)*scale),centerY+Round(-Pi*Sin(rad)*scale),
                  centerX+Round((x-Pi)*scale),centerY+Round(Pi*Sin(rad)*scale));
  z:=2*Pi*i/10;
  bmp.Canvas.Line(centerX-Round(Pi*scale),centerY+Round((z-Pi)*Sin(rad)*scale),
                  centerX+Round(Pi*scale),centerY+Round((z-Pi)*Sin(rad)*scale));
 end;

 bmp.Canvas.Pen.Color:=clGray;
 bmp.Canvas.Line(centerX-Round(Pi*scale),centerY,centerX+Round(Pi*scale),centerY);
 bmp.Canvas.Line(centerX,centerY-Round(Pi*Sin(rad)*scale),
                 centerX,centerY+Round(Pi*Sin(rad)*scale));
 bmp.Canvas.Line(centerX,centerY+Round(1.7*Cos(rad)*scale),
                 centerX,centerY-Round(1.7*Cos(rad)*scale));
 bmp.Canvas.Font.Color:=clBlack;
 bmp.Canvas.TextOut(centerX+Round(Pi*scale)+6,centerY,'X');
 bmp.Canvas.TextOut(centerX+7,centerY+Round(Pi*Sin(rad)*scale),'Z');
 bmp.Canvas.TextOut(centerX+7,centerY-Round(1.7*Cos(rad)*scale)-15,'Y');

 SetLength(topH,w);
 SetLength(bottomH,w);
 for i:=0 to w-1 do
 begin
  topH[i]:=MaxInt;
  bottomH[i]:=-MaxInt;
 end;
 bmp.Canvas.Pen.Color:=clBlack;
 for j:=0 to shown-1 do
 begin
  z:=2*Pi*(n-1-j)/(n-1);
  for i:=0 to w-1 do
  begin
   x:=Pi+(i-centerX)/scale;
   if (x<0) or (x>2*Pi) then continue;
   y:=Surface(x,z);
   xx:=i;
   yy:=centerY+Round(((z-Pi)*Sin(rad)-y*Cos(rad))*scale);
   if (yy>=0) and (yy<h) then
    if (yy<topH[xx]) or (yy>bottomH[xx]) then
     bmp.Canvas.Pixels[xx,yy]:=clBlack;
   if yy<topH[xx] then topH[xx]:=yy;
   if yy>bottomH[xx] then bottomH[xx]:=yy;
  end;
 end;
 Label4.Caption:='Показано сечений: '+IntToStr(shown)+' из '+IntToStr(n);
 Image1.Invalidate;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
 shown:=StrToIntDef(Edit1.Text,20);
 DrawScene;
end;

procedure TForm1.Button1Click(Sender: TObject);
begin
 shown:=EnsureRange(StrToIntDef(Edit1.Text,20),2,80);
 DrawScene;
end;

procedure TForm1.Button2Click(Sender: TObject);
var n:integer;
begin
 n:=EnsureRange(StrToIntDef(Edit1.Text,20),2,80);
 if shown>=n then shown:=1 else Inc(shown);
 DrawScene;
end;

procedure TForm1.Button3Click(Sender:TObject);
var f:TStringList;
 n,nx,i,j,index:integer;
 x,y,z:double;
begin
 if not SaveDialog1.Execute then Exit;
 n:=EnsureRange(StrToIntDef(Edit1.Text,20),2,80);
 nx:=60;
 f:=TStringList.Create;
 try
  f.Add('# OBJ');
  f.Add('o Surface');
  for j:=0 to n-1 do begin
   z:=2*Pi*j/(n-1);
   for i:=0 to nx do begin
    x:=2*Pi*i/nx;
    y:=Surface(x,z);
    f.Add('v '+ObjNum(x)+' '+ObjNum(y)+' '+ObjNum(z));
   end;
  end;
  for j:=0 to n-2 do
   for i:=0 to nx-1 do begin
    index:=j*(nx+1)+i+1;
    f.Add('f '+IntToStr(index)+' '+IntToStr(index+1)+' '+
      IntToStr(index+nx+2)+' '+IntToStr(index+nx+1));
   end;
  f.SaveToFile(ChangeFileExt(SaveDialog1.FileName,'.obj'));
 finally
  f.Free;
 end;
end;

end.
