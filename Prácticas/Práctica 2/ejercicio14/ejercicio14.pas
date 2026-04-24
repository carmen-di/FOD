program ej14;
const
  valoralto = 'ZZZ';
type
  reg_maestro = record
     destino: string;
     fecha: string;
     hora: string;
     cantAsientos: integer;
  end;
  
  reg_detalle = record
     destino: string;
     fecha: string;
     hora: string;
     cantComprados: integer;
  end;
  
  maestro = file of reg_maestro;
  detalle =  file of reg_detalle;
  
procedure crearMaestro(var mae: maestro);
var
  txt: text;
  reg: reg_maestro;
  nombre: string;
begin
  assign(txt, 'maestro.txt');
  reset(txt);
  write('Ingrese el nombre del archivo maestro: ');
  readln(nombre);
  assign(mae, nombre);
  rewrite(mae);
  while (not EOF(txt)) do begin
     with reg do begin
        readln(txt, cantAsientos, destino);
        readln(txt, fecha);
        readln(txt, hora);
        write(mae, reg);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(txt);
  close(mae);
end;

procedure crearDetalle(var det: detalle);
var
  txt: text;
  nombre: string;
  reg: reg_detalle;
begin
  {assign(txt, 'detalle.txt');
  reset(txt);}
  write('Ingrese el nombre del archivo detalle: ');
  readln(nombre);
  assign(det, nombre);
  reset(det);
  write('Ingrese el nombre del archivo detalle: ');
  readln(nombre);
  assign(det, nombre);
  rewrite(det);
  while(not EOF(txt)) do begin
     with reg do begin
        readln(txt, cantComprados, destino);
        readln(txt, fecha);
        readln(txt, hora);
        write(det, reg);
     end;
  end;
  writeln('Archivo binario detalle creado');
  close(det);
  close(txt);
end;
  
procedure leer(var arc: detalle; var dato: reg_detalle);
begin
  if (not EOF(arc)) then
     read(arc, dato)
  else
     dato.destino:= valoralto;
end;

procedure minimo(var det1, det2: detalle; var r1, r2, min: reg_detalle);
begin
  if ((r1.destino < r2.destino) or ((r1.destino = r2.destino) and (r1.fecha < r2.fecha)) or ((r1.destino = r2.destino) and (r1.fecha = r2.fecha) and (r1.hora <= r2.hora)) ) then begin
     min:= r1;
     leer(det1, r1);
  end
  else begin
     min:= r2;
     leer(det2, r2);
  end;
end;

procedure actualizarMaestro(var mae: maestro; var det1, det2: detalle);
var
  rdet1, rdet2, min: reg_detalle;
  regm: reg_maestro;
  actualDestino, actualFecha, actualHora: string;
  total: integer;
begin
  reset(mae);
  reset(det1);
  reset(det2);
  leer(det1, rdet1);
  leer(det2, rdet2);
  minimo(det1, det2, rdet1, rdet2, min);
  while (min.destino <> valoralto) do begin
     actualDestino:= min.destino;
     actualFecha:= min.fecha;
     actualHora:= min.hora;
     total:= 0;
     while ((min.destino = actualDestino) and (min.fecha = actualFecha) and (min.hora = actualHora)) do begin // acumulo ventas del mismo vuelo
        total := total + min.cantComprados;
        minimo(det1, det2, rdet1, rdet2, min);
     end;
     read(mae, regm);  // busco en maestro
     while not ((regm.destino = actualDestino) and (regm.fecha = actualFecha) and (regm.hora = actualHora)) do
        read(mae, regm);
     regm.cantAsientos := regm.cantAsientos - total;  // actualizo
     seek(mae, filepos(mae)-1);
     write(mae, regm);
  end;
  close(mae);
  close(det1);
  close(det2);
end;

procedure informarMaestro(var mae: maestro);
var
  m: reg_maestro;
  limite: integer;
begin
  reset(mae);
  write('Ingrese el limite de asientos para el informe: ');
  readln(limite);
  while (not EOF(mae)) do begin
     read(mae, m);
     if (m.cantAsientos < limite) then
        writeln('Destino: ', m.destino, ' Fecha: ', m.fecha, ' Hora: ', m.hora, ' Cantidad de asientos disponible: ', m.cantAsientos);
  end;
  close(mae);
end;

var
  mae: maestro;
  det1, det2: detalle;
begin
  crearMaestro(mae);
  crearDetalle(det1);
  crearDetalle(det2);
  actualizarMaestro(mae, det1, det2);
  informarMaestro(mae);
end.
