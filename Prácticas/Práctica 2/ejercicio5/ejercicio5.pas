program ej5;
const
  dimF = 3; // debería ser 5
  valoralto = 9999;
type
  sesion = record
     codigo: integer;
     tiempo: real;
     fecha: string;
  end;
  
  maestro = file of sesion;
  detalle = file of sesion;
  
  vdetalles = array[1..dimF] of detalle;
  vregistros = array[1..dimF] of sesion;

procedure crearUnSoloDetalle(var det: detalle);
var
  carga: text;
  nombre: string;
  s: sesion;
begin
  write('Ingrese el archivo detalle: ');
  readln(nombre);
  assign(carga, nombre);
  reset(carga);
  write('Ingrese el nombre del archivo detalle: ');
  readln(nombre);
  assign(det, nombre);
  rewrite(det);
  while(not EOF(carga)) do begin
     with s do begin
        readln(carga, codigo, tiempo, fecha);
        write(det, s);
     end;
  end;
  writeln('Archivo binario detalle creado');
  close(det);
  close(carga);
end;

procedure crearDetalles(var v: vdetalles);
var
  i: integer;
begin
  for i:= 1 to dimF do
     crearUnSoloDetalle(v[i]);
end;

procedure leer(var archivo: detalle; var dato: sesion);
begin
  if (not (EOF(archivo))) then
     read (archivo, dato)
  else
     dato.codigo:= valoralto;
end;

procedure minimo(var v: vdetalles; var vreg: vregistros; var min: sesion);
var
  i, pos: integer;
begin
  min.codigo:= valoralto;
  min.fecha:= 'ZZZ';
  for i:= 1 to dimF do begin
     if (vreg[i].codigo < min.codigo) or ((vreg[i].codigo = min.codigo) and (vreg[i].fecha < min.fecha)) then begin  // mínimo por (codigo + fecha)
        min:= vreg[i];
        pos:= i; 
     end;
  end;
  if (min.codigo <> valoralto) then
     leer(v[pos], vreg[pos]);
end;

procedure crearMaestro(var mae: maestro; var v: vdetalles);
var
  min, s: sesion;
  vreg: vregistros;
  fechaActual: string;
  codActual, i: integer;
  total: real;
begin
  assign(mae, 'maestro.dat');
  rewrite(mae);
  for i:= 1 to dimF do begin
     reset(v[i]);
     leer(v[i], vreg[i]);
  end;
  minimo(v, vreg, min);
  while (min.codigo <> valoralto) do begin
     codActual:= min.codigo;
     fechaActual:= min.fecha;
     total:= 0;
	 while (min.codigo = codActual) and (min.fecha = fechaActual) do begin  // agrupo mismo codigo + misma fecha
        total := total + min.tiempo;
        minimo(v, vreg, min);
     end;
     s.codigo := codActual;
     s.fecha := fechaActual;
     s.tiempo := total;
     write(mae, s);
  end;
  writeln('Archivo maestro creado');
  close(mae);
  for i := 1 to dimF do
    close(v[i]);
end;

procedure imprimirMaestro(var mae: maestro);
var
  s: sesion;
begin
  reset(mae);
  writeln('Sesiones: ');
  while (not EOF(mae)) do begin
     read(mae, s);
     writeln('Codigo de usuario: ', s.codigo);
     writeln('Fecha: ', s.fecha);
	 writeln('Tiempo total: ', s.tiempo:0:2);
	 writeln();
  end;
  close(mae);
end;

var
  mae: maestro;
  v: vdetalles;
begin
  crearDetalles(v);
  crearMaestro(mae, v);
  imprimirMaestro(mae);
end.
