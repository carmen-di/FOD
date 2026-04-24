program ej10;
const
  valoralto = 999;
type
  mesa = record
     codProvincia: integer;
     codLocalidad: integer;
     numero: integer;
     cantVotos: integer;
  end;
  
  maestro = file of mesa;

procedure leer(var mae: maestro; var dato: mesa);
begin
  if (not EOF(mae)) then
     read(mae, dato)
  else
     dato.codProvincia:= valoralto;
end;

procedure crearMaestro(var mae: maestro);
var
  txt: text;
  m: mesa;
  nombre: string;
begin
  assign(txt, 'mesa.txt');
  reset(txt);
  write('Ingrese el nombre del archivo maestro: ');
  readln(nombre);
  assign(mae, nombre);
  rewrite(mae);
  while (not EOF(txt)) do begin
     with m do begin
        readln(txt, codProvincia, codLocalidad, numero, cantVotos);
        write(mae, m);
     end;
  end;
  writeln('Archivo binario maestro creado');
  close(txt);
  close(mae);
end;

procedure procesar(var mae: maestro);
var
  m: mesa;
  totalVotos, totalProv, totalLoc: integer;
  prov, loc: integer;
begin
  reset(mae);
  leer(mae, m);
  totalVotos:= 0;
  while (m.codProvincia <> valoralto)do begin
     writeln('-----------------------------------');
     writeln('Codigo de provincia ', m.codProvincia);
     totalProv := 0;
	 prov:= m.codProvincia;
	 while (prov = m.codProvincia) do begin
	    writeln('Codigo de localidad: ', m.codLocalidad);
	    loc:= m.codLocalidad;
		totalLoc:= 0;
		while (prov = m.codProvincia) and (loc = m.codLocalidad) do begin
		   totalLoc:= totalLoc + m.cantVotos;
           leer(mae, m);
        end;
        writeln('Total de votos de la localidad: ', totalLoc);
		totalProv:= totalProv + totalLoc;
     end;
     writeln('Total de votos de la provincia:  ', totalProv);
	 totalVotos := totalVotos + totalProv;
  end;
  writeln('Total de votos: ', totalVotos);
  close(mae);
end;

var
  mae: maestro;
begin
  crearMaestro(mae);
  procesar(mae);
end.
