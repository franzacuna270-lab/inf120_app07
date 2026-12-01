unit utipo;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs;
type
  TPersona = Record
    ci: integer;
    nom: string[30];
    apm: string[60];
    sex: char;
  end;

  { FTipo }

  FTipo = Class
  private
    nom: string;
    f: File of TPersona;
    estado: integer; // 0 = Cerrado, 1 = Abierto
  public
    constructor inicializar();
    procedure setNom(nomb: string);
    function getNom(): string;
    procedure crear();
    procedure abrir();
    procedure cerrar();
    procedure leer(var reg: TPersona);
    procedure escribir(reg: TPersona);
    function esFin(): boolean;
    procedure posicionar(pos: integer);
    function posicion(): integer;
    function cantidad(): integer;

    // Operaciones adicionales para T7.2
    procedure adicionar(reg: TPersona);
    procedure actualizarEnPos(pos: integer; reg: TPersona);
    function buscarCI(ciBus: integer; var regEnc: TPersona; var posEnc: integer): boolean;
    function buscarNombre(nomBus: string; var regEnc: TPersona; var posEnc: integer): boolean;
    procedure eliminarEnPos(posElim: integer);      //CTRL+SHIFTH+C
end;

implementation

{ FTipo }

constructor FTipo.inicializar();
begin
   nom := '';
  estado := 0;
end;

procedure FTipo.setNom(nomb: string);
begin
   nom := nomb;
end;

function FTipo.getNom(): string;
begin
   Result := nom;
end;

procedure FTipo.crear();
begin
   if nom <> '' then
  begin
    AssignFile(f, nom);
    Rewrite(f);
    estado := 1;
  end
  else
    ShowMessage('Primero debes indicar el nombre del archivo...');
end;

procedure FTipo.abrir();
begin
   if nom <> '' then
  begin
    AssignFile(f, nom);
    if FileExists(nom) then
      Reset(f)
    else
      Rewrite(f);
    estado := 1;
  end;
end;

procedure FTipo.cerrar();
begin
   if (estado = 1) then
  begin
    CloseFile(f);
    estado := 0;
  end
  else
    ShowMessage('El Archivo se encuentra CERRADO...');
end;

procedure FTipo.leer(var reg: TPersona);
begin
   if (estado = 1) then
  begin
    if not Eof(f) then
      Read(f, reg);
  end
  else
    ShowMessage('El Archivo se encuentra CERRADO...');
end;

procedure FTipo.escribir(reg: TPersona);
begin
   if (estado = 1) then
    Write(f, reg)
  else
    ShowMessage('El Archivo se encuentra CERRADO...');
end;

function FTipo.esFin(): boolean;
begin
   if (estado = 1) then
    Result := Eof(f)
  else
    Result := True;
end;

procedure FTipo.posicionar(pos: integer);
begin
  if (estado = 1) then
  begin
    if (pos >= 0) and (pos < FileSize(f)) then
      Seek(f, pos);
  end
  else
    ShowMessage('El Archivo se encuentra CERRADO...');
end;

function FTipo.posicion(): integer;
begin
   if (estado = 1) then
    Result := FilePos(f)
  else
    Result := -1;
end;

function FTipo.cantidad(): integer;
begin
   if (estado = 1) then
    Result := FileSize(f)
  else
    Result := 0;
end;

procedure FTipo.adicionar(reg: TPersona);
begin
   if (estado = 1) then
  begin
    Seek(f, FileSize(f));
    Write(f, reg);
  end
  else
    ShowMessage('El Archivo se encuentra CERRADO...');
end;

procedure FTipo.actualizarEnPos(pos: integer; reg: TPersona);
begin
    if (estado = 1) then
  begin
    if (pos >= 0) and (pos < FileSize(f)) then
    begin
      Seek(f, pos);
      Write(f, reg);
    end;
  end
  else
    ShowMessage('El Archivo se encuentra CERRADO...');
end;

function FTipo.buscarCI(ciBus: integer; var regEnc: TPersona;
  var posEnc: integer): boolean;
var
  i: integer;
  aux: TPersona;
begin
   Result := False;
  posEnc := -1;
  if (estado = 1) then
  begin
    Seek(f, 0);
    i := 0;
    while not Eof(f) do
    begin
      Read(f, aux);
      if aux.ci = ciBus then
      begin
        regEnc := aux;
        posEnc := i;
        Result := True;
        Exit;
      end;
      Inc(i);
    end;
  end;
end;

function FTipo.buscarNombre(nomBus: string; var regEnc: TPersona;
  var posEnc: integer): boolean;
var
  i: integer;
  aux: TPersona;
begin
   Result := False;
  posEnc := -1;
  if (estado = 1) then
  begin
    Seek(f, 0);
    i := 0;
    while not Eof(f) do
    begin
      Read(f, aux);
      if LowerCase(Trim(aux.nom)) = LowerCase(Trim(nomBus)) then
      begin
        regEnc := aux;
        posEnc := i;
        Result := True;
        Exit;
      end;
      Inc(i);
    end;
  end;
end;

procedure FTipo.eliminarEnPos(posElim: integer);
var
  fTemp: File of TPersona;
  aux: TPersona;
  i: integer;
  rutaTemp: string;
begin
   if (estado = 1) then
  begin
    if (posElim < 0) or (posElim >= FileSize(f)) then Exit;

    rutaTemp := nom + '.tmp';
    AssignFile(fTemp, rutaTemp);
    Rewrite(fTemp);

    Seek(f, 0);
    i := 0;
    while not Eof(f) do
    begin
      Read(f, aux);
      if i <> posElim then
        Write(fTemp, aux);
      Inc(i);
    end;

    CloseFile(fTemp);
    CloseFile(f);

    DeleteFile(nom);
    RenameFile(rutaTemp, nom);

    AssignFile(f, nom);
    Reset(f);
    estado := 1;
  end
  else
    ShowMessage('El Archivo se encuentra CERRADO...');
end;

end.

