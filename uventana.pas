unit uventana;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, utipo;

type

  { TForm1 }

  TForm1 = class(TForm)
    babrir: TButton;
    bcerrar: TButton;
    bprimer: TButton;
    bsiguiente: TButton;
    banterior: TButton;
    bultimo: TButton;
    bactualizar: TButton;
    badicionar: TButton;
    bbuscar: TButton;
    beliminar: TButton;
    CI: TEdit;
    NOM: TEdit;
    APM: TEdit;
    SEX: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Panel1: TPanel;
    procedure babrirClick(Sender: TObject);
    procedure bcerrarClick(Sender: TObject);
    procedure bprimerClick(Sender: TObject);
    procedure bsiguienteClick(Sender: TObject);
    procedure banteriorClick(Sender: TObject);
    procedure bultimoClick(Sender: TObject);
    procedure bactualizarClick(Sender: TObject);
    procedure badicionarClick(Sender: TObject);
    procedure bbuscarClick(Sender: TObject);
    procedure beliminarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
     F: FTipo;
    reg: TPersona;
    posActual: integer;
    procedure MostrarRegistroEnEdits(const r: TPersona);
    procedure LimpiarEdits();
    procedure CargarDatosInicialesSiVacio();
  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1.babrirClick(Sender: TObject);
begin
  F := FTipo.inicializar();
  F.setNom('persona.dat');
  F.abrir();
  CargarDatosInicialesSiVacio();
  //Carga el 1er Registro
  F.leer(reg);
  CI.Text := IntToStr(reg.ci);
  NOM.Text := reg.nom;
  APM.Text := reg.apm;
  SEX.Text := reg.sex;
  //HABILITAR BOTONES
  babrir.Enabled := false;
  bcerrar.Enabled := true;
  bprimer.Enabled := true;
  bsiguiente.Enabled := true;
  banterior.Enabled := true;
  bultimo.Enabled := true;
  bactualizar.Enabled := true;
  badicionar.Enabled := true;
  bbuscar.Enabled := true;
  beliminar.Enabled := true;
end;

procedure TForm1.bcerrarClick(Sender: TObject);
begin
   F.cerrar();
  //Limpiar los EDIT's
  CI.Text := '';
  NOM.Text := '';
  APM.Text := '';
  SEX.Text := '';
  babrir.Enabled := true;
  bcerrar.Enabled := false;
end;

procedure TForm1.bprimerClick(Sender: TObject);
begin
   if F.cantidad() > 0 then
  begin
    F.posicionar(0);
    posActual := 0;
    F.leer(reg);
    MostrarRegistroEnEdits(reg);
  end
  else
    ShowMessage('El archivo no tiene registros...');
end;

procedure TForm1.bsiguienteClick(Sender: TObject);
begin
   if not F.esFin() then
  begin
    posActual := F.posicion();
    F.leer(reg);
    MostrarRegistroEnEdits(reg);
  end
  else
    ShowMessage('Estas en el ULTIMO Registro...');
end;

procedure TForm1.banteriorClick(Sender: TObject);
begin
   if (F.posicion() > 1) then
  begin
    F.posicionar(F.posicion() - 2);
    posActual := F.posicion();
    F.leer(reg);
    MostrarRegistroEnEdits(reg);
  end
  else
    ShowMessage('Estas en el PRIMER Registro...');
end;

procedure TForm1.bultimoClick(Sender: TObject);
begin
   if F.cantidad() > 0 then
  begin
    F.posicionar(F.cantidad() - 1);
    posActual := F.cantidad() - 1;
    F.leer(reg);
    MostrarRegistroEnEdits(reg);
  end
  else
    ShowMessage('El archivo no tiene registros...');
end;

procedure TForm1.bactualizarClick(Sender: TObject);
begin
   if (posActual >= 0) and (posActual < F.cantidad()) then
  begin
    reg.ci := StrToInt(Trim(CI.Text));
    reg.nom := NOM.Text;
    reg.apm := APM.Text;
    if Length(SEX.Text) > 0 then
      reg.sex := UpCase(SEX.Text[1])
    else
      reg.sex := ' ';

    F.actualizarEnPos(posActual, reg);
    F.posicionar(posActual);
    F.leer(reg);
    ShowMessage('REGISTRO ACTUALIZADO...');
  end
  else
    ShowMessage('No hay un registro seleccionado para actualizar...');
