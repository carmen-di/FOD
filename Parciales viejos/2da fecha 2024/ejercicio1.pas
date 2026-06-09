program segunda2024;
const
  dimF = 30;
  valoralto = 9999;
type
  cadena30 = string[30];
  provincia = record
     codigoMuni: integer;
     nombreMuni: cadena30;
     cantPositivos: integer;
  end;
  
  municipio = record
     codigoMuni: integer;
     cantPositivos: integer;
  end;
  
  maestro = file of provincia;
  detalle = file of municipio;
  
  vdetalles = array[1..dimF] of detalle;
  vregistros = array[1..dimF] of municipio;

procedure abrirArchivos(var mae: maestro; var v: vdetalles);
var
  i: integer;
  nombre: string;
begin
  writeln('Nombre del maestro:');
  readln(nombre);
  assign(mae, nombre);
  for i:=1 to dimF do begin
     writeln('Nombre detalle ',i,':');
     readln(nombre);
     assign(v[i],nombre);
  end;
end;

procedure leer(var archivo: detalle; var min: municipio);
begin
  if (not EOF(archivo)) then
     read(archivo, min)
  else
     min.codigoMuni:= valoralto;
end;

procedure minimo(var v: vdetalles; var vreg: vregistros; var min: municipio);
var
  i, pos: integer;
begin
  min.codigoMuni:= valoralto;
  for i:= 1 to dimF do begin
     if (vreg[i].codigoMuni < min.codigoMuni) then begin
        min:= vreg[i];
        pos:= i;
     end;
  end;
  if (min.codigoMuni <> valoralto) then
     leer(v[pos], vreg[pos]);
end;

procedure actualizar(var mae: maestro; var v: vdetalles);
var
  p: provincia;
  min: municipio;
  vreg: vregistros;
  i, total: integer;
begin
  reset(mae);
  for i:= 1 to dimF do begin
     reset(v[i]);
     leer(v[i], vreg[i]);
  end;
  minimo(v, vreg, min);
  // El maestro manda. Lo recorremos de principio a fin.
  while (not eof(mae)) do begin
     read(mae, p); 
     total:= 0;
     // Si el mínimo actual coincide con el maestro que acabo de leer, acumulo.
     // (Si el municipio no tuvo casos, este while simplemente no entra y totalNuevos queda en 0)
     while (min.codigoMuni = p.codigoMuni) do begin
         total:= total + min.cantPositivos;
         minimo(v, vreg, min);
     end;
     // Actualizo la cantidad total del registro del maestro
     p.cantPositivos := p.cantPositivos + total;
     // Evalúo si el municipio supera los 15 casos en TOTAL (los que traía + los nuevos)
     if (p.cantPositivos > 15) then begin
        writeln('Codigo: ', p.codigoMuni);
        writeln('Nombre: ', p.nombreMuni);
     end;
     // Escribo en el maestro SOLO si hubo una actualización
     // (Si quisieras escribirlo siempre no estaría mal, pero así ahorrás escrituras en disco)
     if (total > 0) then begin
         seek(mae, filepos(mae) - 1);
         write(mae, p);
     end;
  end;
  close(mae);
  for i := 1 to dimF do
     close(v[i]);
end;

var
  mae: maestro;
  v: vdetalles;
begin
  abrirArchivos(mae, v);
  actualizar(mae, v);
end.
  
