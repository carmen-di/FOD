program ej6;
const
  dimF = 3; // debería ser 10
  valoralto = 9999;
type
  municipio = record
     localidad: integer;
     cepa: integer;
     cantActivos: integer;
     cantNuevos: integer;
     cantRecuperados: integer;
     cantFallecidos: integer;
  end;
  
  central = record
     localidad: integer;
     nomLocalidad: string;
     cepa: integer;
     nomCepa: string;
     cantActivos: integer;
     cantNuevos: integer;
     cantRecuperados: integer;
     cantFallecidos: integer;
  end;
  
   detalle = file of municipio;
   maestro = file of central;

   vdetalles = array[1..dimF] of detalle;
   vregistros = array[1..dimF] of municipio;
   
procedure crearUnSoloDetalle(var det: detalle);
var
  carga: text;
  nombre: string;
  m: municipio;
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
     with m do begin
        readln(carga, localidad, cepa, cantActivos, cantNuevos, cantRecuperados, cantFallecidos);
        write(det, m);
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

procedure crearMaestro(var mae: maestro);
var
  txt: text;
  c: central;
  nombre: string;
begin
  assign(txt, 'maestro.txt');
  reset(txt);
  write('Ingrese el nombre del archivo maestro: ');
  readln(nombre);
  assign(mae, nombre);
  rewrite(mae);
  while(not EOF(txt)) do begin
     with c do begin
        readln(txt, localidad, cepa, cantActivos, cantNuevos, cantRecuperados, cantFallecidos, nomCepa);
        readln(txt, nomLocalidad);
        write(mae, c);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(txt);
  close(mae);
end;

procedure leer(var archivo: detalle; var dato: municipio);
begin
  if (not (EOF(archivo))) then
     read (archivo, dato)
  else
     dato.localidad:= valoralto;
end;

procedure minimo(var v: vdetalles; var vreg: vregistros; var min: municipio);
var
  i, pos: integer;
begin
  min.localidad:= valoralto;
  min.cepa:= valoralto;
  for i:= 1 to dimF do begin
     if (vreg[i].localidad < min.localidad) or ((vreg[i].localidad = min.localidad) and (vreg[i].cepa < min.cepa)) then begin
        min:= vreg[i];
        pos:= i; 
     end;
  end;
  if (min.localidad <> valoralto) then
     leer(v[pos], vreg[pos]);
end;

procedure actualizarMaestro(var mae: maestro; var v: vdetalles);
var
  m: municipio;
  c: central;
  vreg: vregistros;
  i: integer;
  localActual, cepaActual, totalF, totalRec, activos, nuevos: integer;
begin
  reset(mae);
  for i := 1 to dimF do begin
     reset(v[i]);
     leer(v[i], vreg[i]);
  end;
  minimo(v, vreg, m);
  while (m.localidad <> valoralto) do begin
     localActual:= m.localidad;
     cepaActual:= m.cepa;
     totalF:= 0;
     totalRec:= 0;
     activos := 0;
     nuevos := 0;
     while (m.localidad = localActual) and (m.cepa = cepaActual) do begin  // agrupar por localidad + cepa
        totalF:= totalF + m.cantFallecidos;
        totalRec:= totalRec + m.cantRecuperados;
        activos:= m.cantActivos;
        nuevos:= m.cantNuevos;
        minimo(v, vreg, m);
     end;
     read(mae, c);
     while (c.localidad <> localActual) or (c.cepa <> cepaActual) do
        read(mae, c);
     c.cantFallecidos:= c.cantFallecidos + totalF;
     c.cantRecuperados:= c.cantRecuperados + totalRec;
     c.cantActivos:= activos;
     c.cantNuevos:= nuevos;
     seek(mae, filepos(mae) - 1);
     write(mae, c);
  end;
  writeln('Archivo maestro actualizado');
  close(mae);
  for i := 1 to dimF do
    close(v[i]);
end;

procedure imprimirMaestro(var mae: maestro);
var
  c: central;
begin
  reset(mae);
  while (not EOF(mae)) do begin
     read(mae, c);
     writeln('Codigo de localidad: ', c.localidad);
     writeln('Codigo de cepa: ', c.cepa);
	 writeln('Casos activos: ', c.cantActivos);
	 writeln('Casos nuevos: ', c.cantNuevos);
	 writeln('Recuperados: ', c.cantRecuperados);
	 writeln('Fallecidos: ', c.cantFallecidos);
	 writeln('Cepa: ', c.nomCepa);
	 writeln('Localidad: ', c.nomLocalidad);
	 writeln();
  end;
  close(mae);
end;

var
  v: vdetalles;
  mae: maestro;
begin
  crearDetalles(v);
  crearMaestro(mae);
  actualizarMaestro(mae, v);
  imprimirMaestro(mae);
end.