end;

procedure TForm1.badicionarClick(Sender: TObject);
begin
   if (Trim(CI.Text) = '') or (Trim(NOM.Text) = '') then
  begin
    ShowMessage('Complete al menos Carnet y Nombres...');
    Exit;
  end;

  reg.ci := StrToInt(Trim(CI.Text));
  reg.nom := NOM.Text;
  reg.apm := APM.Text;
  if Length(SEX.Text) > 0 then
    reg.sex := UpCase(SEX.Text[1])
  else
    reg.sex := ' ';

  F.adicionar(reg);
  posActual := F.cantidad() - 1;
  ShowMessage('REGISTRO ADICIONADO...');
end;

procedure TForm1.bbuscarClick(Sender: TObject);
var
  hallado: boolean;
  ciBus: integer;
  nomBus: string;
begin
   hallado := false;
  F.posicionar(0);

  if (Trim(CI.Text) <> '') then
  begin
    if TryStrToInt(Trim(CI.Text), ciBus) then
    begin
      while (NOT F.esFin()) and (NOT hallado) do
      begin
        F.leer(reg);
        if (reg.ci = ciBus) then
          hallado := true;
      end;
    end
    else
    begin
      showMessage('El Carnet debe ser un numero entero...');
      Exit;
    end;
  end
  else
  begin
    nomBus := Trim(NOM.Text);
    while (NOT F.esFin()) and (NOT hallado) do
    begin
      F.leer(reg);
      if (LowerCase(Trim(reg.nom)) = LowerCase(nomBus)) then
        hallado := true;
    end;
  end;

  if hallado then
  begin
    CI.Text := IntToStr(reg.ci);
    NOM.Text := reg.nom;
    APM.Text := reg.apm;
    SEX.Text := reg.sex;
    showMessage('REGISTRO ENCONTRADO...');
  end
  else
    showMessage('REGISTRO NO ENCONTRADO...');
end;

procedure TForm1.beliminarClick(Sender: TObject);
begin
   if (posActual >= 0) and (posActual < F.cantidad()) then
  begin
    if MessageDlg('Confirmar', '¿Deseas eliminar el registro actual?', mtConfirmation,
                  [mbYes, mbNo], 0) = mrYes then
    begin
      F.eliminarEnPos(posActual);
      ShowMessage('REGISTRO ELIMINADO...');

      if F.cantidad() > 0 then
      begin
        if posActual >= F.cantidad() then
          posActual := F.cantidad() - 1;
        F.posicionar(posActual);
        F.leer(reg);
        MostrarRegistroEnEdits(reg);
      end
      else
      begin
        posActual := -1;
        LimpiarEdits();
      end;
    end;
  end
  else
    ShowMessage('No hay un registro válido para eliminar...');
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  F := FTipo.inicializar();
  posActual := -1;
end;

procedure TForm1.MostrarRegistroEnEdits(const r: TPersona);
begin
   CI.Text := IntToStr(r.ci);
  NOM.Text := r.nom;
  APM.Text := r.apm;
  SEX.Text := r.sex;
end;

procedure TForm1.LimpiarEdits();
begin
   CI.Text := '';
  NOM.Text := '';
  APM.Text := '';
  SEX.Text := '';
end;

procedure TForm1.CargarDatosInicialesSiVacio();
var
  r1, r2, r3: TPersona;
begin
   if F.cantidad() = 0 then
  begin
    r1.ci := 111; r1.nom := 'Juan';  r1.apm := 'Perez';      r1.sex := 'H';
    r2.ci := 222; r2.nom := 'Maria'; r2.apm := 'Perez';      r2.sex := 'M';
    r3.ci := 333; r3.nom := 'Pedro'; r3.apm := 'Justiniano'; r3.sex := 'H';

    F.adicionar(r1);
    F.adicionar(r2);
    F.adicionar(r3);
    F.posicionar(0);
  end;
end;

end.

