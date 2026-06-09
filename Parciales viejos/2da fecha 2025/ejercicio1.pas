program ej1;
const
  dimF = 12;
  valoralto = 9999;
type
  str30 = string[30];
  equipo = record
     codigo: integer;
     nombre: str30;
     cantJugados: integer;
     cantGanados: integer;
     cantEmpatados: integer;
     cantPerdidos: integer;
     cantPuntos: integer;
  end;
  
  partido = record
     codigo: integer;
     fecha: longInt;
     cantPuntos: integer;
     codRival: integer;
  end;

  maestro = file of equipo;
  detalle = file of partido;
  
  vdetalles = array[1..dimF] of detalle;
  vregistros = array[1..dimF] of partido;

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
  
procedure leer(var archivo: detalle; var p: partido);
begin
  if (not EOF(archivo)) then
     read(archivo, p)
  else
     p.codigo:= valoralto;
end;

procedure minimo(var v: vdetalles; var vreg: vregistros; var min: partido);
var
  i, pos: integer;
begin
  min.codigo:= valoralto;
  for i:= 1 to dimF do begin
     if (vreg[i].codigo < min.codigo) then begin
        min:= vreg[i];
        pos:= i;
     end;
  end;
  if (min.codigo <> valoralto) then
     leer(v[pos], vreg[pos]);
end;

procedure procesar(var mae: maestro; var v: vdetalles);
var
  min: partido;
  e: equipo;
  vreg: vregistros;
  i: integer;
  puntos, maxPuntos: integer;
  nombreMax: str30; 
begin
  maxPuntos:= -1;
  reset(mae);
  for i:= 1 to dimF do begin
     reset(v[i]);
     leer(v[i], vreg[i]);
  end;
  minimo(v, vreg, min);
  while (min.codigo <> valoralto) do begin
     read(mae, e);
     while (e.codigo <> min.codigo) do
        read(mae, e);
     puntos:= 0;
     while (min.codigo = e.codigo) do begin
         puntos:= puntos + min.cantPuntos;
         e.cantJugados:= e.cantJugados + 1;
         if (min.cantPuntos = 3) then 
            e.cantGanados:= e.cantGanados + 1
         else
            if (min.cantPuntos = 1) then 
               e.cantEmpatados:= e.cantEmpatados + 1
            else 
               e.cantPerdidos:= e.cantPerdidos + 1;
         minimo(v, vreg, min);
     end;
     e.cantPuntos:= e.cantPuntos + puntos;
     if (puntos > maxPuntos) then begin 
        maxPuntos:= puntos; 
        nombreMax:= e.nombre; 
     end;
     seek(mae, filepos(mae) - 1);
     write(mae, e);
  end;
  writeln('El equipo que sumó más puntos durante la temporada fue: ', nombreMax, ' con ', maxPuntos, ' puntos');
  close(mae);
  for i := 1 to dimF do 
     close(v[i]);
end;

var
  mae: maestro;
  v: vdetalles;
begin
  abrirArchivos(mae, v);
  procesar(mae, v);
end.
