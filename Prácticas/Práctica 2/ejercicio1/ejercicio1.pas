program ej1;
const 
  valoralto = 9999;
type
  empleado = record
     codigo: integer;
     nombre: string;
     monto: real;
  end;
  
  archivo = file of empleado;

procedure crearArchivo(var arc: archivo);
var
  txt: text;
  e: empleado;
begin
  assign(txt, 'empleados.txt');
  reset(txt);
  rewrite(arc);
  while (not EOF(txt)) do begin
     with e do begin
        readln(txt, codigo, monto, nombre);
        write(arc, e);
     end;
  end;
  close(arc);
  close(txt);
  writeln('Archivo binario creado correctamente');
end;

procedure leer(var arc: archivo; var e: empleado);
begin
  if (not EOF(arc)) then
    read(arc, e)
  else
    e.codigo:= valoralto;
end;

procedure compactar(var arc: archivo; var nuevo: archivo);
var
  e, actual: empleado;
  total: real;
begin
  reset(arc);
  rewrite(nuevo);
  leer(arc, e);
  while (e.codigo <> valoralto) do begin
     actual.codigo:= e.codigo;
     actual.nombre:= e.nombre;
     total:= 0;
     while (e.codigo = actual.codigo) do begin
        total:= total + e.monto;
        leer(arc, e);
     end;
     actual.monto:= total;
     write(nuevo, actual);
  end;
  close(arc);
  close(nuevo);
  writeln('Archivo compactado generado correctamente');
end;

procedure informarEmpleado(var arc: archivo);
var
  e: empleado;
begin
  reset(arc);
  while (not EOF(arc)) do begin
     read(arc, e);
     writeln('Codigo: ', e.codigo, ' Nombre: ', e.nombre, ' Monto total: ', e.monto:0:2);
  end;
  close(arc);
end;

var
  arc_empleados, arc_compacto: archivo;
begin
  assign(arc_empleados, 'empleados.dat');
  assign(arc_compacto, 'compacto.dat');
  crearArchivo(arc_empleados);
  compactar(arc_empleados, arc_compacto);
  informarEmpleado(arc_compacto);
end.
