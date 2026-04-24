program ej8;
const
  dimF = 3; // debería ser 16
  valoralto = 9999;
type
  provincia = record
     codigo: integer;
     nombre: string;
	 cantHabitantes: integer;
     cantTotalKg: integer;
  end;
  
  consumo = record
     codProv: integer;
     cantKg: integer;
  end;
  
  maestro = file of provincia;
  detalle = file of consumo;

  vdetalles = array[1..dimF] of detalle;
  vregistros = array[1..dimF] of consumo;
  
procedure leerMaestro(var archivo: maestro; var dato: provincia);
begin
  if (not EOF(archivo)) then
     read(archivo, dato)
  else
     dato.codigo:= valoralto;
end;

procedure leerDetalle(var archivo: detalle; var dato: consumo);
begin
  if (not (EOF(archivo))) then
     read (archivo, dato)
  else
     dato.codProv:= valoralto;
end;

procedure minimo(var v: vdetalles; var vreg: vregistros; var min: consumo);
var
  i, pos: integer;
begin
  min.codProv:= valoralto;
  for i:= 1 to dimF do begin
     if (vreg[i].codProv < min.codProv) then begin
        min:= vreg[i];
        pos:= i; 
     end;
  end;
  if (min.codProv <> valoralto) then
     leerDetalle(v[pos], vreg[pos]);
end;

procedure actualizarMaestro(var mae: maestro; var v: vdetalles);
var
  p: provincia;
  min: consumo;
  vreg: vregistros;
  cantTotal, i: integer;
  promedio: real;
begin
  reset(mae);
  for i:= 1 to dimF do begin
    reset(v[i]);
    leerDetalle(v[i], vreg[i]);
  end;
  minimo(v, vreg, min);
  leerMaestro(mae, p);
  while (p.codigo <> valoralto) do begin
     cantTotal := 0;
     while (min.codProv = p.codigo) do begin
         cantTotal:= cantTotal + min.cantKg;
         minimo(v, vreg, min);
     end;
     p.cantTotalKg:= p.cantTotalKg + cantTotal;
     seek(mae, filepos(mae) - 1);
     write(mae, p);
     if (p.cantTotalKg > 10000) then begin  // INFORME (para TODAS las provincias)
         if (p.cantHabitantes > 0) then begin
            promedio:= p.cantTotalKg / p.cantHabitantes;
            writeln('Provincia: ', p.codigo, ' - ', p.nombre);
            writeln('Consumo total: ', p.cantTotalKg, ' kg');
            writeln('Promedio por habitante: ', promedio:0:2);
            writeln('---------------------------');
        end;
     end;
     leerMaestro(mae, p);
  end;
  close(mae);
  for i:= 1 to dimF do
     close(v[i]);
end;

var
  mae: maestro;
  v: vdetalles;
  i: integer;
  nombre: string;
begin
  assign(mae, 'provincia.dat');
  for i := 1 to dimF do begin
     write('Ingrese el nombre del archivo detalle ', i, ': ');
     readln(nombre);
     assign(v[i], nombre);
  end;
  actualizarMaestro(mae, v);
end.
