program ej15; // PREGUNTAR
const
  dimF = 3; // debería ser 10
  valoralto = 9999;
type
  reg_maestro = record
     codigoProv: integer;
	 nombreProv: string;
	 codigoLoc: integer;
	 nombreLoc: string;
	 sinLuz: integer;
	 sinGas: integer;
	 deChapa: integer;
	 sinAgua: integer;
	 sinSanitarios: integer;
  end;
  
  reg_detalle = record
     codigoProv: integer;
	 codigoLoc: integer;
	 conLuz: integer;
	 construidas: integer;
	 conAgua: integer;
	 conGas: integer;
	 sanitarios: integer;
  end;

  maestro = file of reg_maestro;
  detalle = file of reg_detalle;
  
  vdetalles = array[1..dimF] of detalle;
  vregistros = array[1..dimF] of reg_detalle;
  
procedure crearMaestro(var mae: maestro);
var
  txt: text;
  reg: reg_maestro;
  nombre: string;
begin
  assign(txt, 'provincias.txt');
  reset(txt);
  write('Ingrese el nombre del archivo maestro: ');
  readln(nombre);
  assign(mae, nombre);
  rewrite(mae);
  while (not EOF(txt)) do begin
     with reg do begin
        readln(txt, codigoProv, nombreProv);
        readln(txt, codigoLoc, sinLuz, sinGas, deChapa, sinAgua, sinSanitarios, nombreLoc);
        write(mae, reg);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(txt);
  close(mae);
end;

procedure crearUnSoloDetalle(var det: detalle);
var
  carga: text;
  nombre: string;
  reg: reg_detalle;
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
     with reg do begin
        readln(carga, codigoProv, codigoLoc, conLuz, construidas, conAgua, conGas, sanitarios);
        write(det, reg);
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

procedure leer(var archivo: detalle; var dato: reg_detalle);
begin
  if (not (EOF(archivo))) then
     read (archivo, dato)
  else
     dato.codigoProv:= valoralto;
end;

procedure minimo(var v: vdetalles; var vreg: vregistros; var min: reg_detalle);
var
  i, pos: integer;
begin
  min.codigoProv:= valoralto;
  min.codigoLoc:= valoralto;
  for i:= 1 to dimF do begin
     if (vreg[i].codigoProv < min.codigoProv) or ((vreg[i].codigoProv = min.codigoProv) and (vreg[i].codigoLoc < min.codigoLoc)) then begin
        min:= vreg[i];
        pos:= i; 
     end;
  end;
  if (min.codigoProv <> valoralto) then
     leer(v[pos], vreg[pos]);
end;

procedure actualizarMaestro(var mae: maestro; var v: vdetalles);
var
  min: reg_detalle;
  rm: reg_maestro;
  vreg: vregistros;
  i, cantLocalidades: integer;
begin
  cantLocalidades:= 0;
  reset(mae);
  for i := 1 to dimF do begin
     reset(v[i]);
     leer(v[i], vreg[i]);
  end;
  minimo(v, vreg, min);
  while (min.codigoProv <> valoralto) do begin
     read(mae, rm);
     while (rm.codigoProv <> min.codigoProv) or (rm.codigoLoc <> min.codigoLoc) do begin
        if (rm.deChapa = 0) then
           cantLocalidades:= cantLocalidades + 1;
        read(mae, rm);
     end;
     rm.sinLuz:= rm.sinLuz - min.conLuz;
     rm.sinAgua:= rm.sinAgua - min.conAgua;
     rm.sinGas:= rm.sinGas - min.conGas;
     rm.sinSanitarios:= rm.sinSanitarios - min.sanitarios;
     rm.deChapa:= rm.deChapa - min.construidas;
     seek(mae, filepos(mae) - 1);
     write(mae, rm);
     if (rm.deChapa = 0) then
        cantLocalidades:= cantLocalidades + 1;
     minimo(v, vreg, min);
  end;
  while not EOF(mae) do begin
     read(mae, rm);
     if (rm.deChapa = 0) then
        cantLocalidades:= cantLocalidades + 1;
  end;
  writeln('Cantidad de localidades sin viviendas de chapa: ', cantLocalidades);
  close(mae);
  for i := 1 to dimF do 
     close(v[i]);
end;

var
  mae: maestro;
  v: vdetalles;
begin
  crearMaestro(mae);
  crearDetalles(v);
  actualizarMaestro(mae, v);
end.
