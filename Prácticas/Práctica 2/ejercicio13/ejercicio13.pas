program ej13;
const
  valoralto = 9999;
type
  log = record
	 nro_usuario: integer;
	 nombreUsuario: string;
	 nombre: string;
	 apellido: string;
	 cantEmails: integer;
  end;
  
  mail = record
     nro_usuario: integer;
     cuentaDestino: string;
     cuerpoMensaje: string;
  end;
  
  maestro = file of log;
  detalle = file of mail;

procedure crearMaestro(var mae: maestro);
var
  txt: text;
  l: log;
  nombre: string;
begin
  assign(txt, 'logs.txt');
  reset(txt);
  write('Ingrese el nombre del archivo maestro: ');
  readln(nombre);
  assign(mae, nombre);
  rewrite(mae);
  while (not EOF(txt)) do begin
     with l do begin
        readln(txt, nro_usuario, cantEmails, nombreUsuario);
        readln(txt, nombre);
        readln(txt, apellido);
        write(mae, l);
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
  m: mail;
begin
  assign(txt, 'detalle.txt');
  reset(txt);
  write('Ingrese el nombre del archivo detalle: ');
  readln(nombre);
  assign(det, nombre);
  rewrite(det);
  while(not EOF(txt)) do begin
     with m do begin
        readln(txt, nro_usuario, cuentaDestino);
        readln(txt, cuerpoMensaje);
        write(det, m);
     end;
  end;
  writeln('Archivo binario detalle creado');
  close(det);
  close(txt);
end;

procedure leerDetalle(var archivo: detalle; var dato: mail);
begin
  if (not EOF(archivo)) then
     read(archivo, dato)
  else
     dato.nro_usuario:= valoralto;
end;

procedure leerMaestro(var archivo: maestro; var dato: log);
begin
  if (not EOF(archivo)) then
     read(archivo, dato)
  else
     dato.nro_usuario:= valoralto;
end;

procedure actualizarMaestro(var mae: maestro; var det: detalle);
var
  l: log;
  m: mail;
  actual, total: integer;
begin
  reset(mae);
  reset(det);
  leerMaestro(mae, l);
  leerDetalle(det, m);
  while (m.nro_usuario <> valoralto) do begin   
     actual:= m.nro_usuario;
     total:= 0;
     while (m.nro_usuario = actual) do begin
        total:= total + 1;
        leerDetalle(det, m);
     end;
     while (l.nro_usuario <> actual) do
        read(mae, l);
     l.cantEmails := l.cantEmails + total;
     seek(mae, filepos(mae) - 1);
     write(mae, l);
     if (not EOF(mae)) then
        read(mae, l);
  end;
  close(mae);
  close(det);
end;

procedure informe(var mae: maestro; var det: detalle);
var
  l: log;
  m: mail;
  actual, total: integer;
  txt: text;
begin
  assign(txt, 'informe.txt');
  rewrite(txt);
  reset(mae);
  reset(det);
  leerMaestro(mae, l);
  leerDetalle(det, m);
  while (l.nro_usuario <> valoralto) do begin
     actual:= l.nro_usuario;
     total:= 0;
     while (m.nro_usuario = actual) do begin
        total := total + 1;
        leerDetalle(det, m);
     end;
     writeln(txt, actual, ' ', total);
     leerMaestro(mae, l);
  end;
  close(mae);
  close(det);
  close(txt);
end;

{RECORRO EL MAESTRO (todos los usuarios)
   ↓
 cuento en el detalle cuántos mails tiene ese usuario
   ↓
 si no tiene → total = 0}

procedure imprimirMaestro(var mae: maestro);
var
  l: log;
begin
  reset(mae);
  while not EOF(mae) do begin
     read(mae, l);
     writeln('Usuario: ', l.nro_usuario,' | Total acumulado: ', l.cantEmails);
  end;
  close(mae);
end;

// inciso ii)
procedure actualizarMaestro(var mae: maestro; var det: detalle);
var
  l: log;
  m: mail;
  actual, total: integer;
  txt: text;
begin
  reset(mae);
  reset(det);
  assign(txt, 'informe.txt');
  rewrite(txt);
  leerMaestro(mae, l);
  leerDetalle(det, m);
  while (l.nro_usuario <> valoralto) do begin
    actual:= l.nro_usuario;
    total:= 0;
    while (m.nro_usuario = actual) do begin
      total:= total + 1;
      leer(det, m);
    end;
    l.cantEmails:= l.cantEmails + total;
    seek(mae, filepos(mae) - 1);
    write(mae, l);
    writeln(txt, 'Usuario ', actual, ' envio ', total, ' mails'); // Inciso B) ii -> informe integrado
    if (not EOF(mae)) then
      read(mae, l)
    else
      l.nro_usuario:= valoralto;
  end;
  close(mae);
  close(det);
  close(txt);
end;

var
  mae: maestro;
  det: detalle;
begin
  crearDetalle(det);
  crearMaestro(mae);
  actualizarMaestro(mae, det);
  informe(mae, det);
end.
