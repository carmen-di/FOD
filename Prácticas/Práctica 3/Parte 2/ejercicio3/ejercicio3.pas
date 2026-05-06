program ej3;
const
  dimF = 3; // debería ser 5
type
  sesion = record
     codigo: integer;
     tiempo: real;
     fecha: string;
  end;
  
  maestro = file of sesion;
  detalle = file of sesion;
  
  vdetalles = array[1..dimF] of detalle;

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
  while (not EOF(carga)) do begin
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

procedure crearMaestro(var mae: maestro; var v: vdetalles);
var
  m, s: sesion;
  encontre: boolean;
  i: integer;
begin
  assign(mae, 'maestro.dat');
  rewrite(mae);
  for i:= 1 to dimF do begin
     reset(v[i]);
     while (not EOF(v[i])) do begin
        read(v[i], s);
        seek(mae, 0);
        encontre:= false;
        while ((not EOF(mae)) and (not encontre)) do begin
           read(mae, m);
           if (s.codigo = m.codigo) and (s.fecha = m.fecha) then
              encontre:= true;
        end;
        if (encontre) then begin
           m.tiempo:= m.tiempo + s.tiempo;
           seek(mae, filepos(mae) - 1);
           write(mae, m);
        end
        else
           write(mae, s);
     end;
     close(v[i]);
  end;
  writeln('Archivo maestro creado');
  close(mae);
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
